#!/usr/bin/env bash
# package q-stage-budget (2026-11-29). Items: (1) stage timeout budget SHADOW (no-edit fast-fail sentinel + grace gate on a timed-out partial tree); (2) unittest-discover deferral SHADOW;
# (3) truncated-to-0-bytes test guard SHADOW; (4) GUT extends-inherit not trivial; (6) churn-guard ignores stub/drop bookkeeping; (8-10) ts-fixup / tools-pypath shadow. Every check has a mutant that must fail it.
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
# extract <file> <start-regex> <indent> : the block from the first line matching the regex to the first line that is exactly <indent>fi
extract(){ RE="$2" END="$3fi" awk 'BEGIN{re=ENVIRON["RE"]; end=ENVIRON["END"]} $0 ~ re {on=1} on {print} on && $0 == end {exit}' "$1"; }
VD="$SC/ovn_verify_defer.py"
NOW_FL=0
echo "== 2: unittest discover deferral (ovn_verify_defer.py check)"
prog="$T/p.md"
printf -- '- [ ] [T1] tools/x.py - add f. VERIFY: `x`. (cat:python) [feat:g-1]\n- [ ] [T2] tools/tests/test_x.py - create. VERIFY: `echo ok`. (cat:test) [feat:g-1]\n' > "$prog"
tree="$T/ut"; rm -rf "${tree:?}"; mkdir -p "$tree/tools/tests"
c1="grep -q 'def f' tools/x.py && python3 -m unittest discover -s tools/tests -p test_x.py"
c2="python3 -m unittest discover -s tools/tests -p 'test_x.py' -k a"
o1="$("$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "$c1")"; o2="$("$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "$c2")"
ok "1: probe + unittest discover of a later sibling's file -> DEFER-ARTIFACT" '[ "$o1" = "DEFER-ARTIFACT tools/tests/test_x.py" ]'
ok "2: probe-less (quoted -p, -k) -> DEFER-ONLY" '[ "$o2" = "DEFER-ONLY tools/tests/test_x.py" ]'
o="$("$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "python3 -m unittest discover -s tools/tests -p test_y.py")"
ok "3: no later sibling creates the file -> NO" 'grep -q "^NO no-later-open-sibling-creates tools/tests/test_y.py" <<< "$o"'
o="$("$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "python3 -m unittest discover -s tools/tests -p test_*.py")"
ok "4: a glob pattern is never deferred" 'grep -q "^NO" <<< "$o"'
printf 'x=1\n' > "$tree/tools/tests/test_x.py"
o="$("$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "$c1")"
ok "5: the file exists -> NO target-exists (it is verified for real)" '[ "$o" = "NO target-exists" ]'
rm -f "$tree/tools/tests/test_x.py"
printf -- '- [ ] [T1] tools/x.py - add f. VERIFY: `x`. (cat:python) [feat:g-1]\n- [ ] [T2] tests/test_x.py - create. VERIFY: `echo ok`. (cat:test) [feat:g-1]\n' > "$prog"
o="$("$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "$c1")"
ok "6: xlite alias: a later sibling leading tests/test_x.py creates tools/tests/test_x.py -> DEFER" '[ "$o" = "DEFER-ARTIFACT tools/tests/test_x.py" ]'
o="$(OVN_VERIFY_DEFER_UT_RELOCATE=off "$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "$c1")"
ok "7: alias switch off -> NO" 'grep -q "^NO no-later-open-sibling" <<< "$o"'
printf -- '- [ ] [T2] tests/test_x.py - create. VERIFY: `x`. (cat:test) [feat:g-1]\n- [ ] [T2b] tests/test_x.py - create again. VERIFY: `echo ok`. (cat:test) [feat:g-1]\n' > "$prog"
o="$("$PY" "$VD" check "$prog" 1 --tree "$tree" --cmd "$c2")"
ok "8: the step IS the test-creating one and named the wrong dir in its own clause -> NO own-lead-is-alias (34 of 76 replay rows)" 'grep -q "^NO own-lead-is-alias tests/test_x.py" <<< "$o"'
sed 's/        if lead_path(line) in alts\[t\]:/        if False:/' "$VD" > "$T/vd_m1.py"
o="$("$PY" "$T/vd_m1.py" check "$prog" 1 --tree "$tree" --cmd "$c2")"
ok "9: MUTANT (own-lead guard removed) defers that real defect" '! cmp -s "$T/vd_m1.py" "$VD" && grep -q "^DEFER" <<< "$o"'
ok "10: py_compile" '"$PY" -m py_compile "$VD"'

