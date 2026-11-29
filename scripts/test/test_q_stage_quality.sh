#!/usr/bin/env bash
# package q-stage-quality (2026-11-28). Items: (1) verify_defer own-test-trivial (shadow) + GUT trivial target (shadow); (2) 0-byte test files refused on every commit path (salvage, stage step/repair: ENFORCE);
# (3) contract-hook trigger ignores test paths (ENFORCE); (4) unittest-discover missing-file diagnostic. Every check has a mutant that must fail it. Sandboxed (lib_safe_tmp + lib_mac_test_sandbox).
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"; SC="$(cd "$HERE/.." && pwd)"; Q="$(cd "$SC/.." && pwd)"
. "$HERE/lib_safe_tmp.sh" || { echo "  FAIL: lib_safe_tmp.sh missing"; exit 1; }
T="$(safe_mktemp_dir)" || exit 1; trap 'rm -rf "${T:?}"' EXIT
. "$HERE/lib_mac_test_sandbox.sh" && mts_sandbox_init "$T" || { echo "  FAIL: mac test sandbox"; exit 1; }
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 TZ=UTC NTFY_SERVER=http://127.0.0.1:9 OVN_NOTIFY_DISABLE=1 TMPDIR="$T"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t.com
PY="$(command -v python3.12 || command -v python3)"
# the Mac has no `timeout`: a perl shim (parses `-k DUR` / `-s SIG` like coreutils, then alarm + exec) stands in for it inside the sandbox only
if ! command -v timeout >/dev/null 2>&1; then
  mkdir -p "$T/shim"
  cat > "$T/shim/timeout" <<'EOS'
