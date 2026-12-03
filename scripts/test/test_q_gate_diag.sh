#!/usr/bin/env bash
# q-gate-diag (2026-12-01): branch_hygiene.sh run_gate failure RECORDER + ovn_gate_red_report.py cause line + the 11-30 Docker-context regression.
# Runs the REAL branch_hygiene.sh (a copy in $T/tree, scripts/ symlinked) against throwaway bare origins; pytest/npm/gradlew/docker are stub executables on PATH, HOME is a fake
# tree holding stub check_migrations.py / lib_dep_import_check.py. Nothing real is touched or pushed. bash >= 4 + flock + timeout + jq needed (box, or Mac with
# PATH=/opt/homebrew/bin:$PATH and Homebrew bash); otherwise exit 77 = NOT RUN (run_all counts it, never a silent green).
#   QGD_ONLY="name name"   run just those scenarios (the mutation driver uses this)
#   QGD_BH=<file>          run against that branch_hygiene.sh instead of the repo copy (the mutation driver)
#   QGD_MUTANTS=1          after the normal run, apply each source mutant to a copy and require the named scenarios to FAIL (kill)
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/lib_safe_tmp.sh" || { echo "  FAIL: lib_safe_tmp.sh missing"; exit 1; }
export OVN_QA_SHADOW=off NTFY_SERVER=http://127.0.0.1:9 OVN_NOTIFY_DISABLE=1 TZ=UTC
BH0="${QGD_BH:-$HERE/../../branch_hygiene.sh}"; [ -f "$BH0" ] || BH0="$HERE/../branch_hygiene.sh"
[ -f "$BH0" ] || { echo "  NOT RUN: branch_hygiene.sh not found"; exit 77; }
for t in flock timeout jq git python3; do type -P $t >/dev/null || { echo "  NOT RUN: no $t (suite needs it)"; exit 77; }; done
[ "${BASH_VERSINFO[0]:-0}" -ge 4 ] || { echo "  NOT RUN: needs bash >= 4"; exit 77; }
OQ="$(cd "$(dirname "$BH0")" && pwd)"; [ -d "$OQ/scripts" ] || OQ="$HERE/../.."
REDRPT="$OQ/ovn_gate_red_report.py"
pass=0; fail=0
ok(){ if [ "$2" = "1" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "  FAIL $1"; fi; }
has(){ grep -qF -- "$2" "$1" 2>/dev/null && echo 1 || echo 0; }
T="$(safe_mktemp_dir qgd)" || exit 1; export T
cleanup(){ safe_rm_rf "$T" 2>/dev/null; rm -rf /tmp/hygiene-app.* /tmp/hygiene-main-app.* /tmp/hygiene-app-retry.* 2>/dev/null; }
trap cleanup EXIT
REALGIT="$(type -P git)"; export REALGIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
safe_set_sandbox_home "$T" || exit 1; export STATE_DIR="$T/state"; export REPORT_FILE="$T/report.md"; OUT="$T/out.log"
BIN="$T/bin"; mkdir -p "$BIN"
mkstub(){ printf '#!/usr/bin/env bash\n%s\n' "$2" > "$BIN/$1"; chmod +x "$BIN/$1"; }
mkstub curl 'exit 0'
# review 2026-12-01 stub bodies (outside the per-scenario setup wipe): secrets in the output, hostile test ids (quotes, backslash, unicode, invalid UTF-8, NUL)
FX="$HERE/fixtures_q_ts_recorder"; export FX
mkdir -p "$T/pybodies"
cat > "$T/pybodies/secret.sh" <<'EOS'
echo "export GITHUB_TOKEN=ghp_abcdefghijklmnopqrstuvwx1234"
echo "curl -H 'Authorization: Bearer abcdef0123456789abcdef' https://user:pa55w0rd@example.com/x"
echo "password=hunter2xyz OPENAI_API_KEY=sk-proj-abcdefghijklmnop1234"
echo "FAILED tests/test_s.py::test_x - AssertionError: token=ghp_abcdefghijklmnopqrstuvwx1234"
echo "E   AssertionError: SECRET_KEY='top secret value'"
echo "1 failed in 0.1s"; exit 1
EOS
cat > "$T/pybodies/hostile.sh" <<'EOS'
printf 'FAILED tests/test_h.py::test_q["a\\b"] - boom\n'
printf "FAILED tests/test_h.py::test_q['it\"s'] - boom\n"
printf 'FAILED tests/test_h.py::test_u[\303\274\346\227\245\346\234\254] - boom\n'
printf 'FAILED tests/test_h.py::test_bin\377\376\001\002\000x - boom\n'
printf '\377\376garbage\000\001\033[31m\n'
printf '1 failed in 0.1s\n'; exit 1
EOS
# npm: build_red.flag / test_red.flag in the package dir (cwd) drive a failure with realistic output
mkstub npm 'case "$1 $2" in
  "ci --no-audit"*|"install --no-audit"*) exit 0;;
  "run build") [ -f big_build.flag ] && { ulimit -f 100; exec head -c 1000000 /dev/zero; }; [ -f build_red.flag ] && { echo "src/a.ts(3,1): error TS2345: bad arg"; echo "npm ERR code 2"; exit 2; }; exit 0;;
esac
if [ "$1" = test ]; then
  [ -f real_vitest.flag ] && { cat "$FX/vitest_stdout_real.txt"; exit 1; }
  [ -f real_vitest_err.flag ] && { cat "$FX/vitest_stdout_fail2_real.txt"; cat "$FX/vitest_stderr_fail_real.txt" >&2; exit 1; }
  [ -f real_cov.flag ] && { cat "$FX/vitest_cov_stdout_real.txt"; cat "$FX/vitest_cov_stderr_real.txt" >&2; exit 1; }
  [ -f test_red.flag ] && { printf " \033[31mFAIL\033[39m  src/a.test.ts > suite > case one\n FAIL  src/b.test.ts > other > case two\n FAIL  src/a.test.ts > suite > case one\n Test Files  2 failed\n"; exit 1; }
  exit 0
fi
exit 0'
PYTEST_BODY='[ -f secret.flag ] && . "$T/pybodies/secret.sh"
[ -f hostile.flag ] && . "$T/pybodies/hostile.sh"
[ -f red45.flag ] && { for i in $(seq 1 45); do echo "FAILED tests/test_m.py::test_n$i - AssertionError: x"; done; echo "ERROR tests/test_e.py::test_boom - RuntimeError: boom"; for i in $(seq 1 40); do echo "noise line $i"; done; echo "45 failed, 1 error in 3.2s"; exit 1; }
[ -f red1.flag ] && { echo "FAILED tests/test_a.py::test_one - assert 1 == 2"; echo "1 failed in 0.1s"; exit 1; }
echo ". passed"; exit 0'
# docker: records "cwd=<basename of cwd> has_railway=<0|1> args", exits with the rc in $T/docker_rc (default 0)
mkstub docker 'echo "docker cwd=$(basename "$PWD") has_railway=$([ -f railway.toml ] && echo 1 || echo 0) args=$*" >> "$T/docker.log"
if [ "$1" = build ] && [ -f "$T/docker_big" ]; then ulimit -f 100; exec head -c 1000000 /dev/zero; fi
if [ "$1" = build ]; then rc="$(cat "$T/docker_rc" 2>/dev/null || echo 0)"; [ "$rc" != 0 ] && echo "COPY failed: file not found in build context: iptv-backend/requirements.txt" >&2; exit "$rc"; fi
exit 0'