echo "== 2b: through shadow_check (lib_verify_clause.sh)"
cat > "$T/vc.sh" <<'EOS'
cd "$1" || exit 1
. "$2"
export PROG="$PWD/OVERNIGHT_PROGRESS.md" SHADOW_LOG="$PWD/slog" _REPO_LABEL=xlite
shadow_check 1
echo "RESULT=$_LAST_VERIFY_RESULT RC=$_LAST_VERIFY_RC WHY=$_LAST_VERIFY_WHY"
EOS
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
vt="$T/vt"; rm -rf "${vt:?}"; mkdir -p "$vt/tools/tests"; printf 'def f():\n    pass\n' > "$vt/tools/x.py"
printf -- '- [ ] [T1] tools/x.py - add f. VERIFY: `grep -q "def f" tools/x.py && python3 -m unittest discover -s tools/tests -p test_x.py`. (cat:python) [feat:g-1]\n- [ ] [T2] tools/tests/test_x.py - create. VERIFY: `echo ok`. (cat:test) [feat:g-1]\n' > "$vt/OVERNIGHT_PROGRESS.md"
run_vc(){ rm -f "$vt/verify_defer_shadow.log"; PATH="$T/py312:$PATH" env "$@" bash "$T/vc.sh" "$vt" "$SC/lib_verify_clause.sh" 2>&1; }
res="$(run_vc A=1)"
ok "11: default SHADOW: verdict stays FAIL, a note=unittest-target-deferred row with ran0=yes is written" 'grep -q "RESULT=FAIL" <<< "$res" && grep -q "note=unittest-target-deferred kind=DEFER-ARTIFACT action=shadow ran0=yes targets=tools/tests/test_x.py" "$vt/verify_defer_shadow.log"'
res="$(run_vc OVN_VERIFY_DEFER_UNITTEST=enforce)"
ok "12: enforce + probe: the clause is deferred (PASS why=unittest-target-deferred), clause text untouched" 'grep -q "RESULT=PASS" <<< "$res" && grep -q "WHY=unittest-target-deferred" <<< "$res"'
res="$(run_vc OVN_VERIFY_DEFER_UNITTEST=off)"
ok "13: off: FAIL and no row" 'grep -q "RESULT=FAIL" <<< "$res" && [ ! -s "$vt/verify_defer_shadow.log" ]'
printf -- '- [ ] [T1] tools/x.py - add f. VERIFY: `grep -q "def NOPE" tools/x.py && python3 -m unittest discover -s tools/tests -p test_x.py`. (cat:python) [feat:g-1]\n- [ ] [T2] tools/tests/test_x.py - create. VERIFY: `echo ok`. (cat:test) [feat:g-1]\n' > "$vt/OVERNIGHT_PROGRESS.md"
res="$(run_vc OVN_VERIFY_DEFER_UNITTEST=enforce)"
ok "14: enforce, the PROBE itself failed (unittest never ran): stays FAIL, never credited" 'grep -q "RESULT=FAIL" <<< "$res"'
printf -- '- [ ] [T1] tools/x.py - add f. VERIFY: `python3 -m unittest discover -s tools/tests -p test_x.py`. (cat:python) [feat:g-1]\n- [ ] [T2] tools/tests/test_x.py - create. VERIFY: `echo ok`. (cat:test) [feat:g-1]\n' > "$vt/OVERNIGHT_PROGRESS.md"
res="$(run_vc OVN_VERIFY_DEFER_UNITTEST=enforce)"
ok "15: enforce, probe-less (DEFER-ONLY): UNRUNNABLE rc 127, never PASS" 'grep -q "RC=127" <<< "$res" && ! grep -q "RESULT=PASS" <<< "$res"'
sed 's/\[ "\${OVN_VERIFY_DEFER_UNITTEST:-shadow}" != off \] && //' "$SC/lib_verify_clause.sh" > /dev/null
sed 's/OVN_VERIFY_DEFER_UNITTEST:-shadow/OVN_VERIFY_DEFER_UNITTEST:-enforce/g' "$SC/lib_verify_clause.sh" > "$T/lvc_m.sh"
printf -- '- [ ] [T1] tools/x.py - add f. VERIFY: `grep -q "def f" tools/x.py && python3 -m unittest discover -s tools/tests -p test_x.py`. (cat:python) [feat:g-1]\n- [ ] [T2] tools/tests/test_x.py - create. VERIFY: `echo ok`. (cat:test) [feat:g-1]\n' > "$vt/OVERNIGHT_PROGRESS.md"
cp "$SC/ovn_verify_defer.py" "$T/ovn_verify_defer.py"; res="$(cd "$T" && PATH="$T/py312:$PATH" bash "$T/vc.sh" "$vt" "$T/lvc_m.sh" 2>&1)"
ok "16: MUTANT (default flipped to enforce) credits without a switch: the default must be shadow" '! cmp -s "$T/lvc_m.sh" "$SC/lib_verify_clause.sh" && grep -q "RESULT=PASS" <<< "$res" && grep -q "OVN_VERIFY_DEFER_UNITTEST:-shadow" "$SC/lib_verify_clause.sh"'

