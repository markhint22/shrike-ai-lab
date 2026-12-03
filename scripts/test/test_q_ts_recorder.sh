#!/usr/bin/env bash
# q-ts-recorder (2026-12-03): (A) ovn_gate_extract.py on REAL vitest 1.6.1 / vue-tsc output and eslint/gradle/docker samples, (B) the SHADOW landing-gate rule guard-allowlist-widen replayed on
# real iptv_apps diffs (3 of the 11 widening commits + normal edits). Mutants (QTRC_MUTANTS=1): each one edits a copy of the production source and the suite must then FAIL.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/lib_safe_tmp.sh" || { echo "  FAIL: lib_safe_tmp.sh missing"; exit 1; }
SC="${QTRC_SC:-$HERE/..}"; FX="$HERE/fixtures_q_ts_recorder"
[ -f "$SC/ovn_gate_extract.py" ] && [ -f "$SC/ovn_landing_gates.py" ] || { echo "  NOT RUN: sources not found"; exit 77; }
type -P python3 >/dev/null || { echo "  NOT RUN: no python3"; exit 77; }
pass=0; fail=0
ok(){ if [ "$2" = "1" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "  FAIL $1"; fi; }
ex(){ python3 -I "$SC/ovn_gate_extract.py" "$@"; }
first(){ ex "$1" "$2" | head -n 1; }
ids(){ ex "$1" "$2" | tail -n +2; }
nids(){ ids "$1" "$2" | grep -c . || true; }
G(){ python3 -I - "$SC" "$FX/$1" <<'PY'
import sys, json
sys.path.insert(0, sys.argv[1])
import ovn_landing_gates as g
fds = g.parse_diff(open(sys.argv[2]).read())
f = g.check_guard_allowlist_widen(fds, lambda p: True)
print(len(f), f[0]["token"] if f else "")
PY
}
# ---- A1 vitest stdout of the 12-02 iptv_apps gate (no FAIL line anywhere) ----
f="$FX/vitest_stdout_real.txt"
ok "A1 real stdout: one id, the failing test path > suite > test" "$([ "$(nids vitest "$f")" = 1 ] && [ "$(ids vitest "$f")" = "src/i18n/__tests__/strayLocaleFiles.test.ts > i18n directory hygiene > has no files outside index.ts, locales/ and __tests__/" ] && echo 1 || echo 0)"
ok "A1 real stdout: first_error is the arrow line" "$([ "$(first vitest "$f")" = "expected [ 'documentLanguage.ts' ] to deeply equal []" ] && echo 1 || echo 0)"
# ---- A2 stderr (FAIL blocks) and the file-level load failure ----
f="$FX/vitest_stderr_fail_real.txt"
ok "A2 real stderr: FAIL ids (file-level one without its [ file ] suffix, the two tests, no duplicates)" "$([ "$(ids vitest "$f" | paste -sd'|' -)" = "src/b.test.ts|src/a.test.ts > suite > case one|src/a.test.ts > suite > slow" ] && echo 1 || echo 0)"
ok "A2 real stderr: first_error is the load failure Error line" "$(first vitest "$f" | grep -q '^Error: Failed to load url ./missing' && echo 1 || echo 0)"
f="$FX/vitest_stdout_fail2_real.txt"
ok "A2b real stdout with 2 failures: both ids, first_error is the first arrow message" "$([ "$(nids vitest "$f")" = 2 ] && [ "$(first vitest "$f")" = "expected 1 to be 2 // Object.is equality" ] && echo 1 || echo 0)"
# ---- A3 coverage threshold ----
f="$FX/vitest_cov_stderr_real.txt"
ok "A3 real coverage ERROR: id coverage:functions 50%<100% and first_error is the ERROR line" "$([ "$(ids vitest "$f")" = "coverage:functions 50%<100%" ] && [ "$(first vitest "$f")" = "ERROR: Coverage for functions (50%) does not meet global threshold (100%)" ] && echo 1 || echo 0)"
# ---- A4 vue-tsc ----
f="$FX/vuetsc_real.txt"
ok "A4 vue-tsc real lines: ids are file + code, de-duplicated (3 not 4)" "$([ "$(nids text "$f")" = 3 ] && ids text "$f" | grep -qx 'src/utils/__tests__/pageToc.test.ts TS2307' && echo 1 || echo 0)"
ok "A4 vue-tsc: first_error is the first full error line" "$(first text "$f" | grep -q '^src/utils/__tests__/pageToc.test.ts(2,42): error TS2307: Cannot find module' && echo 1 || echo 0)"
# ---- A5 eslint / gradle / docker ----
ok "A5 eslint: error rows become file:line rule, the warning row is not an id" "$([ "$(nids text "$FX/eslint_sample.txt")" = 2 ] && ids text "$FX/eslint_sample.txt" | grep -qx '/tmp/x/src/utils/bar.ts:3 no-var' && ! ids text "$FX/eslint_sample.txt" | grep -q no-console && echo 1 || echo 0)"
ok "A5 gradle: failing test id, Kotlin compile error id, first_error is the e: line" "$(ids gradle "$FX/gradle_sample.txt" | grep -qx 'FooTest > bar' && ids gradle "$FX/gradle_sample.txt" | grep -q '^kotlin: .*Unresolved reference: bar' && first gradle "$FX/gradle_sample.txt" | grep -q '^e: ' && echo 1 || echo 0)"
ok "A5 docker: first_error is the COPY failed line" "$(first text "$FX/docker_stub.txt" | grep -q '^COPY failed: file not found in build context' && echo 1 || echo 0)"
ok "A5 fallback: a log with only warnings then one plain line gives that line as first_error" "$([ "$(first text "$FX/plain_text.txt")" = "Something unexpected happened near the parser" ] && echo 1 || echo 0)"
ok "A5 gradle: a '> Task ... FAILED' line is never an id" "$(! ids gradle "$FX/gradle_sample.txt" | grep -q '^> Task' && echo 1 || echo 0)"
ok "A5 fallback: warnings and blanks skipped, first non-warning line is the first_error" "$([ "$(first text "$FX/warn_only_text.txt")" = "Segmentation fault: 11" ] && [ "$(nids text "$FX/warn_only_text.txt")" = 0 ] && echo 1 || echo 0)"
ok "A6 robustness: missing file and empty file print an empty first line and no ids, rc 0" "$(ex vitest /nonexistent/x >/dev/null 2>&1 && [ -z "$(ex vitest /nonexistent/x | tr -d '\n')" ] && echo 1 || echo 0)"
# ---- B guard-allowlist-widen ----
for s in 773484fa ab44d8df 907eda7f; do
  r="$(G guard_widen_$s.diff)"
  ok "B real widening commit $s is flagged" "$([ "${r%% *}" = 1 ] && echo 1 || echo 0)"
done
ok "B token of 773484fa is documentLanguage.ts" "$([ "$(G guard_widen_773484fa.diff)" = "1 documentLanguage.ts" ] && echo 1 || echo 0)"
ok "B a normal edit that ADDS a test to the guard file is not flagged" "$([ "$(G guard_normal_add_test.diff | cut -d' ' -f1)" = 0 ] && echo 1 || echo 0)"
ok "B an allow-list edit in a file that is not guard-named is not flagged" "$([ "$(G guard_nonguard_file.diff | cut -d' ' -f1)" = 0 ] && echo 1 || echo 0)"
ok "B a hunk that removes an assertion is not this rule (assert-weaken owns it)" "$([ "$(G guard_removes_assert.diff | cut -d' ' -f1)" = 0 ] && echo 1 || echo 0)"
ok "B review: a normal addition to REMOVED_DEAD_MODULES whose added COMMENT says 'except' (gitlark b4a76a67, a tightening) is not flagged" "$([ "$(G guard_tighten_comment_except_b4a76a67.diff | cut -d' ' -f1)" = 0 ] && echo 1 || echo 0)"
ok "B a plain constant change in a guard-named file (no allow/ignore/filter wording) is not flagged" "$([ "$(G guard_plain_literal.diff | cut -d' ' -f1)" = 0 ] && echo 1 || echo 0)"
ok "B the shell maps the rule to shadow (enforce is clamped) and has the per-rule switch" "$(grep -q 'guard-allowlist-widen) mode="$(_z3_mode OVN_Z3_GUARD_WIDEN)"; \[ "$mode" = enforce \] && mode=shadow' "$SC/lib_landing_gates.sh" && echo 1 || echo 0)"
# ---- C review 2026-12-03: robustness of the new pieces (no gate rc / enforced rule can be affected) ----
ok "C1 a crash inside the shadow rule must not take analyse down (main() would then return no findings and silence the ENFORCED rules for that diff)" "$(python3 -I - "$SC" "$FX/guard_widen_773484fa.diff" <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
import ovn_landing_gates as g
def boom(*a, **k): raise RuntimeError("boom")
g.check_guard_allowlist_widen = boom
try:
    r = g.analyse(open(sys.argv[2]).read())
    print(1 if r.get("guard-allowlist-widen") == [] and "test-item-src-edit" in r and "dup-test" in r else 0)
except Exception:
    print(0)
PY
)"
ok "C2 extractor: a 200 KB line of spaces after FAIL (lazy-quantifier ReDoS shape) finishes in seconds, not minutes" "$(python3 -I - "$SC" <<'PY'
import subprocess, sys, tempfile, os, time
fd, p = tempfile.mkstemp(prefix="qtrc-redos-"); os.write(fd, b"FAIL x" + b" " * 200000 + b"y\n  \xe2\x9d\xaf a.test.ts > " + b" " * 200000 + b"z\n"); os.close(fd)
t = time.time()
try:
    subprocess.run([sys.executable, "-I", sys.argv[1] + "/ovn_gate_extract.py", "vitest", p], capture_output=True, timeout=20)
    print(1 if time.time() - t < 15 else 0)
