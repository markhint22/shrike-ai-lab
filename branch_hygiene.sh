#!/usr/bin/env bash
#
# branch_hygiene.sh — daily branch reconciliation for the overnight fleet.
#
# WHY THIS EXISTS
#   The overnight runner commits agent work to a persistent `$FEAT`
#   branch per repo and (by original design) "never touches main — you review and
#   merge yourself". That manual step lapsed, so `$FEAT` silently
#   drifted 40-90 commits ahead of `main` in several repos = orphaned work.
#
#   This script makes that reconciliation automatic and daily, so work either
#   LANDS on main (when it passes the gate) or is LOUDLY FLAGGED for review —
#   it can never again silently accumulate.
#
# WHAT IT DOES, per managed repo:
#   1. git fetch --prune  (drop local refs whose remote is gone)
#   2. delete branches already merged into main   (local + remote)
#   3. delete stale dated overnight/YYYY-MM-DD/* branches older than KEEP_DAYS
#   4. reconcile $FEAT -> main behind a build+test GATE:
#         green -> merge --no-ff into main, push (auto-deploy),
#                  then fast-forward $FEAT to main (kept in sync)
#         red   -> DO NOT merge; drop a NEEDS-REVIEW flag file + report line
#   5. append a one-line-per-repo summary to $REPORT_FILE (if set)
#
# SAFETY
#   - Never force-pushes. Never deletes main, $FEAT, or dependabot/*.
#   - All merges are conflict-checked first; a conflicted merge is aborted + flagged.
#   - Per-repo opt-out: set auto_merge=false for a repo to FLAG-ONLY (prune still runs).
#   - Idempotent: safe to run repeatedly.
#
# USAGE
#   branch_hygiene.sh --from-config          # repos from recurring_tasks.json
#   branch_hygiene.sh /path/to/repo ...      # explicit repo paths
#   KEEP_DAYS=3 AUTO_MERGE_DEFAULT=true branch_hygiene.sh --from-config
#
set -uo pipefail
# 2026-10-04: GUT also descends into tests/*/ (release/battle/steam were never run). Verified green on xlite claude/feature (389 scripts, 2862 tests, 0 failing).
# Kill switch: OVN_GUT_SUBDIRS=off. 2026-10-13: the flag now comes from lib_gut_xml.sh gut_subdirs_flag (sourced below) so the per-cycle verify in run_overnight.sh shares ONE definition.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEEP_DAYS="${KEEP_DAYS:-3}"                       # keep dated overnight/* this many days
AUTO_MERGE_DEFAULT="${AUTO_MERGE_DEFAULT:-true}"  # gated auto-merge on green tests
TEST_TIMEOUT="${TEST_TIMEOUT:-900}"               # seconds for the test/build gate
STATE_DIR="${STATE_DIR:-$SCRIPT_DIR/state}"
REPORT_FILE="${REPORT_FILE:-}"                    # optional markdown report to append to
DRY_RUN="${DRY_RUN:-0}"                           # 1 = log mutations instead of running them
# shellcheck source=./scripts/lib_lock.sh
source "$SCRIPT_DIR/scripts/lib_lock.sh"
# 2026-09-29: ovn_pytest_par_args - import-guarded pytest-xdist flag for the repos measured to pass
# under it (see that file). Falls back to serial if the lib is somehow missing.
# shellcheck source=./scripts/lib_pytest_parallel.sh
source "$SCRIPT_DIR/scripts/lib_pytest_parallel.sh" 2>/dev/null || ovn_pytest_par_args(){ :; }
# shellcheck source=./scripts/lib_tree_guard.sh
source "$SCRIPT_DIR/scripts/lib_tree_guard.sh" 2>/dev/null || ovn_abs_symlinks(){ :; }
# 2026-11-11 (q-infra-gates): gradle host-infra classification (daemon on a replaced JDK). Lib absent = the old single run, no classification.
# shellcheck source=./scripts/lib_gradle_infra.sh
source "$SCRIPT_DIR/scripts/lib_gradle_infra.sh" 2>/dev/null || { OVN_GRADLE_INFRA_RED=0; ovn_gradle_run(){ ( cd "$1" && export ANDROID_HOME="$HOME/android-sdk" && [ -f local.properties ] || echo "sdk.dir=$ANDROID_HOME" > local.properties && timeout "${3:-900}" ./gradlew test --console=plain ) > "$2" 2>&1; }; ovn_gradle_infra_alert(){ :; }; ovn_gradle_infra_red_count(){ echo 0; }; }
declare -F ovn_gradle_infra_red_count >/dev/null 2>&1 || ovn_gradle_infra_red_count(){ echo 0; }   # stale lib from a partial deploy: no counter = the first-version behaviour
# shellcheck source=./scripts/lib_gut_xml.sh
# 2026-10-01: correct GUT green check (root <testsuites failures/errors) - the old grep 'failures="0"' matched any per-file line and passed red suites.
source "$SCRIPT_DIR/scripts/lib_gut_xml.sh" 2>/dev/null || { gut_xml_green(){ return 1; }; gut_xml_summary(){ echo "lib_gut_xml.sh missing"; }; gut_xml_emit_fail_ids(){ :; }; }
# partial-deploy guard (2026-10-13, review of package gate): a lib_gut_xml.sh that sources fine but PREDATES gut_subdirs_flag/gut_load_failure_line (rsync order, stale live copy) must not leave
# them undefined - an undefined gut_load_failure_line made the hygiene gate MERGE a parse-broken tests/<sub> script. Define each fallback only when the function is missing.
declare -F gut_subdirs_flag >/dev/null 2>&1 || gut_subdirs_flag(){ [ "${OVN_GUT_SUBDIRS:-on}" = "off" ] || printf '%s' "-ginclude_subdirs"; }
declare -F gut_load_failure_line >/dev/null 2>&1 || gut_load_failure_line(){ grep -m1 -E 'Failed to load script|Failed to compile depended scripts' "${1:-/dev/null}" 2>/dev/null; }
GUT_SUBDIRS="$(gut_subdirs_flag)"
FEAT="${HYGIENE_FEATURE_BRANCH:-overnight/feature}"  # land which agent branch: overnight/feature (27B) | claude/feature (Claude)
NOW_EPOCH="$(date +%s)"

# LOCK MODEL (rewritten 2026-09-07 — root-cause fix for "hygiene never lands"):
#   The OLD design took run_overnight.sh's run.lock. But run_overnight holds that lock for its
#   ENTIRE daemon lifetime (exec 200>run.lock; flock -n at startup — never released between cycles),
#   so `flock -w 600 run.lock` here ALWAYS timed out and hygiene skipped EVERY hour. overnight/feature
#   then piled up (gitlark hit +64 vs develop) and queue_health fired "hygiene stalled" — correctly.
#   The old comment's iptv "$FEAT diverged" race came from hygiene PUSHING origin/$FEAT while the fleet
#   pushed it too. FIX: hygiene now (1) never waits on the fleet — it only writes origin/develop, which
#   the fleet never touches, via /tmp worktrees, so it's safe to run concurrently; (2) never pushes
#   origin/$FEAT (that lockstep push is gone — reconcile_branches.sh owns develop->feature). We take a
#   DEDICATED non-blocking lock only to stop two hygiene passes overlapping.
# 2026-09-18: migrated to the shared scripts/lib_lock.sh helper (see that file for
# the full root-cause writeup - billwatch's hygiene lost this lock race on
# effectively every scheduled tick for 5+ days, silently, until a manual audit
# caught it). Same bounded-wait behavior as the point-fix this replaces, plus an
# ntfy alert if the wait itself times out - the actual "something is stuck, not
# just briefly busy" signal nothing surfaced before.
source "$SCRIPT_DIR/scripts/lib_lock.sh"
HYGIENE_LOCK_FILE="$STATE_DIR/hygiene.lock"
# 2026-10-13 (package reconcile-llm-resolve-gate): HYGIENE_GATE_ONLY=1 is the gate-only entry reconcile_branches.sh's LLM-assisted resolve calls (see the hook above the repo loop):
# it runs ONE run_gate and exits, never merges/pushes/prunes, so it must not take (or wait on) the hygiene pass lock either. Flag unset = byte-identical behaviour.
if [ "${HYGIENE_GATE_ONLY:-0}" != 1 ] && ! acquire_lock "$HYGIENE_LOCK_FILE" 201 "${HYGIENE_LOCK_WAIT:-0}" branch-hygiene; then
  exit 0
fi

# Per-repo auto-merge opt-out (basename). Set to "false" to flag-only (no merge to main).
# 2026-08-25: per explicit user decision, billwatch + shrike-labs-website are now
# treated EXACTLY like the other repos — green (gated) work auto-merges to main,
# which for these two means an autonomous PRODUCTION deploy. The build+test gate
# is the only guard (nothing merges unless tests ran green). Re-add an entry here
# as [name]=false to restore human-approved deploys for any repo.
declare -A AUTO_MERGE_OVERRIDE=(
  # 2026-08-25: temporarily flag-only again for the two LIVE PRODUCTION sites
  # during the Qwen3-Coder trial. The coder is 20x faster but showed rough edges
  # (syntax errors -> tests:FAIL) on night 1, so don't let it auto-deploy to prod
  # until it proves reliable. Re-empty this to restore full auto-merge.
  [billwatch]=true
  [shrike-labs-website]=true
)

log()  { echo "[branch-hygiene $(date '+%F %H:%M:%S')] $*"; }
# 2026-10-10 (F7): the gates streamed their FULL pytest/gradle output into the cron log (logs/branch_hygiene.log reached 136 MB / 1.5M lines, nothing
# rotates it, post-incident greps took minutes). hyg_gate_cap sits at the end of those two pipes: the raw output goes to ONE per-run file
# (logs/hygiene_gate/<ts>.<repo>.<kind>.XXXXXX, pruned after OVN_HYGIENE_GATE_KEEP_DAYS=3), the main log keeps the first OVN_HYGIENE_GATE_HEAD=30 and the last
# OVN_HYGIENE_GATE_TAIL=150 lines (the failure summary is at the end) plus one pointer line, and an output that small is passed through untouched. The gate's
# exit code is unaffected. OVN_HYGIENE_GATE_LOG=full restores the old unbounded stream; if the per-run file cannot be created the output is streamed as before (never
# lose diagnostics to save space).
# The PYTEST gate does NOT pipe into hyg_gate_cap (hyg_gate_run below): a pipe is only closed when EVERY holder of its write end has exited, so a test that leaked a
# detached daemon (start_new_session survives `timeout`'s kill) kept the gate - and the fd-223 per-repo verify lock held around it - blocked until that daemon exited
# (reproduced 2026-10-10: rc=124 after 1 s but the call returned after the daemon's 8 s sleep; a real leaked server would hang the hygiene run for good). The gate's output
# goes to a file instead, the function waits only for the gate's own process, and the cap then reads the finished file. (Cost: output appears when the gate ends, not live.)
hyg_gate_cap() {   # $1 = kind label (pytest|gradle); stdin = the gate's raw output; $repo comes from the calling run_gate
  if [ "${OVN_HYGIENE_GATE_LOG:-capped}" = "full" ]; then cat; return 0; fi
  local kind="${1:-gate}" dir="${OVN_HYGIENE_GATE_DIR:-$SCRIPT_DIR/logs/hygiene_gate}" f="" n hn tn
  hn="${OVN_HYGIENE_GATE_HEAD:-30}"; tn="${OVN_HYGIENE_GATE_TAIL:-150}"
  case "$hn$tn" in ''|*[!0-9]*) hn=30; tn=150;; esac
  if mkdir -p "$dir" 2>/dev/null; then
    f="$(mktemp "$dir/$(date +%Y%m%d-%H%M%S).$(basename "${repo:-repo}").$kind.XXXXXX" 2>/dev/null)" || f=""
    find "${dir:?}" -maxdepth 1 -type f -mtime +"${OVN_HYGIENE_GATE_KEEP_DAYS:-3}" -exec rm -f {} + 2>/dev/null
  fi
  if [ -z "$f" ]; then cat; return 0; fi
  cat > "$f"
  n="$(wc -l < "$f" | tr -d ' ')"
  if [ "$n" -le $((hn + tn)) ]; then cat "$f"; rm -f "$f"; return 0; fi
  head -n "$hn" "$f"
  log "  gate $kind: $((n - hn - tn)) of $n output lines omitted here; full output kept in $f"
  tail -n "$tn" "$f"
}
# hyg_gate_run <kind> <dir> <cmd...>: run <cmd> in <dir> (stdout+stderr -> a temp FILE, never a pipe), wait for that process only, feed the finished file to hyg_gate_cap and
# return the command's own exit status (124 = timeout(1) fired). Leaked detached children of the command can no longer delay the return. OVN_HYGIENE_GATE_LOG=full (or no
# temp file) keeps the old direct stream to the log.
hyg_gate_run() {
  local kind="$1" dir="$2" tmp rc; shift 2
  tmp=""
  if [ "${OVN_HYGIENE_GATE_LOG:-capped}" != "full" ]; then tmp="$(mktemp 2>/dev/null)" || tmp=""; fi
  if [ -z "$tmp" ]; then ( cd "$dir" && "$@" 2>&1 ); return $?; fi
  ( cd "$dir" && "$@" ) > "$tmp" 2>&1; rc=$?
  hyg_gate_cap "$kind" < "$tmp"
  if [ "$rc" -ne 0 ] && declare -F hyg_infra_text >/dev/null 2>&1 && hyg_infra_text "$tmp"; then _GATE_INFRA_HIT=1; fi   # host storage exhaustion, not a red test (hyg_infra_decide; guarded like hyg_fail_detail)
  if [ "$rc" -ne 0 ] && declare -F hyg_fail_detail >/dev/null 2>&1; then _GATE_FAIL_DETAIL="$(hyg_fail_detail "$tmp")"; fi
  if declare -F hyg_rec_end >/dev/null 2>&1; then hyg_rec_end "$rc" "$kind" "$tmp" || true; fi   # q-gate-diag: failing ids + tail for the gate-failure record (guarded like the line above; never changes rc)   # the failing test for the streak alert (before the file is removed; guarded: test_hygiene_gate_cap extracts this function alone)
  rm -f "$tmp"
  return $rc
}
# hyg_gut_keep <gut output file>: keep the xlite GUT gate's raw output (the godot --import scan + the GUT run) next to the pytest gate files, as
# logs/hygiene_gate/<ts>.<repo>.gut.XXXXXX (same dir, name scheme and OVN_HYGIENE_GATE_KEEP_DAYS pruning as hyg_gate_cap). 2026-10-13 (platform-night P1): xlite's gate
# failed 4 passes in a row and logs/hygiene_gate held only pytest/gradle files - the GUT output that explained it was deleted by run_gate's early returns. The path is left in
# _GATE_GUT_KEEP; the call site below removes it again when the gate is GREEN (a failed gate keeps it). A file over HEAD+TAIL lines keeps its first OVN_HYGIENE_GATE_HEAD=30
# (min 200 here) and last OVN_HYGIENE_GATE_GUT_TAIL=3000 lines. OVN_HYGIENE_GATE_GUT_KEEP=off disables. Best effort: never changes the gate's result.
_GATE_GUT_KEEP=""
hyg_gut_keep() {
  [ "${OVN_HYGIENE_GATE_GUT_KEEP:-on}" = "off" ] && return 0
  local src="${1:-}" dir="${OVN_HYGIENE_GATE_DIR:-$SCRIPT_DIR/logs/hygiene_gate}" f n tn
  [ -s "$src" ] || return 0
  [ -n "${_GATE_GUT_KEEP:-}" ] && rm -f "$_GATE_GUT_KEEP"   # a retry run replaces the previous attempt's copy
  _GATE_GUT_KEEP=""
  mkdir -p "$dir" 2>/dev/null || return 0
  f="$(mktemp "$dir/$(date +%Y%m%d-%H%M%S).$(basename "${repo:-repo}").gut.XXXXXX" 2>/dev/null)" || return 0
  find "${dir:?}" -maxdepth 1 -type f -mtime +"${OVN_HYGIENE_GATE_KEEP_DAYS:-3}" -exec rm -f {} + 2>/dev/null
  tn="${OVN_HYGIENE_GATE_GUT_TAIL:-3000}"; case "$tn" in ''|*[!0-9]*) tn=3000;; esac
  n="$(wc -l < "$src" | tr -d ' ')"
  if [ "${n:-0}" -le $((tn + 200)) ]; then cat "$src" > "$f" 2>/dev/null; else { head -n 200 "$src"; echo "... $((n - 200 - tn)) of $n GUT output lines omitted ..."; tail -n "$tn" "$src"; } > "$f" 2>/dev/null; fi
  _GATE_GUT_KEEP="$f"
}
report(){ [ -n "$REPORT_FILE" ] && echo "$*" >> "$REPORT_FILE" || true; }