echo "== 4: GUT file inheriting its tests (extends base_test.gd) is not trivial"
gt="$T/gt"; rm -rf "${gt:?}"; mkdir -p "$gt/tests" "$gt/scripts"; : > "$gt/project.godot"
printf 'extends GutTest\nclass_name BaseTestX\nfunc test_base():\n\tassert_true(true)\n' > "$gt/tests/base_test.gd"
printf 'extends "res://tests/base_test.gd"\nfunc before_each():\n\tpass\n' > "$gt/tests/test_child.gd"
printf 'extends BaseTestX\n' > "$gt/tests/test_child_cls.gd"
printf 'extends "res://tests/missing_base.gd"\n' > "$gt/tests/test_unres.gd"
printf 'extends GutTest\nconst _X = 1\n' > "$gt/tests/test_triv.gd"
hf(){ "$PY" -c "import sys; sys.path.insert(0, sys.argv[1]); import ovn_verify_defer as d; print(d.has_test_func(sys.argv[2], sys.argv[3]))" "$SC" "$1" "$gt"; }
ok "17: extends \"res://.../base_test.gd\" with a base holding func test_ -> True" '[ "$(hf "$gt/tests/test_child.gd")" = True ]'
ok "18: extends a class_name base holding func test_ -> True" '[ "$(hf "$gt/tests/test_child_cls.gd")" = True ]'
ok "19: unresolvable base -> None (cannot judge, never trivial)" '[ "$(hf "$gt/tests/test_unres.gd")" = None ]'
ok "20: control: extends GutTest with no test func is still trivial (False)" '[ "$(hf "$gt/tests/test_triv.gd")" = False ]'
ok "21: OVN_GUT_EXTENDS_INHERIT=off (old judgement) calls the inheritor trivial: the false positive reproduces" '[ "$(OVN_GUT_EXTENDS_INHERIT=off hf "$gt/tests/test_child.gd")" = False ]'
printf -- '- [ ] [T2] tests/test_child.gd - add. VERIFY: `grep -q x scripts/a.gd && godot -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_later.gd`. (cat:test) [feat:f-1]\n- [ ] [T3] tests/test_later.gd - create. VERIFY: `echo ok`. (cat:test) [feat:f-1]\n' > "$T/pg.md"
CL="grep -q x scripts/a.gd && godot -s addons/gut/gut_cmdln.gd -gtest=res://tests/test_later.gd"
o="$(OVN_VERIFY_DEFER_OWN_TEST=enforce "$PY" "$VD" check "$T/pg.md" 1 --tree "$gt" --cmd "$CL")"
ok "22: own-test enforce: the inheriting lead is no longer refused (DEFER-ARTIFACT)" '[ "$o" = "DEFER-ARTIFACT tests/test_later.gd" ]'
o="$(OVN_GUT_EXTENDS_INHERIT=off OVN_VERIFY_DEFER_OWN_TEST=enforce "$PY" "$VD" check "$T/pg.md" 1 --tree "$gt" --cmd "$CL")"
ok "23: MUTANT/old: the same inheritor is refused NO own-test-trivial" '[ "$o" = "NO own-test-trivial tests/test_child.gd" ]'
ok "24: the trivial-target list skips the inheritor" '[ -z "$("$PY" "$VD" trivial --tree "$gt" --cmd "x -gtest=res://tests/test_child.gd")" ]'
printf 'extends "res://tests/test_a.gd"\n' > "$gt/tests/test_a.gd"
ok "25: a self-referencing extends chain terminates (None)" '[ "$(hf "$gt/tests/test_a.gd")" = None ]'
# review (2026-11-29): extends shapes the first cut judged wrongly
mkdir -p "$gt/base" "$gt/addons/x"
printf 'class_name BaseR\nextends GutTest\nfunc test_r():\n\tpass\n' > "$gt/base/baser.gd"
printf 'extends Node\n' > "$gt/base/plain.gd"
printf 'class_name Foo extends BaseR\n' > "$gt/tests/test_oneline.gd"
printf '@tool extends BaseR\n' > "$gt/tests/test_tool.gd"
printf 'extends Node\n' > "$gt/tests/test_node.gd"
printf 'extends RefCounted\n# nothing here\n' > "$gt/tests/test_rc.gd"
printf 'extends "res://base/plain.gd"\n' > "$gt/tests/test_plainbase.gd"
printf 'extends "../base/baser.gd"\n' > "$gt/tests/test_relq.gd"
printf '# extends BaseR\nextends GutTest\n' > "$gt/tests/test_comment.gd"
ok "61: one-line 'class_name Foo extends BaseR' inherits the base's tests -> True" '[ "$(hf "$gt/tests/test_oneline.gd")" = True ]'
ok "62: one-line '@tool extends' a class_name base holding tests -> True" '[ "$(hf "$gt/tests/test_tool.gd")" = True ]'
ok "63: extends Node with no func test_ (an engine base, not a test base) stays trivial -> False" '[ "$(hf "$gt/tests/test_node.gd")" = False ] && [ "$(hf "$gt/tests/test_rc.gd")" = False ]'
ok "64: extends a project base that itself extends Node: nothing to inherit -> False" '[ "$(hf "$gt/tests/test_plainbase.gd")" = False ]'
ok "65: a quoted non-res:// extends path resolves relative to the file -> True (never an arbitrary class_name match)" '[ "$(hf "$gt/tests/test_relq.gd")" = True ]'
ok "66: a commented-out extends line is ignored (GutTest below it, no tests -> False)" '[ "$(hf "$gt/tests/test_comment.gd")" = False ]'