# the tree the script runs from: a (possibly mutated) copy of branch_hygiene.sh next to the real scripts/
tree(){ rm -rf "${T:?}/tree"; mkdir -p "$T/tree"; cp "$BH0" "$T/tree/branch_hygiene.sh"; ln -sfn "$OQ/scripts" "$T/tree/scripts"; BH="$T/tree/branch_hygiene.sh"; }
setup(){
  rm -f "${T:?}/gd_flake_done"; rm -rf "${T:?}/home" "${T:?}/origin" "${T:?}/seed" "${T:?}/repos" "${T:?}/state" "${T:?}/report.md" "${T:?}"/*.log "${T:?}/docker_rc"
  mkdir -p "$HOME/overnight-queue/scripts" "$T/origin" "$T/seed" "$T/repos" "$STATE_DIR" "$HOME/android-sdk"
  printf 'import os, sys\nif os.path.exists(os.path.expanduser("~/mig_fail")):\n    print("MULTIPLE HEADS [0002, 0003]")\n    print("  ✗ revision 0002 declared twice")\n    sys.exit(1)\n' > "$HOME/overnight-queue/scripts/check_migrations.py"
  printf 'import os, sys\nif os.path.exists(os.path.expanduser("~/dep_fail")):\n    print("ModuleNotFoundError: No module named wanted_pkg")\n    sys.exit(1)\n' > "$HOME/overnight-queue/scripts/lib_dep_import_check.py"
  unset HYGIENE_MERGE_TARGET HYGIENE_FEATURE_BRANCH AUTO_MERGE_DEFAULT DRY_RUN KEEP_DAYS TEST_TIMEOUT OVN_GATE_DIAG OVN_GATE_DIAG_KEEP OVN_HYG_STREAK_ALERT
  export OVN_XDIST_REPOS=none
  tree
}
# mk <name> <kind>: py | web | gradle | shellbad | docker (svc/Dockerfile changed on the feature) | dockertoml (same + railway.toml naming svc/Dockerfile) | dockertomlother (railway.toml names another file)
mk(){
  local n="$1" kind="$2" o="$T/origin/$1.git" s="$T/seed/$1"
  git init -q --bare -b main "$o"; git clone -q "$o" "$s" 2>/dev/null
  ( cd "$s"; echo base > f.txt
    case "$kind" in
      none) :;;
      py) mkdir -p pkg; echo "def t(): pass" > pkg/test_x.py;;
      web) mkdir -p web; echo '{"scripts":{"build":"x","test":"y"}}' > web/package.json;;
      gradle) mkdir -p android; echo "rootProject.name='x'" > android/settings.gradle; printf '#!/bin/sh\nFL="NetworkModuleDispatcherTest > okhttp default of 5 calls per host hangs FAILED"\nif [ -f ../gradle_flake.flag ] && [ ! -f "$T/gd_flake_done" ]; then touch "$T/gd_flake_done"; echo "$FL"; echo "2215 tests completed, 1 failed"; exit 1; fi\nif [ -f ../gradle_flake_always.flag ]; then echo "$FL"; exit 1; fi\nif [ -f ../gradle_flake_mixed.flag ]; then echo "$FL"; echo "FooTest > bar FAILED"; exit 1; fi\nif [ -f ../gradle_red.flag ]; then echo "> Task :app:compileDebugKotlin"; echo "> Task :app:testDebugUnitTest FAILED"; echo "FooTest > bar FAILED"; echo "BazTest > qux with spaces FAILED"; echo "FAILURE: Build failed with an exception."; echo "Execution failed for task :app:testDebugUnitTest."; exit 1; fi\nexit 0\n' > android/gradlew; chmod +x android/gradlew;;
      shellbad) echo 'if then fi ((' > bad.sh;;
      docker) mkdir -p svc; echo "FROM scratch" > svc/Dockerfile;;
      dockertoml) mkdir -p svc; echo "FROM scratch" > svc/Dockerfile; printf '[build]\nbuilder = "DOCKERFILE"\ndockerfilePath = "svc/Dockerfile"\n' > railway.toml;;
      dockertomlother) mkdir -p svc other; echo "FROM scratch" > svc/Dockerfile; echo "FROM scratch" > other/Dockerfile; printf '[build]\ndockerfilePath = "other/Dockerfile"\n' > railway.toml;;
    esac
    git add -A; git commit -q -m base; git branch -M main; git push -q origin main
    git branch develop; git push -q origin develop
    git checkout -q -b overnight/feature; echo feat1 > feat1.txt; git add -A; git commit -q -m "feat: 1"
    case "$kind" in docker*) echo "RUN echo hi" >> svc/Dockerfile; git commit -qam "docker change";; esac
    git push -q origin overnight/feature
    git checkout -q develop; git branch claude/feature; git push -q origin claude/feature )
  git clone -q "$o" "$T/repos/$n" 2>/dev/null
  git -C "$T/repos/$n" config user.email t@t; git -C "$T/repos/$n" config user.name t
  [ "$kind" = py ] && { mkdir -p "$T/repos/$n/.venv/bin"; printf '#!/usr/bin/env bash\n%s\n' "$PYTEST_BODY" > "$T/repos/$n/.venv/bin/pytest"; chmod +x "$T/repos/$n/.venv/bin/pytest"; }
  return 0
}
flagfile(){ local n="$1" f="$2" sub="${3:-.}" s="$T/seed/$1"; ( cd "$s"; git checkout -q overnight/feature; mkdir -p "$sub"; echo 1 > "$sub/$f"; git add -A; git commit -q -m "flag $f"; git push -q origin overnight/feature; git checkout -q develop ); git -C "$T/repos/$n" fetch -q origin; }
sha(){ git -C "$T/origin/$1.git" rev-parse --verify -q "$2" 2>/dev/null; true; }
run(){ ( cd "$T" && PATH="$BIN:$PATH" bash "$BH" "$@" > "$OUT" 2>&1 ); echo $? > "$T/rc"; }
merged(){ git -C "$T/origin/$1.git" merge-base --is-ancestor "${3:-overnight/feature}" "${2:-develop}" && echo 1 || echo 0; }
flag(){ echo "$STATE_DIR/branch_hygiene_review_$1"; }
recs(){ ls "$STATE_DIR"/gate_fail_detail/*.json 2>/dev/null | head -${1:-50}; }
rec1(){ local f; f="$(ls -t "$STATE_DIR"/gate_fail_detail/*.json 2>/dev/null | head -1)"; [ -n "$f" ] && cat "$f"; }
jqe(){ rec1 | jq -r "$1" 2>/dev/null; }   # a field of the newest record
jqb(){ [ "$(rec1 | jq -e "$1" >/dev/null 2>&1 && echo 1 || echo 0)" = 1 ] && echo 1 || echo 0; }   # a jq boolean test on the newest record

want(){ [ -z "${QGD_ONLY:-}" ] && return 0; case " $QGD_ONLY " in *" $1 "*) return 0;; esac; return 1; }

# ============================ scenarios ============================
sc_pytest(){
  setup; mk app py; flagfile app red45.flag; d0="$(sha app develop)"; run "$T/repos/app"
  ok "pytest red: gate still FAILED, nothing merged, review flag written (result unchanged by the recorder)" "$([ "$(sha app develop)" = "$d0" ] && [ -f "$(flag app)" ] && [ "$(has $OUT 'gate FAILED')" = 1 ] && echo 1 || echo 0)"
  ok "pytest red: ONE record written, rolling gate_fail_last_app.json is the same content" "$([ "$(recs | wc -l | tr -d ' ')" = 1 ] && cmp -s "$(recs)" "$STATE_DIR/gate_fail_last_app.json" && echo 1 || echo 0)"
  ok "pytest red: step=pytest exit_code=1 schema=1 repo=app lane=overnight/feature" "$([ "$(jqe .step)" = pytest ] && [ "$(jqe .exit_code)" = 1 ] && [ "$(jqe .schema)" = 1 ] && [ "$(jqe .repo)" = app ] && [ "$(jqe .lane)" = overnight/feature ] && echo 1 || echo 0)"
  ok "pytest red: 46 failures found, ids capped at 40, first id is the plain test id (no ' - msg', no FAILED prefix)" "$([ "$(jqe '.failing_ids|length')" = 40 ] && [ "$(jqe .failing_ids_total)" = 46 ] && [ "$(jqe '.failing_ids[0]')" = "tests/test_m.py::test_n1" ] && echo 1 || echo 0)"
  ok "pytest red: tail is the LAST 30 output lines (starts at noise 12, ends with the summary)" "$([ "$(jqe '.tail|length')" = 30 ] && [ "$(jqe '.tail[0]')" = "noise line 12" ] && [ "$(jqe '.tail[-1]')" = "45 failed, 1 error in 3.2s" ] && echo 1 || echo 0)"
  ok "pytest red: tip is a 40-hex commit of the gated tree, duration is a number, ts_local has the log format" "$([ "$(jqb '(.tip|test("^[0-9a-f]{40}$")) and (.duration_s|type)=="number" and (.ts_local|test("^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9:]{8}$"))')" = 1 ] && git -C "$T/repos/app" cat-file -e "$(jqe .tip)^{commit}" 2>/dev/null && echo 1 || echo 0)"
  ok "pytest red: timeout_hit/infra flags false for an ordinary assertion failure" "$([ "$(jqb '.timeout_hit==false and .infra_hit==false and .infra_red==false')" = 1 ] && echo 1 || echo 0)"
  setup; mk app py; flagfile app red1.flag; run "$T/repos/app"
  ok "pytest red (1 id): ids=[that id], total 1" "$([ "$(jqe '.failing_ids|join(",")')" = "tests/test_a.py::test_one" ] && [ "$(jqe .failing_ids_total)" = 1 ] && echo 1 || echo 0)"
}
sc_green(){
  setup; mk app py; run "$T/repos/app"
  ok "green gate: merged and NO record and no rolling file" "$([ "$(merged app develop)" = 1 ] && [ -z "$(recs)" ] && [ ! -e "$STATE_DIR/gate_fail_last_app.json" ] && echo 1 || echo 0)"
  setup; mk app none; run "$T/repos/app"
  ok "nothing to gate (run_gate rc 2): flagged as before, but no failure record" "$([ -f "$(flag app)" ] && [ -z "$(recs)" ] && [ "$(has $OUT 'gate FAILED')" = 0 ] && echo 1 || echo 0)"
}
sc_migration(){
  setup; mk app py; : > "$HOME/mig_fail"; run "$T/repos/app"
  ok "migration safety red: step name, exit code 1, the checker's own output in the tail, gate FAILED, nothing merged" "$([ "$(jqe .step)" = "migration safety" ] && [ "$(jqe .exit_code)" = 1 ] && [ "$(jqb '.tail|map(select(test("MULTIPLE HEADS")))|length>0')" = 1 ] && [ "$(merged app develop)" = 0 ] && [ "$(has $OUT 'MIGRATION SAFETY FAILED')" = 1 ] && echo 1 || echo 0)"
  rm -f "$HOME/mig_fail"
  setup; mk app py; : > "$HOME/dep_fail"; run "$T/repos/app"
  ok "dep-import gate red: step name + the import error in the tail" "$([ "$(jqe .step)" = "dep import gate" ] && [ "$(jqb '.tail|map(select(test("wanted_pkg")))|length>0')" = 1 ] && [ "$(merged app develop)" = 0 ] && echo 1 || echo 0)"
  rm -f "$HOME/dep_fail"
}
sc_web(){
  setup; mk app web; flagfile app test_red.flag web; run "$T/repos/app"
  ok "vitest red: step, ANSI-stripped de-duplicated FAIL ids, subdir in context? (ids only), nothing merged" "$([ "$(jqe .step)" = "vitest (npm test)" ] && [ "$(jqe '.failing_ids|join("|")')" = "src/a.test.ts > suite > case one|src/b.test.ts > other > case two" ] && [ "$(merged app develop)" = 0 ] && echo 1 || echo 0)"
  ok "vitest red: the npm test stdout still reaches the log (unchanged streaming)" "$([ "$(has $OUT 'Test Files  2 failed')" = 1 ] && echo 1 || echo 0)"
  OVN_GATE_EXTRACT=off; export OVN_GATE_EXTRACT   # the old shell patterns are the fallback and must keep working on vitest FAIL rows
  setup; mk app web; flagfile app test_red.flag web; run "$T/repos/app"
  ok "vitest red with the extractor off: the old FAIL-row patterns still give the de-duplicated ids" "$([ "$(jqe '.failing_ids|join("|")')" = "src/a.test.ts > suite > case one|src/b.test.ts > other > case two" ] && echo 1 || echo 0)"
  unset OVN_GATE_EXTRACT
  setup; mk app web; flagfile app build_red.flag web; run "$T/repos/app"
  ok "npm build red: step 'npm build', exit code 2 from the build, compiler line in the tail" "$([ "$(jqe .step)" = "npm build" ] && [ "$(jqe .exit_code)" = 2 ] && [ "$(jqb '.tail|map(select(test("TS2345")))|length>0')" = 1 ] && echo 1 || echo 0)"
}
sc_vitestreal(){   # q-ts-recorder: REAL vitest 1.6.1 output (the 12-02 iptv_apps gate log; stderr captured separately by the gate)
  setup; mk app web; flagfile app real_vitest.flag web; run "$T/repos/app"
  ok "vitest real stdout (12-02 iptv_apps log): ids hold the failing test, first_error is the assertion message, not empty" "$([ "$(jqe .step)" = "vitest (npm test)" ] && [ "$(jqe '.failing_ids|length')" = 1 ] && [ "$(jqe '.failing_ids[0]|test("strayLocaleFiles.test.ts > i18n directory hygiene > has no files")')" = true ] && [ "$(jqe '.first_error|test("documentLanguage.ts")')" = true ] && echo 1 || echo 0)"
  ok "vitest real stdout: the log line keeps ids=[1] and names the id (top=)" "$(grep -q 'gate-fail step="vitest (npm test)" ids=\[1\] top="src/i18n/__tests__/strayLocaleFiles.test.ts > ' "$OUT" && echo 1 || echo 0)"
  setup; mk app web; flagfile app real_vitest_err.flag web; run "$T/repos/app"
  [ -n "${QGD_DEBUG:-}" ] && rec1 >&2
  ok "vitest stderr summary reaches the record: FAIL ids + the file-level load failure, first_error from stderr/stdout" "$([ "$(jqe '.failing_ids|map(select(.=="src/b.test.ts"))|length')" = 1 ] && [ "$(jqe '.failing_ids|map(select(.=="src/a.test.ts > suite > slow"))|length')" = 1 ] && [ "$(jqe '.first_error|length>0')" = true ] && echo 1 || echo 0)"
  ok "vitest stderr is NOT streamed into the gate log (unchanged log content)" "$([ "$(has $OUT 'Failed Tests 2')" = 0 ] && [ "$(has $OUT 'Test Files')" = 1 ] && echo 1 || echo 0)"
  setup; mk app web; flagfile app real_cov.flag web; run "$T/repos/app"
  ok "coverage threshold failure (stderr ERROR line): id coverage:functions 50%<100%, first_error is the ERROR line" "$([ "$(jqe '.failing_ids[0]')" = "coverage:functions 50%<100%" ] && [ "$(jqe '.first_error|test("does not meet global threshold")')" = true ] && echo 1 || echo 0)"
  OVN_GATE_EXTRACT=off; export OVN_GATE_EXTRACT
  setup; mk app web; flagfile app real_vitest.flag web; run "$T/repos/app"
  ok "OVN_GATE_EXTRACT=off restores the old (empty) result" "$([ "$(jqe '.failing_ids|length')" = 0 ] && echo 1 || echo 0)"
  unset OVN_GATE_EXTRACT
}
sc_gradle(){
  setup; mk app gradle; flagfile app gradle_red.flag; run "$T/repos/app"
  ok "gradle red: step, failing test names (task/FAILURE lines excluded), nothing merged" "$([ "$(jqe .step)" = "gradle test" ] && [ "$(jqe '.failing_ids|join("|")')" = "FooTest > bar|BazTest > qux with spaces" ] && [ "$(merged app develop)" = 0 ] && echo 1 || echo 0)"
}
sc_shell(){
  setup; mk app shellbad; run "$T/repos/app"
  ok "bash -n red: step 'bash -n', exit code 2, the offending file in the context" "$([ "$(jqe .step)" = "bash -n" ] && [ "$(jqe .exit_code)" = 2 ] && [ "$(jqe .docker_context)" = "file=bad.sh" ] && echo 1 || echo 0)"
}
sc_docker(){
  setup; mk app dockertoml; echo 3 > "$T/docker_rc"; run "$T/repos/app"
  ok "docker red (rc 3, railway.toml names svc/Dockerfile): step, exit_code 3, root context + -f svc/Dockerfile recorded, build error in the tail" "$([ "$(jqe .step)" = "docker build" ] && [ "$(jqe .exit_code)" = 3 ] && [ "$(jqe .docker_context)" = "context=. dockerfile=svc/Dockerfile" ] && [ "$(jqb '.tail|map(select(test("COPY failed")))|length>0')" = 1 ] && [ "$(merged app develop)" = 0 ] && echo 1 || echo 0)"
  setup; mk app docker; echo 1 > "$T/docker_rc"; run "$T/repos/app"
  ok "docker red (no railway.toml): own-dir context recorded" "$([ "$(jqe .docker_context)" = "context=svc dockerfile=Dockerfile" ] && echo 1 || echo 0)"
  setup; mk app docker; echo 124 > "$T/docker_rc"; run "$T/repos/app"
  ok "docker rc 124: exit_code 124 and timeout_hit true" "$([ "$(jqe .exit_code)" = 124 ] && [ "$(jqe .timeout_hit)" = true ] && echo 1 || echo 0)"
}
sc_nowrite(){
  # recorder failure must not change the gate result: compare against a run with the recorder off
  setup; mk app py; flagfile app red45.flag; d0="$(sha app develop)"; OVN_GATE_DIAG=off run "$T/repos/app"
  base_rc="$(cat "$T/rc")"; base_flag="$([ -f "$(flag app)" ] && echo 1 || echo 0)"; base_fail="$(has $OUT 'gate FAILED (build/tests red)')"; base_lines="$(grep -v "gate-fail step" "$OUT" | grep -c .)"
  ok "OVN_GATE_DIAG=off: no state/gate_fail_detail at all, gate still red (kill switch)" "$([ ! -e "$STATE_DIR/gate_fail_detail" ] && [ ! -e "$STATE_DIR/gate_fail_last_app.json" ] && [ "$base_fail" = 1 ] && [ "$(sha app develop)" = "$d0" ] && echo 1 || echo 0)"
  # (a) state/gate_fail_detail is a regular FILE: mkdir -p fails
  setup; mk app py; flagfile app red45.flag; printf 'not a dir\n' > "$STATE_DIR/gate_fail_detail"; d0="$(sha app develop)"; run "$T/repos/app"
  ok "recorder cannot create its dir: same rc, same flag, same 'gate FAILED' line, same develop sha, script ran to the end" "$([ "$(cat $T/rc)" = "$base_rc" ] && [ "$([ -f "$(flag app)" ] && echo 1 || echo 0)" = "$base_flag" ] && [ "$(has $OUT 'gate FAILED (build/tests red)')" = "$base_fail" ] && [ "$(sha app develop)" = "$d0" ] && [ "$(grep -v "gate-fail step" "$OUT" | grep -c .)" = "$base_lines" ] && [ "$(has $REPORT_FILE 'needs review')" = 1 ] && echo 1 || echo 0)"
  # (b) read-only directory (skipped as root: chmod does not stop root)
  if [ "$(id -u)" != 0 ]; then
    setup; mk app py; flagfile app red45.flag; mkdir -p "$STATE_DIR/gate_fail_detail"; chmod 555 "$STATE_DIR/gate_fail_detail"; run "$T/repos/app"
    ok "read-only gate_fail_detail dir: gate result unchanged, no record, script finished" "$([ "$(cat $T/rc)" = "$base_rc" ] && [ -f "$(flag app)" ] && [ "$(has $OUT 'gate FAILED (build/tests red)')" = 1 ] && [ -z "$(recs)" ] && [ "$(has $REPORT_FILE 'needs review')" = 1 ] && echo 1 || echo 0)"
    chmod 755 "$STATE_DIR/gate_fail_detail"
  fi
  # (c) a green pass is untouched by a broken recorder dir, and still merges
  setup; mk app py; printf 'x\n' > "$STATE_DIR/gate_fail_detail"; run "$T/repos/app"
  ok "broken recorder dir + green gate: still merges" "$([ "$(merged app develop)" = 1 ] && echo 1 || echo 0)"
  # (d) DRY_RUN never writes
  setup; mk app py; flagfile app red45.flag; DRY_RUN=1 run "$T/repos/app"
  ok "DRY_RUN=1 writes no failure record" "$([ -z "$(recs)" ] && echo 1 || echo 0)"
}
sc_rotate(){
  setup; mk app py; flagfile app red1.flag; export OVN_GATE_DIAG_KEEP=3
  for i in 1 2 3 4 5; do run "$T/repos/app"; sleep 1; done
  ok "rotation: OVN_GATE_DIAG_KEEP=3 keeps the 3 newest of 5 records" "$([ "$(recs | wc -l | tr -d ' ')" = 3 ] && echo 1 || echo 0)"
  unset OVN_GATE_DIAG_KEEP
}
sc_report(){
  setup; mk app py; flagfile app red45.flag; run "$T/repos/app"
  # make a log the red report understands (the real log is the cron log; here the run's own stdout has the same lines)
  cp "$OUT" "$T/bh.log"
  python3 "$REDRPT" --log "$T/bh.log" --records "$STATE_DIR" > "$T/rpt.txt" 2>&1
  ok "red report: prints the cause line from the record (step, exit, duration, tip) and the failing ids" "$([ "$(has $T/rpt.txt 'cause (gate_fail_detail')" = 1 ] && [ "$(has $T/rpt.txt 'step=pytest exit=1')" = 1 ] && [ "$(has $T/rpt.txt 'failing ids (40 of 46)')" = 1 ] && [ "$(has $T/rpt.txt '| 45 failed, 1 error in 3.2s')" = 1 ] && echo 1 || echo 0)"
  python3 "$REDRPT" --log "$T/bh.log" --records none > "$T/rpt0.txt" 2>&1
  ok "red report: --records none falls back to the old log-only output (no cause from a record, old first-failure line still there)" "$([ "$(has $T/rpt0.txt 'no gate_fail_detail record')" = 1 ] && [ "$(has $T/rpt0.txt 'first-failure ids (cause)')" = 1 ] && [ "$(has $T/rpt0.txt 'step=pytest')" = 0 ] && echo 1 || echo 0)"
  python3 "$REDRPT" --log "$T/bh.log" --records "$T/nonexistent" > "$T/rpt1.txt" 2>&1
  ok "red report: missing records dir = old behaviour, exit 0" "$([ "$?" = 0 ] && [ "$(has $T/rpt1.txt 'RED ')" = 1 ] && echo 1 || echo 0)"
  mkdir -p "$T/rec2/gate_fail_detail"; printf '{not json' > "$T/rec2/gate_fail_detail/junk.json"; printf '[1,2]' > "$T/rec2/gate_fail_detail/arr.json"
  python3 "$REDRPT" --log "$T/bh.log" --records "$T/rec2" > "$T/rpt2.txt" 2>&1
  ok "red report: corrupt / foreign json files are skipped, not fatal" "$([ "$?" = 0 ] && [ "$(has $T/rpt2.txt 'no gate_fail_detail record')" = 1 ] && echo 1 || echo 0)"
  # a record from ANOTHER repo or outside the streak window is not attributed
  mkdir -p "$T/rec3/gate_fail_detail"; ts="$(sed -nE 's/^\[branch-hygiene ([0-9-]+ [0-9:]+)\].*=== app .*/\1/p' "$T/bh.log" | head -1)"
  printf '{"repo":"other","ts_local":"%s","step":"pytest","lane":"overnight/feature"}' "$ts" > "$T/rec3/gate_fail_detail/other.json"
  printf '{"repo":"app","ts_local":"1999-01-01 00:00:00","step":"pytest","lane":"overnight/feature"}' > "$T/rec3/gate_fail_detail/old.json"
  python3 "$REDRPT" --log "$T/bh.log" --records "$T/rec3" > "$T/rpt3.txt" 2>&1
  ok "red report: another repo's record and a record outside the streak window are not attributed" "$([ "$(has $T/rpt3.txt 'no gate_fail_detail record')" = 1 ] && echo 1 || echo 0)"
  python3 "$REDRPT" --log "$T/bh.log" --records "$STATE_DIR" --json > "$T/rpt.json" 2>&1
  ok "red report --json carries the cause" "$([ "$(jq -r '.streaks[0].cause.first.step' "$T/rpt.json" 2>/dev/null)" = pytest ] && echo 1 || echo 0)"
}
# item 2: the 11-30 Docker-context fix (a Dockerfile named by railway.toml dockerfilePath builds from the REPO ROOT with -f <rel>; any other Dockerfile from its own dir)
sc_dockerctx(){
  setup; mk app dockertoml; run "$T/repos/app"
  local l; l="$(grep '^docker cwd=' "$T/docker.log" | grep ' args=build ' | head -1)"
  ok "railway.toml dockerfilePath=svc/Dockerfile: docker build runs from the repo (worktree) root - the dir holding railway.toml and svc/ - with -f svc/Dockerfile and context '.'" "$(case "$l" in *"has_railway=1 args=build -t hygiene-gate-app-"*" -f svc/Dockerfile ."*) echo 1;; *) echo 0;; esac)"
  ok "railway.toml case: the cwd is the worktree root (hygiene-app.*), NOT svc" "$(case "$l" in "docker cwd=hygiene-app."*) echo 1;; *) echo 0;; esac)"
  ok "railway.toml case: the gate passes (stub rc 0) and merges" "$([ "$(merged app develop)" = 1 ] && echo 1 || echo 0)"
  setup; mk app docker; run "$T/repos/app"
  l="$(grep '^docker cwd=' "$T/docker.log" | grep ' args=build ' | head -1)"
  ok "no railway.toml: the changed Dockerfile builds from its OWN dir (cwd svc, -f Dockerfile, no railway.toml there)" "$(case "$l" in "docker cwd=svc has_railway=0 args=build -t hygiene-gate-app-"*" -f Dockerfile ."*) echo 1;; *) echo 0;; esac)"
  setup; mk app dockertomlother; run "$T/repos/app"
  l="$(grep '^docker cwd=' "$T/docker.log" | grep ' args=build ' | head -1)"
  ok "railway.toml names a DIFFERENT Dockerfile (other/Dockerfile): svc/Dockerfile still builds from its own dir" "$(case "$l" in "docker cwd=svc "*" -f Dockerfile ."*) echo 1;; *) echo 0;; esac)"
  setup; mk app dockertoml; printf '[build]\ndockerfilePath="svc/Dockerfile"\n' > "$T/seed/app/railway.toml"; ( cd "$T/seed/app" && git checkout -q overnight/feature && git add -A && git commit -q -m "toml nospace" && git push -q origin overnight/feature && git checkout -q develop ); git -C "$T/repos/app" fetch -q origin; run "$T/repos/app"
  l="$(grep '^docker cwd=' "$T/docker.log" | grep ' args=build ' | head -1)"
  ok "dockerfilePath=\"..\" without spaces around = is still recognised (root context)" "$(case "$l" in *" -f svc/Dockerfile ."*) echo 1;; *) echo 0;; esac)"
  setup; mk app dockertoml; ( cd "$T/seed/app" && git checkout -q overnight/feature && printf '[build]\n# dockerfilePath = "svc/Dockerfile"\n' > railway.toml && git add -A && git commit -q -m "toml commented" && git push -q origin overnight/feature && git checkout -q develop ); git -C "$T/repos/app" fetch -q origin; run "$T/repos/app"
  l="$(grep '^docker cwd=' "$T/docker.log" | grep ' args=build ' | head -1)"
  ok "a COMMENTED-OUT dockerfilePath does not switch to the root context" "$(case "$l" in "docker cwd=svc "*) echo 1;; *) echo 0;; esac)"
}