# --- gate-failure STREAK alert (2026-10-11, gutparity X1) -------------------------------------------------------------------------------------------
# xlite's overnight/feature gate failed 5 consecutive passes (05:03-09:03, one identical GUT test) and alerts.log said nothing: each pass only logged "gate FAILED" and wrote
# the per-repo review flag. hyg_gate_streak counts CONSECUTIVE failed gates (g==1) per (repo, feature branch) in state/hygiene_gate_streak/, resets on a green gate (g==0; g==2 =
# no gate available changes nothing), and appends ONE alerts.log 'warn' at OVN_HYG_STREAK_WARN (default 3) and ONE 'crit' at OVN_HYG_STREAK_CRIT (default 6) per streak (flags
# in the streak file = dedup), naming the failing test via ovn_extract_failure.sh (_GATE_FAIL_DETAIL, set by run_gate). OVN_HYG_STREAK_ALERT=off disables; DRY_RUN=1 never writes.
_GATE_FAIL_DETAIL=""
hyg_fail_detail() {   # <file with gate output or GUT-FAIL-ID lines> -> one line, never fails
  [ -s "${1:-}" ] && [ -x "$SCRIPT_DIR/scripts/ovn_extract_failure.sh" ] || return 0
  bash "$SCRIPT_DIR/scripts/ovn_extract_failure.sh" "$1" 2>/dev/null | cut -c1-300
  return 0
}
# --- gate-failure RECORDER (2026-12-01, package q-gate-diag; SHADOW-safe) ----------------------------------------------------------------------------------------------------
# 2026-11-30 iptv_apps' claude lane was red for 5 hours and nobody could tell why: the log keeps a capped head/tail and the docker/npm/migration steps discard their output. When
# run_gate fails it now writes ONE compact JSON record - failing step, exit code, duration, up to 40 failing test ids (pytest FAILED/ERROR, vitest FAIL, gradle FAILED), the last 30 output lines
# of that step, the docker build context + Dockerfile arg, the tip sha - to state/gate_fail_detail/<repo>-<lane>-<utc ts>.json (newest OVN_GATE_DIAG_KEEP=200 kept) and to the rolling
# state/gate_fail_last_<repo>.json. ovn_gate_red_report.py prints the cause from these. It ONLY writes files: every call is wrapped (subshell + `|| true`), uses ${var:-} for every
# expansion, and the wrapper returns the body's own exit status untouched. OVN_GATE_DIAG=off disables (and stops the extra temp files); DRY_RUN=1 and the HYGIENE_GATE_ONLY probe never write.
_GATE_STEP=""; _GATE_STEP_RC=""; _GATE_STEP_T0=0; _GATE_STEP_DUR=0; _GATE_STEP_CTX=""; _GATE_STEP_NOTE=""; _GATE_REC_IDS=""; _GATE_REC_IDS_N=0; _GATE_REC_TAIL=""; _GATE_REC_FIRST=""; _GATE_REC_FIRST_FB=0; _GATE_REC_LOG=""; _GATE_FLAKE_MATCH=""
hyg_rec_reset() { _GATE_STEP=""; _GATE_STEP_RC=""; _GATE_STEP_T0="$SECONDS"; _GATE_STEP_DUR=0; _GATE_STEP_CTX=""; _GATE_STEP_NOTE=""; _GATE_REC_IDS=""; _GATE_REC_IDS_N=0; _GATE_REC_TAIL=""; _GATE_REC_FIRST=""; _GATE_REC_FIRST_FB=0; _GATE_REC_LOG=""; _GATE_FLAKE_MATCH=""; return 0; }
hyg_rec_begin() { hyg_rec_reset; _GATE_STEP="${1:-}"; _GATE_STEP_CTX="${2:-}"; return 0; }   # <step name> [context]
hyg_rec_tmp() {   # a temp file for a step whose output used to be discarded; /dev/null when diagnostics are off or mktemp fails (the step then behaves exactly as before)
  local t=""
  [ "${OVN_GATE_DIAG:-on}" = off ] || t="$(mktemp 2>/dev/null)" || t=""
  [ -n "$t" ] && echo "$t" || echo /dev/null
  return 0
}
hyg_rec_rm() { case "${1:-}" in ''|/dev/null) ;; *) rm -f "$1" 2>/dev/null;; esac; return 0; }
hyg_rec_redact() {   # stdin -> stdout: common secret shapes replaced by [REDACTED] (review 2026-12-01: the record keeps 30 output lines + the kept log copy; an env echo / npm ERR / docker build arg can carry a token)
  LC_ALL=C sed -E \
    -e 's/-----BEGIN [A-Z ]*PRIVATE KEY-----.*/[REDACTED private key]/' \
    -e 's/gh[pousr]_[A-Za-z0-9]{16,}/[REDACTED]/g' -e 's/github_pat_[A-Za-z0-9_]{16,}/[REDACTED]/g' \
    -e 's/sk-[A-Za-z0-9_-]{16,}/[REDACTED]/g' -e 's/(AKIA|ASIA)[0-9A-Z]{16}/[REDACTED]/g' -e 's/xox[abprs]-[A-Za-z0-9-]{10,}/[REDACTED]/g' \
    -e 's/eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]*/[REDACTED]/g' \
    -e 's#(://)[^/@[:space:]]+:[^/@[:space:]]+@#\1[REDACTED]@#g' \
    -e 's/([Bb][Ee][Aa][Rr][Ee][Rr]|[Bb][Aa][Ss][Ii][Cc])[[:space:]]+[A-Za-z0-9._~+\/=-]{8,}/\1 [REDACTED]/g' \
    -e "s/(([Pp][Aa][Ss][Ss][Ww][Oo][Rr][Dd]|[Pp][Aa][Ss][Ss][Ww][Dd]|[Ss][Ee][Cc][Rr][Ee][Tt]|[Tt][Oo][Kk][Ee][Nn]|[Aa][Pp][Ii][Kk][Ee][Yy]|[Aa][Pp][Ii]_[Kk][Ee][Yy]|[Aa][Pp][Ii]-[Kk][Ee][Yy]|[Aa][Cc][Cc][Ee][Ss][Ss]_[Kk][Ee][Yy]|[Aa][Cc][Cc][Ee][Ss][Ss]-[Kk][Ee][Yy]|[Aa][Uu][Tt][Hh]|[Aa][Uu][Tt][Hh][Oo][Rr][Ii][Zz][Aa][Tt][Ii][Oo][Nn]|[Cc][Rr][Ee][Dd][Ee][Nn][Tt][Ii][Aa][Ll]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]_[Kk][Ee][Yy]|[Cc][Ll][Ii][Ee][Nn][Tt]_[Ss][Ee][Cc][Rr][Ee][Tt])[A-Za-z0-9_]*[\"']?[[:space:]]*[=:][[:space:]]*)(\"[^\"]*\"|'[^']*'|[^[:space:]\"',;]+)/\\1[REDACTED]/g" 2>/dev/null
  return 0
}
hyg_rec_sink() {   # <file>: stdin -> the LAST OVN_GATE_DIAG_MAXBYTES (20 MB) of it in <file>; memory bounded, writes the file only at the end, never fails and ALWAYS drains stdin: a full disk / file-size limit
  tail -c "${OVN_GATE_DIAG_MAXBYTES:-20000000}" > "${1:-/dev/null}" 2>/dev/null   # can therefore never kill or fail the build step that feeds it (a plain `> file` redirect can: ENOSPC / SIGXFSZ in the child)
  cat > /dev/null 2>&1
  return 0
}
hyg_rec_cap() {   # <kind pytest|vitest|gradle|text> <output file>: fill _GATE_REC_IDS / _GATE_REC_IDS_N / _GATE_REC_TAIL
  local k="${1:-}" f="${2:-}" esc; esc=$'\033'
  [ -s "$f" ] || return 0
  _GATE_REC_TAIL="$(tail -c 200000 "$f" 2>/dev/null | tail -n 30 | tr -d '\000' | sed "s/${esc}\[[0-9;]*[A-Za-z]//g" | cut -c1-400)"
  case "$k" in
    pytest) _GATE_REC_IDS="$(grep -aE '^(FAILED|ERROR) ' "$f" 2>/dev/null | sed -E 's/^(FAILED|ERROR) //; s/ - .*$//' | awk '!s[$0]++' | cut -c1-300)";;
    vitest) _GATE_REC_IDS="$(sed "s/${esc}\[[0-9;]*[A-Za-z]//g" "$f" 2>/dev/null | sed -nE 's/^[[:space:]]*FAIL[[:space:]]+//p' | awk '!s[$0]++' | cut -c1-300)";;
    gradle) _GATE_REC_IDS="$(grep -aE ' FAILED$' "$f" 2>/dev/null | grep -avE '^(> Task|FAILURE|Execution failed)' | sed -E 's/ FAILED$//' | awk '!s[$0]++' | cut -c1-300)";;
    *) _GATE_REC_IDS="";;
  esac
  _GATE_REC_FIRST="$(grep -a -m1 -E '^E  |Traceback|ImportError|ModuleNotFoundError|AssertionError|error TS[0-9]+|Cannot find module|COPY failed|MULTIPLE HEADS|SCRIPT ERROR' "$f" 2>/dev/null | sed "s/${esc}\[[0-9;]*[A-Za-z]//g" | cut -c1-300)" || _GATE_REC_FIRST=""
  # q-ts-recorder (2026-12-03): the old patterns found nothing in vitest's stdout (iptv_apps 12-02: 7 red gates, ids=[] first=""). Fill ONLY what is still empty from
  # ovn_gate_extract.py (vitest ❯ / FAIL / coverage-threshold, tsc, eslint, gradle, docker, first non-warning line). OVN_GATE_EXTRACT=off restores the old result.
  if [ "${OVN_GATE_EXTRACT:-on}" != off ] && { [ "$k" = vitest ] || [ -z "$_GATE_REC_IDS" ] || [ -z "$_GATE_REC_FIRST" ]; } && [ -f "${SCRIPT_DIR:-/nonexistent}/scripts/ovn_gate_extract.py" ]; then
    local _x _xf _xi _xt="" _xfb=0; type -P timeout >/dev/null 2>&1 && _xt="timeout 20"
    _x="$(OVN_GX_MARK=1 $_xt python3 -I "$SCRIPT_DIR/scripts/ovn_gate_extract.py" "$k" "$f" 2>/dev/null)" || _x=""
    _xf="$(printf '%s\n' "$_x" | head -n 1)"; _xi="$(printf '%s\n' "$_x" | tail -n +2)"
    # review 2026-12-03: a first line the extractor only guessed (first non-warning line, marked with \x1f) must not outrank _GATE_FAIL_DETAIL on the gate-fail log line (GUT/xlite: "Godot Engine v4..." replaced "GUT script failed to load/compile: ...")
    case "$_xf" in $'\037'*) _xf="${_xf#?}"; _xfb=1;; esac
    [ -n "$_GATE_REC_FIRST" ] || { _GATE_REC_FIRST="$_xf"; _GATE_REC_FIRST_FB="$_xfb"; }
    if [ -n "$_xi" ] && { [ -z "$_GATE_REC_IDS" ] || [ "$k" = vitest ]; }; then _GATE_REC_IDS="$_xi"; fi   # vitest: the extractor's ids win (file-level FAIL lines lose their trailing [ file ] and the stdout/stderr duplicates collapse)
  fi
  _GATE_REC_IDS_N="$(printf '%s' "$_GATE_REC_IDS" | grep -c . 2>/dev/null)" || _GATE_REC_IDS_N=0
  _GATE_REC_IDS="$(printf '%s\n' "$_GATE_REC_IDS" | head -n 500)"   # the per-run record keeps 40, state/gate_failures.jsonl up to 500
  return 0
}
hyg_rec_end() {   # <rc> <kind> [output file]: stamp the step's exit code + duration; on a failure harvest ids/tail from the file
  local rc="${1:-1}" kind="${2:-text}" f="${3:-}"
  _GATE_STEP_RC="$rc"; _GATE_STEP_DUR=$(( SECONDS - ${_GATE_STEP_T0:-0} )) 2>/dev/null || _GATE_STEP_DUR=0
  if [ "$rc" != 0 ] && [ "${OVN_GATE_DIAG:-on}" != off ] && [ -n "$f" ] && [ "$f" != /dev/null ] && [ -s "$f" ]; then hyg_rec_cap "$kind" "$f" 2>/dev/null || true; hyg_rec_keep "$f" "$rc" 2>/dev/null || true; fi
  return 0
}
# hyg_rec_keep <output file> <rc>: the COMPLETE output of a FAILING step, kept BEFORE any head/tail cap, as logs/hygiene_gate/failed/<ts>.<repo>.<step>.rc<rc>.log (first 20 MB; failing runs are pruned after
# OVN_GATE_DIAG_FAIL_DAYS=14 days, the capped log dir after 3). Sets _GATE_REC_LOG. Best effort: never changes a gate result.
hyg_rec_keep() {
  local f="${1:-}" rc="${2:-1}" d="${OVN_HYGIENE_GATE_DIR:-${SCRIPT_DIR:-.}/logs/hygiene_gate}/failed" dst st
  _GATE_REC_LOG=""
  [ -s "$f" ] && mkdir -p "$d" 2>/dev/null && [ -w "$d" ] || return 0
  st="${_GATE_STEP:-step}"; st="${st//[^A-Za-z0-9._-]/_}"
  dst="$d/$(date +%Y%m%d-%H%M%S).$(basename "${repo:-repo}").$st.rc$rc.log"
  head -c 20000000 "$f" 2>/dev/null | hyg_rec_redact > "$dst" 2>/dev/null; [ -s "$dst" ] || { rm -f "$dst" 2>/dev/null; return 0; }   # redacted copy (secret shapes -> [REDACTED])
  _GATE_REC_LOG="$dst"
  find "${d:?}" -maxdepth 1 -type f -mtime +"${OVN_GATE_DIAG_FAIL_DAYS:-14}" -exec rm -f {} + 2>/dev/null
  return 0
}
hyg_rec_text() {   # <kind> <string>: same as hyg_rec_cap for output that only exists as a string (dep gate, GUT ids); never fails
  [ "${OVN_GATE_DIAG:-on}" = off ] && return 0
  local t; t="$(mktemp 2>/dev/null)" || return 0
  printf '%s\n' "${2:-}" > "$t" 2>/dev/null && hyg_rec_cap "${1:-text}" "$t" 2>/dev/null
  rm -f "$t" 2>/dev/null; return 0
}
hyg_gate_record() {   # <repo path> <worktree> <rc>: always returns 0 (callers also wrap it in a subshell and `|| true`)
  [ "${OVN_GATE_DIAG:-on}" = off ] && return 0
  [ "${DRY_RUN:-0}" = 1 ] && return 0
  [ "${HYGIENE_GATE_ONLY:-0}" = 1 ] && return 0
  command -v jq >/dev/null 2>&1 || return 0
  local name lane d f tip keep sd; name="$(basename "${1:-repo}")"; lane="${FEAT:-unknown}"; lane="${lane//[^A-Za-z0-9._-]/_}"
  sd="${STATE_DIR:-}"; [ -n "$sd" ] || return 0
  d="$sd/gate_fail_detail"; mkdir -p "$d" 2>/dev/null || return 0
  [ -d "$d" ] && [ -w "$d" ] || return 0
  tip="$(git -C "${2:-.}" rev-parse HEAD 2>/dev/null)" || tip=""
  local r_tail r_ids r_first r_det   # every free-text field passes the secret redaction before it is written (ghp_/sk-/Bearer/password= shapes; hyg_rec_redact)
  r_tail="$(printf '%s' "${_GATE_REC_TAIL:-}" | hyg_rec_redact)"; r_ids="$(printf '%s' "${_GATE_REC_IDS:-}" | hyg_rec_redact)"
  r_first="$(printf '%s' "${_GATE_REC_FIRST:-}" | hyg_rec_redact)"; r_det="$(printf '%s' "${_GATE_FAIL_DETAIL:-}" | hyg_rec_redact)"
  f="$d/${name}-${lane}-$(date -u +%Y%m%dT%H%M%SZ)-$$.json"
  jq -n --arg repo "$name" --arg lane "${FEAT:-unknown}" --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --arg tsl "$(date '+%F %T')" --arg tip "$tip" \
        --arg step "${_GATE_STEP:-}" --arg rc "${_GATE_STEP_RC:-${3:-}}" --arg grc "${3:-}" --arg dur "${_GATE_STEP_DUR:-0}" --arg ctx "${_GATE_STEP_CTX:-}" --arg note "${_GATE_STEP_NOTE:-}" \
        --arg det "$r_det" --arg ids "$r_ids" --arg idn "${_GATE_REC_IDS_N:-0}" --arg tail "$r_tail" \
        --arg first "$r_first" --arg logp "${_GATE_REC_LOG:-}" --arg flk "${_GATE_FLAKE_MATCH:-}" --arg to "${_GATE_TIMEOUT_HIT:-0}" --arg ih "${_GATE_INFRA_HIT:-0}" --arg ir "${_GATE_INFRA_RED:-0}" '
    def num(x): (x|tonumber? // null);
    {schema: 1, ts: $ts, ts_local: $tsl, repo: $repo, lane: $lane, tip: $tip, step: (if $step == "" then "unknown" else $step end),
     exit_code: num($rc), gate_rc: num($grc), duration_s: (num($dur) // 0), timeout_hit: ($to == "1"), infra_hit: ($ih == "1"), infra_red: ($ir == "1"),
     docker_context: $ctx, note: $note, fail_detail: $det, first_error: $first, log_path: $logp, flake_match: $flk,
     failing_ids: ($ids | split("\n") | map(select(length > 0)) | .[:40]), failing_ids_total: (num($idn) // 0),
     tail: ($tail | split("\n") | .[-30:])}' > "$f.tmp" 2>/dev/null && mv -f "$f.tmp" "$f" 2>/dev/null || { rm -f "$f.tmp" 2>/dev/null; return 0; }
  cp -f "$f" "$sd/gate_fail_last_${name}.json" 2>/dev/null || true
  # state/gate_failures.jsonl: one compact line per failing gate with the ids UNCAPPED up to 500 (the per-run record keeps 40); bounded to the newest 2000 lines
  jq -c -n --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --arg repo "$name" --arg lane "${FEAT:-unknown}" --arg head "$tip" --arg runner "${_GATE_STEP:-unknown}" --arg rc "${_GATE_STEP_RC:-${3:-}}" \
     --arg ids "$r_ids" --arg first "$r_first" --arg logp "${_GATE_REC_LOG:-}" --arg flk "${_GATE_FLAKE_MATCH:-}" \
     '{ts: $ts, repo: $repo, lane: $lane, head_sha: $head, runner: $runner, rc: (($rc|tonumber?) // null), failing_ids: ($ids | split("\n") | map(select(length > 0))), first_error: $first, log_path: $logp, flake_match: $flk}' >> "$sd/gate_failures.jsonl" 2>/dev/null || true
  if [ -f "$sd/gate_failures.jsonl" ] && [ "$(wc -l < "$sd/gate_failures.jsonl" 2>/dev/null | tr -d ' ')" -gt 2000 ] 2>/dev/null; then tail -n 1500 "$sd/gate_failures.jsonl" > "$sd/gate_failures.jsonl.tmp" 2>/dev/null && mv -f "$sd/gate_failures.jsonl.tmp" "$sd/gate_failures.jsonl" 2>/dev/null; fi
  keep="${OVN_GATE_DIAG_KEEP:-200}"; case "$keep" in ''|*[!0-9]*) keep=200;; esac
  ls -1t "$d"/*.json 2>/dev/null | tail -n +$((keep + 1)) | while IFS= read -r x; do rm -f "$x" 2>/dev/null; done
  return 0
}
# --- host-INFRA failure classification (2026-10-13, package reconcile-llm-resolve-gate, part B; OVN_HYG_INFRA_SKIP=off restores the old scoring) ----------------------------------
# The 10-13 15:00 pass ran while two concurrent full run_all.sh runs had exhausted the box's 1M-inode /tmp tmpfs: gitlark's `npm build` died in 1 s, shrike-notify's pytest gate showed
# 38 "OSError: could not create numbered dir with prefix ... in /tmp/pytest-of-<user>/pytest-523 after 10 tries" (pytest's tmp_path; the literal ENOSPC text never reaches the output),
# test-automation-agent and xlite logged "could not create worktree" - every one scored as a RED gate / stuck flag / repo blame although no code was at fault. A gate that failed on
# host storage exhaustion is now SKIPPED: log 'gate-infra-skip', no hyg_gate_streak increment (and no reset), no branch_hygiene_review_<repo> flag, a neutral report line, retried
# next pass. Detection (a failed gate only): the gate output (pytest / gradle / GUT, via _GATE_INFRA_HIT) matches the signatures below, OR /tmp cannot even create a directory right
# now (catches the gates whose output is discarded: npm, docker). A skip budget (OVN_HYG_INFRA_SKIP_MAX, default 3 CONSECUTIVE skips per repo+lane, state/hygiene_infra_skip/) stops
# a real red whose output merely contains such a phrase from being hidden for good: the next failure after the budget is scored normally. DRY_RUN=1 never writes the counter.
_GATE_INFRA_HIT=0
_HYG_INFRA_RE='No space left on device|\[Errno 28\]|Disk quota exceeded|could not create numbered dir with prefix'   # NO bare 'ENOSPC' token: a repo test merely named/printing it (or node's inotify 'ENOSPC: System limit for number of file watchers') is not storage exhaustion; node's real one carries 'no space left on device'
hyg_infra_text() {   # <file with gate output> -> 0 = carries a storage-exhaustion signature (never fails the caller; off = 1)
  [ "${OVN_HYG_INFRA_SKIP:-on}" = off ] && return 1
  [ -s "${1:-}" ] || return 1
  grep -aqiE "$_HYG_INFRA_RE" "$1" 2>/dev/null
}
hyg_infra_str() {   # <string, e.g. git's stderr> -> 0 = carries the signature (no temp file / pipe: it runs while /tmp is exhausted)
  [ "${OVN_HYG_INFRA_SKIP:-on}" = off ] && return 1
  local _nc=0 _r; shopt -q nocasematch && _nc=1; shopt -s nocasematch
  [[ "${1:-}" =~ $_HYG_INFRA_RE ]]; _r=$?
  [ "$_nc" = 1 ] || shopt -u nocasematch
  return $_r
}
hyg_infra_probe() {   # 0 = /tmp cannot create a directory right now (the exhaustion class this guards)
  local d; d="$(mktemp -d "${TMPDIR:-/tmp}/hyg-infra-probe.XXXXXX" 2>/dev/null)" || return 0
  [ -n "$d" ] && [ -d "$d" ] || return 0   # 2026-10-16: an empty result (rc 0) is also "cannot create a directory"
  rmdir "$d" 2>/dev/null; return 1
}
hyg_infra_skip_reset() {   # <repo name> <feature branch>: a pass that was NOT an infra skip ends the consecutive-skip count
  [ "$DRY_RUN" = 1 ] && return 0
  local feat="${2:-?}"
  rm -f "$STATE_DIR/hygiene_infra_skip/${1:-?}__${feat//[^A-Za-z0-9._-]/_}" 2>/dev/null
  return 0
}
# 2026-10-17: the home-dir wipe rebuild left no $HOME/android-sdk, so `./gradlew test` died with "SDK location not found" on EVERY pass and held billwatch claude/feature
# (green 1631-test pytest, 5 commits, none touching billwatch-android) out of develop for 6 consecutive passes (crit hygiene-gate-streak alert). A missing SDK is a host gap,
# not a red commit. hyg_gradle_sdk_skip <gate worktree> <gradle dir> -> 0 = skip the gradle gate (SDK dir absent AND the branch did not touch that gradle dir vs origin/$mt),
# 1 = run it (SDK present, the branch touched it, or the diff is unknown: fail closed). HYG_ANDROID_SDK overrides the SDK dir (tests).
hyg_gradle_sdk_skip() {
  [ -d "${HYG_ANDROID_SDK:-$HOME/android-sdk}" ] && return 1
  local wt="${1:-}" gd="${2:-}" rel changed
  rel="${gd#"$wt"/}"; [ -n "$rel" ] && [ "$rel" != "$gd" ] || return 1
  changed="$(git -C "$wt" diff --name-only "origin/${mt:-develop}...HEAD" 2>/dev/null)" || return 1
  [ -n "$changed" ] || return 1
  case $'\n'"$changed" in *$'\n'"${rel}/"*) return 1;; esac
  return 0
}
hyg_infra_decide() {   # <repo name> <feature branch> <1 = the failure output already matched | 0> -> 0 = infra: skip this pass unscored | 1 = score it normally
  [ "${OVN_HYG_INFRA_SKIP:-on}" = off ] && return 1
  local nm="${1:-?}" feat="${2:-?}" hit="${3:-0}" sdir f n max
  if [ "$hit" != 1 ] && ! hyg_infra_probe; then hyg_infra_skip_reset "$nm" "$feat"; return 1; fi
  max="${OVN_HYG_INFRA_SKIP_MAX:-3}"; case "$max" in ''|*[!0-9]*) max=3;; esac
  [ "$DRY_RUN" = 1 ] && return 0
  sdir="$STATE_DIR/hygiene_infra_skip"; f="$sdir/${nm}__${feat//[^A-Za-z0-9._-]/_}"
  n=0; [ -f "$f" ] && read -r n < "$f" 2>/dev/null
  case "$n" in ''|*[!0-9]*) n=0;; esac
  if [ "$n" -ge "$max" ]; then log "  gate-infra-skip budget exhausted ($n consecutive skips for $nm $feat) - scoring this failure normally"; return 1; fi
  mkdir -p "$sdir" 2>/dev/null && { printf '%s\n' $((n + 1)) > "$f.$$" 2>/dev/null && mv -f "$f.$$" "$f" 2>/dev/null; }
  return 0
}
hyg_gate_streak() {   # <repo name> <feature branch> <gate result 0|1|2>
  [ "${OVN_HYG_STREAK_ALERT:-on}" = off ] && return 0
  [ "$DRY_RUN" = 1 ] && return 0
  local nm="${1:-?}" feat="${2:-?}" g="${3:-}" sdir f n w c first warn crit ts lvl msg
  sdir="$STATE_DIR/hygiene_gate_streak"; f="$sdir/${nm}__${feat//[^A-Za-z0-9._-]/_}"
  case "$g" in
    0) rm -f "$f" 2>/dev/null; return 0;;
    1) ;;
    *) return 0;;
  esac
  mkdir -p "$sdir" 2>/dev/null || return 0
  n=0; w=0; c=0; first=""
  [ -f "$f" ] && read -r n w c first < "$f" 2>/dev/null
  case "$n$w$c" in *[!0-9]*) n=0; w=0; c=0; first="";; esac
  n=$((n + 1)); [ -n "$first" ] || first="$(date '+%F %H:%M:%S')"
  warn="${OVN_HYG_STREAK_WARN:-3}"; crit="${OVN_HYG_STREAK_CRIT:-6}"
  case "$warn$crit" in *[!0-9]*) warn=3; crit=6;; esac
  ts="$(date '+%Y-%m-%d %H:%M:%S')"; lvl=""
  if [ "$n" -ge "$crit" ] && [ "$c" -eq 0 ]; then lvl=crit; c=1; w=1
  elif [ "$n" -ge "$warn" ] && [ "$n" -lt "$crit" ] && [ "$w" -eq 0 ]; then lvl=warn; w=1; fi
  printf '%s %s %s %s\n' "$n" "$w" "$c" "$first" > "$f.$$" 2>/dev/null && mv -f "$f.$$" "$f" 2>/dev/null
  [ -n "$lvl" ] || return 0
  msg="hygiene gate FAILED ${n} consecutive passes for ${nm} ${feat} (first failure ${first}) - nothing from this lane reaches ${mt:-develop} until it is green"
  [ -n "${_GATE_FAIL_DETAIL:-}" ] && msg="${msg}; failing: ${_GATE_FAIL_DETAIL}"
  echo "[$ts] ${lvl} | hygiene-gate-streak:${nm} | ${msg}" >> "$STATE_DIR/alerts.log" 2>/dev/null
  return 0
}

# --- merge-conflict STREAK alert (2026-10-12, package conflict) -------------------------------------------------------------------------------------
# iptv_apps overnight/feature -> develop CONFLICTED in 5 consecutive passes (04:02-07:02 UTC 10-12) on OVERNIGHT_PROGRESS.md and alerts.log said nothing: each pass only logged "MERGE
# CONFLICT ... aborted, flagged" and rewrote the per-repo review flag. hyg_merge_streak counts CONSECUTIVE passes whose merge conflicted (1) per (repo, feature branch) in
# state/hygiene_merge_streak/, resets when a merge goes through or the lane is in sync (0), and appends ONE alerts.log 'warn' at OVN_HYG_MERGE_STREAK_WARN (default 2) per streak (the
# 'warned' flag in the streak file = dedup). A pass that never reached the merge (gate red / no gate) changes nothing. OVN_HYG_STREAK_ALERT=off disables; DRY_RUN=1 never writes.
_MERGE_CONFLICT_FILES=""; _PM_NOTE=""
hyg_merge_streak() {   # <repo name> <feature branch> <1 = merge conflicted | 0 = merge ok / in sync>
  [ "${OVN_HYG_STREAK_ALERT:-on}" = off ] && return 0
  [ "$DRY_RUN" = 1 ] && return 0
  local nm="${1:-?}" feat="${2:-?}" c="${3:-}" sdir f n w first warn ts msg
  sdir="$STATE_DIR/hygiene_merge_streak"; f="$sdir/${nm}__${feat//[^A-Za-z0-9._-]/_}"
  case "$c" in
    0) rm -f "$f" 2>/dev/null; return 0;;
    1) ;;
    *) return 0;;
  esac
  mkdir -p "$sdir" 2>/dev/null || return 0
  n=0; w=0; first=""
  [ -f "$f" ] && read -r n w first < "$f" 2>/dev/null
  case "$n$w" in *[!0-9]*) n=0; w=0; first="";; esac
  n=$((n + 1)); [ -n "$first" ] || first="$(date '+%F %H:%M:%S')"
  warn="${OVN_HYG_MERGE_STREAK_WARN:-2}"
  case "$warn" in ''|*[!0-9]*) warn=2;; esac
  ts="$(date '+%Y-%m-%d %H:%M:%S')"
  if [ "$n" -ge "$warn" ] && [ "$w" -eq 0 ]; then
    w=1
    msg="hygiene merge of ${feat} into ${mt:-develop} CONFLICTED ${n} consecutive passes for ${nm} (first ${first}) - nothing from this lane lands until it is resolved"
    [ -n "${_MERGE_CONFLICT_FILES:-}" ] && msg="${msg}; conflicted: ${_MERGE_CONFLICT_FILES}"
    [ -n "${_PM_NOTE:-}" ] && msg="${msg}; progress auto-merge: ${_PM_NOTE}"
    echo "[$ts] warn | hygiene-merge-conflict-streak:${nm} | ${msg}" >> "$STATE_DIR/alerts.log" 2>/dev/null
  fi
  printf '%s %s %s\n' "$n" "$w" "$first" > "$f.$$" 2>/dev/null && mv -f "$f.$$" "$f" 2>/dev/null
  return 0
}

# --- progress-file conflict auto-resolution (2026-10-12, package conflict) -------------------------------------------------------------------------
# OVERNIGHT_PROGRESS.md / OVERNIGHT_DONE.md are line-oriented state edited by the fleet, claude/feature sessions and reconcile at once; a text merge conflicts on them constantly
# (iptv_apps 10-12: 5 hygiene passes blocked, hand-resolved in c7be7d3c). scripts/ovn_progress_merge.py merges them by item identity (checked beats unchecked, union of new items, no
# duplicates, ours' order). The FIRST merge attempt runs with OVN_PM_DEFER=1 (the per-clone merge driver steps aside = plain text merge) so a progress-file conflict surfaces HERE and is
# resolved UNDER THE GATE: resolve from the index stages -> run_gate on the merged tree -> only then commit the merge. ANY other conflicted file, a resolver refusal (its self-check)
# or a red gate = return 1 and the caller aborts exactly as before. OVN_PROGRESS_MERGE=off disables (also unwires the clone's driver). Every resolution is logged to state/progress_merge.log.
PM_PY="$SCRIPT_DIR/scripts/ovn_progress_merge.py"
hyg_pm_setup() {   # <repo>: wire the clone's merge driver + attributes (per clone, never global); never fatal
  [ "$DRY_RUN" = 1 ] && return 0
  [ -f "$PM_PY" ] || return 0
  timeout 30 python3 "$PM_PY" --setup-clone "$1" >/dev/null 2>&1 || true
  return 0
}
hyg_progress_autoresolve() {   # <repo> <merge worktree> <repo name> -> 0 = resolved + gate green + merge commit made | 1 = declined (nothing committed; caller aborts)
  local repo="$1" wtm="$2" nm="$3" _pm_g _pm_files
  _PM_NOTE=""
  _MERGE_CONFLICT_FILES="$(git -C "$wtm" diff --name-only --diff-filter=U 2>/dev/null | tr '\n' ' ')"
  [ "$DRY_RUN" = 1 ] && return 1
  if [ "${OVN_PROGRESS_MERGE:-on}" = off ]; then _PM_NOTE="off (OVN_PROGRESS_MERGE=off)"; return 1; fi
  [ -f "$PM_PY" ] || { _PM_NOTE="resolver missing"; return 1; }
  if ! _pm_files="$(timeout 120 python3 "$PM_PY" --resolve-index "$wtm" --log "$STATE_DIR/progress_merge.log" --tag "hygiene:${nm}:${FEAT}->${mt}" 2>/dev/null)"; then
    _PM_NOTE="declined (a non-progress file is conflicted too, or the resolver self-check refused)"; return 1
  fi
  log "  PROGRESS-MERGE: ${_pm_files} - auto-resolved by ovn_progress_merge.py, running the gate on the merged tree before committing"
  run_gate "$repo" "$wtm"; _pm_g=$?
  if [ "$_pm_g" -eq 1 ] && [ "${_GATE_TIMEOUT_HIT:-0}" = 1 ]; then
    log "  PROGRESS-MERGE: gate hit a known infra flake - retrying once"
    run_gate "$repo" "$wtm"; _pm_g=$?
  fi
  if [ "$_pm_g" -ne 0 ]; then
    _PM_NOTE="resolved but the gate on the merged tree was not green (g=${_pm_g})"
    echo "[$(date '+%F %T')] ${nm}:${FEAT}->${mt} | gate on the auto-merged tree FAILED (g=${_pm_g}) - merge aborted" >> "$STATE_DIR/progress_merge.log" 2>/dev/null
    log "  PROGRESS-MERGE: gate on the merged tree FAILED (g=${_pm_g}) - NOT committing"
    return 1
  fi
  if git -C "$wtm" commit --no-edit -q -m "chore(overnight): reconcile $FEAT into $mt (branch-hygiene, gate=tests-green, progress files auto-merged)" >/dev/null 2>&1; then
    echo "[$(date '+%F %T')] ${nm}:${FEAT}->${mt} | merge committed after gate green (${_pm_files})" >> "$STATE_DIR/progress_merge.log" 2>/dev/null
    return 0
  fi
  _PM_NOTE="resolved + gate green but git commit failed"; return 1
}

# --- resolve repo list -------------------------------------------------------
#   --repos-dir <dir>  : every git repo directly under <dir>   (server layout)
#   --from-config      : persistent_branch repos in recurring_tasks.json
#   <path> [<path>...] : explicit repo paths
REPOS=()
if [ "${1:-}" = "--repos-dir" ]; then
  base="${2:-}"
  if [ -d "$base" ]; then
    for d in "$base"/*/; do [ -d "$d/.git" ] && REPOS+=("${d%/}"); done
  fi
elif [ "${1:-}" = "--from-config" ]; then
  CFG="$SCRIPT_DIR/recurring_tasks.json"
  if [ -f "$CFG" ]; then
    while IFS= read -r r; do [ -n "$r" ] && [ "$r" != "null" ] && REPOS+=("$r"); done \
      < <(jq -r '.[]? | select((.persistent_branch // false) == true) | .repo' "$CFG" 2>/dev/null | sort -u)
  fi
else
  for a in "$@"; do REPOS+=("$a"); done
fi
if [ "${#REPOS[@]}" -eq 0 ] && [ "${HYGIENE_GATE_ONLY:-0}" != 1 ]; then
  echo "no repos to process (use --repos-dir <dir>, --from-config, or pass paths)"; exit 0
fi

# --- gate: build + test the feature worktree; 0=pass, 1=fail, 2=nothing-to-run ---
# $1 = main clone (source of the PROVISIONED, gitignored .venv/node_modules/GUT
#      that a fresh worktree lacks); $2 = worktree (feature code to gate).
# FIX 2026-08-25: a fresh worktree has no .venv, so the old check
# `command -v pytest` tested the GLOBAL interpreter (no pytest) and every python
# repo returned "nothing to run" -> flagged forever, and Godot wasn't handled at
# all. Now we reuse the main clone's provisioned venv against the worktree code
# (verified live: main-clone pytest collects+runs the worktree's tests), and add
# a GUT gate for Godot repos.
# q-fri-shapes (2026-11-20, SHADOW): placeholder files that LANDED on the merge target. 47 files on develop carried `Placeholder - the implement step fills this in` (2 were truly empty stubs
# that look like coverage; the rest are real tests with the marker comment left above them). The stub-leak flag in run_gate only sees the merge CANDIDATE; this scans the develop TREE once per
# repo per UTC day and appends state/placeholder_landed.log rows (once per file+blob per 7 days; log/seen trimmed to ~5000 lines) + ONE alerts.log warn per scan with new files (stub-skip / marker-only / no-real-assert kinds only).
# Read-only on the repo (git grep / git log on origin/$mt). OVN_PLACEHOLDER_LANDED=off disables; DRY_RUN=1 writes nothing; never fails the pass.
hyg_placeholder_landed() {   # <repo name> <repo path> <merge target>
  [ "${OVN_PLACEHOLDER_LANDED:-shadow}" = "off" ] && return 0
  [ -f "$SCRIPT_DIR/scripts/ovn_placeholder_report.py" ] && [ -d "${STATE_DIR:-}" ] || return 0
  local nm="$1" rp="$2" tg="$3" day stamp
  day="$(date -u +%Y-%m-%d)"; stamp="$STATE_DIR/placeholder_landed_day/${nm}"
  if [ "${DRY_RUN:-0}" = 1 ]; then return 0; fi
  [ "$(cat "$stamp" 2>/dev/null)" = "$day" ] && return 0
  mkdir -p "$STATE_DIR/placeholder_landed_day" 2>/dev/null || return 0
  local _to; _to="$(command -v timeout || command -v gtimeout || true)"   # the box has timeout; a Mac has neither unless coreutils is installed: run uncapped then (the script has its own 20 s budget)
  ${_to:+$_to 60} python3 "$SCRIPT_DIR/scripts/ovn_placeholder_report.py" alert --repo "$rp" --state "$STATE_DIR" --ref "origin/$tg" --day "$day" >/dev/null 2>&1 || true
  printf '%s\n' "$day" > "$stamp" 2>/dev/null || true
  return 0
}

# q-gate-diag (2026-12-01): run_gate is a thin wrapper around the real gate body below. It returns the body's exit status UNCHANGED; on a failure (1; 2 = nothing to check is not a failure)
# it asks hyg_gate_record to write the failure record. The recorder only writes files and can never alter the result (subshell, `|| true`, saved/restored rc).
hyg_flake_match() {   # 0 = the failing step is gradle and EVERY failing id matches the known-flake table (state/known_flakes.txt, one ERE per line; default: NetworkModuleDispatcherTest only)
  local tbl="${STATE_DIR:-}/known_flakes.txt" pats="" alt l
  [ "${_GATE_STEP:-}" = "gradle test" ] && [ -n "${_GATE_REC_IDS:-}" ] || return 1
  if [ -f "$tbl" ]; then pats="$(grep -vE '^[[:space:]]*(#|$)' "$tbl" 2>/dev/null)"; else pats='^NetworkModuleDispatcherTest > '; fi
  [ -n "$pats" ] || return 1
  alt="$(printf '%s\n' "$pats" | paste -sd'|' -)"
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    printf '%s\n' "$l" | grep -qE "$alt" 2>/dev/null || return 1
  done <<< "$_GATE_REC_IDS"
  return 0
}
hyg_gate_summary_line() {   # one `gate-fail ids=[N] first="..." log=<path>` line right after a failing gate (the capped narrative follows)
  local _gf _gsrc; _gsrc="${_GATE_REC_FIRST:-${_GATE_FAIL_DETAIL:-}}"
  [ "${_GATE_REC_FIRST_FB:-0}" = 1 ] && [ -n "${_GATE_FAIL_DETAIL:-}" ] && _gsrc="$_GATE_FAIL_DETAIL"
  _gf="$(printf '%s' "$_gsrc" | hyg_rec_redact | tr -d '\n')"
  local _gt=""   # q-ts-recorder: the first three ids ride on the line (redacted, one line) so the log alone names the failing test
  [ "${_GATE_REC_IDS_N:-0}" -gt 0 ] 2>/dev/null && _gt="$(printf '%s\n' "${_GATE_REC_IDS:-}" | grep . | head -n 3 | hyg_rec_redact | paste -sd'|' - | cut -c1-400 | tr -d '"')"
  log "  gate-fail step=\"${_GATE_STEP:-unknown}\" ids=[${_GATE_REC_IDS_N:-0}]${_gt:+ top=\"$_gt\"} first=\"$_gf\" log=${_GATE_REC_LOG:--}"
  return 0
}
run_gate() {
  local _rg_rc=0 _rg2=0 _fm _s_det _s_to _s_ih _s_ir _s_step
  hyg_rec_reset || true
  _hyg_run_gate_body "$@"; _rg_rc=$?
  if [ "$_rg_rc" -ne 0 ] && [ "$_rg_rc" -ne 2 ]; then
    if [ "$_rg_rc" -eq 1 ] && hyg_flake_match; then _GATE_FLAKE_MATCH="known-flake"; fi
    ( hyg_gate_record "${1:-}" "${2:-}" "$_rg_rc" ) >/dev/null 2>&1 || true
    [ "${OVN_GATE_DIAG:-on}" = off ] || hyg_gate_summary_line 2>/dev/null || true
    # known-flake table: ONE rerun, only when every failing gradle test id is in the table. OVN_GATE_FLAKE_RERUN=off|shadow|enforce (default shadow: rerun + journal, the red result STANDS).
    _fm="${OVN_GATE_FLAKE_RERUN:-shadow}"
    if [ "$_rg_rc" -eq 1 ] && [ "$_fm" != off ] && [ "${HYGIENE_GATE_ONLY:-0}" != 1 ] && hyg_flake_match; then
      _s_det="$_GATE_FAIL_DETAIL"; _s_to="$_GATE_TIMEOUT_HIT"; _s_ih="$_GATE_INFRA_HIT"; _s_ir="$_GATE_INFRA_RED"; _s_step="$_GATE_STEP"
      log "  gate-flake: every failing id is a known flake ($_fm) - ONE rerun of the gate"
      _hyg_run_gate_body "$@"; _rg2=$?
      if [ "$_rg2" -eq 0 ]; then
        log "  gate-flake-passed: the rerun is green ($_fm)$([ "$_fm" = enforce ] || echo '; shadow: the red result stands')"
        [ -d "${STATE_DIR:-/nonexistent}" ] && echo "$(date '+%F %T') $(basename "${1:-repo}") ${FEAT:-?} mode=$_fm flake-passed ids=${_GATE_REC_IDS_N:-0}" >> "$STATE_DIR/gate_flake.log" 2>/dev/null
        if [ "$_fm" = enforce ]; then _rg_rc=0; return 0; fi
      else
        log "  gate-flake-rerun-failed: the rerun is red too (rc=$_rg2) - the red result stands"
        [ -d "${STATE_DIR:-/nonexistent}" ] && echo "$(date '+%F %T') $(basename "${1:-repo}") ${FEAT:-?} mode=$_fm flake-rerun-failed" >> "$STATE_DIR/gate_flake.log" 2>/dev/null
      fi
      _GATE_FAIL_DETAIL="$_s_det"; _GATE_TIMEOUT_HIT="$_s_to"; _GATE_INFRA_HIT="$_s_ih"; _GATE_INFRA_RED="$_s_ir"; _GATE_STEP="$_s_step"
    fi
  fi
  return "$_rg_rc"
}
_hyg_run_gate_body() {
  local repo="$1" dir="$2" ran=0 rc=0
  _GATE_TIMEOUT_HIT=0; _GATE_FAIL_DETAIL=""; _GATE_INFRA_HIT=0; _GATE_INFRA_RED=0   # (_GATE_GUT_KEEP is NOT reset here: hyg_gut_keep replaces/removes the previous attempt's copy itself)
  # migration safety gate: multi-head + String-FK-to-uuid crash-loop prod (2026-09-03)
  if [ -f "$HOME/overnight-queue/scripts/check_migrations.py" ]; then
    hyg_rec_begin "migration safety"; _mo="$(hyg_rec_tmp)"
    python3 "$HOME/overnight-queue/scripts/check_migrations.py" "$dir" >"$_mo" 2>&1; _mrc=$?
    hyg_rec_end "$_mrc" text "$_mo" || true; hyg_rec_rm "$_mo"
    if [ "$_mrc" -ne 0 ]; then log "  gate: MIGRATION SAFETY FAILED"; return 1; fi
  fi
  # dep/import gate (2026-10-03): app must import in a clean venv built from requirements.txt alone (cached by hash;
  # UNVERIFIED/infra failure = pass). Fail-safe: lib absent = skip. OVN_DEP_GATE=off|shadow.
  if [ -f "$HOME/overnight-queue/scripts/lib_dep_import_check.py" ]; then
    hyg_rec_begin "dep import gate"; _dg=""
    _dgrc=0; _dg="$(python3 "$HOME/overnight-queue/scripts/lib_dep_import_check.py" clean-import --repo "$dir" 2>&1)" || _dgrc=$?
    if [ "$_dgrc" -ne 0 ]; then
      hyg_rec_text text "$_dg" || true; hyg_rec_end "$_dgrc" text || true
      log "  gate: DEP-IMPORT FAILED: $(printf '%s' "$_dg" | head -2 | tr '\n' ' ')"; return 1
    fi
  fi
  # stub-leak FLAG (r11, package stub; SHADOW): a non-test source file whose WHOLE content is the generated "Placeholder - the implement step fills this
  # in." marker means the pre-scout stub step's file was never filled and is about to be merged (and later promoted: 2026-10-11 iptv_apps main held a
  # junk build.gradle.kt + RatingPromptManager.kt, xlite main in_range.gd/scatter.gd). Logs + state/stub_leak_<repo>.txt only; blocks ONLY with
  # OVN_STUB_LEAK=enforce. OVN_STUB_LEAK=off disables. Test-file placeholders are listed in the state file as informational (never flagged/blocked).
  if [ "${OVN_STUB_LEAK:-shadow}" != "off" ] && [ -f "$SCRIPT_DIR/scripts/ovn_stub_guard.py" ]; then
    _sl_all="$(timeout 60 python3 "$SCRIPT_DIR/scripts/ovn_stub_guard.py" scan "$dir" 2>/dev/null || true)"
    _sl_src="$(printf '%s\n' "$_sl_all" | grep '^SOURCE' | cut -f2 | head -20 | tr '\n' ' ')"
    # HYGIENE_GATE_ONLY=1 (reconcile's LLM-resolve probe) is READ-ONLY here: it must not overwrite/remove the hygiene lane's state file or reset its streak counter (_sl_ro).
    _sl_ro=0; [ "${HYGIENE_GATE_ONLY:-0}" = 1 ] && _sl_ro=1
    if [ "$_sl_ro" = 1 ]; then :
    elif [ -n "$_sl_all" ] && [ -d "$STATE_DIR" ]; then printf '%s\n' "$_sl_all" > "$STATE_DIR/stub_leak_$(basename "$repo").txt" 2>/dev/null || true
    else rm -f "$STATE_DIR/stub_leak_$(basename "$repo").txt" 2>/dev/null || true; fi
    # 2026-10-13 (platform-night P11): the same flag (same file set) repeated on every pass from 02:00 to 11:00 and nothing alerted - the shadow flag lived only in the log.
    # A counter in state/stub_leak_streak/<repo>__<feature branch> ("<cksum of the file list> <passes> <alerted>") appends ONE alerts.log warn when the SAME set is seen on
    # OVN_STUB_LEAK_ALERT_PASSES (default 3) consecutive passes OF THAT LANE; a different set restarts the count, a clean pass removes the file (and so does a pass with nothing
    # ahead, below). Keyed by repo AND $FEAT like hyg_gate_streak: hygiene runs twice per repo (overnight/feature at :00, claude/feature at :30), and a repo-only key let the
    # other lane's clean/different pass reset the count so the alert never fired. OVN_STUB_LEAK_ALERT=off disables; DRY_RUN=1 never writes.
    _sl_feat="${FEAT:-unknown}"   # always set in the real script; the default only keeps an extracted copy of this block (tests, set -u) alive
    _sl_f="$STATE_DIR/stub_leak_streak/$(basename "$repo")__${_sl_feat//[^A-Za-z0-9._-]/_}"
    if [ "$_sl_ro" = 1 ]; then :
    elif [ -z "$_sl_src" ]; then rm -f "$_sl_f" 2>/dev/null || true
    elif [ "${OVN_STUB_LEAK_ALERT:-on}" != "off" ] && [ "${DRY_RUN:-0}" != 1 ] && [ -d "$STATE_DIR" ] && mkdir -p "$STATE_DIR/stub_leak_streak" 2>/dev/null; then
      _sl_k="$(printf '%s' "$_sl_src" | cksum | cut -d' ' -f1)"; _sl_n=0; _sl_a=0; _sl_ok=""
      [ -f "$_sl_f" ] && read -r _sl_ok _sl_n _sl_a < "$_sl_f" 2>/dev/null
      case "$_sl_n$_sl_a" in *[!0-9]*) _sl_n=0; _sl_a=0;; esac
      if [ "$_sl_ok" = "$_sl_k" ]; then _sl_n=$((_sl_n + 1)); else _sl_n=1; _sl_a=0; fi
      _sl_th="${OVN_STUB_LEAK_ALERT_PASSES:-3}"; case "$_sl_th" in ''|*[!0-9]*) _sl_th=3;; esac
      if [ "$_sl_n" -ge "$_sl_th" ] && [ "$_sl_a" -eq 0 ]; then
        _sl_a=1
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] warn | stub-leak:$(basename "$repo") | placeholder-only source file(s) in the merge candidate for ${_sl_n} consecutive passes (shadow flag, nothing blocks): ${_sl_src}- remove them or promote OVN_STUB_LEAK to enforce" >> "$STATE_DIR/alerts.log" 2>/dev/null || true
      fi
      printf '%s %s %s\n' "$_sl_k" "$_sl_n" "$_sl_a" > "$_sl_f" 2>/dev/null || true
    fi
    if [ -n "$_sl_src" ]; then
      log "  gate: STUB-LEAK FLAG (${OVN_STUB_LEAK:-shadow}): placeholder-only source file(s) in the merge candidate: ${_sl_src}"
      if [ "${OVN_STUB_LEAK:-shadow}" = "enforce" ]; then return 1; fi
    fi
  fi
  # web build+test (self-provisions via npm ci in the worktree). 2026-08-25 #6:
  # scan root AND one-level subdirs (web/, billwatch-web/, ...) - the frontend
  # is rarely at the repo root, so the old root-only check silently gated nothing
  # for most repos' web app.
  while IFS= read -r pj; do
    [ -z "$pj" ] && continue
    pdir="$(dirname "$pj")"
    hb=""; jq -e '.scripts.build' "$pj" >/dev/null 2>&1 && hb=1
    ht=""; jq -e '.scripts.test'  "$pj" >/dev/null 2>&1 && ht=1
    [ -z "$hb$ht" ] && continue
    # 2026-09-01 FIX: provision deps ONCE per package (test-only packages never
    # got an npm ci before -> vscode-extension's tsc was "not found" -> false red).
    ( cd "$pdir" && timeout "$TEST_TIMEOUT" bash -c 'npm ci --no-audit --no-fund 2>/dev/null || npm install --no-audit --no-fund' ) >/dev/null 2>&1
    if [ -n "$hb" ]; then
      log "  gate: npm build in $pdir"
      hyg_rec_begin "npm build" "dir=${pdir#"$dir"/}"; _no="$(hyg_rec_tmp)"
      ( cd "$pdir" && timeout "$TEST_TIMEOUT" npm run build ) 2>&1 | hyg_rec_sink "$_no"; rc=${PIPESTATUS[0]}   # sink: bounded, never fails the build (no `> file` redirect in the child)
      hyg_rec_end "$rc" text "$_no" || true; hyg_rec_rm "$_no"
      [ "$rc" -eq 124 ] && _GATE_TIMEOUT_HIT=1
      [ "$rc" -ne 0 ] && return 1
      ran=1
    fi
    # skip npm test for VS Code extension harnesses (need a display; not deployable)
    case "$pdir" in */vscode-extension|*/vscode-extension/*) ht="" ;; esac
    if [ -n "$ht" ]; then
      log "  gate: npm test in $pdir"
      hyg_rec_begin "vitest (npm test)" "dir=${pdir#"$dir"/}"; _no="$(hyg_rec_tmp)"
      _ne="$(hyg_rec_tmp)"   # q-ts-recorder: vitest prints its FAIL summary and the coverage-threshold ERROR on stderr, which the gate discards; keep it for the record only (never to the log)
      if [ "$_no" = /dev/null ]; then ( cd "$pdir" && CI=1 timeout "$TEST_TIMEOUT" npm test --silent -- --run 2>/dev/null ) ; rc=$?
      else ( cd "$pdir" && CI=1 timeout "$TEST_TIMEOUT" npm test --silent -- --run 2>"$_ne" ) | tee -- "$_no" 2>/dev/null; rc=${PIPESTATUS[0]}   # q-gate-diag: same stdout to the log, plus a copy for the failure record
        [ "$_ne" != /dev/null ] && [ -s "$_ne" ] && { head -c 2000000 "$_ne" >> "$_no" 2>/dev/null || true; }; fi
      hyg_rec_end "$rc" vitest "$_no" || true; hyg_rec_rm "$_no"; hyg_rec_rm "$_ne"
      [ "$rc" -eq 124 ] && _GATE_TIMEOUT_HIT=1
      # 2026-09-19 FIX: was "-gt 1", which let a real vitest test-failure exit
      # code of 1 (the normal "tests failed" exit status) slip through as
      # non-fatal -- only exit codes >=2 (CLI/config errors) tripped the gate.
      # The npm-build gate two blocks above already correctly uses -ne 0;
      # match that here so a red vitest suite actually blocks the merge.
      [ "$rc" -ne 0 ] && return 1
      ran=1
    fi
  done < <(find "$dir" -maxdepth 2 -name package.json -not -path '*/node_modules/*' 2>/dev/null)
  # python: reuse the main clone's PROVISIONED venv against the worktree code.
  local venv_pytest pkg_rel wt_pkg
  venv_pytest="$(find "$repo" -maxdepth 4 -type f -path '*/.venv/bin/pytest' 2>/dev/null | head -1)"
  if [ -n "$venv_pytest" ]; then
    pkg_rel="${venv_pytest%/.venv/bin/pytest}"; pkg_rel="${pkg_rel#"$repo"}"; pkg_rel="${pkg_rel#/}"
    wt_pkg="$dir${pkg_rel:+/$pkg_rel}"
    if [ -d "$wt_pkg" ]; then
      log "  gate: pytest (reusing provisioned venv) in $wt_pkg"
      # 2026-09-28 FIX: this reuses the MAIN CLONE's shared .venv by absolute path (same
      # resource .ovn-verify.sh's own self-heal touches) with zero mutual exclusion -
      # confirmed live as the cause of a full iptv_apps gate failure today (mass
      # "OSError: Too many levels of symbolic links" mid-run, the exact self-referential-
      # symlink corruption signature from the earlier-fixed concurrency race, just via
      # this SEPARATE unprotected code path instead of .ovn-verify.sh's). Same shared
      # lock file per repo so both paths serialize against each other, not just
      # themselves.
      _repo_name="$(basename "$repo")"
      hyg_rec_begin "pytest" "dir=${wt_pkg#"$dir"/}"
      if ! acquire_lock "$STATE_DIR/${_repo_name}_verify.lock" 223 300 "${_repo_name}-branch-hygiene" log; then
        _GATE_STEP_NOTE="venv lock contended past 300s"; hyg_rec_end 1 text || true
        log "  gate: pytest SKIPPED - venv lock contended past 300s wait (another verify pass is using it)"
        # Contention, not a red test - route through the SAME retry-once-on-infra-flake
        # path as a Gradle-daemon-crash/timeout (line ~419) rather than a hard fail, so
        # a repo that just lost a race this cycle isn't flagged NOT-merging on parity
        # with an actual broken commit.
        _GATE_TIMEOUT_HIT=1
        return 1
      fi
      # 2026-09-10: was `2>/dev/null` — silently discarded stderr, so a crash/traceback/hang
      # (as opposed to an ordinary assertion failure, which prints to stdout and was already
      # visible) left zero diagnostic trail beyond "gate FAILED (build/tests red)". Merged into
      # the same stream as everything else here so a repeat is actually debuggable next time.
      #
      # 2026-09-15: track timeout(1)'s own exit code (124 = killed for exceeding
      # TEST_TIMEOUT) separately from a genuine pytest failure. Confirmed via
      # logs/branch_hygiene.log — 40 historical "gate FAILED (build/tests red)" flags
      # on billwatch, EVERY one investigated so far reached only a fraction of the
      # suite (as low as 17%) in the full 900s before being killed, vs. a normal
      # unloaded run finishing the ENTIRE ~1300-test suite in 45-55s — roughly a
      # 100x slowdown, not a marginal/borderline timing issue. This is system
      # contention (the fleet's own concurrent aider/test-verification load), not a
      # real red test, and EVERY one of the 40 self-healed on a later run with no
      # code change. See the retry-once wrapper below instead of flagging on the
      # very first contention-caused timeout.
      #
      # 2026-09-29: parallel via pytest-xdist for the allowlisted repos (iptv_apps 467s -> 64s,
      # billwatch 105s -> 18s measured). This is not just speed: this gate holds the per-repo
      # verify lock (fd 223 above) for the whole pytest run, and iptv_apps' 7.5-minute serial run
      # outlasted the fleet's 300s lock wait, which is what produced the "verify skipped - lock
      # contended" errors (58 min/day of retries). A ~1-minute hold makes that contention rare.
      # ovn_pytest_par_args is empty (=> serial, exactly as before) unless the repo is allowlisted
      # AND xdist imports in this venv.
      _xd="$(ovn_pytest_par_args "$_repo_name" "$(dirname "$venv_pytest")")"
      hyg_gate_run pytest "$wt_pkg" timeout "$TEST_TIMEOUT" "$venv_pytest" -q $_xd -o addopts="" -p no:cacheprovider; rc=$?
      flock -u 223
      [ "$rc" -eq 124 ] && _GATE_TIMEOUT_HIT=1
      [ "$rc" -ne 0 ] && return 1
      ran=1
    fi
  fi
  # 2026-09-16 (same night as the gate below was added): was ">/dev/null 2>&1" — a fast
  # (~5s) gate FAILED reproduced as BUILD SUCCESSFUL when run interactively on the same
  # commit/worktree seconds later, meaning the automated failure carried zero diagnostic
  # trail (same class of blind spot the pytest gate above already had fixed on 2026-09-10).
  # Stream to the log like every other gate here so a repeat is actually debuggable.
  # Android (Gradle) — 2026-09-16 FIX: this gate had ZERO Kotlin/Android coverage even though
  # run_overnight.sh's own per-item verify has run `./gradlew test` since 2026-08-14. Found while
  # auditing pipeline verification coverage across all repos/languages (billwatch, gitlark, and
  # iptv_apps together have 180+ .kt files): a Kotlin change that passed the per-item gate could
  # still merge into develop via THIS gate with no re-check, and a multi-commit feature branch
  # (this gate's actual job) was never gradle-verified at all. Same ANDROID_HOME/local.properties
  # setup as run_overnight.sh's working version.
  while IFS= read -r -d '' gradlew; do
    gdir="$(dirname "$gradlew")"
    if [ -f "$gdir/settings.gradle.kts" ] || [ -f "$gdir/settings.gradle" ]; then
      if hyg_gradle_sdk_skip "$dir" "$gdir"; then
        log "  gate: WARN ./gradlew test SKIPPED in $gdir - Android SDK missing on this host and the branch did not touch it (host gap, not a red commit)"
        if [ "$DRY_RUN" != 1 ] && [ ! -e "$STATE_DIR/android_sdk_missing.alerted" ]; then
          echo "[$(date '+%Y-%m-%d %H:%M:%S')] warn | android-sdk-missing | \$HOME/android-sdk absent: hygiene gate skips gradle for branches that do not touch android (first seen in $repo); Kotlin-touching branches stay blocked until the SDK is reprovisioned" >> "$STATE_DIR/alerts.log" 2>/dev/null
          : > "$STATE_DIR/android_sdk_missing.alerted" 2>/dev/null
        fi
        continue
      fi
      log "  gate: ./gradlew test in $gdir"
      hyg_rec_begin "gradle test" "dir=${gdir#"$dir"/}"
      # 2026-09-19: also capture output to a tempfile (in addition to the normal
      # stream to the log) so we can detect the known "Gradle build daemon
      # disappeared unexpectedly" / AAPT2 "Idle daemon unexpectedly exit" infra
      # flake — a stale/shared Gradle daemon's AAPT2 sub-process dying between two
      # unrelated builds that happen to reuse the same daemon (confirmed root cause
      # for the 2026-09-19 21:27 billwatch flag: a standalone `./gradlew test` rerun
      # of the exact same commit passed clean in 50s). Same treatment as the
      # pytest TEST_TIMEOUT retry below: one immediate retry in a fresh worktree
      # instead of flagging on a non-code infra crash.
      gradle_out="$(mktemp)"
      # 2026-11-11 (q-infra-gates): ovn_gradle_run = the same build, plus a ./gradlew --stop + ONE retry when the output carries a daemon/host infra signature
      # ("Failed to exec spawn helper" after unattended-upgrades replaced the JDK under a live daemon held iptv_apps RED for 9 h). Still failing = INFRA-RED (g=4 below).
      ovn_gradle_run "$gdir" "$gradle_out" "$TEST_TIMEOUT"; rc=$?
      hyg_gate_cap gradle < "$gradle_out"
      hyg_rec_end "$rc" gradle "$gradle_out" || true   # q-gate-diag: failing test names + tail (the file is removed just below)
      [ "$rc" -eq 124 ] && _GATE_TIMEOUT_HIT=1
      grep -qE "daemon (has disappeared|unexpectedly exit)|Gradle build daemon disappeared unexpectedly" "$gradle_out" && _GATE_TIMEOUT_HIT=1
      [ "$rc" -ne 0 ] && hyg_infra_text "$gradle_out" && _GATE_INFRA_HIT=1   # host storage exhaustion, not a red test (hyg_infra_decide)
      [ "$rc" -ne 0 ] && [ "${OVN_GRADLE_INFRA_RED:-0}" = 1 ] && { _GATE_INFRA_RED=1; _GATE_TIMEOUT_HIT=0; }   # gradle infra signature survived ./gradlew --stop + retry: INFRA-RED, not a code verdict (and the whole-gate retry would only repeat it)
      rm -f "$gradle_out"
      [ "$rc" -ne 0 ] && return 1
      ran=1
    fi
  done < <(find "$dir" -maxdepth 3 -type f -name "gradlew" -print0 2>/dev/null)
  # godot / GUT (e.g. xlite): reuse installed headless Godot + the repo's own
  # vendored addons/gut. Exit code is untrustworthy - gate on the JUnit XML
  # failures count + no-asserts + a parse-error scan of --import output (same
  # rules as the queue's run_repo_verification Godot branch).
  if [ -f "$dir/project.godot" ] && [ -x "$HOME/godot/godot4" ]; then
    local gout xml _ftmp _gfirst; gout="$(mktemp)"
    ( cd "$dir" && timeout 120 "$HOME/godot/godot4" --headless --path . --import ) >/dev/null 2>&1  # warm cache (class_names + assets) first
    ( cd "$dir" && timeout 120 "$HOME/godot/godot4" --headless --path . --import ) >"$gout" 2>&1
    # 2026-10-13 (incident gate): both early returns below used to be SILENT (no log line, no _GATE_FAIL_DETAIL), so the hygiene-gate-streak alert for xlite said "FAILED 3
    # consecutive passes" with no failing test and a 4h hold took a manual log dive to explain. Log the first offending line and hand it to the streak alert.
    _gfirst="$(grep -E "SCRIPT ERROR|Parse Error|ERROR: Failed to load" "$gout" | grep -vE "has no resource loaders|Cannot call method '[^']*' on a null value|AudioStreamOggVorbis|base object of type 'Nil'|Attempted to free a RefCounted|Parameter .* is null" | head -1 | tr -s ' \t' ' ' | cut -c1-300)"
    if [ -n "$_gfirst" ]; then
      hyg_rec_begin "godot import scan"; hyg_rec_end 1 text "$gout" || true
      log "  gate: godot --import scan FAILED: $_gfirst"
      _GATE_FAIL_DETAIL="godot import error: $_gfirst"
      hyg_gut_keep "$gout"; rm -f "$gout"; return 1   # reviewer fix: the import-scan trip keeps its output too
    fi
    if [ -f "$dir/addons/gut/gut_cmdln.gd" ]; then
      xml="$(mktemp)"
      ( cd "$dir" && timeout 120 "$HOME/godot/godot4" --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests $GUT_SUBDIRS -gexit "-gjunit_xml_file=$xml" ) >>"$gout" 2>&1
      hyg_gut_keep "$gout"   # 2026-10-13 (P1): keep the raw output BEFORE any scan below can return; removed again at the call site when the gate is green
      # A test/dep script that fails to COMPILE is logged here but is ABSENT from the
      # JUnit XML (failures="0" still holds) and GUT exits 0 - this masked a real
      # battle.gd compile break. Scan for the load/compile-failure signatures.
      # (NOT bare "SCRIPT ERROR": vendored gut_loader.gd emits a benign one each run.)
      if _gfirst="$(gut_load_failure_line "$gout")" && [ -n "$_gfirst" ]; then
        hyg_rec_begin "GUT load/compile scan"; hyg_rec_end 1 text "$gout" || true
        log "  gate: GUT load/compile scan FAILED: $_gfirst"
        _GATE_FAIL_DETAIL="GUT script failed to load/compile: $_gfirst"
        rm -f "$xml" "$gout"; return 1
      fi
      if [ ! -s "$xml" ] || ! gut_xml_green "$xml"; then
        hyg_rec_begin "GUT (godot)"; hyg_rec_end 1 text "$gout" || true
        log "  GUT RED: $(gut_xml_summary "$xml")"
        _ftmp="$(mktemp 2>/dev/null)" && { { echo "--- GUT RED"; gut_xml_emit_fail_ids "$xml"; } > "$_ftmp" 2>/dev/null; _GATE_FAIL_DETAIL="$(hyg_fail_detail "$_ftmp")"; rm -f "$_ftmp"; }
        [ -n "$_GATE_FAIL_DETAIL" ] || _GATE_FAIL_DETAIL="GUT red (no failing test id in the junit report)"
        _GATE_REC_IDS="$(gut_xml_emit_fail_ids "$xml" 2>/dev/null | sed -nE 's/^--- GUT-FAIL-ID: //p' | head -n 40)" || _GATE_REC_IDS=""; _GATE_REC_IDS_N="$(printf '%s' "$_GATE_REC_IDS" | grep -c .)" || _GATE_REC_IDS_N=0   # q-gate-diag
        hyg_infra_text "$gout" && _GATE_INFRA_HIT=1   # host storage exhaustion, not a red test (hyg_infra_decide)
        rm -f "$xml" "$gout"; return 1
      fi
      # shadow: warn about silently skipped GUT scripts (names ALL of them, and the ones NEW vs the merge target). Blocks only with OVN_GUT_SKIPS_NEW=enforce (default shadow) and a NEW one.
      if declare -F gut_log_skips_note >/dev/null 2>&1 && ! gut_log_skips_note "$gout" "${name:-$(basename "$dir")}" "$STATE_DIR" "$dir" "origin/${mt:-develop}"; then
        log "  GUT: NEW ignored script(s) vs origin/${mt:-develop} (OVN_GUT_SKIPS_NEW=enforce) - gate FAILED"; rm -f "$xml" "$gout"; return 1
      fi
      rm -f "$xml"
    fi
    rm -f "$gout"; ran=1
  fi
  # SHELL SCRIPTS — 2026-09-16 FIX: no gate anywhere ever checked a .sh file's syntax; a broken
  # deploy/setup script could sit merged for as long as nothing happened to invoke it. Cheap
  # (bash -n is near-instant even across dozens of files) so always run, no touched-detection
  # needed.
  while IFS= read -r -d '' sh; do
    if ! bash -n "$sh" 2>/dev/null; then hyg_rec_begin "bash -n" "file=${sh#"$dir"/}"; _GATE_REC_TAIL="$(bash -n "$sh" 2>&1 | tail -n 30 | cut -c1-400)" || true; hyg_rec_end 2 text || true; log "  gate: bash -n FAILED for ${sh#"$dir"/}"; return 1; fi
    ran=1
  done < <(find "$dir" -maxdepth 4 -type f -name "*.sh" -not -path "*/node_modules/*" -print0 2>/dev/null)
  # DOCKER — 2026-09-16 FIX: same audit that found the Swift/Kotlin gaps
  # (see ovn_swift_retag.py's docstring) also found Dockerfiles had zero pre-merge verification —
  # a broken build only ever surfaced at actual Railway/Vercel deploy time. A REAL `docker build`
  # is the only meaningful check, and it's by far the most expensive thing this gate can run
  # (measured 146s cold on billwatch-backend's full FastAPI+deps image), so only pay that cost
  # when the Dockerfile actually differs from the main clone's version — most gate runs won't have
  # touched one at all. Always `docker rmi` the tagged image after, pass or fail, so repeated gate
  # runs don't leak images.
  while IFS= read -r -d '' df; do
    ddir="$(dirname "$df")"; rel="${df#"$dir"/}"; mainfile="$repo/$rel"
    [ -f "$mainfile" ] && cmp -s "$df" "$mainfile" && continue  # unchanged — skip the expensive build
    log "  gate: docker build in $ddir"
    imgtag="hygiene-gate-$(basename "$repo")-$$-$RANDOM"
    # 2026-11-30: a monorepo Dockerfile whose railway.toml dockerfilePath names it is built by Railway with the REPO ROOT as context (COPY iptv-backend/...);
    # building it from its own dir failed in 1s on every pass (iptv_apps claude/feature red 14:30-18:40). Mirror Railway: root context + -f <rel>.
    _dctx="$ddir"; _df_arg="$(basename "$df")"
    if [ -f "$dir/railway.toml" ] && grep -qE "^[[:space:]]*dockerfilePath[[:space:]]*=[[:space:]]*\"$rel\"" "$dir/railway.toml"; then _dctx="$dir"; _df_arg="$rel"; fi
    _dcx="${_dctx#"$dir"}"; _dcx="${_dcx#/}"; hyg_rec_begin "docker build" "context=${_dcx:-.} dockerfile=$_df_arg"; _do="$(hyg_rec_tmp)"   # q-gate-diag: context relative to the worktree root (. = the repo root)
    ( cd "$_dctx" && timeout 400 docker build -t "$imgtag" -f "$_df_arg" . ) 2>&1 | hyg_rec_sink "$_do"; rc=${PIPESTATUS[0]}   # sink: bounded, never fails the build
    hyg_rec_end "$rc" text "$_do" || true; hyg_rec_rm "$_do"
    docker rmi "$imgtag" >/dev/null 2>&1
    [ "$rc" -eq 124 ] && _GATE_TIMEOUT_HIT=1
    [ "$rc" -ne 0 ] && return 1
    ran=1
  done < <(find "$dir" -maxdepth 3 -type f -name "Dockerfile" -print0 2>/dev/null)
  [ "$ran" -eq 1 ] && return 0 || return 2
}

