#!/usr/bin/env bash
# q-gate-diag (2026-12-01), the 12-01 analyst follow-ups that are small pure/SHADOW fixes:
#  A1 ovn_retire_vague.py: a missing source file whose stem an OPEN sibling test (same [feat:] tag) carries is not dead-path (OVN_RETIRE_ORPHAN_SRC=shadow|on|off, default shadow)
#  A3 ovn_classify_fail.sh: the scout-grounding line "no such file in the repo (fictional path)" is not api-mismatch (ENFORCED bugfix; OVN_CLASSIFY_NOSUCH_TIGHT=off reverts)
#  B  ovn_spec_classify.py R01_CMDS: `~/godot/godot4 ...` (OVN_R01_GODOT=shadow|on|off, default shadow)
#  C  lib_aider_ignore.sh: OVERNIGHT_PROGRESS.md kept out of aider's chat (OVN_AIDER_IGNORE_PROGRESS=on, default off)
# Runs on the Mac (bash 3.2 ok) and the box. QAF_MUTANTS=1 applies source mutants to copies and requires the suite to FAIL on each.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/lib_safe_tmp.sh" || { echo "  FAIL: lib_safe_tmp.sh missing"; exit 1; }
export NTFY_SERVER=http://127.0.0.1:9 OVN_NOTIFY_DISABLE=1 TZ=UTC
OQ="${QAF_OQ:-$HERE/../..}"; [ -f "$OQ/ovn_classify_fail.sh" ] || OQ="$HERE/.."
SC="$OQ/scripts"
for f in "$OQ/ovn_classify_fail.sh" "$SC/ovn_retire_vague.py" "$SC/ovn_spec_classify.py" "$SC/lib_aider_ignore.sh"; do [ -f "$f" ] || { echo "  NOT RUN: $f missing"; exit 77; }; done
pass=0; fail=0
ok(){ if [ "$2" = "1" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "  FAIL $1"; fi; }
T="$(safe_mktemp_dir qaf)" || exit 1
trap 'safe_rm_rf "$T" 2>/dev/null' EXIT

# ---- A3 classify ----
printf 'scout-grounding: dropped planned file x.ts (no such file in the repo (fictional path))\nCould you add those files to the chat?\nverdict: no-edit\n' > "$T/grounding.log"
printf 'x\nNo such file or directory: /app/foo.py\n' > "$T/real.log"
printf 'x\nno such module: foo\n' > "$T/mod.log"
printf 'scout-grounding: dropped (no such file in the repo (fictional path))\nE   AttributeError: x has no attribute y\n' > "$T/both.log"
c(){ bash "$OQ/ovn_classify_fail.sh" "$1" failed; }
ok "A3: the scout-grounding line is no-edit (was api-mismatch)" "$([ "$(c "$T/grounding.log")" = no-edit ] && echo 1 || echo 0)"
ok "A3: OVN_CLASSIFY_NOSUCH_TIGHT=off restores the old label (api-mismatch)" "$([ "$(OVN_CLASSIFY_NOSUCH_TIGHT=off c "$T/grounding.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: a real 'No such file or directory' stays api-mismatch" "$([ "$(c "$T/real.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: 'no such module: foo' stays api-mismatch" "$([ "$(c "$T/mod.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: a log with the grounding line AND a real AttributeError stays api-mismatch" "$([ "$(c "$T/both.log")" = api-mismatch ] && echo 1 || echo 0)"
# review 2026-12-01: only the grounding PHRASE is removed - every other no-such-file/module form (CRLF, doubled space, no colon, curly quotes, longer lines, a later real error) stays api-mismatch
printf 'sh: x: No such file\r\n' > "$T/crlf.log"; printf 'open failed: no such file  or directory\n' > "$T/dsp.log"; printf 'tool: No such file x.py\n' > "$T/nocolon.log"
printf 'scout-grounding: dropped (no such file in the repo (fictional path))\nbash: ./run.sh: No such file or directory\n' > "$T/mixed_os.log"
printf 'prefix NO  SUCH  FILE   IN  THE  REPO suffix ImportError: cannot import name q\n' > "$T/oneline.log"
printf 'scout-grounding: NO SUCH FILE IN THE REPO (fictional path)\nverdict: no-edit\n' > "$T/upper.log"
ok "A3: CRLF 'No such file' stays api-mismatch" "$([ "$(c "$T/crlf.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: 'no such file  or directory' (double space) stays api-mismatch" "$([ "$(c "$T/dsp.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: 'No such file x.py' (no colon) stays api-mismatch" "$([ "$(c "$T/nocolon.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: grounding line AND a real 'No such file or directory' stays api-mismatch" "$([ "$(c "$T/mixed_os.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: grounding phrase embedded in a longer line with a real ImportError stays api-mismatch" "$([ "$(c "$T/oneline.log")" = api-mismatch ] && echo 1 || echo 0)"
ok "A3: the grounding phrase in upper case is still the no-edit case" "$([ "$(c "$T/upper.log")" = no-edit ] && echo 1 || echo 0)"

# ---- B R01 ----
r01(){ ( cd "$SC" && OVN_STATE_DIR="$T/st" "$@" python3 -I -c "
import sys; sys.path.insert(0,'.')
import ovn_spec_classify as c
for t in sys.stdin.read().split('\n'):
    if t: print(int(bool(c.R01_CMDS.match(t))))
" ); }
mkdir -p "$T/st"
GL='~/godot/godot4 --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/x.gd -gexit'
got="$(printf '%s\n%s\n%s\n%s\n%s\n' "$GL" 'pytest tests/x.py' 'godot --headless' 'rm -rf x' "$GL" | r01 env)"
ok "B: default (shadow) keeps the OLD decision: ~/godot/godot4 NOT matched, old tools still matched, rm not matched" "$([ "$(printf '%s' "$got" | tr '\n' ' ')" = "0 1 1 0 0" ] && echo 1 || echo 0)"
ok "B: shadow journals the clause only the new pattern accepts, once" "$([ "$(grep -c 'would-match ~/godot/godot4' "$T/st/r01_godot_shadow.log" 2>/dev/null)" = 1 ] && echo 1 || echo 0)"
got="$(printf '%s\n%s\n%s\n%s\n%s\n' "$GL" 'godot4 --headless' '$HOME/godot/godot4 x' 'pytest x' '~/foo/rm -rf x' | r01 env OVN_R01_GODOT=on)"
ok "B: on: ~/godot/godot4, godot4, \$HOME/godot/godot4 and pytest match; ~/foo/rm does not" "$([ "$(printf '%s' "$got" | tr '\n' ' ')" = "1 1 1 1 0" ] && echo 1 || echo 0)"
rm -f "$T/st/r01_godot_shadow.log"; got="$(printf '%s\n' "$GL" | r01 env OVN_R01_GODOT=off)"
ok "B: off: not matched and no journal" "$([ "$got" = 0 ] && [ ! -e "$T/st/r01_godot_shadow.log" ] && echo 1 || echo 0)"
got="$(printf '%s\n' "$GL" | ( cd "$SC" && OVN_R01_GODOT=on python3 -I -c "
import sys; sys.path.insert(0,'.')
import ovn_spec_rules as r
print(int(bool(r.bare_verify('- [ ] [T1] x — y VERIFY: ' + sys.stdin.read().strip() + ' (cat:godot; est:5m)'))))" ))"
ok "B: with on, the real bare_verify() accepts the xlite clause (the NO_VERIFY_CLAUSE root cause)" "$([ "$got" = 1 ] && echo 1 || echo 0)"

# ---- A1 retire orphan ----
mkrepo(){ rm -rf "${T:?}/rp"; mkdir -p "$T/rp/web/src/utils/__tests__" "$T/rp/web/src/other"; }
prog(){ cat > "$T/rp/P.md" <<'EOP'
- [ ] [T1] [feat:phone] web/src/utils/phoneFormat.ts — Add `formatPhone` function mirroring backend logic VERIFY: `cd web && npx tsc --noEmit` (cat:tsc; est:5m)
- [ ] [T2] [feat:phone] web/src/utils/__tests__/phoneFormat.test.ts — Add tests for formatPhone VERIFY: `cd web && npx vitest run src/utils/__tests__/phoneFormat.test.ts` (cat:vitest; est:5m)
- [ ] [T1] [feat:other] web/src/other/zzzthing.ts — Ensure the handler exists VERIFY: `cd web && npx tsc --noEmit` (cat:tsc; est:5m)
- [ ] [T2] [feat:other] web/src/other/__tests__/zzzthing.test.ts — Add tests VERIFY: `cd web && npx vitest run x` (cat:vitest; est:5m)
- [ ] [T1] [feat:phone] web/src/utils/unrelatedmod.ts — Add `unrelated` function VERIFY: `cd web && npx tsc --noEmit` (cat:tsc; est:5m)
- [ ] [T1] [feat:lone] web/src/utils/lonely.ts — Add `lonely` function VERIFY: `cd web && npx tsc --noEmit` (cat:tsc; est:5m)
EOP
}
runret(){ prog; ( cd "$T/rp" && rm -f "$T/st/retire_orphan_shadow.log"; env OVN_STATE_DIR="$T/st" "$@" python3 -I "$SC/ovn_retire_vague.py" P.md >/dev/null 2>&1 ); }
retired(){ grep -c "^- \[x\] (retired-dead-path) .*$1" "$T/rp/P.md" 2>/dev/null; }
mkrepo; runret env
ok "A1 default (shadow): behaviour UNCHANGED - the orphan T1 is still retired dead-path" "$([ "$(retired phoneFormat.ts)" = 1 ] && echo 1 || echo 0)"
ok "A1 shadow: journals exactly the orphan (phoneFormat.ts), not the Ensure item or the lone item" "$([ "$(grep -c would-keep "$T/st/retire_orphan_shadow.log")" = 1 ] && grep -q 'would-keep web/src/utils/phoneFormat.ts' "$T/st/retire_orphan_shadow.log" && echo 1 || echo 0)"
mkrepo; runret env OVN_RETIRE_ORPHAN_SRC=on
ok "A1 on: the orphan T1 stays OPEN (not retired); its T2 test stays open too" "$([ "$(retired phoneFormat.ts)" = 0 ] && grep -q '^- \[ \] \[T1\] \[feat:phone\]' "$T/rp/P.md" && grep -q '^- \[ \] \[T2\] \[feat:phone\]' "$T/rp/P.md" && echo 1 || echo 0)"
ok "A1 on: an 'Ensure ...' item (names an existing file) is still retired when missing" "$([ "$(retired zzzthing.ts)" = 1 ] && echo 1 || echo 0)"
ok "A1 on: a source item of the same feature whose stem NO sibling test carries is still retired" "$([ "$(retired unrelatedmod.ts)" = 1 ] && echo 1 || echo 0)"
ok "A1 on: a lone source item with no sibling test is still retired" "$([ "$(retired lonely.ts)" = 1 ] && echo 1 || echo 0)"
mkrepo; runret env OVN_RETIRE_ORPHAN_SRC=off
ok "A1 off: no journal, old behaviour" "$([ ! -e "$T/st/retire_orphan_shadow.log" ] && [ "$(retired phoneFormat.ts)" = 1 ] && echo 1 || echo 0)"
mkrepo; : > "$T/rp/web/src/utils/phoneFormat.ts"; runret env OVN_RETIRE_ORPHAN_SRC=on
ok "A1: when the source file already exists nothing changes (not dead, not retired)" "$([ "$(retired phoneFormat.ts)" = 0 ] && echo 1 || echo 0)"
# review 2026-12-01: a crash inside the shadow orphan detector must not stop the retire pass (every other shadow detector there is wrapped)
mkrepo; prog
( cd "$T/rp" && OVN_STATE_DIR="$T/st" python3 -I -c "
import sys; sys.path.insert(0, '$SC')
import ovn_retire_vague as r
def boom(*a, **k): raise RuntimeError('detector bug')
r._orphan_src_hit = boom
r.process('P.md')
" >/dev/null 2>&1 ); rcx=$?
ok "A1: a crashing orphan detector does not stop the retire pass (exit 0, the dead-path item is still retired as before)" "$([ "$rcx" = 0 ] && [ "$(retired phoneFormat.ts)" = 1 ] && echo 1 || echo 0)"

# ---- C aider ignore ----
mkdir -p "$T/ar"
. "$SC/lib_aider_ignore.sh"
ok "C: default off prints nothing" "$([ -z "$(ovn_aider_ignore_args "$T/ar" "$T/ast")" ] && echo 1 || echo 0)"
out="$(OVN_AIDER_IGNORE_PROGRESS=on ovn_aider_ignore_args "$T/ar" "$T/ast")"
ok "C: on prints --aiderignore <file> and the file lists OVERNIGHT_PROGRESS.md and OVERNIGHT_DONE.md" "$([ "$(printf '%s\n' "$out" | sed -n 1p)" = --aiderignore ] && f="$(printf '%s\n' "$out" | sed -n 2p)" && grep -qx 'OVERNIGHT_PROGRESS.md' "$f" && grep -qx 'OVERNIGHT_DONE.md' "$f" && echo 1 || echo 0)"
: > "$T/ar/.aiderignore"
ok "C: a repo with its own .aiderignore is left alone" "$([ -z "$(OVN_AIDER_IGNORE_PROGRESS=on ovn_aider_ignore_args "$T/ar" "$T/ast")" ] && echo 1 || echo 0)"
ok "C: wiring: run_overnight.sh sources the lib and appends the flag after --map-tokens" "$(grep -q 'lib_aider_ignore.sh' "$OQ/run_overnight.sh" && grep -q 'ovn_aider_ignore_args "\$PWD"' "$OQ/run_overnight.sh" && echo 1 || echo 0)"

# ---- mutants ----
if [ "${QAF_MUTANTS:-0}" = 1 ]; then
  nm=0; nk=0; sv=""
  mt(){ local name="$1" rel="$2"; shift 3; local code="$1" md="$T/m_$name"
    rm -rf "${md:?}"; mkdir -p "$md/scripts/test"; cp "$OQ/ovn_classify_fail.sh" "$md/"; cp "$OQ/run_overnight.sh" "$md/"; cp "$SC/ovn_retire_vague.py" "$SC/ovn_spec_classify.py" "$SC/ovn_spec_rules.py" "$SC/ovn_backlog_eligibility.py" "$SC/lib_aider_ignore.sh" "$md/scripts/" 2>/dev/null
    cp "$SC"/ovn_*.py "$md/scripts/" 2>/dev/null; cp "$HERE/lib_safe_tmp.sh" "$md/scripts/test/"; cp "$0" "$md/scripts/test/test_q_analyst_fixes.sh"
    python3 - "$md/$rel" "$code" <<'PY' || { echo "  MUTANT $name not applicable"; fail=$((fail+1)); return 0; }
import sys
p, code = sys.argv[1:3]; s = open(p).read(); ns = {"s": s}; exec(code, ns)
if ns["s"] == s: sys.exit(3)
open(p, "w").write(ns["s"])
PY
    nm=$((nm+1)); mres="$(QAF_OQ="$md" QAF_MUTANTS=0 bash "$md/scripts/test/test_q_analyst_fixes.sh" 2>&1)"
    if printf '%s\n' "$mres" | grep -q '^  FAIL'; then nk=$((nk+1)); else sv="$sv $name"; echo "  SURVIVED mutant: $name"; fail=$((fail+1)); fi
    rm -rf "${md:?}"; }
  mt U01-classify-never-strips ovn_classify_fail.sh -- 's=s.replace("[ \"${OVN_CLASSIFY_NOSUCH_TIGHT:-on}\" = off ] || abuf=","true || abuf=",1)'
  mt U01b-classify-tight-regex ovn_classify_fail.sh -- 's=s.replace("|no such (file|module)\x27; then","|no such (file|module)( or directory|:|$)\x27; then",1)'
  mt U02-classify-switch-ignored ovn_classify_fail.sh -- 's=s.replace("[ \"${OVN_CLASSIFY_NOSUCH_TIGHT:-on}\" = off ] ||","false ||",1)'
  mt U03-r01-default-on scripts/ovn_spec_classify.py -- 's=s.replace("os.environ.get(\"OVN_R01_GODOT\", \"shadow\")","os.environ.get(\"OVN_R01_GODOT\", \"on\")",1)'
  mt U04-r01-no-journal scripts/ovn_spec_classify.py -- 's=s.replace("_R01_SEEN.add(text)","pass",1)'
  mt U05-r01-prefix-any scripts/ovn_spec_classify.py -- 's=s.replace("godot4?|npm","godot4?|rm|npm",1)'
  mt U06-orphan-default-on scripts/ovn_retire_vague.py -- 's=s.replace("os.environ.get(\"OVN_RETIRE_ORPHAN_SRC\", \"shadow\")","os.environ.get(\"OVN_RETIRE_ORPHAN_SRC\", \"on\")",1)'
  mt U07-orphan-ignores-modify-verbs scripts/ovn_retire_vague.py -- 's=s.replace("    if _STALE_MODIFY_RE.search(head):\n        return None","    if False:\n        return None",1)'
  mt U08-orphan-no-sibling-needed scripts/ovn_retire_vague.py -- 's=s.replace("and any(st in ts for ts in sibling_tests[m.group(1)])","and True",1)'
  mt U09-orphan-no-journal scripts/ovn_retire_vague.py -- 's=s.replace("_orphan_journal(ln, _oh, _orphan_mode)","pass",1)'
  mt U10-orphan-detector-unwrapped scripts/ovn_retire_vague.py -- 's=s.replace("            except Exception:\n                _oh = None","            except ZeroDivisionError:\n                _oh = None",1)'
  mt U10-aider-ignore-default-on scripts/lib_aider_ignore.sh -- 's=s.replace("OVN_AIDER_IGNORE_PROGRESS:-off","OVN_AIDER_IGNORE_PROGRESS:-on",1)'
  mt U11-aider-ignore-overrides-repo-file scripts/lib_aider_ignore.sh -- 's=s.replace("[ -f \"$repo/.aiderignore\" ] && return 0","true",1)'
  mt U12-aider-ignore-misses-progress scripts/lib_aider_ignore.sh -- 's=s.replace("OVERNIGHT_PROGRESS.md\\nOVERNIGHT_DONE.md","OVERNIGHT_DONE.md",1)'
  echo "  mutants: $nk of $nm killed${sv:+; SURVIVORS:$sv}"
fi
echo "q-analyst-fixes: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