sc_capture(){
  setup; mk app py; flagfile app red45.flag; run "$T/repos/app"
  ok "capture: state/gate_failures.jsonl has ONE line with runner, rc, head_sha, ids UNCAPPED (46 > the record's 40), first_error" "$([ "$(wc -l < "$STATE_DIR/gate_failures.jsonl" | tr -d ' ')" = 1 ] && [ "$(jq -r '.runner' "$STATE_DIR/gate_failures.jsonl")" = pytest ] && [ "$(jq -r '.rc' "$STATE_DIR/gate_failures.jsonl")" = 1 ] && [ "$(jq -r '.failing_ids|length' "$STATE_DIR/gate_failures.jsonl")" = 46 ] && [ "$(jq -r '.head_sha|length' "$STATE_DIR/gate_failures.jsonl")" = 40 ] && echo 1 || echo 0)"
  ok "capture: the log carries the gate-fail summary line (step, ids=[46], log path) BEFORE the capped narrative" "$(grep -q 'gate-fail step="pytest" ids=\[46\]' "$OUT" && [ "$(grep -n 'gate-fail step' "$OUT" | head -1 | cut -d: -f1)" -lt "$(grep -n 'gate FAILED' "$OUT" | head -1 | cut -d: -f1)" ] && echo 1 || echo 0)"
  lp="$(jq -r '.log_path' "$STATE_DIR/gate_failures.jsonl")"
  ok "capture: the COMPLETE failing output is kept (logs/hygiene_gate/failed/*.rc1.log has all 85+ lines and the first FAILED id) and the record points at it" "$([ -f "$lp" ] && [ "$(grep -c . "$lp")" -ge 85 ] && grep -q 'test_n1 - AssertionError' "$lp" && case "$lp" in */failed/*.pytest.rc1.log) true;; *) false;; esac && [ "$(jqe .log_path)" = "$lp" ] && echo 1 || echo 0)"
  ok "capture: first_error is the first error-looking line of the output" "$([ "$(jq -r '.first_error' "$STATE_DIR/gate_failures.jsonl" | grep -c .)" = 1 ] && echo 1 || echo 0)"
  setup; mk app py; run "$T/repos/app"
  ok "capture: a green gate writes no gate_failures.jsonl" "$([ ! -e "$STATE_DIR/gate_failures.jsonl" ] && echo 1 || echo 0)"
  setup; mk app py; flagfile app red45.flag; OVN_GATE_DIAG=off run "$T/repos/app"
  ok "capture: OVN_GATE_DIAG=off: no jsonl, no summary line, no kept output" "$([ ! -e "$STATE_DIR/gate_failures.jsonl" ] && [ "$(has $OUT 'gate-fail step')" = 0 ] && echo 1 || echo 0)"
}
sc_flake(){
  setup; mk app gradle; flagfile app gradle_flake.flag; d0="$(sha app develop)"; run "$T/repos/app"
  ok "flake SHADOW (default): the known flake triggers ONE rerun, the rerun passes, but the red result STANDS (not merged, flagged); journal row" "$([ "$(has $OUT 'gate-flake: every failing id is a known flake')" = 1 ] && [ "$(has $OUT 'gate-flake-passed')" = 1 ] && [ "$(sha app develop)" = "$d0" ] && [ -f "$(flag app)" ] && grep -q 'mode=shadow flake-passed' "$STATE_DIR/gate_flake.log" && echo 1 || echo 0)"
  ok "flake: the record marks flake_match=known-flake and the gradle ids are the test name" "$([ "$(jq -r '.flake_match' "$STATE_DIR/gate_failures.jsonl" | head -1)" = known-flake ] && [ "$(jq -r '.failing_ids[0]' "$STATE_DIR/gate_failures.jsonl" | head -1)" = "NetworkModuleDispatcherTest > okhttp default of 5 calls per host hangs" ] && echo 1 || echo 0)"
  setup; mk app gradle; flagfile app gradle_flake.flag; d0="$(sha app develop)"; OVN_GATE_FLAKE_RERUN=enforce run "$T/repos/app"
  ok "flake ENFORCE: the passing rerun turns the gate green and the branch merges" "$([ "$(merged app develop)" = 1 ] && [ ! -f "$(flag app)" ] && echo 1 || echo 0)"
  setup; mk app gradle; flagfile app gradle_flake_always.flag; OVN_GATE_FLAKE_RERUN=enforce run "$T/repos/app"
  ok "flake ENFORCE: a flake that fails again on the rerun stays RED" "$([ "$(has $OUT 'gate-flake-rerun-failed')" = 1 ] && [ "$(merged app develop)" = 0 ] && [ -f "$(flag app)" ] && echo 1 || echo 0)"
  setup; mk app gradle; flagfile app gradle_flake_mixed.flag; OVN_GATE_FLAKE_RERUN=enforce run "$T/repos/app"
  ok "flake ENFORCE: the flake id plus ANOTHER failing test = no rerun, red" "$([ "$(has $OUT 'gate-flake:')" = 0 ] && [ "$(merged app develop)" = 0 ] && echo 1 || echo 0)"
  setup; mk app gradle; flagfile app gradle_red.flag; OVN_GATE_FLAKE_RERUN=enforce run "$T/repos/app"
  ok "flake ENFORCE: an ordinary red gradle gate is never rerun" "$([ "$(has $OUT 'gate-flake:')" = 0 ] && [ "$(merged app develop)" = 0 ] && echo 1 || echo 0)"
  setup; mk app gradle; flagfile app gradle_flake.flag; OVN_GATE_FLAKE_RERUN=off run "$T/repos/app"
  ok "flake off: no rerun, no journal" "$([ "$(has $OUT 'gate-flake')" = 0 ] && [ ! -e "$STATE_DIR/gate_flake.log" ] && echo 1 || echo 0)"
  setup; mk app py; flagfile app red1.flag; printf '^tests/test_a.py\n' > "$STATE_DIR/known_flakes.txt"; OVN_GATE_FLAKE_RERUN=enforce run "$T/repos/app"
  ok "flake: a failing PYTEST gate (even with its id in the table) is never treated as a flake (table is gradle-only)" "$([ "$(has $OUT 'gate-flake')" = 0 ] && echo 1 || echo 0)"
  setup; mk app gradle; flagfile app gradle_flake.flag; printf '# only this one\n^SomeOtherTest > \n' > "$STATE_DIR/known_flakes.txt"; OVN_GATE_FLAKE_RERUN=enforce run "$T/repos/app"
  ok "flake: state/known_flakes.txt replaces the default table (NetworkModuleDispatcherTest no longer listed -> no rerun)" "$([ "$(has $OUT 'gate-flake:')" = 0 ] && echo 1 || echo 0)"
}
sc_redact(){
  setup; mk app py; flagfile app secret.flag; run "$T/repos/app"
  rj="$(rec1)"; lp="$(jq -r '.log_path' "$STATE_DIR/gate_failures.jsonl" 2>/dev/null)"
  allout="$rj
$(cat "$STATE_DIR/gate_failures.jsonl" 2>/dev/null)
$(cat "$lp" 2>/dev/null)
$(grep 'gate-fail step' "$OUT")"
  leak=0; for sec in ghp_abcdefghijkl abcdef0123456789abcdef pa55w0rd hunter2xyz sk-proj-abcdefghij 'top secret value'; do case "$allout" in *"$sec"*) leak=1; echo "  LEAK: $sec";; esac; done
  ok "redaction: no token / Bearer / url password / password= / api key / quoted secret survives in the record, gate_failures.jsonl, the kept log copy or the summary line" "$([ "$leak" = 0 ] && [ "$(printf '%s' "$rj" | grep -c 'REDACTED')" -ge 1 ] && echo 1 || echo 0)"
  ok "redaction: the failing test id and the assertion text are still recorded (only the secret value goes)" "$([ "$(jqe '.failing_ids[0]')" = "tests/test_s.py::test_x" ] && [ -s "$lp" ] && grep -q 'FAILED tests/test_s.py::test_x' "$lp" && echo 1 || echo 0)"
}
sc_hostile(){
  setup; mk app py; flagfile app hostile.flag; d0="$(sha app develop)"; run "$T/repos/app"
  ok "hostile ids (quotes, backslash, unicode, invalid UTF-8, NUL): the gate still ends red, nothing merged" "$([ "$(sha app develop)" = "$d0" ] && [ -f "$(flag app)" ] && [ "$(has $OUT 'gate FAILED')" = 1 ] && echo 1 || echo 0)"
  ok "hostile ids: the record, the rolling file and every gate_failures.jsonl line are valid JSON" "$([ "$(recs | wc -l | tr -d ' ')" = 1 ] && jq -e . "$(recs)" >/dev/null 2>&1 && jq -e . "$STATE_DIR/gate_fail_last_app.json" >/dev/null 2>&1 && [ "$(jq -c . "$STATE_DIR/gate_failures.jsonl" 2>/dev/null | wc -l | tr -d ' ')" = "$(wc -l < "$STATE_DIR/gate_failures.jsonl" | tr -d ' ')" ] && echo 1 || echo 0)"
  ok "hostile ids: the backslash id and the quote id survive byte-exact" "$([ "$(jqe '.failing_ids[0]')" = 'tests/test_h.py::test_q["a\b"]' ] && [ "$(jqe '.failing_ids[1]')" = "tests/test_h.py::test_q['it\"s']" ] && echo 1 || echo 0)"
  ok "hostile ids: the report still reads the record" "$(python3 "$REDRPT" --log "$OUT" --records "$STATE_DIR" > "$T/rpt_h.txt" 2>&1; echo $? | grep -qx 0 && echo 1 || echo 0)"
}
sc_sinkfull(){
  # a build step whose stdout is a REGULAR FILE with a tiny size limit dies (SIGXFSZ, like ENOSPC) - the recorder must never be what makes a green build red
  setup; mk web web; flagfile web big_build.flag web; run "$T/repos/web"
  ok "big npm build output with a size-limited file sink: the build is NOT turned red by the recorder (merged)" "$([ "$(merged web develop)" = 1 ] && [ ! -f "$(flag web)" ] && echo 1 || echo 0)"
  setup; mk app docker; echo 0 > "$T/docker_rc"; : > "$T/docker_big"; run "$T/repos/app"
  ok "big docker build output with a size-limited file sink: the build is NOT turned red by the recorder (merged)" "$([ "$(merged app develop)" = 1 ] && [ ! -f "$(flag app)" ] && echo 1 || echo 0)"
  rm -f "$T/docker_big"
}
sc_reportbad(){
  setup; mk app py; flagfile app red1.flag; run "$T/repos/app"
  cp "$OUT" "$T/bh_b.log"; mkdir -p "$T/rb/gate_fail_detail"
  printf '{"repo":"app","ts_local":5,"lane":"overnight/feature"}\n' > "$T/rb/gate_fail_detail/a.json"
  printf '{"repo":"app","ts_local":"2099-01-01 00:00:00","step":["x"],"failing_ids":[1,2],"tail":"abc","tip":5,"exit_code":"x"}\n' > "$T/rb/gate_fail_detail/b.json"
  printf '{"repo":["a"],"ts_local":"2026-12-01 10:01:00"}\n' > "$T/rb/gate_fail_detail/c.json"
  cp "$(recs)" "$T/rb/gate_fail_detail/good.json"
  python3 "$REDRPT" --log "$T/bh_b.log" --records "$T/rb" > "$T/rpt_b.txt" 2>&1; rcb=$?
  ok "red report: type-malformed records (ts_local a number, step a list, ids not strings) are skipped, not fatal, and the good record is still used" "$([ "$rcb" = 0 ] && [ "$(has $T/rpt_b.txt 'cause (gate_fail_detail')" = 1 ] && [ "$(has $T/rpt_b.txt Traceback)" = 0 ] && echo 1 || echo 0)"
}
# ============================ run ============================
ALL="pytest green migration web vitestreal gradle shell docker nowrite rotate report dockerctx capture flake redact hostile sinkfull reportbad"
for s in $ALL; do want "$s" && "sc_$s"; done