# --- QA enforcement (pre-push), 2026-10-02 ----------------------------------------------------------------------------------------------
# qa_run_shadow.sh runs gates DETACHED after the push, so a gate FAIL there can never block anything. A gate flipped to enforce
# (qa/qa_enforce.sh <gate> enforce -> state/qa_gate_modes.json) is instead run SYNCHRONOUSLY here, after the merge commit exists and the
# build/test gate is green but BEFORE the push. Default behavior is unchanged: with no enforce-mode gate qa_enforce_run.py prints
# {"action":"proceed"} immediately and the merge goes out exactly as before. Only a FAIL from an enforce-mode gate blocks; anything else
# (UNVERIFIED/timeout/crash/missing helper) proceeds. On a block only the clean prefix before the first offending commit is merged, so
# one bad commit cannot starve the unrelated good work behind it (the hygiene lock-starvation lesson). See qa/qa_enforce_run.py.
# QA_GATES_DIR overrides where gate_*.py live (tests use stub gates); OVN_QA_ENFORCE=off disables enforcement entirely (rollback).
_QE_HELPER="${QA_ENFORCE_HELPER:-$SCRIPT_DIR/qa/qa_enforce_run.py}"
_qe_py="$(command -v python3.12 || command -v python3 || true)"
# qa_enforce_precheck <repo> <tmp_main> <feature_tip_sha>: sets _qe_action (proceed|block), _qe_clean, _qe_gate, _qe_off, _qe_subject, _qe_finding, _qe_held.
qa_enforce_precheck() {
  _qe_action=proceed; _qe_clean=""; _qe_gate=""; _qe_off=""; _qe_subject=""; _qe_finding=""; _qe_held=0
  [ "${OVN_QA_ENFORCE:-on}" = "off" ] && return 0
  [ -f "$_QE_HELPER" ] && [ -n "$_qe_py" ] || return 0
  local out base head
  base="$(git -C "$2" rev-parse 'HEAD^1' 2>/dev/null)"; head="$(git -C "$2" rev-parse HEAD 2>/dev/null)"
  [ -n "$base" ] && [ -n "$head" ] || return 0
  out="$(PATH="$HOME/qa-venv/bin:$HOME/qa-tools/bin:$HOME/aider-venv/bin:/usr/local/bin:/usr/bin:/bin:$PATH" OVN_DIR="$SCRIPT_DIR" QA_STATE_DIR="$STATE_DIR" \
         "$_qe_py" "$_QE_HELPER" precheck --repo "$1" --name "$(basename "$1")" --base "$base" --head "$head" --tip "$3" --branch "$FEAT" 2>>"${HYGIENE_QA_ERR:-/dev/null}" | tail -1)"
  if ! printf '%s' "$out" | jq -e . >/dev/null 2>&1; then
    log "  QA enforce: helper gave no usable answer - UNVERIFIED, proceeding (infra problems never block a merge)"; return 0
  fi
  _qe_action="$(printf '%s' "$out" | jq -r '.action // "proceed"')"
  [ "$_qe_action" = "block" ] || { _qe_action=proceed; return 0; }
  _qe_clean="$(printf '%s' "$out" | jq -r '.clean_ref // ""')"; _qe_gate="$(printf '%s' "$out" | jq -r '.gate // ""')"
  _qe_off="$(printf '%s' "$out" | jq -r '.offender // ""')"; _qe_subject="$(printf '%s' "$out" | jq -r '.subject // ""')"
  _qe_finding="$(printf '%s' "$out" | jq -r '.finding // ""')"; _qe_held="$(printf '%s' "$out" | jq -r '.held // 0')"
  return 0
}