echo "== 3: truncated-to-0-bytes test guard"
. "$SC/lib_fixup.sh" 2>/dev/null
r="$(mkrepo t1)"; printf 'def test_a():\n    assert 1\n' > "$r/tests/test_keep.py"; printf 'def test_b():\n    assert 1\n' > "$r/tests/test_trunc.py"; printf 'x=1\n' > "$r/lib.py"; git -C "$r" add -A; git -C "$r" commit -q -m c; b="$(git -C "$r" rev-parse HEAD)"
: > "$r/tests/test_trunc.py"; : > "$r/lib.py"; : > "$r/tests/test_new.py"; printf 'def test_a():\n    assert 2\n' > "$r/tests/test_keep.py"; git -C "$r" add -A; git -C "$r" commit -q -m t; a="$(git -C "$r" rev-parse HEAD)"
out="$(cd "$r" && ovn_truncated_test_files "$b" "$a")"
ok "26: lists only the test file that HAD content and was modified to 0 bytes" '[ "$out" = "tests/test_trunc.py" ]'
sed '/osz=/d; s/\[ "${osz:-0}" -gt 0 \] && //; s/--diff-filter=M/--diff-filter=AM/' "$SC/lib_fixup.sh" > "$T/lf_m.sh"
out="$(cd "$r" && bash -c '. "$1"; ovn_truncated_test_files "$2" "$3"' _ "$T/lf_m.sh" "$b" "$a" 2>/dev/null)"
ok "27: MUTANT (AM filter, no old-size check: the added-empty case) wrongly lists the new empty test" '! cmp -s "$T/lf_m.sh" "$SC/lib_fixup.sh" && grep -q "tests/test_new.py" <<< "$out"'
RO="$Q/run_overnight.sh"
extract "$RO" 'if \[ "\$\{OVN_TRUNCTEST_GUARD:-shadow\}" != off \]' '      ' > "$T/trunc_blk.sh"
ok "28: guard block extracted, parses, default shadow" '[ -s "$T/trunc_blk.sh" ] && bash -n "$T/trunc_blk.sh" && grep -q "OVN_TRUNCTEST_GUARD:-shadow" "$T/trunc_blk.sh"'
cat > "$T/runtrunc.sh" <<'EOS'
cd "$1" || exit 1
. "$3"
task_log="$1/../tl.log"; : > "$task_log"; BEFORE_SHA="$4"; AFTER_SHA="$5"
. "$2"
echo "AFTER=$AFTER_SHA"
EOS
h0="$a"; : > "$T/tl.log"
res="$(bash "$T/runtrunc.sh" "$r" "$T/trunc_blk.sh" "$SC/lib_fixup.sh" "$b" "$a" 2>&1)"
ok "29: default shadow: logs the row, the file stays empty, no commit" 'grep -q "TRUNCATED-TEST-FILE GUARD (shadow)" "$T/tl.log" && [ ! -s "$r/tests/test_trunc.py" ] && [ "$(git -C "$r" rev-parse HEAD)" = "$h0" ]'
res="$(OVN_TRUNCTEST_GUARD=on bash "$T/runtrunc.sh" "$r" "$T/trunc_blk.sh" "$SC/lib_fixup.sh" "$b" "$a" 2>&1)"
ok "30: on: the content is restored in one follow-up commit" '[ -s "$r/tests/test_trunc.py" ] && [ "$(git -C "$r" rev-parse HEAD)" != "$h0" ] && git -C "$r" log -1 --format=%s | grep -q "restore test file"'
git -C "$r" reset -q --hard "$h0"
sed 's/OVN_TRUNCTEST_GUARD:-shadow/OVN_TRUNCTEST_GUARD:-on/g' "$T/trunc_blk.sh" > "$T/trunc_blk_m.sh"
res="$(bash "$T/runtrunc.sh" "$r" "$T/trunc_blk_m.sh" "$SC/lib_fixup.sh" "$b" "$a" 2>&1)"
ok "31: MUTANT (default on) restores without a switch: the default must stay shadow" '[ -s "$r/tests/test_trunc.py" ]'
git -C "$r" reset -q --hard "$h0"
res="$(OVN_TRUNCTEST_GUARD=off bash "$T/runtrunc.sh" "$r" "$T/trunc_blk.sh" "$SC/lib_fixup.sh" "$b" "$a" 2>&1)"
ok "32: off: nothing" '[ ! -s "$r/tests/test_trunc.py" ] && [ "$(git -C "$r" rev-parse HEAD)" = "$h0" ]'