# ============================ mutation driver ============================
# mut <name> <scenarios...> -- <python expression editing the string s (the file text)>: apply to a copy, require at least one of the scenarios to report a failure
nmut=0; nkilled=0; survivors=""
mut(){
  local name="$1"; shift; local scs=""; while [ "$1" != "--" ]; do scs="$scs $1"; shift; done; shift
  local code="$1" mf="$T/mutant_bh.sh" before r
  if [ -n "${QGD_MUT_ONLY:-}" ]; then local g hit=0; for g in $QGD_MUT_ONLY; do case "$name" in $g) hit=1;; esac; done; [ "$hit" = 1 ] || return 0; fi   # QGD_MUT_ONLY="M03* M04*": run only those mutants
  python3 - "$BH0" "$mf" "$code" <<'PY' || { echo "  MUTANT $name: could not be applied (anchor moved?)"; fail=$((fail+1)); return 0; }
import sys
src, dst, code = sys.argv[1:4]
s = open(src).read(); o = s
ns = {"s": s}
exec(code, ns)
if ns["s"] == o:
    sys.exit(3)
open(dst, "w").write(ns["s"])
PY
  nmut=$((nmut+1)); before=$fail
  r="$(QGD_BH="$mf" QGD_ONLY="${scs# }" QGD_MUTANTS=0 TMPDIR="${TMPDIR:-}" bash "$0" 2>&1)"
  if printf '%s\n' "$r" | grep -q '^  FAIL'; then nkilled=$((nkilled+1)); else survivors="$survivors $name"; echo "  SURVIVED mutant: $name"; fail=$((fail+1)); fi
}
if [ "${QGD_MUTANTS:-0}" = 1 ]; then
  mut M01-wrapper-loses-rc nowrite pytest -- 's=s.replace("  return \"$_rg_rc\"\n}","  return 0\n}",1)'
  mut M02-recorder-never-called pytest migration -- 's=s.replace("    ( hyg_gate_record \"${1:-}\" \"${2:-}\" \"$_rg_rc\" ) >/dev/null 2>&1 || true\n","    :\n",1)'
  mut M03-ids-not-capped pytest -- 's=s.replace("| .[:40]),","),",1)'
  mut M04-tail-not-30 pytest -- 's=s.replace("| tail -n 30 | tr -d","| tail -n 50 | tr -d",1).replace("| .[-30:])}","| .)}",1)'
  mut M05-recorder-exits-script nowrite -- 's=s.replace("( hyg_gate_record \"${1:-}\" \"${2:-}\" \"$_rg_rc\" ) >/dev/null 2>&1 || true","hyg_gate_record \"${1:-}\" \"${2:-}\" \"$_rg_rc\"",1).replace("d=\"$sd/gate_fail_detail\"; mkdir -p \"$d\" 2>/dev/null || return 0","d=\"$sd/gate_fail_detail\"; mkdir -p \"$d\" 2>/dev/null || exit 7",1)'
  mut M06-recorder-flips-rc nowrite -- 's=s.replace("( hyg_gate_record \"${1:-}\" \"${2:-}\" \"$_rg_rc\" ) >/dev/null 2>&1 || true","( hyg_gate_record \"${1:-}\" \"${2:-}\" \"$_rg_rc\" ) >/dev/null 2>&1 || _rg_rc=0",1).replace("  [ -d \"$d\" ] && [ -w \"$d\" ] || return 0\n","  [ -d \"$d\" ] && [ -w \"$d\" ] || return 9\n",1)'
  mut M07-no-rotation rotate -- 's=s.replace("tail -n +$((keep + 1))","tail -n +$((keep + 100000))",1)'
  mut M08-no-rolling-file pytest -- 's=s.replace("  cp -f \"$f\" \"$sd/gate_fail_last_${name}.json\" 2>/dev/null || true\n","",1)'
  mut M09-record-on-success green -- 's=s.replace("if [ \"$_rg_rc\" -ne 0 ] && [ \"$_rg_rc\" -ne 2 ]; then\n    if","if true; then\n    if",1)'
  mut M10-record-on-rc2 green -- 's=s.replace("if [ \"$_rg_rc\" -ne 0 ] && [ \"$_rg_rc\" -ne 2 ]; then\n    if","if [ \"$_rg_rc\" -ne 0 ]; then\n    if",1)'
  mut M11-vitest-ids-broken web -- 's=s.replace("sed -nE \x27s/^[[:space:]]*FAIL[[:space:]]+//p\x27","sed -nE \x27s/^[[:space:]]*FAILX[[:space:]]+//p\x27",1)'
  mut M12-gradle-keeps-task-lines gradle -- 's=s.replace("grep -avE \x27^(> Task|FAILURE|Execution failed)\x27 | ","",1)'
  mut M13-docker-context-lost docker -- 's=s.replace("\"context=${_dcx:-.} dockerfile=$_df_arg\"","\"\"",1)'
  mut M14-no-ansi-strip web -- 's=s.replace("sed \"s/${esc}\\[[0-9;]*[A-Za-z]//g\" \"$f\" 2>/dev/null | sed -nE","cat \"$f\" 2>/dev/null | sed -nE",1)'
  mut M15-migration-output-discarded migration -- 's=s.replace("python3 \"$HOME/overnight-queue/scripts/check_migrations.py\" \"$dir\" >\"$_mo\" 2>&1; _mrc=$?","python3 \"$HOME/overnight-queue/scripts/check_migrations.py\" \"$dir\" >/dev/null 2>&1; _mrc=$?",1)'
  mut M16-pytest-ids-lost pytest report -- 's=s.replace("sed -E \x27s/^(FAILED|ERROR) //; s/ - .*$//\x27","sed -E \x27s/^(FAILED|ERROR) //\x27",1)'
  mut M17-npm-stdout-swallowed web -- 's=s.replace("| tee -- \"$_no\" 2>/dev/null;","| cat >/dev/null;",1)'
  mut M18-dryrun-writes nowrite -- 's=s.replace("  [ \"${DRY_RUN:-0}\" = 1 ] && return 0\n  [ \"${HYGIENE_GATE_ONLY:-0}\" = 1 ] && return 0\n  command -v jq","  command -v jq",1)'
  mut M19-flake-always-rerun flake -- 's=s.replace("[ \"$_rg_rc\" -eq 1 ] && [ \"$_fm\" != off ] && [ \"${HYGIENE_GATE_ONLY:-0}\" != 1 ] && hyg_flake_match; then","[ \"$_rg_rc\" -eq 1 ] && [ \"$_fm\" != off ] && [ \"${HYGIENE_GATE_ONLY:-0}\" != 1 ]; then",1)'
  mut M20-flake-shadow-flips-result flake -- 's=s.replace("if [ \"$_fm\" = enforce ]; then _rg_rc=0; return 0; fi","_rg_rc=0; return 0",1)'
  mut M21-flake-any-id-matches flake -- 's=s.replace("printf \x27%s\\n\x27 \"$l\" | grep -qE \"$alt\" 2>/dev/null || return 1","true",1)'
  mut M22-flake-not-gradle-only flake -- 's=s.replace("[ \"${_GATE_STEP:-}\" = \"gradle test\" ] && [ -n \"${_GATE_REC_IDS:-}\" ] || return 1","[ -n \"${_GATE_REC_IDS:-}\" ] || return 1",1)'
  mut M23-no-jsonl capture -- 's=s.replace("\"$sd/gate_failures.jsonl\" 2>/dev/null || true\n","/dev/null 2>/dev/null || true\n",1)'
  mut M24-no-summary-line capture -- 's=s.replace("hyg_gate_summary_line 2>/dev/null || true","true",1)'
  mut M25-full-output-not-kept capture -- 's=s.replace("hyg_rec_keep \"$f\" \"$rc\" 2>/dev/null || true;","",1)'
  # review 2026-12-01
  mut R01-no-redaction redact -- 's=s.replace("r_tail=\"$(printf \x27%s\x27 \"${_GATE_REC_TAIL:-}\" | hyg_rec_redact)\"","r_tail=\"${_GATE_REC_TAIL:-}\"",1)'
  mut R02-kept-log-unredacted redact -- 's=s.replace("2>/dev/null | hyg_rec_redact > \"$dst\"","2>/dev/null | cat > \"$dst\"",1)'
  mut R03-summary-unredacted redact -- 's=s.replace("| hyg_rec_redact | tr -d \x27\\n\x27)","| tr -d \x27\\n\x27)",1)'
  mut R04-first-unredacted redact -- 's=s.replace("r_first=\"$(printf \x27%s\x27 \"${_GATE_REC_FIRST:-}\" | hyg_rec_redact)\"","r_first=\"${_GATE_REC_FIRST:-}\"",1)'
  mut R05-docker-plain-redirect sinkfull -- 's=s.replace("-f \"$_df_arg\" . ) 2>&1 | hyg_rec_sink \"$_do\"; rc=${PIPESTATUS[0]}","-f \"$_df_arg\" . ) >\"$_do\" 2>&1; rc=$?",1)'
  mut R06-npm-plain-redirect sinkfull -- 's=s.replace("npm run build ) 2>&1 | hyg_rec_sink \"$_no\"; rc=${PIPESTATUS[0]}","npm run build ) >\"$_no\" 2>&1; rc=$?",1)'
  # q-ts-recorder 2026-12-03
  mut T01-no-extractor-fallback vitestreal -- 's=s.replace("then _GATE_REC_IDS=\"$_xi\"; fi","then :; fi",1)'
  mut T02-first-not-filled vitestreal -- 's=s.replace("[ -n \"$_GATE_REC_FIRST\" ] || { _GATE_REC_FIRST=\"$_xf\"; _GATE_REC_FIRST_FB=\"$_xfb\"; }","true",1)'
  mut T03-stderr-dropped vitestreal -- 's=s.replace("2>\"$_ne\" ) | tee","2>/dev/null ) | tee",1)'
  mut T04-stderr-into-log vitestreal -- 's=s.replace("2>\"$_ne\" ) | tee","2>&1 ) | tee",1)'
  mut T05-no-top-ids vitestreal -- 's=s.replace("${_gt:+ top=\\\"$_gt\\\"}","",1)'
  mut T06-extract-switch-ignored vitestreal -- 's=s.replace("if [ \"${OVN_GATE_EXTRACT:-on}\" != off ] &&","if true &&",1)'
  # item 2 (11-30 docker context fix)
  mut D01-always-own-dir dockerctx -- 's=s.replace("then _dctx=\"$dir\"; _df_arg=\"$rel\"; fi","then :; fi",1)'
  mut D02-always-root-ctx dockerctx -- 's=s.replace("_dctx=\"$ddir\"; _df_arg=\"$(basename \"$df\")\"","_dctx=\"$dir\"; _df_arg=\"$rel\"",1)'
  mut D03-root-ctx-but-basename-f dockerctx -- 's=s.replace("then _dctx=\"$dir\"; _df_arg=\"$rel\"; fi","then _dctx=\"$dir\"; fi",1)'
  mut D04-toml-regex-anchor-lost dockerctx -- 's=s.replace("grep -qE \"^[[:space:]]*dockerfilePath","grep -qE \"dockerfilePath",1)'
  mut D05-toml-name-ignored dockerctx -- 's=s.replace("dockerfilePath[[:space:]]*=[[:space:]]*\\\"$rel\\\"\" \"$dir/railway.toml\"","dockerfilePath[[:space:]]*=\" \"$dir/railway.toml\"",1)'
  echo "  mutants: $nkilled of $nmut killed${survivors:+; SURVIVORS:$survivors}"
fi
echo "q-gate-diag: $pass passed, $fail failed${QGD_MUTANTS:+ (mutants applied: $nmut, killed: $nkilled)}"
[ "$fail" -eq 0 ]