# --- gate-only entry (2026-10-13, package reconcile-llm-resolve-gate) ----------------------------------------------------------------------------
# reconcile_branches.sh's LLM-assisted conflict resolve used to text-extract run_gate with sed, source it under `set -uo pipefail` and call it - but run_gate has since grown
# dependencies reconcile never defines ($SCRIPT_DIR, $STATE_DIR, acquire_lock, hyg_gate_run, ...), so the first unbound variable killed the shell ("SCRIPT_DIR: unbound variable"):
# 142 aider attempts since 09-21, 0 resolved, an empty result that never alerted, and an orphaned /tmp worktree per attempt. HYGIENE_GATE_ONLY=1 HYGIENE_GATE_REPO=<abs main clone>
# HYGIENE_GATE_WT=<worktree> runs the REAL run_gate in its own process (every helper defined, no set -u hazard) and exits with its code: 0 green, 1 red, 2 nothing to check, 3 bad usage.
# OVN_STUB_LEAK_ALERT=off + run_gate's HYGIENE_GATE_ONLY read-only stub block keep this probe from advancing OR resetting the stub-leak state of the hygiene lanes. Nothing below this block runs in this mode.
if [ "${HYGIENE_GATE_ONLY:-0}" = 1 ]; then
  if [ -z "${HYGIENE_GATE_REPO:-}" ] || [ -z "${HYGIENE_GATE_WT:-}" ]; then
    echo "HYGIENE_GATE_ONLY=1 needs HYGIENE_GATE_REPO and HYGIENE_GATE_WT" >&2; exit 3
  fi
  OVN_STUB_LEAK_ALERT=off
  run_gate "$HYGIENE_GATE_REPO" "$HYGIENE_GATE_WT"; _go_rc=$?
  # completion marker (last stdout line): reconcile_branches.sh only trusts an rc 0 that comes WITH this line, so an older branch_hygiene.sh that ignores HYGIENE_GATE_ONLY
  # (partial deploy; its empty-repo-list exit is rc 0) can never read as a green gate - even with OVN_LLM_RESOLVE_PREFLIGHT=off.
  echo "HYGIENE_GATE_ONLY done rc=${_go_rc}"; exit "$_go_rc"