except subprocess.TimeoutExpired:
    print(0)
finally:
    os.unlink(p)
PY
)"
ok "C3 extractor: ids are capped at 500 even for a log with thousands of distinct failing lines" "$(python3 -I - "$SC" <<'PY'
import subprocess, sys, tempfile, os
fd, p = tempfile.mkstemp(prefix="qtrc-many-"); os.write(fd, "".join("FAIL  src/f%d.test.ts > s > t\n" % i for i in range(5000)).encode()); os.close(fd)
r = subprocess.run([sys.executable, "-I", sys.argv[1] + "/ovn_gate_extract.py", "vitest", p], capture_output=True, text=True, timeout=30)
os.unlink(p)
print(1 if len(r.stdout.splitlines()) == 501 else 0)
PY
)"
ok "C4 extractor: invalid UTF-8, NUL and ANSI bytes never crash it (rc 0, a first line is printed)" "$(python3 -I - "$SC" <<'PY'
import subprocess, sys, tempfile, os
fd, p = tempfile.mkstemp(prefix="qtrc-bin-"); os.write(fd, b"\xff\xfe\x00\x01\x1b[31m  \xe2\x9d\xaf bad\xff.test.ts > a > b\n\x1b[0m"); os.close(fd)
r = subprocess.run([sys.executable, "-I", sys.argv[1] + "/ovn_gate_extract.py", "vitest", p], capture_output=True, timeout=30)
os.unlink(p)
print(1 if r.returncode == 0 and b"\x1b" not in r.stdout and b"\x00" not in r.stdout else 0)
PY
)"
# ---- E review 2026-12-03: BEHAVIOUR of the enforce clamp (z3_step_gate on a real worktree), not only the source text ----
if type -P git >/dev/null && [ -f "$SC/lib_landing_gates.sh" ]; then
  etmp="$(safe_mktemp_dir qtrc-e)" || etmp=""
  if [ -n "$etmp" ] && [ -d "$etmp" ]; then
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
    git init -q "$etmp/wt" && mkdir -p "$etmp/wt/src/i18n/__tests__" && git -C "$etmp/wt" config commit.gpgsign false
    printf "const I18N_DIR = resolve(__dirname, '..')\nconst ALLOWED_TOP_LEVEL = new Set(['index.ts', 'locales', '__tests__'])\n" > "$etmp/wt/src/i18n/__tests__/strayLocaleFiles.test.ts"
    git -C "$etmp/wt" add -A && git -C "$etmp/wt" commit -q -m base
    printf "const I18N_DIR = resolve(__dirname, '..')\nconst ALLOWED_TOP_LEVEL = new Set(['index.ts', 'documentLanguage.ts', 'locales', '__tests__'])\n" > "$etmp/wt/src/i18n/__tests__/strayLocaleFiles.test.ts"
    ez(){ ( export OVN_Z3_GUARD_WIDEN="$1"; export PATH="$PATH"; . "$SC/lib_landing_gates.sh"; z3_step_gate "$etmp/wt" step "fix the guard" "[T2] fix the failing guard test" "" "" "$etmp/st-$1" lbl; rc=$?; printf 'rc=%s refuse=[%s]\n' "$rc" "${Z3_REFUSE:-}" ) 2>/dev/null; }
    r="$(ez enforce)"
    ok "E1 OVN_Z3_GUARD_WIDEN=enforce: the rule is journalled as mode shadow, z3_step_gate returns 0 and refuses nothing" "$(printf '%s' "$r" | grep -q '^rc=0 refuse=\[\]$' && grep -q '"rule": "guard-allowlist-widen".*"mode": "shadow"' "$etmp/st-enforce/landing_gates_shadow.log" 2>/dev/null && echo 1 || echo 0)"
    r="$(ez off)"
    ok "E2 OVN_Z3_GUARD_WIDEN=off: nothing is journalled for the rule" "$(! grep -q 'guard-allowlist-widen' "$etmp/st-off/landing_gates_shadow.log" 2>/dev/null && echo 1 || echo 0)"
    r="$(ez shadow)"
    ok "E3 default shadow: journalled, rc 0" "$(printf '%s' "$r" | grep -q '^rc=0 ' && grep -q 'guard-allowlist-widen' "$etmp/st-shadow/landing_gates_shadow.log" 2>/dev/null && echo 1 || echo 0)"
    safe_rm_rf "$etmp"
  else
    ok "E0 temp dir for the enforce-clamp test" 0
  fi
