#!/usr/bin/env bash
# q-gate-diag (2026-12-01): bounded ts-regression REPAIR attempt (scripts/lib_ts_repair.sh + the block in run_overnight.sh). Default OFF; OVN_TS_REPAIR=shadow journals, =on makes ONE aider call.
# Library cases run the real functions against a throwaway git repo with a stub `aider`; the WIRING cases extract the real block between the ts-repair-block markers of run_overnight.sh
# and run it inside a function with stubbed gates (tsc gate script, run_repo_verification, aider), so "kept" and "reverted" are decided by the production code. bash >= 4 + timeout needed
# (box, or Mac with PATH=/opt/homebrew/bin:$PATH and Homebrew bash); otherwise exit 77. QTR_MUTANTS=1 applies source mutants to copies and requires the suite to fail on each.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/lib_safe_tmp.sh" || { echo "  FAIL: lib_safe_tmp.sh missing"; exit 1; }
export NTFY_SERVER=http://127.0.0.1:9 OVN_NOTIFY_DISABLE=1 TZ=UTC
OQ="${QTR_OQ:-$HERE/../..}"; [ -f "$OQ/run_overnight.sh" ] || OQ="$HERE/.."
[ -f "$OQ/scripts/lib_ts_repair.sh" ] && [ -f "$OQ/run_overnight.sh" ] || { echo "  NOT RUN: lib_ts_repair.sh / run_overnight.sh not found"; exit 77; }
for t in timeout git python3 awk; do type -P $t >/dev/null || { echo "  NOT RUN: no $t"; exit 77; }; done
[ "${BASH_VERSINFO[0]:-0}" -ge 4 ] || { echo "  NOT RUN: needs bash >= 4"; exit 77; }
LIB="$OQ/scripts/lib_ts_repair.sh"; RO="$OQ/run_overnight.sh"
pass=0; fail=0
ok(){ if [ "$2" = "1" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "  FAIL $1"; fi; }
has(){ grep -qF -- "$2" "$1" 2>/dev/null && echo 1 || echo 0; }
T="$(safe_mktemp_dir qtr)" || exit 1; export T
trap 'safe_rm_rf "$T" 2>/dev/null' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
BIN="$T/bin"; mkdir -p "$BIN"
SD="$T/state"; mkdir -p "$SD"; export SCRIPT_DIR="$T/oq"; mkdir -p "$SCRIPT_DIR/scripts" "$SCRIPT_DIR/state"; export OVN_TS_REPAIR_STATE_DIR="$SD"
cp "$LIB" "$SCRIPT_DIR/scripts/lib_ts_repair.sh"
# stub aider: logs its args and whether the per-item cap marker already existed; AIDER_MODE: commit (fix a.ts) | none | sleep
printf '#!/usr/bin/env bash\necho "aider $*" >> "$T/aider.log"\nm=$(ls "$OVN_TS_REPAIR_STATE_DIR"/ts_repair/attempted 2>/dev/null | wc -l | tr -d " "); echo "markers_at_call=$m" >> "$T/aider.log"\ncase "${AIDER_MODE:-none}" in\n  commit) echo "export const a: number = 1" > web/src/a.ts; git add -A; git commit -q -m "fix: types";;\n  commitdirty) echo "export const a: number = 1" > web/src/a.ts; git add -A; git commit -q -m "fix: types"; echo "// stray" >> web/src/b.ts;;\n  sleep) sleep 6;;\nesac\nexit 0\n' > "$BIN/aider"; chmod +x "$BIN/aider"

# fixture repo: base, then a commit touching web/src/a.ts (the "cycle commit")
mkrepo(){
  rm -rf "${T:?}/r"; mkdir -p "$T/r/web/src"; git -C "$T/r" init -q -b main
  ( cd "$T/r"; echo "export const a: string = 'x'" > web/src/a.ts; echo "export const b = 1" > web/src/b.ts; git add -A; git commit -q -m base; BASE="$(git rev-parse HEAD)"
    echo "export const a: number = 'x'" > web/src/a.ts; git commit -qam "feat: a"; echo "$BASE" > "$T/base"; git rev-parse HEAD > "$T/after" )
  rm -rf "${T:?}/state"/*; mkdir -p "$SD"; : > "$T/aider.log"; rm -f "$T/rc"
}
unset OVN_TS_REPAIR OVN_TS_REPAIR_MAX_ADDED OVN_TS_FIXUP_MAX_ADDED OVN_TS_REPAIR_TIMEOUT OVN_TS_REPAIR_DAY_SECS
. "$LIB"
ERRS=$'src/a.ts(1,24): error TS2322: Type \'string\' is not assignable to type \'number\'.\nsrc/b.ts(9,1): error TS2304: Cannot find name \'zz\'.\nweb/src/a.ts:3:4 - error TS2345: bad'

# ---------------- mode / decide ----------------
ok "default mode is OFF (env unset)" "$([ "$(ovn_ts_repair_mode)" = off ] && echo 1 || echo 0)"
ok "unknown mode value = off" "$([ "$(OVN_TS_REPAIR=yes ovn_ts_repair_mode)" = off ] && [ "$(OVN_TS_REPAIR=1 ovn_ts_repair_mode)" = off ] && [ "$(OVN_TS_REPAIR=ON ovn_ts_repair_mode)" = off ] && echo 1 || echo 0)"
ok "shadow / on are recognised" "$([ "$(OVN_TS_REPAIR=shadow ovn_ts_repair_mode)" = shadow ] && [ "$(OVN_TS_REPAIR=on ovn_ts_repair_mode)" = on ] && echo 1 || echo 0)"
ok "decide with the mode off: skip off (even for 1 added)" "$([ "$(ovn_ts_repair_decide 1 repo id1 "$SD")" = "skip off" ] && echo 1 || echo 0)"
export OVN_TS_REPAIR=on
ok "decide: 1 added -> ok with the default 240 s timeout" "$([ "$(ovn_ts_repair_decide 1 repo id1 "$SD")" = "ok 240" ] && echo 1 || echo 0)"
ok "decide: 3 added is the boundary (ok), 4 is skipped" "$([ "$(ovn_ts_repair_decide 3 repo id1 "$SD" | cut -d' ' -f1)" = ok ] && [ "$(ovn_ts_repair_decide 4 repo id1 "$SD")" = "skip too-many-errors" ] && echo 1 || echo 0)"
ok "decide: unknown / non-numeric added -> skip added-unknown" "$([ "$(ovn_ts_repair_decide '' repo id1 "$SD")" = "skip added-unknown" ] && [ "$(ovn_ts_repair_decide '?' repo id1 "$SD")" = "skip added-unknown" ] && echo 1 || echo 0)"
ok "decide: OVN_TS_REPAIR_MAX_ADDED and OVN_TS_FIXUP_MAX_ADDED move the boundary" "$([ "$(OVN_TS_REPAIR_MAX_ADDED=5 ovn_ts_repair_decide 5 repo id1 "$SD" | cut -d' ' -f1)" = ok ] && [ "$(OVN_TS_FIXUP_MAX_ADDED=2 ovn_ts_repair_decide 3 repo id1 "$SD")" = "skip too-many-errors" ] && echo 1 || echo 0)"
mkdir -p "$SD/ts_repair"; day="$(date -u +%F)"
echo 1790 > "$SD/ts_repair/gpu_secs_$day"
ok "decide: day budget nearly spent (<30 s left) -> skip day-gpu-budget" "$([ "$(ovn_ts_repair_decide 1 repo id1 "$SD")" = "skip day-gpu-budget" ] && echo 1 || echo 0)"
echo 1700 > "$SD/ts_repair/gpu_secs_$day"
ok "decide: the timeout is capped by what the day budget has left (1800-1700 = 100)" "$([ "$(ovn_ts_repair_decide 1 repo id1 "$SD")" = "ok 100" ] && echo 1 || echo 0)"
echo 5000 > "$SD/ts_repair/gpu_secs_$day"
ok "decide: budget exceeded -> skip" "$([ "$(ovn_ts_repair_decide 1 repo id1 "$SD")" = "skip day-gpu-budget" ] && echo 1 || echo 0)"
echo garbage > "$SD/ts_repair/gpu_secs_$day"
ok "decide: a corrupt budget file counts as 0 (never wedges the lane)" "$([ "$(ovn_ts_repair_decide 1 repo id1 "$SD")" = "ok 240" ] && echo 1 || echo 0)"
rm -f "$SD/ts_repair/gpu_secs_$day"
ok "decide: OVN_TS_REPAIR_DAY_SECS and OVN_TS_REPAIR_TIMEOUT are honoured" "$([ "$(OVN_TS_REPAIR_TIMEOUT=60 ovn_ts_repair_decide 1 repo id1 "$SD")" = "ok 60" ] && [ "$(OVN_TS_REPAIR_DAY_SECS=100 ovn_ts_repair_decide 1 repo id1 "$SD")" = "ok 100" ] && echo 1 || echo 0)"

# ---------------- error / file targeting ----------------
mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"
got="$(cd "$T/r" && printf '%s\n' "$ERRS" | ovn_ts_repair_errors "$B" "$A")"
ok "targets: only error lines in files the commit touched (src/a.ts via suffix match, web/src/a.ts:3:4 pretty form); src/b.ts untouched is dropped" "$([ "$(printf '%s\n' "$got" | wc -l | tr -d ' ')" = 2 ] && [ "$(printf '%s\n' "$got" | grep -c 'src/b.ts')" = 0 ] && echo 1 || echo 0)"
ok "targets: no TS/Vue file touched -> nothing" "$([ -z "$(cd "$T/r" && printf '%s\n' "$ERRS" | ovn_ts_repair_errors "$A" "$A")" ] && echo 1 || echo 0)"
files="$(cd "$T/r" && printf '%s\n' "$got" | ovn_ts_repair_files "$B" "$A" 4)"
ok "files: the touched file to pre-load, once (two error lines, one file)" "$([ "$files" = "web/src/a.ts" ] && echo 1 || echo 0)"
ok "files: honours the max" "$([ "$(cd "$T/r" && printf '%s\n' "$got" | ovn_ts_repair_files "$B" "$A" 0 | wc -l | tr -d ' ')" -le 1 ] && echo 1 || echo 0)"

# ---------------- run: caps, marker, accounting ----------------
mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"
( cd "$T/r" && AIDER_MODE=commit PATH="$BIN:$PATH" ovn_ts_repair_run 30 /x/repo item9 "$B" "$A" "$ERRS" "$T/task.log" -- --yes --file web/src/a.ts ); echo $? > "$T/rc"
ok "run: aider made a commit -> rc 0" "$([ "$(cat $T/rc)" = 0 ] && echo 1 || echo 0)"
ok "run: exactly ONE aider call, with the passed args and a --message that carries the error text" "$([ "$(grep -c '^aider ' "$T/aider.log")" = 1 ] && [ "$(has "$T/aider.log" '--yes --file web/src/a.ts --message')" = 1 ] && [ "$(has "$T/aider.log" 'TS2322')" = 1 ] && echo 1 || echo 0)"
ok "run: the per-item cap marker exists BEFORE the call (markers_at_call=1)" "$([ "$(has "$T/aider.log" 'markers_at_call=1')" = 1 ] && echo 1 || echo 0)"
ok "run: decide now says item-already-tried for that item, still ok for another item" "$([ "$(ovn_ts_repair_decide 1 repo item9 "$SD")" = "skip item-already-tried" ] && [ "$(ovn_ts_repair_decide 1 repo item10 "$SD" | cut -d' ' -f1)" = ok ] && echo 1 || echo 0)"
ok "run: GPU seconds are accumulated in the day budget file" "$(n="$(cat "$SD/ts_repair/gpu_secs_$day" 2>/dev/null)"; case "$n" in ''|*[!0-9]*) echo 0;; *) echo 1;; esac)"
ok "run: the task log names the attempt" "$([ "$(has "$T/task.log" 'TS-REPAIR: one bounded aider attempt')" = 1 ] && echo 1 || echo 0)"
mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"
( cd "$T/r" && AIDER_MODE=none PATH="$BIN:$PATH" ovn_ts_repair_run 30 /x/repo item1 "$B" "$A" "$ERRS" "$T/task.log" -- --yes ); echo $? > "$T/rc"
ok "run: aider changed nothing -> rc 3" "$([ "$(cat $T/rc)" = 3 ] && echo 1 || echo 0)"
mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"
( cd "$T/r" && AIDER_MODE=sleep PATH="$BIN:$PATH" ovn_ts_repair_run 1 /x/repo item2 "$B" "$A" "$ERRS" "$T/task.log" -- --yes ); echo $? > "$T/rc"
ok "run: a hung aider is killed by the timeout (1 s) and counts as no change; the elapsed time is still booked" "$([ "$(cat $T/rc)" = 3 ] && [ "$(cat "$SD/ts_repair/gpu_secs_$day")" -ge 1 ] && [ "$(cat "$SD/ts_repair/gpu_secs_$day")" -le 4 ] && echo 1 || echo 0)"
mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"
( cd "$T/r" && PATH="/usr/bin:/bin:$(dirname "$(type -P timeout)")" ovn_ts_repair_run 30 /x/repo item3 "$B" "$A" "$ERRS" "$T/task.log" -- --yes ); echo $? > "$T/rc"
ok "run: no aider on PATH -> rc 4 (no marker, nothing booked)" "$([ "$(cat $T/rc)" = 4 ] && [ ! -e "$SD/ts_repair/attempted" ] && echo 1 || echo 0)"
ovn_ts_repair_journal "$SD" /x/repo item1 shadow ok 2 "extra"
ok "journal: one greppable row" "$(grep -qE '^[0-9-]+ [0-9:]+ repo id=item1 mode=shadow decision=ok added=2 extra$' "$SD/ts_repair.log" && echo 1 || echo 0)"

# ---------------- wiring: the REAL block from run_overnight.sh ----------------
BLOCK="$T/block.sh"
python3 - "$RO" "$BLOCK" <<'PY'
import sys
s = open(sys.argv[1]).read()
a = s.index("# >>> ts-repair-block"); b = s.index("# <<< ts-repair-block")
open(sys.argv[2], "w").write(s[s.index("\n", a) + 1:b])
PY
ok "wiring: the block exists between its markers and sits BEFORE the revert it guards" "$([ -s "$BLOCK" ] && [ "$(grep -c 'reverted(ts-regression)' "$BLOCK")" = 1 ] && [ "$(awk '/_ovn_ts_rep=0/{a=NR} /reset --hard "\$BEFORE_SHA"/{b=NR} END{print (a>0 && b>a)}' "$BLOCK")" = 1 ] && echo 1 || echo 0)"
ok "wiring: run_overnight.sh sources the lib with an off-mode fallback (lib absent = no behaviour change)" "$([ "$(grep -c 'lib_ts_repair.sh' "$RO")" -ge 2 ] && grep -q 'ovn_ts_repair_mode(){ echo off; }' "$RO" && echo 1 || echo 0)"
# stub gate scripts + functions the block calls
mkdir -p "$SCRIPT_DIR/scripts"
printf '#!/usr/bin/env bash\nif [ -f "$T/tsc_still_red" ]; then echo "TSC-RATCHET-REGRESSION r/web: type errors 5 -> 7 (this commit added 2)."; echo "src/a.ts(1,1): error TS2322: still"; else echo "TSC-RATCHET-OK r/web: type errors held at 5."; fi\n' > "$SCRIPT_DIR/scripts/ovn_tsc_gate.sh"
ovn_phase(){ :; }; emit_alert(){ echo "alert $*" >> "$T/alerts"; }; run_repo_verification(){ echo "${STUB_VERIFY:-pass}"; }
AIDER_BASE_ARGS=(--yes)
wire(){   # wire <mode> <aider mode> <added>  -> sets W_OUT (KEPT|REVERTED) and leaves the repo in the resulting state
  mkrepo; rm -f "$T/alerts" "$T/task.log"; B="$(cat "$T/base")"; A="$(cat "$T/after")"
  W_OUT="$( cd "$T/r" && export OVN_TS_REPAIR="$1" AIDER_MODE="$2" PATH="$BIN:$PATH"
    BEFORE_SHA="$B"; AFTER_SHA="$A"; repo=/x/r; id=item7; task_log="$T/task.log"; _ovn_land_sha="$A"; max_files=2; _ovn_ts_add="$3"
    TSC_OUT="TSC-RATCHET-REGRESSION r/web: type errors 5 -> 7 (this commit added $3; via: x).
$ERRS"
    f(){ source "$BLOCK"; echo KEPT; }
    f 2>>"$T/wire.err"; echo "head=$(git rev-parse HEAD)" )"
}
export OVN_TS_REPAIR_STATE_DIR="$SCRIPT_DIR/state"; SD="$SCRIPT_DIR/state"
# default (mode unset/off): old behaviour exactly - reverted, no aider call, no journal
mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"
W_OUT="$( cd "$T/r" && unset OVN_TS_REPAIR; PATH="$BIN:$PATH"; BEFORE_SHA="$B"; AFTER_SHA="$A"; repo=/x/r; id=item7; task_log="$T/task.log"; _ovn_land_sha="$A"; max_files=2; _ovn_ts_add=1; TSC_OUT="TSC-RATCHET-REGRESSION x (this commit added 1)
$ERRS"; f(){ source "$BLOCK"; echo KEPT; }; f 2>/dev/null; echo "head=$(git rev-parse HEAD)" )"
ok "wiring OFF (default): reverted to BEFORE_SHA, no aider call, no ts_repair journal" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && printf '%s\n' "$W_OUT" | grep -q "head=$B" && [ ! -s "$T/aider.log" ] && [ ! -e "$SD/ts_repair.log" ] && echo 1 || echo 0)"
wire shadow commit 1; : > /dev/null
ok "wiring SHADOW: reverted as before, NO aider call, journal row decision=ok mode=shadow with the would-feed count" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && [ ! -s "$T/aider.log" ] && grep -qE 'mode=shadow decision=ok added=1 timeout=240 would-feed=2' "$SD/ts_repair.log" && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; wire on commit 1
ok "wiring ON + attempt commits + ratchet clean + verify pass: the commit is KEPT (new HEAD != BEFORE_SHA, no revert), journal 'repaired'" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && echo 0 || { printf '%s\n' "$W_OUT" | grep -q 'KEPT' && ! printf '%s\n' "$W_OUT" | grep -q "head=$B" && grep -q 'mode=on decision=repaired' "$SD/ts_repair.log" && echo 1 || echo 0; })"
ok "wiring ON: the aider got the touched file pre-loaded and exactly one call was made" "$([ "$(grep -c '^aider ' "$T/aider.log")" = 1 ] && [ "$(has "$T/aider.log" '--file web/src/a.ts')" = 1 ] && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; touch "$T/tsc_still_red"; wire on commit 1; rm -f "$T/tsc_still_red"
ok "wiring ON + attempt commits but the ratchet is STILL red: reverted to BEFORE_SHA (the attempt's commit is dropped), journal 'still-red'" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && printf '%s\n' "$W_OUT" | grep -q "head=$B" && grep -q 'decision=still-red' "$SD/ts_repair.log" && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; STUB_VERIFY=fail wire on commit 1
ok "wiring ON + ratchet clean but the verify is RED: reverted, journal 'verify-red'" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && printf '%s\n' "$W_OUT" | grep -q "head=$B" && grep -q 'decision=verify-red' "$SD/ts_repair.log" && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; wire on none 1
ok "wiring ON + aider changed nothing: reverted, journal 'no-change'" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && grep -q 'decision=no-change' "$SD/ts_repair.log" && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; wire on commit 4
ok "wiring ON + 4 net-new errors (over the cap): reverted with NO aider call, journal 'too-many-errors'" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && [ ! -s "$T/aider.log" ] && grep -q 'decision=too-many-errors' "$SD/ts_repair.log" && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; wire on commit 1; : > "$T/aider.log"
# second regression on the same item the same day: one attempt only
mkrepo_keep(){ :; }
B="$(cat "$T/base")"; A="$(cat "$T/after")"; mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"
W_OUT="$( cd "$T/r" && export OVN_TS_REPAIR=on AIDER_MODE=commit PATH="$BIN:$PATH"; BEFORE_SHA="$B"; AFTER_SHA="$A"; repo=/x/r; id=item7; task_log="$T/task.log"; _ovn_land_sha="$A"; max_files=2; _ovn_ts_add=1; TSC_OUT="TSC-RATCHET-REGRESSION x (this commit added 1)
$ERRS"; f(){ source "$BLOCK"; echo KEPT; }; f 2>/dev/null; echo "head=$(git rev-parse HEAD)" )"
ok "wiring ON: the same item regressing again the same day gets NO second attempt (hard cap 1), reverted" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && [ ! -s "$T/aider.log" ] && tail -1 "$SD/ts_repair.log" | grep -q 'decision=item-already-tried' && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; wire on commit 1 >/dev/null 2>&1
W_ERR="$(printf '%s\n' "x")"
# review 2026-12-01: the repaired commit must pass the same integrity gate as the other fix-ups (a repair that undoes the item is reset), and a dirty tree is not a clean repair
ovn_fixup_integrity_gate(){ echo "gate $*" >> "$T/gate.log"; if [ -f "$T/gate_fail" ]; then git reset --hard "$2" --quiet; OVN_FXI_STATUS="no-op(fixup-undid-item)"; return 1; fi; return 0; }
rm -rf "${SD:?}"/*; : > "$T/gate.log"; touch "$T/gate_fail"; wire on commit 1; rm -f "$T/gate_fail"
ok "wiring ON + the integrity gate says the repair undid the item: status no-op(fixup-undid-item) is echoed (not the ts-regression revert), tree at BEFORE_SHA, journal 'undid-item'" "$(printf '%s\n' "$W_OUT" | grep -q 'no-op(fixup-undid-item)' && ! printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && printf '%s\n' "$W_OUT" | grep -q "head=$B" && grep -q 'decision=undid-item' "$SD/ts_repair.log" && echo 1 || echo 0)"
ok "wiring ON: the integrity gate is called with phase tsrepair, BEFORE_SHA and the pre-repair sha" "$(grep -q "^gate tsrepair $B $A " "$T/gate.log" && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; : > "$T/gate.log"; wire on commit 1
ok "wiring ON + the integrity gate passes: still KEPT" "$(printf '%s\n' "$W_OUT" | grep -q 'KEPT' && grep -q 'decision=repaired' "$SD/ts_repair.log" && echo 1 || echo 0)"
rm -rf "${SD:?}"/*; wire on commitdirty 1
ok "wiring ON + the attempt commits but leaves a tracked edit uncommitted: reverted (journal 'dirty-tree'), tree clean at BEFORE_SHA" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && printf '%s\n' "$W_OUT" | grep -q "head=$B" && grep -q 'decision=dirty-tree' "$SD/ts_repair.log" && [ -z "$(git -C "$T/r" status --porcelain --untracked-files=no)" ] && echo 1 || echo 0)"
unset -f ovn_fixup_integrity_gate
# error lines only in an UNTOUCHED file -> nothing to feed
rm -rf "${SD:?}"/*; mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"; : > "$T/aider.log"
W_OUT="$( cd "$T/r" && export OVN_TS_REPAIR=on AIDER_MODE=commit PATH="$BIN:$PATH"; BEFORE_SHA="$B"; AFTER_SHA="$A"; repo=/x/r; id=item8; task_log="$T/task.log"; _ovn_land_sha="$A"; max_files=2; _ovn_ts_add=1; TSC_OUT="TSC-RATCHET-REGRESSION x (this commit added 1)
src/b.ts(9,1): error TS2304: elsewhere"; f(){ source "$BLOCK"; echo KEPT; }; f 2>/dev/null; echo "head=$(git rev-parse HEAD)" )"
ok "wiring ON: errors only in files the commit did not touch -> no attempt (journal no-target-in-touched-files), reverted" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && [ ! -s "$T/aider.log" ] && grep -q 'decision=no-target-in-touched-files' "$SD/ts_repair.log" && echo 1 || echo 0)"
# q-ts-recorder (2026-12-03): TS2307-only (missing module = an orphan test item) is never repairable by editing the test: no attempt, journal says why
. "$LIB"
ok "lib only2307: all-TS2307 output is recognised" "$(printf 'x.ts(2,30): error TS2307: Cannot find module "../a"\n' | ovn_ts_repair_only2307 && echo 1 || echo 0)"
ok "lib only2307: a mix with TS2322 is NOT excluded" "$(printf 'x.ts(2,30): error TS2307: nope\ny.ts(1,1): error TS2322: bad\n' | ovn_ts_repair_only2307 && echo 0 || echo 1)"
ok "lib only2307: no error lines is NOT excluded" "$(printf 'TSC-RATCHET-OK\n' | ovn_ts_repair_only2307 && echo 0 || echo 1)"
ok "lib only2307: OVN_TS_2307_EXCLUDE=off disables it" "$(printf 'x.ts(2,30): error TS2307: nope\n' | OVN_TS_2307_EXCLUDE=off ovn_ts_repair_only2307 && echo 0 || echo 1)"
rm -rf "${SD:?}"/*; mkrepo; B="$(cat "$T/base")"; A="$(cat "$T/after")"; : > "$T/aider.log"
W_OUT="$( cd "$T/r" && export OVN_TS_REPAIR=on AIDER_MODE=commit PATH="$BIN:$PATH"; BEFORE_SHA="$B"; AFTER_SHA="$A"; repo=/x/r; id=item9; task_log="$T/task.log"; _ovn_land_sha="$A"; max_files=2; _ovn_ts_add=1; TSC_OUT="TSC-RATCHET-REGRESSION x (this commit added 1)
web/src/a.ts(1,1): error TS2307: Cannot find module '../useThing' or its corresponding type declarations."; f(){ source "$BLOCK"; echo KEPT; }; f 2>/dev/null; echo "head=$(git rev-parse HEAD)" )"
ok "wiring ON + only TS2307 in a touched file: NO aider call, reverted, journal only-ts2307-orphan-test" "$(printf '%s\n' "$W_OUT" | grep -q 'reverted(ts-regression)' && [ ! -s "$T/aider.log" ] && grep -q 'decision=only-ts2307-orphan-test' "$SD/ts_repair.log" && echo 1 || echo 0)"
# the shadow journal row (ts_fixup_shadow.log) says would-attempt=no for TS2307-only reverts (the old journal said yes for 24 of 24 gitlark rows)
SNIP="$T/snip.sh"; python3 - "$RO" "$SNIP" <<'PY'
import sys
s = open(sys.argv[1]).read()
a = s.index("_ovn_ts_wa=$(["); b = s.index("ts_fixup_shadow.log\" 2>/dev/null", a)
open(sys.argv[2], "w").write(s[a:s.index("\n", b) + 1])
PY
mkdir -p "$T/fx/state"
fx_run(){ ( SCRIPT_DIR="$T/fx"; repo=/x/gitlark; id=ongoing-gitlark; _ovn_ts_add=1; _ovn_ts_errs="e"; TSC_OUT="$1"; source "$SNIP" ) 2>/dev/null; tail -1 "$T/fx/state/ts_fixup_shadow.log" 2>/dev/null; }
rm -f "$T/fx/state/ts_fixup_shadow.log"
ok "shadow row: TS2307-only -> would-attempt=no with the [only-TS2307] tag" "$(fx_run "TSC-RATCHET-REGRESSION x (this commit added 1)
a.ts(1,1): error TS2307: Cannot find module" | grep -q 'would-attempt=no errors=\[only-TS2307\]' && echo 1 || echo 0)"
ok "shadow row: TS2322 (1 error) -> would-attempt=yes" "$(fx_run "TSC-RATCHET-REGRESSION x (this commit added 1)
a.ts(1,1): error TS2322: bad" | grep -q 'would-attempt=yes' && echo 1 || echo 0)"
# review 2026-12-03: ovn_tsc_gate.sh prints only the first 12 error lines of the whole type-check after `type errors B -> C`; an all-TS2307 sample with C > lines printed is NOT proof
L2307="x.ts(2,30): error TS2307: Cannot find module \"../a\""
TRUNC="TSC-RATCHET-REGRESSION r/web: type errors 14 -> 15 (this commit added 1; via: vue-tsc).
$(for _i in 1 2 3 4 5 6 7 8 9 10 11 12; do echo "$L2307"; done)"
COMPL="TSC-RATCHET-REGRESSION r/web: type errors 0 -> 2 (this commit added 2; via: vue-tsc).
$L2307
$L2307"
ok "lib only2307: a TRUNCATED all-TS2307 sample (12 lines shown, 15 errors counted) is NOT excluded (a net-new TS2322 may sit past line 12)" "$(printf '%s\n' "$TRUNC" | ovn_ts_repair_only2307 && echo 0 || echo 1)"
ok "lib only2307: a COMPLETE all-TS2307 view (2 shown, 2 counted) is excluded" "$(printf '%s\n' "$COMPL" | ovn_ts_repair_only2307 && echo 1 || echo 0)"
ok "lib only2307: SYNTAX regression (TS1xxx lines) is never only-TS2307" "$(printf 'TSC-RATCHET-REGRESSION r/web: SYNTAX errors 0 -> 1 (TS1xxx).\na.ts(1,1): error TS1005: x expected\n' | ovn_ts_repair_only2307 && echo 0 || echo 1)"
ok "lib only2307: vue-tsc pretty format with a localized message is still TS2307 (the code is language independent)" "$(printf 'src/a.ts:3:9 - error TS2307: Kann das Modul nicht finden\n' | ovn_ts_repair_only2307 && echo 1 || echo 0)"
ok "lib only2307: a lower-case 'error ts2307' is not a tsc line, so it is not excluded" "$(printf 'x.ts(1,1): error ts2307: nope\n' | ovn_ts_repair_only2307 && echo 0 || echo 1)"
unset OVN_TS_REPAIR

# ---------------- mutants ----------------
if [ "${QTR_MUTANTS:-0}" = 1 ]; then
  nm=0; nk=0; sv=""
  mt(){   # mt <name> <file lib|ro> -- <python code editing s>
    local name="$1" which="$2"; shift 3; local code="$1" md="$T/mut_$name"
    rm -rf "${md:?}"; mkdir -p "$md/scripts" "$md/test"; cp "$OQ/run_overnight.sh" "$md/run_overnight.sh"; cp "$LIB" "$md/scripts/lib_ts_repair.sh"; cp "$HERE/lib_safe_tmp.sh" "$md/test/"; cp "$0" "$md/test/test_q_ts_repair.sh"
    local f="$md/scripts/lib_ts_repair.sh"; [ "$which" = ro ] && f="$md/run_overnight.sh"
    python3 - "$f" "$code" <<'PY' || { echo "  MUTANT $name not applicable"; fail=$((fail+1)); return 0; }
import sys
p, code = sys.argv[1:3]; s = open(p).read(); ns = {"s": s}; exec(code, ns)
if ns["s"] == s: sys.exit(3)
open(p, "w").write(ns["s"])
PY
    nm=$((nm+1))
    mres="$(QTR_OQ="$md" QTR_MUTANTS=0 bash "$md/test/test_q_ts_repair.sh" 2>&1)"
    if printf '%s\n' "$mres" | grep -q '^  FAIL'; then nk=$((nk+1)); else sv="$sv $name"; echo "  SURVIVED mutant: $name"; fail=$((fail+1)); fi
    rm -rf "${md:?}"
  }
  mt T01-default-on lib -- 's=s.replace("${OVN_TS_REPAIR:-off}","${OVN_TS_REPAIR:-on}",1)'
  mt T02-boundary-off-by-one lib -- 's=s.replace("[ \"$added\" -le \"$max\" ]","[ \"$added\" -lt \"$max\" ]",1)'
  mt T03-no-per-item-cap lib -- 's=s.replace("[ -e \"$sd/ts_repair/attempted/","[ -e \"$sd/ts_repair/attempted_off/",1)'
  mt T04-marker-after-call lib -- 's=s.replace("mkdir -p \"$sd/ts_repair/attempted\" 2>/dev/null && : > \"$sd/ts_repair/attempted/${repo}__${id//[^A-Za-z0-9._-]/_}__$day\" 2>/dev/null","true",1).replace("  head=\"$(git rev-parse HEAD 2>/dev/null)\"\n","  mkdir -p \"$sd/ts_repair/attempted\"; : > \"$sd/ts_repair/attempted/${repo}__${id//[^A-Za-z0-9._-]/_}__$day\"\n  head=\"$(git rev-parse HEAD 2>/dev/null)\"\n",1)'
  mt T05-budget-not-booked lib -- 's=s.replace("printf \x27%s\\n\x27 $((used + dur)) > \"$sd/ts_repair/gpu_secs_$day\" 2>/dev/null","true",1)'
  mt T06-no-budget-cap lib -- 's=s.replace("[ \"$used\" -lt \"$cap\" ] ||","[ 1 -lt 2 ] ||",1).replace("[ \"$to\" -le \"$rem\" ] || to=\"$rem\"","true",1).replace("[ \"$to\" -ge 30 ] ||","true ||",1)'
  mt T07-timeout-ignored lib -- 's=s.replace("timeout \"$to\" aider","timeout 100000 aider",1)'
  mt T08-errors-not-filtered lib -- 's=s.replace("| head -n 12\n}\n\novn_ts_repair_files","| head -n 12 | cat\n}\n\novn_ts_repair_files",1).replace("for(i=1;i<=n;i++){t=a[i]; if(t==p ||","for(i=1;i<=n;i++){t=a[i]; if(1 ||",1)'
  mt T09-rc-always-0 lib -- 's=s.replace("  [ -n \"$head\" ] && [ \"$head\" != \"$after\" ] && return 0\n  return 3","  return 0",1)'
  mt T10-revert-unconditional ro -- 's=s.replace("if [ \"$_ovn_ts_rep\" != 1 ]; then","if true; then",1)'
  mt T11-keep-without-ratchet-recheck ro -- 's=s.replace("if echo \"$TSC_OUT\" | grep -q \"TSC-RATCHET-REGRESSION\"; then\n                  ovn_ts_repair_journal","if false; then\n                  ovn_ts_repair_journal",1)'
  mt T12-keep-with-red-verify ro -- 's=s.replace("if [ \"$VERIFY_RESULT\" = \"fail\" ]; then\n                    ovn_ts_repair_journal","if false; then\n                    ovn_ts_repair_journal",1)'
  mt T13-shadow-calls-aider ro -- 's=s.replace("elif [ \"$_ovn_ts_mode\" = shadow ]; then","elif false; then",1)'
  mt T14-decision-ignored ro -- 's=s.replace("if [ \"${_ovn_ts_dec%% *}\" != ok ]; then","if false; then",1)'
  mt T15-mode-off-ignored ro -- 's=s.replace("if [ \"$(ovn_ts_repair_mode)\" != off ]; then\n            _ovn_ts_mode","if true; then\n            _ovn_ts_mode",1)'
  mt T16-no-integrity-gate ro -- 's=s.replace("declare -F ovn_fixup_integrity_gate >/dev/null 2>&1 && ! ovn_fixup_integrity_gate tsrepair","false && ! ovn_fixup_integrity_gate tsrepair",1)'
  mt T17-dirty-tree-kept ro -- 's=s.replace("elif [ -n \"$(git status --porcelain --untracked-files=no 2>/dev/null)\" ]; then","elif false; then",1)'
  mt T18-2307-exclude-ignored lib -- 's=s.replace("[ \"${OVN_TS_2307_EXCLUDE:-on}\" = off ] && return 1","return 1",1)'
  mt T19-2307-not-in-repair-chain ro -- 's=s.replace("elif printf \x27%s\\n\x27 \"$TSC_OUT\" | ovn_ts_repair_only2307; then","elif false; then",1)'
  mt T20-2307-not-in-shadow-row ro -- 's=s.replace("then _ovn_ts_wa=no;","then :;",1)'
  mt T21-2307-all-vs-any lib -- 's=s.replace("if ($0 !~ /error TS2307:/) o++","if ($0 ~ /error TS2307:/) o++",1)'
  mt T22-2307-truncated-sample-trusted lib -- 's=s.replace("(hn == 0 || n >= c)","1",1)'
  echo "  mutants: $nk of $nm killed${sv:+; SURVIVORS:$sv}"
fi
echo "q-ts-repair: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