echo "== 6: churn guard ignores stub/drop bookkeeping commits"
cat > "$T/churn.py" <<'EOS'
import sys, os
sys.path.insert(0, sys.argv[1])
import ovn_churn_guard as cg
now = 1000000
cm = []
f = "iptv-web/src/utils/__tests__/reminderPolling.test.ts"
for i in range(5):
    cm.append({"sha": "s%d" % i, "t": now - 3000 + i * 400, "s": "chore: stub new source file before implement (new-file udiff is unreliable)", "f": {f: ("0" * 40, "1" * 40, "A")}})
    cm.append({"sha": "d%d" % i, "t": now - 3000 + i * 400 + 100, "s": "chore: drop unfilled stub %s (the implement step never filled it)" % f, "f": {f: ("1" * 40, "0" * 40, "D")}})
if len(sys.argv) > 2 and sys.argv[2] == "real":
    cm = [dict(c, s="feat: tweak %d" % i) for i, c in enumerate(cm)]
print(len(cg.detect(cm, now)))
EOS
ok "33: 5 stub/drop pairs on one file -> no churn flag (default)" '[ "$("$PY" "$T/churn.py" "$SC")" = 0 ]'
ok "34: OLD behaviour (OVN_CHURN_STUB_EXEMPT=off) flags it: the reminderPolling shape reproduces" '[ "$(OVN_CHURN_STUB_EXEMPT=off "$PY" "$T/churn.py" "$SC")" -ge 1 ]'
ok "35: control: the same 10 commits with real feature subjects are still flagged" '[ "$("$PY" "$T/churn.py" "$SC" real)" -ge 1 ]'