fi

# --- per repo ----------------------------------------------------------------
for repo in "${REPOS[@]}"; do
  name="$(basename "$repo")"
  [ -d "$repo/.git" ] || { log "SKIP $name (no .git at $repo)"; report "| $name | skipped (no checkout) |"; continue; }
  log "=== $name ($repo) ==="
  log "  feature branch: $FEAT"   # 2026-11-02 (F4): ovn_hygiene_stuck_check.sh reads the LAST result per (repo, feature branch) from this log; the overnight/feature and claude/feature passes each print their own section
  # 2026-09-01 FIX: resolve $repo to ABSOLUTE so the found venv_pytest path
  # survives the `cd` into the worktree (a relative path breaks -> timeout ENOENT
  # -> gate falsely fails; this stranded every python repo off main).
  repo="$(cd "$repo" 2>/dev/null && pwd || echo "$repo")"
  git -C "$repo" fetch --prune --quiet origin 2>/dev/null
  hyg_pm_setup "$repo"   # 2026-10-12: per-clone progress-file merge driver (see hyg_progress_autoresolve)

  DEF="$(git -C "$repo" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's@^origin/@@')"
  DEF="${DEF:-main}"
  # SAFETY (2026-09-14): default merge target must be 'develop' (staging), NOT $DEF
  # (the repo's actual default branch, almost always 'main'/production). A bare
  # manual invocation of this script with HYGIENE_MERGE_TARGET unset used to fall
  # through to $DEF and silently merge+push overnight/feature straight to main,
  # bypassing the gated promote_to_prod.sh entirely - confirmed live: gitlark got
  # 167 commits pushed to production main this way. The cron always sets
  # HYGIENE_MERGE_TARGET=develop explicitly; this default now matches that intent
  # so an unset env var can never target production by accident. Falls back to
  # $DEF only if the repo genuinely has no 'develop' ref, with a loud warning.
  mt="${HYGIENE_MERGE_TARGET:-develop}"
  if ! git -C "$repo" show-ref --verify --quiet "refs/remotes/origin/$mt"; then
    log "  WARNING: merge target '$mt' has no origin ref for $name — falling back to $DEF (repo default branch). Set HYGIENE_MERGE_TARGET explicitly to silence this."
    mt="$DEF"
  fi

  # 2. delete branches merged into main (local + remote), preserving protected refs
  protected="^(${DEF}|${mt}|develop|overnight/feature|claude/feature)$"
  git -C "$repo" for-each-ref --format='%(refname:short)' refs/heads \
    | grep -vE "$protected" \
    | while IFS= read -r b; do
        [ -z "$b" ] && continue
        if git -C "$repo" merge-base --is-ancestor "$b" "origin/$DEF" 2>/dev/null; then
          if [ "$DRY_RUN" = 1 ]; then log "  [dry-run] would prune local (merged): $b"
          else git -C "$repo" branch -D "$b" >/dev/null 2>&1 && log "  pruned local (merged): $b"; fi
        fi
      done
  git -C "$repo" for-each-ref --format='%(refname:short)' refs/remotes/origin \
    | sed 's@^origin/@@' \
    | grep -vE "$protected|^(HEAD|origin)$" | grep -vE '^dependabot/' \
    | while IFS= read -r b; do
        [ -z "$b" ] && continue
        if git -C "$repo" merge-base --is-ancestor "origin/$b" "origin/$DEF" 2>/dev/null; then
          if [ "$DRY_RUN" = 1 ]; then log "  [dry-run] would prune remote (merged): $b"
          else git -C "$repo" push --quiet origin --delete "$b" >/dev/null 2>&1 && log "  pruned remote (merged): $b"; fi
        fi
      done

  # 3. delete stale dated overnight/YYYY-MM-DD/* branches older than KEEP_DAYS
  git -C "$repo" for-each-ref --format='%(refname:short)' refs/remotes/origin \
    | sed 's@^origin/@@' \
    | grep -E '^overnight/[0-9]{4}-[0-9]{2}-[0-9]{2}/' \
    | while IFS= read -r b; do
        d="$(echo "$b" | sed -E 's@^overnight/([0-9]{4}-[0-9]{2}-[0-9]{2})/.*@\1@')"
        de="$(date -j -f %Y-%m-%d "$d" +%s 2>/dev/null || date -d "$d" +%s 2>/dev/null)"
        [ -z "$de" ] && continue
        age=$(( (NOW_EPOCH - de) / 86400 ))
        if [ "$age" -gt "$KEEP_DAYS" ]; then
          if [ "$DRY_RUN" = 1 ]; then log "  [dry-run] would prune stale dated: $b (${age}d)"
          else
            git -C "$repo" push --quiet origin --delete "$b" >/dev/null 2>&1 && log "  pruned stale dated: $b (${age}d)"
            git -C "$repo" branch -D "$b" >/dev/null 2>&1
          fi
        fi
      done

  hyg_placeholder_landed "$name" "$repo" "$mt"   # q-fri-shapes: SHADOW report of placeholder files on the merge target (once per repo per UTC day)

  # 4. reconcile $FEAT -> main behind a gate
  if ! git -C "$repo" rev-parse --verify --quiet origin/$FEAT >/dev/null; then
    report "| $name | no $FEAT |"; continue
  fi
  ahead="$(git -C "$repo" rev-list --count origin/$mt..origin/$FEAT 2>/dev/null)"
  if [ "${ahead:-0}" -eq 0 ]; then
    rm -f "$STATE_DIR/branch_hygiene_review_${name}"   # clear any stale flag now that it's synced
    hyg_gate_streak "$name" "$FEAT" 0                  # nothing ahead = nothing red to gate: a gate-failure streak is over (fixed out of band)
    hyg_merge_streak "$name" "$FEAT" 0                 # nothing ahead = nothing left to merge: a merge-conflict streak is over
    hyg_infra_skip_reset "$name" "$FEAT"               # nothing ahead = nothing skipped: the consecutive infra-skip count is over
    [ "${DRY_RUN:-0}" = 1 ] || ovn_gradle_infra_red_count "$STATE_DIR" "$name" "$FEAT" reset >/dev/null   # ... and so is the consecutive INFRA-RED count
    [ "${DRY_RUN:-0}" = 1 ] || rm -f "$STATE_DIR/stub_leak_streak/${name}__${FEAT//[^A-Za-z0-9._-]/_}" 2>/dev/null   # nothing ahead = nothing flagged: a stub-leak streak (and its alerted=1 dedup) is over (P11 reviewer fix)
    # feature has nothing to land, but $mt (develop) may have advanced independently
    # (reconcile's main->develop back-merges, an out-of-band landing) — keep feature
    # CURRENT so it never falls BEHIND develop. ahead==0 means feature ⊆ $mt, so this
    # is always a clean fast-forward (no merge commit, no conflict possible). This is
    # the hourly safety net for the "feature drifted behind develop" class (iptv +12).
    behind="$(git -C "$repo" rev-list --count origin/$FEAT..origin/$mt 2>/dev/null || echo 0)"
    # NOTE 2026-09-07: hygiene no longer pushes origin/$FEAT (it raced the fleet's own pushes and
    # forced diverged-heals). reconcile_branches.sh (every 20min, lock-free) owns develop->feature.
    [ "${behind:-0}" -gt 0 ] && log "  $FEAT is +$behind behind $mt — reconcile will sync it (hygiene no longer pushes $FEAT)"
    # 2026-10-02: nothing left to hold, so THIS branch's QA-block record is stale. Keyed by repo+branch (same expansion as blocked_key in
    # qa_enforce_run.py) so the claude/feature pass cannot delete the overnight/feature pass's record (that re-alerted every hour).
    rm -f "$STATE_DIR/qa_blocked/${name}__${FEAT//[^A-Za-z0-9._-]/_}.json" 2>/dev/null
    log "  $FEAT already in $mt — nothing to land"
    report "| $name | in sync |"; continue
  fi

  auto="$AUTO_MERGE_DEFAULT"
  [ -n "${AUTO_MERGE_OVERRIDE[$name]:-}" ] && auto="${AUTO_MERGE_OVERRIDE[$name]}"
  flag="$STATE_DIR/branch_hygiene_review_${name}"
  mkdir -p "$STATE_DIR"

  if [ "$auto" != "true" ]; then
    echo "$FEAT is ${ahead} commits ahead of $mt — flag-only (auto_merge disabled) $(date)" > "$flag"
    log "  FLAG-ONLY: $name $FEAT +$ahead (human approval required)"
    report "| $name | ⚠️ +$ahead, needs human merge (flag-only) |"; continue
  fi

  # isolated worktree at $FEAT so the live checkout is untouched
  wt="$(mktemp -d "/tmp/hygiene-${name}.XXXX" 2>/dev/null)" || wt=""   # 2026-10-16: empty (mktemp failed) makes the worktree add below fail into the infra path; every rm below is guarded
  if ! _wt_err="$(git -C "$repo" worktree add --detach --quiet "$wt" origin/$FEAT 2>&1)"; then
    [ -n "$wt" ] && rm -rf "$wt"   # 2026-09-30: the mktemp dir leaked on every failed worktree add
    # 2026-10-13: a worktree that cannot be created because /tmp is full is host infra, not this repo's fault (see hyg_infra_decide): no review flag, no blame, retry next pass.
    _wt_hit=0; hyg_infra_str "$_wt_err" && _wt_hit=1
    if hyg_infra_decide "$name" "$FEAT" "$_wt_hit"; then
      log "  gate-infra-skip: could not create worktree (host storage exhaustion: ${_wt_err:0:160}) - not flagging, retrying next pass"
      report "| $name | ⏭ +$ahead, gate skipped (host infra: could not create worktree) - retry next pass |"; continue
    fi
    log "  could not create worktree — flagging"; echo "worktree add failed $(date)" > "$flag"
    report "| $name | ⚠️ +$ahead, worktree failed |"; continue
  fi
  # TREE GUARD (2026-09-30): never merge a branch that tracks a machine-local absolute symlink (a committed .venv/node_modules link
  # replaces the real directory in the working clones - see scripts/lib_tree_guard.sh).
  _abs_links="$(ovn_abs_symlinks "$repo" "origin/$mt" "origin/$FEAT")"
  if [ -n "$_abs_links" ]; then
    log "  TREE GUARD: $FEAT adds absolute symlink(s) vs $mt: $(printf '%s' "$_abs_links" | tr '\n' ' ') - NOT merging, flagged"
    echo "absolute symlink(s) tracked on $FEAT: $_abs_links $(date)" > "$flag"
    git -C "$repo" worktree remove --force "$wt" >/dev/null 2>&1
    report "| $name | 🔴 +$ahead, tracks absolute symlink(s) (tree guard) |"; continue
  fi
  # gate: does $FEAT build + test?
  _GATE_GUT_KEEP=""; run_gate "$repo" "$wt"; g=$?
  git -C "$repo" worktree remove --force "$wt" >/dev/null 2>&1

  # 2026-09-15 RETRY-ON-TIMEOUT: a gate that failed specifically because a `timeout`
  # wrapper killed it (exit 124) — not a real red test — gets ONE retry with a fresh
  # worktree before being flagged. Every one of 40 historical "gate FAILED" flags on
  # billwatch investigated so far was this exact pattern (contention-caused, 100x
  # slower than a normal run, self-healed on the NEXT scheduled cycle with zero code
  # change) — this just does that same self-heal immediately instead of waiting up
  # to 3h for the next cron tick and burning a human/Claude review flag on nothing.
  # 2026-09-19: _GATE_TIMEOUT_HIT is now also set by the gradlew gate above on a
  # "Gradle build daemon disappeared unexpectedly" / AAPT2 "Idle daemon unexpectedly
  # exit" infra crash — same known-flaky, not-a-red-test category, so it gets the
  # same one-retry treatment (confirmed via a standalone `./gradlew test` rerun of
  # billwatch's exact failing commit passing clean).
  if [ "$g" -eq 1 ] && [ "${_GATE_TIMEOUT_HIT:-0}" = 1 ]; then
    log "  gate hit a known infra flake (timeout or Gradle daemon crash, not a red test) — retrying once with a fresh worktree"
    wt2="$(mktemp -d "/tmp/hygiene-${name}-retry.XXXX" 2>/dev/null)" || wt2=""
    if git -C "$repo" worktree add --detach --quiet "$wt2" origin/$FEAT 2>/dev/null; then
      run_gate "$repo" "$wt2"; g=$?
      git -C "$repo" worktree remove --force "$wt2" >/dev/null 2>&1
    else
      [ -n "$wt2" ] && rm -rf "$wt2"   # 2026-10-13: the mktemp dir leaked whenever this retry worktree add failed (60 empty /tmp/hygiene-*-retry.* dirs on the box)
    fi
  fi

  # 2026-10-13 (part B, see hyg_infra_decide): a failed gate whose output is host storage exhaustion (or whose /tmp cannot create a dir now) is neither red nor blamed on this repo.
  # g=3 = infra skip: no hyg_gate_streak call (neither increment nor reset), no review flag, retried next pass. OVN_HYG_INFRA_SKIP=off = old behaviour.
  # 2026-11-11 (q-infra-gates): INFRA-RED = the gradle gate failed with a daemon/host signature even after ./gradlew --stop + one retry. g=4: no red streak, no review flag, no revert/park,
  # NOT merged (conservative), warn once an hour under the distinct key gradle-infra-red. OVN_GRADLE_INFRA_RETRY=off = old scoring (plain red).
  # Not silent forever: INFRA-RED passes are counted per repo+lane (state/gradle_infra_red_count/, reset by any other verdict). The first OVN_HYG_INFRA_RED_MAX (default 3) consecutive passes are g=4;
  # from the next one on the failure falls through to NORMAL red scoring (review flag + hyg_gate_streak, so ovn_hygiene_stuck_check pages) - it still never merges - and a `crit` alert is raised.
  _ir_fall=""; _ir_n=0; _ir_max="${OVN_HYG_INFRA_RED_MAX:-3}"; case "$_ir_max" in ''|*[!0-9]*) _ir_max=3;; esac
  if [ "$g" -eq 1 ] && [ "${_GATE_INFRA_RED:-0}" = 1 ] && [ "${OVN_GRADLE_INFRA_RETRY:-on}" != off ]; then
    if [ "$DRY_RUN" = 1 ]; then _ir_n="$(ovn_gradle_infra_red_count "$STATE_DIR" "$name" "$FEAT" get)"; _ir_n=$((_ir_n + 1))
    else _ir_n="$(ovn_gradle_infra_red_count "$STATE_DIR" "$name" "$FEAT" inc)"; fi
    if [ "$_ir_n" -le "$_ir_max" ]; then g=4
    else
      _ir_fall="INFRA-RED persisted $_ir_n passes"
      log "  gate INFRA-RED budget exhausted ($_ir_n consecutive INFRA-RED passes for $name $FEAT > $_ir_max) - scoring this failure as a normal red (still not merged)"
      [ "$DRY_RUN" = 1 ] || ovn_gradle_infra_alert "$STATE_DIR" "$name:$FEAT" "gradle gate INFRA-RED for $_ir_n consecutive passes (> OVN_HYG_INFRA_RED_MAX=$_ir_max) - escalated to a normal red (review flag + gate streak); +$ahead held, NOT merged, needs a human" crit
    fi
  elif [ "$DRY_RUN" != 1 ]; then ovn_gradle_infra_red_count "$STATE_DIR" "$name" "$FEAT" reset >/dev/null; fi   # any other verdict ends the consecutive INFRA-RED count
  if [ "$g" -ne 1 ]; then hyg_infra_skip_reset "$name" "$FEAT"
  elif hyg_infra_decide "$name" "$FEAT" "${_GATE_INFRA_HIT:-0}"; then g=3; fi
  if [ "$g" -eq 4 ]; then
    log "  gate INFRA-RED: $name $FEAT +$ahead - gradle daemon/host fault persisted after ./gradlew --stop and one retry; not a code failure: no streak, no flag, NOT merging, retrying next pass"
    [ "$DRY_RUN" = 1 ] || ovn_gradle_infra_alert "$STATE_DIR" "$name:$FEAT" "gradle gate INFRA-RED (daemon/host fault persisted after ./gradlew --stop + retry; pass $_ir_n of $_ir_max before it is scored as a red); +$ahead held, not merged, not counted as a code failure"
    report "| $name | 🟠 +$ahead, gate INFRA-RED (gradle daemon/host fault) - not merged, not a code failure |"; continue
  fi
  if [ "$g" -eq 3 ]; then
    log "  gate-infra-skip: $name $FEAT +$ahead - the gate failed on host storage exhaustion (/tmp), not on code; no red streak, no review flag, retrying next pass"
    report "| $name | ⏭ +$ahead, gate skipped (host infra: storage exhausted) - retry next pass |"; continue
  fi

  # Auto-merge ONLY when tests actually ran and passed (g==0). A failed gate (1)
  # OR "no build/test to gate on" (2) is flagged, never merged — so a repo whose
  # tests we can't detect can never be silently auto-deployed.
  hyg_gate_streak "$name" "$FEAT" "$g"   # consecutive-failure alert + reset on green (see hyg_gate_streak)
  if [ "$g" -eq 0 ] && [ -n "${_GATE_GUT_KEEP:-}" ]; then rm -f "$_GATE_GUT_KEEP"; _GATE_GUT_KEEP=""; fi   # green: nothing to explain (hyg_gut_keep, P1)
  if [ "$g" -ne 0 ]; then
    reason=$([ "$g" -eq 1 ] && echo "gate FAILED (build/tests red${_ir_fall:+; $_ir_fall})" || echo "no build/test gate available")
    echo "$reason: $FEAT +$ahead $(date)" > "$flag"
    log "  $reason for $name — NOT merging, flagged for review"
    [ -n "${_GATE_GUT_KEEP:-}" ] && log "  gate GUT output kept in $_GATE_GUT_KEEP"
    report "| $name | 🔴 +$ahead, $reason — needs review |"; continue
  fi

  # gate passed: tests ran green. Merge $FEAT into main.
  if [ "$DRY_RUN" = 1 ]; then
    log "  [dry-run] gate green — would merge $FEAT (+$ahead) -> $mt, push, sync feature"
    report "| $name | [dry-run] would merge +$ahead (gate green) |"; continue
  fi
  tmp_main="$(mktemp -d "/tmp/hygiene-main-${name}.XXXX" 2>/dev/null)" || tmp_main=""
  if ! git -C "$repo" worktree add --quiet "$tmp_main" "origin/$mt" 2>/dev/null; then
    [ -n "$tmp_main" ] && rm -rf "$tmp_main"   # 2026-10-13: the mktemp dir leaked on a failed main-worktree add (same as the feature worktree above)
    log "  could not create main worktree — flagging"; echo "main worktree failed $(date)" > "$flag"
    report "| $name | ⚠️ +$ahead, main worktree failed |"; continue
  fi
  # 2026-09-16 CRITICAL FIX: this checkout -B almost always fails silently whenever $mt
  # happens to already be checked out somewhere else sharing this repo's refs (e.g. another
  # concurrent worktree on the same branch), leaving $tmp_main in DETACHED HEAD. Every push
  # below then used the AMBIGUOUS form `git push origin "$mt"`, which - while detached -
  # resolves "$mt" as a LOCAL ref lookup FIRST: it finds whatever OTHER ref by that name
  # already exists in this repo's shared ref store and pushes THAT commit, ignoring this
  # worktree's own actual (correctly merged) HEAD entirely. Confirmed live in
  # reconcile_branches.sh's identical pattern: this either silently reports "Everything
  # up-to-date" (false success, nothing real pushed) or gets rejected as non-fast-forward,
  # depending on how stale that other ref happens to be. Main clones here are conventionally
  # checked out to overnight/feature (not $mt=develop), so this specific path has likely been
  # safe in practice - but it's the same latent bug, in the single most critical script in
  # the pipeline (the primary work-landing gate), so it gets the same fix: push HEAD:"$mt"
  # explicitly, which is correct regardless of the worktree's branch/detached state.
  git -C "$tmp_main" checkout -B "$mt" "origin/$mt" --quiet 2>/dev/null
  # 2026-10-12: OVN_PM_DEFER=1 = the per-clone progress-file merge driver steps aside so a conflict on OVERNIGHT_PROGRESS.md/OVERNIGHT_DONE.md surfaces and is resolved by
  # hyg_progress_autoresolve UNDER THE GATE (resolve -> gate -> commit). Any other conflicted file / refusal / red gate = abort as before (the else branch below).
  _MERGE_CONFLICT_FILES=""; _PM_NOTE=""
  if OVN_PM_DEFER=1 git -C "$tmp_main" merge --no-ff --no-edit -m "chore(overnight): reconcile $FEAT into $mt (branch-hygiene, gate=$([ $g -eq 0 ] && echo tests-green || echo no-tests))" origin/$FEAT >/dev/null 2>&1 \
     || hyg_progress_autoresolve "$repo" "$tmp_main" "$name"; then
    hyg_merge_streak "$name" "$FEAT" 0   # the merge went through: a conflict streak is over
    # 2026-10-02 QA enforcement, pre-push (see qa_enforce_precheck above). _qe_hold=1 => do NOT push this merge (nothing landable, or the clean prefix failed its own gate).
    _qe_hold=0; _qe_holdmsg=""
    qa_enforce_precheck "$repo" "$tmp_main" "$(git -C "$repo" rev-parse "origin/$FEAT" 2>/dev/null)"
    if [ "$_qe_action" = "block" ]; then
      log "  QA ENFORCE: gate '$_qe_gate' FAILED commit ${_qe_off:0:12} ($_qe_subject): $_qe_finding"
      if [ -n "$_qe_clean" ]; then
        # land ONLY the clean prefix: redo the merge with the last commit before the offender, then re-run the build/test gate on exactly that prefix
        # (the green gate above judged the whole branch, not this subset).
        git -C "$tmp_main" reset --hard --quiet "origin/$mt" 2>/dev/null
        if OVN_PM_DEFER=1 git -C "$tmp_main" merge --no-ff --no-edit -m "chore(overnight): reconcile $FEAT (QA-clean prefix, ${_qe_held} commit(s) held by gate $_qe_gate) into $mt (branch-hygiene)" "$_qe_clean" >/dev/null 2>&1; then
          wt3="$(mktemp -d "/tmp/hygiene-${name}-qaprefix.XXXX" 2>/dev/null)" || wt3=""; g3=1
          if git -C "$repo" worktree add --detach --quiet "$wt3" "$_qe_clean" 2>/dev/null; then
            run_gate "$repo" "$wt3"; g3=$?
            git -C "$repo" worktree remove --force "$wt3" >/dev/null 2>&1
            # 2026-10-02: same one-retry-on-infra-flake as the whole-branch gate above (timeout / Gradle daemon crash / lock contention). Without it a
            # single flake in this prefix re-gate wrote a review flag and held the whole merge.
            if [ "$g3" -eq 1 ] && [ "${_GATE_TIMEOUT_HIT:-0}" = 1 ]; then
              log "  QA ENFORCE: prefix gate hit a known infra flake - retrying once with a fresh worktree"
              wt4="$(mktemp -d "/tmp/hygiene-${name}-qaprefix-retry.XXXX" 2>/dev/null)" || wt4=""
              if git -C "$repo" worktree add --detach --quiet "$wt4" "$_qe_clean" 2>/dev/null; then
                run_gate "$repo" "$wt4"; g3=$?
                git -C "$repo" worktree remove --force "$wt4" >/dev/null 2>&1
              else [ -n "$wt4" ] && rm -rf "$wt4"; fi
            fi
          else [ -n "$wt3" ] && rm -rf "$wt3"; fi
          if [ "$g3" -eq 0 ]; then
            ahead="$(git -C "$tmp_main" rev-list --count "origin/$mt..HEAD" 2>/dev/null || echo "$ahead")"
            log "  QA ENFORCE: landing the clean prefix only (${_qe_clean:0:12}); ${_qe_held} commit(s) from ${_qe_off:0:12} on stay on $FEAT"
            _qe_holdmsg=""
          else
            _qe_hold=1; echo "QA-clean prefix failed the build/test gate (g=$g3) after gate $_qe_gate blocked ${_qe_off:0:12}: $FEAT $(date)" > "$flag"
            _qe_holdmsg="🔴 QA-clean prefix failed build/test (g=$g3) - needs review"
            log "  QA ENFORCE: the clean prefix did not pass the build/test gate (g=$g3) - NOT merging, flagged"
          fi
        else
          git -C "$tmp_main" merge --abort >/dev/null 2>&1
          _qe_hold=1; _qe_holdmsg="⚠️ QA-clean prefix merge failed - needs review"; echo "QA-clean prefix merge failed ($_qe_gate) $(date)" > "$flag"
        fi
      else
        _qe_hold=1
        _qe_holdmsg="⛔ QA-blocked (gate $_qe_gate: ${_qe_off:0:12}, nothing landable before it)"
        log "  QA-blocked: $name - nothing can land before ${_qe_off:0:12}; exiting cleanly (no failure, no lock held; one alert already in alerts.log)"
      fi
    fi
    # push with a rebase-retry: while the fleet actively works a repo, $mt can advance
    # between our merge and our push (a transient non-ff). Rebasing the merge onto the new
    # tip and retrying once clears that WITHOUT flagging — otherwise every push race left a
    # stale "push failed" review flag (noise). The worktree shares refs with $repo.
    pushed=0
    if [ "$_qe_hold" = 1 ]; then :
    elif git -C "$tmp_main" push --quiet origin "HEAD:$mt" 2>/dev/null; then pushed=1
    elif OVN_PM_DEFER=1 git -C "$tmp_main" pull --rebase --quiet origin "$mt" >/dev/null 2>&1 && git -C "$tmp_main" push --quiet origin "HEAD:$mt" 2>/dev/null; then pushed=1; fi
    if [ "$_qe_hold" = 1 ]; then
      report "| $name | $_qe_holdmsg |"
    elif [ "$pushed" = 1 ]; then
      # 2026-09-07: do NOT push origin/$FEAT here — the old ff/force-push raced the fleet and could
      # CLOBBER commits the fleet pushed after our merge started. develop->feature is reconcile's job.
      rm -f "$flag"
      log "  MERGED $name $FEAT (+$ahead) -> $mt (reconcile will bring $mt back into $FEAT)"
      # 2026-10-01 QA shadow gates (docs/QA_GATES_SPEC.md): run every installed gate over the merged range IN THE BACKGROUND (detached, niced, bounded,
      # serialized, always exits 0 - results go to state/qa_shadow/*.jsonl, never to this script's verdict). Guarded: no qa/ dir (test sandboxes) or
      # OVN_QA_SHADOW=off -> nothing happens. Cannot delay or fail a merge.
      if [ "${OVN_QA_SHADOW:-on}" != "off" ] && [ -f "$SCRIPT_DIR/qa/qa_run_shadow.sh" ]; then
        _qa_head="$(git -C "$tmp_main" rev-parse HEAD 2>/dev/null)"; _qa_base="$(git -C "$tmp_main" rev-parse 'HEAD^1' 2>/dev/null)"
        if [ -n "$_qa_head" ] && [ -n "$_qa_base" ]; then
          ( OVN_DIR="$SCRIPT_DIR" nohup bash "$SCRIPT_DIR/qa/qa_run_shadow.sh" "$name" "$_qa_base" "$_qa_head" >/dev/null 2>&1 < /dev/null & ) >/dev/null 2>&1 || true
        fi
      fi
      report "| $name | ✅ merged +$ahead to $mt ($([ $g -eq 0 ] && echo gated || echo no-tests))$([ "$_qe_action" = block ] && echo " - partial, QA-held ${_qe_held} after ${_qe_off:0:8}") |"
    else
      log "  push to $mt failed (after rebase-retry) — flagging"; echo "push failed $(date)" > "$flag"
      report "| $name | ⚠️ +$ahead, push failed |"
    fi
  else
    [ -n "$_MERGE_CONFLICT_FILES" ] || _MERGE_CONFLICT_FILES="$(git -C "$tmp_main" diff --name-only --diff-filter=U 2>/dev/null | tr '\n' ' ')"
    git -C "$tmp_main" merge --abort >/dev/null 2>&1
    echo "MERGE CONFLICT: $FEAT +$ahead vs $mt $(date)" > "$flag"
    log "  MERGE CONFLICT for $name — aborted, flagged${_MERGE_CONFLICT_FILES:+ (conflicted: ${_MERGE_CONFLICT_FILES})}${_PM_NOTE:+ [progress auto-merge: ${_PM_NOTE}]}"
    hyg_merge_streak "$name" "$FEAT" 1   # one alerts.log warn per streak of consecutive conflicting passes
    report "| $name | 🔴 +$ahead, merge CONFLICT — needs review |"
  fi
  git -C "$repo" worktree remove --force "$tmp_main" >/dev/null 2>&1
done

log "branch hygiene complete"
# dead-man's-switch ping (no-op unless a heartbeat URL is configured; see shrike_notify_lib.sh)
[ "$DRY_RUN" = "1" ] || { [ -f "$SCRIPT_DIR/shrike_notify_lib.sh" ] && source "$SCRIPT_DIR/shrike_notify_lib.sh" && shrike_monitor_heartbeat BRANCH_HYGIENE; }