#!/usr/bin/perl
while (@ARGV && $ARGV[0] =~ /^-/) { my $f = shift @ARGV; shift @ARGV if ($f eq '-k' || $f eq '-s'); }
my $s = shift @ARGV; my $m = ($s =~ s/([smhd])$//) ? {s=>1,m=>60,h=>3600,d=>86400}->{$1} : 1; alarm(int($s * $m)); exec @ARGV or exit 127;
EOS
  chmod +x "$T/shim/timeout"; export PATH="$T/shim:$PATH"
fi
P=0; F=0
ok(){ if eval "$2" >/dev/null 2>&1; then P=$((P+1)); else F=$((F+1)); echo "  FAIL: $1"; fi; }
mkrepo(){ local r="$T/$1"; rm -rf "${r:?}" 2>/dev/null; mkdir -p "$r/tests"; git -C "$r" init -q -b main; printf 'x=1\n' > "$r/a.py"; git -C "$r" add -A; git -C "$r" commit -q -m base; echo "$r"; }

echo "== 2: ovn_drop_staged_empty_tests (lib_tree_guard.sh)"
. "$SC/lib_tree_guard.sh"
r="$(mkrepo r1)"; : > "$r/tests/test_new.py"; : > "$r/tests/__init__.py"; : > "$r/tests/conftest.py"; printf 'def test_a():\n    assert 1\n' > "$r/tests/test_full.py"; : > "$r/web.test.ts"; : > "$r/notes.txt"
git -C "$r" add -A
out="$(ovn_drop_staged_empty_tests "$r" t)"
ok "1: drops the 0-byte test_*.py and *.test.ts" 'grep -qx "tests/test_new.py" <<< "$out" && grep -qx "web.test.ts" <<< "$out"'
ok "2: keeps __init__.py, conftest.py, a non-empty test, a non-test empty file (staged)" 'git -C "$r" diff --cached --name-only | grep -q "tests/__init__.py" && git -C "$r" diff --cached --name-only | grep -q conftest.py && git -C "$r" diff --cached --name-only | grep -q test_full.py && git -C "$r" diff --cached --name-only | grep -q notes.txt'
ok "3: the dropped files are gone from index AND tree" '! git -C "$r" diff --cached --name-only | grep -q "tests/test_new.py" && [ ! -e "$r/tests/test_new.py" ]'
r="$(mkrepo r2)"; : > "$r/tests/test_new.py"; git -C "$r" add -A
out="$(OVN_EMPTYTEST_COMMIT=shadow ovn_drop_staged_empty_tests "$r" t 2>/dev/null)"
ok "4: shadow keeps the file (stdout empty)" '[ -z "$out" ] && git -C "$r" diff --cached --name-only | grep -q test_new.py'
out="$(OVN_EMPTYTEST_COMMIT=off ovn_drop_staged_empty_tests "$r" t 2>/dev/null)"
ok "5: off keeps the file" '[ -z "$out" ] && [ -e "$r/tests/test_new.py" ]'
r="$(mkrepo r3)"; : > "$r/tests/test_mod.py"; git -C "$r" add -A; git -C "$r" commit -q -m c; printf 'def test_b():\n    pass\n' > "$r/tests/test_mod.py"; git -C "$r" add -A
out="$(ovn_drop_staged_empty_tests "$r" t)"
ok "6: a MODIFIED (not added) test file is never touched" '[ -z "$out" ] && [ -s "$r/tests/test_mod.py" ]'

echo "== 2b: the REAL salvage block of run_overnight.sh"
RO="$Q/run_overnight.sh"
sed -n '/if \[ "\$AFTER_SHA" = "\$BEFORE_SHA" \] && \[ -n "\$(git status --porcelain)" \]; then/,/^    fi$/p' "$RO" > "$T/salv.sh"
ok "7: salvage block extracted and parses" '[ -s "$T/salv.sh" ] && bash -n "$T/salv.sh" && grep -q ovn_drop_staged_empty_tests "$T/salv.sh"'
cat > "$T/runsalv.sh" <<'EOS'
# usage: runsalv.sh <repo> <block> <libtree> ; prints HEAD file list of the salvage commit
cd "$1" || exit 1
. "$3"
run_repo_verification(){ echo pass; }
task_log="$1/../task.log"; : > "$task_log"; echo "1 passed" > "$task_log"
BEFORE_SHA="$(git rev-parse HEAD)"; AFTER_SHA="$BEFORE_SHA"
. "$2"
echo "AFTER=$AFTER_SHA SALV=${_RESIDUE_SALVAGED:-?}"
EOS
r="$(mkrepo s1)"; printf 'def test_ok():\n    assert 1\n' > "$r/tests/test_real.py"; : > "$r/tests/test_empty.py"
res="$(bash "$T/runsalv.sh" "$r" "$T/salv.sh" "$SC/lib_tree_guard.sh" 2>&1)"
ok "8: salvage commit lands the real test and NOT the 0-byte one" '[ "$(git -C "$r" log -1 --format=%s | cut -c1-20)" = "chore(queue): salvag" ] && git -C "$r" show --name-only --format= HEAD | grep -q test_real.py && ! git -C "$r" show --name-only --format= HEAD | grep -q test_empty.py && [ ! -e "$r/tests/test_empty.py" ]'
r="$(mkrepo s2)"; : > "$r/tests/test_empty.py"; h0="$(git -C "$r" rev-parse HEAD)"
res="$(bash "$T/runsalv.sh" "$r" "$T/salv.sh" "$SC/lib_tree_guard.sh" 2>&1)"
ok "9: residue that is ONLY a 0-byte test file: no salvage commit (discarded)" '[ "$(git -C "$r" rev-parse HEAD)" = "$h0" ] && [ ! -e "$r/tests/test_empty.py" ]'
# mutant: the old block (no drop) salvages the empty file
sed '/ovn_drop_staged_empty_tests/d; /_ovn_sv_dropped/d' "$T/salv.sh" > "$T/salv_old.sh"
ok "10: mutant block differs" '! cmp -s "$T/salv.sh" "$T/salv_old.sh"'
sed -i.bak 's/^          if git diff --cached --quiet 2>\/dev\/null; then$/          if false; then/' "$T/salv_old.sh"
r="$(mkrepo s3)"; : > "$r/tests/test_empty.py"; printf 'def test_ok():\n    pass\n' > "$r/tests/test_real.py"
res="$(bash "$T/runsalv.sh" "$r" "$T/salv_old.sh" "$SC/lib_tree_guard.sh" 2>&1)"
ok "11: MUTANT (old behaviour) salvages the 0-byte test file (the 4c96b8b9 shape reproduces)" 'git -C "$r" show --name-only --format= HEAD | grep -q test_empty.py'

echo "== 2c: wiring"
ok "12: stage runner step + repair commits call the drop helper" '[ "$(grep -c "ovn_drop_staged_empty_tests" "$Q/ovn_stage_runner.sh")" -ge 3 ]'
ok "13: OVN_EMPTYTEST_GUARD default is on" 'grep -q "OVN_EMPTYTEST_GUARD:-on" "$RO" && ! grep -q "OVN_EMPTYTEST_GUARD:-shadow" "$RO"'
ok "14: syntax" 'bash -n "$RO" && bash -n "$SC/lib_tree_guard.sh" && bash -n "$SC/lib_verify_clause.sh" && bash -n "$SC/lib_postcycle_contract.sh"'

echo "== 3: contract hook trigger (lib_postcycle_contract.sh)"
mkc(){ local r="$T/$1"; rm -rf "${r:?}" 2>/dev/null; mkdir -p "$r/app" "$r/tests"; git -C "$r" init -q -b main; printf 'x=1\n' > "$r/app/m.py"; printf 'y=1\n' > "$r/tests/test_m.py"; git -C "$r" add -A; git -C "$r" commit -q -m base; echo "$r"; }
cat > "$T/trig.sh" <<'EOS'
cd "$1" || exit 1
. "$2"
ovn_pcc_trigger "$3" "$4"
EOS
r="$(mkc c1)"; b="$(git -C "$r" rev-parse HEAD)"; printf 'msg = _Msg(tags=["tag1", "tag2"], created_at=1.0)\n' >> "$r/tests/test_m.py"; git -C "$r" commit -qam t; a="$(git -C "$r" rev-parse HEAD)"
ok "15: a test-file line with tags=[ no longer triggers" '[ -z "$(bash "$T/trig.sh" "$r" "$SC/lib_postcycle_contract.sh" "$b" "$a")" ]'
ok "16: MUTANT/old (OVN_PCC_TRIGGER_NOTEST=off) triggers on it (the shrike-notify shape)" 'OVN_PCC_TRIGGER_NOTEST=off bash "$T/trig.sh" "$r" "$SC/lib_postcycle_contract.sh" "$b" "$a" | grep -q "added:"'
r="$(mkc c2)"; b="$(git -C "$r" rev-parse HEAD)"; printf 'router = APIRouter(prefix="/x", tags=["x"])\n' >> "$r/app/m.py"; git -C "$r" commit -qam t; a="$(git -C "$r" rev-parse HEAD)"
ok "17: control: tags=[ / APIRouter( in app code still triggers" 'bash "$T/trig.sh" "$r" "$SC/lib_postcycle_contract.sh" "$b" "$a" | grep -q "added:"'
r="$(mkc c3)"; b="$(git -C "$r" rev-parse HEAD)"; printf 'app.include_router(x)\n' >> "$r/tests/test_m.py"; mkdir -p "$r/web/__tests__"; printf 'APIRouter(tags=["a"])\n' > "$r/web/__tests__/t.py"; git -C "$r" add -A; git -C "$r" commit -qm t; a="$(git -C "$r" rev-parse HEAD)"
ok "18: include_router in tests/ and __tests__/ paths ignored" '[ -z "$(bash "$T/trig.sh" "$r" "$SC/lib_postcycle_contract.sh" "$b" "$a")" ]'
r="$(mkc c4)"; b="$(git -C "$r" rev-parse HEAD)"; mkdir -p "$r/app/routers"; printf 'z=1\n' > "$r/app/routers/a.py"; git -C "$r" add -A; git -C "$r" commit -qm t; a="$(git -C "$r" rev-parse HEAD)"
ok "19: control: the path trigger (app/routers/) is unchanged" 'bash "$T/trig.sh" "$r" "$SC/lib_postcycle_contract.sh" "$b" "$a" | grep -q "path:app/routers"'
ok "20: the hook default stays shadow" 'grep -q "OVN_POSTCYCLE_CONTRACT:-shadow\|OVN_POSTCYCLE_CONTRACT=off|shadow|enforce (default shadow)" "$SC/lib_postcycle_contract.sh"'

echo "== 1: ovn_verify_defer own-test-trivial + trivial GUT targets"
VD="$SC/ovn_verify_defer.py"
CL="grep -q 'static func w' scripts/a.gd && godot -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_later.gd"
prog(){ printf -- '- [ ] [T2] %s - add the tests. VERIFY: `%s`. (cat:test) [feat:f-1]\n- [ ] [T3] tests/test_later.gd - create. VERIFY: `echo ok`. (cat:test) [feat:f-1]\n' "$1" "$CL" > "$T/prog.md"; }
tree="$T/tree"; rm -rf "${tree:?}"; mkdir -p "$tree/tests" "$tree/scripts"; printf 'static func w():\n\tpass\n' > "$tree/scripts/a.gd"
printf 'const _X = preload("res://scripts/a.gd")\n' > "$tree/tests/test_triv.gd"
printf 'extends GutTest\nfunc test_a():\n\tassert_true(true)\n' > "$tree/tests/test_good.gd"
prog tests/test_triv.gd
o="$("$PY" "$VD" check "$T/prog.md" 1 --tree "$tree" --cmd "$CL")"
ok "21: default SHADOW: trivial own test -> verdict unchanged + WOULD-NO own-test-trivial row text" 'grep -q "^DEFER-ARTIFACT" <<< "$o" && grep -q "WOULD-NO own-test-trivial tests/test_triv.gd" <<< "$o"'
o="$(OVN_VERIFY_DEFER_OWN_TEST=enforce "$PY" "$VD" check "$T/prog.md" 1 --tree "$tree" --cmd "$CL")"
ok "22: enforce: NO own-test-trivial" '[ "$o" = "NO own-test-trivial tests/test_triv.gd" ]'
prog tests/test_good.gd
o="$(OVN_VERIFY_DEFER_OWN_TEST=enforce "$PY" "$VD" check "$T/prog.md" 1 --tree "$tree" --cmd "$CL")"
ok "23: enforce: an own test file with func test_ still defers" 'grep -q "^DEFER-ARTIFACT" <<< "$o"'
prog scripts/a.gd
o="$(OVN_VERIFY_DEFER_OWN_TEST=enforce "$PY" "$VD" check "$T/prog.md" 1 --tree "$tree" --cmd "$CL")"
ok "24: enforce: a non-test lead file (the usual T1) still defers (no regression)" 'grep -q "^DEFER-ARTIFACT" <<< "$o"'
prog tests/test_nofile.gd
o="$(OVN_VERIFY_DEFER_OWN_TEST=enforce "$PY" "$VD" check "$T/prog.md" 1 --tree "$tree" --cmd "$CL")"
ok "25: enforce: the step's own test file missing -> NO own-test-missing" '[ "$o" = "NO own-test-missing tests/test_nofile.gd" ]'
prog tests/test_triv.gd
o="$(OVN_VERIFY_DEFER_OWN_TEST=off "$PY" "$VD" check "$T/prog.md" 1 --tree "$tree" --cmd "$CL")"
ok "26: off: plain verdict, no marker" '[ "$o" = "DEFER-ARTIFACT tests/test_later.gd" ]'
ok "27: trivial subcommand lists only the no-test-func target" '[ "$("$PY" "$VD" trivial --tree "$tree" --cmd "x -gtest=res://tests/test_triv.gd,res://tests/test_good.gd")" = "tests/test_triv.gd" ]'
ok "28: py_compile" '"$PY" -m py_compile "$VD"'

echo "== 1b/4: through shadow_check (lib_verify_clause.sh)"
cat > "$T/vc.sh" <<'EOS'
# usage: vc.sh <tree> <lib> ; line 1 of OVERNIGHT_PROGRESS.md in tree
cd "$1" || exit 1
. "$2"
export PROG="$PWD/OVERNIGHT_PROGRESS.md" SHADOW_LOG="$PWD/slog" _REPO_LABEL=xlite
shadow_check 1
echo "RESULT=$_LAST_VERIFY_RESULT WHY=$_LAST_VERIFY_WHY"
EOS
vt="$T/vt"; rm -rf "${vt:?}"; mkdir -p "$vt/tests" "$vt/tools/tests"
printf 'const _X = preload("res://a.gd")\n' > "$vt/tests/test_triv.gd"
printf -- '- [ ] [T1] tests/test_triv.gd - x. VERIFY: `echo "Ran 1 test OK" gut_cmdln.gd -gtest=res://tests/test_triv.gd`. (cat:test)\n' > "$vt/OVERNIGHT_PROGRESS.md"
res="$(bash "$T/vc.sh" "$vt" "$SC/lib_verify_clause.sh" 2>&1)"
ok "29: GUT clause naming a no-test-func target: default shadow keeps PASS and logs gut-target-trivial" 'grep -q "RESULT=PASS" <<< "$res" && grep -q "note=gut-target-trivial action=shadow targets=tests/test_triv.gd" "$vt/verify_defer_shadow.log"'
rm -f "$vt/verify_defer_shadow.log"
res="$(OVN_GUT_TRIVIAL_TARGET=enforce bash "$T/vc.sh" "$vt" "$SC/lib_verify_clause.sh" 2>&1)"
ok "30: enforce: the clause FAILs (GUT target holds no test function)" 'grep -q "RESULT=FAIL" <<< "$res" && grep -q "holds no test function" <<< "$res"'
printf 'extends GutTest\nfunc test_a():\n\tpass\n' > "$vt/tests/test_triv.gd"; rm -f "$vt/verify_defer_shadow.log"
res="$(OVN_GUT_TRIVIAL_TARGET=enforce bash "$T/vc.sh" "$vt" "$SC/lib_verify_clause.sh" 2>&1)"
ok "31: enforce control: a target with func test_ passes" 'grep -q "RESULT=PASS" <<< "$res"'
# 4: unittest discover on a file that does not exist. Python >= 3.12 exits 5 "Ran 0 tests" then; older pythons exit 0, so a stub python3 emulates 3.12 for `-m unittest discover` only (box = 3.12)
mkdir -p "$T/py312"
cat > "$T/py312/python3" <<EOS
#!/usr/bin/env bash
if [ "\$1 \$2 \$3" = "-m unittest discover" ]; then
  d=""; p=""; shift 3
  while [ \$# -gt 0 ]; do case "\$1" in -s) d="\$2"; shift 2;; -p) p="\$2"; shift 2;; *) shift;; esac; done
  if [ -f "\$d/\$p" ]; then echo "Ran 1 test in 0.000s"; echo "OK"; exit 0; fi
  echo "----------------------------------------------------------------------"; echo "Ran 0 tests in 0.000s"; echo "NO TESTS RAN"; exit 5
fi
exec "$PY" "\$@"
EOS
chmod +x "$T/py312/python3"
printf -- '- [ ] [T1] tools/tests/test_nope.py - x. VERIFY: `python3 -m unittest discover -s tools/tests -p test_nope.py`. (cat:test)\n' > "$vt/OVERNIGHT_PROGRESS.md"
res="$(PATH="$T/py312:$PATH" bash "$T/vc.sh" "$vt" "$SC/lib_verify_clause.sh" 2>&1)"
ok "32: unittest discover of a missing file: FAIL with the real reason named" 'grep -q "RESULT=FAIL" <<< "$res" && grep -q "unittest target missing (tools/tests/test_nope.py does not exist" <<< "$res"'
res="$(PATH="$T/py312:$PATH" OVN_VERIFY_UNITTEST_MISSING_WHY=off bash "$T/vc.sh" "$vt" "$SC/lib_verify_clause.sh" 2>&1)"
ok "33: switch off: still FAIL, old reason" 'grep -q "RESULT=FAIL" <<< "$res" && ! grep -q "unittest target missing" <<< "$res"'
printf 'import unittest\nclass T(unittest.TestCase):\n    def test_a(self):\n        self.assertTrue(True)\n' > "$vt/tools/tests/test_nope.py"
res="$(PATH="$T/py312:$PATH" bash "$T/vc.sh" "$vt" "$SC/lib_verify_clause.sh" 2>&1)"
ok "34: control: the file present -> PASS (verdict unchanged by the diagnostic)" 'grep -q "RESULT=PASS" <<< "$res"'

echo "== review fixes (2026-11-28 adversarial pass)"
r="$(mkrepo u1)"; : > "$r/tests/test_ü.py"; : > "$r/tests/test_plain.py"; git -C "$r" add -A
out="$(ovn_drop_staged_empty_tests "$r" t)"
ok "35: a 0-byte test file with a NON-ASCII name is dropped too (git C-quotes it without -z)" 'grep -qx "tests/test_ü.py" <<< "$out" && [ ! -e "$r/tests/test_ü.py" ] && [ ! -e "$r/tests/test_plain.py" ]'
sed 's/ --name-only -z --diff-filter=A/ --name-only --diff-filter=A/; s/ | tr .\\0. .\\n.//' "$SC/lib_tree_guard.sh" > "$T/tg_old.sh"
ok "36: mutant lib differs (no -z)" '! cmp -s "$T/tg_old.sh" "$SC/lib_tree_guard.sh" && ! grep -q -- "-z --diff-filter" "$T/tg_old.sh"'
r="$(mkrepo u2)"; : > "$r/tests/test_ü.py"; git -C "$r" add -A
out="$(bash -c '. "$1"; ovn_drop_staged_empty_tests "$2" t' _ "$T/tg_old.sh" "$r")"
ok "37: MUTANT (no -z) keeps the non-ASCII 0-byte file (fail-open reproduces)" '[ -z "$out" ] && [ -e "$r/tests/test_ü.py" ]'
r="$(mkrepo u3)"; b="$(git -C "$r" rev-parse HEAD)"; : > "$r/tests/test_ü.py"; git -C "$r" add -A; git -C "$r" commit -q -m e; a="$(git -C "$r" rev-parse HEAD)"
. "$SC/lib_fixup.sh" 2>/dev/null
ok "38: post-cycle ovn_empty_test_files_added lists the non-ASCII 0-byte test file" '[ "$(cd "$r" && ovn_empty_test_files_added "$b" "$a")" = "tests/test_ü.py" ]'
VD="$SC/ovn_verify_defer.py"
ok "39: own-test rule: a helper / conftest / __init__ under tests/ is NOT a test file (no false WOULD-NO)" '"$PY" -c "import sys; sys.path.insert(0, sys.argv[1]); import ovn_verify_defer as d; sys.exit(0 if not any(d.is_test_path(x) for x in [\"tests/conftest.py\", \"tests/__init__.py\", \"tests/helpers/util.gd\", \"test/fixtures.py\", \"spec/helper.ts\"]) and all(d.is_test_path(x) for x in [\"tests/test_a.gd\", \"a/b_test.py\", \"web/a.test.ts\", \"web/a.spec.jsx\"]) else 1)" "$SC"'
sed 's#^TEST_PATH = .*#TEST_PATH = re.compile(r"(^|/)(tests?|__tests__|spec)/|(^|/)test_[^/]*$|_test\\.(gd|py|go)$|\\.(test|spec)\\.[jt]sx?$")#' "$VD" > "$T/vd_old.py"
ok "40: MUTANT (old directory clause) flags tests/conftest.py as a test path" '! cmp -s "$T/vd_old.py" "$VD" && "$PY" -c "import sys; sys.path.insert(0, sys.argv[1]); import vd_old as d; sys.exit(0 if d.is_test_path(\"tests/conftest.py\") else 1)" "$T"'
printf 'describe("x", () => {\n  it.each`\n a | b\n`("w", () => {});\n});\n' > "$T/tbl.test.ts"
ok "41: js it.each template-literal form counts as a test function" '"$PY" -c "import sys; sys.path.insert(0, sys.argv[1]); import ovn_verify_defer as d; sys.exit(0 if d.has_test_func(sys.argv[2]) is True else 1)" "$SC" "$T/tbl.test.ts"'

r="$(mkrepo u4)"; printf 'def test_b():\n    pass\n' > "$r/tests/test_trunc.py"; git -C "$r" add -A; git -C "$r" commit -q -m c; : > "$r/tests/test_trunc.py"; git -C "$r" add -A
out="$(ovn_drop_staged_empty_tests "$r" t)"
ok "42: a tracked test file truncated to 0 bytes (modified, not added) is left alone, not git-rm'd" '[ -z "$out" ] && [ -e "$r/tests/test_trunc.py" ]'

echo; echo "PASS=$P FAIL=$F"
[ "$F" = 0 ]