echo "== 1: stage timeout budget shadow rows (ovn_stage_runner.sh)"
SR="$Q/ovn_stage_runner.sh"
ok "36: stage runner parses" '/opt/homebrew/bin/bash -n "$SR" 2>/dev/null || bash -n "$SR"'
extract "$SR" '^    if \[ "\$\{OVN_STAGE_NOEDIT_FASTFAIL:-shadow\}" != off \]; then' '    ' > "$T/nf_start.sh"
wt="$T/nfwt"; rm -rf "${wt:?}"; mkdir -p "$wt"; git -C "$wt" init -q -b main; printf 'x\n' > "$wt/a"; git -C "$wt" add -A; git -C "$wt" commit -q -m b
cat > "$T/nf.sh" <<'EOS'
# usage: nf.sh <wt> <start-block> <dirty:0|1>; emulates the sentinel for a 3 s attempt with AT=1
wt="$1"; atmp="$(mktemp "${TMPDIR:-/tmp}/nf.XXXXXX")"; _nf_at=1; _nf_mark=""; _nf_pid=""
. "$2"
[ "$3" = 1 ] && echo y > "$wt/new.txt"
sleep 2.5
if [ -n "$_nf_pid" ]; then pkill -P "$_nf_pid" 2>/dev/null; kill "$_nf_pid" 2>/dev/null; wait "$_nf_pid" 2>/dev/null; fi
[ -s "$_nf_mark" ] && echo "MARK=$(cat "$_nf_mark")" || echo "MARK=none"
rm -f "$atmp" "$_nf_mark"
EOS
res="$(bash "$T/nf.sh" "$wt" "$T/nf_start.sh" 0)"
ok "37: clean tree at AT -> sentinel marks noedit@1" '[ "$res" = "MARK=noedit@1" ]'
rm -f "$wt/new.txt"; res="$(bash "$T/nf.sh" "$wt" "$T/nf_start.sh" 1)"
ok "38: an edit exists at AT -> no mark (a pass is never a would-fast-fail row)" '[ "$res" = "MARK=none" ]'
rm -f "$wt/new.txt"; res="$(OVN_STAGE_NOEDIT_FASTFAIL=off bash "$T/nf.sh" "$wt" "$T/nf_start.sh" 0)"
ok "39: off: no sentinel, no mark" '[ "$res" = "MARK=none" ]'
sed 's/-z "\$(git -C "\$wt" status/-n "$(git -C "$wt" status/' "$T/nf_start.sh" > "$T/nf_start_m.sh"
rm -f "$wt/new.txt"; res="$(bash "$T/nf.sh" "$wt" "$T/nf_start_m.sh" 0)"
ok "40: MUTANT (condition inverted: marks when a file DID change) differs and fails 37" '! cmp -s "$T/nf_start.sh" "$T/nf_start_m.sh" && [ "$res" != "MARK=noedit@1" ]'
extract "$SR" '^    if \[ -n "\$_nf_mark" \]; then' '    ' > "$T/nf_rows.sh"
extract "$SR" '^    if \[ "\$fa" = "timeout" \] && \[ "\$\{OVN_STAGE_BUDGET_GRACE:-shadow\}" != off \]' '    ' > "$T/gr_rows.sh"
ok "41: journal blocks extracted" '[ -s "$T/nf_rows.sh" ] && [ -s "$T/gr_rows.sh" ]'
cat > "$T/rows.sh" <<'EOS'
# usage: rows.sh <wt> <blockfile> <fa> <autotest-rc> ; runs a block with stubs, prints journal + fa/rc afterwards
wt="$1"; fa="$3"; rc=1; att=1; idx=0; dur=351; RUNID=r1; STEP_TIMEOUT=350; _nf_at=240
SLOG="$(mktemp "${TMPDIR:-/tmp}/slog.XXXXXX")"; export SLOG
jlog(){ echo "$1" >> "$SLOG"; }; say(){ echo "SAY $*"; }
ovn_hto(){ shift 2; "$@"; }
mkdir -p "$HOME/overnight-queue/scripts" || exit 1
printf '#!/usr/bin/env bash\nexit %s\n' "$4" > "$HOME/overnight-queue/scripts/ovn_autotest.sh"
if [ "$5" = nf ]; then _nf_mark="$(mktemp "${TMPDIR:-/tmp}/nfm.XXXXXX")"; echo noedit@240 > "$_nf_mark"; else _nf_mark=""; fi
run_blk(){ . "$1"; }; run_blk "$2"
cat "$SLOG"; echo "FA=$fa RC=$rc"
rm -f "$SLOG"
EOS
mkdir -p "$T/fh"
echo y > "$wt/dirty.txt"
res="$(HOME="$T/fh" bash "$T/rows.sh" "$wt" "$T/gr_rows.sh" timeout 0 2>&1)"
ok "42: grace: timeout + a partial edit + a GREEN gate -> would_adjust_grace gate_green true, verdict untouched (fa=timeout rc=1)" 'grep -q "\"event\":\"would_adjust_grace\"" <<< "$res" && grep -q "\"gate_green\":true" <<< "$res" && grep -q "FA=timeout RC=1" <<< "$res"'
res="$(HOME="$T/fh" bash "$T/rows.sh" "$wt" "$T/gr_rows.sh" timeout 1 2>&1)"
ok "43: grace: a RED gate -> gate_green false" 'grep -q "\"gate_green\":false" <<< "$res"'
res="$(HOME="$T/fh" bash "$T/rows.sh" "$wt" "$T/gr_rows.sh" no-edit 0 2>&1)"
ok "44: grace only for fa=timeout" '! grep -q would_adjust_grace <<< "$res"'
rm -f "$wt/dirty.txt"; res="$(HOME="$T/fh" bash "$T/rows.sh" "$wt" "$T/gr_rows.sh" timeout 0 2>&1)"
ok "45: grace: a clean tree (nothing landed) -> no gate run, no row" '! grep -q would_adjust_grace <<< "$res"'
echo y > "$wt/dirty.txt"
sed 's/"\$fa" = "timeout" \] \&\& \[ "\${OVN_STAGE_BUDGET_GRACE/"$fa" != "timeout" ] \&\& [ "${OVN_STAGE_BUDGET_GRACE/' "$T/gr_rows.sh" > "$T/gr_rows_m.sh"
res="$(HOME="$T/fh" bash "$T/rows.sh" "$wt" "$T/gr_rows_m.sh" timeout 0 2>&1)"
ok "46: MUTANT (condition inverted) writes no grace row for a timeout" '! cmp -s "$T/gr_rows.sh" "$T/gr_rows_m.sh" && ! grep -q would_adjust_grace <<< "$res"'
res="$(HOME="$T/fh" OVN_STAGE_BUDGET_GRACE=off bash "$T/rows.sh" "$wt" "$T/gr_rows.sh" timeout 0 2>&1)"
ok "47: grace off: nothing" '! grep -q would_adjust_grace <<< "$res"'
res="$(HOME="$T/fh" bash "$T/rows.sh" "$wt" "$T/nf_rows.sh" timeout 0 nf 2>&1)"
ok "48: fast-fail row: marker present -> would_adjust_fastfail with the outcome, verdict untouched" 'grep -q "\"event\":\"would_adjust_fastfail\"" <<< "$res" && grep -q "\"no_edit_at\":240" <<< "$res" && grep -q "FA=timeout RC=1" <<< "$res"'
res="$(HOME="$T/fh" bash "$T/rows.sh" "$wt" "$T/nf_rows.sh" timeout 0 2>&1)"
ok "49: fast-fail: no marker -> no row" '! grep -q would_adjust_fastfail <<< "$res"'
cat > "$T/order.py" <<'EOS'
import sys
t = open(sys.argv[1]).read().split("\n")
a = [i for i, l in enumerate(t) if "_nf_pid=$!" in l][0]
b = [i for i, l in enumerate(t) if 'timeout "$STEP_TIMEOUT" aider' in l][0]
c = [i for i, l in enumerate(t) if "pkill -P" in l and "_nf_pid" in l][0]
sys.exit(0 if a < b < c else 1)
EOS
ok "50: the sentinel is armed BEFORE aider runs and reaped right after it" '"$PY" "$T/order.py" "$SR"'