fi
# ---- D review 2026-12-03: the branch_hygiene.sh hook (hyg_rec_cap + gate-fail line), unit level: functions are cut out of the script and run with stubs ----
BH="${QTRC_BH:-$HERE/../../branch_hygiene.sh}"
if [ -f "$BH" ] && [ "${BASH_VERSINFO[0]:-0}" -ge 3 ]; then
  dtmp="$(safe_mktemp_dir qtrc-d)" || dtmp=""
  if [ -n "$dtmp" ] && [ -d "$dtmp" ]; then
    sed -n '/^hyg_rec_redact() {/,/^}/p;/^hyg_rec_cap() {/,/^}/p;/^hyg_gate_summary_line() {/,/^}/p' "$BH" > "$dtmp/fns.sh"
    mkdir -p "$dtmp/shim" "$dtmp/nopy"; for t in grep sed tail head tr cut awk wc cat paste timeout mktemp rm; do p="$(type -P $t)" && ln -s "$p" "$dtmp/shim/$t" && ln -s "$p" "$dtmp/nopy/$t"; done
    ln -s "$(type -P python3)" "$dtmp/shim/python3"
    mkdir -p "$dtmp/tree/scripts"; ln -s "$SC/ovn_gate_extract.py" "$dtmp/tree/scripts/ovn_gate_extract.py"
    # run: <path> <kind> <file> <detail> -> prints "rc|IDS_N|FIRST|summary line"
    dr(){ ( PATH="$1"; SCRIPT_DIR="$dtmp/tree"; _GATE_REC_IDS=""; _GATE_REC_IDS_N=0; _GATE_REC_FIRST=""; _GATE_REC_FIRST_FB=0; _GATE_FAIL_DETAIL="${4:-}"; _GATE_STEP="s"; _GATE_REC_LOG=-
      log(){ printf '%s\n' "$*"; }; set -uo pipefail; . "$dtmp/fns.sh"; hyg_rec_cap "$2" "$3"; rc=$?; printf '%s|%s|%s@@' "$rc" "$_GATE_REC_IDS_N" "$_GATE_REC_FIRST"; hyg_gate_summary_line | tr -d '\n'; echo ) 2>/dev/null; }
    printf 'Godot Engine v4.2.2.stable.official\nsome unrelated banner line\n' > "$dtmp/gut.txt"
    r="$(dr "$dtmp/shim:$PATH" text "$dtmp/gut.txt" "GUT script failed to load/compile: res://x.gd")"
    ok "D1 the extractor's guessed first line does not outrank _GATE_FAIL_DETAIL on the gate-fail line (GUT/xlite)" "$(printf '%s' "$r" | grep -q 'first="GUT script failed to load/compile: res://x.gd"' && echo 1 || echo 0)"
    ok "D1b ... but the record still gets the guessed first line (it fills what was empty)" "$([ "$(printf '%s' "${r%%@@*}" | cut -d'|' -f3)" = "Godot Engine v4.2.2.stable.official" ] && echo 1 || echo 0)"
    r="$(dr "$dtmp/shim:$PATH" text "$dtmp/gut.txt" "")"
    ok "D1c with no fail detail the guessed first line is what the log line shows" "$(printf '%s' "$r" | grep -q 'first="Godot Engine v4.2.2.stable.official"' && echo 1 || echo 0)"
    printf 'noise\nE   AssertionError: real matched error\n' > "$dtmp/py.txt"
    r="$(dr "$dtmp/shim:$PATH" pytest "$dtmp/py.txt" "FAILED detail")"
    ok "D1d a MATCHED error line (old pattern) still wins over the detail, exactly as before" "$(printf '%s' "$r" | grep -q 'first="E   AssertionError: real matched error"' && echo 1 || echo 0)"
    r="$(dr "$dtmp/nopy" text "$dtmp/gut.txt" "")"
    ok "D2 python3 missing from PATH: hyg_rec_cap returns 0 and leaves the old (empty) result" "$([ "$(printf '%s' "${r%%@@*}" | cut -d'|' -f1-3)" = "0|0|" ] && echo 1 || echo 0)"
    printf '#!/bin/sh\necho garbage-from-a-crashing-extractor\necho id1\nexit 3\n' > "$dtmp/shim/python3x"; chmod +x "$dtmp/shim/python3x"; rm -f "$dtmp/shim/python3"; ln -s "$dtmp/shim/python3x" "$dtmp/shim/python3"
    r="$(dr "$dtmp/shim" text "$dtmp/gut.txt" "")"
    ok "D3 a crashing extractor (rc 3, partial output): hyg_rec_cap returns 0 and the partial output is discarded" "$([ "$(printf '%s' "${r%%@@*}" | cut -d'|' -f1-3)" = "0|0|" ] && echo 1 || echo 0)"
    printf 'FAIL  src/a.test.ts > s > ghp_abcdefghijklmnopqrstuvwx1234\nError: token=ghp_abcdefghijklmnopqrstuvwx1234 leaked\n' > "$dtmp/sec.txt"
    rm -f "$dtmp/shim/python3"; ln -s "$(type -P python3)" "$dtmp/shim/python3"
    r="$(dr "$dtmp/shim" vitest "$dtmp/sec.txt" "")"
    ok "D4 secrets in an id (top=) and in first are redacted on the gate-fail line" "$(printf '%s' "${r#*@@}" | grep -q 'top=' && ! printf '%s' "${r#*@@}" | grep -q 'ghp_abc' && echo 1 || echo 0)"
    safe_rm_rf "$dtmp"
  else
    ok "D0 temp dir for the hook tests" 0
  fi
else
  echo "  NOTE: branch_hygiene.sh not found, hook unit tests skipped"
fi
if [ "${QTRC_MUTANTS:-0}" = 1 ]; then
  nm=0; nk=0; sv=""
  mt(){ local name="$1" which="$2"; shift 3; local code="$1" md; md="$(safe_mktemp_dir qtrc-m)" || return 0
    mkdir -p "$md/test"; cp "$SC/ovn_gate_extract.py" "$SC/ovn_landing_gates.py" "$SC/lib_landing_gates.sh" "$md/"; cp -R "$FX" "$md/test/"; cp "$HERE/lib_safe_tmp.sh" "$HERE/test_q_ts_recorder.sh" "$md/test/"; cp "$BH" "$md/branch_hygiene.sh" 2>/dev/null
    local tgt="$md/ovn_gate_extract.py"; [ "$which" = lg ] && tgt="$md/ovn_landing_gates.py"; [ "$which" = sh ] && tgt="$md/lib_landing_gates.sh"; [ "$which" = sh2 ] && tgt="$md/branch_hygiene.sh"
    python3 - "$tgt" "$code" <<'PY' || { echo "  MUTANT $name: not applicable"; fail=$((fail+1)); safe_rm_rf "$md"; return 0; }
import sys
p, code = sys.argv[1:3]; s = open(p).read(); ns = {"s": s}; exec(code, ns)
if ns["s"] == s: sys.exit(3)
open(p, "w").write(ns["s"])
PY
    nm=$((nm+1)); local r; r="$(QTRC_SC="$md" QTRC_BH="$md/branch_hygiene.sh" QTRC_MUTANTS=0 bash "$md/test/test_q_ts_recorder.sh" 2>&1)"
    if printf '%s\n' "$r" | grep -q '^  FAIL'; then nk=$((nk+1)); else sv="$sv $name"; echo "  SURVIVED mutant: $name"; fail=$((fail+1)); fi
    safe_rm_rf "$md"; }
  mt E01-vitest-sub-ids-off ex -- 's=s.replace("m = VSUB.match(l)","m = None",1)'
  mt E02-vitest-arrow-off ex -- 's=s.replace("m = VARROW.match(l)\n        if m and any","m = None\n        if m and any",1)'
  mt E03-ansi-not-stripped ex -- 's=s.replace("ls = lines_of(argv[2]) if len(argv) > 2 else []","ls = [l for l in open(argv[2], errors=\"replace\").read().split(chr(10))] if len(argv) > 2 else []",1)'
  mt E04-no-dedupe ex -- 's=s.replace("    if v and v not in seen:\n        seen.add(v)\n        ids.append(v)","    if v:\n        ids.append(v)",1)'
  mt E05-coverage-off ex -- 's=s.replace("m = COV.search(l) or COV2.search(l)","m = None",1)'
  mt E06-tsc-off ex -- 's=s.replace("m = TSC.match(l.strip()) or TSC2.match(l.strip())","m = None",1)'
  mt E07-file-suffix-kept ex -- 's=s.replace("i = re.sub(r\"\\s*\\[\\s*.*?\\s*\\]\\s*$\", \"\", m.group(\"id\")) if \" > \" not in m.group(\"id\") else m.group(\"id\")","i = m.group(\"id\")",1)'
  mt E08-no-fallback ex -- 's=s.replace("    if not first:\n        first = first_nonwarn(ls)","",1)'
  mt E09-warning-as-first ex -- 's=s.replace("if not l.strip() or WARN.match(l) or PASSLINE.match(l):\n            continue","if not l.strip():\n            continue",1)'
  mt E10-eslint-warning-as-id ex -- 's=s.replace("r\"^\\s+(?P<l>\\d+):(?P<c>\\d+)\\s+error\\s+","r\"^\\s+(?P<l>\\d+):(?P<c>\\d+)\\s+(?:error|warning)\\s+",1)'
  mt E11-gradle-task-line-as-id ex -- 's=s.replace("if m and not re.match(r\"^(> Task|FAILURE|Execution failed)\", l):","if m:",1)'
  mt E12-docker-off ex -- 's=s.replace("if DOCKER.search(l):","if False:",1).replace("COPY failed|MULTIPLE HEADS","MULTIPLE HEADS",1)'
  mt G01-rule-off lg -- 's=s.replace("for h in fd.hunks:\n            rem =","for h in []:\n            rem =",1)'
  mt G02-any-file lg -- 's=s.replace("or not GUARD_NAME_RE.search(base):\n            continue","or False:\n            continue",1)'
  mt G03-assert-removal-ok lg -- 's=s.replace("if not add or any(GUARD_STRUCT_RE.search(t) for t in rem):","if not add:",1)'
  mt G04-added-tests-ok lg -- 's=s.replace("and not GUARD_LOOSEN_RE.search(t) for _, t in add):\n                continue","and not GUARD_LOOSEN_RE.search(t) for _, t in add) and False:\n                continue",1)'
  mt G05-no-loosen-word-needed lg -- 's=s.replace("            if not any(GUARD_LOOSEN_RE.search(t) for t in rem","            if False and not any(GUARD_LOOSEN_RE.search(t) for t in rem",1)'
  mt C04-comment-wording-counts lg -- 's=s.replace(" if not t.lstrip().startswith((\"//\", \"#\", \"/*\", \"*\"))):"," ):",1)'
  mt D01-guess-outranks-detail sh2 -- 's=s.replace("[ \"${_GATE_REC_FIRST_FB:-0}\" = 1 ] && [ -n \"${_GATE_FAIL_DETAIL:-}\" ] && _gsrc=\"$_GATE_FAIL_DETAIL\"","true",1)'
  mt D02-no-timeout-fallback-fill sh2 -- 's=s.replace("_GATE_REC_FIRST_FB=\"$_xfb\"","_GATE_REC_FIRST_FB=0",1)'
  mt D03-marker-not-emitted ex -- 's=s.replace("first = \"\\x1f\" + first","first = first",1)'
  mt C01-shadow-crash-escapes lg -- 's=s.replace("    try:   # review 2026-12-03: main()","    if True:   # review 2026-12-03: main()",1).replace("    except Exception:  # noqa: BLE001\n        res[\"guard-allowlist-widen\"] = []\n","    if False:\n        pass\n",1)'
  mt C02-line-cap-removed ex -- 's=s.replace("l[:MAXLINE]","l",1)'
  mt C03-id-cap-removed ex -- 's=s.replace("    if len(ids) >= MAXIDS:","    if False:",1).replace("for i in ids[:MAXIDS]:","for i in ids:",1)'
  mt G06-enforce-allowed sh -- 's=s.replace("[ \"$mode\" = enforce ] && mode=shadow;;   # q-ts-recorder","true;;   # q-ts-recorder",1)'
  echo "  mutants: $nk of $nm killed${sv:+; SURVIVORS:$sv}"
fi
echo "q-ts-recorder: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