echo "== 9: ts-regression shadow journal"
extract "$RO" '^          if \[ "\$\{OVN_TS_FIXUP:-shadow\}" != off \]; then' '          ' > "$T/ts_blk.sh"
cat > "$T/ts.sh" <<'EOS'
SCRIPT_DIR="$1"; mkdir -p "$SCRIPT_DIR/state"; repo=iptv_apps; id=ongoing-x
TSC_OUT="$3"
. "$2"
cat "$SCRIPT_DIR/state/ts_fixup_shadow.log" 2>/dev/null
EOS
res="$(bash "$T/ts.sh" "$T/tsd" "$T/ts_blk.sh" "$(printf 'TSC-RATCHET-REGRESSION iptv_apps/./iptv-web: type errors 0 -> 1 (this commit added 1; via: x).\nsrc/a.ts(1,1): error TS2304: Cannot find name effectScope.\n')")"
ok "51: a 1-error regression is journalled would-attempt=yes with the error line" 'grep -q "added=1 would-attempt=yes errors=src/a.ts(1,1): error TS2304" <<< "$res"'
rm -rf "${T:?}/tsd"; res="$(bash "$T/ts.sh" "$T/tsd" "$T/ts_blk.sh" "$(printf 'TSC-RATCHET-REGRESSION x: type errors 0 -> 46 (this commit added 46; via: x).\n')")"
ok "52: a 46-error regression is would-attempt=no" 'grep -q "added=46 would-attempt=no" <<< "$res"'
rm -rf "${T:?}/tsd"; res="$(OVN_TS_FIXUP=off bash "$T/ts.sh" "$T/tsd" "$T/ts_blk.sh" "$(printf 'type errors 0 -> 1 (this commit added 1;\n')")"
ok "53: off: no row" '[ -z "$res" ]'
sed 's/-le "\${OVN_TS_FIXUP_MAX_ADDED:-3}"/-ge "${OVN_TS_FIXUP_MAX_ADDED:-3}"/' "$T/ts_blk.sh" > "$T/ts_blk_m.sh"
rm -rf "${T:?}/tsd"; res="$(bash "$T/ts.sh" "$T/tsd" "$T/ts_blk_m.sh" "$(printf 'type errors 0 -> 1 (this commit added 1;\n')")"
ok "54: MUTANT (threshold inverted) marks the 1-error case would-attempt=no" '! cmp -s "$T/ts_blk.sh" "$T/ts_blk_m.sh" && grep -q "would-attempt=no" <<< "$res"'

echo "== 10: tools/ on PYTHONPATH retry for an import-failing unittest (shadow)"
extract "$RO" '^        if \[ "\$_ovn_rc" -ne 0 \] && \[ "\$\{OVN_VERIFY_TOOLS_PYPATH:-shadow\}" != off \]' '        ' > "$T/pp_blk.sh"
pr="$T/ppr"; rm -rf "${pr:?}"; mkdir -p "$pr/tools" "$pr/tests"; printf 'def f():\n    return 1\n' > "$pr/tools/mymod.py"
printf 'import unittest\nfrom mymod import f\nclass T(unittest.TestCase):\n    def test_f(self):\n        self.assertEqual(f(), 1)\n' > "$pr/tests/test_m.py"
cat > "$T/pp.sh" <<'EOS'
# usage: pp.sh <repo> <block>
cd "$1" || exit 1
f() {
  _ut_f=./tests/test_m.py; _ut_py="$PYBIN"; task_log="$1/../pp.log"; : > "$task_log"
  _ut_out="$(mktemp "${TMPDIR:-/tmp}/ut.XXXXXX")"
  PYTHONPATH="$PWD" timeout 60 "$_ut_py" -m unittest discover -s tests -p test_m.py > "$_ut_out" 2>&1; _ovn_rc=$?
  . "$2"
  echo "RC=$_ovn_rc"; cat "$task_log"; rm -f "$_ut_out"
}
f "$1" "$2"
EOS
res="$(PYBIN="$PY" bash "$T/pp.sh" "$pr" "$T/pp_blk.sh" 2>&1)"
ok "55: shadow: the retry with tools/ passes (rc=0 journalled) but the verdict rc stays 1" 'grep -q "RC=1" <<< "$res" && grep -q "retry with tools/ on PYTHONPATH rc=0 (mode=shadow)" <<< "$res"'
res="$(OVN_VERIFY_TOOLS_PYPATH=on PYBIN="$PY" bash "$T/pp.sh" "$pr" "$T/pp_blk.sh" 2>&1)"
ok "56: on: the retry verdict is adopted (RC=0)" 'grep -q "RC=0" <<< "$res"'
res="$(OVN_VERIFY_TOOLS_PYPATH=off PYBIN="$PY" bash "$T/pp.sh" "$pr" "$T/pp_blk.sh" 2>&1)"
ok "57: off: no retry" 'grep -q "RC=1" <<< "$res" && ! grep -q "retry with tools" <<< "$res"'
sed 's#/tools:\$(cd#:$(cd#' "$T/pp_blk.sh" > "$T/pp_blk_m.sh"
res="$(OVN_VERIFY_TOOLS_PYPATH=on PYBIN="$PY" bash "$T/pp.sh" "$pr" "$T/pp_blk_m.sh" 2>&1)"
ok "58: MUTANT (tools/ not added to the path) differs and the retry stays red" '! cmp -s "$T/pp_blk.sh" "$T/pp_blk_m.sh" && grep -q "RC=1" <<< "$res"'

echo "== syntax"
ok "59: every touched shell file parses" 'for f in "$RO" "$SC/lib_fixup.sh" "$SC/lib_verify_clause.sh" "$SR"; do /opt/homebrew/bin/bash -n "$f" 2>/dev/null || bash -n "$f" || exit 1; done'
ok "60: python files compile" '"$PY" -m py_compile "$SC/ovn_verify_defer.py" "$SC/ovn_churn_guard.py" "$SC/ovn_stage_budget_replay.py"'

echo; echo "PASS=$P FAIL=$F"
[ "$F" = 0 ]
