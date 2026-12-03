#!/bin/bash
# ===========================================
# Shrike AI Lab - Overnight Task Runner (SERVER-RESIDENT VERSION)
# ===========================================
# Runs entirely ON the GPU server, scheduled by the overnight-queue.service
# systemd unit (CHANGED 2026-08-15 - was cron, every 2 hours; see below),
# not launchd. This exists because the original Mac-resident version
# (run_overnight.sh) requires the Mac to be awake, plugged in, and reachable
# on the home LAN every night - which breaks the moment the Mac travels and
# isn't reliably connected. This box stays home, stays on, and doesn't
# sleep, so it's the right place for unattended automation to actually live.
#
# CHANGED 2026-08-15: replaced the "every 2 hours" cron entry with a
# continuous systemd loop (Restart=always, RestartSec=20 - see
# /etc/systemd/system/overnight-queue.service). Measured live: the 2-hour
# cadence left the GPU idle ~88% of the time (real work was only ~126 of
# 1080 minutes across 9 cycles in one day), because a cycle finishing in
# 2-20 minutes still had to wait out the rest of the 2-hour window before
# the next one started. The lock file below still exists as a genuine
# safety net (e.g. a manual `queue.sh run-now` overlapping a scheduled
# invocation), not as the primary cadence control anymore.
#
# Two task types:
#   - aider_fix: runs aider against a repo cloned locally under repos/,
#     committing + pushing a branch. Never touches main/develop. Two modes:
#       * one-shot (default): fresh branch off the default branch every run
#         (overnight/<run-key>/<id>) - for a single specific, scoped fix.
#       * persistent_branch:true: reuses ONE fixed branch (overnight/feature)
#         across every run, never resetting it - for an ongoing "review
#         status, pick the next TODO, implement it" task that's meant to
#         accumulate work over many runs/weeks until you review and merge it.
#   - train_job: stops the inference container locally (docker stop),
#     trains locally in ~/shrike-ai-lab-training's venv, then ALWAYS
#     restarts inference afterward (even on failure).
#
# CHANGED 2026-08-04: removed the old "already ran tonight" marker/skip
# logic entirely. That was designed for a once-per-night cron trigger; now
# that this fires continuously (systemd loop, ~20s between cycles) and
# tasks are meant to run every single time they're enabled, a per-calendar-
# day dedup marker would just skip every run after the first each day.
# Cadence is controlled by the systemd unit now - this script always runs
# its full task loop when invoked. Logs and reports are named by a full run
# timestamp (not just date) so multiple same-day runs don't overwrite each
# other's history.
#
# Safety valve: if the SAME task fails 3 runs in a row, THAT TASK is
# auto-disabled (enabled:false in tasks.json) rather than silently burning
# GPU time on a broken task indefinitely. CHANGED 2026-08-08: this
# used to pause the whole queue - live testing showed one structurally-stuck
# task (gitlark repeatedly overflowing context on the same item) took down
# 6 other healthy repos for 4 days with nobody noticing. Now only the
# offending task is disabled; everything else keeps running. Check
# state/failures/<id>.count and the task's own log, fix it, then
# `queue.sh enable <id>`. The global state/PAUSED flag still exists for your
# own manual pause/resume (e.g. during an active chat session) - it's just
# no longer triggered automatically by a single task's failures.
#
# Pause/resume: touch state/PAUSED (from anywhere you can SSH in, e.g. via
# Tailscale from a phone, or `queue.sh pause`) to stop the queue from
# starting further tasks. A task already in progress finishes; pause just
# stops the next one from starting.
#
# Usage:
#   ./run_overnight_server.sh   # always runs the full task loop once
#
# Scheduled continuously by overnight-queue.service (systemd) - nothing
# here depends on the Mac being present, awake, or reachable.
# ===========================================

set -uo pipefail

export PATH="$HOME/aider-venv/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# OVN_SCRIPT_DIR: TEST SEAM (2026-09-30) - lets the integration tests run this real script inside a hermetic fake tree
# (own tasks.json/state/logs/scripts, stub aider/curl on PATH, HOME pointing at a temp dir). Unset in production.
SCRIPT_DIR="${OVN_SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
# optional pilot flags (OVN_ARCHITECT / OVN_BESTOF_N / OVN_EDIT_FORMAT) — toggle without restarts
# 2026-10-20: the flags must be EXPORTED. A plain `.` only set shell variables, so child processes (ovn_stage_runner.sh, the explorer, the planner)
# never saw OVN_STAGE_SCOPE_LEARN=on / OVN_STAGE_SAME_SIG_STOP=on etc. - every flag in this file was silently ignored since it existed.
if [ -f "$SCRIPT_DIR/state/pilot_flags.env" ]; then set -a; . "$SCRIPT_DIR/state/pilot_flags.env"; set +a; fi

LITELLM_MASTER_KEY="${LITELLM_MASTER_KEY:-sk-shrike-local}"
MODEL_NAME="${OVERNIGHT_MODEL:-qwen-dflash-27B}"
LITELLM_BASE="http://localhost:4000"
INFERENCE_CONTAINER="${INFERENCE_CONTAINER:-shrike-llama-dflash-35b}"

# Explicit context-window metadata for aider (2026-08-08 hardening). Without
# this, aider doesn't recognize the custom model name and warns "Unknown
# context window size and costs, using sane defaults" - it can't proactively
# manage/trim context, it just sends and lets the API 400 on overflow (the
# ContextWindowExceededError failures documented throughout this file).
# Confirmed via `curl .../v1/models` that the real ceiling is 16384 tokens.
MODEL_METADATA_FILE="$SCRIPT_DIR/model-metadata.json"

# Shared quality bar, appended to every aider_fix task's prompt (2026-08-08
# hardening) so it doesn't need to be copy-pasted into every task definition
# and applies uniformly to one-off tasks added later via `queue.sh add` too.
STANDARDS_SUFFIX="

HOW TO WORK (follow every call):
You have NO shell. You cannot run tests, pytest, npm, or any command. Never say 'let me run the tests' or 'let me check if it imports' - that burns the whole call and commits nothing. Aider runs the test suite for you AFTER your edit and pastes any failures back; read those and fix your code until the suite is green. That is how work lands.

1. ONE item, minimal focused diff. Edit only the specific file(s) the item names, match the existing style, add no new dependencies unless the item requires them.
2. Write the diff THIS call. One or two sentences of plan, then the change. If you catch yourself still explaining or asking for more files, stop and write the diff with what you already have - a slightly imperfect real change beats a perfect explanation that gets killed at 600s.
3. Keep it compiling and green. A commit that breaks the build (a syntax/import/parse error) is auto-reverted and nothing lands; when aider shows failing tests, fix them before you finish.
4. Report ONLY via commit-message trailer lines - never edit the overnight progress log (it is read-only and the runner maintains it from your commit):
   DONE: <exact Next Steps item text you finished>
   DECISION: <what you decided and why>   (required when the item is marked NEEDS DECISION)
   NEW: <a short follow-up item>
   DELETE: <path>   (to remove a file - never edit the file to delete it)
5. Do not guess. Use the repo-map and already-open files to find a file's real path and a method's real name/signature before you reference it - a guessed path or API wastes the whole call.
6. If every listed item is blocked or human-only, do not re-argue them - make one small genuine improvement elsewhere (a real bug fix, a docs fix, a safe refactor) and note it with a NEW: trailer.
7. WRITING A TEST? Assert PROPERTIES you can derive by reading the code - a type, a bound/range, monotonicity, idempotence, that it raises on bad input, that a round-trip preserves data, that two code paths agree - NOT a guessed exact number/string. Only hard-code an exact expected value if you can compute it by tracing the code; if you cannot, assert the property instead. A wrong hard-coded expected value that the real code does not produce is the #1 reason the gate reverts your work - it makes your own new test fail. When in doubt, assert less-specifically-but-correctly rather than exactly-but-wrong.

Budget: ~85 tokens/sec, hard-killed at 600s (~40000 tokens) - ample for one complete, correct change. Do not rush out a broken diff to save budget."
TRAINING_DIR="$HOME/shrike-ai-lab-training"

TASKS_FILE="$SCRIPT_DIR/tasks.json"
STATE_DIR="$SCRIPT_DIR/state"

# 2026-09-28: shared "which item did this cycle actually work on" resolver — see
# scripts/lib_item_select.sh for the full root-cause writeup. record_outcome() below uses
# this instead of its own independent top-of-file re-grep.
type ovn_hto >/dev/null 2>&1 || . "$SCRIPT_DIR/scripts/lib_helper_timeout.sh" 2>/dev/null || { ovn_hto(){ shift 2; "$@"; }; ovn_hto_open(){ shift 2; "$@"; }; ovn_hto_restore_file(){ :; }; ovn_hto_git_recover(){ :; }; ovn_hto_snapshot_untracked(){ :; }; ovn_hto_sentinel(){ :; }; ovn_hto_recover_done(){ :; }; }   # helper wall-clock cap (hotfix-scout-hang)
# Z7-B (2026-11-09): bounded git network calls (ovn_gitb), the bounded push-rejected rebase retry (ovn_push_rebase_retry) and `[HH:MM:SS] phase=<name> start|end` cycle-log lines (ovn_phase)
type ovn_gitb >/dev/null 2>&1 || . "$SCRIPT_DIR/scripts/lib_push_bound.sh" 2>/dev/null || { ovn_gitb(){ git "$@"; }; ovn_gitb_pull_rebase(){ if [ "${1:-}" = "-C" ]; then local _d="$2"; shift 2; git -C "$_d" pull --rebase "$@"; else git pull --rebase "$@"; fi; }; ovn_phase(){ return 0; }; ovn_push_rebase_retry(){ git pull --rebase origin "$1" >>"${2:-/dev/null}" 2>&1 && git push origin "$1" --quiet 2>>"${2:-/dev/null}"; }; }
# shellcheck source=scripts/lib_item_select.sh
source "$SCRIPT_DIR/scripts/lib_item_select.sh" 2>/dev/null || true
# shellcheck source=scripts/lib_stage_credit.sh
source "$SCRIPT_DIR/scripts/lib_stage_credit.sh" 2>/dev/null || true
# 2026-10-02 (bugs-first): the selectors below pipe through ovn_bug_first_order; if the lib failed to source these must degrade to the OLD behaviour
# (identity filter, no bug ever detected) instead of "command not found" emptying every selector.
command -v ovn_bug_first_order >/dev/null 2>&1 || ovn_bug_first_order() { cat; }
# >>> d3 scout-slice filter
# 2026-10-18 (D3-step-ordering gap fill): the "Doable Next Steps" list the SCOUT is shown goes through the same dependency-aware item filter the stage runner's picker uses
# (scripts/ovn_stage_order.py item-filter), so a test-first line is not offered while the open source line it verifies is. OVN_STAGE_ORDER=off|shadow|enforce, default SHADOW:
# lines pass through unchanged and would-skip decisions go to state/stage_order_shadow.log. Fail-open everywhere (no python / script / progress file / any error => the input),
# and a filter that would EMPTY a non-empty slice returns the input instead (the scout is never starved by the filter).
_ovn_so_slice_filter() {
  local _in _out _m="${OVN_STAGE_ORDER:-shadow}" _py="${SCRIPT_DIR:-.}/scripts/ovn_stage_order.py"
  local _to=(); command -v timeout >/dev/null 2>&1 && _to=(timeout "${OVN_STAGE_ORDER_TIMEOUT:-5}")   # a hung/slow filter falls back to the input (fail-open), never stalls the scout
  _in="$(cat)"
  [ -n "$_in" ] || return 0
  if [ "$_m" = off ] || [ ! -f "$_py" ] || [ ! -f OVERNIGHT_PROGRESS.md ]; then printf '%s\n' "$_in"; return 0; fi
  if _out="$(printf '%s\n' "$_in" | ${_to[@]+"${_to[@]}"} python3 "$_py" item-filter --mode "$_m" --progress OVERNIGHT_PROGRESS.md --repo "$(basename "$PWD")" --log "${STATE_DIR:-${SCRIPT_DIR:-.}/state}/stage_order_shadow.log" 2>/dev/null)" && [ -n "$_out" ]; then
    printf '%s\n' "$_out"
  else
    printf '%s\n' "$_in"
  fi
  return 0
}
# <<< d3 scout-slice filter
# >>> y4 scout item-deps filter
# 2026-11-05 (Y4): same behaviour-dependency gate as the stage runner picker (scripts/ovn_item_deps.py), applied to the scout's slice. OVN_ITEM_DEPS=off|shadow|enforce, default SHADOW (input
# unchanged, would-defer rows -> state/item_deps_shadow.log). Fail-open; a filter that would EMPTY a non-empty slice returns the input.
_ovn_id_slice_filter() {
  local _in _out _m="${OVN_ITEM_DEPS:-shadow}" _py="${SCRIPT_DIR:-.}/scripts/ovn_item_deps.py"
  local _to=(); command -v timeout >/dev/null 2>&1 && _to=(timeout "${OVN_ITEM_DEPS_TIMEOUT:-5}")
  _in="$(cat)"
  [ -n "$_in" ] || return 0
  if [ "$_m" = off ] || [ ! -f "$_py" ] || [ ! -f OVERNIGHT_PROGRESS.md ]; then printf '%s\n' "$_in"; return 0; fi
  if _out="$(printf '%s\n' "$_in" | ${_to[@]+"${_to[@]}"} python3 "$_py" item-filter --mode "$_m" --progress OVERNIGHT_PROGRESS.md --repo "$(basename "$PWD")" --log "${STATE_DIR:-${SCRIPT_DIR:-.}/state}/item_deps_shadow.log" --tree "$PWD" 2>/dev/null)" && [ -n "$_out" ]; then
    printf '%s\n' "$_out"
  else
    printf '%s\n' "$_in"
  fi
  return 0
}
# <<< y4 scout item-deps filter
command -v ovn_has_bug_line >/dev/null 2>&1 || ovn_has_bug_line() { return 1; }
command -v ovn_is_manual_bug_text >/dev/null 2>&1 || ovn_is_manual_bug_text() { return 1; }
command -v ovn_open_bug_count >/dev/null 2>&1 || ovn_open_bug_count() { printf '0'; }
# shellcheck source=scripts/lib_tree_guard.sh
source "$SCRIPT_DIR/scripts/lib_tree_guard.sh" 2>/dev/null || ovn_unstage_abs_symlinks(){ :; }
# 2026-11-11 (q-infra-gates): gradle host-infra classification + one retry after ./gradlew --stop. Lib absent = the old single run.
# shellcheck source=scripts/lib_gradle_infra.sh
source "$SCRIPT_DIR/scripts/lib_gradle_infra.sh" 2>/dev/null || { OVN_GRADLE_INFRA_RED=0; ovn_gradle_run(){ ( cd "$1" && export ANDROID_HOME="$HOME/android-sdk" && [ -f local.properties ] || echo "sdk.dir=$ANDROID_HOME" > local.properties && timeout "${3:-900}" ./gradlew test --console=plain ) > "$2" 2>&1; }; ovn_gradle_infra_alert(){ :; }; }
# shellcheck source=scripts/lib_gut_xml.sh
# 2026-10-01: correct GUT green check (root <testsuites failures/errors); the old grep 'failures="0"' passed red suites (xlite main red since 09-29).
source "$SCRIPT_DIR/scripts/lib_gut_xml.sh" 2>/dev/null || { gut_xml_green(){ return 1; }; gut_xml_summary(){ echo "lib_gut_xml.sh missing"; }; gut_xml_emit_fail_ids(){ :; }; }
# partial-deploy guard (2026-10-13, review of package gate): a lib_gut_xml.sh that sources fine but PREDATES gut_subdirs_flag/gut_load_failure_line (rsync order, stale live copy) must not leave
# them undefined - an undefined gut_load_failure_line made the hygiene gate MERGE a parse-broken tests/<sub> script. Define each fallback only when the function is missing.
declare -F gut_subdirs_flag >/dev/null 2>&1 || gut_subdirs_flag(){ [ "${OVN_GUT_SUBDIRS:-on}" = "off" ] || printf '%s' "-ginclude_subdirs"; }
declare -F gut_load_failure_line >/dev/null 2>&1 || gut_load_failure_line(){ grep -m1 -E 'Failed to load script|Failed to compile depended scripts' "${1:-/dev/null}" 2>/dev/null; }
# 2026-10-09 (harness-credit-integrity, picker patterns): "BLOCKED" must only park an item when it is the UPPER-CASE tag - a lower-case "blocked" in an item's prose used to hide
# the item from every picker (grep -i). scripts/lib_parked_pattern.sh (package spec-compiler-v2) owns OVN_PARKED_CI_ERE (case-insensitive tags) and OVN_PARKED_CS_ERE (case-sensitive
# BLOCKED); the inline defaults below make this script correct whichever package deploys first. Every picker is: grep -viE "<CI_ERE>" | grep -vE "<CS_ERE>", written with the same default inline (${VAR:-default}) so a block evaluated without these top-of-file defaults (unit-test harnesses extract blocks) still filters instead of matching nothing.
# shellcheck source=scripts/lib_parked_pattern.sh
[ -f "$SCRIPT_DIR/scripts/lib_parked_pattern.sh" ] && source "$SCRIPT_DIR/scripts/lib_parked_pattern.sh"
: "${OVN_PARKED_CI_ERE:=AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}"
: "${OVN_PARKED_CS_ERE:=BLOCKED}"
# shellcheck source=scripts/lib_autotest_base.sh
# 2026-10-01: per-repo switch so aider's --auto-test sees the model's auto-COMMITTED edits (state/autotest_basesha_repos.txt; default: nobody listed = unchanged behaviour).
source "$SCRIPT_DIR/scripts/lib_autotest_base.sh" 2>/dev/null || ovn_autotest_base_export(){ unset OVN_BASE_SHA; }
declare -F ovn_repo_has_autotest >/dev/null 2>&1 || ovn_repo_has_autotest(){ { find "${1:-.}" -maxdepth 4 -type f -path '*/.venv/bin/pytest' 2>/dev/null | grep -q . || find "${1:-.}" -maxdepth 3 -name package.json -not -path '*/node_modules/*' 2>/dev/null | grep -q .; }; }   # lib missing: the old predicate
# shellcheck source=scripts/lib_limiter_lint.sh
source "$SCRIPT_DIR/scripts/lib_limiter_lint.sh" 2>/dev/null || limiter_lint_gate(){ return 0; }   # P6a 2026-10-27: lib absent = no lint
# shellcheck source=scripts/lib_fixup.sh
source "$SCRIPT_DIR/scripts/lib_fixup.sh" 2>/dev/null || { ovn_fixup_kind(){ echo "own-test"; }; ovn_fixup_direction(){ echo "Prefer fixing the TEST's expectation/mocks to match the real behaviour of the source shown; do not change the source unless it is clearly the bug."; }; }
declare -F ovn_aider_commit_rescue >/dev/null 2>&1 || ovn_aider_commit_rescue(){ return 1; }   # lib_fixup.sh missing/old: no commit rescue (2026-10-20)
declare -F ovn_dedupe_is_change >/dev/null 2>&1 || ovn_dedupe_is_change(){ case "${1:-}" in "removed duplicate"*) [ -s "${2:-/nonexistent}" ];; *) return 1;; esac; }   # q-mon-fixes: lib_fixup.sh missing/old
declare -F ovn_empty_test_files_added >/dev/null 2>&1 || ovn_empty_test_files_added(){ return 0; }
# shellcheck source=scripts/lib_postcycle_contract.sh
# q-contract 2026-11-25: post-cycle artifact-test hook (frozen OpenAPI contract / route-tag descriptions); lib missing = no hook (OLD behaviour). OVN_POSTCYCLE_CONTRACT=off|shadow|enforce (default shadow).
source "$SCRIPT_DIR/scripts/lib_postcycle_contract.sh" 2>/dev/null || ovn_postcycle_contract(){ OVN_PCC_AFTER="${2:-}"; OVN_PCC_STATUS=lib-missing; return 0; }
declare -F ovn_fixup_dedupe_defs >/dev/null 2>&1 || ovn_fixup_dedupe_defs(){ return 0; }   # lib_fixup.sh missing/old: no post-fix-up de-duplication (2026-10-18)
declare -F ovn_is_delete_intent >/dev/null 2>&1 || ovn_is_delete_intent(){ grep -qiE '\b(delete|deletes|deleting|deleted|remove|removes|removing|removed)\b.{0,60}\bfiles?\b|\bfiles?\b.{0,60}\b(delete|deletes|deleting|deleted|remove|removes|removing|removed)\b' <<< "${1:-}"; }   # lib_fixup.sh missing: legacy regex
# shellcheck source=scripts/lib_fixup_prompt.sh
# 2026-10-02 (harness-X X3): fix-up prompts built from FACTS (the committed diff, failing ids + assertions), never the old "last change" wording.
source "$SCRIPT_DIR/scripts/lib_fixup_prompt.sh" 2>/dev/null || { ovn_fixup_prompt(){ printf '%s\n\nThe following change was just committed. Ignore any example from your instructions (is_prime/sympy/mathweb).\n\n%s\n\n%s' "$1" "$4" "$5"; }; ovn_fixup_failure_facts(){ printf '%s' "${2:-}"; }; ovn_fixup_extra_files(){ :; }; }
# q-gate-diag (2026-12-01): bounded ts-regression repair attempt (OVN_TS_REPAIR=off|shadow|on, default OFF). Lib absent = mode off, nothing changes.
# shellcheck source=scripts/lib_aider_ignore.sh
source "$SCRIPT_DIR/scripts/lib_aider_ignore.sh" 2>/dev/null || true
# shellcheck source=scripts/lib_ts_repair.sh
source "$SCRIPT_DIR/scripts/lib_ts_repair.sh" 2>/dev/null || { ovn_ts_repair_mode(){ echo off; }; }
# shellcheck source=scripts/lib_build_break_park.sh
source "$SCRIPT_DIR/scripts/lib_build_break_park.sh" 2>/dev/null || ovn_bb_escalate(){ return 0; }
# shellcheck source=scripts/lib_run_integrity.sh
# 2026-10-03 (integrity track A5/A6): NO-NEW-RED baseline subtraction, landed-commit reachability, per-repo cycle-active marker. Missing lib => OLD behaviour
# (no subtraction, reachability assumed, no marker).
source "$SCRIPT_DIR/scripts/lib_run_integrity.sh" 2>/dev/null || { ovn_ri_subtract(){ OVN_RI_STATUS=lib-missing; OVN_RI_NEW=""; OVN_RI_BASE_FILE=""; OVN_RI_BASE_N=0; return 1; }; ovn_ri_commit_reachable(){ return 0; }; ovn_ri_cycle_mark(){ :; }; ovn_ri_cycle_unmark(){ :; }; ovn_ri_revert_repeat(){ printf 1; }; ovn_ri_revert_reset(){ :; }; }
# shellcheck source=scripts/lib_auto_credit.sh
# 2026-10-02 (harness-X X1): auto-credit needs exact path + passing VERIFY + clean tree; without the lib NOTHING is credited (fail closed).
source "$SCRIPT_DIR/scripts/lib_auto_credit.sh" 2>/dev/null || { ovn_auto_credit(){ OVN_AC_CREDITED=0; OVN_AC_NEWHEAD="$(git rev-parse HEAD)"; echo "--- auto-credit: lib_auto_credit.sh missing - nothing credited ---" >> "${4:-/dev/null}"; return 0; }; ovn_tree_matches_sha(){ return 0; }; }
# 2026-11-10 (Z8b-B): the Z3 landing gates' shell glue, for the non-staged commit audit (z3_commit_audit; shadow only, fail-open)
source "$SCRIPT_DIR/scripts/lib_landing_gates.sh" 2>/dev/null || true

# 2026-10-18 (package D4, outcome accounting): commit shas on every outcome row + the bounded verify-timeout hold (scripts/lib_outcome_acct.sh). Missing lib => no shas, no hold (old behaviour).
# shellcheck source=scripts/lib_outcome_acct.sh
source "$SCRIPT_DIR/scripts/lib_outcome_acct.sh" 2>/dev/null || true
declare -F ovn_oa_commits >/dev/null 2>&1 || ovn_oa_commits(){ printf '[]'; }
declare -F ovn_oa_head >/dev/null 2>&1 || ovn_oa_head(){ return 0; }
declare -F ovn_vt_decide >/dev/null 2>&1 || ovn_vt_decide(){ OVN_VT_VERDICT=off; OVN_VT_COUNT=0; OVN_VT_BASE=""; OVN_VT_MSG=""; return 0; }
declare -F ovn_vt_reset >/dev/null 2>&1 || ovn_vt_reset(){ return 0; }
declare -F ovn_vt_revert_held >/dev/null 2>&1 || ovn_vt_revert_held(){ return 1; }
# 2026-10-21 (package P4): stage-unverified fail tag (OVN_STAGE_FAILTAG, default ON since 2026-11-01 (K4)), head_before sidecar (the in-log marker was truncated by the scout's `> "$task_log"`),
# NO-NEW-RED re-run-once (OVN_NNR_RERUN=off|shadow|on, default off) + its revert label. Missing lib => the old behaviour for each.
# shellcheck source=scripts/lib_p4_outcomes.sh
source "$SCRIPT_DIR/scripts/lib_p4_outcomes.sh" 2>/dev/null || true
source "$SCRIPT_DIR/scripts/lib_tools_runner.sh" 2>/dev/null || true   # 2026-11-15 (q-weekend-fixes): pipeline-owned pytest (ovn_tools_pytest_py) for repos with no .venv/bin/pytest
declare -F ovn_tools_pytest_py >/dev/null 2>&1 || ovn_tools_pytest_py(){ return 0; }
declare -F ovn_tools_pytest_run >/dev/null 2>&1 || ovn_tools_pytest_run(){ return 1; }   # 2026-11-15: lib_tools_runner.sh missing => no tools runner (old fail-closed behaviour)
declare -F ovn_stage_fail_tag >/dev/null 2>&1 || ovn_stage_fail_tag(){ return 0; }
declare -F ovn_stage_status_cause >/dev/null 2>&1 || ovn_stage_status_cause(){ printf '%s' "${2:-}"; }
declare -F ovn_redgreen_suspect_policy >/dev/null 2>&1 || ovn_redgreen_suspect_policy(){ return 1; }
declare -F ovn_hb_write >/dev/null 2>&1 || ovn_hb_write(){ return 0; }
declare -F ovn_hb_read >/dev/null 2>&1 || ovn_hb_read(){ [ -f "${1:-}" ] && grep -a -m1 -oE '^--- ovn-head-before: [0-9a-f]{7,40} ---' "$1" 2>/dev/null | grep -oE '[0-9a-f]{7,40}' | head -1; return 0; }
declare -F ovn_nnr_apply >/dev/null 2>&1 || ovn_nnr_apply(){ return 1; }
declare -F ovn_nnr_redkind >/dev/null 2>&1 || ovn_nnr_redkind(){ if [ -n "${2:-}" ]; then printf 'a source change broke a previously-green test'; else printf 'the model added failing tests'; fi; }

# Per-item outcome log (2026-09-06): one JSONL line per finished item so no-op / flail /
# land / oversized rates are actually measurable (feeds the dashboard + any A/B). Never fatal.
record_outcome(){  # $1=id $2=repo $3=status $4=prompt $5=type $6=attempt $7=task_log $8=duration_s $9=repo_dir $10=bestn_stop $11=head_before $12=head_after (11/12 optional, D4)
  local tier cat cls sev st attempt tl src dur repo_dir item_hash feat_tag bn_stop _item_line_hash
  attempt="${6:-1}"; tl="${7:-}"; dur="${8:-0}"; repo_dir="${9:-}"; feat_tag=""; bn_stop="$(printf '%s' "${10:-}" | tr -cd 'a-z0-9_-')"
  case "$attempt" in ''|*[!0-9]*) attempt=1;; esac
  # Per-item identity (2026-09-23): outcomes.jsonl's `id` field is always the generic
  # "ongoing-<repo>" task id, never the specific backlog item — so a T1/T2 item that
  # gets retried across several cycles before landing (confirmed live: billwatch's
  # test_priority_api_router.py failed 4x across a day before landing at a137531)
  # shows up as 4 separate "failures" in a naive per-ATTEMPT land-rate, even though
  # it succeeded 100% of the time per-ITEM. Root-caused chasing a "T1/T2 land worse
  # than T3" report that turned out to be partly this metric artifact. Hash the SAME
  # top-unchecked-item text ovn_item_guard.sh already keys its fail/no-op streaks on
  # (same file, same selector, same [feat:...]-tag priority) so repeat attempts of one
  # item collapse to one hash — reusing proven logic instead of inventing a second one.
  # Read-only; must run BEFORE anything mutates OVERNIGHT_PROGRESS.md this cycle (it
  # does, ovn_item_guard.sh's own call happens after this one) so both see the same
  # "top" line. Empty for ongoing-lane background work with no backing queue item —
  # that's already the correctly-labeled tier=? "Ongoing-lane" bucket, not a gap here.
  #
  # 2026-09-28 FIX: "the SAME top-unchecked-item text ovn_item_guard.sh already keys its
  # streaks on" was true of the SELECTOR, but the selector itself was wrong — a fresh
  # top-of-file grep is only a proxy for "the item this cycle worked on", and the two can
  # genuinely diverge. Confirmed live on test-automation-agent: an item failed 8 times
  # across 2 hours while state/item_fails/ongoing-<repo>.count stayed at 1 the whole time,
  # because this hash (and ovn_item_guard.sh's own, independently) kept tracking whatever
  # unrelated item happened to be topmost that cycle. Both now go through
  # ovn_resolve_top_item() (scripts/lib_item_select.sh) — same underlying scout-file-match
  # logic, same fallback to the old top-of-file behavior when there's no usable scout
  # signal — so this metric and ovn_item_guard.sh's cap-tracking stay in agreement AND
  # actually reflect the item that got worked on.
  item_hash=""; _line_hash=""; _item_line_hash=""
  if [ -n "$repo_dir" ] && [ -f "$repo_dir/OVERNIGHT_PROGRESS.md" ]; then
    local _top _text _featkey
    # 2026-10-10 (harness R10, BX-08 / IPTV-5): bill the item the cycle WORKED (the line it ticked, else the scout-named item) and bill NOBODY when that cannot be resolved - the old
    # fallback to the top open line put 41 xlite doc-comment landings on one roster item. OVN_OUTCOME_ATTRIB=legacy restores the top-line fallback.
    if [ "${OVN_OUTCOME_ATTRIB:-strict}" != legacy ] && command -v ovn_resolve_worked_item >/dev/null 2>&1 && command -v ovn_resolve_top_item >/dev/null 2>&1; then
      _top="$(ovn_resolve_worked_item "$repo_dir" "$tl")"
    elif command -v ovn_resolve_top_item >/dev/null 2>&1; then
      _top="$(ovn_resolve_top_item "$repo_dir" "$tl")"
    else
      _top="$(grep -nE '^- \[ \]' "$repo_dir/OVERNIGHT_PROGRESS.md" 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | head -1)"
    fi
    # 2026-10-09 (item 8): a staged cycle ran the item the STAGE RUNNER picked, recorded in the task log as stage-item-hash/-line; bill that one, not the top line
    local _stage_hash=""
    if [ "${OVN_STAGE_BILLING:-on}" != off ] && [ -n "$tl" ] && [ -f "$tl" ]; then
      case "$(printf '%s' "$3" | tr 'A-Z' 'a-z')" in
        *"stage(higher-tier)"*)
          _stage_hash="$(grep -aoE 'stage-item-hash [0-9a-f]{32}' "$tl" 2>/dev/null | tail -1 | awk '{print $2}')"
          if [ -n "$_stage_hash" ]; then _top="0:$(grep -a '^stage-item-line ' "$tl" 2>/dev/null | tail -1 | sed 's/^stage-item-line //')"; fi ;;
      esac
    fi
    if [ -n "$_top" ]; then
      _text="${_top#*:}"
      _featkey="$(printf '%s' "$_text" | grep -oE '\[feat:[^]]+\]' | head -1)"
      # 2026-09-29 (Phase 6b straggler fix): this used to md5 the RAW feat tag (date stamp
      # included) or the raw line (leading "- [ ] " checkbox included) INLINE, while
      # ovn_item_guard.sh and the lastfail lookup below both go through the shared
      # ovn_item_hash() (scripts/lib_item_select.sh), which strips the date stamp and the
      # checkbox first. So the item_hash recorded in outcomes.jsonl could NEVER equal the
      # key of the same item's state/item_fails/ files — confirmed against real data for
      # iptv_apps' concurrent-stream-limit-enforcement feature (recorded 8f632a43..., the
      # guard's key 4d313914...). It is why "the recorded hash has no matching state file"
      # showed up as an unexplained anomaly in this morning's iptv_apps investigation.
      # Same function now, so all three agree. (Recorded hashes change once at deploy for
      # feat-tagged/checkbox lines; nothing joins across that boundary.) The inline md5 is
      # kept only as the fallback for a session where the lib somehow failed to source.
      if command -v ovn_item_hash >/dev/null 2>&1; then
        item_hash="$(ovn_item_hash "$_text")"
      elif [ -n "$_featkey" ]; then
        item_hash="$(printf '%s' "$_featkey" | md5sum 2>/dev/null | cut -d' ' -f1)"
      else
        item_hash="$(printf '%s' "$_text" | md5sum 2>/dev/null | cut -d' ' -f1)"
      fi
      # P8 (2026-10-26): item_hash is FEATURE-level ([feat:] tag), so sibling items of one feature share it; item_line_hash (the whole line) tells them apart (digest repeat counters). Observability only.
      command -v ovn_item_line_hash >/dev/null 2>&1 && _item_line_hash="$(ovn_item_line_hash "$_text")"
      _line_hash="$item_hash"   # the line-derived hash: what the stage-order journal rows carry (ovn_item_hash of the dependent line); the stage-billing override below must not leak into that join
      [ -n "$_stage_hash" ] && item_hash="$_stage_hash"
      if [ -n "$_featkey" ]; then
        # Research-batch scorecard (2026-09-23): keep the RAW [feat:...] tag too, not
        # just its hash - a batch scorecard grouping by an opaque md5 is useless to a
        # human/Claude skimming it, and the tag already carries repo+date+slug (e.g.
        # [feat:billwatch-20260922-finish-export-webhook-dead-code]), which is exactly
        # the "which research batch was this" identity ovn_batch_scorecard.py groups by.
        feat_tag="$(printf '%s' "$_featkey" | tr -d '[]' | sed 's/^feat://')"
      fi
    fi
  fi
  # tier + category from the ITEM the model actually saw (task_log has the item text +
  # the file paths it touched), falling back to the task prompt. 2026-09-10: was head -c 6000 -
  # a long AUTO-SKIP-after-N-cycles prefix (often 80-100+ chars) plus normal aider preamble
  # (repo-map, tool-loading, the scout PLAN/VERDICT text) routinely pushed the real [T#] tag
  # past that cutoff before it was ever seen (confirmed live: a real [T1] tag sitting at byte
  # 10116 of a 20604-byte log, past the 6000-byte window). This was the largest remaining
  # source of tier=? in outcome stats after the self-generation-tagging fix - not a missing-tag
  # problem but a truncated-read one. 40000 comfortably covers this class of log with headroom
  # while still bounding a pathological giant pytest-failure dump.
  src="$( { head -c 40000 "$tl" 2>/dev/null; printf ' %s' "${4:-}"; } | tr 'A-Z' 'a-z' )"
  # Tier source priority (2026-09-24): try the LIVE backlog line ($_text, already read
  # above for item_hash) FIRST, before scraping the task_log/prompt. Found live: 56 of
  # 384 24h outcomes were real LANDED pushes recorded as tier=? - all traced to items
  # that got retagged (e.g. "T1->T3, routes to staged pipeline") or ran through the
  # staged/higher-tier sub-flow, where the completion log/prompt text describes the
  # DECOMPOSED sub-step rather than repeating the original "[T#]" bracket, so the old
  # task_log-only scrape found nothing even though the item's CURRENT tag was known and
  # correct in OVERNIGHT_PROGRESS.md the whole time. $_text is read fresh from that file
  # every call, so it reflects retags/staging correctly regardless of path taken.
  tier="$(printf '%s' "${_text:-}" | tr 'A-Z' 'a-z' | grep -oE '\[t[1-5]\]|·t[1-5]·' | head -1 | grep -oE '[1-5]' | head -1)"
  if [ -z "$tier" ]; then
    tier="$(printf '%s' "$src" | grep -oE '\[t[1-5]\]|·t[1-5]·' | head -1 | grep -oE '[1-5]' | head -1)"   # explicit tier TAG only (was: any loose t<digit> -> wrong tiers)
  fi
  # 2026-10-10 (IPTV-5): the category comes from the WORKED item's text (its own `(cat:..)` tag and file names), else from the files the scout named, and only then from the whole log
  # (the old source: a pure-python cycle was recorded as 'vue' because the repo map in its log listed .vue files). OVN_OUTCOME_ATTRIB=legacy = the whole log only.
  local _catsrc="$src" _scf
  if [ "${OVN_OUTCOME_ATTRIB:-strict}" != legacy ]; then
    if [ -n "${_text:-}" ]; then
      _catsrc="$(printf '%s' "$_text" | tr 'A-Z' 'a-z')"
    elif [ -n "$tl" ] && [ -f "$tl" ]; then
      _scf="$( { grep -a -A4 -hiE "VERDICT:[[:space:]]*(PROCEED|NEEDS-DECISION)" "$tl" 2>/dev/null; grep -a -hiE "FILES:" "$tl" 2>/dev/null; } | grep -aoE "[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}" | grep -avE "\.md$" | sort -u | tr 'A-Z' 'a-z' | tr '\n' ' ')"
      [ -n "$_scf" ] && _catsrc="$_scf"
    fi
  fi
  case "$_catsrc" in
    *.gd*|*godot*|*gut*)                         cat=godot;;
    *.vue*)                                      cat=vue;;
    *.tsx*|*tsconfig*|*vue-tsc*|*.ts:*|*.ts\ *)  cat=typescript;;
    *router*|*endpoint*|*/api/*|*apirouter*)     cat=endpoint;;
    *schema*|*pydantic*|*validator*)             cat=schema;;
    *refactor*|*multi-file*|*multiple\ files*)    cat=refactor;;
    *docstring*|*readme*|*changelog*|*docs*)     cat=docs;;
    *test_*|*vitest*|*pytest*|*.test.*|*_test.*) cat=test;;
    *.py*)                                       cat=python;;
    *)                                           cat=other;;
  esac
  # class + severity: severity is the "is this actually a problem?" axis.
  #   good=landed  bad=real flail (broke build / faced doable work, produced nothing)
  #   neutral=not-a-model-failure but worth pruning (blocked/ambiguous item, transient error)
  #   expected=normal + not a problem (skipped an exhausted/empty backlog)
  #   fixable=self-inflicted + trimmable (item too big for the context window)
  local sl; sl="$(printf '%s' "$3" | tr 'A-Z' 'a-z')"
  case "$sl" in
    reverted*)                     cls=reverted;  sev=bad;;
    *oversized*)                   cls=oversized; sev=fixable;;
    # 2026-09-28 FIX: *already-done* (a read-only scout verdicting the item as
    # "already satisfied in code", zero implement attempts - same shape as
    # blocked/needs-decision below) used to fall through to the generic
    # `no-op*|noop*` catch-all and get sev=bad, wrongly counting a benign,
    # near-zero-cost non-event as a real failure in every severity-based pass
    # rate (see scripts/ovn_tier_stats.py). Must be checked before the generic
    # no-op* pattern below, same as blocked/needs-decision are.
    # 2026-10-02: no-op(scout-unworkable[-unparked]) = the scout-file guard refused to run aider on a plan that needs a banned/oversize file (the cycle
    # costs one scout call and the item is parked) - a benign, deterministic non-event like blocked/needs-decision, NOT a model failure.
    # 2026-10-04 (h13): no-op(ungrounded-plan) = scout PROCEED naming no file (items whose path is '.'/'tests'); a ~25s deterministic non-event, not a
    # model flail - scoring it bad dragged xlite's rate (20 of 56 non-successful rows). ovn_item_guard.sh parks the feature group after N hits.
    *blocked*|*needs-decision*|*needs_decision*|*already-done*|*scout-unworkable*|*ungrounded-plan*) cls=noop; sev=neutral;;
    no-op*|noop*)                  cls=noop;      sev=bad;;
    skip*exhausted*|skip*none*|skip*empty*) cls=skipped; sev=expected;;
    skip*)                         cls=skipped;   sev=neutral;;
    # 2026-10-18 (D4): a verify that timed out with zero failing ids is HELD unpushed (OVN_VERIFY_TIMEOUT_HOLD=enforce): not an error, not a failure, and the commit may land later
    # (scripts/ovn_outcome_acct.py reconcile attributes that landing). Must sit before error*|fail*.
    *verify-timeout-held*)         cls=held;      sev=neutral;;
    error*|fail*)                  cls=error;     sev=neutral;;
    held*)                         cls=held;      sev=neutral;;
    # 2026-09-09 FIX: this used to be a bare `*) cls=landed` catch-all, so ANY status string
    # that didn't match a known failure pattern silently counted as a land - this is exactly
    # how the inline higher-tier sub-flow's unconditional "stage(higher-tier)" echo inflated
    # the T3+ land rate to ~95% when the real rate (per stage_runs/*.jsonl) was ~15-20%. Only
    # classify as landed on an explicit positive signal; anything else is "unknown" so a future
    # unrecognized status is visible in the dashboard instead of silently counted as a success.
    *pushed*|*landed*|*tests:pass*|*done*|trained) cls=landed; sev=good;;
    *)                              cls=unknown;   sev=neutral;;
  esac
  # 2026-09-20 FIX: $3 (the raw STATUS string) can itself contain an embedded literal
  # newline - e.g. a merge/conflict message gets prepended ahead of the real status,
  # "OVERNIGHT_PROGRESS.md: needs merge\nno-op(reverted-red)" with a REAL newline, not
  # an escaped one. Stripping quotes (tr -d '"') was not enough: printf's "%s" below
  # writes that raw newline straight into the middle of a JSON string literal, which
  # both produces invalid JSON for that one record AND splits it across two physical
  # lines in outcomes.jsonl, corrupting whichever line happens to follow too if IT
  # doesn't start a fresh record (confirmed live: state/outcomes.jsonl line ~4128).
  # Flatten any newlines/carriage-returns/tabs to spaces before they ever reach printf.
  st="$(printf '%s' "$3" | tr -d '"' | tr '\n\r\t' '   ' | cut -c1-80)"
  # fail-cause tag (2026-09-07): stop lumping everything as "flailing" — classify WHY, so the higher-tier
  # pain points are visible + addressable. Only bother when it's not a clean land.
  local fail_reason=""
  if [ "$cls" != "landed" ] && [ -n "$tl" ] && [ -x "$SCRIPT_DIR/ovn_classify_fail.sh" ]; then
    fail_reason="$(ovn_hto 60 classify_fail "$SCRIPT_DIR/ovn_classify_fail.sh" "$tl" "$3" 2>/dev/null)"
    # 2026-10-21 (P4): the stage caller's own cause tag for a stage-unverified row (only written when OVN_STAGE_FAILTAG=on)
    if [ "${OVN_STAGE_FAILTAG-on}" = on ] && [ -s "$tl.stagefr" ]; then
      case "$3" in *"no-op(stage-unverified)"*) _sfr="$(head -1 "$tl.stagefr" 2>/dev/null | tr -cd 'a-z0-9-')"; [ -n "$_sfr" ] && fail_reason="$_sfr";; esac
    fi
  fi
  # 2026-10-09 (harness-credit-integrity item 4): a green push whose item the auto-credit REFUSED to tick is not a landing - class landed-uncredited (neutral,
  # excluded from landed counts and the pass rate; readers show "N uncredited pushes"). Kill switch OVN_LANDED_UNCREDITED=off. See lib_auto_credit.sh.
  # 2026-10-11 (r11 acct, iptv F7): a push whose commits changed ONLY the progress/done files (the runner tags it '[credit-only]', see ovn_cycle_credit_only) is bookkeeping,
  # not a landing: class credit-only, severity neutral (benign: outside the pass rate, like an ALREADY-DONE verdict). Wins over landed-uncredited (no code at all). OVN_CREDIT_ONLY=off = old.
  if [ "$cls" = landed ] && [ "${OVN_CREDIT_ONLY:-on}" != off ]; then case "$3" in *"[credit-only]"*) cls="credit-only"; sev=neutral;; esac; fi
  if [ "$cls" = landed ] && declare -F ovn_landed_uncredited >/dev/null 2>&1 && ovn_landed_uncredited "$tl" "$3"; then cls="landed-uncredited"; sev=neutral; fi
  # 2026-10-09 (harness-credit-integrity item 11b): an idle lane reports an exhausted-skip every pass; write at most ONE such row per repo per hour (the first skip after
  # any non-skip row is written). A suppressed row returns before the token scan / jq. OVN_SKIP_ROW_DEDUPE=off writes every row.
  if declare -F ovn_skip_row_should_write >/dev/null 2>&1; then
    case "$sl" in
      skip*exhausted*) ovn_skip_row_should_write "${2:-none}" "$STATE_DIR" || return 0 ;;
      skip*) : ;;
      *) ovn_skip_row_reset "${2:-none}" "$STATE_DIR" ;;
    esac
  fi
  # 2026-09-09: token spend, so the digest can report real cost by tier (not just pass/fail).
  # Same "Tokens: Xk sent, Y received" parse ovn_stage_runner.sh already uses per-step, applied
  # here to the WHOLE task_log (a cycle can hold multiple aider calls: scout+implement, best-of-N
  # retries, or a staged item's several sub-steps) so this is the item's TOTAL spend this cycle.
  local toks_sent=0 toks_recv=0
  if [ -n "$tl" ] && [ -f "$tl" ]; then
    toks_sent="$(grep -oiE '[0-9.]+k? +sent' "$tl" 2>/dev/null | grep -oiE '^[0-9.]+k?' | awk '/[kK]/{gsub(/[kK]/,"");s+=$1*1000;next}{s+=$1}END{print int(s)}')"; toks_sent="${toks_sent:-0}"
    toks_recv="$(grep -oiE '[0-9.]+k? +received' "$tl" 2>/dev/null | grep -oiE '^[0-9.]+k?' | awk '/[kK]/{gsub(/[kK]/,"");s+=$1*1000;next}{s+=$1}END{print int(s)}')"; toks_recv="${toks_recv:-0}"
  fi
  # Defensive strip (same reasoning as $st above): feat_tag comes from a backlog line
  # a research/decompose pass wrote, not a fixed constant - flatten anything that
  # could break the JSON line before it ever reaches printf.
  feat_tag="$(printf '%s' "${feat_tag:-}" | tr -d '"' | tr '\n\r\t' '   ')"
  # 2026-10-03 (integrity A12): every field goes through jq (--arg escapes quotes/backslashes/control bytes; numbers are digit-validated first), so a status
  # or fail_reason can never produce an invalid JSON row (one live row was malformed). jq missing/failing => the old printf (same key order).
  local _n_attempt _n_sent _n_recv _n_dur _row _so_to=""
  # 2026-10-18 (D4): commit accounting. head_after = the repo HEAD at record time, head_before = HEAD when the cycle's implement step started (passed by the caller from the
  # task log's ovn-head-before marker); commits = what the cycle added on top of it (empty for a revert/no-op). Additive fields: every legacy reader ignores them.
  local _hb _ha _commits
  _hb="$(printf '%s' "${11:-}" | tr -cd '0-9a-fA-F')"; _ha="$(printf '%s' "${12:-}" | tr -cd '0-9a-fA-F')"
  [ -n "$_ha" ] || _ha="$(ovn_oa_head "$repo_dir" 2>/dev/null)"
  # since = the cycle's start (now - duration): when the clone was rebased/merged mid-cycle head_before is no longer an ancestor and ovn_oa_commits keeps only own-authored-in-window, non-merge commits
  _commits="$(ovn_oa_commits "$repo_dir" "$_hb" "$_ha" "$(case "${dur:-0}" in ''|*[!0-9]*) ;; *) echo $(( $(date +%s) - dur - 5 ));; esac)" 2>/dev/null)"; [ -n "$_commits" ] || _commits='[]'
  case "${attempt:-1}" in ''|*[!0-9]*) _n_attempt=1;; *) _n_attempt="${attempt:-1}";; esac
  case "${toks_sent:-0}" in ''|*[!0-9]*) _n_sent=0;; *) _n_sent="$toks_sent";; esac
  case "${toks_recv:-0}" in ''|*[!0-9]*) _n_recv=0;; *) _n_recv="$toks_recv";; esac
  case "${dur:-0}" in ''|*[!0-9]*) _n_dur=0;; *) _n_dur="$dur";; esac
  _row="$(jq -nc --arg ts "$(date -u +%FT%TZ)" --arg repo "${2:-}" --arg id "${1:-}" --arg type "${5:-}" --arg tier "${tier:-?}" --arg category "$cat" --arg class "$cls" --arg severity "$sev" \
      --argjson attempt "$_n_attempt" --arg bestn_stop "${bn_stop:-}" --arg fail_reason "${fail_reason:-}" --arg status "$st" \
      --argjson tokens_sent "$_n_sent" --argjson tokens_recv "$_n_recv" --argjson duration_s "$_n_dur" --arg item_hash "${item_hash:-}" --arg feat_tag "${feat_tag:-}" --arg item_line_hash "${_item_line_hash:-}" \
      --argjson commits "$_commits" --arg head_before "$_hb" --arg head_after "$_ha" \
      '{ts:$ts,repo:$repo,id:$id,type:$type,tier:$tier,category:$category,class:$class,severity:$severity,attempt:$attempt,attempts:$attempt,bestn_stop:$bestn_stop,fail_reason:$fail_reason,status:$status,tokens_sent:$tokens_sent,tokens_recv:$tokens_recv,duration_s:$duration_s,item_hash:$item_hash,feat_tag:$feat_tag,commits:$commits,head_before:$head_before,head_after:$head_after} + (if $item_line_hash != "" then {item_line_hash:$item_line_hash} else {} end)' 2>/dev/null)"
  # 2026-10-21 (P5, shadow evidence): join this outcome to the stage-order decisions journaled for the same item (state/stage_order_outcomes.jsonl) so the gate's precision is computable.
  # Evidence only (never changes a decision), fail-open, and a no-op unless the item matched a journaled decision.
  command -v timeout >/dev/null 2>&1 && _so_to="timeout 10"
  if { [ -s "$STATE_DIR/stage_order_shadow.log" ] || [ -s "$STATE_DIR/stage_order_shadow.log.1" ]; } && [ -n "${_line_hash:-${item_hash:-}}" ] && [ -f "$SCRIPT_DIR/scripts/ovn_stage_order.py" ]; then
    ${_so_to:-} python3 "$SCRIPT_DIR/scripts/ovn_stage_order.py" outcome --log "$STATE_DIR/stage_order_shadow.log" --out "$STATE_DIR/stage_order_outcomes.jsonl" --repo "${2:-}" --item-hash "${_line_hash:-$item_hash}" \
      --item-text "${_text:-}" --class "$cls" --fail-reason "${fail_reason:-}" --duration-s "$_n_dur" >/dev/null 2>&1 || true
  fi
  if [ -n "$_row" ]; then
    printf '%s\n' "$_row" >> "$STATE_DIR/outcomes.jsonl" 2>/dev/null || true
    return 0
  fi
  printf '{"ts":"%s","repo":"%s","id":"%s","type":"%s","tier":"%s","category":"%s","class":"%s","severity":"%s","attempt":%s,"attempts":%s,"bestn_stop":"%s","fail_reason":"%s","status":"%s","tokens_sent":%s,"tokens_recv":%s,"duration_s":%s,"item_hash":"%s","feat_tag":"%s",%s"commits":%s,"head_before":"%s","head_after":"%s"}\n' "$(date -u +%FT%TZ)" "${2:-}" "${1:-}" "${5:-}" "${tier:-?}" "$cat" "$cls" "$sev" "${attempt:-1}" "${attempt:-1}" "${bn_stop:-}" "${fail_reason:-}" "$st" "${toks_sent:-0}" "${toks_recv:-0}" "${dur:-0}" "${item_hash:-}" "${feat_tag:-}" "${_item_line_hash:+\"item_line_hash\":\"$_item_line_hash\",}" "$_commits" "$_hb" "$_ha" >> "$STATE_DIR/outcomes.jsonl" 2>/dev/null || true
}
FAIL_DIR="$STATE_DIR/failures"
NOOP_DIR="$STATE_DIR/noops"
LOG_DIR="$SCRIPT_DIR/logs"
REPORT_DIR="$SCRIPT_DIR/reports"
mkdir -p "$STATE_DIR" "$FAIL_DIR" "$NOOP_DIR" "$LOG_DIR" "$REPORT_DIR"

PAUSE_FLAG="$STATE_DIR/PAUSED"
ALERTS_FILE="$STATE_DIR/alerts.log"
MAX_CONSECUTIVE_FAILURES=8   # raised from 3 (2026-08-30): only genuine reverts count now, and we tolerate a longer streak during heavy self-gen/refill
# Human-hold auto-expiry (2026-08-25 Tier-2 hardening): a `queue.sh hold <repo>`
# lets a human safely edit a repo's working tree without racing the ~20s loop
# (the runner skips a held repo instead of resetting its tree). Auto-expire a
# forgotten hold so it can't silently freeze a repo for days — the exact
# silent-outage class this batch is closing.
HOLD_MAX_HOURS=6
# No-op streak alert (2026-08-25 Tier-2 hardening): a no-op never trips the
# failure valve (by design — "nothing to do" isn't a failure), so a task that
# silently stops making progress reads as healthy. Alert once when a task
# no-ops this many cycles in a row so "silence == healthy" can't hide a stuck
# backlog. Not a disable — a genuinely-exhausted backlog also no-ops.
NOOP_STREAK_ALERT=30

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

# Structured alert sink (2026-08-25 Tier-2 hardening). The runner can't push to
# the phone itself (that's Claude-side), so it appends here; `queue.sh status`
# surfaces recent alerts, and the scheduled Claude supervisor escalates real
# ones to a push. Keep messages one-line.
emit_alert() {
  local sev="$1" id="$2" msg="$3"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] ${sev} | ${id} | ${msg}" >> "$ALERTS_FILE"
  # 2026-09-07: >&2, not stdout. run_aider_fix_task is called as
  # STATUS="$(run_aider_fix_task ...)" at every call site - this function's
  # entire stdout becomes the outcome status string that record_outcome's
  # classifier pattern-matches against (reverted*/no-op*/etc, anchored at the
  # START of the string). emit_alert is called from inside that function at
  # 7 sites (build-gate revert, ts-ratchet revert, red-green-suspect,
  # no-op-streak, auto-disable, divergence-heal...) immediately before the
  # real `echo "<status>"` return - when this line went to stdout, it was
  # captured FIRST, so STATUS became "[timestamp] ALERT(...): ...\n<real
  # status>" instead of just "<real status>". The classifier's anchored
  # patterns never matched, so every one of these real problems silently
  # fell through to the wildcard case (cls=landed, sev=good) in outcomes.jsonl
  # - undermining the exact "landed vs reverted" signal that log is for.
  # stderr is fine here: no call site does `2>&1`, and both stdout+stderr
  # land in the same place either way (systemd journal, no custom
  # StandardOutput/StandardError in the unit file).
  log "ALERT(${sev}) ${id}: ${msg}" >&2
}

# BUILD-GATE evidence (2026-10-10, harness R10, BX-07): the log lines that say the code STRUCTURALLY broke = _BUILD_BREAK_POS_RE lines minus _BUILD_BREAK_NEG_RE lines. Both regexes are
# set by run_aider_fix_task right before the gate. The old check grepped the CUMULATIVE task log, which also holds earlier verify runs and the fix-up's own chat, so a stale/quoted
# Godot error line from an earlier run sent a cycle with real failing tests to BUILD-GATE. Now the Godot-engine tokens (_BUILD_BREAK_GODOT_RE: SCRIPT ERROR / Parse Error /
# ERROR: Failed to load) only count when they appear in the CURRENT verify run (bytes after $2 = the runner's _ovn_voff); every other token (python/ts/gradle) is judged over the whole
# log exactly as before. $2 empty/0 (or OVN_BUILDBREAK_SCOPE=off) = the whole log = the old behaviour for every token.
ovn_buildbreak_hits() {
  local log="${1:-}" voff="${2:-0}" gre="${_BUILD_BREAK_GODOT_RE:-SCRIPT ERROR|Parse Error|ERROR: Failed to load}"
  [ -f "$log" ] || return 0
  case "$voff" in ''|*[!0-9]*) voff=0;; esac
  [ "${OVN_BUILDBREAK_SCOPE:-on}" = off ] && voff=0
  {
    grep -aE "$_BUILD_BREAK_POS_RE" "$log" | grep -avE "$gre"
    if [ "$voff" -gt 0 ]; then tail -c +"$((voff + 1))" "$log"; else cat "$log"; fi | grep -aE "$_BUILD_BREAK_POS_RE" | grep -aE "$gre"
  } 2>/dev/null | grep -avE "$_BUILD_BREAK_NEG_RE"
  return 0
}

# NET-ZERO cycle (2026-10-10, harness R10, IPTV-3): 0 when the cycle's commits touched code files but the NET code diff BEFORE..AFTER is empty and the progress files are unchanged too.
# iptv_apps 04:13-04:39 CDT: four cycles removed `import os` (supply item unused-import), saw F821 undefined name, and re-added it - net diff zero, 8 noise commits, each cycle counted
# `landed pushed(tests:pass)`. A pure bookkeeping/credit cycle (OVERNIGHT_PROGRESS.md / OVERNIGHT_DONE.md changed) and an all-empty-commit chain are NOT net-zero (they land as before).
ovn_cycle_net_zero() {
  local b="${1:-}" a="${2:-}"
  [ -n "$b" ] && [ -n "$a" ] && [ "$b" != "$a" ] || return 1
  git diff --quiet "$b" "$a" -- . ':(exclude)OVERNIGHT_PROGRESS.md' ':(exclude)OVERNIGHT_DONE.md' 2>/dev/null || return 1   # a real net change (rc 1) or a git error (rc 128): not net-zero
  git diff --quiet "$b" "$a" -- OVERNIGHT_PROGRESS.md OVERNIGHT_DONE.md 2>/dev/null || return 1                       # bookkeeping / credit commit: lands as before
  [ -n "$(git log --name-only --format= "$b..$a" -- . ':(exclude)OVERNIGHT_PROGRESS.md' ':(exclude)OVERNIGHT_DONE.md' 2>/dev/null)" ]   # some commit actually touched a code file (churn), not empty commits (captured, not piped into grep -q: SIGPIPE + pipefail)
}

# COMMENT-ONLY cycle (2026-10-17, xlite "Verify X exists and passes" items): 0 when the NET code diff BEFORE..AFTER (progress files excluded) is non-empty but consists ONLY of added/removed
# blank lines and comment lines, in files whose comment syntax is known (# for gd/py/sh/rb, // /* * for ts/js/kt/java/swift/c/go/rs/...), AND the item text (3rd arg) does not itself ask for
# comment/doc work. xlite 10-17 03:00-04:00 CDT: the 27B could not "verify" tests/test_roster_load_hardening.gd, so it appended `# Verified: File exists and contains required tests...` and a
# stray blank line (d720e965, b1607752): both recorded `landed pushed(tests:pass)` for zero behaviour change. Unknown file types, deletions, binary diffs and an unresolved item (empty text) are
# NOT comment-only: when in doubt the cycle lands as before. OVN_COMMENTONLY_GUARD=off disables, =shadow only logs.
ovn_cycle_comment_only() {
  local b="${1:-}" a="${2:-}" item="${3:-}"
  [ -n "$b" ] && [ -n "$a" ] && [ "$b" != "$a" ] || return 1
  [ -n "$item" ] || return 1
  case "$(printf '%s' "$item" | tr 'A-Z' 'a-z')" in
    *comment*|*docstring*|*documentation*|*"doc "*|*"docs"*|*"##"*|*annotat*|*explain*|*describe*|*license*|*"header"*|*typo*|*whitespace*|*"blank line"*|*indent*|*format*|*lint*) return 1 ;;
  esac
  git diff --quiet "$b" "$a" -- . ':(exclude)OVERNIGHT_PROGRESS.md' ':(exclude)OVERNIGHT_DONE.md' 2>/dev/null && return 1   # no net change at all (net-zero / empty) is not this guard's case
  git diff -U0 --no-color --no-ext-diff "$b" "$a" -- . ':(exclude)OVERNIGHT_PROGRESS.md' ':(exclude)OVERNIGHT_DONE.md' 2>/dev/null | awk '
    BEGIN { bad = 0; seen = 0; hdr = 0; style = "" }
    /^diff --git / { hdr = 1; style = ""; next }
    /^Binary files / { bad = 1; next }
    /^@@/ { hdr = 0; next }
    hdr && /^\+\+\+ / {
      if ($0 ~ /\/dev\/null/) { bad = 1; next }
      f = $0; sub(/^\+\+\+ (b\/)?/, "", f); ext = f; sub(/^.*\./, "", ext); ext = tolower(ext)
      if (ext ~ /^(gd|py|sh|bash|rb)$/) style = "hash"
      else if (ext ~ /^(ts|tsx|js|jsx|mjs|kt|kts|java|swift|c|cc|cpp|h|hpp|go|rs|dart|cs)$/) style = "slash"
      else { style = ""; bad = 1 }
      next
    }
    hdr && /^--- / { if ($0 ~ /\/dev\/null/) next; next }
    hdr { next }
    /^[+-]/ {
      seen = 1; line = substr($0, 2)
      if (line ~ /^[ \t\r]*$/) next
      if (style == "hash" && line ~ /^[ \t]*#/) next
      if (style == "slash" && line ~ /^[ \t]*(\/\/|\/\*|\*)/) next
      bad = 1
    }
    END { exit (bad || !seen) ? 1 : 0 }'
}

# CREDIT-ONLY cycle (2026-10-11, r11 acct, iptv F7): 0 when the NET diff BEFORE..AFTER is non-empty and touches nothing but OVERNIGHT_PROGRESS.md / OVERNIGHT_DONE.md. iptv_apps 10-11 01:29Z: two
# 'aider attempt verdict: no-edit-unfenced', then 'chore(queue): credit item(s) the implement pass found already satisfied in code' (progress file only) was pushed and recorded `landed
# pushed(tests:pass)` - a TRUE credit but zero code, inflating the landing count. The caller tags the status '[credit-only]'; record_outcome files it as class credit-only (neutral). Net-diff
# based (git diff --name-only), so a code churn that cancels out plus a credit is credit-only too. Empty net diff / same sha / git error => 1 (lands as before). OVN_CREDIT_ONLY=off => 1.
ovn_cycle_credit_only() {
  local b="${1:-}" a="${2:-}" files f
  [ "${OVN_CREDIT_ONLY:-on}" = off ] && return 1
  [ -n "$b" ] && [ -n "$a" ] && [ "$b" != "$a" ] || return 1
  files="$(git diff --name-only "$b" "$a" 2>/dev/null)" || return 1
  [ -n "$files" ] || return 1
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$f" in OVERNIGHT_PROGRESS.md|OVERNIGHT_DONE.md) ;; *) return 1 ;; esac
  done <<< "$files"
  return 0
}

# SUPPLY RE-CHECK (2026-10-10, harness R10, IPTV-3): ovn_supply_recheck <prog> <line-number> -> 0 when line N is a deterministic work-supply item (`supply:<kind>` tag) whose own
# VERIFY (red at supply time by construction) PASSES against the CURRENT tree, i.e. a later commit already satisfied it while it waited in the queue (iptv: `unused-import|device_auth.py`
# was red at 01:37, a staged step used `os` at 02:44, and the item was still worked 4 times from 04:13 on). The caller credits it as already-satisfied instead of spending a cycle.
# The verdict is shadow_check's (lib_verify_clause.sh: same denylist / timeouts / tool resolution as every credit); anything but a clean PASS (FAIL, TIMEOUT, UNRUNNABLE, no clause) = 1.
ovn_supply_recheck() {
  local prog="${1:-}" ln="${2:-}" line
  [ -f "$prog" ] && [ -n "$ln" ] || return 1
  line="$(sed -n "${ln}p" "$prog" 2>/dev/null)"
  case "$line" in *"supply:"*) ;; *) return 1;; esac
  declare -F shadow_check >/dev/null 2>&1 || return 1
  # shellcheck disable=SC2034  # PROG / SHADOW_LOG / _REPO_LABEL / VERIFY_TIMEOUT_* / _VC_MEMO* are read by shadow_check through bash dynamic scope
  local PROG="$prog" SHADOW_LOG="${OVN_VERIFY_SHADOW_LOG:-$SCRIPT_DIR/state/verify_gate_shadow.log}" _REPO_LABEL VERIFY_TIMEOUT_SECS="${OVN_SUPPLY_RECHECK_TIMEOUT:-120}" VERIFY_TIMEOUT_HEAVY_SECS="${OVN_SUPPLY_RECHECK_TIMEOUT:-120}" _VC_MEMO="" _VC_MEMO_ON=0
  _REPO_LABEL="$(basename "$PWD")"; mkdir -p "$(dirname "$SHADOW_LOG")" 2>/dev/null
  shadow_check "$ln"
  [ "${_LAST_VERIFY_RESULT:-}" = PASS ]
}

# Error classifier (2026-08-25). Distinguishes a TRANSIENT failure (a
# LiteLLM/network blip, rate limit, upstream 5xx — retries fine next cycle) from
# a real one, so a run of transient blips can't falsely trip the 3-strike safety
# valve on an otherwise-healthy task. A ContextWindowExceededError is NOT
# transient (the item is genuinely too big) so it always classifies as real.
# $1 = task log, $2 = the real-error status to fall back to.
error_status() {
  if ! grep -q "ContextWindowExceededError" "$1" 2>/dev/null \
     && grep -qE "RateLimitError|APIConnectionError|APITimeoutError|ServiceUnavailable|Connection (reset|aborted|refused|error)|reset by peer|Max retries exceeded|Read timed out|Temporary failure|50[234] (Bad Gateway|Service|Gateway)" "$1" 2>/dev/null; then
    echo "error-transient(API/network - see log)"
  else
    echo "$2"
  fi
}

# Concurrency lock. Found by live testing (2026-08-08): a slow manual
# `run-now` was still in progress when the next scheduled cron tick fired,
# producing two run_overnight.sh processes walking the same tasks.json
# concurrently - no corruption happened this time, but two processes racing
# git checkout/commit on the same repo checkout is a real risk, and both
# aider calls competing for the one inference container also just slows
# everything down further, making the next overlap more likely. Non-blocking:
# if another run is already in progress, skip this invocation entirely
# rather than queue up behind it - the next cron tick will pick up any
# skipped work anyway.
# 2026-09-20: migrated to the shared scripts/lib_lock.sh helper (Phase 1, day 4 - branch_hygiene.sh
# was day 1 in 9054f37, fleet_autofix.sh was day 2 in 193923b, ovn_stage_runner.sh was day 3 in
# bda7ef2; see those commits + lib_lock.sh's header for the full root-cause writeup). A wait of 0
# is byte-for-byte equivalent to the `flock -n 200` this replaces (immediate bail, no alert - this
# lock is held for a whole multi-repo cycle, often over an hour, so waiting here is never the right
# behavior for this caller). Sourced via $SCRIPT_DIR (not a bare relative path like the day 2/3
# callers) because this script is exec'd directly by overnight-queue.service with no
# WorkingDirectory set, so cwd is not guaranteed to be the repo root.
# 2026-10-14 restart storm: overnight-queue.service has Restart=always, so every clean exit while paused was restarted ~3 s later (NRestarts 6554 and
# climbing). With OVN_PAUSE_WAIT=1 (set by the unit, see the proposal in the commit) a paused start waits here and re-checks the pause flag, so the unit
# stays up and resumes by itself when the flag is removed. Without it (cron / manual runs) the old exit-0 behaviour is kept.
_PAUSE_WAITED=0
while [ -f "$PAUSE_FLAG" ] && [ "${OVN_PAUSE_WAIT:-0}" = "1" ]; do
  if [ "$_PAUSE_WAITED" = 0 ]; then
    log "Queue is paused (${PAUSE_FLAG} exists). Waiting for resume, re-checking every ${OVN_PAUSE_POLL_SEC:-60}s (OVN_PAUSE_WAIT=1)."
    _PAUSE_WAITED=1
  fi
  sleep "${OVN_PAUSE_POLL_SEC:-60}"
done
if [ "$_PAUSE_WAITED" = 1 ]; then log "Queue resumed (${PAUSE_FLAG} removed)."; fi
source "$SCRIPT_DIR/scripts/lib_lock.sh"
LOCK_FILE="$STATE_DIR/run.lock"
if ! acquire_lock "$LOCK_FILE" 200 0 run-overnight; then
  exit 0
fi

RUN_KEY="$(date +%Y%m%d-%H%M%S)"
LOG_RUN_DIR="$LOG_DIR/$RUN_KEY"
mkdir -p "$LOG_RUN_DIR"
REPORT_FILE="$REPORT_DIR/${RUN_KEY}.md"

if [ -f "$PAUSE_FLAG" ]; then
  log "Queue is paused (${PAUSE_FLAG} exists). Skipping this run entirely."
  exit 0
fi

write_abort_report() {
  {
    echo "# Overnight run report — ${RUN_KEY}"
    echo ""
    echo "**Aborted**: $1"
  } > "$REPORT_FILE"
}

# Quick local check only - no long wait loop needed since this script only
# runs on the box that IS the GPU server.
if ! curl -sf --max-time 10 "${LITELLM_BASE}/health/liveliness" >/dev/null 2>&1 \
    && ! curl -sf --max-time 10 "${LITELLM_BASE}/health" >/dev/null 2>&1; then
  log "LiteLLM (${LITELLM_BASE}) not responding. Aborting this run."
  write_abort_report "LiteLLM (${LITELLM_BASE}) was not reachable — check \`docker ps\` on this box."
  exit 1
fi

if ! command -v aider >/dev/null 2>&1; then
  log "aider not found on PATH. Aborting."
  write_abort_report "\`aider\` not found on PATH — check ~/aider-venv/bin/aider exists."
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  log "jq not found on PATH. Aborting."
  write_abort_report "\`jq\` not found on PATH."
  exit 1
fi

if ! curl -sf --max-time 10 -H "Authorization: Bearer ${LITELLM_MASTER_KEY}" "${LITELLM_BASE}/v1/models" \
    | grep -q "\"${MODEL_NAME}\""; then
  log "WARNING: model '${MODEL_NAME}' not found in ${LITELLM_BASE}/v1/models — continuing anyway."
fi

TASK_COUNT="$(jq 'length' "$TASKS_FILE")"
log "Loaded ${TASK_COUNT} task(s) from ${TASKS_FILE}"

{
  echo "# Overnight run report — ${RUN_KEY}"
  echo ""
  echo "Model: \`${MODEL_NAME}\` via ${LITELLM_BASE} (server-resident run)"
  echo ""
  echo "| Task | Type | Status | Branch/Version | Log |"
  echo "|---|---|---|---|---|"
} > "$REPORT_FILE"

# Post-commit test verification (2026-08-08 hardening). Best-effort: only
# runs suites that are ALREADY provisioned (a real .venv with pytest, or
# node_modules already installed) - never installs anything itself, so it's
# a safe no-op ("none") on a repo that hasn't been provisioned, rather than
# attempting a slow/flaky unattended `npm install`/`pip install` every
# cycle. Must be called with cwd already inside the target repo. Appends
# real output to $task_log (global, set by the caller) and returns one of:
# "pass" (something ran and all green), "fail" (something ran, at least one
# failure), "none" (nothing provisioned to run).
# Status string for a "skip" verify result (2026-11-11): say what is actually wrong. A repo-owned .ovn-verify.sh lock-contention skip keeps the
# historical text; a missing python runner (marker line written by run_repo_verification after offset $1 of $task_log) names the path.
ovn_verify_skip_status() {
  local _off="${1:-0}" _p
  _p="$(tail -c +$((_off + 1)) "${task_log:-/dev/null}" 2>/dev/null | grep -a 'verify: NO PYTHON TEST RUNNER for ' | tail -1 | sed 's/.*NO PYTHON TEST RUNNER for //; s/ ---$//')"
  if [ -n "$_p" ]; then echo "error(verify-skipped - no python test runner for ${_p}, retry next cycle)"
  else echo "error(verify-skipped - lock contended, retry next cycle)"; fi
}

run_repo_verification() {
  local any_ran=0 any_failed=0 dir py_ran=0 _ovn_vt0
  _ovn_vt0="$(date +%s)"   # r11 P9: wall-clock marker so ovn_cycle_walltime can PROVE verify_s (see _ovn_verify_done_mark)
  ovn_phase verify start
  # 2026-08-27: scope each suite to the subdirs THIS cycle's commit(s) touched,
  # so a backend-only change never triggers an unrelated (e.g. broken Android)
  # build and mislabels a green change as tests:FAIL.
  local _OVN_CHANGED
  _OVN_CHANGED="$(git diff --name-only "${BEFORE_SHA:-HEAD~1}" HEAD 2>/dev/null || true)"
  # per-suite RED record (2026-10-03, run integrity): ovn_ri_subtract only subtracts a baseline when exactly ONE suite failed and it is pytest/.ovn-verify
  # (the id-parsed kind); a red gradle/npm/GUT/second suite has no ids to compare and must never be hidden behind a pytest baseline.
  _ovn_red_mark() { echo "--- verify-suite-red: $1 in ${2:-.} rc=${3:-?} ---" >> "$task_log"; }
  # 2026-10-11 (r11 acct, platform P9): the cycle log carried no per-phase timestamps, so cycle_walltime.jsonl verify_s was 0 for every row (only logged VERIFY *timeouts* counted). One marker per
  # verification run, written to the task log (stdout is the verdict, captured by every caller): '--- verify done in Ns ---'. ovn_cycle_walltime.py sums them. Never fatal.
  _ovn_verify_done_mark() { ovn_phase verify end; { echo "--- verify done in $(( $(date +%s) - ${_ovn_vt0:-$(date +%s)} ))s ---" >> "${task_log:-/dev/null}"; } 2>/dev/null || true; declare -F ovn_tree_dirty_note >/dev/null 2>&1 && ovn_tree_dirty_note "$PWD" "${task_log:-}" "verify (${_ovnv:-repo suites})"; }   # 2026-10-13 (iptv F9): name the step that left a tracked file dirty
  _ovn_touched() {
    local d="${1#./}"
    [ -z "$_OVN_CHANGED" ] && return 0    # unknown -> run (safe default)
    [ "$d" = "." ] && return 0            # root-level project -> always run
    # pure-bash prefix test (2026-10-09: `printf | grep -q` under pipefail is SIGPIPE-flaky for a large changed-file list)
    case $'\n'"$_OVN_CHANGED" in *$'\n'"${d}/"*) return 0 ;; esac
    return 1
  }

  # Per-repo verify override (2026-08-29 v2): if the repo ships an .ovn-verify.sh
  # anywhere (maxdepth 3) it OWNS verification - run ONLY that (pinned interpreter,
  # coverage-gate bypass, correct tree, web-vitest-run, whatever the repo needs) and
  # skip the default dir-walking. Works regardless of venv naming (.venv vs venv).
  local _ovnv
  _ovnv="$(find . -maxdepth 3 -type f -name '.ovn-verify.sh' 2>/dev/null | head -1)"
  if [ -n "$_ovnv" ]; then
    # 2026-09-09 FIX: raised 240s -> 600s. iptv_apps's unscoped full-suite .ovn-verify.sh (deliberately
    # NOT scoped to changed files - see the 2026-08-15 comment below, a scoped verify once let a real
    # full-suite break slip through) measured 356s today (1436 tests, up from 657 when the cap was last
    # raised to 240 on 2026-08-15 - "and growing" in that comment was exactly right). Every single cycle
    # touching the backend was GUARANTEED to hit the 240s cap, get misread by NO-NEW-RED GUARD as "tests
    # red", and revert fully-green, fully-passing work - confirmed 97+ false reverts in <2 days from
    # this alone. The other repos on this same override path (gitlark: smartly scoped; test-automation-
    # agent/shrike-monitor/shrike-notify: all sub-second full suites) have real headroom under 600s too.
    echo "--- verify: $_ovnv (repo-owned, 600s cap) ---" >> "$task_log"
    # 2026-09-29 FIX: this used to fold the venv-lock-contention SKIP path (iptv_apps,
    # shrike-monitor, shrike-notify's .ovn-verify.sh all exit 0 with a "SKIPPED - venv
    # lock contended... not treating as a failure" line when they can't get the shared
    # venv lock - see that 2026-09-28 comment inside .ovn-verify.sh) into a plain "pass",
    # because exit 0 was the only signal checked here. That's correct for NOT reverting
    # (a verify that never ran must not be conflated with one that ran and found real
    # red - the original intent), but it ALSO let a commit whose tests never actually
    # ran get auto-credited and pushed as "pushed(tests:pass)" as if fully verified.
    # Confirmed live on iptv_apps 2026-09-28 21:38 CDT: 0bc57b0 (adding an import of a
    # model file that was never created) landed this way while its lock was contended,
    # then poisoned the shared conftest/import chain for FOUR later, unrelated, actually-
    # correct items across the next ~2h, each one build-gate-reverted for a break it
    # didn't cause. Capture the script's own output and check for that literal SKIPPED
    # marker so a lock-contention skip is now its own "skip" outcome, never "pass".
    _ovnv_out="$( ( cd "$(dirname "$_ovnv")" && OVN_CHANGED_FILES="$_OVN_CHANGED" timeout 600 bash "$(basename "$_ovnv")" ) 2>&1)"
    _ovnv_rc=$?
    printf '%s\n' "$_ovnv_out" >> "$task_log"
    _ovn_verify_done_mark
    if printf '%s' "$_ovnv_out" | grep -q 'SKIPPED — venv lock contended'; then
      echo "skip"
    elif [ "$_ovnv_rc" -eq 0 ]; then
      echo "pass"
    else
      _ovn_red_mark repo-script "." "$_ovnv_rc"
      echo "fail"
    fi
    return
  fi

  while IFS= read -r -d '' venv_pytest; do
    dir="${venv_pytest%/.venv/bin/pytest}"
    if ! _ovn_touched "$dir"; then echo "--- skip pytest in ${dir}: commit did not touch it ---" >> "$task_log"; continue; fi
    # 240s (2026-08-15, was 120s): confirmed live, repeatedly, that
    # iptv_apps's full backend suite (657+ tests and growing) genuinely
    # takes 200+ seconds to run in full. At 120s the cap fired on EVERY
    # cycle regardless of whether tests actually passed, timeout's exit
    # code got treated as a real failure, and every report said
    # "tests:FAIL" even when the suite was 100% green - a misleading
    # signal that would only get worse as more tests get added.
    # Per-repo targeted-verify override (2026-08-29): repos whose FULL suite is too
    # slow (gitlark ~24min: pydantic slow-import + slow async tests) or hangs
    # (billwatch test_auth) ship a fast .ovn-verify.sh that runs only the tests
    # covering this cycle's change. It gets $OVN_CHANGED_FILES and must exit
    # 0=green / non-0=red. Keeps the queue verifiable without the 240s cap firing.
    if [ -x "${dir}/.ovn-verify.sh" ]; then
      # 2026-09-09: same 240s->600s raise as the repo-root override path above (see that comment).
      echo "--- verify: .ovn-verify.sh override in ${dir} (600s cap) ---" >> "$task_log"
      ( cd "$dir" && OVN_CHANGED_FILES="$_OVN_CHANGED" timeout 600 ./.ovn-verify.sh ) >> "$task_log" 2>&1
      _ovn_rc=$?; [ "$_ovn_rc" -ne 0 ] && { any_failed=1; _ovn_red_mark ovn-verify "$dir" "$_ovn_rc"; }
      any_ran=1; py_ran=1
      continue
    fi
    echo "--- verify: pytest in ${dir} (240s cap) ---" >> "$task_log"
    ( cd "$dir" && timeout 240 ./.venv/bin/pytest -q --no-cov ) >> "$task_log" 2>&1
    _ovn_rc=$?; [ "$_ovn_rc" -ne 0 ] && { any_failed=1; _ovn_red_mark pytest "$dir" "$_ovn_rc"; }
    any_ran=1; py_ran=1
  done < <(find . -maxdepth 4 -type f -path "*/.venv/bin/pytest" -print0 2>/dev/null)

  while IFS= read -r -d '' pkg; do
    dir="$(dirname "$pkg")"
    if ! _ovn_touched "$dir"; then echo "--- skip npm test in ${dir}: commit did not touch it ---" >> "$task_log"; continue; fi
    if [ -d "${dir}/node_modules" ] && grep -q '"test"[[:space:]]*:' "$pkg"; then
      echo "--- verify: npm test in ${dir} (120s cap - if this project's test script defaults to interactive watch mode, this will time out rather than hang forever; check the log) ---" >> "$task_log"
      # CI=true: several repos' "test" script is plain "vitest" (not
      # "vitest --run"), which defaults to interactive watch mode outside
      # CI and would hang until the timeout kills it - vitest/Jest/CRA all
      # respect CI=true to run once and exit instead.
      ( cd "$dir" && CI=true timeout 120 npm test --silent ) >> "$task_log" 2>&1
      _ovn_rc=$?; [ "$_ovn_rc" -ne 0 ] && { any_failed=1; _ovn_red_mark npm "$dir" "$_ovn_rc"; }
      any_ran=1
    fi
  done < <(find . -maxdepth 4 -type f -name "package.json" -not -path "*/node_modules/*" -print0 2>/dev/null)

  # Android (Gradle) - added 2026-08-14 after finding a repo where a
  # non-compiling 2-line stub file had been sitting committed for a full
  # day: nothing was ever running ./gradlew to catch it, since the server
  # had no JDK/Android SDK installed at all until this same day. Requires
  # ANDROID_HOME set (see setup: JDK 17 + cmdline-tools + platform-34 +
  # build-tools;34.0.0 installed at $HOME/android-sdk).
  while IFS= read -r -d '' gradlew; do
    dir="$(dirname "$gradlew")"
    if ! _ovn_touched "$dir"; then echo "--- skip gradle test in ${dir}: commit did not touch it ---" >> "$task_log"; continue; fi
    if [ -f "${dir}/settings.gradle.kts" ] || [ -f "${dir}/settings.gradle" ]; then
      echo "--- verify: ./gradlew test in ${dir} (240s cap) ---" >> "$task_log"
      # 2026-11-11 (q-infra-gates): ovn_gradle_run = the same build + ./gradlew --stop and ONE retry on a daemon/host infra signature (JDK replaced under a live daemon). Still failing
      # with the signature = INFRA-RED: logged + warned, NOT counted as a code failure (no revert/park); the hygiene gate stays the conservative merge decision (it will not merge on infra-red).
      _ovn_gout="$(mktemp)" || _ovn_gout=/dev/null
      ovn_gradle_run "$dir" "$_ovn_gout" 240; _ovn_rc=$?
      cat "$_ovn_gout" >> "$task_log" 2>/dev/null; rm -f "$_ovn_gout"
      if [ "$_ovn_rc" -ne 0 ] && [ "${OVN_GRADLE_INFRA_RED:-0}" = 1 ]; then
        echo "--- verify: gradle INFRA-RED in ${dir} rc=${_ovn_rc} (daemon/host fault after ./gradlew --stop + retry; not a code failure, commit kept, hygiene will not merge it) ---" >> "$task_log"
        ovn_gradle_infra_alert "$SCRIPT_DIR/state" "verify:$(basename "$PWD"):$dir" "per-cycle gradle verify INFRA-RED (daemon/host fault persisted after ./gradlew --stop + retry); not counted as a code failure"
      else
        [ "$_ovn_rc" -ne 0 ] && { any_failed=1; _ovn_red_mark gradle "$dir" "$_ovn_rc"; }
      fi
      any_ran=1
    fi
  done < <(find . -maxdepth 3 -type f -name "gradlew" -print0 2>/dev/null)

  # Godot (GDScript) - added 2026-08-16 for the xlite onboarding. Godot's own
  # process exit code cannot be trusted AT ALL for pass/fail here: confirmed
  # live that a raw `--quit-after` scene run exits 0 even with a real
  # "Could not find type X" parse error, AND that GUT's own -gexit /
  # -gexit_on_success flags ALSO always exit 0 regardless of test outcome
  # (tested with a deliberately-broken assertion). --import must run first
  # and separately: a fresh clone has no .godot/ cache (gitignored), so any
  # class_name-declared script (this project's convention for every
  # gameplay class) fails to resolve until the cache is built. Requires
  # $HOME/godot/godot4 (Godot 4.3 headless Linux build, installed once, not
  # project-specific). IMPORTANT: GUT 9.4.0 is the version that actually
  # supports Godot 4.3.x - the newer 9.7.x line requires Godot 4.7.x and
  # fails to even parse ("Could not resolve class GutErrorTracker") on 4.3 -
  # check plugin.cfg's version before ever upgrading addons/gut here.
  while IFS= read -r -d '' godot_proj; do
    dir="$(dirname "$godot_proj")"
    if [ -x "$HOME/godot/godot4" ]; then
      GODOT_OUT="$(mktemp)"
      if [ -f "${dir}/addons/gut/gut_cmdln.gd" ]; then
        # GUT installed: real per-test pass/fail via JUnit XML, not exit code.
        # 2026-10-13 (incident gate): the SAME recursion flag as branch_hygiene.sh's gate (gut_subdirs_flag: -ginclude_subdirs, kill switch OVN_GUT_SUBDIRS=off). Without it
        # a parse-broken tests/<sub>/x.gd (ad33d45: tests/mission/test_mission_directive.gd used MissionDirective.REINFORCEMENTS, the enum is MissionDirective.Directive) was
        # green here and red only at merge time, holding xlite overnight/feature off develop for ~4h. OVN_GUT_CYCLE_TIMEOUT (default 60s; was a hard-coded 30s that the
        # recursive run, ~20s idle, would sit too close to) bounds the GUT run; a kill leaves no junit xml = red, exactly as before.
        _gut_sub="$(gut_subdirs_flag)"; _gut_secs="${OVN_GUT_CYCLE_TIMEOUT:-60}"; case "$_gut_secs" in ''|*[!0-9]*) _gut_secs=60;; esac
        echo "--- verify: GUT tests in ${dir} (cap ${_gut_secs}s) ---" >> "$task_log"   # the REAL cap (was a stale '(90s cap)' beside a 60s default); the walltime/observability parsers key on the prefix only
        echo "--- verify: GUT run args: -gdir=res://tests${_gut_sub:+ ${_gut_sub}} -gexit ---" >> "$task_log"
        XML_OUT="$(mktemp)"
        (
          cd "$dir" &&
          timeout 60 "$HOME/godot/godot4" --headless --path . --import >/dev/null 2>&1; timeout 60 "$HOME/godot/godot4" --headless --path . --import &&
          timeout "$_gut_secs" "$HOME/godot/godot4" --headless -s addons/gut/gut_cmdln.gd \
            -gdir=res://tests $_gut_sub -gexit "-gjunit_xml_file=${XML_OUT}"
        ) > "$GODOT_OUT" 2>&1
        cat "$GODOT_OUT" >> "$task_log"
        # the junit XML ends WITHOUT a newline: end the line so the markers written below start at a line start (2026-10-11 gutparity: "</testsuites>--- verify-suite-red" was glued)
        [ -f "$XML_OUT" ] && { cat "$XML_OUT" >> "$task_log"; printf '\n' >> "$task_log"; }
        # failures="0" alone is NOT enough: confirmed live that a test calling a
        # nonexistent function throws a runtime script error, silently never
        # reaches its assertion, and GUT reports it as status="no asserts"
        # (Risky) rather than a failure - the JUnit failures count stays 0 even
        # though the test proved nothing. Treat any no-asserts testcase as a
        # real failure too.
        if [ ! -s "$XML_OUT" ] || ! gut_xml_green "$XML_OUT"; then
          any_failed=1; _ovn_red_mark gut "$dir" 1
          echo "--- GUT RED: $(gut_xml_summary "$XML_OUT")" >> "$task_log"
          # one parseable line per failing test (+ a COMPLETE marker when they cover every red): ovn_ri_failing_ids / ovn_failing_ids / ovn_extract_failure.sh read these
          # so a pre-existing red GUT test is baseline-subtracted, the repeat-breaker keys on it, and the fix-up prompt names it (2026-10-11, gutparity X2/X3)
          gut_xml_emit_fail_ids "$XML_OUT" >> "$task_log" 2>/dev/null
        fi
        # GUT only tests res://tests - a genuine compile error elsewhere in the
        # project (confirmed live: a new script with a bad type annotation broke
        # battle.gd's loadability entirely) can coexist with a clean GUT run,
        # since GUT never touches that file. $GODOT_OUT already has the --import
        # step's own output (runs before GUT) - check it too.
        # a test script that fails to LOAD/COMPILE is ABSENT from the junit xml (failures="0" holds) and GUT exits 0: scan for the same signatures the hygiene gate does
        # (gut_load_failure_line; 'Failed to compile depended scripts' is NOT matched by the 'ERROR: Failed to load' pattern below). One red mark either way.
        _gut_lf="$(gut_load_failure_line "$GODOT_OUT")"
        if [ -n "$_gut_lf" ]; then echo "--- GUT LOAD/COMPILE FAILURE: ${_gut_lf}" >> "$task_log"; fi
        { [ -n "$_gut_lf" ] || { grep -E "SCRIPT ERROR|Parse Error|ERROR: Failed to load" "$GODOT_OUT" | grep -vE "has no resource loaders|Cannot call method '[^']*' on a null value|AudioStreamOggVorbis|base object of type 'Nil'|Attempted to free a RefCounted|Parameter .* is null" | grep -q .; }; } && { any_failed=1; _ovn_red_mark gut "$dir" 1; }
        rm -f "$XML_OUT"
      else
        # No test framework yet: just confirm the project still parses/runs.
        echo "--- verify: godot4 --headless in ${dir} (90s cap, no GUT yet) ---" >> "$task_log"
        (
          cd "$dir" &&
          timeout 60 "$HOME/godot/godot4" --headless --path . --import >/dev/null 2>&1; timeout 60 "$HOME/godot/godot4" --headless --path . --import &&
          timeout 30 "$HOME/godot/godot4" --headless --path . --quit-after 60
        ) > "$GODOT_OUT" 2>&1
        cat "$GODOT_OUT" >> "$task_log"
        { grep -E "SCRIPT ERROR|Parse Error|ERROR: Failed to load" "$GODOT_OUT" | grep -vE "has no resource loaders|Cannot call method '[^']*' on a null value|AudioStreamOggVorbis|base object of type 'Nil'|Attempted to free a RefCounted|Parameter .* is null" | grep -q .; } && { any_failed=1; _ovn_red_mark gut "$dir" 1; }
      fi
      rm -f "$GODOT_OUT"
      any_ran=1
    fi
  done < <(find . -maxdepth 3 -type f -name "project.godot" -print0 2>/dev/null)

  # FAIL CLOSED (2026-09-30): a repo that HAS python tests but whose venv pytest is missing/broken (the 11:46-12:24 incident destroyed four repos'
  # venvs) used to fall through to "none"/"pass" and land UNVERIFIED commits (shrike-notify landed two red staged steps that way). No python
  # verifier ran although tests exist -> report "skip": the VERIFY-SKIP guard then holds the commit unpushed instead of landing it.
  # OVN_VERIFY_FAIL_CLOSED=0 restores the old behavior.
  _ovn_verify_done_mark
  # 2026-11-11 (xlite): a stdlib-unittest python test (tools/tests/test_tres_format.py) in a repo with no .venv/bin/pytest used to trip the fail-closed
  # rule below on EVERY cycle (34 error rows / 18 h, all reported as "lock contended"). unittest-style test files need no pytest: run them with the
  # repo venv python when present, else the system python3 (OVN_VERIFY_UNITTEST=0 disables). Only files that really have no runner stay "skip".
  local _ut_unrunnable="" _ut_f _ut_py
  if [ "$py_ran" -eq 0 ] && [ "$any_failed" -ne 1 ] && [ "${OVN_VERIFY_FAIL_CLOSED:-1}" = 1 ]; then
    while IFS= read -r _ut_f; do
      [ -z "$_ut_f" ] && continue
      if [ "${OVN_VERIFY_UNITTEST:-1}" = 1 ] && grep -qE 'unittest\.TestCase|^[[:space:]]*class[[:space:]]+[A-Za-z_0-9]+\([[:space:]]*(unittest\.)?(IsolatedAsync)?TestCase[[:space:]]*\)' "$_ut_f" 2>/dev/null; then
        _ut_py="$(find . -maxdepth 4 -type f -path '*/.venv/bin/python' 2>/dev/null | head -1)"
        [ -z "$_ut_py" ] && _ut_py="$(command -v python3 2>/dev/null)"
        if [ -z "$_ut_py" ]; then _ut_unrunnable="${_ut_unrunnable:-${_ut_f#./}}"; continue; fi
        echo "--- verify: unittest ${_ut_f#./} via ${_ut_py} (120s cap) ---" >> "$task_log"
        # fail closed on "0 tests ran": python>=3.12 exits 5, older python exits 0 with "Ran 0 tests" (a false GREEN) -> neither pass nor red, report skip.
        # The test dir's parent (tools/) goes on PYTHONPATH so sibling-module imports (from tools_pkg import x / import sibling) resolve.
        local _ut_out _ut_n
        _ut_out="$(mktemp "${TMPDIR:-/tmp}/ovn-ut.XXXXXX")"
        PYTHONPATH="$(cd "$(dirname "$_ut_f")/.." && pwd)${PYTHONPATH:+:$PYTHONPATH}" timeout 120 "$_ut_py" -m unittest discover -s "$(dirname "$_ut_f")" -p "$(basename "$_ut_f")" > "$_ut_out" 2>&1
        _ovn_rc=$?; cat "$_ut_out" >> "$task_log"
        # q-stage-budget (2026-11-29) SHADOW: xlite python tests dropped into tests/ (the GUT dir) import their module from tools/ (tools/changelog.py), which is not on the path
        # (`_FailedTest` / ModuleNotFoundError: 12 such files, outcome error(verify-skipped)). OVN_VERIFY_TOOLS_PYPATH=off|shadow|on (default shadow): when the first run failed with an import error and
        # <repo>/tools exists, run the SAME clause once more with tools/ added to PYTHONPATH. shadow journals the retry verdict only; on adopts it.
        if [ "$_ovn_rc" -ne 0 ] && [ "${OVN_VERIFY_TOOLS_PYPATH:-shadow}" != off ] && [ -d "$PWD/tools" ] && grep -aqE 'ModuleNotFoundError|ImportError|_FailedTest' "$_ut_out" 2>/dev/null; then
          local _ut_out3 _ut_rc3; _ut_out3="$(mktemp "${TMPDIR:-/tmp}/ovn-ut.XXXXXX")"
          PYTHONPATH="$(cd "$(dirname "$_ut_f")/.." && pwd)/tools:$(cd "$(dirname "$_ut_f")/.." && pwd)${PYTHONPATH:+:$PYTHONPATH}" timeout 120 "$_ut_py" -m unittest discover -s "$(dirname "$_ut_f")" -p "$(basename "$_ut_f")" > "$_ut_out3" 2>&1
          _ut_rc3=$?
          echo "--- verify: unittest ${_ut_f#./} import error; retry with tools/ on PYTHONPATH rc=${_ut_rc3} (mode=${OVN_VERIFY_TOOLS_PYPATH:-shadow}) ---" >> "$task_log"
          if [ "${OVN_VERIFY_TOOLS_PYPATH:-shadow}" = on ]; then cat "$_ut_out3" >> "$task_log"; cp "$_ut_out3" "$_ut_out"; _ovn_rc=$_ut_rc3; fi
          rm -f "$_ut_out3"
        fi
        _ut_n="$(sed -n 's/^Ran \([0-9][0-9]*\) test.*/\1/p' "$_ut_out" | tail -1)"; rm -f "$_ut_out"
        if [ "$_ovn_rc" -eq 5 ] || { [ "$_ovn_rc" -eq 0 ] && [ "${_ut_n:-0}" -eq 0 ]; }; then
          _ut_unrunnable="${_ut_unrunnable:-${_ut_f#./}}"; continue
        fi
        [ "$_ovn_rc" -ne 0 ] && { any_failed=1; _ovn_red_mark unittest "${_ut_f#./}" "$_ovn_rc"; }
        any_ran=1; py_ran=1
      elif [ -n "$(ovn_tools_pytest_py 2>/dev/null)" ]; then
        # 2026-11-15 (q-weekend-fixes): a PYTEST-style file (xlite tools/tests/*.py) with no repo venv: run it with the pipeline-owned tools runner (lib_tools_runner.sh;
        # OVN_TOOLS_RUNNER=off disables). rc 5 / zero tests collected = no verdict (stays unrunnable -> skip), anything else non-zero is red.
        _ut_py="$(ovn_tools_pytest_py)"
        echo "--- verify: pytest ${_ut_f#./} via tools runner ${_ut_py} (120s cap) ---" >> "$task_log"
        local _ut_out2; _ut_out2="$(mktemp "${TMPDIR:-/tmp}/ovn-ut.XXXXXX")"
        ovn_tools_pytest_run "$_ut_py" "$(cd "$(dirname "$_ut_f")/.." && pwd)" 120 "$(cd "$(dirname "$_ut_f")" && pwd)/$(basename "$_ut_f")" > "$_ut_out2" 2>&1   # isolated (python -I): a repo pytest.py / sitecustomize.py cannot fake a green
        _ovn_rc=$?; cat "$_ut_out2" >> "$task_log"; rm -f "$_ut_out2"
        if [ "$_ovn_rc" -eq 5 ]; then _ut_unrunnable="${_ut_unrunnable:-${_ut_f#./}}"; continue; fi
        [ "$_ovn_rc" -ne 0 ] && { any_failed=1; _ovn_red_mark pytest "${_ut_f#./}" "$_ovn_rc"; }
        any_ran=1; py_ran=1
      else
        _ut_unrunnable="${_ut_unrunnable:-${_ut_f#./}}"
      fi
    done < <(find . -maxdepth 4 -path '*/tests/test_*.py' -not -path '*/node_modules/*' -not -path '*/.venv/*' 2>/dev/null | sort)
  fi
  if [ -n "$_ut_unrunnable" ] && [ "$any_failed" -ne 1 ]; then
    echo "--- verify: python tests exist but NO usable .venv/bin/pytest was found - verification could not run (fail-closed: skip, not pass) ---" >> "$task_log"
    echo "--- verify: NO PYTHON TEST RUNNER for ${_ut_unrunnable} ---" >> "$task_log"
    echo "skip"
  elif [ "$any_ran" -eq 0 ]; then
    echo "none"
  elif [ "$any_failed" -eq 1 ]; then
    echo "fail"
  else
    echo "pass"
  fi
}

# Red-green verification (2026-08-25 Tier-3 hardening). Makes "tests pass" mean
# "the test earned its pass." For a BUGFIX commit (changes BOTH non-test source
# AND test files), a genuine regression test must FAIL against the pre-fix
# source. If the new test(s) still PASS with the source reverted, the test is
# vacuous or mirrors the bug's own wrong assumption - a failure mode seen
# repeatedly here (e.g. a settings int-vs-string test that passed because it
# made the exact same mistake as the code it was "testing"). ADVISORY ONLY:
# reports + alerts, never auto-disables (green is already covered by
# run_repo_verification; the runner can't tell a true regression from a flake).
# Skips pure coverage-adds (no source change) and non-pytest repos. Must run
# with cwd at the repo root (as inside run_aider_fix_task's subshell).
# Echoes: "ok" | "suspect" | "n/a".
run_redgreen_check() {
  local before="$1" after="$2"
  local changed tests src test_re='(^|/)(test_[^/]*|[^/]*_test)\.py$|/tests?/.*\.py$'
  changed="$(git diff --name-only "$before" "$after")"
  tests="$(echo "$changed" | grep -E "$test_re" || true)"
  src="$(echo "$changed" | grep -E '\.py$' | grep -vE "$test_re" || true)"
  [ -z "$tests" ] && { echo "n/a"; return; }
  [ -z "$src" ] && { echo "n/a"; return; }   # coverage-only add, not a bugfix

  local venv_pytest dir dir_rel
  venv_pytest="$(find . -maxdepth 4 -type f -path '*/.venv/bin/pytest' 2>/dev/null | head -1)"
  [ -z "$venv_pytest" ] && { echo "n/a"; return; }
  dir="${venv_pytest%/.venv/bin/pytest}"
  dir_rel="${dir#./}"

  # Make the changed test paths relative to the venv's dir (repos commonly keep
  # .venv + tests under backend/), and only run tests that live under it.
  local dtests="" t
  for t in $tests; do
    if [ "$dir_rel" = "." ]; then
      dtests="$dtests $t"
    else
      case "$t" in "$dir_rel"/*) dtests="$dtests ${t#"$dir_rel"/}" ;; esac
    fi
  done
  [ -z "$dtests" ] && { echo "n/a"; return; }

  # 2026-09-20 FIX: a brand-new source file (created by this same commit) doesn't exist at
  # $before, so `git checkout "$before" -- $file` below fails/no-ops silently on it — the
  # "before" pytest run then executes against the SAME post-fix source (never actually
  # reverted), trivially passes, and gets mis-flagged [redgreen:SUSPECT] as if the new test
  # were vacuous. Confirmed benign 3x this session: always a genuine net-new file, never an
  # actual vacuous test. Skip the check entirely (do not flag) rather than run it against a
  # revert that can't happen.
  local sf
  for sf in $src; do
    if ! git cat-file -e "$before:$sf" 2>/dev/null; then
      echo "--- red-green: skipped — $sf did not exist at $before (net-new file, nothing to revert) ---" >> "$task_log"
      echo "n/a"; return
    fi
  done

  # Revert ONLY the source to pre-fix (keep the new tests), run just the new tests, then restore.
  # 2026-10-02 (harness-X X2): this used `git checkout "$before" -- $src` / `git checkout "$after" -- $src`, which rewrites the INDEX as well as
  # the worktree. When the restore half failed (2026-10-02 13:14 CDT billwatch) the next bare `git commit` swept the half-reverted index into
  # history and reverted verified source. Now: worktree-only (`git restore --worktree`, the index is never touched), and the restore is VERIFIED
  # against $after for every reverted path; if it cannot be confirmed we hard-reset to $after, flag the cycle (alerts.log) and echo
  # "restore-failed" so the caller skips every credit path ("restore-failed-dirty" if even the hard reset left the tree wrong: do not push).
  echo "--- red-green: running new test(s) against pre-fix source ---" >> "$task_log"
  local rc=0 reverted=1
  git restore --source="$before" --worktree -- $src 2>>"$task_log" || reverted=0
  if [ "$reverted" = 1 ]; then
    ( cd "$dir" && timeout 120 ./.venv/bin/pytest -q --no-cov $dtests ) >> "$task_log" 2>&1 || rc=$?
  fi
  # 2026-10-02 (harness-X X2b): a fix commit may DELETE a source file. That path is in $src but absent at $after, so a pathspec
  # restore from $after fails for the WHOLE list ("pathspec did not match") and the fallback `git show > file` would create a
  # zero-byte stray. Restore only paths that exist at $after; paths absent at $after are simply removed again (worktree only).
  local src_live="" src_gone="" sp
  for sp in $src; do
    if git cat-file -e "$after:$sp" 2>/dev/null; then src_live="$src_live $sp"; else src_gone="$src_gone $sp"; fi
  done
  [ -n "$src_live" ] && { git restore --source="$after" --worktree -- $src_live 2>>"$task_log" || true; }
  for sp in $src_gone; do rm -f -- "$sp" 2>>"$task_log" || true; done
  if ! _redgreen_restored "$after" $src; then
    echo "--- red-green: RESTORE NOT CONFIRMED for: $src - writing the ${after:0:12} blobs directly, then hard-resetting if still wrong ---" >> "$task_log"
    # fallback 1: write the AFTER content straight into the worktree (needs no index lock; the index was never changed)
    local rf
    for rf in $src_live; do
      [ -d "$rf" ] && continue
      git cat-file -e "$after:$rf" 2>/dev/null && git show "$after:$rf" > "$rf" 2>>"$task_log"
    done
    for rf in $src_gone; do rm -f -- "$rf" 2>>"$task_log" || true; done
    # fallback 2: hard reset to the cycle commit
    _redgreen_restored "$after" $src || git reset --hard -q "$after" 2>>"$task_log" || true
    if _redgreen_restored "$after" $src && [ "$(git rev-parse HEAD 2>/dev/null)" = "$after" ]; then
      emit_alert warn "${id:-redgreen}" "red-green restore could not be confirmed; tree hard-reset to the cycle commit and credit skipped"
      echo "restore-failed"
    else
      emit_alert warn "${id:-redgreen}" "red-green restore FAILED and the hard reset did not restore the tree; cycle held, nothing credited or pushed"
      echo "restore-failed-dirty"
    fi
    return
  fi
  # the check could not run (revert failed): no verdict, tree is verified restored
  [ "$reverted" = 1 ] || { echo "n/a"; return; }

  # rc==0 means the new tests PASSED without the fix -> they don't exercise it.
  if [ "$rc" -eq 0 ]; then echo "suspect"; else echo "ok"; fi
}

# 0 when every given path equals $1 (a commit) in BOTH the worktree and the index.
_redgreen_restored() {
  local after="$1"; shift
  git diff --quiet "$after" -- "$@" 2>/dev/null && git diff --cached --quiet "$after" -- "$@" 2>/dev/null
}

# Lint/format check (2026-08-25 improvement #5, advisory). Runs the repo's own
# linter on ONLY the files THIS commit changed - not the whole repo, which is
# all pre-existing noise - so it surfaces a style/type regression the change
# introduced. Advisory: reported as [lint:+N/-M] on the push status, never fails
# verification or trips the valve. Uses ruff (python) / eslint (js/ts) when
# already provisioned; silent no-op otherwise. Must run with cwd at repo root.
# 2026-10-09 (harness-credit-integrity item 13): it used to echo the ABSOLUTE number of findings in the changed files ("[lint:309]" repeated on every commit
# that touched a noisy file, even when the commit LOWERED it). Now the linter runs on the BEFORE blob and the AFTER blob of every changed file (stdin, so the
# repo's config still resolves by path) and the findings are compared as a multiset (line/column stripped, so a finding that merely moved is not "new"):
# N = findings only in AFTER, M = findings only in BEFORE. Echoes the integer N-M when it is > 0, else 0 (callers keep their `-gt 0` test); the optional 3rd
# argument is a file that receives "N M" so the caller can print [lint:+N/-M]. OVN_LINT_DELTA=off restores the old absolute count.
# Echoes an integer.
run_lint_check() {
  local before="$1" after="$2" detail="${3:-}" issues=0 changed n
  changed="$(git diff --name-only "$before" "$after" 2>/dev/null)"
  local pyfiles ruff
  # 2026-09-30: a root-level migrations/ dir was not excluded (the old pattern needed a leading slash)
  pyfiles="$(echo "$changed" | grep -E '\.py$' | grep -vE '(^|/)(migrations|\.venv)/' || true)"
  local jsfiles eslint
  jsfiles="$(echo "$changed" | grep -E '\.(js|ts|jsx|tsx|vue)$' | grep -v '/node_modules/' || true)"
  if [ "${OVN_LINT_DELTA:-on}" = off ]; then
    if [ -n "$pyfiles" ]; then
      ruff="$(find . -maxdepth 4 -path '*/.venv/bin/ruff' 2>/dev/null | head -1)"
      [ -z "$ruff" ] && command -v ruff >/dev/null 2>&1 && ruff="ruff"
      if [ -n "$ruff" ]; then
        n="$("$ruff" check --quiet $pyfiles 2>/dev/null | grep -cE '^[^[:space:]]' || true)"
        issues=$((issues + ${n:-0}))
      fi
    fi
    if [ -n "$jsfiles" ]; then
      eslint="$(find . -maxdepth 3 -path '*/node_modules/.bin/eslint' 2>/dev/null | head -1)"
      if [ -n "$eslint" ]; then
        n="$("$eslint" --format unix $jsfiles 2>/dev/null | grep -cE ':[0-9]+:[0-9]+:' || true)"
        issues=$((issues + ${n:-0}))
      fi
    fi
    [ -n "$detail" ] && printf '%s 0\n' "${issues:-0}" > "$detail" 2>/dev/null
    echo "${issues:-0}"
    return
  fi
  local added=0 fixed=0 f a b existing
  # findings as position-free keys ("<path> <code/message>": line/column stripped so a finding that merely moved is not new, the path kept so files do not cancel each other)
  _ovn_lint_keys() { grep -E "$1" | sed -E 's/:[0-9]+:[0-9]+:? */ /' | sort; }
  # BEFORE side: the blob of every changed file that already existed, through stdin (+ --stdin-filename so the repo's config still resolves by path)
  _ovn_lint_before() {  # <filter> <files> <tool> <ruff|eslint>
    local flt="$1" files="$2" tool="$3" kind="$4" ff
    while IFS= read -r ff; do
      [ -n "$ff" ] || continue
      git cat-file -e "${before}:${ff}" 2>/dev/null || continue
      if [ "$kind" = ruff ]; then git show "${before}:${ff}" 2>/dev/null | "$tool" check --quiet --stdin-filename "$ff" - 2>/dev/null | _ovn_lint_keys "$flt"
      else git show "${before}:${ff}" 2>/dev/null | "$tool" --stdin --stdin-filename "$ff" --format unix 2>/dev/null | _ovn_lint_keys "$flt"; fi
    done <<< "$files"
  }
  # 2026-10-10: BEFORE (b) is the CONCATENATION of per-file sorted lists in git (bytewise) path order, AFTER (a) one locale-collated sort - not the same order under a UTF-8 locale
  # (test_streams.py vs test_streams_health_check.py), so comm printed "file 2 is not in sorted order" on every pass and miscounted added/fixed. Re-sort both sides AND compare in the C locale.
  _ovn_lint_cnt() { local n; n="$(LC_ALL=C comm "$1" <(printf '%s\n' "$b" | grep -v '^$' | LC_ALL=C sort) <(printf '%s\n' "$a" | grep -v '^$' | LC_ALL=C sort) | grep -c . || true)"; echo "${n:-0}"; }
  if [ -n "$pyfiles" ]; then
    ruff="$(find . -maxdepth 4 -path '*/.venv/bin/ruff' 2>/dev/null | head -1)"
    [ -z "$ruff" ] && command -v ruff >/dev/null 2>&1 && ruff="ruff"
    if [ -n "$ruff" ]; then
      # AFTER side: the working tree IS the pushed commit, so lint the real files in one call exactly like the old absolute check
      existing=""; while IFS= read -r f; do [ -f "$f" ] && existing="$existing $f"; done <<< "$pyfiles"
      a=""; [ -n "$existing" ] && a="$("$ruff" check --quiet $existing 2>/dev/null | _ovn_lint_keys '^[^[:space:]]')"
      b="$(_ovn_lint_before '^[^[:space:]]' "$pyfiles" "$ruff" ruff)"
      added=$((added + $(_ovn_lint_cnt -13))); fixed=$((fixed + $(_ovn_lint_cnt -23)))
    fi
  fi
  if [ -n "$jsfiles" ]; then
    eslint="$(find . -maxdepth 3 -path '*/node_modules/.bin/eslint' 2>/dev/null | head -1)"
    if [ -n "$eslint" ]; then
      existing=""; while IFS= read -r f; do [ -f "$f" ] && existing="$existing $f"; done <<< "$jsfiles"
      a=""; [ -n "$existing" ] && a="$("$eslint" --format unix $existing 2>/dev/null | _ovn_lint_keys ':[0-9]+:[0-9]+:')"
      b="$(_ovn_lint_before ':[0-9]+:[0-9]+:' "$jsfiles" "$eslint" eslint)"
      added=$((added + $(_ovn_lint_cnt -13))); fixed=$((fixed + $(_ovn_lint_cnt -23)))
    fi
  fi
  [ -n "$detail" ] && printf '%s %s\n' "$added" "$fixed" > "$detail" 2>/dev/null
  if [ $((added - fixed)) -gt 0 ]; then echo $((added - fixed)); else echo 0; fi
}

# Coverage-on-diff signal (2026-08-25 improvement #3, advisory). A cheap
# deterministic proxy for "did this change ship with a test": if the commit ADDS
# new definitions (def/class/func/function) but touches NO test file, flag
# [untested-change]. Complements red-green (which checks a test that IS present).
# Advisory only. Echoes "ok" | "untested".
run_coverage_check() {
  local before="$1" after="$2" changed testchanged newdefs
  changed="$(git diff --name-only "$before" "$after" 2>/dev/null)"
  testchanged="$(echo "$changed" | grep -cE '(^|/)(test_|tests/).*\.(py|gd)$|\.(test|spec)\.(js|ts|jsx|tsx)$' || true)"
  [ "${testchanged:-0}" -gt 0 ] && { echo "ok"; return; }
  if [ "${OVN_COVERAGE_NETNEW:-on}" = off ]; then
    newdefs="$(git diff "$before" "$after" -- '*.py' '*.ts' '*.js' '*.jsx' '*.tsx' '*.gd' 2>/dev/null | grep -cE '^\+[[:space:]]*(def |class |func |export (async )?function |function )' || true)"
    [ "${newdefs:-0}" -ge 1 ] && echo "untested" || echo "ok"
    return
  fi
  # 2026-10-09 (harness-credit-integrity item 13): only NET-NEW definition NAMES count - set(added names) - set(removed names). A signature edit shows up as
  # '-def f(a)' + '+def f(a, b)' (same name) and used to be flagged [untested-change] like a brand-new function. OVN_COVERAGE_NETNEW=off restores the old count.
  local names addn remn
  names="$(git diff "$before" "$after" -- '*.py' '*.ts' '*.js' '*.jsx' '*.tsx' '*.gd' 2>/dev/null \
    | grep -E '^[+-][[:space:]]*(export[[:space:]]+)?(async[[:space:]]+)?(def|class|func|function)[[:space:]]+[A-Za-z_]' \
    | sed -E 's/^([+-])[[:space:]]*(export[[:space:]]+)?(async[[:space:]]+)?(def|class|func|function)[[:space:]]+([A-Za-z_][A-Za-z0-9_$]*).*/\1 \5/' || true)"
  addn="$(printf '%s\n' "$names" | grep '^+ ' | cut -c3- | sort -u)"
  remn="$(printf '%s\n' "$names" | grep '^- ' | cut -c3- | sort -u)"
  newdefs="$(comm -23 <(printf '%s\n' "$addn" | grep -v '^$') <(printf '%s\n' "$remn" | grep -v '^$') | grep -c . || true)"
  [ "${newdefs:-0}" -ge 1 ] && echo "untested" || echo "ok"
}

# r11 (package stub): guards + undo for the pre-scout "stub new source file" step. Logic lives in scripts/ovn_stub_guard.py (deterministic, fail-safe:
# any problem = no stub / no undo). OVN_STUB_GUARDS=off restores the legacy extraction; OVN_STUB_UNDO=off disables the exit-trap undo.
ovn_stub_pick() {   # stdin = item text; $1 = repo root. Prints PICK<TAB>path | SKIP<TAB>reason<TAB>path | NONE (empty on any failure = stub nothing)
  [ -f "$SCRIPT_DIR/scripts/ovn_stub_guard.py" ] || return 0
  timeout 60 python3 "$SCRIPT_DIR/scripts/ovn_stub_guard.py" pick "$1" 2>/dev/null || true
}
ovn_stub_undo_exit() {   # runs from the cycle subshell's EXIT trap = every return/exit path; no-op unless THIS cycle committed a stub
  [ -n "${_ovn_stub_path:-}" ] && [ -n "${_ovn_stub_commit:-}" ] || return 0
  [ "${OVN_STUB_UNDO:-on}" = off ] && return 0
  [ -f "$SCRIPT_DIR/scripts/ovn_stub_guard.py" ] || return 0
  timeout 90 python3 "$SCRIPT_DIR/scripts/ovn_stub_guard.py" undo "${_ovn_stub_repo:-$PWD}" "${_ovn_stub_pre:-}" "$_ovn_stub_commit" "$_ovn_stub_path" "${branch:-}" "${task_log:-}" >/dev/null 2>&1 || true
}

run_aider_fix_task() {
  local id="$1" repo="$2" prompt="$3" branch="$4" persistent="$5" task_log="$6" map_tokens="$7" skip_agents_md="$8" max_files="${9:-2}" protected_files="${10:-}" aider_timeout="${11:-600}"

  # Deletion-hint prompt guidance (2026-09-20): aider's udiff edit format has no way to
  # express "delete a file" — a "--- x / +++ /dev/null" hunk always fails here with
  # "'/dev/null' is not in the subpath of ..." (the patch tool validates every target
  # path against the repo root, and /dev/null never resolves inside it). The model
  # already knows the working DELETE: trailer (STANDARDS_SUFFIX rule 4), but that's one
  # line in a 7-point list it doesn't reliably weight over its default assumption of how
  # to delete a file in a diff. Confirmed live (iptv_apps test_dvr_sweep_job.py,
  # 2026-09-20): a delete-shaped item burned a full failed udiff attempt plus a
  # multi-paragraph self-argument about why /dev/null was rejected before finally
  # falling back to DELETE: on a later cycle — 92k-172k tokens per occurrence for work
  # that should cost one short commit. When the item text itself names deleting/removing
  # a file, prepend a loud, item-specific reminder ahead of everything else in the
  # prompt. Purely additive: an item whose text doesn't match is completely unaffected.
  # 2026-09-29 FIX: the check above only sees the literal $prompt argument, which is
  # fine for regular queued items (their $prompt IS the item's own text) but is BLIND
  # for the "ongoing-*" background lanes, whose $prompt in tasks.json is a fixed
  # generic wrapper ("Work the single top not-yet-done item in the overnight progress
  # log...") that never itself names deleting/removing a file - the actual "delete the
  # dead X" instruction only surfaces once the model reads OVERNIGHT_PROGRESS.md itself
  # and writes its own VERDICT/plan, by which point this bash-level check has already
  # run and missed it. Confirmed live: gitlark's ongoing-gitlark lane burned 8 separate
  # cycles (2026-09-28 21:00 - 2026-09-29 08:00 CDT, 60k-172k tokens each) repeatedly
  # hitting the exact "'/dev/null' is not in the subpath of ..." error on two different
  # "delete the dead X" items, because this injection never fired for either - the
  # generic wrapper prompt doesn't mention "delete" or "file" at all. Peek at the SAME
  # top-of-progress-log line the ongoing lane is actually about to work (same exclusion
  # filter already used elsewhere in this file for top-item lookups) and fold it into
  # the same check - purely additive, never changes behavior for items whose $prompt
  # already matched.
  _ovn_top_progress_item=""
  if [ -f "$repo/OVERNIGHT_PROGRESS.md" ]; then
    _ovn_top_progress_item="$(grep -E '^- \[ \]' "$repo/OVERNIGHT_PROGRESS.md" 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1)"   # 2026-10-02: bugs-first order
  fi
  # 2026-10-09: whole-file delete INTENT (leading verb + file/path object, no partial-removal noun) instead of a bare "delete ... file" regex - see ovn_is_delete_intent
  if ovn_is_delete_intent "$(printf '%s\n%s' "$prompt" "$_ovn_top_progress_item")"; then
    prompt="IMPORTANT: this task deletes/removes a file. Do NOT try to delete it via a diff/patch (a \"--- x\" / \"+++ /dev/null\" hunk always fails here with \"'/dev/null' is not in the subpath of ...\" — that path is never valid in this environment, don't retry it or argue with the error). Instead, just end your commit message with this trailer: DELETE: <path> — that is the ONLY mechanism that works here to remove a file. A Godot file (.gd/.tscn/.tres/.gdshader/imported resource) has a tracked sidecar next to it (<path>.uid, <path>.import): the runner removes that sidecar together with the file (an orphaned .uid fails tests/test_uid_hygiene.gd), so never leave it behind and never recreate it; naming it too with its own line (DELETE: <path>.uid) is harmless.

${prompt}"
  fi

  if [ ! -d "$repo/.git" ]; then
    log "Repo ${repo} has no .git checkout — skipping" >&2   # 2026-09-30: stdout is this function's STATUS channel; the log line used to become the status (recorded as class=unknown)
    echo "error: no .git at ${repo}"
    return
  fi

  (
    cd "$repo" || exit 1
    # 2026-10-03 (A6): mark this repo "cycle in flight" for the whole cycle so ovn_park_sweep.sh / deploy_watch.sh enqueue_fix skip it instead of
    # `git reset --hard`-ing away a commit that is made but not yet pushed. $BASHPID = this cycle subshell; removed on every exit path.
    _ovn_cyc_repo="$(basename "$repo")"
    ovn_ri_cycle_mark "$STATE_DIR" "$_ovn_cyc_repo"
    _ovn_stub_pre=""; _ovn_stub_commit=""; _ovn_stub_path=""; _ovn_stub_repo=""   # r11: set by the stub step below; the EXIT trap undoes an unfilled stub on every exit path
    trap 'ovn_stub_undo_exit; ovn_ri_cycle_unmark "$STATE_DIR" "$_ovn_cyc_repo"' EXIT

    DEFAULT_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's@^origin/@@')"
    DEFAULT_BRANCH="${DEFAULT_BRANCH:-main}"
    # timeout on every git network call in this function (2026-09-15): this
    # whole block runs while holding run.lock (fd 200), inherited by every
    # child. An unbounded fetch/push/pull that stalls (flaky network, GitHub
    # slowness) used to be able to hold that lock indefinitely; if the parent
    # then got reaped before the stalled child did, the child kept the lock
    # with no live owner left - lock_guard.sh has been force-clearing exactly
    # that pattern roughly daily (see its own header comment).
    timeout 30 git fetch origin "$DEFAULT_BRANCH" --quiet 2>/dev/null
    timeout 30 git fetch origin "$branch" --quiet 2>/dev/null

    if [ "$persistent" = "true" ] && git rev-parse --verify --quiet "$branch" >/dev/null; then
      # Branch already exists locally from a previous run - keep building on
      # it, don't reset (that would discard all prior accumulated work).
      git checkout "$branch" --quiet
    elif [ "$persistent" = "true" ] && git rev-parse --verify --quiet "origin/${branch}" >/dev/null; then
      # Exists on the remote (e.g. queue restarted) but not local yet.
      git checkout -B "$branch" "origin/${branch}" --quiet
    elif ! git checkout -B "$branch" "origin/${DEFAULT_BRANCH}" --quiet 2>/dev/null; then
      git checkout -B "$branch" "$DEFAULT_BRANCH" --quiet
    fi

    # Pre-cycle local-clone sync (2026-08-25 Tier-2 hardening). Root cause of
    # the 2026-08-24 "silently disabled for 10 days" incident: a human salvage
    # fast-forwarded origin/overnight/feature past a bug the local clone had
    # failed on, but the runner only ever checked out the LOCAL branch as-is
    # (above) and never reconciled it with origin — so the clone kept
    # re-attempting an item that origin had already fixed. Fix, data-loss-safe:
    #   - local strictly BEHIND origin (local is an ancestor of origin): the
    #     human advanced origin — fast-forward the clone to match. No local-only
    #     commits exist to lose.
    #   - local strictly ahead (normal steady state — it pushes each cycle): do
    #     nothing, the push at the end reconciles.
    #   - genuinely DIVERGED (e.g. a human force-RESET origin back, discarding
    #     commits the clone still has): do NOT auto-resolve — a reset here could
    #     drop unpushed work. Flag once (deduped) for a human to reconcile.
    if [ "$persistent" = "true" ] && git rev-parse --verify --quiet "origin/${branch}" >/dev/null; then
      LOCAL_HEAD="$(git rev-parse HEAD)"
      ORIGIN_HEAD="$(git rev-parse "origin/${branch}")"
      DIVERGE_FLAG="$STATE_DIR/diverged_${id}"
      if [ "$LOCAL_HEAD" != "$ORIGIN_HEAD" ]; then
        if git merge-base --is-ancestor "$LOCAL_HEAD" "$ORIGIN_HEAD"; then
          echo "--- local ${branch} was behind origin; fast-forwarding clone to origin/${branch} ---" >> "$task_log"
          git reset --hard "origin/${branch}" --quiet
          rm -f "$DIVERGE_FLAG"
        elif git merge-base --is-ancestor "$ORIGIN_HEAD" "$LOCAL_HEAD"; then
          rm -f "$DIVERGE_FLAG"
        elif [ "$ORIGIN_HEAD" = "$(git rev-parse origin/main 2>/dev/null)" ]; then
          # 2026-08-28: diverged BUT origin/${branch} == origin/main means
          # branch-hygiene merged this branch to main and reset it; the local
          # divergent commits are post-merge stragglers on a now-dead base and
          # cannot fast-forward push. Safe to reset the clone to the merged
          # baseline so the runner makes forward progress (stragglers stay in
          # reflog). This is the every-3h hygiene-orphan case, NOT a human
          # force-reset — those (origin != main) still fall through to the flag.
          echo "--- local ${branch} diverged but origin==main (hygiene merged); resetting clone ---" >> "$task_log"
          git reset --hard "origin/${branch}" --quiet
          rm -f "$DIVERGE_FLAG"
        else
          # 2026-09-06 data-loss-safe auto-heal: a genuinely-diverged clone used to be
          # flagged + left untouched, which no-op'd the item FOREVER (iptv hit 31 cycles).
          # Instead: preserve every local commit in a backup branch (nothing is ever lost),
          # reset the clone to origin so the fleet makes progress, and alert to review the
          # backup for any real unlanded work to re-land. Not a human force-reset case.
          bkp="backup-diverged-${id}-$(date +%Y%m%d-%H%M%S)"
          git branch -f "$bkp" "$LOCAL_HEAD" >/dev/null 2>&1
          echo "--- local ${branch} DIVERGED (origin != main); backed up to $bkp, resetting clone to origin ---" >> "$task_log"
          git reset --hard "origin/${branch}" --quiet
          rm -f "$DIVERGE_FLAG"
          # 2026-09-26 FIX: "review $bkp" never actually happened in practice - confirmed
          # live, 14 orphaned backup-diverged branches accumulated across 3 repos over 3
          # weeks with zero follow-up, silently dropping queue bookkeeping (auto-skip tags,
          # vague-item retirements, refills) that directly feeds the fleet's own noop rate.
          # Try to recover automatically instead of only alerting: every historical instance
          # of this touched ONLY OVERNIGHT_PROGRESS.md (never real code) - if THIS one does
          # too and cherry-picks cleanly onto the fresh reset clone, replay it forward and
          # push immediately so nothing is lost and no human follow-up is needed. Anything
          # riskier (touches other files, or a cherry-pick conflict) still falls back to the
          # backup-branch-and-alert path, now with an actual diff summary in the alert body
          # instead of a bare "go check $bkp" that nobody ever did.
          # merge-base-relative, NOT a raw two-endpoint diff: a raw ORIGIN_HEAD..LOCAL_HEAD
          # diff also picks up whatever origin changed in parallel (e.g. a different file
          # entirely), which would wrongly disqualify a genuinely queue-only local commit
          # just because origin ALSO moved elsewhere. This isolates only what the local-only
          # (diverged) commits themselves touched - verified live against both a same-file
          # conflict and a different-file-on-each-side case before trusting this.
          divmb="$(git merge-base "$ORIGIN_HEAD" "$LOCAL_HEAD")"
          divfiles="$(git diff --name-only "$divmb" "$LOCAL_HEAD" 2>/dev/null | sort -u | tr '
' ' ' | sed 's/ $//')"
          recovered=0
          if [ "$divfiles" = "OVERNIGHT_PROGRESS.md" ]; then
            if git cherry-pick --allow-empty -x "${ORIGIN_HEAD}..${LOCAL_HEAD}" >/dev/null 2>&1; then
              if timeout 30 git push -q origin "HEAD:${branch}" 2>/dev/null || { git pull -q --rebase origin "$branch" >/dev/null 2>&1 && timeout 30 git push -q origin "HEAD:${branch}" 2>/dev/null; }; then
                recovered=1
                echo "--- diverged commit(s) on $bkp were OVERNIGHT_PROGRESS.md-only and replayed forward cleanly - no data loss ---" >> "$task_log"
              else
                git reset --hard "origin/${branch}" --quiet
              fi
            else
              git cherry-pick --abort >/dev/null 2>&1
              git reset --hard "origin/${branch}" --quiet
            fi
          fi
          if [ "$recovered" = 1 ]; then
            emit_alert warn "$id" "local ${branch} DIVERGED but auto-RECOVERED: the diverged commit(s) only touched OVERNIGHT_PROGRESS.md and replayed forward cleanly onto origin - no review needed (backup at $bkp kept for reference)."
          else
            subjects="$(git log --oneline "${ORIGIN_HEAD}..${LOCAL_HEAD}" 2>/dev/null | tr '\n' ';' | cut -c1-300)"
            diffstat="$(git diff --stat "$ORIGIN_HEAD" "$LOCAL_HEAD" 2>/dev/null | tail -3 | tr '\n' ' ' | cut -c1-200)"
            emit_alert warn "$id" "local ${branch} DIVERGED — auto-healed: local commits saved to branch $bkp, clone reset to origin so the fleet keeps moving. NOT auto-recovered (touches non-queue file(s) or didn't cherry-pick cleanly) - needs a human/Claude look. Commits: ${subjects} | Files: ${diffstat}"
          fi
        fi
      else
        rm -f "$DIVERGE_FLAG"
      fi
    fi

    # Discovered by live testing: this model's udiff output is reliable for
    # editing existing files, but unreliable for synthesizing a brand-new
    # prose file from scratch - it sometimes emits a hunk aider can't apply
    # at all (silent no-op), and sometimes an empty 0-byte file gets
    # committed. Sidestep this entirely by having bash stub the file out
    # first (plain heredoc, no LLM involved) whenever the task's prompt
    # references it - aider then only ever has to EDIT an existing file,
    # which it does reliably.
    if [[ "$prompt" == *"OVERNIGHT_PROGRESS.md"* ]] && [ ! -f "OVERNIGHT_PROGRESS.md" ]; then
      cat > OVERNIGHT_PROGRESS.md <<'STUB'
# Overnight Progress

## Current Status
(not yet reviewed)

## Next Steps
(not yet populated)
STUB
      git add OVERNIGHT_PROGRESS.md
      git commit -m "chore: stub OVERNIGHT_PROGRESS.md" --quiet
    fi

    # 2026-09-29 FIX: generalize the OVERNIGHT_PROGRESS.md stub trick above to ANY
    # brand-new Alembic migration file. Same root cause documented just above (this
    # model's udiff is unreliable synthesizing a whole new file from scratch - it
    # sometimes emits a hunk with no leading '+' on any body line, which aider parses
    # as an empty/no-op diff: no error text, no "Applied edit to ...", just silence;
    # the implement loop then sees AFTER_SHA==BEFORE_SHA and, if the model didn't also
    # ask for a new file to justify another attempt, gives up right there). Confirmed
    # live: iptv_apps item_hash 2c43352a (iptv-backend/alembic/versions/
    # 0007_active_stream_sessions.py, a T2 recovered sub-item) hit this exact silent
    # no-op 4 times in a row (2026-09-29 10:48-11:36 CDT, ~50-90s each, fail_reason
    # comes back "unknown" because no explicit aider error string exists to classify
    # it against) - one attempt even correctly loaded stream_session.py and matched
    # the real ActiveStreamSession model's columns, and still never landed because the
    # diff body had no '+' prefixes. Same fix as OVERNIGHT_PROGRESS.md above: stub the
    # target file first (a syntactically-valid placeholder that the implement step
    # immediately overwrites - never the final content) so aider only ever has to EDIT
    # an existing file, which it does reliably. Scoped tight: only fires when the path
    # doesn't already exist on disk, so it can never clobber a real migration; reuses
    # the $_ovn_top_progress_item peek the delete-hint fix above already established
    # for ongoing-lane visibility (their $prompt is a fixed generic wrapper that never
    # names the file itself, so the plain $prompt text alone would miss this exact
    # case the same way the delete-hint blind spot did).
    _ovn_new_migration_file="$(printf '%s\n%s' "$prompt" "${_ovn_top_progress_item:-}" | grep -oE '[A-Za-z0-9_./-]*alembic/versions/[A-Za-z0-9_]+\.py' | head -1)"
    if [ -n "$_ovn_new_migration_file" ] && [ ! -f "$_ovn_new_migration_file" ]; then
      mkdir -p "$(dirname "$_ovn_new_migration_file")"
      cat > "$_ovn_new_migration_file" <<'STUB'
"""Placeholder - the implement step fills in revision/down_revision/upgrade/downgrade."""
STUB
      git add "$_ovn_new_migration_file"
      git commit -m "chore: stub new Alembic migration file before implement (new-file udiff is unreliable)" --quiet
    fi

    # 2026-09-29 FOLLOW-UP FIX (gap in the Alembic-only stub above): the SAME
    # root-cause udiff weakness (a brand-new file's hunk body comes back with
    # no leading '+' on any line - sometimes bulleted prose instead of a real
    # diff - so aider silently no-ops: no error text, no "Applied edit to
    # ...", fail_reason "unknown") is not migration-specific. It's inherent
    # to this model synthesizing ANY whole new file from scratch. Confirmed
    # live on xlite just 19 minutes after the Alembic fix above shipped
    # (2026-09-29 12:07:59 CDT -> 12:26:51 CDT): item_hash 25c1a4b2 asked for
    # a brand-new scripts/mission/mission_directive.gd and hit the identical
    # signature (bulleted hunk body, zero '+' prefixes, CREDITED=0, 45s, 316
    # tokens received) - a different repo AND a different file type than the
    # Alembic case, proving the narrow alembic/versions/ scope was a real gap
    # in the fix, not a fix for the underlying weakness. Generalizes the same
    # stub-before-implement trick to this fleet's other common source
    # extensions (mirrors the set ovn_recover_parked.sh's own layout scan
    # already treats as "real source": gd/py/ts/tsx/vue, plus kt/swift for
    # the mobile repos). Still gated on the file NOT already existing, so it
    # can never clobber real content - identical safety property to the two
    # stubs above. Runs after the Alembic-specific block so an Alembic path
    # already stubbed by it is simply skipped here (file now exists).
    # r11 (package stub): the guarded picker replaces the bare grep (no right boundary: '.kts' -> '.kt' committed a junk build.gradle.kt on prod main; no history,
    # scope or "does not exist" check: xlite scripts/battle/save_manager.gd was re-created 3x after it was deleted, red HEAD for 6h). It still returns only the
    # FIRST source path of prompt + top item, and refuses (stubs nothing) when a guard fires. OVN_STUB_GUARDS=off (or the helper absent) = the legacy extraction below.
    if [ "${OVN_STUB_GUARDS:-on}" = off ] || [ ! -f "$SCRIPT_DIR/scripts/ovn_stub_guard.py" ]; then   # helper absent (partial deploy / minimal test tree) = the legacy extraction, as every other guard here
      _ovn_new_source_file="$(printf '%s\n%s' "$prompt" "${_ovn_top_progress_item:-}" | grep -oE '[A-Za-z0-9_./-]+\.(gd|py|ts|tsx|vue|kt|swift)' | head -1)"
    else
      _ovn_stub_pk="$(printf '%s\n%s' "$prompt" "${_ovn_top_progress_item:-}" | ovn_stub_pick "$PWD")"
      _ovn_new_source_file=""
      case "$_ovn_stub_pk" in
        PICK$'\t'*) _ovn_new_source_file="${_ovn_stub_pk#PICK$'\t'}" ;;
        SKIP$'\t'*)   # the scout truncates $task_log later in the cycle, so the refusal is ALSO kept in the sidecar logs/stub_guard.log
          echo "--- stub-guard: NOT stubbing (${_ovn_stub_pk#SKIP$'\t'}) ---" | tr '\t' ' ' >> "$task_log"
          echo "[$(date '+%F %T')] $(basename "$repo") ${id:-?}: stub-guard: NOT stubbing (${_ovn_stub_pk#SKIP$'\t'})" | tr '\t' ' ' >> "$SCRIPT_DIR/logs/stub_guard.log" 2>/dev/null || true ;;
      esac
    fi
    # h13 (2026-10-04): never stub the target of a DELETE item. The file is MISSING because an earlier commit already deleted it; re-creating a
    # placeholder made the item look doable again (stub -> delete executor `git rm` -> or a flail) instead of being recognised as already done
    # (xlite scripts/battle/elevation.gd: 6 cycles). A delete item = the item's own `VERIFY: test ! -f <file>`, or "<file> - Delete/Remove ...".
    _ovn_stub_is_delete=0
    if [ -n "$_ovn_new_source_file" ]; then
      _ovn_stub_txt="$(printf '%s\n%s' "$prompt" "${_ovn_top_progress_item:-}")"
      _ovn_stub_esc="$(printf '%s' "$_ovn_new_source_file" | sed 's/[][\.*^$/]/\\&/g')"
      if printf '%s' "$_ovn_stub_txt" | grep -qF -- "test ! -f ${_ovn_new_source_file}" \
         || printf '%s' "$_ovn_stub_txt" | grep -qiE -- "${_ovn_stub_esc}\`?[[:space:]]*(—|-|–)[[:space:]]*(delete|remove)\b"; then
        _ovn_stub_is_delete=1
      fi
    fi
    if [ -n "$_ovn_new_source_file" ] && [ ! -f "$_ovn_new_source_file" ] && [ "$_ovn_stub_is_delete" = 0 ]; then
      mkdir -p "$(dirname "$_ovn_new_source_file")"
      # 2026-09-30 FIX: a comment-only stub is NOT valid for every file type, and this stub is
      # COMMITTED - so if the implement step does not fill it, the broken file stays on the branch
      # and poisons every later commit in that repo. Confirmed live on gitlark: a comment-only
      # web/.../TemporalNavigation.test.ts made vitest fail with "No test suite found", so every
      # commit (any item) was judged to have "broken a previously-green test" and reverted - 14
      # reverts / ~35 min in 4 hours from that ONE file. CONFIRMED hazard: only the vitest/jest
      # test-file case. The *.ts/*.tsx (`export {}`) and *.vue (minimal template) stubs below are
      # DEFENSIVE and UNOBSERVED: in gitlark a comment-only .ts and .vue added 0 vue-tsc errors
      # (measured, baseline 10 = 10), but a comment-only .vue would fail `vite build` once something
      # imports it and a comment-only .ts errors under isolatedModules in repos that enable it, so
      # making every stub a valid module costs nothing. (.py/.gd/.kt/.swift comment-only files are
      # valid and stay as they were.) The "Placeholder - the implement step fills this in" marker is
      # kept in all of them so leftovers stay greppable. Test-file patterns must precede plain *.ts.
      case "$_ovn_new_source_file" in
        *.py) _ovn_stub_comment='"""Placeholder - the implement step fills this in."""' ;;
        *.gd) _ovn_stub_comment='# Placeholder - the implement step fills this in.' ;;
        *.test.ts|*.test.tsx|*.spec.ts|*.spec.tsx)
          _ovn_stub_comment="// Placeholder - the implement step fills this in."$'\n'"import { describe, it } from 'vitest'"$'\n\n'"describe.skip('placeholder until the implement step fills it in', () => {"$'\n'"  it('placeholder', () => {})"$'\n'"})" ;;
        *.ts|*.tsx) _ovn_stub_comment="// Placeholder - the implement step fills this in."$'\n'"export {}" ;;
        *.kt|*.swift) _ovn_stub_comment='// Placeholder - the implement step fills this in.' ;;
        *.vue) _ovn_stub_comment="<template><div /></template>"$'\n'"<!-- Placeholder - the implement step fills this in. -->" ;;
        *) _ovn_stub_comment='' ;;
      esac
      printf '%s\n' "$_ovn_stub_comment" > "$_ovn_new_source_file"
      _ovn_stub_pre="$(git rev-parse HEAD 2>/dev/null)"
      git add "$_ovn_new_source_file"
      git commit -m "chore: stub new source file before implement (new-file udiff is unreliable)" --quiet
      _ovn_stub_commit="$(git rev-parse HEAD 2>/dev/null)"; _ovn_stub_repo="$PWD"; _ovn_stub_path="$_ovn_new_source_file"   # r11: remembered for the EXIT-trap undo
      [ "$_ovn_stub_commit" != "$_ovn_stub_pre" ] || _ovn_stub_path=""
    fi

    # >>> SELF-HEAL-BEGIN
    # 2026-09-30 SELF-HEAL: repair any placeholder-only vitest/jest test file that is ALREADY committed
    # (by an older run, or one that slipped out before the stub content above was fixed). An empty test
    # file fails the whole suite ("No test suite found"), which makes every later commit in the repo
    # look like it broke a previously-green test (gitlark 2026-09-30: 14 reverts in 4 hours; a second
    # such stub appeared 4 minutes after the first was repaired, from an in-flight cycle still running
    # the old code). Fixing the generator is not enough on its own, so heal the repo state too. Only a
    # file whose every non-blank line is a // comment AND that carries our marker is touched - a real
    # test, or a comment-only file we did not create, is never modified. Cheap: one git ls-files.
    _ovn_healed=0
    while IFS= read -r _ovn_sf; do
      [ -n "$_ovn_sf" ] && [ -f "$_ovn_sf" ] || continue
      if ! grep -qvE '^[[:space:]]*(//.*)?$' "$_ovn_sf" && grep -q 'Placeholder - the implement step fills this in' "$_ovn_sf"; then
        printf '%s\n' "// Placeholder - the implement step fills this in." "import { describe, it } from 'vitest'" "" \
          "describe.skip('placeholder until the implement step fills it in', () => {" "  it('placeholder', () => {})" "})" > "$_ovn_sf"
        git add "$_ovn_sf"
        _ovn_healed=$((_ovn_healed + 1))
      fi
    done < <(git ls-files '*.test.ts' '*.test.tsx' '*.spec.ts' '*.spec.tsx' 2>/dev/null)
    if [ "$_ovn_healed" -gt 0 ]; then
      git commit -q -m "chore: make ${_ovn_healed} placeholder-only test file(s) a valid skipped suite (an empty vitest file fails the whole suite)" >/dev/null 2>&1
      echo "--- self-heal: repaired ${_ovn_healed} placeholder-only test stub(s) ---" >> "${task_log:-/dev/null}"
    fi
    # <<< SELF-HEAL-END

    BEFORE_SHA="$(git rev-parse HEAD)"

    # OVERNIGHT_PROGRESS.md is always pre-loaded, not counted against
    # max_files - it's the queue's own bookkeeping doc (typically 1-2KB) and
    # was previously never actually added to the chat (excluded from
    # scan_for_new_files as a .md file), meaning the model edited it "blind"
    # without ever seeing its real current content - the likely cause of the
    # duplicate "Next Steps" sections found in iptv_apps and
    # test-automation-agent (2026-08-13).
    #
    # Read-only for the scout pass, editable only for implement (2026-08-15
    # hardening): scout's only job is to reply with a file list - it never
    # needs to WRITE to this doc. Live logs showed the model repeatedly
    # opening implement attempts by re-diffing the entire Next Steps list
    # back into its own response before ever touching real code, burning
    # most of the 600s budget on pure restatement despite an explicit prompt
    # instruction not to. Giving edit access only where it's actually needed
    # removes the affordance instead of just asking nicely not to use it -
    # the same lesson as the scout --no-auto-commits fix.
    # 2026-08-25 Tier-1 (deterministic bookkeeping): the doc is now READ-ONLY to
    # the model in BOTH passes. The runner owns every edit (update_progress.py,
    # applied from DONE:/DECISION:/NEW: trailers in the commit message after a
    # verified push) — so the model can no longer duplicate headers, re-add done
    # items, renumber wrong, or burn its budget on doc surgery. PROGRESS_FILE_ARGS
    # is kept (empty) so any remaining reference expands to nothing safely.
    PROGRESS_READ_ARGS=()
    PROGRESS_FILE_ARGS=()
    # Pre-cycle sanitizer (2026-08-30): retire unchecked items that name NO
    # file - the scout's file-loading loop cannot act on them, so they block
    # every cycle (no-op(BLOCKED), the dominant no-op class). Deterministic;
    # runs BEFORE the scout picks an item. Commits so the retirement sticks.
    if [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/scripts/ovn_retire_vague.py" ]; then
      _RV="$(ovn_hto 60 retire_vague python3 "$SCRIPT_DIR/scripts/ovn_retire_vague.py" OVERNIGHT_PROGRESS.md 2>>"$task_log" | grep -E "retired [1-9]" || true)"
      if [ -n "$_RV" ] && ! git diff --quiet -- OVERNIGHT_PROGRESS.md 2>/dev/null; then
        echo "--- sanitizer: ${_RV} ---" >> "$task_log"
        git add OVERNIGHT_PROGRESS.md
        git commit -m "chore(queue): retire vague no-file items (auto-sanitizer)" --quiet 2>>"$task_log" || true
      fi
    fi

    # Q2 VERIFY lint (2026-11-10, SHADOW ONLY): log open items whose VERIFY cannot pass for a reason unrelated to the work (multi-line grep literal, test path under a subdir,
    # full-project tsc over a nonzero baseline, pytest ::name that does not exist). Appends to state/verify_lint.jsonl; never edits or drops an item. OVN_VERIFY_LINT=off disables.
    if [ "${OVN_VERIFY_LINT:-shadow}" != off ] && [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/ovn_verify_lint.py" ]; then
      ovn_hto 60 verify_lint2 python3 "$SCRIPT_DIR/ovn_verify_lint.py" shadow OVERNIGHT_PROGRESS.md --repo-root "$PWD" --repo "$(basename "$PWD")" --state "${STATE_DIR:-${OVN_STATE_DIR:-$SCRIPT_DIR/state}}" >/dev/null 2>&1 || true
    fi

    # q-verify-shapes (2026-11-18): item HAZARD guard, SHADOW by default. An open item that tells the worker to replace the ENTIRE test file / delete ALL existing tests (the recovery decomposer's
    # 'replace the entire file with a trivial test' steps) is logged as 'would-refuse delete-all-tests' in state/item_hazards.log; OVN_ITEM_HAZARD=enforce retires the (unparked) line like a
    # dead-path item, off disables. Never raises into the cycle (ovn_hto cap + || true).
    if [ "${OVN_ITEM_HAZARD:-shadow}" != off ] && [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/ovn_item_hazards.py" ]; then
      _IH="$(ovn_hto 60 item_hazard python3 "$SCRIPT_DIR/ovn_item_hazards.py" scan OVERNIGHT_PROGRESS.md --repo "$(basename "$PWD")" --state "${STATE_DIR:-${OVN_STATE_DIR:-$SCRIPT_DIR/state}}" 2>>"$task_log" | grep -E "retired [1-9]" || true)"
      if [ -n "$_IH" ] && ! git diff --quiet -- OVERNIGHT_PROGRESS.md 2>/dev/null; then
        echo "--- sanitizer: ${_IH} ---" >> "$task_log"
        git add OVERNIGHT_PROGRESS.md
        git commit -m "chore(queue): retire items that would delete all existing tests (hazard guard)" --quiet 2>>"$task_log" || true
      fi
    fi

    # q-oracle-park (2026-11-24): TEST-FIRST-MISSING-SOURCE guard, SHADOW ONLY. An open test step whose source module does not exist in the tree and is created by no earlier open step of
    # its [feat:] group (iptv_apps now-playing loader: 7 cycles of TS2307 reverts) is logged to state/test_first_source_shadow.log and as a 'TEST-FIRST-MISSING-SOURCE' line in this task log.
    # Never edits an item; OVN_TEST_FIRST_SOURCE=off disables; ovn_hto cap + || true keep it out of the cycle's way.
    if [ "${OVN_TEST_FIRST_SOURCE:-shadow}" != off ] && [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/ovn_test_first_source.py" ]; then
      ovn_hto 30 test_first_source python3 "$SCRIPT_DIR/ovn_test_first_source.py" scan OVERNIGHT_PROGRESS.md --root "$PWD" --repo "$(basename "$PWD")" --state "${STATE_DIR:-${OVN_STATE_DIR:-$SCRIPT_DIR/state}}" >>"$task_log" 2>&1 || true
    fi

    # Fold a "create migration" item into its model-column sibling (2026-10-02, harness Y1): the alembic autogen hook generates the migration in
    # the same step that edits the model, so a separate migration item can only fork the chain. See scripts/ovn_fold_migration_items.py.
    if [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/scripts/ovn_fold_migration_items.py" ]; then
      _FM="$(ovn_hto 60 fold_migration python3 "$SCRIPT_DIR/scripts/ovn_fold_migration_items.py" OVERNIGHT_PROGRESS.md "$PWD" "$(basename "$PWD")" 2>>"$task_log" | grep -E 'folded [1-9]' || true)"
      if [ -n "$_FM" ] && ! git diff --quiet -- OVERNIGHT_PROGRESS.md 2>/dev/null; then
        echo "--- sanitizer: ${_FM} migration item(s) folded into the model item (autogen hook creates the migration) ---" >> "$task_log"
        git add OVERNIGHT_PROGRESS.md
        git commit -m "chore(queue): fold migration item into its model-column sibling (autogen hook creates it)" --quiet 2>>"$task_log" || true
      fi
    fi

    # Self-generation low-water-mark (Option C, 2026-08-30): when a repo is
    # running low on genuine work, deterministically generate SAFE mechanical
    # items ($0, no LLM, no hallucination) so it doesn't idle/no-op. Backstops
    # the periodic Claude refills. Only safe patterns (bare-except, rel=noopener,
    # __repr__ -> str, __init__ -> None); the no-new-red gate catches any miss.
    if [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/scripts/ovn_generate_items.py" ]; then
      _DOABLE="$(grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE 'HUMAN-ONLY|human/|AUTO-SKIP|BLOCKED ITEM|\(retired-|\[CLAUDE\]' | wc -l | tr -d ' ')"
      if [ "${_DOABLE:-9}" -le 3 ]; then
        _GEN="$(ovn_hto 120 generate_items python3 "$SCRIPT_DIR/scripts/ovn_generate_items.py" . 12 2>>"$task_log")"
        if echo "$_GEN" | grep -qE 'GENERATED=[1-9]'; then
          echo "--- self-gen: $_GEN (repo low on work, deterministic top-up) ---" >> "$task_log"
          git add OVERNIGHT_PROGRESS.md
          git commit -q -m "chore(queue): auto-generate safe mechanical items (self-generation, repo was low)" 2>>"$task_log" || true
        fi
      fi
    fi

    # Exhausted-repo skip (2026-08-31): after self-gen has had its chance, if the
    # repo has NO doable items left, skip the scout+implement entirely instead of
    # feeding the model an empty backlog it can only no-op on. An exhausted repo
    # (mechanically drained, or unverifiable-only like xlite gdscript that self-gen
    # cannot refill) should not burn a cycle + tokens on a guaranteed no-op; it
    # resumes automatically once it has work again. Reported as skip(exhausted),
    # tracked apart from real "faced work, did not land" no-ops.
    if [ -f "OVERNIGHT_PROGRESS.md" ]; then
      _DOABLE_NOW="$(grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE 'HUMAN-ONLY|human/|AUTO-SKIP|BLOCKED ITEM|\(retired-|\[CLAUDE\]' | wc -l | tr -d ' ')"
      # INLINE LOW-WATER REFILL (2026-09-30): the pull from backlog/<repo>.md into this queue used to run ONLY (a) in fleet_autofix, which needs
      # the same run.lock this function runs under, and (b) once at the END of a pass. A pass can now last 100+ minutes (one staged T3+ item has
      # a multi-hour watchdog), so a repo that drained early in the pass sat at 0 doable with 10+ items waiting in its backlog (test-automation-
      # agent: 3 "skip(exhausted)" cycles in 3h). Refill THIS repo right here, under the lock we already hold. Bounded (90s), never fatal.
      # OVN_INLINE_REFILL=0 disables.
      if [ "${_DOABLE_NOW:-1}" -le 3 ] && [ "${OVN_INLINE_REFILL:-1}" != "0" ] && [ -f "$SCRIPT_DIR/queue_refill.sh" ]; then
        echo "--- inline refill: only ${_DOABLE_NOW} doable item(s) left in $(basename "$PWD") - pulling from its backlog ---" >> "$task_log"
        MIN_DOABLE=15 timeout 90 bash "$SCRIPT_DIR/queue_refill.sh" "$(basename "$PWD")" >> "$SCRIPT_DIR/logs/queue_refill.log" 2>&1 || true
        _DOABLE_NOW="$(grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE 'HUMAN-ONLY|human/|AUTO-SKIP|BLOCKED ITEM|\(retired-|\[CLAUDE\]' | wc -l | tr -d ' ')"
        echo "--- inline refill done: ${_DOABLE_NOW} doable ---" >> "$task_log"
        # 2026-10-13 (n3-qwen-research): still <= 3 doable after the refill => the backlog is empty too: start the exploratory researcher before the lane actually runs dry ('low' mode re-checks the backlog)
        if [ "${_DOABLE_NOW:-1}" -le 3 ] && declare -F ovn_qwen_explore_kick >/dev/null 2>&1; then ovn_qwen_explore_kick "$(basename "$PWD")" "$STATE_DIR" "$SCRIPT_DIR" low || true; fi
      fi
      _DX_RR=""; _DX_RR_DONE=""   # per-cycle cache of the exhausted check's re-route lookup (keyed by this cycle's task_log, so a stale value from an earlier cycle is never reused)
      if [ "${_DOABLE_NOW:-1}" -eq 0 ]; then
        # 2026-10-10 (docexec, BX-01): with the doc executor ON a lane whose only open items are gd-missing-doc gaps parked 'AUTO-SKIP after N credit refusals' is not exhausted:
        # the DOC-EXECUTOR block below offers them to the deterministic executor (ovn_doc_reroute_item prints nothing in shadow/off, so those modes behave exactly as before).
        # (round 3: the result is kept in _DX_RR so the DOC-EXECUTOR block below reuses it instead of running `check` over the parked lines a second time in the same cycle)
        if declare -F ovn_doc_reroute_item >/dev/null 2>&1 && _DX_RR="$(ovn_doc_reroute_item "$SCRIPT_DIR" "$PWD" "$id" 2>/dev/null)" && _DX_RR_DONE="$task_log" && [ -n "$_DX_RR" ]; then
          echo "--- 0 doable items, but parked gd-missing-doc gap(s) are re-routable to the doc executor (mode=on) - not skipping ---" >> "$task_log"
        else
          echo "--- skip: 0 doable items (exhausted; resumes when refilled) ---" >> "$task_log"
          echo "skip(exhausted)"
          return
        fi
      fi
    fi

    # HIGHER-TIER SUB-FLOW (inline, 2026-09-08): if this repo has a doable T3+ item, hand it
    # to the multi-stage runner (decompose -> per-step aider+gate -> independent verify) RIGHT HERE in
    # the fleet's own serial slot. Because we ARE the fleet and already hold the GPU, no pause/dedicate
    # is needed (OVN_STAGE_DEDICATE=0) — there is structurally NOTHING to contend with, so higher-tier
    # items can never be timed out by a concurrent fleet aider. This REPLACES the old separate paused
    # sweep: same queue, one serial loop, tier just selects the flow. Lower-tier items fall through to
    # the normal scout+implement below. The runner auto-picks its own T3+ item (preferring python,
    # falling back to anything else including godot — see ovn_stage_runner.sh's 2026-09-14 note) and
    # checks it off. godot's own former exclusion here was removed the same day, same reasoning.
    if [ "${OVN_INLINE_STAGE:-1}" = 1 ] && [ -f "OVERNIGHT_PROGRESS.md" ] \
       && grep -E '^- \[ \] ' OVERNIGHT_PROGRESS.md 2>/dev/null \
          | grep -vE 'AUTO-SKIP|HUMAN-ONLY|BLOCKED' | ovn_bug_first_order | grep -qE '\[T[345]\]|·T[345]·'; then   # 2026-10-02: lane focus - while a manual bug is open only ITS tier decides
      echo "--- higher-tier sub-flow (inline in fleet slot; no pause, no contention) ---" >> "$task_log"
      _STAGE_OUT="$(mktemp)"
      # 2026-10-21 (P4): the inline stage path never wrote a head_before marker at all; record the base the stage run starts from (repo HEAD at launch).
      ovn_hb_write "$task_log" "$(git -C "$repo" rev-parse -q --verify HEAD 2>/dev/null)"
      # 2026-09-16 FIX (round 2): this outer `timeout` used to be 1500s, SHORTER than
      # ovn_stage_runner.sh's own internal OVN_STAGE_HARD_TIMEOUT hard-watchdog. The two disagreeing
      # on who kills first is not academic — plain `timeout N cmd` only SIGTERMs the direct child
      # (bash ovn_stage_runner.sh); it does NOT recursively signal grandchildren. So when a
      # legitimate decompose+steps+full-verify pass ran long (a full pytest suite on top of several
      # real aider calls easily clears 25 minutes), THIS outer timeout fired first, SIGTERMing the
      # wrapper script — whose `trap cleanup EXIT` immediately `git worktree remove --force`d the
      # temp worktree — while the still-running pytest full-verify subprocess (a grandchild, never
      # signaled) kept executing against a directory that had just been deleted out from under it,
      # crashing with FileNotFoundError near the end of an otherwise-passing run. Confirmed live via
      # state/stage_runs/iptv_apps-*.verify.log: a 98%-through pytest run died on
      # `os.chdir(session.startpath)` because /tmp/stage-iptv_apps.XXXX was already gone. Because
      # that failure looks identical to "verify genuinely failed," every one of the item's real,
      # good step-level work got discarded and the item re-escalated/re-attempted from scratch —
      # inflating no-op counts and undercounting tokens for otherwise-successful attempts. First
      # fix bumped this to 2100s to clear the OLD fixed 2000s inner watchdog. Round 2 (same day):
      # ovn_stage_runner.sh's inner watchdog is now DYNAMIC (rearmed post-decompose to a budget
      # scaled by how many steps + repair rounds the item actually needs), capped at an absolute
      # ceiling (OVN_STAGE_HARD_TIMEOUT, raised 2000->12600s/3.5h — a multi-step item with repair
      # rounds can legitimately need far more than 2000s; see that file's own comment for the exact
      # budget formula). This outer timeout must stay above THAT ceiling, not the old fixed value,
      # so ovn_stage_runner.sh's own whole-descendant-tree-killing watchdog is always what actually
      # fires — this one stays a last-resort backstop that should essentially never trigger.
      ( cd "$SCRIPT_DIR" && OVN_STAGE_DEDICATE=0 OVN_STAGE_OUTCOME_BY_CALLER=1 timeout 12900 bash ovn_stage_runner.sh "$(basename "$repo")" ) > "$_STAGE_OUT" 2>&1
      cat "$_STAGE_OUT" >> "$task_log"
      # 2026-09-09 FIX: this used to unconditionally echo "stage(higher-tier)" regardless of what
      # the stage runner actually did. That string matches none of record_outcome's known status
      # prefixes, so it fell through to the catch-all `*) cls=landed` case - EVERY inline higher-tier
      # attempt was counted as a land, inflating the T3+ "land rate" to ~95% when the stage runner's
      # own summary events showed the real rate was ~15-20% (state/stage_runs/*.jsonl: verified=True
      # only ~20% of runs). Read that repo's most recent stage-runs summary and classify honestly.
      #
      # 2026-09-15 FIX (same bug class, different direction): that "most recent summary" lookup
      # doesn't verify the stage runner actually DID anything just now. If it exited early — "no
      # doable T3+ item found" (queue genuinely drained) or "another stage runner holds the lock"
      # (contention) — NO new file is written, so this falls back to re-reading whatever OLD
      # summary file happens to be newest and reports ITS outcome as if it just happened. Confirmed
      # live: xlite drained its real T3+ godot backlog after one legitimate escalation, then 19
      # consecutive "no doable item" cycles overnight all got mis-recorded as fresh
      # no-op(stage-unverified) godot failures — looked like the fleet failing at godot 19 times
      # when it had correctly stopped trying because there was nothing left to try. Check the
      # THIS-INVOCATION-ONLY output (not the stale cross-cycle file) for the early-exit phrases
      # first, and report the honest "nothing happened" status instead of borrowing an old
      # attempt's fate.
      if grep -qE 'no doable T3\+ item found|another stage runner holds the lock|decompose produced no steps' "$_STAGE_OUT"; then
        rm -f "$_STAGE_OUT"
        # 2026-09-25 FIX: "decompose produced no steps" (decompose_failed) now falls through
        # here too - a repo whose T3-5 backlog is all too-hard-to-decompose items (xlite: 5 T5
        # items, 12h, 0 landed of any tier) had every cycle consumed by this guaranteed-
        # unproductive attempt. See ovn_stage_runner.sh's 2026-09-15 comment for the
        # "still-open gap" this closes.
        # 2026-09-24 FIX: this used to `return` here unconditionally, ending the WHOLE cycle -
        # even though the comment atop this block says "Lower-tier items fall through to the
        # normal scout+implement below." That fall-through never actually happened once this
        # branch was entered. Confirmed live: xlite's only T3+/T4 items all targeted a GUT test
        # file (tests/test_burst_fire_hit_percent_needed.gd), which ovn_stage_runner.sh's own
        # item-picker deliberately excludes (a separate, correct rule - decompose cannot author
        # GUT tests, see that file's 2026-09-15 comment) - so this branch fired EVERY cycle and
        # returned, even though a perfectly good, genuinely-doable T1 item
        # (tests/test_manhattan.gd deletion) sat unclaimed in the same queue the whole time.
        # 55 skip(exhausted) cycles on xlite in a single 24h window, confirmed via
        # state/outcomes.jsonl, zero landed/noop/reverted activity that whole day. Now genuinely
        # falls through to the scout+implement flow below instead of returning.
        echo "--- higher-tier sub-flow found nothing doable — falling through to scout+implement for any remaining T1/T2 work ---" >> "$task_log"
      else
        rm -f "$_STAGE_OUT"
        # 2026-09-16 FIX: every staged item's real token spend was being recorded as 0, success OR
        # failure. Root cause: each step's aider call writes to its own per-step log file
        # (state/stage_runs/<repo>-<run>-sN.log), never to the stdout this function captures into
        # $task_log — so record_outcome()'s "Tokens: X sent, Y received" grep against $task_log had
        # nothing to find for ANY staged attempt. The real per-step tokens were never lost, just
        # never surfaced here: ovn_stage_runner.sh's own per-step jlog line already records
        # tokens_sent/tokens_recv for every attempt (pass or fail) the moment it happens, well
        # before the run's ultimate outcome is known — so summing them from the run's own jsonl
        # (the same file $_STAGE_SUMMARY below already locates) gives the real total even for a
        # run that failed, timed out, or was killed mid-step, not just a clean full pass. Appending
        # in record_outcome's own expected "Tokens: X sent, Y received" text format means zero
        # changes needed there — it already parses this out of $task_log.
        _STAGE_JSONL="$(ls -t "$SCRIPT_DIR"/state/stage_runs/"$(basename "$repo")"-*.jsonl 2>/dev/null | head -1)"
        if [ -n "$_STAGE_JSONL" ] && [ -f "$_STAGE_JSONL" ]; then
          _stage_ts="$(jq -s '[.[].tokens_sent // 0] | add' "$_STAGE_JSONL" 2>/dev/null)"; _stage_ts="${_stage_ts:-0}"
          _stage_tr="$(jq -s '[.[].tokens_recv // 0] | add' "$_STAGE_JSONL" 2>/dev/null)"; _stage_tr="${_stage_tr:-0}"
          echo "Tokens: ${_stage_ts} sent, ${_stage_tr} received (summed across all per-step attempts in this staged run, including failed/timed-out steps)" >> "$task_log"
        fi
        _STAGE_SUMMARY="$(printf '%s' "$_STAGE_JSONL" | xargs -r grep '"event":"summary"' | tail -1)"
        _STAGE_PUSHED="$(printf '%s' "$_STAGE_SUMMARY" | grep -oE '"commits_pushed":[0-9]+' | grep -oE '[0-9]+$')"
        # 2026-09-20 FIX: ovn_stats.py's by-language/type pass-rate breakdown reads
        # state/task_stats.log, which cycle_notify.sh only ever populates for the BASIC
        # scout+implement flow (it needs a matching state/cycle_summary.log line, which this
        # higher-tier inline sub-flow never writes — it returns straight out of this function,
        # well before the code further down in this file that appends to cycle_summary.log).
        # Confirmed live: shrike-monitor/xlite showed "no queue activity recorded" in
        # ovn_stats.py despite 100% of their real recent work going through THIS path (their
        # raw digest counts were fine — cycle_notify.sh's np/nf/nr/nn/ne tally already reads the
        # report table directly — only the classified per-language/type view was blind). The
        # stage runner's own per-run jsonl already has everything needed (repo, tier, item text
        # with an embedded target file + a cat: tag) without needing cycle_summary.log at all.
        _stage_item="$(printf '%s' "$_STAGE_JSONL" | xargs -r grep -m1 '"event":"decomposed"' | grep -oE '"item":"[^"]*"' | sed -E 's/^"item":"//; s/"$//')"
        _stage_file="$(printf '%s' "$_stage_item" | grep -oE '[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}' | grep -vE '\.md$' | head -1)"
        _stage_tag="$(ovn_hto 60 classify python3 "$SCRIPT_DIR/scripts/ovn_classify.py" --tag "${_stage_item:-$_stage_file}" 2>/dev/null || echo '{?}')"
        # 2026-10-09 (harness-credit-integrity item 8): the stage runner picks ITS OWN item (not the top-of-file one record_outcome / ovn_item_guard.sh resolve),
        # so a stage cycle used to be billed to whatever item happened to be on top. Record which item the runner actually decomposed (full text from the journal,
        # JSON-decoded) as 'stage-item-hash <md5>' + 'stage-item-line <text>'; record_outcome() and ovn_item_guard.sh bill THAT item. OVN_STAGE_BILLING=off disables.
        if [ "${OVN_STAGE_BILLING:-on}" != off ] && [ -n "$_STAGE_JSONL" ] && [ -f "$_STAGE_JSONL" ] && command -v ovn_item_hash >/dev/null 2>&1; then
          _stage_item_full="$(jq -r 'select(.event=="decomposed") | .item' "$_STAGE_JSONL" 2>/dev/null | head -1)"
          if [ -n "$_stage_item_full" ]; then
            echo "stage-item-hash $(ovn_item_hash "$_stage_item_full")" >> "$task_log"
            echo "stage-item-line $(printf '%s' "$_stage_item_full" | tr '\n\r' '  ')" >> "$task_log"
          fi
        fi
        # 2026-10-18 (D2): the stage runner settled the item BEFORE any model call (OVN_STAGE_PRECREDIT=enforce: its own VERIFY already passed on the pristine tree, or a sibling owns the test).
        # That is a benign already-done verdict (no landing, no flail), not a 'stage-unverified' failure.
        _stage_pc=0; [ -n "$_STAGE_JSONL" ] && grep -q '"event":"precredit_applied"' "$_STAGE_JSONL" 2>/dev/null && _stage_pc=1
        if [ "$_stage_pc" = 1 ]; then
          _stage_oc=noop:done
        elif [ -n "$_STAGE_PUSHED" ] && [ "$_STAGE_PUSHED" -gt 0 ]; then
          _stage_oc=pass
        else
          _stage_oc=noop:flail
        fi
        mkdir -p "$SCRIPT_DIR/state" 2>/dev/null
        printf '%s\t%s\t%s\t%s\t%s\n' "$(date +%s)" "$(basename "$repo")" "$_stage_oc" "$_stage_tag" "${_stage_file:-?}" >> "$SCRIPT_DIR/state/task_stats.log"
        if [ "$_stage_pc" = 1 ]; then echo "no-op(ALREADY-DONE) stage(precredit)"; return; fi
        # 2026-10-15: each stage run is credited once (lib_stage_credit.sh). A re-read of an already-credited run is a no-op, not a second landing.
        if [ -n "$_STAGE_PUSHED" ] && [ "$_STAGE_PUSHED" -gt 0 ] && ovn_stage_credit_claim "$_STAGE_JSONL" "$SCRIPT_DIR/state/stage_credited.ledger"; then
          echo "pushed(tests:pass) stage(higher-tier)"
        else
          # 2026-10-02 (bugs-first review fix): when the runner itself counted/escalated a manual bug this cycle (bug_attempt journal event), tag the
          # status 'bug-handled' (the 'no-op(stage-unverified)' text stays, so classification/stats are unchanged): ovn_item_guard.sh then neither
          # double-counts the attempt nor re-resolves 'top' and bills the failure to an unrelated roadmap item once the bug is parked.
          # 2026-10-21 (P4, OVN_STAGE_FAILTAG, default ON since 2026-11-01 K4): one label hid 26 no-landing/no-verify runs and 28 failed-verify runs. The status text is unchanged; the
          # cause goes to a sidecar record_outcome reads for fail_reason (dominant step reason, or the classified verify log).
          _sft=""
          if [ "${OVN_STAGE_FAILTAG-on}" = on ] && [ -n "$_STAGE_JSONL" ]; then
            _sft="$(ovn_stage_fail_tag "$_STAGE_JSONL" "${_STAGE_JSONL%.jsonl}.verify.log" 2>/dev/null)"
            [ -n "$_sft" ] && printf '%s\n' "$_sft" > "$task_log.stagefr" 2>/dev/null
          fi
          # 2026-11-02 (outcomes F5, OVN_STAGE_FAILTAG_STATUS=off|shadow|on, default shadow): the cause tag also goes into the status text (bucket reports then show test-red/no-edit/timeout)
          if [ -n "$_STAGE_JSONL" ] && grep -q '"event":"bug_attempt"' "$_STAGE_JSONL" 2>/dev/null; then
            ovn_stage_status_cause "${_sft:-}" "no-op(stage-unverified) stage(higher-tier)"; echo " bug-handled"
          else
            ovn_stage_status_cause "${_sft:-}" "no-op(stage-unverified) stage(higher-tier)"; echo
          fi
        fi
        return
      fi
    fi

    # Re-capture BEFORE_SHA AFTER the sanitizer + self-gen maintenance commits
    # (2026-08-30 CRITICAL FIX): BEFORE_SHA was taken earlier, so every later
    # `git reset --hard "$BEFORE_SHA"` (scout-reset, residue-guard, red revert)
    # DISCARDED the freshly-generated/retired items - backlogs never refilled and
    # empty repos stayed empty forever (0 doable despite self-gen making 12).
    BEFORE_SHA="$(git rev-parse HEAD)"
    # 2026-10-18 (D4): the cycle's own base sha, read back by the main loop to attribute commits to the outcome row (first attempt wins: best-of-N resets to the same base).
    echo "--- ovn-head-before: ${BEFORE_SHA} ---" >> "${task_log:-/dev/null}"
    # 2026-10-21 (P4): the scout's `> "$task_log"` truncates the marker above (211/211 landed rows had head_before==""); the sidecar survives it.
    ovn_hb_write "${task_log:-}" "$BEFORE_SHA"

    # >>> DELETE-EXECUTOR-BEGIN
    # 2026-09-30: "Delete/Remove <file>" items can NEVER succeed as an LLM udiff job here ("'/dev/null' is not in the
    # subpath of ..."): measured ~43 min/day of dead cycles, one gitlark item attempted 57 times. For the ongoing-* lanes
    # (which work the top open progress item) do the deletion deterministically: scripts/ovn_delete_executor.py DECIDES
    # (conservative: whole-file phrasing, code file, not protected, tracked, non-generic name, zero other importers; a
    # dedicated test goes too only if the item names it), then git rm + the repo's FULL verification + credit + push.
    # Anything doubtful/red falls through to the normal path exactly as before (a failed executor attempt is remembered
    # in state/delete_exec_failed/<hash> so it is tried at most once per item). OVN_DELETE_EXECUTOR=off disables.
    case "$id" in
      ongoing-*)
        if [ "${OVN_DELETE_EXECUTOR:-on}" != "off" ] && [ -f "$SCRIPT_DIR/scripts/ovn_delete_executor.py" ] && [ -f "OVERNIGHT_PROGRESS.md" ]; then
          _de_item="$(grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1)"   # 2026-10-02: bugs-first order
          _de_hash="$(ovn_item_hash "$_de_item" 2>/dev/null)"
          if [ -n "$_de_item" ] && [ -n "$_de_hash" ] && [ ! -e "$SCRIPT_DIR/state/delete_exec_failed/$_de_hash" ]; then
            _de_out="$(timeout 60 python3 "$SCRIPT_DIR/scripts/ovn_delete_executor.py" check "$PWD" "$_de_item" 2>>"$task_log")"
            case "$_de_out" in
              OK*)
                _de_targets="$(printf '%s' "$_de_out" | cut -f2)"
                echo "--- DELETE-EXECUTOR: deterministic git rm of: ${_de_targets} ---" >> "$task_log"
                # shellcheck disable=SC2086
                # 2026-10-12 (uidcredit): post-delete check - a Godot sidecar (<path>.uid / <path>.import) that the target list missed is removed in the SAME commit
                if git rm -q -- $_de_targets >>"$task_log" 2>&1 && { ! declare -F ovn_delete_sidecars >/dev/null 2>&1 || ovn_delete_sidecars "$PWD" $_de_targets >>"$task_log" 2>&1; } && git commit -q -m "chore: remove dead file(s) ${_de_targets} (deterministic delete executor)" >>"$task_log" 2>&1; then
                  _de_v="$(run_repo_verification)"
                  if [ "$_de_v" = "pass" ]; then
                    _de_ln="$(grep -nF -- "$_de_item" OVERNIGHT_PROGRESS.md | head -1 | cut -d: -f1)"
                    if [ -n "$_de_ln" ]; then
                      sed -i "${_de_ln}s/^- \[ \] /- [x] (deleted by delete-executor, verified) /" OVERNIGHT_PROGRESS.md
                      declare -F ovn_credit_twins >/dev/null 2>&1 && ovn_credit_twins OVERNIGHT_PROGRESS.md "${_de_ln}" "$task_log"   # 2026-10-12 (uidcredit): identical open twins (OVN_TWIN_CREDIT, default on)
                      git add OVERNIGHT_PROGRESS.md
                      git commit -q -m "chore(queue): credit deterministic delete (${_de_targets})" -- OVERNIGHT_PROGRESS.md >>"$task_log" 2>&1
                    fi
                    if timeout 30 git push origin "$branch" --quiet 2>>"$task_log" || { timeout 30 git pull --rebase origin "$branch" >>"$task_log" 2>&1 && timeout 30 git push origin "$branch" --quiet 2>>"$task_log"; }; then
                      echo "--- DELETE-EXECUTOR: verified green and pushed ---" >> "$task_log"
                      echo "pushed(tests:pass) delete-executor"
                      return
                    fi
                    git rebase --abort >/dev/null 2>&1 || true
                    echo "--- DELETE-EXECUTOR: push failed after rebase-retry; resetting, normal path continues ---" >> "$task_log"
                  else
                    echo "--- DELETE-EXECUTOR: verification=${_de_v} (not pass) - reverting, normal path continues ---" >> "$task_log"
                  fi
                  git reset -q --hard "$BEFORE_SHA" >>"$task_log" 2>&1
                  if [ "$_de_v" != "skip" ]; then mkdir -p "$SCRIPT_DIR/state/delete_exec_failed" 2>/dev/null; : > "$SCRIPT_DIR/state/delete_exec_failed/$_de_hash"; fi
                else
                  git reset -q --hard "$BEFORE_SHA" >>"$task_log" 2>&1
                  echo "--- DELETE-EXECUTOR: git rm/commit failed - reset, normal path continues ---" >> "$task_log"
                fi
                ;;
              ALREADY-GONE*)
                # h13: the target is already absent (deleted by an earlier commit / the item's own VERIFY `test ! -f` passes): credit the item so it
                # leaves rotation and report the benign already-done status the guard/credit paths already understand (no model call, no flail).
                _de_gone="$(printf '%s' "$_de_out" | cut -f2)"
                _de_ln="$(grep -nF -- "$_de_item" OVERNIGHT_PROGRESS.md | head -1 | cut -d: -f1)"
                echo "--- DELETE-EXECUTOR: ${_de_gone} is already gone (deleted earlier / VERIFY test ! -f passes) - crediting the item ---" >> "$task_log"
                if [ -n "$_de_ln" ]; then
                  sed -i "${_de_ln}s/^- \[ \] /- [x] (already-done, target already deleted) /" OVERNIGHT_PROGRESS.md
                  declare -F ovn_credit_twins >/dev/null 2>&1 && ovn_credit_twins OVERNIGHT_PROGRESS.md "${_de_ln}" "$task_log"   # 2026-10-12 (uidcredit): identical open twins (OVN_TWIN_CREDIT, default on)
                  git add OVERNIGHT_PROGRESS.md
                  if git commit -q -m "chore(queue): credit already-deleted item (${_de_gone})" -- OVERNIGHT_PROGRESS.md >>"$task_log" 2>&1; then
                    timeout 30 git push origin "$branch" --quiet 2>>"$task_log" || { timeout 30 git pull --rebase origin "$branch" >>"$task_log" 2>&1 && timeout 30 git push origin "$branch" --quiet 2>>"$task_log"; } \
                      || { git rebase --abort >/dev/null 2>&1 || true; echo "--- DELETE-EXECUTOR: credit push failed; credit may be lost on next reset ---" >> "$task_log"; }
                  fi
                fi
                echo "no-op(ALREADY-DONE)"
                return
                ;;
              SKIP*) echo "--- delete-executor: ${_de_out#SKIP	} ---" >> "$task_log" ;;
            esac
          fi
        fi
        ;;
    esac
    # <<< DELETE-EXECUTOR-END

    # >>> DOC-EXECUTOR-BEGIN
    # 2026-10-09 (harness-credit-integrity item 12, contract only): ongoing-* lanes hand the top open item to scripts/ovn_doc_executor.py (built by supply-v2) when it exists:
    # `check` decides, `apply` edits the tree, ovn_executor_hook (lib_fixup.sh) commits, runs the repo verification + the item's own VERIFY, credits and pushes - any failure
    # resets and falls through to the normal path. OVN_DOC_EXECUTOR=off|shadow|on (default shadow: `check` only, logs 'would apply'). Absent script: skipped silently.
    case "$id" in
      ongoing-*)
        if [ "${OVN_DOC_EXECUTOR:-shadow}" != "off" ] && [ -f "$SCRIPT_DIR/scripts/ovn_doc_executor.py" ] && [ -f "OVERNIGHT_PROGRESS.md" ] && declare -F ovn_executor_hook >/dev/null 2>&1; then
          _dx_item="$(grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1)"
          # 2026-10-10 (docexec): no doable item => the parked gd-missing-doc gaps (ON mode only); every hook verdict is also appended to state/executor_shadow.log
          # (this task_log is truncated by the scout's `> "$task_log"` later in the cycle, which is why the shadow lines never survived)
          _DX_REROUTE=0
          # re-route is IDLE-ONLY (round 2): _DOABLE_NOW>0 means the normal path has work (the candidate filter above also drops HARD FILE BAN / any BLOCKED lines the exhausted count keeps), so never force skip(exhausted) then
          if [ -z "$_dx_item" ] && [ "${_DOABLE_NOW:-1}" -eq 0 ] && declare -F ovn_doc_reroute_item >/dev/null 2>&1; then
            if [ -n "${_DX_RR_DONE:-}" ] && [ "${_DX_RR_DONE:-}" = "$task_log" ]; then _dx_item="$_DX_RR"; else _dx_item="$(ovn_doc_reroute_item "$SCRIPT_DIR" "$PWD" "$id" 2>/dev/null)"; fi   # reuse the exhausted check's lookup (same cycle)
            [ -n "$_dx_item" ] && _DX_REROUTE=1
          fi
          if [ -z "$_dx_item" ]; then _dx_mode="$(ovn_executor_mode doc "$SCRIPT_DIR" "$PWD")"; [ "$_dx_mode" = off ] || ovn_executor_log "$SCRIPT_DIR" "$PWD" doc "$_dx_mode" no-candidate - "no open item to offer the executor" "$task_log"
          elif _dx_status="$(ovn_executor_hook doc "$SCRIPT_DIR" "$PWD" "$_dx_item" "$branch" "$task_log" "$BEFORE_SHA")"; then echo "$_dx_status"; return; fi
          if [ "$_DX_REROUTE" = 1 ]; then echo "--- doc executor did not land the parked gap; nothing doable left ---" >> "$task_log"; echo "skip(exhausted)"; return; fi
        fi
        ;;
    esac
    # <<< DOC-EXECUTOR-END

    # >>> RUFF-EXECUTOR-BEGIN
    # 2026-10-09 (item 12, contract only): same hook for scripts/ovn_ruff_fix_executor.py (built by xlite-godot-lane / supply-v2). OVN_RUFF_EXECUTOR=off|shadow|on (default shadow).
    case "$id" in
      ongoing-*)
        if [ "${OVN_RUFF_EXECUTOR:-shadow}" != "off" ] && [ -f "$SCRIPT_DIR/scripts/ovn_ruff_fix_executor.py" ] && [ -f "OVERNIGHT_PROGRESS.md" ] && declare -F ovn_executor_hook >/dev/null 2>&1; then
          _rx_item="$(grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1)"
          if [ -n "$_rx_item" ] && _rx_status="$(ovn_executor_hook ruff "$SCRIPT_DIR" "$PWD" "$_rx_item" "$branch" "$task_log" "$BEFORE_SHA")"; then echo "$_rx_status"; return; fi
        fi
        ;;
    esac
    # <<< RUFF-EXECUTOR-END

    # >>> MOVE-EXECUTOR-BEGIN
    # 2026-10-11 (delplan F8): `Move|Rename <file> to <new path>` items (git mv + package/import rewrite by rule: scripts/ovn_move_executor.py) through the same hook. SHADOW by default
    # (OVN_MOVE_EXECUTOR=off|shadow|on): only `check` runs and 'would apply' rows land in state/executor_shadow.log (kind=move); nothing edits until an operator sets it to `on`.
    case "$id" in
      ongoing-*)
        if [ "${OVN_MOVE_EXECUTOR:-shadow}" != "off" ] && [ -f "$SCRIPT_DIR/scripts/ovn_move_executor.py" ] && [ -f "OVERNIGHT_PROGRESS.md" ] && declare -F ovn_executor_hook >/dev/null 2>&1; then
          _mx_item="$(grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1)"
          if [ -n "$_mx_item" ] && _mx_status="$(ovn_executor_hook move "$SCRIPT_DIR" "$PWD" "$_mx_item" "$branch" "$task_log" "$BEFORE_SHA")"; then echo "$_mx_status"; return; fi
        fi
        ;;
    esac
    # <<< MOVE-EXECUTOR-END

    # >>> SUPPLY-RECHECK-BEGIN
    # 2026-10-10 (harness R10, IPTV-3): a deterministic work-supply item (`supply:<kind>`) is red-before at supply time by construction, but waits in the queue for hours while other cycles
    # change the code (iptv: `unused-import|device_auth.py` went green when a staged step used `os`, and was then worked 4 times: remove import, F821, re-add - net zero).
    # For the ongoing-* lanes, re-run the TOP doable item's own VERIFY against the current tree when it carries a supply tag: if it already PASSES the item is credited as already-satisfied
    # and no cycle is spent (no-op(ALREADY-DONE)). Anything but a clean PASS (FAIL / timeout / unrunnable / no clause) changes nothing. OVN_SUPPLY_RECHECK=off|shadow|on (default shadow - the first days only log; flip to on once state/supply_recheck.log shows no false credits;
    # shadow only logs 'would credit').
    case "$id" in
      ongoing-*)
        if [ "${OVN_SUPPLY_RECHECK:-shadow}" != "off" ] && [ -f "OVERNIGHT_PROGRESS.md" ]; then
          _sr_top="$(grep -nE '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1)"
          _sr_ln="${_sr_top%%:*}"
          if [ -n "$_sr_top" ] && ovn_supply_recheck OVERNIGHT_PROGRESS.md "$_sr_ln"; then
            # the task log is truncated again by the scout stage that follows, so the shadow verdict also goes to its own append-only log (state/supply_recheck.log)
            echo "$(date -u +%FT%TZ) repo=$(basename "$PWD") line=${_sr_ln} mode=${OVN_SUPPLY_RECHECK:-shadow} verify=PASS item=$(printf '%s' "${_sr_top#*:}" | cut -c1-120)" >> "$STATE_DIR/supply_recheck.log" 2>/dev/null
            if [ "${OVN_SUPPLY_RECHECK:-shadow}" = shadow ]; then
              echo "--- SUPPLY-RECHECK (shadow): line ${_sr_ln} is a supply item whose own VERIFY already passes - would credit it as already-satisfied ---" >> "$task_log"
            else
              echo "--- SUPPLY-RECHECK: line ${_sr_ln} is a supply item whose own VERIFY already PASSES on the current tree - crediting it as already-satisfied (no cycle spent) ---" >> "$task_log"
              if declare -F _ovn_sed_i >/dev/null 2>&1; then _ovn_sed_i "${_sr_ln}s/^- \[ \] /- [x] (already-satisfied: supply VERIFY green at pull) /" OVERNIGHT_PROGRESS.md; else sed -i "${_sr_ln}s/^- \[ \] /- [x] (already-satisfied: supply VERIFY green at pull) /" OVERNIGHT_PROGRESS.md; fi
              git add OVERNIGHT_PROGRESS.md
              if git commit -q -m "chore(queue): credit supply item already satisfied at pull (its own VERIFY passes)" -- OVERNIGHT_PROGRESS.md >>"$task_log" 2>&1; then
                timeout 30 git push origin "$branch" --quiet 2>>"$task_log" || { timeout 30 git pull --rebase origin "$branch" >>"$task_log" 2>&1 && timeout 30 git push origin "$branch" --quiet 2>>"$task_log"; } \
                  || { git rebase --abort >/dev/null 2>&1 || true; echo "--- SUPPLY-RECHECK: credit push failed; credit may be lost on the next reset ---" >> "$task_log"; }
                echo "no-op(ALREADY-DONE)"
                return
              fi
              git checkout -q -- OVERNIGHT_PROGRESS.md 2>/dev/null   # commit failed: drop only our edit, the normal path continues
            fi
          fi
        fi
        ;;
    esac
    # <<< SUPPLY-RECHECK-END

    # >>> CREATE-EXISTS-BEGIN
    # 2026-10-13 (xlite F7, package stage): the scout is nondeterministic about an item that is already satisfied. A `Create <test file>` item whose target ALREADY exists with the test functions it names
    # (or, naming none, with at least one test function) came back PROCEED in one cycle and ALREADY-DONE in its siblings; on PROCEED the implement step APPENDED a second `extends GutTest` + both functions
    # (1d98f79), the build-gate fix-up removed them ('Unexpected "extends" in class body') and the cycle ended no-op(fixup-undid-item): 395s and 145k tokens for nothing. Decide it deterministically,
    # before the scout and the implement step run (no model call): scripts/ovn_stage_guards.py create-exists. OVN_CREATE_EXISTS=off|shadow|on (default SHADOW: only logs 'would credit' to
    # state/create_exists.log and the cycle runs as before). ON: credit exactly like the scout ALREADY-DONE path (target-path gate, then the item's own VERIFY must not FAIL - ovn_credit_verify_gate),
    # push, and return no-op(ALREADY-DONE); when the VERIFY gate refuses the credit the cycle STILL returns no-op(ALREADY-DONE) without a model call (the item guard parks it after its no-op cap).
    case "$id" in
      ongoing-*)
        if [ "${OVN_CREATE_EXISTS:-shadow}" != "off" ] && [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/scripts/ovn_stage_guards.py" ]; then
          # SAME selector the scout path falls back to (ovn_resolve_top_item with no task_log = the top doable line in bugs-first order): the item this block decides is the item the cycle would work
          # (second review 2026-10-13). The inline pipeline is the identical fallback for a deployment whose lib_item_select.sh did not load.
          if declare -F ovn_resolve_top_item >/dev/null 2>&1; then
            _ce_top="$(ovn_resolve_top_item ".")"
          else
            _ce_top="$(grep -nE '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1)"
          fi
          _ce_ln="${_ce_top%%:*}"
          if [ -n "$_ce_top" ] && _ce_out="$(timeout 30 python3 "$SCRIPT_DIR/scripts/ovn_stage_guards.py" create-exists "$PWD" "${_ce_top#*:}" 2>/dev/null)"; then
            _ce_path="${_ce_out%%$'\t'*}"
            mkdir -p "$STATE_DIR" 2>/dev/null
            # SHADOW logs ONE row per (repo, item text, target): the same top item matches every cycle until someone credits it, and one row per cycle was pure noise. ON always logs (it acts, then the item is ticked).
            _ce_key="item=$(printf '%s' "${_ce_top#*:}" | cksum | cut -d' ' -f1)"
            if [ "${OVN_CREATE_EXISTS:-shadow}" != shadow ] || ! grep -qE -- "repo=$(basename "$PWD") ${_ce_key} line=[0-9]+ mode=shadow " "$STATE_DIR/create_exists.log" 2>/dev/null; then
              echo "$(date -u +%FT%TZ) repo=$(basename "$PWD") ${_ce_key} line=${_ce_ln} mode=${OVN_CREATE_EXISTS:-shadow} target=${_ce_path} detail=$(printf '%s' "$_ce_out" | tr '\t' ' ' | cut -c1-200)" >> "$STATE_DIR/create_exists.log" 2>/dev/null
            fi
            if [ "${OVN_CREATE_EXISTS:-shadow}" = shadow ]; then
              echo "--- CREATE-EXISTS (shadow): line ${_ce_ln} is a Create item whose target ${_ce_path} already exists with its test function(s) - would short-circuit to ALREADY-DONE ---" >> "$task_log"
            else
              echo "--- CREATE-EXISTS: line ${_ce_ln} is a Create item whose target ${_ce_path} already exists with its test function(s) - ALREADY-DONE, no model call ---" >> "$task_log"
              _ce_pg="$(ovn_hto 60 path_gate python3 "$SCRIPT_DIR/scripts/ovn_path_gate.py" OVERNIGHT_PROGRESS.md "$_ce_ln" "$PWD" 2>/dev/null)"
              case "${_ce_pg%% *}" in
                MISSING|STILL_EXISTS) echo "--- CREATE-EXISTS credit REFUSED (path gate: ${_ce_pg}) - left open ---" >> "$task_log"; echo "no-op(ALREADY-DONE)"; return ;;
              esac
              if declare -F ovn_credit_verify_gate >/dev/null 2>&1 && ! ovn_credit_verify_gate OVERNIGHT_PROGRESS.md "$_ce_ln" "$task_log" "create-exists credit"; then
                echo "--- CREATE-EXISTS credit REFUSED (the item's own VERIFY failed) - left open, no model call spent ---" >> "$task_log"
                echo "no-op(ALREADY-DONE)"
                return
              fi
              if declare -F _ovn_sed_i >/dev/null 2>&1; then _ovn_sed_i "${_ce_ln}s/^- \[ \] /- [x] (already-done, create target exists with its tests) /" OVERNIGHT_PROGRESS.md; else sed -i "${_ce_ln}s/^- \[ \] /- [x] (already-done, create target exists with its tests) /" OVERNIGHT_PROGRESS.md; fi
              declare -F ovn_credit_twins >/dev/null 2>&1 && ovn_credit_twins OVERNIGHT_PROGRESS.md "${_ce_ln}" "$task_log"
              git add OVERNIGHT_PROGRESS.md
              if git commit -q -m "chore(queue): credit create item already satisfied (${_ce_path} exists with its tests)" -- OVERNIGHT_PROGRESS.md >>"$task_log" 2>&1; then
                timeout 30 git push origin "$branch" --quiet 2>>"$task_log" || { timeout 30 git pull --rebase origin "$branch" >>"$task_log" 2>&1 && timeout 30 git push origin "$branch" --quiet 2>>"$task_log"; } \
                  || { git rebase --abort >/dev/null 2>&1 || true; echo "--- CREATE-EXISTS: credit push failed; credit may be lost on the next reset ---" >> "$task_log"; }
                echo "no-op(ALREADY-DONE)"
                return
              fi
              git checkout -q -- OVERNIGHT_PROGRESS.md 2>/dev/null   # commit failed: drop only our edit, the normal path continues
            fi
          fi
        fi
        ;;
    esac
    # <<< CREATE-EXISTS-END

    if [ -f "OVERNIGHT_PROGRESS.md" ]; then
      # 2026-09-16 FIX: OVERNIGHT_PROGRESS.md is append-only and long-lived —
      # billwatch/gitlark/iptv_apps/test-automation-agent/xlite had all grown
      # past 150KB (~35-50k tokens each). Reading the WHOLE file as --read
      # context on every single task, on top of the repo-map + actual task
      # files, was blowing qwen-dflash-27B's 65,536-token hard context limit
      # (confirmed live: billwatch's context reached 66,388 tokens and every
      # request hard-failed with litellm.ContextWindowExceededError — the
      # "model-api-error" outcome class). Cap what gets fed to the model to
      # the most recent slice of the file (still the full, uncapped file on
      # disk / in git history — only the aider context is bounded) so this
      # can't recur as these files keep growing.
      PROGRESS_MAX_BYTES="${OVN_PROGRESS_MAX_BYTES:-20000}"
      # 2026-10-02 (bugs-first): a small file is normally handed to the model whole, in FILE order - which would let it pick a roadmap item above an
      # open manual bug. While a manual bug is open always use the ordered 'Doable Next Steps' slice below (bug first, lane focus applied).
      if [ "$(wc -c < OVERNIGHT_PROGRESS.md | tr -d ' ')" -gt "$PROGRESS_MAX_BYTES" ] || [ "$(ovn_open_bug_count . 2>/dev/null)" -gt 0 ] 2>/dev/null; then
        # 2026-09-16 FOLLOW-UP FIX: this header used to name the source file
        # literally ("...bytes of OVERNIGHT_PROGRESS.md..."). aider scans
        # EVERY loaded read-only file's own CONTENT (not just the human
        # message) for existing repo-relative paths and silently re-adds
        # any it finds IN FULL — so that one line was un-doing the whole
        # cap by re-triggering a full-file load of the exact file this was
        # built to avoid (confirmed live: billwatch still hit 67905 tokens
        # with this header in place, byte-for-byte the same failure as
        # before the cap existed). Worded to avoid a literal filename+
        # extension token entirely.
        # The tail slice is real historical DONE:/NEW: bullet text, which -
        # over hundreds of entries - has a real chance of containing a past
        # entry that itself names "OVERNIGHT_PROGRESS.md" (e.g. a bullet
        # about fixing this very file's own parsing). Any such occurrence
        # would re-trigger the same full-file auto-add this whole fix
        # exists to prevent, so break up that one specific token wherever
        # it appears in the copy (never touches the real file on disk).
        # 2026-09-17 CRITICAL FIX: a plain byte-tail shows the CHRONOLOGICALLY LAST content,
        # not the doable items - on an append-only file, a real unchecked item can sit
        # anywhere and, once the file outgrows the tail window from that point on, becomes
        # PERMANENTLY invisible to the scout (the tail only ever moves forward). Confirmed
        # live across 4 repos simultaneously: gitlark/iptv_apps/test-automation-agent/
        # billwatch had all grown past ~170-210KB, and real doable items sat as early as
        # line 107 of an 883-line/210KB billwatch file - entirely outside the last 20000
        # bytes. The scout's own stated reasoning ("only remaining item is [CLAUDE]-tagged",
        # "no visible Next Steps") was CORRECT given what it was shown - it was just being
        # shown a blind spot, not a real empty backlog. This is what actually drove last
        # night's spike in cheap BLOCKED/NEEDS-DECISION no-ops across multiple repos at once.
        # Fix: guarantee every real doable item (unchecked, not parked/escalated) is in the
        # context regardless of file position, THEN fill remaining budget with recent
        # history tail - same overall byte budget that was already proven safe against the
        # 65,536-token hard limit, just allocated so real work can never fall out of view.
        DOABLE_BUDGET=$(( PROGRESS_MAX_BYTES * 3 / 10 ))
        HIST_BUDGET=$(( PROGRESS_MAX_BYTES - DOABLE_BUDGET ))
        PROGRESS_TAIL_FILE="/tmp/ovn_progress_tail_$(basename "$PWD").md"
        {
          echo "(context budget-limited — the full log is larger. Real doable items below are"
          echo "guaranteed visible regardless of where they sit in the log; older resolved"
          echo "history is tail-truncated to fit the model's context budget.)"
          echo
          echo "## Doable Next Steps (unchecked, not parked/escalated/claude-tagged)"
          grep -E '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null \
            | grep -viE 'HUMAN-ONLY|AUTO-SKIP|HARD FILE BAN|\[CLAUDE\]' \
            | ovn_bug_first_order \
            | _ovn_so_slice_filter | _ovn_id_slice_filter \
            | ovn_hto 60 progress_slice python3 "$SCRIPT_DIR/scripts/ovn_progress_slice.py" head "$DOABLE_BUDGET" \
            | sed 's/OVERNIGHT_PROGRESS\.md/the overnight progress log/g'
          echo
          echo "## Recent history (older entries omitted to fit budget)"
          # 2026-09-19 FIX: a raw byte tail/head can split a multibyte UTF-8 sequence in half,
          # producing invalid UTF-8 that later crashes aider's own JSON-encoding step
          # (UnicodeDecodeError, seen live against test-automation-agent's file) and aborts
          # the whole cycle with NEEDS-DECISION. ovn_progress_slice.py does the identical
          # byte-count cut but decodes with errors='ignore' so a boundary-split sequence is
          # dropped instead of raising - never changes output when the file was already
          # valid UTF-8 within budget.
          ovn_hto 60 progress_slice python3 "$SCRIPT_DIR/scripts/ovn_progress_slice.py" tail "$HIST_BUDGET" OVERNIGHT_PROGRESS.md \
            | sed 's/OVERNIGHT_PROGRESS\.md/the overnight progress log/g'
        } > "$PROGRESS_TAIL_FILE"
        PROGRESS_READ_ARGS=(--read "$PROGRESS_TAIL_FILE")
      else
        PROGRESS_READ_ARGS=(--read "OVERNIGHT_PROGRESS.md")
      fi
    fi

    READ_ARGS=()
    if [ "$skip_agents_md" != "true" ]; then
      for f in CLAUDE.md AGENTS.md; do
        if [ -f "$f" ]; then
          READ_ARGS+=(--read "$f")
        fi
      done
    fi

    # --edit-format udiff: aider doesn't recognize this custom model name, so
    # it defaults to the fragile "whole" format (expects the model to output
    # the entire file). This model naturally outputs unified-diff hunks
    # instead, which "whole" can't parse - aider then silently no-ops (shows
    # a plausible-looking diff in the log, but never actually commits).
    # Confirmed by testing: forcing "udiff" (which matches the model's
    # natural output) fixes this - verified a real commit gets created.
    # 2026-08-25: switched udiff -> diff when production moved to Qwen3-Coder-30B
    # (MoE). The coder emits aider SEARCH/REPLACE blocks (diff format), not
    # unified diffs — verified in the bake-off (a perfect SEARCH/REPLACE fix).
    # --edit-format udiff FORCES that format regardless of model-name recognition.
    AIDER_BASE_ARGS=(
      --yes-always --no-check-update --no-detect-urls --edit-format "${OVN_EDIT_FORMAT:-udiff}"   # 2026-10-22 (PKG-C): URLs in failure text made aider try playwright installs (28 logs)
      --model "openai/${OVN_ACTIVE_MODEL:-$MODEL_NAME}"
      --openai-api-base "${LITELLM_BASE}/v1"
      --openai-api-key "${LITELLM_MASTER_KEY}"
      # 2026-09-16: aider's --file auto-creates a missing target as a 0-byte file
      # (base_coder.py touch_file), then its dirty-commits safety net sees that
      # fresh empty file as "pre-existing state" and auto-commits it AS ITS OWN
      # separate commit before applying the real edit - landing a spurious
      # "feat: add X" commit with 0 insertions/0 deletions right before the real
      # one. Caught live: iptv_apps@cb16f46c and shrike-monitor@6fa4e0d. We start
      # every implement attempt from a clean tree and auto-commits (on by default)
      # already captures every real edit, so there's never a legitimate dirty
      # pre-existing change here to preserve - safe to disable outright.
      --no-dirty-commits
    )
    if [ -f "$MODEL_METADATA_FILE" ]; then
      AIDER_BASE_ARGS+=(--model-metadata-file "$MODEL_METADATA_FILE")
    fi
    # Per-task override for large repos: aider's default repo-map budget
    # scales with repo size, and for a repo with hundreds of files the
    # map alone (before any task file is even loaded) can already consume
    # most of the 16,384-token window. Set via the task's "map_tokens"
    # field in tasks.json.
    # Fleet map-token default (2026-09-04): a real repo-map budget gives the model
    # cross-file signatures so multi-file work can pick the right files (research: repo-map
    # localization beats context-stuffing). Was unset for 5/7 repos -> tiny scaled default.
    if [ -z "$map_tokens" ] || [ "$map_tokens" = "null" ]; then map_tokens="${OVN_MAP_TOKENS:-3072}"; fi
    AIDER_BASE_ARGS+=(--map-tokens "$map_tokens")
    # q-gate-diag (2026-12-01): OVN_AIDER_IGNORE_PROGRESS=on keeps OVERNIGHT_PROGRESS.md out of aider's chat (a 548k-token auto-add killed an iptv cycle). Default off; lib absent = nothing.
    if declare -F ovn_aider_ignore_args >/dev/null 2>&1; then
      while IFS= read -r _ovn_ai_a; do [ -n "$_ovn_ai_a" ] && AIDER_BASE_ARGS+=("$_ovn_ai_a"); done < <(ovn_aider_ignore_args "$PWD" "$SCRIPT_DIR/state")
    fi

    full_prompt="${prompt}${STANDARDS_SUFFIX}"

    # Tier-3 grounded failure memory (2026-09-16): if the item CURRENTLY on top is the
    # exact same one whose last attempt got reverted/flailed (hash-gated so a stale note
    # from an already-superseded item never leaks in), tell the model what specifically
    # went wrong instead of letting it cold-start the same investigation again. Root
    # cause this fixes: shrike-notify's revoke_token() item bounced across 25 cycles and
    # 4 different theories (scope.py, the test file, auth.py's service layer, schemas.py)
    # with zero memory of what the previous cycle already ruled out. Grounded in real
    # log output only, written by ovn_item_guard.sh (never a model self-narration) -
    # Reflexion (arXiv:2303.11366) found ungrounded reflection can be WORSE than none.
    if [ -f "OVERNIGHT_PROGRESS.md" ]; then
      # 2026-09-17 FIX: this (and 5 other doable-item filters in this file) omitted
      # \[CLAUDE\] from its exclusion set. An [CLAUDE]-tagged escalation from
      # ovn_recover_parked.sh (terminal - needs a human/Claude session, never the fleet)
      # was still being picked up and attempted here, failing, getting AUTO-SKIP
      # prepended (in front of, not replacing, the existing [CLAUDE] tag), then
      # re-escalated by ovn_recover_parked.sh as a *new* parked item - an infinite
      # loop. Confirmed live: xlite's addons/gut/version_numbers.gd was
      # recovered/decomposed 8 times (cap 2) over 3 weeks without ever landing;
      # gitlark and iptv_apps had 2 more items stuck the same way (lineage count 4
      # each). Now excluded everywhere doable items are selected.
      # 2026-09-28: routed through the shared ovn_resolve_top_item() (scripts/lib_item_select.sh)
      # for consistency with record_outcome()/ovn_item_guard.sh's now-fixed selectors — this call
      # site has no task_log for the CURRENT cycle yet (it hasn't run), so it falls back to the
      # same plain top-of-file behavior as before; no behavior change here, just one fewer
      # independently-drifting copy of the exclusion list to keep in sync.
      if command -v ovn_resolve_top_item >/dev/null 2>&1; then
        _lf_top="$(ovn_resolve_top_item ".")"
      else
        _lf_top="$(grep -nE '^- \[ \]' OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE 'HUMAN-ONLY|AUTO-SKIP|HARD FILE BAN|\[CLAUDE\]' | head -1)"
      fi
      # 2026-09-29: lastfail is now stored per (id, item_hash) — see ovn_item_guard.sh's
      # 2026-09-29 header comment — so this lookup must use the SAME hash (and the SAME
      # shared ovn_item_hash(), not an independent raw-text md5) to find the right file.
      # This also fixes a latent mismatch: this lookup used to hash the raw top-line text
      # even for a [feat:...]-tagged item, while ovn_item_guard.sh hashed the (date-stripped)
      # feat-tag — the two could never agree for a feat-tagged item, so grounded-failure
      # memory silently never injected for exactly the multi-line-feature case it targets.
      if command -v ovn_item_hash >/dev/null 2>&1; then
        _lf_hash="$(ovn_item_hash "${_lf_top#*:}")"
      else
        _lf_hash="$(printf '%s' "${_lf_top#*:}" | md5sum | cut -d' ' -f1)"
      fi
      _lf_file="$STATE_DIR/item_fails/${id}.${_lf_hash}.lastfail"
      if [ -n "$_lf_top" ] && [ -f "$_lf_file" ]; then
        _lf_saved="$(cat "$_lf_file" 2>/dev/null)"
        _lf_savedhash="${_lf_saved%%|*}"
        _lf_savedsummary="${_lf_saved#*|}"
        if [ "$_lf_savedhash" = "$_lf_hash" ] && [ -n "$_lf_savedsummary" ] && [ "$_lf_savedsummary" != "$_lf_saved" ]; then
          full_prompt="${full_prompt}

IMPORTANT: your last attempt on this exact item was reverted or produced nothing usable. Do NOT repeat the same approach. What actually happened: ${_lf_savedsummary}"
          echo "--- lastfail memory injected: ${_lf_savedsummary:0:150}" >> "$task_log"
        fi
      fi
    fi

    # Iterative file-feeding. Root cause found by live testing (2026-08-08):
    # aider's single-shot `--message` mode does NOT loop back after the
    # model asks to add more files mid-conversation - if the model's first
    # move is "please add file X", the run just ends there with nothing
    # done (confirmed: billwatch/task-manager-platform/test-automation-agent
    # all stalled exactly this way for multiple cycles). Aider DOES support
    # pre-loading files via --file before the message is sent, so: pass 1
    # asks (read-only, no edits expected) which files it needs; each
    # subsequent pass re-scans the transcript so far for newly-mentioned
    # existing files, adds any not already loaded, and retries - up to
    # MAX_IMPLEMENT_ATTEMPTS times, stopping early on a real commit or once
    # a retry surfaces no new file to add.
    #
    # A second bug found during that same testing: the naive first version
    # of this (bare-path-line matching against the whole log) kept picking
    # up README.md/OVERNIGHT_PROGRESS.md/AGENTS.md as "requested files" -
    # aider silently auto-adds any file mentioned in the message TEXT
    # ITSELF to the chat and echoes that as a bare filename line, which is
    # indistinguishable from the model's real answer under a pure
    # exists-on-disk check. Since the prompt text always mentions
    # OVERNIGHT_PROGRESS.md, this wasted the file budget on it every time.
    # Fixed by excluding markdown docs from candidates (real code-file needs
    # don't come through as .md) and by extracting path-like tokens instead
    # of requiring the WHOLE line to be a bare path, since the model often
    # appends trailing prose on the same line ("services/foo.py (the
    # service under test)").
    MAX_IMPLEMENT_ATTEMPTS=3
    FILE_ARGS=()
    ADDED_FILES="|"

    # Shared pattern for detecting a "junk" file: one whose path IS a shell
    # command or file-request text rather than a real source file. The model
    # has repeatedly tried to "ask for more files" or "run a command" by
    # emitting a diff that creates a real file named after that command/
    # request instead of just asking in plain English (which works fine
    # elsewhere in these same logs) - e.g. `ask_for_files`, a
    # `git grep --files-with-matches ...` invocation as a filename. Used both
    # to retry mid-loop (below) and to sweep any straggler after the loop.
    JUNK_FILE_PATTERN='(^| )(git|cat|ls|find|grep|echo) |[|"\\]|^ask_for_file|^please_add|^files_needed|^request_files'

    # Protected-file guard (2026-08-15 hardening): found live that a file
    # path merely QUOTED as prose inside OVERNIGHT_PROGRESS.md's own diff
    # (e.g. "do NOT touch iptv-android/app/build.gradle.kts, it has a secret")
    # gets picked up by the plain path-token grep below exactly like a real
    # file request, since the check only looks at "does this path exist on
    # disk" - it can't tell a real request apart from a file being mentioned
    # as something to avoid. Caught a case where this loaded the one file in
    # the repo holding a plaintext secret into the aider chat as editable.
    # protected_files is a comma-separated list from the task's tasks.json
    # entry; skip any candidate that matches one exactly.
    IFS=',' read -r -a PROTECTED_FILE_LIST <<< "$protected_files"
    is_protected_file() {
      local f="$1" p
      for p in "${PROTECTED_FILE_LIST[@]}"; do
        [ -n "$p" ] && [ "$f" = "$p" ] && return 0
      done
      return 1
    }

    scan_for_new_files() {
      # 2026-09-26 FIX: an item tagged (multifile:no) declares itself single-file, but this
      # scan ran unconditionally regardless - it greps the ENTIRE cumulative $task_log (every
      # attempt so far, which only grows on a retry) for ANY dotted-extension token and loads
      # every real match up to max_files*2, with no regard for that declaration. Confirmed
      # live on iptv_apps: a (multifile:no) Vue/TS accessibility-test item accumulated
      # unrelated Android Kotlin + Python backend files this way across retries (each one
      # mentioned incidentally somewhere in a prior attempt's aider output, e.g. an error
      # message or repo-map excerpt, not actually requested), ballooning to 79,269 tokens and
      # tripping litellm.ContextWindowExceededError (cap 65,536) - a NEW instance of the exact
      # class of bug already fixed for OVERNIGHT_PROGRESS.md and the BUILD-GATE/Tier-2 fix-up
      # paths, in a THIRD code path those fixes never covered. The staged (higher-tier)
      # pipeline already enforces multifile:no via its own scope guard
      # (ovn_stage_runner.sh's "REJECTED (scope): touched undeclared file(s)") - this brings
      # the same discipline to the basic scout/implement flow. Purely additive for
      # multifile:yes/untagged items - completely unaffected.
      if printf '%s' "$prompt" | grep -qi 'multifile:no'; then
        # 2026-10-18 (overnight audit, iptv_apps): a (multifile:no) test item names ONLY the test file, so the model must read the SOURCE under test and says "Please add <source>.py to the chat".
        # With the scan disabled outright, attempt 1 ended no-edit with 0 files pre-loaded and the cycle ended there (7 no-op rows in one day, the same 2 items re-run 4x). The scope guard is about
        # what may be EDITED, so a file the model explicitly ASKED for is fed READ-ONLY (--read: aider cannot edit it, FILE_ARGS stays empty, the staged scope guard is untouched). Only paths on
        # or just before a request line count (never every token in the log: that was the 79k-token ballooning), <= 2 files, <= OVN_NOEDIT_FEED_MAX_BYTES (60000) each, never .md / protected /
        # dropped files. OVN_NOEDIT_READONLY_FEED=off restores the old no-feed behaviour.
        [ "${OVN_NOEDIT_READONLY_FEED:-on}" = "off" ] && return 1
        local found_ro=0 ro_cand ro_n=0
        case "$ADDED_FILES" in *"|RO:"*) ro_n=$(printf '%s' "$ADDED_FILES" | grep -o '|RO:' | wc -l | tr -d ' ') ;; esac
        while IFS= read -r ro_cand; do
          [ -z "$ro_cand" ] && continue
          [ "$ro_n" -ge 2 ] && break
          case "$ro_cand" in *.md) continue ;; esac
          case "$ADDED_FILES" in *"|${ro_cand}|"*|*"|RO:${ro_cand}|"*) continue ;; esac
          case " ${_ovn_scout_dropped:-} " in *" $ro_cand "*) continue ;; esac
          is_protected_file "$ro_cand" && continue
          [ -f "$ro_cand" ] || continue
          [ "$(wc -c < "$ro_cand" | tr -d ' ')" -le "${OVN_NOEDIT_FEED_MAX_BYTES:-60000}" ] || continue
          READ_ARGS+=(--read "$ro_cand")
          ADDED_FILES="${ADDED_FILES}RO:${ro_cand}|"
          ro_n=$((ro_n + 1)); found_ro=1
          echo "--- multifile:no read-only feed: ${ro_cand} (the model asked for it; not editable) ---" >> "$task_log"
        done < <(awk '{ l3=l2; l2=l1; l1=$0; if (tolower($0) ~ /(please add|to the chat|add (that|this|the|these)[^.]* file)/) { print l3; print l2; print l1 } }' "$task_log" | grep -oE '[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}' | sort -u)
        [ "$found_ro" -eq 1 ]
        return
      fi
      local found_new=0
      local cand
      while IFS= read -r cand; do
        [ -z "$cand" ] && continue
        case "$cand" in
          *.md) continue ;;
        esac
        case "$ADDED_FILES" in
          *"|${cand}|"*) continue ;;
        esac
        # 2026-10-02 scout-guard: this scan reads the WHOLE task_log, which echoes the scout's FILES: list (and the guard's own "dropped" log line), so it
        # would silently re-load the very banned/oversize file the guard just dropped from the force-load list (found by the guard's own e2e test).
        case " ${_ovn_scout_dropped:-} " in *" $cand "*) continue ;; esac
        if is_protected_file "$cand"; then
          echo "--- skipping protected file mentioned in log: ${cand} ---" >> "$task_log"
          continue
        fi
        if [ -f "$cand" ] && [ "${#FILE_ARGS[@]}" -lt $((max_files * 2)) ]; then
          FILE_ARGS+=(--file "$cand")
          ADDED_FILES="${ADDED_FILES}${cand}|"
          found_new=1
        fi
      done < <(grep -oE '[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}' "$task_log" | sort -u)
      [ "$found_new" -eq 1 ]
    }

    # 2026-09-14: real outcome data showed NEEDS-DECISION was chosen far more often than any actual
    # code-writing failure warranted - e.g. this repo's own attempts land ~60-75% of the time once
    # tried, yet the scout hedges into NEEDS-DECISION on roughly half of everything it's shown
    # (worse for less-common languages/frameworks, where unfamiliarity reads as "unsure"). A wrong
    # PROCEED costs nothing (the build/test gate reverts it for free) while NEEDS-DECISION guarantees
    # zero progress on a cycle that was going to be spent either way - so hedging is strictly the
    # worse default. Added an explicit calibration line rather than just hoping the model infers it.
    SCOUT_PROMPT="Before writing any code, PLAN first. Reply in EXACTLY this format and nothing else:
VERDICT: one of PROCEED | ALREADY-DONE | BLOCKED | NEEDS-DECISION
PLAN: one line - if PROCEED, the change you will make in 1-2 short steps; if ALREADY-DONE, name the existing file/test that already implements the item; if BLOCKED, what a human must do
FILES: up to ${max_files} existing repo file paths you would need to see in full (relative to the repo root, one per line), or NONE

Default to PROCEED unless there is a concrete, nameable blocker (a missing credential/external
account, a genuine product/design decision, or a referenced function/file that does not exist and
isn't this task's own job to create). Do not choose NEEDS-DECISION merely because you are unsure
of exact syntax, unfamiliar with the language/framework, or not 100% certain your first attempt
will work — a good-faith attempt that fails costs nothing (the gate reverts it automatically); a
NEEDS-DECISION guarantees no progress at all.

If this task is about DELETING a file: that is NOT a tooling blocker and NOT a decision - deleting
a file is fully supported here via a commit-message trailer (DELETE: <path>), never by editing/
emptying the file or by a diff/patch hunk. VERDICT should be PROCEED for a pure file-deletion item
just like any other change (2026-09-22: found live across gitlark/iptv_apps - scout was reasoning
'the patch tool can't delete files' and answering BLOCKED/NEEDS-DECISION for exactly this reason,
even though the implement step already knows the working DELETE: mechanism and would have landed
it - the scout just never learned that a solution exists here).

Task: ${prompt}"

    # timeout wrapper (2026-08-08 hardening): if the inference server hangs
    # mid-request, aider would otherwise block forever - combined with the
    # concurrency lock, that would freeze the queue permanently until
    # someone manually intervenes. 600s is generous for a single completion.
    #
    # --no-auto-commits on the scout call only (2026-08-14 hardening): the
    # scout prompt asks for file names, not edits, but that's just a prompt
    # instruction - nothing previously stopped the model from ignoring it
    # and emitting a real diff, which aider (with --yes-always) would apply
    # AND commit with zero oversight. Caught live: a scout pass rewrote an
    # unrelated iOS file (SettingsView.swift) into a gutted stub with no
    # connection to the actual task, and the only reason it didn't get
    # pushed was that the same call also timed out (exit 124) and the
    # exit-code check happened to short-circuit before the push step -
    # pure luck, not a real safeguard. --no-auto-commits makes it structurally
    # impossible for this call to create a commit; any edit the model still
    # writes to disk gets wiped by the git checkout/clean below before the
    # real implement pass runs, so it can never leak in as a base state.
    timeout 600 aider "${AIDER_BASE_ARGS[@]}" --no-auto-commits \
      ${READ_ARGS[@]+"${READ_ARGS[@]}"} \
      ${PROGRESS_READ_ARGS[@]+"${PROGRESS_READ_ARGS[@]}"} \
      --message "${SCOUT_PROMPT}" \
      > "$task_log" 2>&1
    AIDER_EXIT=$?
    scan_for_new_files || true

    # Scout is supposed to be read-only - forcibly discard any working-tree
    # edits it left behind (whether or not it also tried to commit) so
    # nothing from this pass can contaminate the real implement pass below.
    git checkout -- . 2>/dev/null
    git clean -fd --quiet 2>/dev/null

    SCOUT_SHA="$(git rev-parse HEAD)"
    if [ "$SCOUT_SHA" != "$BEFORE_SHA" ]; then
      # Should be impossible with --no-auto-commits, but harden anyway:
      # don't trust or push a commit from a pass that's meant to be
      # read-only - reset and report a hard error instead.
      git reset --hard "$BEFORE_SHA" --quiet
      # 2026-08-30 FIX: do NOT abort the cycle here. Trivial self-gen items
      # (e.g. `__repr__ -> str`) get done by the model IN the read-only scout
      # pass, which then commits; aborting with error(scout committed
      # unexpectedly) meant the implement pass never ran and NO work landed on
      # ANY repo once backlogs drained to one-liners (135 errors / 6 pass). The
      # scout commit is discarded above; fall through to the implement pass,
      # which re-does the work with the full build/test gates.
      echo "--- scout pass committed despite --no-auto-commits; reset + CONTINUING to implement ---" >> "$task_log"
    fi

    # Auto-test feedback (2026-08-26): if a provisioned pytest venv exists, let aider
    # run the suite after each edit and feed failures back, so the model fixes its own
    # code to GREEN before committing (it was writing blind and its own tests failed).
    TEST_ARGS=()
    # Adaptive auto-test (2026-08-28): run the RIGHT suite for whatever the model
    # edits — vitest for web, pytest for backend — so WEB test items stop
    # committing blind and escaping as tests:FAIL. See scripts/ovn_autotest.sh.
    # 2026-10-09 (harness-credit-integrity item 9): predicate extracted to ovn_repo_has_autotest (lib_autotest_base.sh): pytest venv, package.json, or a Godot project
    # (xlite has neither of the first two, so the gdparse/check-only in-loop gate never ran). OVN_GODOT_INLOOP_GATE=off restores the old two-clause test.
    if [ -f "$SCRIPT_DIR/scripts/ovn_autotest.sh" ] && ovn_repo_has_autotest "."; then
      TEST_ARGS=(--auto-test --test-cmd "bash \"$SCRIPT_DIR/scripts/ovn_autotest.sh\" \"$(pwd)\"")
      echo "--- auto-test enabled: adaptive vitest(web)/pytest(backend) ---" >> "$task_log"
    fi
    # --- Stage 1.5 (2026-08-29): carry the scout's PLAN + VERDICT into implement ---
    # The original stage-1 only LOGGED the plan; the implement pass then re-derived
    # from scratch and frequently produced NO diff (61/62 no-ops carried
    # verdict=PROCEED). Feed the plan forward and forbid re-planning; skip the code
    # attempt on ALREADY-DONE / BLOCKED so a done/blocked item can't waste a red push.
    # 2026-09-17 FIX: was `head -1`, which grabbed the FIRST VERDICT: line in the scout
    # task_log. aider sometimes runs the scout prompt through TWO completions in one
    # invocation - e.g. the model first tries to actually EDIT a read-only-in-chat file,
    # aider's own guard injects a "not editable" correction, and the model replies again
    # with a corrected, final verdict. `head -1` was locking in the STALE pre-correction
    # verdict every time this happened. Confirmed live: gitlark's circuit_breaker.py
    # return-type-hint item logged "VERDICT: BLOCKED ... file is READ-ONLY" (93 tokens)
    # immediately followed in the SAME task_log by "VERDICT: ALREADY-DONE ... already
    # contains def _on_success(self) -> None" (174 tokens) - the harness parsed BLOCKED,
    # never credited the item, and it burned 235k-250k tokens across 5 cycles before
    # parking, then hit the recovery-lineage cap (4, escalated to CLAUDE) for a task that
    # was already 100% done in the code the whole time. Use the LAST verdict/plan in the
    # log (the model's final, corrected answer) instead of the first.
    OVN_VERDICT="$(grep -hoiE "VERDICT:[[:space:]]*(PROCEED|ALREADY-DONE|BLOCKED|NEEDS-DECISION)" "$task_log" 2>/dev/null | tail -1 | sed -E "s/.*VERDICT:[[:space:]]*//I" | tr "[:lower:]" "[:upper:]")"
    # 2026-09-29 FIX (already-done credit never fires): aider hard-wraps the model's reply at ~80
    # columns, so "PLAN: <text> FILES: <paths>" spans 2-4 physical log lines. The old one-liner
    # (`grep -o "PLAN:.*" | tail -1`) only ever captured the FIRST physical line, e.g. just
    # "PLAN: The test file" - the file path sits on line 2. Every consumer of $OVN_PLAN that looks for
    # a path token (ALREADY-DONE credit `_df` loop, force-load of the PLAN target, the
    # ungrounded-plan guard, the "Your plan:" text fed to implement) therefore saw a truncated plan.
    # Measured 7d: first-line-only loses the file token in 1029/1823 attempts; in 24h 52 of 63
    # ALREADY-DONE outcomes could not credit for exactly this reason (51 matched an open item).
    # Join the wrapped lines: from the LAST "PLAN:" to "FILES:" (or blank line / "Tokens:").
    OVN_PLAN="$(python3 - "$task_log" 2>/dev/null <<'PYEOF'
import re, sys
t = open(sys.argv[1], errors="replace").read()
ms = list(re.finditer(r"PLAN:[ \t]*", t, re.I))
if ms:
    seg = t[ms[-1].end():]
    m = re.search(r"FILES:|\n[ \t]*\n|Tokens:", seg, re.I)
    if m:
        seg = seg[:m.start()]
    print(re.sub(r"\s+", " ", seg).strip()[:300])
PYEOF
)"
    # 2026-09-16 FIX: this free-text plan gets embedded verbatim into the
    # implement-phase --message below. aider scans that outgoing message
    # for existing repo file paths and silently loads any match IN FULL
    # (aider/coders/base_coder.py's check_for_file_mentions, run on every
    # user message) - so a scout plan that so much as NAMES the overnight
    # progress log (a real thing a 27B model does say, e.g. "per
    # OVERNIGHT_PROGRESS.md...") reloads that 150-200KB file whole,
    # completely defeating the PROGRESS_READ_ARGS tail cap below. Confirmed
    # live: billwatch kept hitting the 65,536-token hard limit with the
    # tail cap AND the STANDARDS_SUFFIX wording fix both already deployed -
    # this was the third and actual source. Break the token itself (not a
    # word boundary aider's matcher would still resolve) rather than trying
    # to strip the whole mention out of the model's own sentence.
    OVN_PLAN="$(printf '%s' "$OVN_PLAN" | sed -E 's/OVERNIGHT_PROGRESS\.md/OVERNIGHT PROGRESS LOG/gI')"
    # The 27B emits VERDICT/PLAN/FILES as ONE logical line the terminal WRAPS
    # across ~3 log lines, so the single-line OVN_PLAN above misses the file
    # token when it lands on a wrapped continuation (shrike's PrivacyPage.vue) ->
    # the planned file never force-loads -> implement flails ("0 files
    # pre-loaded", model hallucinates a read_file tool_call) -> no-op on a
    # genuinely-not-done item. Harvest path tokens from the WHOLE scout reply
    # (VERDICT line + next 4 wrapped lines + any FILES: line) regardless of wrap.
    OVN_SCOUT_FILES="$( { grep -A4 -hiE "VERDICT:[[:space:]]*(PROCEED|NEEDS-DECISION)" "$task_log" 2>/dev/null; grep -hiE "FILES:" "$task_log" 2>/dev/null; } | grep -oE "[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}" | grep -vE "\.md$" | sort -u)"
    # Per-cycle summary log (2026-08-30) for easy diagnosis: one line per repo
    # per cycle -> tail state/cycle_summary.log to see verdict distribution + the
    # planned files without digging through per-repo task logs.
    # 2026-09-17 fix: this used to be a naive `grep -m1` with no tag exclusion,
    # unlike every other "find the real top item" selector in this file (see the
    # HUMAN-ONLY|AUTO-SKIP|HARD FILE BAN|BLOCKED|[CLAUDE] exclusion pattern used
    # elsewhere, e.g. the _lf_top/_ad_ln/_ac_ln selectors below). Once xlite's
    # OVERNIGHT_PROGRESS.md picked up a parked [CLAUDE]-escalation line with no
    # backtick-quoted code span at the very top of the file, _CS_TOP silently and
    # permanently went empty -> every cycle's cycle_summary.log/task_stats.log
    # "top_item" field logged the literal fallback "none", completely decoupled
    # from planfiles= (the file the model actually worked on that cycle). Root
    # cause: this selector was never updated when the [CLAUDE] exclusion was
    # added to the other selectors. Apply the same exclusion here.
    _CS_TOP="$(grep -E "^- \[ \]" OVERNIGHT_PROGRESS.md 2>/dev/null | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | ovn_bug_first_order | head -1 | grep -oE "\`[^\`]+\`" | head -1 | tr -d '\`')"
    mkdir -p "$SCRIPT_DIR/state" 2>/dev/null
    # classify the item the model actually planned (its chosen file) for stats
    _CS_PF="$(echo $OVN_SCOUT_FILES | tr ' ' '\n' | grep -E '\.[A-Za-z]' | head -1)"
    _CS_ITEM="$(grep -m1 -F "${_CS_PF:-$_CS_TOP}" OVERNIGHT_PROGRESS.md 2>/dev/null)"
    # 2026-09-19 FIX: when the scout-derived path (_CS_PF) or the roadmap's
    # top backtick span (_CS_TOP) does not appear VERBATIM anywhere in
    # OVERNIGHT_PROGRESS.md (e.g. the scout named a slightly different path
    # than the roadmap literally uses -- confirmed live on xlite,
    # scripts/utils.gd vs the roadmap's addons/gut/utils.gd), the -F grep
    # above returns nothing and _CS_ITEM is silently empty. ovn_classify.py
    # then has no text to extract a path from and always falls back to the
    # other/other/T2/build-verified tag, regardless of the item's real
    # language -- confirmed via 5 xlite gdscript entries misclassified as
    # 'other' this way (2026-09-18 04:09-12:03, state/task_stats.log). Fall
    # back to classifying the bare path token itself (ovn_classify.py's
    # lang_of() reads the extension directly and handles a bare path fine)
    # instead of an empty string.
    _CS_ITEM="${_CS_ITEM:-${_CS_PF:-$_CS_TOP}}"
    _CS_TAG="$(ovn_hto 60 classify python3 "$SCRIPT_DIR/scripts/ovn_classify.py" --tag "$_CS_ITEM" 2>/dev/null || echo '{?}')"
    # 2026-09-18 FIX: top_item= always logged the STATIC top-of-OVERNIGHT_PROGRESS.md
    # backtick snippet (_CS_TOP), even for "ongoing-*" cycles that don't work items
    # from that queue at all - so it silently repeated the SAME label for many
    # consecutive cycles whenever the main queue's top item happened not to change,
    # completely decoupled from what the ongoing lane actually did that cycle
    # (confirmed live across xlite/test-automation-agent/iptv-apps/gitlark:
    # identical planfiles+top_item blocks spanning hours, e.g. test-automation-agent
    # logging top_item=Upload for 6 straight cycles while the real per-cycle work
    # had already moved on). _CS_PF (the real scouted file, already computed above
    # and already preferred for _CS_ITEM one line up) is the accurate per-cycle
    # signal - prefer it here too, falling back to _CS_TOP only when a cycle truly
    # produced no scouted file (e.g. a cheap ALREADY-DONE/BLOCKED short-circuit).
    echo "$(date +%H:%M:%S) ${id} verdict=${OVN_VERDICT:-NONE} planfiles=[$(echo $OVN_SCOUT_FILES | tr '\n' ' ')] top_item=${_CS_PF:-${_CS_TOP:-none}} class=${_CS_TAG}" >> "$SCRIPT_DIR/state/cycle_summary.log"
    if [ "$OVN_VERDICT" = "BLOCKED" ] || [ "$OVN_VERDICT" = "ALREADY-DONE" ] || [ "$OVN_VERDICT" = "NEEDS-DECISION" ]; then
      echo "--- scout verdict=${OVN_VERDICT}; skipping implement this cycle (no code attempt, no wasted red) ---" >> "$task_log"
      # ALREADY-DONE crediting (2026-08-30): the #1 remaining no-op source was a
      # genuinely-done item re-faced EVERY cycle forever, because ALREADY-DONE
      # skipped implement but never ticked the checkbox. If the scout's PLAN
      # names a file matching an unchecked, non-human item, credit that item so
      # it leaves rotation (mirrors the green-commit auto-credit logic).
      # 2026-09-19 FIX: both credit commits below used to stop at `git commit` with
      # no push. This whole branch `return`s right after (see below) - it never reaches
      # the normal end-of-item push logic further down in this function - so a credit
      # commit made here only ever existed as an unpushed local commit, one `git reset
      # --hard origin/...` away (queue_refill.sh does exactly that on every refill, and
      # so does this same function's own next-cycle checkout) from being silently wiped.
      # Confirmed live: gitlark's tag_normalizer.py/test_tag_normalizer.py item was
      # scout-verified ALREADY-DONE and "credited" 3 separate times across ~80 minutes
      # (07:43, 08:18, 09:02) while OVERNIGHT_PROGRESS.md on origin never actually
      # gained the `[x]` - each credit commit got discarded before it ever reached
      # origin, so the item kept re-facing the scout every cycle at ~14k tokens a shot
      # forever. Push (with one rebase-retry, matching the main push path's pattern)
      # immediately after each credit commit so it can never be silently lost this way.
      # 2026-10-02 (harness-X X1): every credit commit below is a PATHSPEC commit (`git commit ... -- OVERNIGHT_PROGRESS.md`): a bare `git commit` commits
      # the whole index, which is how a half-restored tree was swept into a "chore" commit on 2026-10-02 13:14 CDT.
      _credit_push() {
        ovn_gitb push origin "$branch" --quiet 2>>"$task_log" && return 0
        echo "--- credit-push rejected; rebasing onto origin/${branch} and retrying ---" >> "$task_log"
        if ovn_push_rebase_retry "$branch" "$task_log"; then
          return 0
        fi
        git rebase --abort >/dev/null 2>&1 || true
        echo "--- credit-push failed after rebase-retry; this credit may be lost next reset ---" >> "$task_log"
        return 1
      }
      if [ "$OVN_VERDICT" = "ALREADY-DONE" ] && [ -f "OVERNIGHT_PROGRESS.md" ] && [ -n "$OVN_PLAN" ]; then
        for _df in $(echo "$OVN_PLAN" | grep -oE "[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}" | sort -u); do
          case "$_df" in *.md) continue;; esac
          # 2026-11-10 (Z8b-F): the token regex above also matches numbers/domains (7199.96, 3599.96, db.example); a path token must have a known source extension AND exist in the repo tree
          # (scripts/ovn_plan_path_ok.py, fail-open, OVN_PLAN_PATH_STRICT=off restores the old behaviour). Journal: state/plan_path_garbage.log
          if [ -f "$SCRIPT_DIR/scripts/ovn_plan_path_ok.py" ] && ! python3 "$SCRIPT_DIR/scripts/ovn_plan_path_ok.py" "$PWD" "$_df" 2>/dev/null; then
            echo "$(date -u +%FT%TZ) $(basename "$PWD") scout-plan token '${_df}' is not a real source file - skipped as an ALREADY-DONE credit key" >> "$SCRIPT_DIR/state/plan_path_garbage.log" 2>/dev/null
            continue
          fi
          _df_base="$(basename "$_df")"
          _ad_ln="$(grep -nE '^- \[ \]' OVERNIGHT_PROGRESS.md | grep -viE "${OVN_PARKED_CI_ERE:-AUTO-SKIP|HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]}" | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}" | grep -F "$_df_base" | head -1 | cut -d: -f1)"
          if [ -n "$_ad_ln" ]; then
            # 2026-09-30: same target-path sanity check as the any-verdict credit (scripts/ovn_path_gate.py): an "already done" claim for a
            # create/modify item whose target file does not exist (or a delete item whose target still exists) is refused, not credited.
            _pg="$(ovn_hto 60 path_gate python3 "$SCRIPT_DIR/scripts/ovn_path_gate.py" OVERNIGHT_PROGRESS.md "$_ad_ln" "$PWD" 2>/dev/null)"
            case "${_pg%% *}" in
              MISSING|STILL_EXISTS) echo "--- scout ALREADY-DONE credit REFUSED at line ${_ad_ln} (path gate: ${_pg}) - left open ---" >> "$task_log"; continue ;;
            esac
            # 2026-11-02 (P5-supply-truth, cqueue F4): evidence gate on the scout's claim - the plan file must be the item's own named file, the item must carry a VERIFY clause and the string it
            # asks for must exist in the target (scripts/ovn_already_done_gate.py). OVN_ALREADY_DONE_STRICT=shadow (default: log 'would be REFUSED' to state/already_done_gate_shadow.log, credit as before) | enforce | off.
            _adg_mode="${OVN_ALREADY_DONE_STRICT:-shadow}"
            if [ "$_adg_mode" != off ] && [ -f "$SCRIPT_DIR/scripts/ovn_already_done_gate.py" ]; then
              _adg="$(ovn_hto 60 already_done_gate python3 "$SCRIPT_DIR/scripts/ovn_already_done_gate.py" OVERNIGHT_PROGRESS.md "$_ad_ln" "$PWD" "$_df" 2>>"$task_log")"
              if [ "${_adg%% *}" = REFUSE ]; then
                echo "$(date -u +%FT%TZ) $(basename "$PWD") line ${_ad_ln} ${_adg}" >> "$SCRIPT_DIR/state/already_done_gate_shadow.log" 2>/dev/null
                if [ "$_adg_mode" = enforce ]; then
                  echo "--- scout ALREADY-DONE credit REFUSED at line ${_ad_ln} (evidence gate: ${_adg#REFUSE }) - left open ---" >> "$task_log"; continue
                fi
                echo "--- scout ALREADY-DONE credit at line ${_ad_ln} would be REFUSED (evidence gate: ${_adg#REFUSE }) - OVN_ALREADY_DONE_STRICT=${_adg_mode}, crediting anyway ---" >> "$task_log"
              fi
            fi
            # 2026-10-09 (harness-credit-integrity item 7): the scout's say-so is not enough - the item's own VERIFY must not FAIL (OVN_VERIFY_GATE_MODE, default enforce;
            # an item without a VERIFY clause is credited as before). See ovn_credit_verify_gate in scripts/lib_auto_credit.sh.
            _ad_tag="already-done, scout-verified"
            if declare -F ovn_credit_verify_gate >/dev/null 2>&1 && ! ovn_credit_verify_gate OVERNIGHT_PROGRESS.md "$_ad_ln" "$task_log" "scout ALREADY-DONE credit"; then
              # 2026-11-13 (q-already-done-credit): the VERIFY failed - but when the linter proves the VERIFY itself is malformed and scoped evidence shows the item is done, credit by evidence
              # (OVN_ALREADY_DONE_CREDIT, default shadow: logs would-credit, never ticks; the refusal below stands). The refusal counter above already ran (park at 2 stays the brake).
              if declare -F ovn_ad_lint_credit >/dev/null 2>&1 && ovn_ad_lint_credit OVERNIGHT_PROGRESS.md "$_ad_ln" "$task_log" "$PWD"; then
                _ad_tag="already-done, lint-verified"
              else
                echo "--- scout ALREADY-DONE credit REFUSED at line ${_ad_ln} (item's own VERIFY failed) - left open ---" >> "$task_log"; continue
              fi
            fi
            if [ "$_ad_tag" = "already-done, lint-verified" ]; then
              sed -i "${_ad_ln}s/^- \[ \] /- [x] (already-done, lint-verified) /" OVERNIGHT_PROGRESS.md
            else
              sed -i "${_ad_ln}s/^- \[ \] /- [x] (already-done, scout-verified) /" OVERNIGHT_PROGRESS.md
            fi
            declare -F ovn_credit_twins >/dev/null 2>&1 && ovn_credit_twins OVERNIGHT_PROGRESS.md "${_ad_ln}" "$task_log"   # 2026-10-12 (uidcredit): identical open twins (OVN_TWIN_CREDIT, default on)
            git add OVERNIGHT_PROGRESS.md
            if git commit -m "chore(queue): credit already-done item (scout verified ${_df_base})" --quiet -- OVERNIGHT_PROGRESS.md >>"$task_log" 2>&1; then
              _credit_push
              echo "--- credited already-done item at line ${_ad_ln} (matched ${_df_base}) ---" >> "$task_log"
            else
              echo "--- ALREADY-DONE credit commit FAILED at line ${_ad_ln} (matched ${_df_base}) - not credited ---" >> "$task_log"
            fi
            break
          fi
        done
      fi
      # Any-verdict already-satisfied crediting (2026-08-30): the scout sometimes
      # says NEEDS-DECISION/BLOCKED on an item whose fix is ALREADY in the code
      # (e.g. App.vue buttons already have type=button) and explains so in its
      # reasoning. Run the credit helper against the scout log so such items get
      # checked off instead of clean-skipping forever.
      if [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/scripts/ovn_credit_already_satisfied.sh" ]; then
        _SKC="$(ovn_hto "${OVN_CREDIT_HTO:-900}" credit_already_satisfied bash "$SCRIPT_DIR/scripts/ovn_credit_already_satisfied.sh" "$task_log" OVERNIGHT_PROGRESS.md 2>>"$task_log")"; [ $? -eq 124 ] && ovn_hto_restore_file OVERNIGHT_PROGRESS.md   # killed mid-loop: drop its uncommitted ticks
        if echo "$_SKC" | grep -qE 'CREDITED=[1-9]'; then
          git add OVERNIGHT_PROGRESS.md
          if git commit -q -m "chore(queue): credit already-satisfied item (scout verdict path)" -- OVERNIGHT_PROGRESS.md >>"$task_log" 2>&1; then   # 2026-09-30: was 2>> only - "nothing to commit" went to stdout and became the status string
            _credit_push
          fi
        fi
      fi
      echo "no-op(${OVN_VERDICT})"
      return
    fi
    # SCOUT FILE GUARD (2026-10-02): the planner's "FILES:" is force-loaded into aider below with NO size/ban check, so a plan that lists a
    # hard-banned or oversize file (xlite: item "tests/test_battle_persistence.gd - add a test", planner FILES: scripts/battle/battle.gd =
    # 227KB, on .queue-hard-banned-files) builds an 80,456-token request against a 65,536 context -> ContextWindowExceededError, 4 cycles in a
    # row, ~80k tokens burned each, no code ever tried. ovn_park_unworkable.py already parks such items when the ITEM TEXT names the file;
    # this closes the other door (the PLANNER names it). Same banned_list prefix match + size rule, via that script's --scout-guard mode:
    #  - a dropped file is simply never force-loaded (and removed from OVN_SCOUT_FILES);
    #  - if the item cannot proceed without it (its own target is the dropped file, or nothing workable is left in the plan) do NOT run aider:
    #    park the item "[CLAUDE] [unworkable: ...]" (the exact tag the sweep writes) and return no-op(scout-unworkable).
    # Kill switch: OVN_SCOUT_GUARD=off. Size limit: OVN_MAX_FILE_BYTES (default 120000, same as the sweep).
    _ovn_scout_dropped=""
    if [ "${OVN_SCOUT_GUARD:-on}" != "off" ] && [ -f "$SCRIPT_DIR/ovn_park_unworkable.py" ] && { [ -n "$OVN_PLAN" ] || [ -n "$OVN_SCOUT_FILES" ]; }; then
      _sg_item_f="$(mktemp 2>/dev/null || echo "/tmp/ovn_sg_item.$$")"
      _sg_top=""; command -v ovn_resolve_top_item >/dev/null 2>&1 && _sg_top="$(ovn_resolve_top_item "." "$task_log" 2>/dev/null)"
      printf '%s\n%s\n' "${_sg_top#*:}" "$prompt" > "$_sg_item_f"
      _sg_out="$( { echo "$OVN_PLAN" | grep -oE "[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}"; echo "$OVN_SCOUT_FILES"; } | grep -v '^$' | sort -u \
        | ovn_hto 60 park_unworkable python3 "$SCRIPT_DIR/ovn_park_unworkable.py" --scout-guard "$PWD" "${OVN_MAX_FILE_BYTES:-120000}" "$_sg_item_f" 2>>"$task_log")"
      rm -f "$_sg_item_f"
      # ...and the files ALREADY queued for aider: scan_for_new_files() ran right after the scout and loads every existing file named anywhere in the
      # scout reply (its echoed FILES: list included), alphabetically, BEFORE this guard - so a banned/oversize file in the reply is already in
      # FILE_ARGS. Same rules, drop-only (these were not "planned", so they never make the item unworkable).
      if [ "${#FILE_ARGS[@]}" -gt 0 ]; then
        _sg_out="${_sg_out}"$'\n'"$(printf '%s\n' "${FILE_ARGS[@]}" | grep -vxF -e '--file' | grep -v '^$' \
          | ovn_hto 60 park_unworkable python3 "$SCRIPT_DIR/ovn_park_unworkable.py" --scout-guard "$PWD" "${OVN_MAX_FILE_BYTES:-120000}" /dev/null 2>>"$task_log" | grep '^DROP')"
      fi
      _sg_why=""
      while IFS=$'\t' read -r _sg_kind _sg_a _sg_b; do
        case "$_sg_kind" in
          DROP) _ovn_scout_dropped="${_ovn_scout_dropped} ${_sg_a}"
                echo "--- scout-guard: dropped planned file ${_sg_a} (${_sg_b}) - not force-loaded ---" >> "$task_log";;
          UNWORKABLE) _sg_why="$_sg_a";;
        esac
      done <<< "$_sg_out"
      if [ -n "$_ovn_scout_dropped" ]; then
        OVN_SCOUT_FILES="$(printf '%s\n' "$OVN_SCOUT_FILES" | grep -vxF -f <(printf '%s\n' $_ovn_scout_dropped) || true)"
        _sg_fa=(); _sg_i=0
        while [ "$_sg_i" -lt "${#FILE_ARGS[@]}" ]; do
          if [ "${FILE_ARGS[$_sg_i]}" = "--file" ] && case " $_ovn_scout_dropped " in *" ${FILE_ARGS[$((_sg_i+1))]:-} "*) true;; *) false;; esac; then
            _sg_i=$((_sg_i+2)); continue
          fi
          _sg_fa+=("${FILE_ARGS[$_sg_i]}"); _sg_i=$((_sg_i+1))
        done
        FILE_ARGS=("${_sg_fa[@]+"${_sg_fa[@]}"}")
        # the plan TEXT is pasted into the implement prompt and aider silently auto-adds any repo file named in the message text (see the
        # OVERNIGHT_PROGRESS.md note above), so break the dropped path token itself (scripts/battle/battle.gd -> scripts/battle/battle_gd)
        for _sg_d in $_ovn_scout_dropped; do OVN_PLAN="${OVN_PLAN//"$_sg_d"/${_sg_d//./_}}"; done
      fi
      if [ -n "$_sg_why" ]; then
        echo "--- scout-guard: item is unworkable without the dropped file (${_sg_why}); skipping implement + parking the item ---" >> "$task_log"
        _sg_parked=0
        if [ -f OVERNIGHT_PROGRESS.md ] && [ -n "$_sg_top" ]; then
          # the line ovn_item_guard.sh/record_outcome resolve for this cycle (scout-file match, else the top open line - the ongoing lanes are told
          # to work the top item, and in the xlite incident the planner's battle.gd is in NO item line, so a name-match requirement would never park it)
          _sg_ln="${_sg_top%%:*}"
          if [ "$(ovn_hto 60 park_unworkable python3 "$SCRIPT_DIR/ovn_park_unworkable.py" --park-line OVERNIGHT_PROGRESS.md "$_sg_ln" "$_sg_why" 2>>"$task_log")" = "PARKED=1" ]; then
            git add OVERNIGHT_PROGRESS.md
            if git commit -q -m "chore(queue): park unworkable item (scout planned a banned/oversize file)" >>"$task_log" 2>&1; then
              timeout 30 git push origin "$branch" --quiet 2>>"$task_log" \
                || { timeout 30 git pull --rebase origin "$branch" >>"$task_log" 2>&1 && timeout 30 git push origin "$branch" --quiet 2>>"$task_log"; } \
                || { git rebase --abort >/dev/null 2>&1 || true; echo "--- scout-guard: park push failed; the tag may be lost on the next reset ---" >> "$task_log"; }
              echo "--- scout-guard: parked item at line ${_sg_ln} ---" >> "$task_log"
              _sg_parked=1
            fi
          else
            echo "--- scout-guard: not parking (resolved line missing/already parked; the fail/no-op streak caps still apply) ---" >> "$task_log"
          fi
        fi
        # parked -> the item left the doable set, so ovn_item_guard.sh must NOT bill this cycle to whatever line is now on top (it exits early on the
        # exact string below); not parked -> the "-unparked" variant keeps counting on the normal no-op streak so the item still ends up AUTO-SKIPped.
        if [ "$_sg_parked" = 1 ]; then echo "no-op(scout-unworkable)"; else echo "no-op(scout-unworkable-unparked)"; fi
        return
      fi
    fi
    # SCOUT GROUNDING (2026-10-02, harness Y2): the scout's FILES: list is checked against the repo before anything is force-loaded. A planned file that
    # does not exist is substituted when exactly one real file matches (path suffix / same basename / close basename), dropped when none or several
    # match, and an item-named new file is kept; if the scout listed files and none is workable (and nothing else is loaded) the cycle no-ops with
    # reason scout-ungrounded instead of editing a fiction. Symbol resolution adds the defining file of a function/class the item names but the scout
    # omitted (bounded: <=6 extra files, <=120KB each and in total). Kill switch: OVN_SCOUT_GROUND=off. Python helper: ovn_scout_ground.py.
    if [ "${OVN_SCOUT_GROUND:-on}" != "off" ] && [ -f "$SCRIPT_DIR/ovn_scout_ground.py" ] && [ "$OVN_VERDICT" != "NEEDS-DECISION" ]; then
      _sgr_item_f="$(mktemp 2>/dev/null || echo "/tmp/ovn_sgr_item.$$")"
      _sgr_top=""; command -v ovn_resolve_top_item >/dev/null 2>&1 && _sgr_top="$(ovn_resolve_top_item "." "$task_log" 2>/dev/null)"
      printf '%s\n%s\n' "${_sgr_top#*:}" "$prompt" > "$_sgr_item_f"
      _sgr_out="$(ovn_hto 60 scout_ground python3 "$SCRIPT_DIR/ovn_scout_ground.py" "$PWD" "$task_log" "$_sgr_item_f" "${OVN_MAX_FILE_BYTES:-120000}" 2>>"$task_log")"
      rm -f "$_sgr_item_f"
      _sgr_ungrounded=""
      while IFS=$'\t' read -r _sgr_kind _sgr_a _sgr_b; do
        case "$_sgr_kind" in
          SUBST) echo "--- scout-grounding: planned file ${_sgr_a} does not exist; substituted the one real match ${_sgr_b} ---" >> "$task_log"
                 OVN_SCOUT_FILES="$(printf '%s\n' "$OVN_SCOUT_FILES" | grep -vxF -- "$_sgr_a" || true)"$'\n'"${_sgr_b}"
                 OVN_PLAN="${OVN_PLAN//"$_sgr_a"/$_sgr_b}";;
          DROP)  echo "--- scout-grounding: dropped planned file ${_sgr_a} (${_sgr_b}) ---" >> "$task_log"
                 OVN_SCOUT_FILES="$(printf '%s\n' "$OVN_SCOUT_FILES" | grep -vxF -- "$_sgr_a" || true)"
                 OVN_PLAN="${OVN_PLAN//"$_sgr_a"/${_sgr_a//./_}}";;
          ADD)   echo "--- scout-grounding: added ${_sgr_a} (${_sgr_b}) ---" >> "$task_log"
                 OVN_SCOUT_FILES="${OVN_SCOUT_FILES}"$'\n'"${_sgr_a}";;
          UNGROUNDED) _sgr_ungrounded="$_sgr_a";;
        esac
      done <<< "$_sgr_out"
      if [ -n "$_sgr_ungrounded" ] && [ "${#FILE_ARGS[@]}" -eq 0 ]; then
        echo "--- scout-grounding: ${_sgr_ungrounded}; no workable file anywhere - skipping implement this cycle ---" >> "$task_log"
        echo "no-op(scout-ungrounded)"
        return
      fi
    fi
    # Force-load the file(s) the PLAN names so the model can actually execute its own
    # plan. scan_for_new_files loads alphabetically-first path tokens up to a cap and
    # was dropping the planned target (e.g. it planned ImportView.vue but loaded the
    # alphabetically-earlier test_auth.py from the item list, so the implement had the
    # wrong file open and no-oped). The PLAN's target always wins now.
    #
    # UNGROUNDED-PLAN GUARD prep (2026-09-29): capture whether the scout named ANY
    # file-shaped token at all (existing or not-yet-created) BEFORE the "-f" existence
    # filter below drops it - a brand-new-file task legitimately names a path that
    # doesn't exist yet (aider will create it), so "FILE_ARGS ends up empty" alone
    # can't distinguish that valid case from a scout that named NO file whatsoever.
    # See the empty-check right after both force-load attempts, below.
    #
    # Filtered stricter than the raw "word.word"-shaped regex the force-load loop
    # itself uses just below (deliberately NOT changing that loop's own extraction -
    # this is a separate, guard-only signal): requires either a real path separator
    # or a recognized code/doc file extension. Confirmed necessary live: the
    # fabricated billwatch is_prime plan's own text ("a call to sympy.isprime") would
    # otherwise itself match the loose regex as a false-positive "candidate" (dot +
    # 1-8 alnum chars matches "sympy.isprime" same as it matches a real
    # "foo/bar.py"), silently defeating this exact guard for the exact case it exists
    # to catch.
    # 2026-10-11 (gutparity X7a): a path-like token with '/' and no dot (a DIRECTORY: "scripts/battle/enemy_fattle") is grounding too (ovn_plan_path_tokens: it exists, has >= 2
    # slashes, or starts at an existing top-level dir - "and/or" never counts). OVN_UNGROUNDED_PATHS=off restores the dotted-extension-only tokens. The open top item's own head
    # path (ovn_item_head_path) is grounding ONLY for a whole-FILE DELETE plan (OVN_UNGROUNDED_HEAD_PATH=delete, the default; ovn_is_delete_intent on the plan): a delete plan
    # legitimately names no file ("Delete the inert Elevation class file ... FILES: NONE" - 59 historical zero-token no-ops), while the item's own head path is the real target.
    # For any other plan it stays off: nearly every queue item starts with its own path ("[T1] app/foo.py - ..."), so counting it would make EVERY plan grounded and retire the
    # guard (sc_ungrounded: PLAN "make it better somehow" FILES NONE must stay a no-op). =on applies it to every plan (not recommended); =off disables it.
    _ovn_cand_extra=""
    if [ "${OVN_UNGROUNDED_PATHS:-on}" != off ] && declare -F ovn_plan_path_tokens >/dev/null 2>&1; then
      _ovn_cand_top=""
      case "${OVN_UNGROUNDED_HEAD_PATH:-delete}" in
        on) _ovn_head_ok=1;;
        delete) _ovn_head_ok=0; declare -F ovn_is_delete_intent >/dev/null 2>&1 && ovn_is_delete_intent "$OVN_PLAN" && _ovn_head_ok=1;;
        *) _ovn_head_ok=0;;
      esac
      [ "$_ovn_head_ok" = 1 ] && command -v ovn_resolve_top_item >/dev/null 2>&1 && _ovn_cand_top="$(ovn_resolve_top_item "." "$task_log" 2>/dev/null)"
      _ovn_cand_extra="$( { printf '%s\n' "$OVN_PLAN" | ovn_plan_path_tokens; [ -n "$_ovn_cand_top" ] && ovn_item_head_path "${_ovn_cand_top#*:}"; } 2>/dev/null)"
    fi
    _ovn_candidate_tokens="$( { echo "$OVN_PLAN" | grep -oE "[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}"; echo "$OVN_SCOUT_FILES"; echo "$_ovn_cand_extra"; } \
      | grep -E '/|\.(py|ts|tsx|js|jsx|vue|gd|kt|java|go|rb|rs|c|cpp|h|hpp|md|ya?ml|json|toml|cfg|ini|sh|txt|xml|gradle|properties|env)$' \
      | sort -u)"
    if [ -n "$OVN_PLAN" ] || [ -n "$OVN_SCOUT_FILES" ]; then
      for _pf in $( { echo "$OVN_PLAN" | grep -oE "[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}"; echo "$OVN_SCOUT_FILES"; } | sort -u); do
        [ -f "$_pf" ] || continue
        case "$_pf" in *.md) continue;; esac
        case " $_ovn_scout_dropped " in *" $_pf "*) continue;; esac   # 2026-10-02 scout-guard: banned/oversize planned file
        case " ${FILE_ARGS[*]} " in *" $_pf "*) continue;; esac
        if [ -n "$protected_files" ]; then case " $protected_files " in *" $_pf "*) continue;; esac; fi
        FILE_ARGS+=(--file "$_pf")
        echo "--- force-loaded PLAN target file: $_pf ---" >> "$task_log"
      done
    fi
    # 2026-09-29 FIX: when the scout/plan-named file doesn't exist on disk, the loop
    # above (correctly) skips force-loading it rather than crashing - but that leaves
    # FILE_ARGS empty with no ground truth, and the model is then told "execute NOW,
    # do not ask to see more files" against a plan that names a real function by name
    # (e.g. `validate_cast_device_info`) living in a file the scout guessed wrong
    # (e.g. it said iptv-backend/app/services/cast_service.py; the function actually
    # lives in iptv-backend/app/models/stream.py). Confirmed live: iptv_apps burned 5
    # separate cycles (2026-09-29 01:32-02:23 CDT, ~14k tokens sent each) hallucinating
    # test content against a nonexistent cast_service.py before a differently-routed
    # decomposition pass landed the real implementation elsewhere. Recover by grepping
    # the actual repo for a definition of any backtick-quoted identifier named in the
    # original item text ($prompt) - a real source-code search, not another guess -
    # and force-loading the first genuine match. Only fires when the loop above found
    # NOTHING to load; never overrides a legitimate scout/plan file.
    if [ "${#FILE_ARGS[@]}" -eq 0 ] && [ -n "$prompt" ]; then
      for _ident in $(printf '%s' "$prompt" | grep -oE '`[A-Za-z_][A-Za-z0-9_]*`' | tr -d '`' | sort -u); do
        _def_hit="$(grep -rlE "(^|[^.[:alnum:]_])(def|function|const|class) +${_ident}([[:space:](]|=)" \
          --include='*.py' --include='*.ts' --include='*.js' --include='*.vue' --include='*.gd' . 2>/dev/null \
          | grep -vE '/(tests?|__pycache__|node_modules|\.venv|\.git)/' \
          | grep -vE '(^|/)test_[^/]+$|_test\.[a-z]+$|\.test\.[a-z]+$' \
          | head -1)"
        if [ -n "$_def_hit" ] && [ -f "$_def_hit" ]; then
          _def_hit="${_def_hit#./}"
          case " ${FILE_ARGS[*]} " in *" $_def_hit "*) continue;; esac
          if [ -n "$protected_files" ]; then case " $protected_files " in *" $_def_hit "*) continue;; esac; fi
          FILE_ARGS+=(--file "$_def_hit")
          echo "--- force-loaded real definition of \`${_ident}\` (scout's guessed file didn't exist): $_def_hit ---" >> "$task_log"
        fi
      done
    fi
    # UNGROUNDED-PLAN GUARD (2026-09-29): a PROCEED verdict where the scout named NO
    # file-shaped token AT ALL (not even a not-yet-created one - see _ovn_candidate_tokens
    # above, captured before the existence filter) AND both force-load attempts still leave
    # FILE_ARGS empty is not a real, executable plan - it's a scout that invented a plan
    # with nothing behind it. Deliberately does NOT fire just because FILE_ARGS is empty -
    # a legitimate brand-new-file task names its target path (which fails the "-f" check
    # but is a real candidate token), so that case is correctly excluded here and still
    # reaches implement as before.
    #
    # Confirmed live on billwatch, TWICE in one hour (17:30 and 18:30 CDT): the scout
    # answered "VERDICT: PROCEED PLAN: Replace the custom is_prime function with a call to
    # sympy.isprime and add sympy to requirements. FILES: NONE" - this is aider's own
    # built-in udiff-format few-shot example (mathweb/flask/app.py's is_prime ->
    # sympy.isprime demo), which the 27B reproduced verbatim as if it were the real task,
    # with no actual grounding in this repo's real backlog item and no file-shaped token
    # anywhere in its own PLAN/FILES text. This always reached the implement stage with
    # FILE_ARGS empty and OVN_PLAN set to the fabricated text, wrapped in "Execute it
    # NOW... do NOT re-plan, do NOT re-explore, do NOT ask to see more files" - the model's
    # own transcript shows it correctly recognizing the plan didn't match anything real
    # ("I genuinely cannot produce a correct diff without knowing which file contains
    # is_prime... the previous context was from a completely different codebase") and
    # refusing to fabricate a fake diff, but only after burning a full implement-stage call
    # (13-28k tokens) it never had a chance of completing. A PROCEED verdict with no named
    # file at all is functionally the same dead end as BLOCKED/NEEDS-DECISION (see that
    # short-circuit above) - short-circuit here too instead of forcing a blind implement
    # attempt against an ungrounded plan.
    if [ "$OVN_VERDICT" = "PROCEED" ] && [ -z "$_ovn_candidate_tokens" ] && [ "${#FILE_ARGS[@]}" -eq 0 ]; then
      echo "--- scout verdict=PROCEED but named zero file-shaped tokens anywhere in PLAN/FILES (plan may be fabricated/ungrounded); skipping implement this cycle ---" >> "$task_log"
      echo "no-op(ungrounded-plan)"
      return
    fi
    if [ -n "$OVN_PLAN" ]; then
      full_prompt="You already analyzed this task and chose a plan and the files you need. Execute it NOW and produce the actual code diff. Do NOT re-plan, do NOT re-explore, do NOT ask to see more files. If the plan proves wrong mid-edit, correct it, but this pass MUST end in a concrete change.

Your plan: ${OVN_PLAN}

--- Task ---
${full_prompt}"
    fi
    # Architect-mode pilot (2026-09-04, gated OVN_ARCHITECT=1): hard/multi-file items get
    # aider's structured plan->edit (same 27B as editor). Simple items keep the fast path.
    ARCH_ARGS=()
    if [ "${OVN_ARCHITECT:-0}" = 1 ] && echo "$prompt" | grep -qiE '\[T[345]\]|refactor|multi-file|multiple files|architect|generics|type-heavy'; then
      ARCH_ARGS=(--architect --auto-accept-architect)
      echo "--- architect mode ON for this hard item ---" >> "$task_log"
    fi
    ovn_autotest_base_export "$(basename "$PWD")" "$BEFORE_SHA" "$SCRIPT_DIR/state"   # in-loop test feedback fix (per-repo opt-in)
    ATTEMPT=1
    # 2026-10-09 (harness-credit-integrity item 10): at most ONE retry per failure shape inside this cycle (OVN_UDIFF_RETRY=off disables both)
    _ovn_retry_nm=0; _ovn_retry_unf=0; _ovn_retry_una=0; _ovn_una_refused=0
    while [ "$ATTEMPT" -le "$MAX_IMPLEMENT_ATTEMPTS" ]; do
      echo "--- implement attempt ${ATTEMPT}/${MAX_IMPLEMENT_ATTEMPTS} (${#FILE_ARGS[@]} file(s) pre-loaded) ---" >> "$task_log"
      _ovn_att_sha="$(git rev-parse HEAD)"; _ovn_att_off="$(wc -c < "$task_log" 2>/dev/null | tr -d ' ')"
      ovn_phase generation start "attempt=${ATTEMPT}"
      timeout "$aider_timeout" aider "${AIDER_BASE_ARGS[@]}" \
        ${ARCH_ARGS[@]+"${ARCH_ARGS[@]}"} \
        ${TEST_ARGS[@]+"${TEST_ARGS[@]}"} \
        ${READ_ARGS[@]+"${READ_ARGS[@]}"} \
        ${PROGRESS_READ_ARGS[@]+"${PROGRESS_READ_ARGS[@]}"} \
        ${FILE_ARGS[@]+"${FILE_ARGS[@]}"} \
        --message "${full_prompt}" \
        >> "$task_log" 2>&1
      AIDER_EXIT=$?
      ovn_phase generation end "rc=${AIDER_EXIT}"

      # Oversized-context guard (2026-09-06): if this item blew past the model's window
      # (litellm 400 exceed_context_size — seen at 70-115K tokens), stop NOW instead of
      # retrying and re-sending 100k-token requests. Logged as oversized so it can be trimmed.
      if grep -q "exceed_context_size" "$task_log" 2>/dev/null; then
        echo "--- item exceeded the context window (oversized) — skipping; trim/split it ---" >> "$task_log"
        echo "skip(oversized-context)"; return
      fi

      # 2026-10-09 (item 10): classify THIS aider invocation's output (lib_fixup.sh ovn_aider_attempt_verdict) before deciding what the exit state means
      if [ "${OVN_UDIFF_RETRY:-on}" != off ] && declare -F ovn_aider_attempt_verdict >/dev/null 2>&1 && declare -F ovn_udiff_retry_decision >/dev/null 2>&1; then
        _ovn_slice="$(mktemp 2>/dev/null || echo "/tmp/ovn_slice.$$")"
        tail -c +$(( ${_ovn_att_off:-0} + 1 )) "$task_log" > "$_ovn_slice" 2>/dev/null
        _ovn_verdict="$(ovn_aider_attempt_verdict "$_ovn_slice")"; rm -f "$_ovn_slice"
        echo "--- aider attempt ${ATTEMPT} verdict: ${_ovn_verdict} ---" >> "$task_log"
        _ovn_moved=0; { [ "$(git rev-parse HEAD)" != "$_ovn_att_sha" ] || [ -n "$(git status --porcelain --untracked-files=no 2>/dev/null)" ]; } && _ovn_moved=1
        # 2026-10-13 (night review xlite F6): a udiff hunk with NO context/removed lines on a >300-line file is appended at the END of the file by aider ('Applied edit' looks fine,
        # then the build gate fails, the fix-up removes the stray lines and the net-zero guard resets the cycle: 3 identical cycles). Discard it and retry once with a targeted nudge;
        # a second occurrence refuses early (no-op(unanchored-hunk)). OVN_UDIFF_UNANCHORED=shadow only logs, =off disables (OVN_UDIFF_RETRY=off, which gates this whole block, does too).
        if [ "${OVN_UDIFF_UNANCHORED:-on}" != off ] && [ "$_ovn_moved" = 1 ] && declare -F ovn_udiff_unanchored_scan >/dev/null 2>&1; then
          _ovn_slice2="$(mktemp 2>/dev/null || echo "/tmp/ovn_slice2.$$")"
          tail -c +$(( ${_ovn_att_off:-0} + 1 )) "$task_log" > "$_ovn_slice2" 2>/dev/null
          _ovn_una_out="$(ovn_udiff_unanchored_scan "$_ovn_slice2" "$PWD" "$_ovn_att_sha")"; rm -f "$_ovn_slice2"
          _ovn_una_found=0; [ -n "$_ovn_una_out" ] && _ovn_una_found=1
          case "$(ovn_udiff_unanchored_decision "$_ovn_una_found" "$_ovn_retry_una")" in
            reset-retry)
              _ovn_retry_una=1
              echo "--- UDIFF-UNANCHORED: ${_ovn_una_out%%$'\n'*} - hunk has no anchor and was appended at EOF; resetting to ${_ovn_att_sha:0:12} and retrying once with the anchor nudge ---" >> "$task_log"
              git reset --hard "$_ovn_att_sha" --quiet; git clean -fd --quiet 2>/dev/null
              full_prompt="${full_prompt}

$(ovn_udiff_unanchored_nudge_text "$_ovn_una_out")"
              continue ;;
            refuse)
              _ovn_una_refused=1
              echo "--- UDIFF-UNANCHORED: ${_ovn_una_out%%$'\n'*} - the unanchored hunk came back again after the nudge; resetting to ${_ovn_att_sha:0:12} and refusing early (no net-zero cycle) ---" >> "$task_log"
              git reset --hard "$_ovn_att_sha" --quiet; git clean -fd --quiet 2>/dev/null
              break ;;
            shadow)
              echo "--- UDIFF-UNANCHORED (shadow): ${_ovn_una_out%%$'\n'*} - would reset and retry with the anchor nudge ---" >> "$task_log" ;;
          esac
        fi
        case "$(ovn_udiff_retry_decision "$_ovn_verdict" "$_ovn_retry_nm" "$_ovn_retry_unf" "$_ovn_moved")" in
          reset-retry)
            # a hunk failed to apply AFTER earlier hunks did: aider committed a half-applied edit. Discard it and retry once from the pre-attempt state.
            _ovn_retry_nm=1
            echo "--- UDIFF-RETRY: NoMatch after a partial apply; resetting to ${_ovn_att_sha:0:12} and retrying once ---" >> "$task_log"
            git reset --hard "$_ovn_att_sha" --quiet; git clean -fd --quiet 2>/dev/null
            continue ;;
          nudge-retry)
            # the reply carried diff-looking text aider could not use (inline / zero-context / blank-only): ask once for a proper fenced diff instead of giving up
            _ovn_retry_unf=1
            echo "--- UDIFF-RETRY: no-edit-unfenced; retrying once in this cycle with the fenced-diff nudge ---" >> "$task_log"
            full_prompt="${full_prompt}

$(ovn_udiff_nudge_text)"
            continue ;;
        esac
      fi

      NOW_SHA="$(git rev-parse HEAD)"
      if [ "$NOW_SHA" != "$BEFORE_SHA" ]; then
        # Junk-only-commit guard (2026-08-16 hardening): aider auto-commits
        # whatever it wrote, including a junk file - naively breaking here
        # on "a commit happened" wastes the whole cycle, since the next
        # attempt (which would load the very files the model just asked
        # for, via scan_for_new_files below) never runs. If every file this
        # attempt touched is junk, discard it and keep iterating instead of
        # treating "a commit happened" as "real progress happened."
        CHANGED_FILES="$(git diff --name-only "$BEFORE_SHA" "$NOW_SHA" -- .)"
        JUNK_FILES="$(echo "$CHANGED_FILES" | grep -E "$JUNK_FILE_PATTERN" || true)"
        NONJUNK_FILES="$(echo "$CHANGED_FILES" | grep -vE "$JUNK_FILE_PATTERN" | grep -v '^$' || true)"
        if [ -n "$JUNK_FILES" ] && [ -z "$NONJUNK_FILES" ]; then
          echo "--- attempt ${ATTEMPT} only committed junk file(s), discarding and retrying: ---" >> "$task_log"
          echo "$JUNK_FILES" >> "$task_log"
          git reset --hard "$BEFORE_SHA" --quiet
          if [ "$ATTEMPT" -eq "$MAX_IMPLEMENT_ATTEMPTS" ] || ! scan_for_new_files; then
            break
          fi
          ATTEMPT=$((ATTEMPT + 1))
          continue
        fi
        break
      fi
      if [ "$ATTEMPT" -eq "$MAX_IMPLEMENT_ATTEMPTS" ] || ! scan_for_new_files; then
        break
      fi
      ATTEMPT=$((ATTEMPT + 1))
    done

    AFTER_SHA="$(git rev-parse HEAD)"
    if [ "${_ovn_una_refused:-0}" = 1 ] && [ "$AFTER_SHA" = "$BEFORE_SHA" ]; then
      emit_alert warn "$id" "unanchored udiff hunk on a large file came back twice; cycle refused early (nothing pushed)"
      echo "no-op(unanchored-hunk)"
      return
    fi

    # DELETE: trailer handling (2026-08-25). Deleting a file via aider's udiff
    # format makes the model reproduce the ENTIRE file as removed lines — for a
    # large file that blows the 600s budget and times out every cycle (this
    # auto-disabled gitlark on seven "delete a dead service" items). So the
    # model is told (STANDARDS_SUFFIX) NOT to edit a file to delete it, and to
    # instead emit a 'DELETE: <path>' line; the runner removes it here with a
    # cheap git rm. Grep the task log (catches it whether the model put it in a
    # commit message or just its reply); only remove paths that actually exist.
    _ovn_del_already=0
    DEL_PATHS="$(grep -oE '^[[:space:]]*(-[[:space:]]*)?DELETE:[[:space:]]*[A-Za-z0-9_./-]+' "$task_log" 2>/dev/null | sed -E 's/.*DELETE:[[:space:]]*//' | sort -u)"
    if [ -n "$DEL_PATHS" ]; then
      del_did=0; _ovn_del_gone=0; _ovn_del_other=0
      while IFS= read -r dp; do
        [ -z "$dp" ] && continue
        # 2026-10-17 (xlite cell_ring): a `DELETE: X.gd.uid` / `X.png.import` trailer is a SIDECAR of X. When X was REFUSED (importer guard) or is otherwise still present, removing only its sidecar
        # is a bogus partial delete: it was the lone net diff of 3 cycles, recorded `landed pushed(tests:pass)` for a change that deleted nothing real. Skip it while the owner file exists.
        case "$dp" in
          *.uid|*.import)
            if [ "${OVN_DELETE_SIDECAR_OWNER_GUARD:-on}" != off ] && [ -f "${dp%.*}" ]; then
              echo "--- DELETE trailer: ${dp} is a sidecar of ${dp%.*}, which is still present - skipped (a sidecar never goes before its owner) ---" >> "$task_log"
              _ovn_del_other=$((_ovn_del_other + 1)); continue
            fi ;;
        esac
        if [ -f "$dp" ] && [ "${OVN_DELETE_TRAILER_IMPORTER_GUARD:-on}" != off ] && [ -f "${SCRIPT_DIR:-.}/scripts/ovn_delete_executor.py" ] && git ls-files --error-unmatch -- "$dp" >/dev/null 2>&1 \
           && _ovn_dt_chk="$(timeout 60 python3 "${SCRIPT_DIR:-.}/scripts/ovn_delete_executor.py" importers "$PWD" "$dp" $(printf '%s\n' "$DEL_PATHS" | grep -vxF -- "$dp") 2>/dev/null)" \
           && case "$_ovn_dt_chk" in "SKIP"*referenced\ by:*) true;; *) false;; esac; then
          # 2026-10-12 (uidcredit X4): a DELETE trailer used to rm a file other tracked files still import (xlite cell_ring.gd: build red, fix-up regenerated it lossy and
          # silently reverted a refactor). Same importer scan the deterministic executor uses; refuse, keep the file and let the cycle finish. OVN_DELETE_TRAILER_IMPORTER_GUARD=off disables.
          echo "--- DELETE trailer REFUSED: ${dp} ${_ovn_dt_chk#SKIP$'\t'} ---" >> "$task_log"
          _ovn_del_other=$((_ovn_del_other + 1))
        elif [ -f "$dp" ]; then
          git rm -q -- "$dp" 2>>"$task_log" && { echo "--- DELETE trailer: removed ${dp} ---" >> "$task_log"; del_did=1
            # 2026-10-12 (uidcredit): the Godot sidecar (<dp>.uid / <dp>.import) goes with the file, in the same commit
            if declare -F ovn_delete_sidecars >/dev/null 2>&1; then _ovn_del_sc="$(ovn_delete_sidecars "$PWD" "$dp" 2>>"$task_log")"; [ -n "$_ovn_del_sc" ] && echo "--- DELETE trailer: removed sidecar(s) of ${dp}: ${_ovn_del_sc//$'\n'/ } ---" >> "$task_log"; fi; true; } || _ovn_del_other=$((_ovn_del_other + 1))
        elif [ -e "$dp" ] || [ -L "$dp" ] || [ "$dp" = "." ] || [ "$dp" = ".." ] || case "/$dp/" in */../*|*//*) true;; *) false;; esac; then
          # h13 review: a directory / dangling symlink / '.' / '..' / traversal is NOT "already deleted" (git history of '.' always has a deletion)
          _ovn_del_other=$((_ovn_del_other + 1))
        elif [ -n "$(git --literal-pathspecs log --diff-filter=D --format=%h -1 -- "$dp" 2>/dev/null)" ]; then
          # h13: already absent AND git history shows it was tracked then deleted: that is "done", not a silent ignore
          echo "--- DELETE trailer: ${dp} is already deleted (git history) ---" >> "$task_log"
          _ovn_del_gone=$((_ovn_del_gone + 1))
        else
          _ovn_del_other=$((_ovn_del_other + 1))
        fi
      done <<< "$DEL_PATHS"
      [ "$del_did" -eq 0 ] && [ "$_ovn_del_gone" -gt 0 ] && [ "$_ovn_del_other" -eq 0 ] && _ovn_del_already=1
      if [ "$del_did" -eq 1 ] && ! git diff --cached --quiet; then
        git commit -q -m "chore: remove file(s) per DELETE trailer (aider can't cheaply delete via udiff)"
        AFTER_SHA="$(git rev-parse HEAD)"
      fi
    fi

    # Working-tree residue guard (2026-08-16 hardening): if nothing got
    # committed (e.g. an attempt timed out mid-write, or staged a file it
    # never committed), leftover staged/untracked/modified state would
    # otherwise persist into the NEXT cycle's git status, since this
    # directory is reused across cycles rather than freshly cloned each
    # time. Caught live: a `git grep -l "defineStore" ...` junk file left
    # staged-then-modified after a no-op cycle. Since nothing here was ever
    # committed, none of it is "real" progress by this script's own
    # definition - safe to discard unconditionally.
    #
    # 2026-09-28 SALVAGE CHECK: "unconditionally" above was too strong in one confirmed
    # shape. aider is invoked with --auto-test (edit -> run the test command -> commit
    # only if it passes), wrapped in `timeout "$aider_timeout" aider ...`. When the test
    # step itself is slow, the outer timeout can fire AFTER the test genuinely passed but
    # BEFORE aider's own commit step runs, leaving a real, currently-passing change sitting
    # uncommitted - which this guard then silently threw away and scored as a bad no-op.
    # Confirmed live on billwatch (logs/20260923-121347/ongoing-billwatch.log): a vitest
    # run showed a clean "2 passed (2)" result, then the log ended immediately - no
    # aider "Commit ..." line, no error, no further turn, unlike every OTHER
    # successful flow (which always continues with aider's own commit line + downstream
    # checks). Historical base rate is low (~2% of discards fleet-wide showed this exact
    # fingerprint vs genuine errors/stalls/crashes in the rest), so this stays a narrow,
    # cheap-gated check, not a general "trust the log" mechanism: a loose, fast grep for
    # any test-runner "passed" signal decides whether it's even worth the cost of
    # re-verifying (skips the common case - genuine junk - for free); the actual
    # commit-or-discard decision NEVER trusts that log text alone (it could be stale or
    # misleading) - it always independently re-runs the SAME verification the post-commit
    # path uses (run_repo_verification) against the CURRENT working tree, right now, and
    # only salvages on an explicit fresh "pass".
    if [ "$AFTER_SHA" = "$BEFORE_SHA" ] && [ -n "$(git status --porcelain)" ]; then
      _RESIDUE_SALVAGED=0
      if grep -qiE 'passed|[0-9]+ ok\b' "$task_log" 2>/dev/null; then
        _RESIDUE_VERIFY="$(run_repo_verification)"
        if [ "$_RESIDUE_VERIFY" = "pass" ]; then
          echo "--- working-tree residue independently re-verified as PASSING - salvaging instead of discarding ---" >> "$task_log"
          git add -A; ovn_unstage_abs_symlinks "$PWD"
          # q-stage-quality (2026-11-28): never salvage a 0-byte test file (TAA 4c96b8b9, billwatch 8aac6ec9); OVN_EMPTYTEST_COMMIT=shadow|off
          _ovn_sv_dropped="$(declare -F ovn_drop_staged_empty_tests >/dev/null 2>&1 && ovn_drop_staged_empty_tests "$PWD" salvage 2>>"$task_log")"
          [ -z "$_ovn_sv_dropped" ] || echo "--- salvage: dropped 0-byte test file(s) $(echo "$_ovn_sv_dropped" | tr '\n' ' ')---" >> "$task_log"
          if git diff --cached --quiet 2>/dev/null; then
            echo "--- salvage: nothing left to commit after dropping empty test file(s) - falling back to discard ---" >> "$task_log"
          elif git commit -q -m "chore(queue): salvage working-tree residue independently verified as passing (likely cut off by a timeout before its own commit)" 2>>"$task_log"; then
            AFTER_SHA="$(git rev-parse HEAD)"
            _RESIDUE_SALVAGED=1
          else
            echo "--- salvage commit failed - falling back to discard ---" >> "$task_log"
          fi
        else
          echo "--- residue re-verify came back '${_RESIDUE_VERIFY:-no signal}', not a clean pass - discarding ---" >> "$task_log"
        fi
      fi
      if [ "$_RESIDUE_SALVAGED" -eq 0 ]; then
        echo "--- discarding uncommitted working-tree residue from an incomplete attempt ---" >> "$task_log"
        git status --porcelain >> "$task_log"
        git reset --hard "$BEFORE_SHA" --quiet
        git clean -fd --quiet
      fi
    fi

    # Implement-pass already-satisfied crediting (2026-08-30): THE #1 remaining
    # no-op. Items already done in code (scout says PROCEED, but implement finds
    # them satisfied -> no diff, no commit) never got checked off, so they were
    # re-faced every cycle forever. The helper harvests the file named right
    # before each "already done" admission and checks off the matching item.
    # Only runs when NOTHING committed this cycle.
    # 2026-10-10 (harness R10, BX-02): a "no edit" caused by an API/context error is NOT an already-satisfied finding. xlite 02:32 CDT: the implement call failed with
    # ContextWindowExceededError (98,084 > 65,536 tokens), the model never saw the item, and this credit then matched file/symbol NAMES in the log's own plan/error text and
    # ticked get_max_directive_value T1/T2 (the function does not exist; the dependent item was then unsatisfiable and was parked after 440k tokens). With an API/context
    # error anywhere in the attempt log nothing is name-match credited: the cycle falls through to the existing error(model/API error) status. OVN_IMPL_CREDIT_API_GUARD=off disables.
    _ac_apierr=0
    if [ "${OVN_IMPL_CREDIT_API_GUARD:-on}" != off ] && [ "$AFTER_SHA" = "$BEFORE_SHA" ] && declare -F ovn_log_has_api_error >/dev/null 2>&1 && ovn_log_has_api_error "$task_log"; then _ac_apierr=1
      echo "--- implement-pass already-satisfied credit SKIPPED: the attempt log shows an API/context error (ContextWindowExceeded/BadRequest/API), so 'no edit' means the model never worked the item - nothing name-match credited ---" >> "$task_log"
    fi
    if [ "$_ac_apierr" = 0 ] && [ "$AFTER_SHA" = "$BEFORE_SHA" ] && [ -f "OVERNIGHT_PROGRESS.md" ] && [ -f "$SCRIPT_DIR/scripts/ovn_credit_already_satisfied.sh" ]; then
      _AC_OUT="$(ovn_hto "${OVN_CREDIT_HTO:-900}" credit_already_satisfied bash "$SCRIPT_DIR/scripts/ovn_credit_already_satisfied.sh" "$task_log" OVERNIGHT_PROGRESS.md 2>>"$task_log")"; [ $? -eq 124 ] && ovn_hto_restore_file OVERNIGHT_PROGRESS.md   # killed mid-loop: drop its uncommitted ticks
      echo "$_AC_OUT" >> "$task_log"
      if echo "$_AC_OUT" | grep -qE 'CREDITED=[1-9]'; then
        git add OVERNIGHT_PROGRESS.md
        git commit -q -m "chore(queue): credit item(s) the implement pass found already satisfied in code" -- OVERNIGHT_PROGRESS.md 2>>"$task_log" || true
        AFTER_SHA="$(git rev-parse HEAD)"
      fi
    fi

    # Hard-file-ban enforcement (2026-08-24 hardening): some repos declare
    # specific files permanently off-limits to automated edits in their own
    # OVERNIGHT_PROGRESS.md (e.g. xlite's battle.gd/mission_select.gd, both
    # of which broke parsing repeatedly from automated attempts before being
    # banned). The doc language alone has now failed for real at least once
    # (xlite's mission_select.gd, caught live by a human monitoring session,
    # not by this script) - a model can read "NEEDS HUMAN DECISION, this
    # file is hard-banned" and still edit the file anyway. This makes the
    # ban mechanical: a repo opts in by adding a `.queue-hard-banned-files`
    # file at its root (one path or glob per line, '#' comments allowed);
    # if this cycle's commit(s) touch any of those paths, the ENTIRE
    # cycle's local, not-yet-pushed work is discarded (git reset --hard back
    # to BEFORE_SHA) rather than trying to selectively revert just the
    # offending file - simpler and safer than a partial revert (which
    # itself can leave a stale .godot/ class-cache mismatch requiring a
    # follow-up --import, as seen live undoing the mission_select.gd
    # violation by hand). A discarded cycle is then correctly a plain
    # no-op for every check below (AFTER_SHA back to equaling BEFORE_SHA).
    if [ "$AFTER_SHA" != "$BEFORE_SHA" ] && [ -f ".queue-hard-banned-files" ]; then
      BANNED_PATTERN="$(grep -v '^\s*#' .queue-hard-banned-files | grep -v '^\s*$' | paste -sd'|' - || true)"
      if [ -n "$BANNED_PATTERN" ]; then
        BANNED_HIT="$(git diff --name-only "$BEFORE_SHA" "$AFTER_SHA" | grep -E "$BANNED_PATTERN" || true)"
        if [ -n "$BANNED_HIT" ]; then
          echo "--- HARD-BAN VIOLATION: this cycle touched a permanently-banned file, discarding the whole cycle: ---" >> "$task_log"
          echo "$BANNED_HIT" >> "$task_log"
          git reset --hard "$BEFORE_SHA" --quiet
          git clean -fd --quiet
          if [ -x "$HOME/godot/godot4" ]; then
            timeout 60 "$HOME/godot/godot4" --headless --path . --import > /dev/null 2>>"$task_log"
          fi
          AFTER_SHA="$(git rev-parse HEAD)"
        fi
      fi
    fi

    # Auto-remove junk files (2026-08-16 hardening): belt-and-suspenders
    # sweep for any junk file (see JUNK_FILE_PATTERN above) that survived
    # the in-loop guard - e.g. a mixed commit with some real progress
    # alongside a junk file, which the in-loop guard deliberately leaves
    # alone since it only discards attempts that are ENTIRELY junk.
    if [ "$AFTER_SHA" != "$BEFORE_SHA" ]; then
      JUNK_FILES="$(git diff --name-only --diff-filter=A "$BEFORE_SHA" "$AFTER_SHA" -- . \
        | grep -E "$JUNK_FILE_PATTERN" \
        || true)"
      if [ -n "$JUNK_FILES" ]; then
        echo "--- auto-removing junk file(s) accidentally committed: ---" >> "$task_log"
        echo "$JUNK_FILES" >> "$task_log"
        echo "$JUNK_FILES" | while IFS= read -r f; do
          [ -n "$f" ] && git rm -f -- "$f" >/dev/null 2>>"$task_log"
        done
        if ! git diff --cached --quiet; then
          git commit -m "chore: auto-remove junk file(s) accidentally committed by aider" --quiet
          AFTER_SHA="$(git rev-parse HEAD)"
        fi
      fi
    fi

    # Duplicate-section-header auto-merge (2026-08-24 hardening): the model
    # sometimes appends a brand-new "## Decisions Made" (or other "## "
    # section) header instead of scrolling up to find the existing one,
    # especially right after editing near the bottom of the file (e.g.
    # right after "## Completed"). An in-doc instruction telling it not to
    # do this was tried first and failed twice within two cycles on xlite -
    # this merges duplicate same-titled top-level sections back into one
    # automatically (first-seen order, content concatenated in encounter
    # order), rather than relying on the model's compliance. No-ops (exits
    # "unchanged", no commit) when there's nothing to merge.
    if [ "$AFTER_SHA" != "$BEFORE_SHA" ] && [ -f "OVERNIGHT_PROGRESS.md" ]; then
      DEDUPE_OUT="$(ovn_hto 60 dedupe_progress_headers python3 "$SCRIPT_DIR/dedupe_progress_headers.py" OVERNIGHT_PROGRESS.md 2>>"$task_log")"
      if [ "$DEDUPE_OUT" != "unchanged" ]; then
        echo "--- OVERNIGHT_PROGRESS.md: ${DEDUPE_OUT} ---" >> "$task_log"
        git add OVERNIGHT_PROGRESS.md
        if ! git diff --cached --quiet; then
          git commit -m "docs: auto-merge duplicate section header(s) in OVERNIGHT_PROGRESS.md" --quiet
          AFTER_SHA="$(git rev-parse HEAD)"
        fi
      fi
    fi

    # Duplicate-GDScript-function auto-merge (2026-08-24 hardening, same day
    # as the header dedup above): xlite's TurnManager.get_phase_display_name()
    # was independently re-duplicated by 4 SEPARATE cycles (a fix for one
    # occurrence never stopped the next cycle from reintroducing it) - each
    # time a byte-identical copy of the same function, which GDScript can't
    # parse (duplicate function name), breaking every other script that
    # references the class (TurnManager is a class_name global). Runs on
    # every .gd file the commit actually touched; only removes a LATER
    # occurrence when its body is byte-identical to an earlier same-named
    # one - a genuine same-name-different-body conflict is left alone and
    # reported, never auto-resolved.
    if [ "$AFTER_SHA" != "$BEFORE_SHA" ]; then
      CHANGED_GD_FILES="$(git diff --name-only --diff-filter=AM "$BEFORE_SHA" "$AFTER_SHA" -- '*.gd' || true)"
      if [ -n "$CHANGED_GD_FILES" ]; then
        # q-mon-fixes (2026-11-23): collect ONLY the files this step changed (process substitution, not a pipe subshell) and commit THEM by pathspec. The old form added on
        # `!= "unchanged"` (an empty answer from a timeout/crash counted as a change) and ran a bare `git commit`, which swept anything already staged in the index -
        # billwatch 858e1492 landed a 0-byte test_notification_preview.py under this message. ovn_dedupe_is_change also refuses a file that is empty on disk.
        _dd_files=()
        while IFS= read -r gd_file; do
          [ -f "$gd_file" ] || continue
          GD_DEDUPE_OUT="$(ovn_hto 60 dedupe_gd python3 "$SCRIPT_DIR/dedupe_gd_duplicate_functions.py" "$gd_file" 2>>"$task_log")"
          if ovn_dedupe_is_change "$GD_DEDUPE_OUT" "$gd_file"; then
            echo "--- ${gd_file}: ${GD_DEDUPE_OUT} ---" >> "$task_log"
            git add -- "$gd_file" && _dd_files+=("$gd_file")
          elif [ "$GD_DEDUPE_OUT" != "unchanged" ]; then
            echo "--- ${gd_file}: dedupe gave no usable answer (${GD_DEDUPE_OUT:-empty}) or the file is empty - NOT staged ---" >> "$task_log"
          fi
        done < <(echo "$CHANGED_GD_FILES")
        if [ "${#_dd_files[@]}" -gt 0 ] && ! git diff --cached --quiet -- "${_dd_files[@]}"; then
          git commit -m "fix: auto-remove duplicate GDScript function definition(s)" --quiet -- "${_dd_files[@]}"
          AFTER_SHA="$(git rev-parse HEAD)"
        fi
      fi
    fi

    # Duplicate-Python-definition auto-merge (2026-08-25 hardening, same
    # shape as the GDScript one above): test-automation-agent's
    # TestOrchestratorExecutePhaseIntegration test class was independently
    # re-added, byte-identical, by 2 SEPARATE cycles two apart - Python
    # silently lets a later same-named top-level class/def shadow an
    # earlier one at module scope (not a parse error like GDScript, just
    # dead, invisible-to-pytest code). Runs on every .py file the commit
    # actually touched; only removes a LATER top-level class/def when its
    # body is byte-identical to an earlier same-name one - a genuine
    # same-name-different-body conflict is left alone and reported, never
    # auto-resolved.
    if [ "$AFTER_SHA" != "$BEFORE_SHA" ]; then
      CHANGED_PY_FILES="$(git diff --name-only --diff-filter=AM "$BEFORE_SHA" "$AFTER_SHA" -- '*.py' || true)"
      if [ -n "$CHANGED_PY_FILES" ]; then
        # q-mon-fixes (2026-11-23): collect ONLY the files this step changed (process substitution, not a pipe subshell) and commit THEM by pathspec. The old form added on
        # `!= "unchanged"` (an empty answer from a timeout/crash counted as a change) and ran a bare `git commit`, which swept anything already staged in the index -
        # billwatch 858e1492 landed a 0-byte test_notification_preview.py under this message. ovn_dedupe_is_change also refuses a file that is empty on disk.
        _dd_files=()
        while IFS= read -r py_file; do
          [ -f "$py_file" ] || continue
          PY_DEDUPE_OUT="$(ovn_hto 60 dedupe_py python3 "$SCRIPT_DIR/dedupe_python_duplicate_defs.py" "$py_file" 2>>"$task_log")"
          if ovn_dedupe_is_change "$PY_DEDUPE_OUT" "$py_file"; then
            echo "--- ${py_file}: ${PY_DEDUPE_OUT} ---" >> "$task_log"
            git add -- "$py_file" && _dd_files+=("$py_file")
          elif [ "$PY_DEDUPE_OUT" != "unchanged" ]; then
            echo "--- ${py_file}: dedupe gave no usable answer (${PY_DEDUPE_OUT:-empty}) or the file is empty - NOT staged ---" >> "$task_log"
          fi
        done < <(echo "$CHANGED_PY_FILES")
        if [ "${#_dd_files[@]}" -gt 0 ] && ! git diff --cached --quiet -- "${_dd_files[@]}"; then
          git commit -m "fix: auto-remove duplicate Python class/function definition(s)" --quiet -- "${_dd_files[@]}"
          AFTER_SHA="$(git rev-parse HEAD)"
        fi
      fi
    fi

    if [ "$AIDER_EXIT" -ne 0 ]; then
      error_status "$task_log" "error(exit=${AIDER_EXIT})"
    elif [ "$BEFORE_SHA" != "$AFTER_SHA" ]; then
      # NET-ZERO GUARD (2026-10-10, harness R10, IPTV-3): commits that cancel out are not a landing. Reset to BEFORE_SHA, push nothing, report no-op(net-zero) (it counts toward the
      # item's no-op cap like any no-op; class noop / severity bad: real model work thrown away). OVN_NETZERO_GUARD=shadow only logs 'would' and lets the cycle continue; =off disables.
      if [ "${OVN_NETZERO_GUARD:-on}" != off ] && ovn_cycle_net_zero "$BEFORE_SHA" "$AFTER_SHA"; then
        if [ "${OVN_NETZERO_GUARD:-on}" = shadow ]; then
          echo "--- NET-ZERO GUARD (shadow): ${BEFORE_SHA:0:12}..${AFTER_SHA:0:12} touched code but the net code diff is empty - would reset and report no-op(net-zero) ---" >> "$task_log"
        else
          echo "--- NET-ZERO GUARD: ${BEFORE_SHA:0:12}..${AFTER_SHA:0:12} touched code files but the net code diff is EMPTY (the cycle undid itself) - resetting, nothing pushed ---" >> "$task_log"
          git reset --hard "$BEFORE_SHA" --quiet
          git clean -fd --quiet 2>/dev/null
          emit_alert warn "$id" "net-zero cycle: the commits cancelled out (empty net code diff); reset, not pushed"
          echo "no-op(net-zero)"
          return
        fi
      fi
      # COMMENT-ONLY GUARD (2026-10-17): a "landing" whose whole net diff is blank/comment lines for an item that did not ask for comments/docs (the 27B "verifies" by appending
      # `# Verified: ...`) is not a landing: reset, push nothing, report no-op(comment-only) (counts toward the item's no-op cap like net-zero). OVN_COMMENTONLY_GUARD=shadow|off.
      if [ "${OVN_COMMENTONLY_GUARD:-on}" != off ] && declare -F ovn_fixup_item_line >/dev/null 2>&1; then
        _ovn_co_item="$(ovn_fixup_item_line "$BEFORE_SHA" "$task_log" 2>/dev/null)"
        if ovn_cycle_comment_only "$BEFORE_SHA" "$AFTER_SHA" "${_ovn_co_item#*:}"; then
          if [ "${OVN_COMMENTONLY_GUARD:-on}" = shadow ]; then
            echo "--- COMMENT-ONLY GUARD (shadow): ${BEFORE_SHA:0:12}..${AFTER_SHA:0:12} changed only blank/comment lines for an item that did not ask for comments - would reset and report no-op(comment-only) ---" >> "$task_log"
          else
            echo "--- COMMENT-ONLY GUARD: ${BEFORE_SHA:0:12}..${AFTER_SHA:0:12} changed only blank/comment lines and the item did not ask for comments/docs (zero behaviour change) - resetting, nothing pushed ---" >> "$task_log"
            git reset --hard "$BEFORE_SHA" --quiet
            git clean -fd --quiet 2>/dev/null
            emit_alert warn "$id" "comment-only cycle: the net diff was blank/comment lines only for a non-doc item; reset, not pushed"
            echo "no-op(comment-only)"
            return
          fi
        fi
      fi
      # EMPTY-TEST-FILE GUARD (q-mon-fixes 2026-11-23): a cycle that ADDS a 0-byte test file (billwatch 858e1492) lands nothing runnable and hides a missing test. SHADOW by default (logs
      # what it would do, never changes the cycle); OVN_EMPTYTEST_GUARD=on drops the files in one follow-up commit (`git rm`), off disables.
      if [ "${OVN_EMPTYTEST_GUARD:-on}" != off ]; then
        _ovn_empty_t="$(ovn_empty_test_files_added "$BEFORE_SHA" "$AFTER_SHA")"
        if [ -n "$_ovn_empty_t" ]; then
          if [ "${OVN_EMPTYTEST_GUARD:-on}" = on ]; then
            echo "--- EMPTY-TEST-FILE GUARD: dropping 0-byte added test file(s): $(echo "$_ovn_empty_t" | tr '\n' ' ') ---" >> "$task_log"
            _ovn_empty_paths=()
            while IFS= read -r _ef; do
              [ -n "$_ef" ] || continue
              git rm -q -f -- "$_ef" 2>/dev/null && _ovn_empty_paths+=("$_ef")
            done <<< "$_ovn_empty_t"
            # pathspec commit: can never sweep other staged files into this follow-up
            if [ "${#_ovn_empty_paths[@]}" -gt 0 ]; then
              git commit -q -m "fix: drop 0-byte test file(s) added by the cycle" -- "${_ovn_empty_paths[@]}" 2>/dev/null && AFTER_SHA="$(git rev-parse HEAD)"
            fi
          else
            echo "--- EMPTY-TEST-FILE GUARD (shadow): $(echo "$_ovn_empty_t" | tr '\n' ' ')added with 0 bytes - would drop (OVN_EMPTYTEST_GUARD=on) ---" >> "$task_log"
          fi
        fi
      fi
      # TRUNCATED-TEST-FILE GUARD (q-stage-budget 2026-11-29): a test file that HAD content and was modified down to 0 bytes. OVN_TRUNCTEST_GUARD=shadow (default) only logs;
      # =on restores the file from BEFORE_SHA in one follow-up commit; =off disables. 45-day corpus: 0 hits, so the default stays shadow.
      if [ "${OVN_TRUNCTEST_GUARD:-shadow}" != off ] && declare -F ovn_truncated_test_files >/dev/null 2>&1; then
        _ovn_trunc_t="$(ovn_truncated_test_files "$BEFORE_SHA" "$AFTER_SHA")"
        if [ -n "$_ovn_trunc_t" ]; then
          if [ "${OVN_TRUNCTEST_GUARD:-shadow}" = on ]; then
            echo "--- TRUNCATED-TEST-FILE GUARD: restoring test file(s) the cycle truncated to 0 bytes: $(echo "$_ovn_trunc_t" | tr '\n' ' ') ---" >> "$task_log"
            _ovn_trunc_paths=()
            while IFS= read -r _tf; do
              [ -n "$_tf" ] || continue
              git checkout -q "$BEFORE_SHA" -- "$_tf" 2>/dev/null && _ovn_trunc_paths+=("$_tf")
            done <<< "$_ovn_trunc_t"
            if [ "${#_ovn_trunc_paths[@]}" -gt 0 ]; then
              git commit -q -m "fix: restore test file(s) truncated to 0 bytes by the cycle" -- "${_ovn_trunc_paths[@]}" 2>/dev/null && AFTER_SHA="$(git rev-parse HEAD)"
            fi
          else
            echo "--- TRUNCATED-TEST-FILE GUARD (shadow): $(echo "$_ovn_trunc_t" | tr '\n' ' ')modified to 0 bytes - would restore (OVN_TRUNCTEST_GUARD=on) ---" >> "$task_log"
          fi
        fi
      fi
      # Auto-regenerate a frozen OpenAPI contract (2026-09-17), if this repo has adopted
      # that pattern (gitlark: backend/scripts/export_openapi.py writes to docs/openapi.json
      # at the repo ROOT, not under backend/ - confirmed via the script's own OUTPUT_PATH).
      # Deterministic, zero-LLM, so a router/schema change can never silently drift the
      # contract and fail test_openapi_contract.py's "matches the live app" check. Found
      # live: gitlark's overnight/feature accumulated 53 commits and ~12 HOURS of every
      # branch_hygiene attempt gate-failing on exactly this, because nothing in the
      # pipeline ever re-ran the export script - only a manual session running it broke
      # the stall. Cheap (a few hundred ms) and idempotent (a no-op diff when nothing
      # API-relevant changed), so just always run it when present rather than trying to
      # detect which files matter.
      if [ -f "backend/scripts/export_openapi.py" ] && [ -f "docs/openapi.json" ] \
         && [ -x "backend/.venv/bin/python3" ]; then
        ( cd backend && ovn_hto_open 120 export_openapi ./.venv/bin/python3 scripts/export_openapi.py ) >>"$task_log" 2>&1
        if ! git diff --quiet -- docs/openapi.json; then
          git add docs/openapi.json
          git commit -q -m "chore(contract): auto-regenerate openapi.json (deterministic, matches this cycle's commit)"
          AFTER_SHA="$(git rev-parse HEAD)"
          echo "--- auto-regenerated docs/openapi.json (contract had drifted) ---" >> "$task_log"
        fi
      fi

      # Auto-generate the missing Alembic migration (2026-09-30), same pattern as the OpenAPI
      # regen above: deterministic, zero-LLM, idempotent, runs BEFORE verification so the repo's
      # own tests/test_migration_drift.py sees a chain that matches the models. aider has no
      # shell, so it can never run `alembic revision --autogenerate`; instead of hoping the 27B
      # hand-writes a correct migration (it invents stale revision ids like "009"/"0005" and
      # forks the chain), scripts/ovn_alembic_autogen.sh generates it against a throwaway
      # SQLite DB at head. Measured 2026-09-29: 15 test-automation-agent drift/fork failures
      # (~43 min), 14 of which go green with this hook (full backend suite re-run per commit).
      # Gated inside the script (allowlisted repos, drift-test marker present, clean tree,
      # model/migration files touched, changed files compile), bounded (one generate, one retry
      # after undoing the cycle's own broken migration edits), never edits an existing
      # migration (it restores any the cycle mangled), and leaves the tree exactly as the cycle
      # left it on any refusal - every existing gate still runs afterwards.
      # Kill switch: OVN_ALEMBIC_AUTOGEN_DISABLE=1.
      if [ -x "$SCRIPT_DIR/scripts/ovn_alembic_autogen.sh" ]; then
        _ovn_ag_out="$("$SCRIPT_DIR/scripts/ovn_alembic_autogen.sh" "$(pwd)" "$BEFORE_SHA" "$AFTER_SHA" 2>>"$task_log")"
        [ -n "$_ovn_ag_out" ] && printf -- '--- %s ---\n' "$_ovn_ag_out" >> "$task_log"
        _ovn_ag_head="$(git rev-parse HEAD)"
        if [ "$_ovn_ag_head" != "$AFTER_SHA" ]; then
          AFTER_SHA="$_ovn_ag_head"
        fi
      fi

      # Post-commit verification (2026-08-08 hardening). Provisioned once,
      # server-side, for all 7 repos (real .venv/node_modules, not
      # reinstalled every cycle - see docs/ops/LOCAL_LLM_UPGRADE_PLAN.md).
      # Runs whatever test suite already exists in THIS repo and puts the
      # real pass/fail into the log and the report status, instead of only
      # trusting the model's own "I ran the tests" claim. Deliberately does
      # NOT feed into the consecutive-failure safety valve - a real code
      # regression and an environment/flake-caused failure look identical
      # here, and auto-disabling a task over the latter would be worse than
      # just surfacing it for you to glance at in the report.
      _ovn_land_sha="$AFTER_SHA"   # the model's commit as verified: must still be an ancestor of HEAD/origin at the push (A6: a park-sweep reset mid-cycle drops it)
      _ovn_main_sha="$AFTER_SHA"   # 2026-10-09: the MAIN commit, before any fix-up (ovn_fixup_integrity_gate compares the fix-up result against it)
      _ovn_voff="$(wc -c < "$task_log" 2>/dev/null | tr -d ' ')"   # where THIS verify run's output starts (baseline subtraction parses only it)
      VERIFY_RESULT="$(run_repo_verification)"
      # 2026-10-13 (iptv F9): a tool (npm in the verify) can leave a tracked lockfile modified; the dirty tree made auto-credit refuse and later broke the push-retry rebase.
      # What the cycle meant to keep is committed by now, so restore dirty tracked lockfiles (OVN_LOCKFILE_RESET=off disables). Other dirty paths are only logged.
      declare -F ovn_reset_dirty_lockfiles >/dev/null 2>&1 && ovn_reset_dirty_lockfiles "$PWD" "$task_log" "after verify"

      # VERIFY-SKIP GUARD (2026-09-29): a lock-contended .ovn-verify.sh (iptv_apps,
      # shrike-monitor, shrike-notify) returns "skip", not "pass" or "fail" - tests
      # genuinely never ran this cycle. Do NOT revert (same reasoning as always: a
      # verify that couldn't run must never be conflated with one that ran and found
      # real red - reverting on a mere skip would be exactly the false-revert failure
      # mode the 2026-09-28 lock fix was written to avoid). But also do NOT fall through
      # to the ordinary push path below, which used to treat any non-"fail" result as
      # good enough to auto-credit and push as "pushed(tests:pass)" - that is what let
      # an untested commit (iptv_apps 0bc57b0, 2026-09-28 21:38 CDT: exported a model
      # import whose file was never created) land on the shared branch and then
      # build-gate-revert four later, unrelated, actually-correct cycles that happened
      # to run while the broken import sat unverified in history. Leave HEAD as this
      # cycle's local, unpushed commit - the next cycle (lock usually free by then)
      # will either verify it for real before anything reaches origin, or build on top
      # of it and catch the break via its own verify run either way.
      if [ "$VERIFY_RESULT" = "skip" ]; then
        echo "--- VERIFY-SKIP GUARD: verification could not run (lock contention or no test runner) — holding this cycle's commit unpushed instead of landing it unverified ---" >> "$task_log"
        ovn_verify_skip_status "${_ovn_voff:-0}"
        return
      fi

      # TS-RATCHET (2026-09-04): type-check web on TS-touching commits and REVERT if this
      # commit raised the tsc error count above the repo baseline (ratchet: only holds or
      # improves). Real type feedback WITHOUT reverting the pre-existing type-error backlog
      # (iptv-web ~69, billwatch-web ~71). Baselines: state/tsc_baseline/. Toggle OVN_TSC_GATE=0.
      if [ "${OVN_TSC_GATE:-1}" = 1 ] && [ -f "$SCRIPT_DIR/scripts/ovn_tsc_gate.sh" ]; then
        TSC_OUT="$(bash "$SCRIPT_DIR/scripts/ovn_tsc_gate.sh" "$(pwd)" "$SCRIPT_DIR/state/tsc_baseline" "$repo" "$BEFORE_SHA" "$AFTER_SHA" 2>&1)"
        [ -n "$TSC_OUT" ] && echo "$TSC_OUT" >> "$task_log"
        AFTER_SHA="$(git rev-parse HEAD)"   # 2026-11-10 (Z8b-D): the gate may have added an unused-import fix commit on top
        if echo "$TSC_OUT" | grep -q "TSC-RATCHET-REGRESSION"; then
          # q-stage-budget (2026-11-29) SHADOW design for a ts-regression repair attempt (the test-red path gets a bounded Tier-2 fix-up, a ts revert gets none: iptv 7 reverts in 24h): journal what such an
          # attempt would be fed (net-new error count + the first error lines) and whether it is small enough to try (OVN_TS_FIXUP_MAX_ADDED, default 3). OVN_TS_FIXUP=off|shadow (default shadow, log only:
          # state/ts_fixup_shadow.log). No LLM call is made here; enabling a real attempt needs the Tier-2 executor wired to this site (see docs/Q_STAGE_BUDGET_2026-11-29.md).
          if [ "${OVN_TS_FIXUP:-shadow}" != off ]; then
            _ovn_ts_add="$(printf '%s\n' "$TSC_OUT" | sed -nE 's/.*this commit added ([0-9]+).*/\1/p' | head -1)"
            _ovn_ts_errs="$(printf '%s\n' "$TSC_OUT" | grep -E 'error TS[0-9]' | head -2 | tr '\n' '|' | cut -c1-300)"
            _ovn_ts_wa=$([ -n "$_ovn_ts_add" ] && [ "$_ovn_ts_add" -le "${OVN_TS_FIXUP_MAX_ADDED:-3}" ] && echo yes || echo no)
            # q-ts-recorder (2026-12-03): a revert whose every error is TS2307 (module not found: the test imports a file no step created) is NOT repairable by editing the test; the journal said yes for 24 of 24 such gitlark rows
            if declare -F ovn_ts_repair_only2307 >/dev/null 2>&1 && printf '%s\n' "$TSC_OUT" | ovn_ts_repair_only2307; then _ovn_ts_wa=no; _ovn_ts_errs="[only-TS2307] ${_ovn_ts_errs}"; fi
            echo "$(date '+%F %T') $repo id=$id added=${_ovn_ts_add:-?} would-attempt=${_ovn_ts_wa} errors=${_ovn_ts_errs}" >> "$SCRIPT_DIR/state/ts_fixup_shadow.log" 2>/dev/null
          fi
          # q-gate-diag (2026-12-01): ONE bounded repair attempt before the revert, only with OVN_TS_REPAIR=on (default off; =shadow journals the decision to state/ts_repair.log and calls nothing).
          # Targets: net-new error count <= OVN_TS_REPAIR_MAX_ADDED (3) and error lines that sit in files this commit touched; caps: 1 attempt per item per day, OVN_TS_REPAIR_TIMEOUT (240 s),
          # OVN_TS_REPAIR_DAY_SECS (1800 GPU-s per day). Kept ONLY when the attempt made a commit, the ratchet is clean again and the verify is not red; every other outcome = the revert below.
          # >>> ts-repair-block (test_q_ts_repair.sh extracts and runs this block)
          _ovn_ts_rep=0
          if [ "$(ovn_ts_repair_mode)" != off ]; then
            _ovn_ts_mode="$(ovn_ts_repair_mode)"
            _ovn_ts_dec="$(ovn_ts_repair_decide "${_ovn_ts_add:-}" "$repo" "$id" "$SCRIPT_DIR/state")"
            _ovn_ts_el="$(printf '%s\n' "$TSC_OUT" | ovn_ts_repair_errors "$BEFORE_SHA" "$AFTER_SHA")"
            if [ "${_ovn_ts_dec%% *}" != ok ]; then
              ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" "$_ovn_ts_mode" "${_ovn_ts_dec#skip }" "${_ovn_ts_add:-?}"
            elif [ -z "$_ovn_ts_el" ]; then
              ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" "$_ovn_ts_mode" "no-target-in-touched-files" "${_ovn_ts_add:-?}"
            elif printf '%s\n' "$TSC_OUT" | ovn_ts_repair_only2307; then
              ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" "$_ovn_ts_mode" "only-ts2307-orphan-test" "${_ovn_ts_add:-?}"
            elif [ "$_ovn_ts_mode" = shadow ]; then
              ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" shadow ok "${_ovn_ts_add:-?}" "timeout=${_ovn_ts_dec#ok } would-feed=$(printf '%s\n' "$_ovn_ts_el" | wc -l | tr -d ' ') error line(s)"
            else
              _ovn_ts_fa=(); for _ovn_tf in $(printf '%s\n' "$_ovn_ts_el" | ovn_ts_repair_files "$BEFORE_SHA" "$AFTER_SHA" "${max_files:-4}"); do _ovn_ts_fa+=(--file "$_ovn_tf"); done
              _ovn_ts_pre="$AFTER_SHA"
              ovn_phase fixup start
              ovn_ts_repair_run "${_ovn_ts_dec#ok }" "$repo" "$id" "$BEFORE_SHA" "$AFTER_SHA" "$_ovn_ts_el" "$task_log" -- "${AIDER_BASE_ARGS[@]}" "${_ovn_ts_fa[@]}"; _ovn_ts_rc=$?
              ovn_phase fixup end
              if [ "$_ovn_ts_rc" -eq 0 ]; then
                AFTER_SHA="$(git rev-parse HEAD)"; _ovn_land_sha="$AFTER_SHA"
                TSC_OUT="$(bash "$SCRIPT_DIR/scripts/ovn_tsc_gate.sh" "$(pwd)" "$SCRIPT_DIR/state/tsc_baseline" "$repo" "$BEFORE_SHA" "$AFTER_SHA" 2>&1)"
                [ -n "$TSC_OUT" ] && echo "$TSC_OUT" >> "$task_log"
                if echo "$TSC_OUT" | grep -q "TSC-RATCHET-REGRESSION"; then
                  ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" on still-red "${_ovn_ts_add:-?}"
                else
                  VERIFY_RESULT="$(run_repo_verification)"
                  if [ "$VERIFY_RESULT" = "fail" ]; then
                    ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" on verify-red "${_ovn_ts_add:-?}"
                  elif [ -n "$(git status --porcelain --untracked-files=no 2>/dev/null)" ]; then
                    # review 2026-12-01: an attempt that leaves tracked edits uncommitted is not a clean repair - the old revert below resets the tree
                    ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" on dirty-tree "${_ovn_ts_add:-?}"
                  else
                    # review 2026-12-01: the repair must not undo the item (net-zero / most added lines deleted / tests lost), exactly like the build-gate and Tier-2 fix-ups (lib_fixup.sh)
                    if declare -F ovn_fixup_integrity_gate >/dev/null 2>&1 && ! ovn_fixup_integrity_gate tsrepair "$BEFORE_SHA" "${_ovn_main_sha:-$_ovn_ts_pre}" "$task_log" "$id"; then
                      ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" on undid-item "${_ovn_ts_add:-?}"
                      echo "$OVN_FXI_STATUS"; return
                    fi
                    _ovn_ts_rep=1
                    ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" on repaired "${_ovn_ts_add:-?}"
                    echo "--- TS-REPAIR: the attempt cleared the ratchet and the verify is not red - keeping the commit instead of reverting ---" >> "$task_log"
                  fi
                fi
              else
                ovn_ts_repair_journal "$SCRIPT_DIR/state" "$repo" "$id" on "$([ "$_ovn_ts_rc" -eq 4 ] && echo no-aider || echo no-change)" "${_ovn_ts_add:-?}"
              fi
            fi
          fi
          if [ "$_ovn_ts_rep" != 1 ]; then
          echo "--- TS-RATCHET: commit raised type errors above baseline — reverting to ${BEFORE_SHA} ---" >> "$task_log"
          git reset --hard "$BEFORE_SHA" --quiet
          git clean -fd --quiet 2>/dev/null
          emit_alert warn "$id" "ts-ratchet reverted a commit that introduced net-new TypeScript errors"
          echo "reverted(ts-regression)"
          return
          fi
          # <<< ts-repair-block
        fi
      fi

      # MIGRATION-SAFETY GATE (2026-09-13): check_migrations.py has existed for a while
      # (multi-head + String-FK-to-uuid crash-loop-prod checks) but was only ever wired
      # into branch_hygiene.sh's HOURLY external sweep, not this per-cycle gate - so a
      # commit that forks the Alembic migration chain (wrong/missing down_revision) landed
      # immediately on feature and sat there for up to an hour before hygiene even noticed,
      # blocking every later commit's merge in the meantime and requiring a manual fix each
      # time. Recurred 4x this week (gitlark's 016/017 fork, gitlark's 016_add_connectors/
      # 017 string mismatch, iptv_apps's 019 with down_revision=None, billwatch's empty
      # 012_add_bill_embedding.py stub) - catching it here, the moment the bad commit is
      # made, means it never leaves this cycle instead of blocking hygiene for the fleet.
      # 2026-10-03 (landing gates): drop an unfilled "Placeholder - the implement step fills in" migration stub
      # first (STEP A of the autogen hook, standalone) so a stub the model never filled is deleted, not reverted
      # (the stub commit can sit at/below BEFORE_SHA, where a revert would resurrect it). Fail-safe: no script = no-op.
      if [ -x "$SCRIPT_DIR/scripts/ovn_alembic_autogen.sh" ]; then
        "$SCRIPT_DIR/scripts/ovn_alembic_autogen.sh" --drop-stubs "$(pwd)" >> "$task_log" 2>&1
        AFTER_SHA="$(git rev-parse HEAD)"
      fi
      if [ -f "$SCRIPT_DIR/scripts/check_migrations.py" ]; then
        _migcheck_out="$(OVN_MIG_BEFORE_SHA="$BEFORE_SHA" ovn_hto_open 120 check_migrations python3 "$SCRIPT_DIR/scripts/check_migrations.py" "$(pwd)" 2>&1)"
        _migcheck_rc=$?
        printf '%s\n' "$_migcheck_out" >> "$task_log"
        if [ "$_migcheck_rc" -ne 0 ]; then
          # MIGRATION-SAFETY fix-up (2026-09-20): mirrors the BUILD-GATE/Tier-2 grounded
          # fix-ups above/below EXACTLY - one bounded extra aider call using the real,
          # structured check_migrations.py output (the exact "revision 'X' declared in N
          # files" / "MULTIPLE HEADS [...]" / "FK ... is String but target ... is UUID"
          # line, not a paraphrase), one re-check, fall through to the existing revert
          # path only if it's still broken. This gate previously reverted a forked/broken
          # migration chain with ZERO repair attempts - the one structural gate in this
          # function that hadn't gotten the bounded-repair treatment yet (found auditing
          # for other zero-repair paths after landing the BUILD-GATE fix-up). Same reused
          # plumbing (AIDER_BASE_ARGS, aider_timeout, one extra aider call + one re-verify),
          # no new bounding logic.
          _migfix_summary="$(printf '%s' "$_migcheck_out" | grep -E '^  ✗|MULTIPLE HEADS' | tr '\n' ' ' | tr -s ' ' | cut -c1-500)"
          if [ -n "$_migfix_summary" ]; then
            _migfix_touched="$(git diff --name-only "$BEFORE_SHA" "$AFTER_SHA" -- . 2>/dev/null | grep -E 'alembic/versions/' || true)"
            _migfix_fileargs=()
            for _mf in $_migfix_touched; do [ -f "$_mf" ] && _migfix_fileargs+=(--file "$_mf"); done
            echo "--- MIGRATION-SAFETY fix-up: one bounded attempt at the migration-chain break before reverting: ${_migfix_summary:0:200}" >> "$task_log"
            _ovn_fx0="$(date +%s)"   # r11 P9
            ovn_phase fixup start
            timeout "$aider_timeout" aider "${AIDER_BASE_ARGS[@]}" "${_migfix_fileargs[@]}" \
              --message "$(ovn_fixup_prompt "The change below was just committed and it broke the Alembic migration chain." "$BEFORE_SHA" "$AFTER_SHA" "$_migfix_summary" "Fix this SPECIFIC migration-chain error (correct down_revision / resolve the multiple-heads or duplicate-revision-id / fix the FK column type) so 'alembic upgrade head' resolves to a single linear chain again. Do not touch unrelated files. Keep the rest of the committed change as-is if it's working.")" \
              >> "$task_log" 2>&1
            echo "--- fixup done in $(( $(date +%s) - _ovn_fx0 ))s ---" >> "$task_log"; ovn_phase fixup end
            _migfix_after="$(git rev-parse HEAD)"
            if [ "$_migfix_after" != "$AFTER_SHA" ]; then
              AFTER_SHA="$_migfix_after"
              _ovn_land_sha="$AFTER_SHA"   # h13: the fix-up superseded the verified commit; the landing check must follow it
              _migcheck_out="$(OVN_MIG_BEFORE_SHA="$BEFORE_SHA" ovn_hto_open 120 check_migrations python3 "$SCRIPT_DIR/scripts/check_migrations.py" "$(pwd)" 2>&1)"
              _migcheck_rc=$?
              printf '%s\n' "$_migcheck_out" >> "$task_log"
              echo "--- MIGRATION-SAFETY fix-up re-check: $([ "$_migcheck_rc" -eq 0 ] && echo ok || echo fail) ---" >> "$task_log"
            else
              echo "--- MIGRATION-SAFETY fix-up made no change ---" >> "$task_log"
            fi
          fi
          if [ "$_migcheck_rc" -ne 0 ]; then
            echo "--- MIGRATION-SAFETY GATE: commit forked/broke the Alembic migration chain — reverting to ${BEFORE_SHA} ---" >> "$task_log"
            git reset --hard "$BEFORE_SHA" --quiet
            git clean -fd --quiet 2>/dev/null
            [ -x "$SCRIPT_DIR/scripts/ovn_alembic_autogen.sh" ] && "$SCRIPT_DIR/scripts/ovn_alembic_autogen.sh" --drop-stubs "$(pwd)" >> "$task_log" 2>&1
            emit_alert warn "$id" "migration-safety gate reverted a commit that forked or broke the Alembic migration chain (bad/missing down_revision)"
            echo "reverted(migration-fork)"
            return
          fi
        fi
      fi

      # APPLIED-MIGRATION IMMUTABILITY (2026-10-18): editing/deleting a migration that already exists on the prod ref rewrites history
      # (test-automation-agent 3114b2a edited 0001_baseline.py -> duplicate columns with 0002 -> migration tests red fleet-wide for 6 hygiene passes).
      # Default SHADOW (alert only). OVN_MIGRATION_IMMUTABLE=enforce reverts the cycle, =off disables. Fail-safe: script absent = no-op.
      if [ -f "$SCRIPT_DIR/scripts/check_applied_migration_immutable.py" ] && [ "${OVN_MIGRATION_IMMUTABLE:-shadow}" != "off" ]; then
        _mimm_out="$(ovn_hto_open 120 migration_immutable python3 "$SCRIPT_DIR/scripts/check_applied_migration_immutable.py" "$(pwd)" "$BEFORE_SHA" "$AFTER_SHA" 2>&1)"
        _mimm_rc=$?
        if [ "$_mimm_rc" -ne 0 ]; then
          printf '%s\n' "$_mimm_out" >> "$task_log"
          if [ "${OVN_MIGRATION_IMMUTABLE:-shadow}" = "enforce" ]; then
            echo "--- APPLIED-MIGRATION GATE: commit edited a migration already on prod - reverting to ${BEFORE_SHA} ---" >> "$task_log"
            git reset --hard "$BEFORE_SHA" --quiet
            git clean -fd --quiet 2>/dev/null
            emit_alert warn "$id" "applied-migration gate reverted a commit that edited/deleted an already-applied Alembic migration"
            echo "reverted(migration-edit)"
            return
          fi
          emit_alert warn "$id" "applied-migration gate (shadow): cycle edited/deleted an Alembic migration already on prod: $(printf '%s' "$_mimm_out" | head -1 | cut -c1-160)"
        fi
      fi

      # GHOST-TEST GATE (2026-10-18): a changed test_*.py outside every pytest collection root never runs (test-automation-agent: root tests/ vs
      # backend/pytest.ini; e5fc16b/ae277a2 credited on tests nothing collects). Default SHADOW (alert); OVN_GHOST_TEST_GATE=enforce reverts, =off disables.
      if [ -f "$SCRIPT_DIR/scripts/check_ghost_tests.py" ] && [ "${OVN_GHOST_TEST_GATE:-shadow}" != "off" ]; then
        _ghost_out="$(ovn_hto_open 120 ghost_tests python3 "$SCRIPT_DIR/scripts/check_ghost_tests.py" "$(pwd)" "$BEFORE_SHA" "$AFTER_SHA" 2>&1)"
        if [ $? -ne 0 ]; then
          printf '%s\n' "$_ghost_out" >> "$task_log"
          if [ "${OVN_GHOST_TEST_GATE:-shadow}" = "enforce" ]; then
            echo "--- GHOST-TEST GATE: commit added a test no pytest root collects - reverting to ${BEFORE_SHA} ---" >> "$task_log"
            git reset --hard "$BEFORE_SHA" --quiet
            git clean -fd --quiet 2>/dev/null
            emit_alert warn "$id" "ghost-test gate reverted a commit whose tests sit outside every pytest collection root"
            echo "no-op(ghost-test)"
            return
          fi
          emit_alert warn "$id" "ghost-test gate (shadow): $(printf '%s' "$_ghost_out" | head -1 | cut -c1-160)"
        fi
      fi

      # LIMITER-ORDER LINT (P6a, 2026-10-27): a limiter decorator ABOVE a route decorator means the limit is never enforced (iptv auth.py shipped login/register/reset unlimited). Lints only
      # the .py files this cycle touched. OVN_LIMITER_LINT=off|shadow|enforce (default shadow: log + one alert, never a revert). Fail-open: lib/lint absent or crashing = no effect.
      if [ "${OVN_LIMITER_LINT:-shadow}" != "off" ]; then
        _lim_out="$(limiter_lint_gate "$(pwd)" "$BEFORE_SHA" "$AFTER_SHA" "$id" 2>/dev/null)"
        _lim_rc=$?
        [ -n "$_lim_out" ] && printf '%s\n' "$_lim_out" >> "$task_log"
        if [ "$_lim_rc" -ne 0 ]; then
          echo "--- LIMITER-ORDER LINT: commit put a limiter decorator above a route decorator - reverting to ${BEFORE_SHA} ---" >> "$task_log"
          git reset --hard "$BEFORE_SHA" --quiet
          git clean -fd --quiet 2>/dev/null
          echo "reverted(limiter-order)"
          return
        fi
      fi

      # DEP-IMPORT GATE (2026-10-03, landing gates): a requirements*.txt removal that code still imports, or an
      # app that no longer imports in a venv built from requirements.txt alone (aiohttp incident, iptv_apps
      # prod deploy). Only runs when this cycle's diff touched a dependency file; infra failure = proceed.
      # Kill switch/shadow: OVN_DEP_GATE=off|shadow. Fail-safe: lib absent = no-op.
      if [ -f "$SCRIPT_DIR/scripts/lib_dep_import_check.py" ] && git diff --name-only "$BEFORE_SHA" "$AFTER_SHA" 2>/dev/null | grep -Eq '(^|/)(requirements[^/]*\.txt|pyproject\.toml)$'; then
        _depgate_out="$(ovn_hto_open 120 dep_import_check python3 "$SCRIPT_DIR/scripts/lib_dep_import_check.py" gate --repo "$(pwd)" --before "$BEFORE_SHA" --after "$AFTER_SHA" 2>&1)"
        _depgate_rc=$?
        printf '%s\n' "$_depgate_out" >> "$task_log"
        if [ "$_depgate_rc" -ne 0 ]; then
          echo "--- DEP-IMPORT GATE: commit removed/omitted a dependency the code still imports — reverting to ${BEFORE_SHA} ---" >> "$task_log"
          git reset --hard "$BEFORE_SHA" --quiet
          git clean -fd --quiet 2>/dev/null
          emit_alert warn "$id" "dep-import gate reverted a commit that removed a requirements dependency still imported by the code"
          echo "reverted(dep-import)"
          return
        fi
      fi

      # BUILD-GATE (2026-08-26): if this commit STRUCTURALLY broke the build — a
      # syntax/import/collection/parse error, i.e. the code no longer even loads —
      # REVERT it to BEFORE_SHA and do not push. This is the fix for the coder
      # trial's compounding breakage: one bad edit used to poison a repo so every
      # later cycle failed on already-broken code. A plain test-ASSERTION failure
      # is NOT reverted (kept + reported as tests:FAIL) — that can be a real fix
      # in progress or a pre-existing flake. Grep the verification output (already
      # in $task_log) for unambiguous structural-break signals across py/gd/js.
      _BUILD_BREAK_POS_RE="SyntaxError|IndentationError|invalid syntax|ImportError while loading|cannot import name|ERROR collecting|errors during collection|SCRIPT ERROR|Parse Error|ERROR: Failed to load|Cannot find module|error TS[0-9]|Build failed|Compilation error|compile[A-Za-z]*Kotlin FAILED|compile[A-Za-z]*JavaWithJavac FAILED"
      # 2026-09-28 FIX: "base object of type 'Nil'" only excluded the ONE Godot Variant type
      # (Nil) this exclusion list happened to have been written against. Godot's identical
      # runtime "invalid property/key access" error shape fires for EVERY Variant type a
      # script can hold a reference to (Dictionary, Array, Object, String, ...), not just
      # Nil — it's a plain test-assertion-time runtime error (the test's own logic reached a
      # bad access), never a structural "code no longer loads" break, regardless of which
      # type is named. Confirmed live: a real GDScript "SCRIPT ERROR: Invalid access to
      # property or key of type 'StringName' on a base object of type 'Dictionary'" — a
      # plain test-logic bug that should have stayed tests:FAIL — tripped the harsher
      # BUILD-GATE revert path solely because 'Dictionary' wasn't 'Nil'. Generalize the type
      # name to any identifier instead of enumerating individual Variant types one at a time
      # (the prior fix-one-instance shape that produced this gap in the first place) — the
      # "Invalid access to property or key ... on a base object of type '<X>'" phrase is
      # Godot-engine-specific runtime-call terminology that never appears in a genuine
      # syntax/import/parse/structural error, so widening <X> carries no risk of masking a
      # real build break.
      # 2026-10-10 (harness R10, BX-07): three more Godot RUNTIME error shapes that are test-time logic errors, never "the code no longer loads": 'Invalid call. Nonexistent function X in
      # base Y' (a stub/double lacks a method: 3 of 9 reverted(build-break) rows were this, with real failing GUT tests behind them), 'Invalid get/set index' and 'Invalid access to property'.
      _BUILD_BREAK_NEG_RE="has no resource loaders|Cannot call method '[^']*' on a null value|AudioStreamOggVorbis|base object of type '[A-Za-z_][A-Za-z0-9_]*'|Attempted to free a RefCounted|Parameter .* is null|Invalid call[.] Nonexistent function|Invalid (get|set) index|Invalid access to property"
      # the GODOT-engine tokens of _BUILD_BREAK_POS_RE: these are only trusted from THIS cycle's verify run (see ovn_buildbreak_hits)
      _BUILD_BREAK_GODOT_RE="SCRIPT ERROR|Parse Error|ERROR: Failed to load"
      # 2026-09-29 FIX: Gradle prints its generic "FAILURE: Build failed with an
      # exception." banner for EVERY failing `gradlew test` invocation, whether the
      # cause is a real compile break OR a plain test-assertion failure - the two
      # POS-regex tokens meant to catch generic build-tool failures ("Build failed",
      # "Compilation error") can't tell those apart, so a Kotlin unit test that
      # compiled fine and merely asserted wrong (java.lang.AssertionError, "N tests
      # completed, M failed") was getting swept into this harsher BUILD-GATE revert
      # path in violation of the documented policy just above ("A plain test-
      # ASSERTION failure is NOT reverted"). Confirmed live 2026-09-28 22:45 CDT:
      # billwatch's LegislatorsViewModelTest.kt AssertionError at line 147 - the log
      # had ZERO compile-specific signal (no "e: file...kt" diagnostic, no
      # "compileDebugUnitTestKotlin FAILED") - only the generic banner - yet got
      # reverted, and the blind fix-up round wasted a full aider call hunting for a
      # "structural" issue that never existed (model correctly reported back "I
      # don't see a structural/syntax/import error" and made no change). Gradle only
      # ever prints "N tests completed" once the JVM test task actually ran, which
      # is impossible after a genuine compile break (compileDebugUnitTestKotlin
      # FAILED aborts before any test executes) - so treating that line as proof
      # the code loaded is safe and can never mask a real structural break.
      if grep -qE '[0-9]+ tests? completed,' "$task_log"; then
        _buildgate_tests_ran=1
      else
        _buildgate_tests_ran=0
      fi
      # 2026-09-30 GROUNDING FIX (see /tmp/proposals/buildgate_fixup_context.patch):
      # the fix-up prompt below was built ONLY from the lines that matched
      # _BUILD_BREAK_POS_RE (tail -6, 500 chars). For the dominant failure shapes that is
      # just the banner ("ImportError while loading conftest", "ERROR collecting X",
      # "Build failed in 1.03s", "FAILURE: Build failed with an exception.") - the line that
      # actually names the cause ("E   ModuleNotFoundError: No module named 'x'", vite's
      # "Single file component can contain only one <template>", kotlinc's "e: file:///..")
      # never matched, so the 27B answered "I need to see the actual error" and changed
      # nothing (78 of 177 fix-ups since 2026-09-20 = "made no change").
      # Emit the REAL failing block of the LAST verify run, verbatim, ANSI-stripped, deduped,
      # capped (first 30 + last 15 relevant lines, <=3500 chars). Never paraphrased.
      _ovn_buildbreak_evidence() {
        local _f="$1"
        awk '/^--- verify:/{n=NR} {a[NR]=$0} END{for(i=(n?n:1);i<=NR;i++) print a[i]}' "$_f" 2>/dev/null \
          | sed -E 's/\x1b\[[0-9;]*[A-Za-z]//g' \
          | grep -a -vE '^(> Task |[[:space:]]*$|.*(UserWarning|DeprecationWarning|PydanticDeprecated|warnings\.warn|Sentry|TSC-RATCHET|MIGRATION SAFETY)|tests/[^ ]*::[^ ]*$|[.sxF]+ +\[ *[0-9]+%\])' \
          | grep -a -E '^E( |$)|Error|ERROR|FAILED|^e: |^x |Build failed|Cannot |Could not|No module|not found|Parse Error|SCRIPT ERROR|\.(py|ts|tsx|vue|js|kt|gd):[0-9]+|only one <' \
          | awk '!seen[$0]++' | cut -c1-300 \
          | awk '{l[NR]=$0} END{if(NR<=45){for(i=1;i<=NR;i++)print l[i]}else{for(i=1;i<=30;i++)print l[i]; print "   [... snipped ...]"; for(i=NR-14;i<=NR;i++)print l[i]}}' > "$_f.ev.tmp"
        # strong-signal lines FIRST (in noisy vitest/gradle logs the real cause is buried or at the very end)
        { grep -a -E 'ModuleNotFoundError|No module named|SyntaxError|IndentationError|cannot import name|only one <|Parse Error|Cannot find module|error TS[0-9]|^e: |already defined|Could not (determine|resolve)|Multiple head' "$_f.ev.tmp" | awk '!s[$0]++' | head -6 | sed 's/^/KEY: /'; cat "$_f.ev.tmp"; } | head -c 3500
        rm -f "$_f.ev.tmp"
      }
      _bb_hits="$(ovn_buildbreak_hits "$task_log" "${_ovn_voff:-0}")"   # captured (not piped into grep -q: an early-exiting reader + pipefail reads as "no match")
      if [ "$VERIFY_RESULT" = "fail" ] && [ "$_buildgate_tests_ran" != "1" ] && [ -n "$_bb_hits" ]; then
        # BUILD-GATE grounded fix-up (2026-09-20): plain aider_fix items (T1/T2, and the
        # ongoing-* background lanes, which run this exact same path) used to get ZERO
        # repair attempts on a structural break — straight to revert, no matter how trivial
        # (e.g. one unclosed dict literal). T3+ staged items already get 2 attempts/step +
        # a redecompose round + up to OVN_VERIFY_REPAIR_ROUNDS repair passes, which is the
        # dominant reason T1/T2 land at ~51-66% vs ~85-95% for T3+ (root-caused 2026-09-16,
        # reconfirmed live 2026-09-20 against a fresh ~9.5h sample: 9/9 reverted-class rows
        # in the window were build-break, every one a zero-repair immediate revert — including
        # a one-line missing `}` in billwatch's vote_sync_service.py a targeted retry would
        # plausibly have fixed). Mirrors the Tier-2 grounded fix-up below EXACTLY: one bounded
        # extra aider call + one re-verify, same shape, same cost bound (~2x on an already-
        # doomed cycle, never more). Deliberately does NOT re-grep $task_log for the build-break
        # signal afterward to decide whether it worked — the ORIGINAL error text is still
        # sitting earlier in the cumulative log even after a real fix (this function's log is
        # append-only), which would falsely re-trigger this branch; only $VERIFY_RESULT (a
        # fresh run_repo_verification call) decides, exactly as the Tier-2 fix-up already does
        # via the NO-NEW-RED GUARD below it.
        _buildfix_summary="$(ovn_buildbreak_hits "$task_log" "${_ovn_voff:-0}" | tail -6 | tr '\n' ' ' | tr -s ' ' | cut -c1-500)"
        # Kotlin build-red grounding (2026-09-20): the outer Gradle banner grabbed above
        # ("compileDebugUnitTestKotlin FAILED" / "Build failed" / "Compilation error. See
        # log for more details") carries ZERO actionable detail - Python failures get the
        # real traceback line inline via that same grep, but kotlinc's actual diagnostic
        # ("e: file:///.../Foo.kt:68:6 Missing '}'") sits deeper in the full build log and
        # was never surfaced. Confirmed live 2026-09-20: all 5 Kotlin BUILD-GATE fix-up
        # attempts so far saw only the banner and either made no change (3/5) or guessed
        # wrong (2/5) - one of those was a one-line missing '}' whose exact file:line:col
        # was sitting right there in the log the whole time (billwatch's
        # BillingRepositoryTest.kt:68:6). Pull the real kotlinc diagnostic line(s) out of
        # the FULL task_log (not just the tail-6 banner window above) and put them FIRST,
        # since they're the part with an actual chance of grounding a fix.
        _kotlinc_diag="$(grep -oE 'file://[^ ]+\.kt:[0-9]+:[0-9]+ .*' "$task_log" 2>/dev/null | sed "s#^file://$(pwd)/##" | sort -u | head -8 | tr '\n' ' ' | tr -s ' ' | cut -c1-400)"
        [ -n "$_kotlinc_diag" ] && _buildfix_summary="${_kotlinc_diag} ${_buildfix_summary}"
        if [ -n "$_buildfix_summary" ]; then
          # 2026-09-26 fix: this used to grep -v '^$' only, so it included EVERY
          # touched file - including OVERNIGHT_PROGRESS.md, which the scout's own
          # commit always checks off as a side effect of the SAME commit that broke
          # the build. That file is append-only and can grow past 300KB; passed as
          # --file (editable, full content, no cap), it alone exceeded the model's
          # context window before the fix-up ever got to see the real error -
          # confirmed live on iptv_apps: "Added OVERNIGHT_PROGRESS.md to the chat"
          # immediately followed by ContextWindowExceededError (93152 > 65536
          # tokens), 24 times in one overnight run. This fix-up is about a broken
          # import/syntax in real SOURCE code; it never legitimately needs to edit
          # the progress-tracking bookkeeping files, so exclude them outright.
          _buildfix_touched="$(git diff --name-only "$BEFORE_SHA" "$AFTER_SHA" -- . 2>/dev/null | grep -v '^$' | grep -vE '^(OVERNIGHT_PROGRESS|OVERNIGHT_DONE)\.md$')"
          _buildfix_fileargs=()
          for _bf in $_buildfix_touched; do [ -f "$_bf" ] && _buildfix_fileargs+=(--file "$_bf"); done
          # Real failing output + the in-repo files named in its traceback (e.g. the
          # conftest-imported __init__.py, or tests/test_x.py that still imports a module the
          # commit deleted - that test file is NOT in the commit's touched set, so before this
          # the fix-up could never even see it). Capped: <=4 extra files, each <=60KB, so the
          # 65K context is never blown (see the OVERNIGHT_PROGRESS.md incident above).
          _buildfix_evidence="$(_ovn_buildbreak_evidence "$task_log")"
          # 2026-10-18 (xlite reverted(build-break) x2): a "delete dead helpers" commit removed a function that another (not yet deleted) helper still called. Godot reports
          # ONE parse error per script, so the fix-up was told about one missing name at a time. List EVERY deleted-but-still-called function with its deleted source so the
          # model can restore them in one edit (and the callers' files are pulled into the chat by the file-extraction just below). OVN_DANGLING_REFS=off disables.
          if [ "${OVN_DANGLING_REFS:-on}" != off ] && [ -f "$SCRIPT_DIR/scripts/ovn_dangling_refs.py" ]; then
            _bf_dang="$(timeout 30 python3 "$SCRIPT_DIR/scripts/ovn_dangling_refs.py" check "$PWD" "$BEFORE_SHA" "$AFTER_SHA" --source 2>/dev/null | head -c 2500)"
            if [ -n "$_bf_dang" ]; then
              echo "--- BUILD-GATE: deleted function(s) still called: $(printf '%s' "$_bf_dang" | grep -a '^DANGLING' | cut -f2 | tr '\n' ' ') ---" >> "$task_log"
              _buildfix_evidence="KEY: the commit DELETED function(s) that are still called. Restore EVERY one of them in a single edit (do not restore only the first name; do not define any twice), or delete the callers too:
${_bf_dang}
${_buildfix_evidence}"
            fi
          fi
          _buildfix_extra="$(printf '%s\n' "$_buildfix_evidence" | grep -aoE '[A-Za-z0-9_./@-]+\.(py|ts|tsx|vue|js|kt|gd):[0-9]+' | sed 's/:[0-9]*$//' | grep -avE '(^|/)(\.venv|node_modules|site-packages)/' | awk '!s[$0]++' | head -8)"
          _buildfix_nextra=0
          for _bp in $_buildfix_extra; do
            [ "$_buildfix_nextra" -ge 4 ] && break
            _bpr="$_bp"; [ -f "$_bpr" ] || _bpr="$(git ls-files -- "*/$_bp" "$_bp" 2>/dev/null | head -1)"
            { [ -n "$_bpr" ] && [ -f "$_bpr" ]; } || continue
            [ "$(wc -c < "$_bpr" 2>/dev/null || echo 999999)" -le 60000 ] || continue
            case " $_buildfix_touched " in *" $_bpr "*) continue;; esac
            _buildfix_fileargs+=(--file "$_bpr"); _buildfix_nextra=$((_buildfix_nextra+1))
          done
          echo "--- BUILD-GATE fix-up: evidence=$(printf '%s' "$_buildfix_evidence" | wc -c)B extra_files=${_buildfix_nextra} ---" >> "$task_log"
          echo "--- BUILD-GATE fix-up: one bounded attempt at the structural break before reverting: ${_buildfix_summary:0:200}" >> "$task_log"
          _ovn_fx0="$(date +%s)"   # r11 P9: '--- fixup done in Ns ---' after the aider call (the re-verify logs its own '--- verify done ---')
          ovn_phase fixup start
          _ovn_fx_off="$(wc -c < "$task_log" 2>/dev/null | tr -d ' ')"   # 2026-10-20: log offset for ovn_aider_commit_rescue
          timeout "$aider_timeout" aider "${AIDER_BASE_ARGS[@]}" "${_buildfix_fileargs[@]}" \
            --message "$(ovn_fixup_prompt "The change below was just committed and it broke the build." "$BEFORE_SHA" "$AFTER_SHA" "REAL failing output from the verify run (verbatim; you already have every file it names in the chat):
${_buildfix_evidence:-$_buildfix_summary}" "Fix this SPECIFIC structural error (syntax/import/parse/collection) so the code loads again. Do not ask for more output - the error above is complete. If it is 'No module named X' / 'cannot import name X': either create X or remove the import that needs it. If the committed change deleted a file, also update or delete the tests/imports that still reference it. Do not touch unrelated files. Keep the rest of the committed change as-is if it's working.")" \
            >> "$task_log" 2>&1
          echo "--- fixup done in $(( $(date +%s) - _ovn_fx0 ))s ---" >> "$task_log"; ovn_phase fixup end
          ovn_aider_commit_rescue "$AFTER_SHA" "$task_log" "${_ovn_fx_off:-0}" "fix: build-gate fix-up (aider commit crashed; tracked edit rescued)" || true
          _buildfix_after="$(git rev-parse HEAD)"
          if [ "$_buildfix_after" != "$AFTER_SHA" ]; then
            _fx_prev_sha="$AFTER_SHA"
            AFTER_SHA="$_buildfix_after"
            _ovn_land_sha="$AFTER_SHA"   # h13: see the Tier-2 fix-up refresh below
            # 2026-10-18 (xlite reverted(build-break) x2): a fix-up that "restores" code can have its udiff hunk applied at TWO places (duplicate GDScript func = compile error).
            # De-duplicate byte-identical copies before the re-verify; see ovn_fixup_dedupe_defs in lib_fixup.sh.
            _fx_dd="$(ovn_fixup_dedupe_defs "$_fx_prev_sha")"
            if [ -n "$_fx_dd" ]; then
              echo "--- BUILD-GATE fix-up introduced duplicate definition(s), removed: $(printf '%s' "$_fx_dd" | tr '\n' ' ') ---" >> "$task_log"
              AFTER_SHA="$(git rev-parse HEAD)"; _ovn_land_sha="$AFTER_SHA"
            fi
            _ovn_voff="$(wc -c < "$task_log" 2>/dev/null | tr -d ' ')"
            VERIFY_RESULT="$(run_repo_verification)"
            echo "--- BUILD-GATE fix-up re-verify: ${VERIFY_RESULT} ---" >> "$task_log"
            # 2026-10-09: the fix-up must not undo the item (net-zero => reset; VERIFY/test retention shadow-first) - see ovn_fixup_integrity_gate in lib_fixup.sh
            if [ "$VERIFY_RESULT" != "fail" ] && declare -F ovn_fixup_integrity_gate >/dev/null 2>&1 && ! ovn_fixup_integrity_gate buildgate "$BEFORE_SHA" "${_ovn_main_sha:-$AFTER_SHA}" "$task_log" "$id"; then
              echo "$OVN_FXI_STATUS"; return
            fi
          else
            echo "--- BUILD-GATE fix-up made no change ---" >> "$task_log"
          fi
        fi
        if [ "$VERIFY_RESULT" = "fail" ]; then
          echo "--- BUILD-GATE: commit structurally broke the build — reverting to ${BEFORE_SHA} ---" >> "$task_log"
          git reset --hard "$BEFORE_SHA" --quiet
          git clean -fd --quiet 2>/dev/null
          if [ -x "$HOME/godot/godot4" ] && [ -f project.godot ]; then
            timeout 60 "$HOME/godot/godot4" --headless --path . --import >/dev/null 2>>"$task_log"
          fi
          emit_alert warn "$id" "build-gate reverted a commit that broke the build (syntax/import/parse error) — the model produced non-loading code"
          # 2026-10-18 (xlite TurnManager helper deletions: 3 build-break reverts of the SAME item, ~45 min each): after OVN_BUILD_BREAK_PARK_AFTER (2) of them park the item for Claude.
          # OVN_BUILD_BREAK_PARK=off|shadow|enforce, default SHADOW (counts + logs would-park only). scripts/lib_build_break_park.sh; the counter resets when the item lands.
          _bb_esc="$(ovn_bb_escalate "$PWD" "$SCRIPT_DIR/state" "$task_log" "${branch:-}" 2>/dev/null)" || _bb_esc=""
          case "$_bb_esc" in
            parked*)      echo "--- BUILD-GATE: item ${_bb_esc} consecutive build-break reverts - PARKED [CLAUDE] ---" >> "$task_log"
                          emit_alert warn "$id" "build-break escalation: item reverted(build-break) ${_bb_esc#parked }x in a row - parked [CLAUDE] for Claude (OVN_BUILD_BREAK_PARK=enforce)";;
            would-park*)  echo "--- BUILD-GATE: SHADOW would-park: ${_bb_esc#would-park } consecutive build-break reverts of this item (OVN_BUILD_BREAK_PARK=shadow) ---" >> "$task_log";;
            park-failed*) echo "--- BUILD-GATE: build-break park could not be applied (${_bb_esc}) ---" >> "$task_log";;
            count*)       echo "--- BUILD-GATE: build-break revert #${_bb_esc#count } of this item ---" >> "$task_log";;
          esac
          echo "reverted(build-break)"
          return
        fi
      fi

      # NO-NEW-RED BASELINE SUBTRACTION (2026-10-03, A5): a red full-suite run is only THIS commit's fault for the failing ids that were NOT already
      # failing at BEFORE_SHA. One landed defect (iptv: a docstring-only alembic file) made 3 migration tests red for every later cycle, and the guard
      # below reverted ~11 clean commits for it. Only runs when the red run has parseable failures; the baseline is one cached verify per BEFORE_SHA.
      # Infra problems (no ids, no summary line, baseline could not run) leave VERIFY_RESULT=fail = the old behaviour.
      OVN_FIXUP_BASELINE_FILE=""; OVN_FIXUP_BASELINE_VERIFIED=0; OVN_BASELINE_RED_N=0
      _ovn_apply_baseline_subtraction() {
        [ "$VERIFY_RESULT" = "fail" ] || return 0
        if ovn_ri_subtract "$task_log" "${_ovn_voff:-0}" "$(basename "$PWD")" "$BEFORE_SHA" "$SCRIPT_DIR/state"; then
          echo "--- NO-NEW-RED BASELINE: all ${OVN_RI_BASE_N} failing test(s) were ALREADY failing at ${BEFORE_SHA:0:12} - none introduced by this commit; not reverting ---" >> "$task_log"
          emit_alert warn "$id" "baseline is red (${OVN_RI_BASE_N} pre-existing failing test(s) at ${BEFORE_SHA:0:12}); kept a commit that introduced no new failure - fix the baseline"
          OVN_BASELINE_RED_N="$OVN_RI_BASE_N"; VERIFY_RESULT="pass"
        else
          echo "--- NO-NEW-RED BASELINE: status=${OVN_RI_STATUS} new=$(printf '%s' "${OVN_RI_NEW:-}" | grep -c .) baseline=${OVN_RI_BASE_N:-0} ---" >> "$task_log"
          OVN_FIXUP_BASELINE_FILE="${OVN_RI_BASE_FILE:-}"
          case "$OVN_RI_STATUS" in subtracted|baseline-green) OVN_FIXUP_BASELINE_VERIFIED=1;; *) OVN_FIXUP_BASELINE_VERIFIED=0;; esac
          # RE-RUN-ONCE (2026-10-21, P4; OVN_NNR_RERUN=off|shadow|on, default off): two unrelated good iptv commits were reverted for one racy concurrent SQLite test
          # (red once, green once). Re-run only the new failing ids; red twice = revert as before. shadow logs what it would have saved.
          if [ "$OVN_FIXUP_BASELINE_VERIFIED" = 1 ] && ovn_nnr_apply "$PWD" "$task_log" "${OVN_RI_NEW:-}"; then
            VERIFY_RESULT="pass"; OVN_FIXUP_BASELINE_VERIFIED=0
          fi
        fi
      }
      _ovn_apply_baseline_subtraction

      # UID-FIXUP (2026-10-12, package uidcredit): a red run after a cycle that DELETED a file is often just its orphaned Godot sidecar (`X.gd.uid`, `X.png.import`) tripping
      # tests/test_uid_hygiene.gd::test_no_orphaned_uid_files - xlite delete-aoe-is-destructible-type was reverted 2x for that and parked NEEDS-DECISION although the delete was right.
      # Deterministic fix-up BEFORE the model's Tier-2 attempt and before the revert decision: git rm the sidecar(s) of the cycle's own deletes, commit, re-verify once.
      # Still red afterwards = the old path (Tier-2 / revert). OVN_UID_FIXUP=off disables.
      if [ "$VERIFY_RESULT" = "fail" ] && declare -F ovn_uid_orphan_fixup >/dev/null 2>&1 && ovn_uid_orphan_fixup "$BEFORE_SHA" "$AFTER_SHA" "$task_log"; then
        AFTER_SHA="$(git rev-parse HEAD)"
        _ovn_land_sha="$AFTER_SHA"
        _ovn_voff="$(wc -c < "$task_log" 2>/dev/null | tr -d ' ')"
        VERIFY_RESULT="$(run_repo_verification)"
        echo "--- UID-FIXUP re-verify: ${VERIFY_RESULT} ---" >> "$task_log"
        _ovn_apply_baseline_subtraction
      fi

      # Tier-2 grounded fix-up (2026-09-16): before reverting a real test failure, give
      # the model ONE bounded shot at fixing the SPECIFIC failure with the actual
      # assertion in front of it, instead of discarding real progress on the first red
      # run. Bounded to exactly one extra aider call + one re-verify, so a cycle that was
      # always doomed doesn't cost more than ~2x - mirrors AlphaCodium's test-grounded
      # run-fix loop (arXiv:2401.08500) rather than a blind retry. Deliberately scoped to
      # "code loaded, a real assertion failed" - the TS-RATCHET/migration/build-break
      # gates above already handle structural breaks, where a quick patch is less likely
      # to help and riskier to attempt blind.
      if [ "$VERIFY_RESULT" = "fail" ] && [ -x "$SCRIPT_DIR/scripts/ovn_extract_failure.sh" ]; then
        _fixup_summary="$(ovn_hto 60 extract_failure bash "$SCRIPT_DIR/scripts/ovn_extract_failure.sh" "$task_log" 2>/dev/null)"
        if [ -n "$_fixup_summary" ]; then
          # 2026-09-26 fix: same exclusion as the BUILD-GATE fix-up above - see that
          # comment for the full incident (iptv_apps ContextWindowExceededError from
          # OVERNIGHT_PROGRESS.md being pulled in unbounded via --file).
          _fixup_touched="$(git diff --name-only "$BEFORE_SHA" "$AFTER_SHA" -- . 2>/dev/null | grep -v '^$' | grep -vE '^(OVERNIGHT_PROGRESS|OVERNIGHT_DONE)\.md$')"
          _fixup_fileargs=()
          for _ff in $_fixup_touched; do [ -f "$_ff" ] && _fixup_fileargs+=(--file "$_ff"); done
          # 2026-09-29: the fix-up used to see ONLY the files the (red) commit touched - i.e. the
          # new test file - never the source under test the scout had named. 9 of 13 "model added
          # failing tests" events in 24h ended with the model asking "please add <source>.py to
          # the chat" or emitting a <tool_call>, then "fix-up made no change". Also load the
          # scout's FILES (existing, non-bookkeeping, non-.md) so the assertion can be reconciled
          # with the real behaviour.
          for _ff in $OVN_SCOUT_FILES; do
            case "$_ff" in *.md) continue;; esac
            [ -f "$_ff" ] || continue
            case " ${_fixup_fileargs[*]} " in *" $_ff "*) continue;; esac
            [ "${#_fixup_fileargs[@]}" -lt 8 ] && _fixup_fileargs+=(--file "$_ff")
          done
          _fixup_newtests="$(git diff --name-only --diff-filter=A "$BEFORE_SHA" "$AFTER_SHA" -- . 2>/dev/null | grep -E '(^|/)(tests?/|__tests__/)|\.(test|spec)\.[A-Za-z]+$|(^|/)test_[^/]*$' || true)"
          # 2026-10-09: classify by failing test ID against BEFORE_SHA (file absent / name absent / placeholder stub), not by added-file basename:
          # a placeholder stub committed first made the model's new test look "old" (diff-filter=A is blank) and the fix-up was told to undo the item.
          _fixup_ids="${OVN_RI_NEW:-}"
          if [ -z "$_fixup_ids" ] && declare -F ovn_ri_failing_ids >/dev/null 2>&1; then _fixup_ids="$(ovn_ri_failing_ids "$task_log" "${_ovn_voff:-0}" 2>/dev/null)"; fi
          _fixup_kind="$(ovn_fixup_kind "$_fixup_summary" "$_fixup_newtests" "$BEFORE_SHA" "$_fixup_ids")"
          _fixup_kind_legacy="$(OVN_OWN_TEST_IDS=off ovn_fixup_kind "$_fixup_summary" "$_fixup_newtests")"
          [ "$_fixup_kind" = "$_fixup_kind_legacy" ] || echo "--- Tier-2 fix-up kind by test id: ${_fixup_kind} (the old added-file rule said ${_fixup_kind_legacy}) ---" >> "$task_log"
          _fixup_dir="$(ovn_fixup_direction "$_fixup_kind")"
          # 2026-10-02 (harness-X X3): pre-load the FAILING test files too (they are often not in the commit: an older test the source change broke),
          # within a byte budget, and build the message from facts (see lib_fixup_prompt.sh for the is_prime contamination incident).
          _fixup_loaded=" ${_fixup_touched//$'\n'/ } $OVN_SCOUT_FILES "
          for _ff in $(ovn_fixup_extra_files "$task_log" $_fixup_touched $OVN_SCOUT_FILES); do
            case "$_fixup_loaded" in *" $_ff "*) continue;; esac
            _fixup_fileargs+=(--file "$_ff")
          done
          _fixup_evidence="$(ovn_fixup_failure_facts "$task_log" "$_fixup_summary")"
          _fixup_msg="$(ovn_fixup_prompt "The test suite is failing after the change below was committed." "$BEFORE_SHA" "$AFTER_SHA" "$_fixup_evidence" "Fix this SPECIFIC failure. Do not touch unrelated files. Keep the rest of the committed change as-is if it's working.
All files you need are already in the chat. You cannot run commands or call tools - reply with a udiff only. ${_fixup_dir}")"
          echo "--- Tier-2 fix-up: prompt=${#_fixup_msg}B files=$(( ${#_fixup_fileargs[@]} / 2 )) ---" >> "$task_log"
          echo "--- Tier-2 fix-up: one bounded attempt at the specific failure before reverting [${_fixup_kind}]: ${_fixup_summary:0:200}" >> "$task_log"
          _ovn_fx0="$(date +%s)"   # r11 P9
          ovn_phase fixup start
          timeout "$aider_timeout" aider "${AIDER_BASE_ARGS[@]}" "${_fixup_fileargs[@]}" \
            --message "$_fixup_msg" \
            >> "$task_log" 2>&1
          echo "--- fixup done in $(( $(date +%s) - _ovn_fx0 ))s ---" >> "$task_log"; ovn_phase fixup end
          _fixup_after="$(git rev-parse HEAD)"
          if [ "$_fixup_after" != "$AFTER_SHA" ]; then
            _fix_prev_sha_t2="$AFTER_SHA"
            AFTER_SHA="$_fixup_after"
            _ovn_land_sha="$AFTER_SHA"   # h13: a landed Tier-2 fix-up (it may rewrite the commit) supersedes the pre-fix-up sha; refresh so the landing check does not flag the stale one
            _fx_dd="$(ovn_fixup_dedupe_defs "$_fix_prev_sha_t2")"
            if [ -n "$_fx_dd" ]; then
              echo "--- Tier-2 fix-up introduced duplicate definition(s), removed: $(printf '%s' "$_fx_dd" | tr '\n' ' ') ---" >> "$task_log"
              AFTER_SHA="$(git rev-parse HEAD)"; _ovn_land_sha="$AFTER_SHA"
            fi
            _ovn_voff="$(wc -c < "$task_log" 2>/dev/null | tr -d ' ')"
            VERIFY_RESULT="$(run_repo_verification)"
            echo "--- Tier-2 fix-up re-verify: ${VERIFY_RESULT} ---" >> "$task_log"
            # 2026-10-09: the fix-up must not undo the item (net-zero => reset; VERIFY/test retention shadow-first) - see ovn_fixup_integrity_gate in lib_fixup.sh
            if [ "$VERIFY_RESULT" != "fail" ] && declare -F ovn_fixup_integrity_gate >/dev/null 2>&1 && ! ovn_fixup_integrity_gate tier2 "$BEFORE_SHA" "${_ovn_main_sha:-$AFTER_SHA}" "$task_log" "$id"; then
              echo "$OVN_FXI_STATUS"; return
            fi
          else
            echo "--- Tier-2 fix-up made no change ---" >> "$task_log"
          fi
        fi
      fi

      _ovn_apply_baseline_subtraction   # the fix-up may have re-verified: re-subtract against the same cached baseline

      # NO-NEW-RED GUARD (2026-08-29): iptv + xlite are green at main and hygiene keeps
      # feature green, so ANY tests:FAIL here is red THIS commit introduced. The old behavior
      # (keep it on feature as tests:FAIL) blocks hygiene from merging every GREEN commit
      # stacked behind it — the drift that piles up. So revert it. Build-breaks are handled
      # above; this catches BOTH a model-authored failing test AND a source change that breaks
      # a previously-green test (e.g. an any->unknown retype that alters an error message).
      # Status is a no-op (does NOT trip the task safety-valve); the per-item guard still
      # counts it and auto-blocks the offending item after 3 tries, so a persistently-bad
      # item self-limits instead of revert-looping forever.
      # VERIFY-TIMEOUT HOLD (2026-10-18, D4; OVN_VERIFY_TIMEOUT_HOLD=off|shadow|enforce, default shadow): a verify killed by its cap (every red marker rc=124) with ZERO failing test ids
      # says nothing about the commit; reverting it threw away good work (iptv: 29 cycles after the xdist-less venv rebuild). enforce = hold the commit unpushed like the lock-skip path
      # (the next cycle verifies HEAD incl. the held commit, or it is reverted at the bound); bounded by OVN_VT_HOLD_MAX holds / OVN_VT_HOLD_MAX_HOURS, then escalate = the revert below,
      # reset to the streak's base so the held commits go too. shadow only logs what it would do. See scripts/lib_outcome_acct.sh.
      _ovn_vt_base=""
      if [ "$VERIFY_RESULT" = "fail" ]; then
        ovn_vt_decide "$SCRIPT_DIR/state" "$(basename "$PWD")" "$task_log" "${_ovn_voff:-0}" "$BEFORE_SHA"
        case "${OVN_VT_VERDICT:-off}" in
          hold)
            echo "--- VERIFY-TIMEOUT HOLD: ${OVN_VT_MSG} ---" >> "$task_log"
            emit_alert warn "$id" "verify TIMED OUT (rc=124, no failing test id): commit held unpushed instead of reverted (${OVN_VT_COUNT}/${OVN_VT_HOLD_MAX:-3}); check pytest-xdist/venv/box load"
            echo "error(verify-timeout-held - rc=124 with no failing test, hold ${OVN_VT_COUNT}/${OVN_VT_HOLD_MAX:-3})"
            return ;;
          shadow-hold)
            echo "--- VERIFY-TIMEOUT HOLD (shadow): ${OVN_VT_MSG} ---" >> "$task_log" ;;
          escalate)
            echo "--- VERIFY-TIMEOUT HOLD: ${OVN_VT_MSG} ---" >> "$task_log"
            emit_alert warn "$id" "verify-timeout hold bound reached: ${OVN_VT_MSG}"
            _ovn_vt_base="${OVN_VT_BASE:-}" ;;
        esac
      fi

      if [ "$VERIFY_RESULT" = "fail" ]; then
        OVN_CHANGED_ALL="$(git diff --name-only "$BEFORE_SHA" "$AFTER_SHA" -- . | grep -v '^$' || true)"
        OVN_NONTEST="$(echo "$OVN_CHANGED_ALL" | grep -vE '(^|/)(tests?|__tests__)/|\.test\.[jt]sx?$|\.spec\.[jt]sx?$|(^|/)test_[^/]*\.py$|_test\.py$|Test\.kt$|Tests?\.swift$' | grep -v '^$' || true)"
        _redkind="$(ovn_nnr_redkind "$OVN_CHANGED_ALL" "$OVN_NONTEST" "${OVN_RI_NEW:-}")"
        echo "--- NO-NEW-RED GUARD: commit left the suite red (${_redkind}) — reverting so feature stays green and mergeable ---" >> "$task_log"
        # NEEDS-DECISION rule (2026-10-03, A5): the SAME item reverted twice for the SAME new failing ids of an OLDER test (baseline-verified: it passed at
        # BEFORE_SHA, and the commit is not what added it) asserts the opposite of what the item asks for (iptv vod.py case). More attempts only burn GPU:
        # tag it so the selectors stop picking it (AUTO-SKIP is what every selector filters on) and a human decides which behaviour is right.
        if [ "${OVN_FIXUP_BASELINE_VERIFIED:-0}" = 1 ] && [ -n "${OVN_RI_NEW:-}" ] && [ "${OVN_NEEDS_DECISION_AFTER:-2}" -gt 0 ] 2>/dev/null \
           && declare -F ovn_fixup_nd_precondition >/dev/null 2>&1 && ovn_fixup_nd_precondition "$BEFORE_SHA" "$AFTER_SHA" "$OVN_RI_NEW"; then
          # Resolve the item against the BEFORE tree: the model's commit has usually ticked its own item [x], so the post-commit tree's
          # "top item" is the NEXT item (the wrong one would be parked and counted). The reset is the same one the revert path does anyway.
          git reset --hard "$BEFORE_SHA" --quiet; git clean -fd --quiet 2>/dev/null
          if [ -n "${_ovn_vt_base:-}" ] && ! ovn_vt_revert_held "$_ovn_vt_base" "$BEFORE_SHA" "$task_log"; then   # same escalation duty as the plain revert below
            echo "--- VERIFY-TIMEOUT HOLD: could NOT revert the held commits (streak base ${_ovn_vt_base:0:12} unreachable from HEAD): they REMAIN in HEAD unverified ---" >> "$task_log"
            emit_alert warn "$id" "verify-timeout escalation could NOT drop the held commits (streak base unreachable); they remain unverified in HEAD - needs a human look"
          fi
          _nd_top="$(ovn_resolve_top_item "$PWD" "$task_log" 2>/dev/null)"
          # 2026-10-09: when the failing test file IS the item's own target (a test item whose placeholder/test the model is writing) the failure is the item's
          # own work, not an older test asserting the opposite - never park it as NEEDS-DECISION.
          _nd_own_target=0
          if [ -n "$_nd_top" ] && [ "${OVN_OWN_TEST_IDS:-on}" != off ] && declare -F ovn_fixup_ids_hit_target >/dev/null 2>&1 && ovn_fixup_ids_hit_target "${_nd_top#*:}" "$OVN_RI_NEW"; then
            _nd_own_target=1; echo "--- NO-NEW-RED GUARD: the failing test file is the item's own target - NEEDS-DECISION not applied (plain revert) ---" >> "$task_log"
          fi
          if [ -n "$_nd_top" ] && [ "$_nd_own_target" = 0 ]; then
            _nd_hash="$(ovn_item_hash "${_nd_top#*:}" 2>/dev/null)"
            _nd_n="$(ovn_ri_revert_repeat "$SCRIPT_DIR/state" "$(basename "$PWD")" "$_nd_hash" "$OVN_RI_NEW")"
            if [ "${_nd_n:-1}" -ge "${OVN_NEEDS_DECISION_AFTER:-2}" ]; then
              _nd_ln="${_nd_top%%:*}"; _nd_ids="$(printf '%s' "$OVN_RI_NEW" | head -3 | tr '\n' ' ' | tr -d '#[]|' | cut -c1-140)"
              _nd_ids_e="$(printf '%s' "$_nd_ids" | sed -e 's/[&\\#]/\\&/g')"   # & and \ are special in a sed replacement
              sed -i "${_nd_ln}s#^- \[ \] #- [ ] [AUTO-SKIP NEEDS-DECISION: reverted ${_nd_n}x for the same older failing test (${_nd_ids_e}) - it passed before this item; the test may assert the opposite behaviour, a human must decide which is right] #" OVERNIGHT_PROGRESS.md
              if ! git diff --quiet OVERNIGHT_PROGRESS.md 2>/dev/null; then
                git add OVERNIGHT_PROGRESS.md && git commit -q -m "chore(queue): park item - repeatedly breaks an older failing test (NEEDS-DECISION)" 2>/dev/null
                timeout 30 git push -q origin "$branch" 2>/dev/null || true
                echo "--- NO-NEW-RED GUARD: item tagged NEEDS-DECISION (reverted ${_nd_n}x for the same older failing test(s)) ---" >> "$task_log"
                emit_alert warn "$id" "NEEDS-DECISION: item reverted ${_nd_n}x for the same older failing test(s) (${_nd_ids}); parked for a human"
              else
                echo "--- NO-NEW-RED GUARD: NEEDS-DECISION tag did NOT apply (line ${_nd_ln} is not an open '- [ ]' item); plain revert ---" >> "$task_log"
                emit_alert warn "$id" "reverted a commit that left tests red (NEEDS-DECISION tag could not be applied)"
              fi
              echo "no-op(reverted-red)"
              return
            fi
          fi
        fi
        # 2026-10-18 (D4): an escalated verify-timeout streak reverts the HELD commits too (they were never verified). ovn_vt_revert_held resets to the streak base when no queue bookkeeping
        # was committed since, else undoes the held commits' changes on every non-bookkeeping path and KEEPS the bookkeeping (parks/credits/refills). When it cannot (base not an ancestor)
        # the held commits stay in HEAD: say so (log + alert) instead of claiming a revert, and the next streak starts from the then-current HEAD.
        git reset --hard "$BEFORE_SHA" --quiet
        if [ -n "${_ovn_vt_base:-}" ] && ! ovn_vt_revert_held "$_ovn_vt_base" "$BEFORE_SHA" "$task_log"; then
          echo "--- VERIFY-TIMEOUT HOLD: could NOT revert the held commits (streak base ${_ovn_vt_base:0:12} unreachable from HEAD): they REMAIN in HEAD unverified ---" >> "$task_log"
          emit_alert warn "$id" "verify-timeout escalation could NOT drop the held commits (streak base unreachable); they remain unverified in HEAD - needs a human look"
        fi
        git clean -fd --quiet 2>/dev/null
        # 2026-10-17 (iptv review): rc=124 = the verify cap killed the suite; the revert proves nothing about the commit. Say so (a venv missing pytest-xdist made every iptv verify do this).
        if tail -c 4000 "$task_log" 2>/dev/null | grep -aqE 'verify-suite-red: .* rc=124( |$)'; then
          emit_alert warn "$id" "verify TIMED OUT (rc=124, suite exceeded its cap) - the revert is NOT evidence the commit was red; check pytest-xdist/venv/box load"
        else
          emit_alert warn "$id" "reverted a commit that left tests red (${_redkind}); feature kept green for hygiene"
        fi
        echo "no-op(reverted-red)"
        return
      fi

      # POST-CYCLE CONTRACT HOOK (q-contract 2026-11-25; OVN_POSTCYCLE_CONTRACT=off|shadow|enforce, default shadow): AFTER the Tier-2 fix-up (which can retype a schema AFTER the pre-verify
      # auto-regen above ran) run the repo's artifact tests (frozen openapi contract, route-tag descriptions); a regen that fixes THIS cycle's new red is committed with the cycle, a red no
      # regen can fix reverts the cycle like any red test. Inherited reds never revert (baseline-compared). shadow logs would-regen/would-revert to state/contract_regen_shadow.log only.
      if [ "$VERIFY_RESULT" != "fail" ] && [ "$VERIFY_RESULT" != "skip" ]; then
        ovn_postcycle_contract "$BEFORE_SHA" "$AFTER_SHA" "$task_log" "$id"; _ovn_pcc_rc=$?
        if [ "$_ovn_pcc_rc" -ne 0 ]; then
          git reset --hard "$BEFORE_SHA" --quiet; git clean -fd --quiet 2>/dev/null
          emit_alert warn "$id" "reverted a commit that turned the OpenAPI contract/route-tag tests red (postcycle contract hook); feature kept green for hygiene"
          echo "no-op(reverted-red)"
          return
        fi
        if [ "${OVN_PCC_AFTER:-$AFTER_SHA}" != "$AFTER_SHA" ]; then AFTER_SHA="$OVN_PCC_AFTER"; _ovn_land_sha="$AFTER_SHA"; fi
      fi

      # TEST-ONLY GUARD (2026-10-09, shadow by default): a test item whose cycle diff touches production files is tagged [prod-touch] (enforce: reverted).
      _ovn_prod_touch=""
      if [ "$VERIFY_RESULT" != "fail" ] && declare -F ovn_testonly_guard >/dev/null 2>&1; then
        if ovn_testonly_guard "$BEFORE_SHA" "$task_log" "$id"; then _ovn_prod_touch="${OVN_TOGUARD_TAG:-}"; else echo "$OVN_FXI_STATUS"; return; fi
      fi

      # DOC POST-CHECK (2026-10-10, package docexec, BX-01; shadow by default, OVN_DOC_POSTCHECK=off|shadow|enforce): a model-written supply:gd-missing-doc commit must ADD a `##` line
      # directly above each named func without leaving an orphan/duplicate `##` block or a re-added func line; flagged commits get '[doc-postcheck]' on the push status (enforce: reset).
      _ovn_doc_tag=""
      if [ "$VERIFY_RESULT" != "fail" ] && declare -F ovn_doc_postcheck_gate >/dev/null 2>&1; then
        if ovn_doc_postcheck_gate "$BEFORE_SHA" "$task_log" "$id"; then _ovn_doc_tag="${OVN_DPC_TAG:-}"; else echo "$OVN_FXI_STATUS"; return; fi
      fi

      # VERIFY-SKIP GUARD, second checkpoint (2026-09-29): a BUILD-GATE or Tier-2
      # fix-up above may have re-run verification and landed on "skip" (lock
      # contention) rather than "pass"/"fail" - the initial guard right after the
      # first run_repo_verification call only covers the common case where the
      # very first verify hit the skip. Without this second check, a "skip" here
      # would fall through the NO-NEW-RED GUARD above unnoticed (it only matches
      # "fail") straight into the auto-credit/push path below, which historically
      # treated anything that wasn't literally "fail" as landable. Same fix, same
      # reasoning: hold this cycle's commit unpushed rather than credit/push code
      # that was never actually re-verified after the fix-up attempt.
      if [ "$VERIFY_RESULT" = "skip" ]; then
        echo "--- VERIFY-SKIP GUARD (post-fixup): re-verification could not run (lock contention) — holding this cycle's commit unpushed instead of landing it unverified ---" >> "$task_log"
        ovn_verify_skip_status "${_ovn_voff:-0}"
        return
      fi

      # Red-green check (2026-08-25 Tier-3): did a bugfix's new test earn its
      # pass? Runs on the code state before the bookkeeping doc commit.
      REDGREEN="$(run_redgreen_check "$BEFORE_SHA" "$AFTER_SHA")"
      _skip_credit=0; _rg_refuse=0
      case "$REDGREEN" in
        restore-failed-dirty)
          echo "--- RED-GREEN RESTORE FAILED and the tree could not be reset to ${AFTER_SHA:0:12}: holding the cycle, nothing credited or pushed ---" >> "$task_log"
          echo "error(redgreen-restore-failed - tree not restorable, held unpushed)"
          return ;;
        restore-failed)
          echo "--- RED-GREEN RESTORE not confirmed: tree hard-reset to ${AFTER_SHA:0:12}; cycle flagged, crediting skipped ---" >> "$task_log"
          _skip_credit=1 ;;
      esac
      if [ "$REDGREEN" = "suspect" ]; then
        echo "--- RED-GREEN SUSPECT: new test(s) passed WITHOUT the fix (vacuous or mirrors the bug) ---" >> "$task_log"
        emit_alert warn "$id" "red-green: a new test passed without the fix (possible vacuous/mirror test) — review the diff on ${branch}"
        # 2026-11-02 (outcomes F1/F5): OVN_REDGREEN_SUSPECT=shadow (default) logs what enforce would do; enforce skips every credit path and records an auto-credit REFUSED marker (below) => landed-uncredited
        if ovn_redgreen_suspect_policy "$task_log" "$id" "$(basename "$PWD")"; then _skip_credit=1; _rg_refuse=1; fi
      fi

      ovn_phase commit start
      echo "--- landing: bookkeeping + auto-credit + push phase ---" >> "$task_log"   # 2026-10-09: segment marker for ovn_landed_uncredited (best-of-N reuses this log)
      [ "${_rg_refuse:-0}" = 1 ] && echo "--- auto-credit: REFUSED - red-green SUSPECT: the new test(s) passed without the fix (OVN_REDGREEN_SUSPECT=enforce); nothing credited ---" >> "$task_log"
      # Runner-owned progress bookkeeping (2026-08-25 Tier-1). The model declared
      # what it did via DONE:/DECISION:/NEW: trailers in its commit message(s);
      # apply them to OVERNIGHT_PROGRESS.md deterministically here. Gated on
      # verification NOT failing — a broken build must never mark an item done.
      # The tiny doc commit rides the same push below (no extra push).
      if [ "$VERIFY_RESULT" != "fail" ] && [ "$_skip_credit" = 0 ] && [ -f "OVERNIGHT_PROGRESS.md" ]; then
        PROG_MSGS="$(git log --format=%B "${BEFORE_SHA}..${AFTER_SHA}")"
        PROG_OUT="$(printf '%s' "$PROG_MSGS" | ovn_hto 60 update_progress python3 "$SCRIPT_DIR/update_progress.py" OVERNIGHT_PROGRESS.md 2>>"$task_log")"
        if [ "$PROG_OUT" != "unchanged" ]; then
          echo "--- progress bookkeeping: ${PROG_OUT} ---" >> "$task_log"
          # 2026-10-09 (harness-credit-integrity item 7): a DONE: trailer ticks an item on the model's say-so; un-tick the ones whose own VERIFY FAILS (OVN_VERIFY_GATE_MODE)
          if declare -F ovn_bookkeeping_verify_gate >/dev/null 2>&1; then
            _bk_refused="$(ovn_bookkeeping_verify_gate OVERNIGHT_PROGRESS.md "$task_log")"
            [ "${_bk_refused:-0}" -gt 0 ] 2>/dev/null && echo "--- progress bookkeeping: ${_bk_refused} DONE-trailer credit(s) refused (item's own VERIFY failed), left open ---" >> "$task_log"
          fi
          # 2026-10-02 (harness-X X1): refuse if the tree is not exactly the cycle's commit, and commit ONLY the progress file
          # (pathspec commit): a bare `git commit` here swept a half-restored index into history on 2026-10-02 13:14 CDT.
          if _bk_bad="$(ovn_tree_matches_sha "$AFTER_SHA" OVERNIGHT_PROGRESS.md "$BEFORE_SHA" 2>/dev/null)" || [ -z "$_bk_bad" ]; then
            git add -- OVERNIGHT_PROGRESS.md
            if ! git diff --cached --quiet; then
              git commit -m "docs: runner-owned progress bookkeeping" --quiet -- OVERNIGHT_PROGRESS.md
              AFTER_SHA="$(git rev-parse HEAD)"
            fi
          else
            echo "--- progress bookkeeping: REFUSED - tree differs from ${AFTER_SHA:0:12} (${_bk_bad}) ---" >> "$task_log"
            git checkout -q -- OVERNIGHT_PROGRESS.md 2>/dev/null   # drop only OUR uncommitted edit; leave the unexpected paths for the flagged cycle
            emit_alert warn "$id" "progress bookkeeping refused: working tree differs from the cycle commit (${_bk_bad})"
          fi
        fi
      fi

      # Auto-credit (2026-08-29, per-file; REBUILT 2026-10-02, harness-X X1). The 27B almost never emits DONE: trailers, so the bookkeeping
      # above can't check items off. A green commit may credit an item ONLY when (a) the touched path EQUALS the item's own named path,
      # (b) the touched file is real work (real diff, not a 0/0 add, not a placeholder stub), (c) the item's own VERIFY: clause exists, is safe
      # to run, and PASSES, (d) the tree equals AFTER_SHA, and (e) the tick commit stages ONLY OVERNIGHT_PROGRESS.md. The old block credited the
      # first item whose TEXT merely contained a touched file name and never ran VERIFY (false credits 2026-10-02: TAA T1/T2 sync-Anthropic-client,
      # billwatch articles.py via article_relevance.py) and committed with a bare `git commit -q` / `git add`. Full rationale: scripts/lib_auto_credit.sh.
      # The earlier 2026-09-20 REAL-DIFF guard (a 0/0 empty add is not work) lives on as ovn_ac_has_real_diff.
      if [ "$VERIFY_RESULT" != "fail" ] && [ "$_skip_credit" = 0 ] && [ -f "OVERNIGHT_PROGRESS.md" ]; then
        ovn_auto_credit "$BEFORE_SHA" "$AFTER_SHA" "OVERNIGHT_PROGRESS.md" "$task_log" || true
        AFTER_SHA="$(git rev-parse HEAD)"
      fi

      # 2026-11-10 (Z8b-B): SHADOW audit of the cycle's own commit range with the Z3/Z5/Z7 landing gates (they only ever saw staged steps; the audit's silent-gate landings were plain aider commits). Never blocks.
      declare -F z3_commit_audit >/dev/null 2>&1 && z3_commit_audit "$PWD" "$BEFORE_SHA" "$AFTER_SHA" "${PROMPT:-}" "$STATE_DIR" "$(basename "$PWD"):commit" || true
      ovn_phase commit end
      ovn_phase push start
      if ovn_gitb push origin "$branch" --quiet 2>>"$task_log"; then
        ovn_phase push end "rc=0"
        case "$VERIFY_RESULT" in
          fail) PUSH_STATUS="pushed(tests:FAIL - see log)" ;;
          pass) PUSH_STATUS="pushed(tests:pass)" ;;
          *) PUSH_STATUS="pushed" ;;
        esac
        ovn_cycle_credit_only "$BEFORE_SHA" "$AFTER_SHA" && PUSH_STATUS="${PUSH_STATUS} [credit-only]"   # r11 F7: progress-file-only push = bookkeeping, not a landing (kept right after the base status: outcomes status is cut to 80 chars)
        [ "$REDGREEN" = "suspect" ] && PUSH_STATUS="${PUSH_STATUS} [redgreen:SUSPECT]"
        [ "$REDGREEN" = "restore-failed" ] && PUSH_STATUS="${PUSH_STATUS} [redgreen:RESTORE-FAILED]"
        [ -n "${_ovn_prod_touch:-}" ] && PUSH_STATUS="${PUSH_STATUS} ${_ovn_prod_touch}"
        [ -n "${_ovn_doc_tag:-}" ] && PUSH_STATUS="${PUSH_STATUS} ${_ovn_doc_tag}"
        _ovn_lint_detail="$(mktemp 2>/dev/null || echo "/tmp/ovn_lint_detail.$$")"
        LINT_ISSUES="$(run_lint_check "$BEFORE_SHA" "$AFTER_SHA" "$_ovn_lint_detail")"
        if [ "${LINT_ISSUES:-0}" -gt 0 ]; then
          # 2026-10-09 (item 13): [lint:+N/-M] = findings this commit ADDED / REMOVED in the files it touched, shown only when the net change is a regression
          read -r _ovn_lint_n _ovn_lint_m < "$_ovn_lint_detail" 2>/dev/null || true
          if [ "${OVN_LINT_DELTA:-on}" = off ]; then PUSH_STATUS="${PUSH_STATUS} [lint:${LINT_ISSUES}]"; else PUSH_STATUS="${PUSH_STATUS} [lint:+${_ovn_lint_n:-$LINT_ISSUES}/-${_ovn_lint_m:-0}]"; fi
        fi
        rm -f "$_ovn_lint_detail"
        [ "$(run_coverage_check "$BEFORE_SHA" "$AFTER_SHA")" = "untested" ] && PUSH_STATUS="${PUSH_STATUS} [untested-change]"
        # Per-item landed-hash marker (2026-09-29): ovn_item_guard.sh's per-(id,item_hash)
        # streak files (see its own header comment for the root-cause writeup) need to know
        # EXACTLY which item(s) this cycle checked off to clear only their own streak, never
        # an unrelated stuck item's — the checkbox is already flipped to "- [x] " by the
        # progress-bookkeeping/auto-credit blocks above by the time that guard runs, so it
        # can no longer identify "the landed item" from a fresh top-of-file read itself.
        # Diff OVERNIGHT_PROGRESS.md across this cycle's whole commit range (covers BOTH the
        # per-file auto-credit path and the DONE:-trailer bookkeeping path — whichever one
        # actually flipped a line) and hash every newly-checked-off line the same way this
        # guard does, via the shared ovn_item_hash() (scripts/lib_item_select.sh).
        [ "$VERIFY_RESULT" = "pass" ] && ovn_vt_reset "$SCRIPT_DIR/state" "$(basename "$PWD")"   # 2026-10-18 (D4): a verified landing ends the verify-timeout hold streak
        if [ "$VERIFY_RESULT" = "pass" ] && command -v ovn_item_hash >/dev/null 2>&1; then
          while IFS= read -r _landed_line; do
            [ -z "$_landed_line" ] && continue
            echo "--- auto-credit: item-hash $(ovn_item_hash "$_landed_line") ---" >> "$task_log"
            ovn_ri_revert_reset "$SCRIPT_DIR/state" "$(basename "$PWD")" "$(ovn_item_hash "$_landed_line")" 2>/dev/null || true
          done < <(git diff "$BEFORE_SHA" "$AFTER_SHA" -- OVERNIGHT_PROGRESS.md 2>/dev/null | grep -E '^\+- \[[xX]\] ' | sed -E 's/^\+//')
        fi
        # LANDED-COMMIT REACHABILITY (2026-10-03, A6): a push that exits 0 proves nothing when the cycle's commit was reset away before it ran
        # ("Everything up-to-date" on a tree reset to BEFORE_SHA): xlite recorded "pushed" 3x for work origin never had. Require AFTER_SHA to be an
        # ancestor of origin/<branch>; a fetch failure is unknown and keeps the old status.
        # h13: report the sha that ACTUALLY failed (it was always AFTER_SHA, even when the lost one was the verified _ovn_land_sha)
        _ovn_lost_sha=""
        if ! ovn_ri_commit_reachable "$AFTER_SHA" "$branch"; then _ovn_lost_sha="$AFTER_SHA"
        elif ! ovn_ri_commit_reachable "${_ovn_land_sha:-}" "$branch"; then _ovn_lost_sha="$_ovn_land_sha"; fi
        if [ -n "$_ovn_lost_sha" ]; then
          echo "--- LANDING CHECK: ${_ovn_lost_sha:0:12} is NOT reachable from origin/${branch} after the push - the commit was lost before it was pushed ---" >> "$task_log"
          emit_alert warn "$id" "commit ${_ovn_lost_sha:0:12} not reachable from origin/${branch} after push (commit-lost-before-push); not counted as landed"
          echo "error-transient(commit-lost-before-push)"
          return
        fi
        [ "${OVN_BASELINE_RED_N:-0}" -gt 0 ] 2>/dev/null && PUSH_STATUS="${PUSH_STATUS} [baseline-red:${OVN_BASELINE_RED_N}]"
        echo "$PUSH_STATUS"
      else
        # Push rejected (usually non-fast-forward: origin advanced from a
        # concurrent queue push OR a manual push). This is an INFRA divergence,
        # NOT a task failure - self-heal by rebasing onto origin and retrying,
        # and do NOT let it count toward the 3-strike safety valve (that was
        # auto-disabling healthy repos - billwatch/shrike - during heavy manual
        # pushing). If the rebase-retry also fails, emit a transient status.
        ovn_phase push end "rc=rejected"
        echo "--- push rejected; rebasing onto origin/${branch} and retrying ---" >> "$task_log"
        # Z7-B: bounded (OVN_PUSH_RETRY_N rebase attempts / OVN_PUSH_RETRY_CAP_S wall clock, every git call under `timeout`, no tty prompt); same `pull --rebase` semantics as before
        if ovn_push_rebase_retry "$branch" "$task_log"; then
          # rebase rewrote the commit(s): AFTER_SHA itself is no longer an ancestor, so check the rebased HEAD (which must also differ from BEFORE_SHA)
          if [ "$(git rev-parse HEAD)" = "$BEFORE_SHA" ] || ! ovn_ri_commit_reachable "$(git rev-parse HEAD)" "$branch"; then
            echo "--- LANDING CHECK (after-rebase): the rebased commit is NOT reachable from origin/${branch} ---" >> "$task_log"
            emit_alert warn "$id" "after-rebase push: commit not reachable from origin/${branch} (commit-lost-before-push)"
            echo "error-transient(commit-lost-before-push)"
            return
          fi
          ovn_cycle_credit_only "$BEFORE_SHA" "$AFTER_SHA" && { echo "pushed(after-rebase) [credit-only]"; return; }   # r11 F7 (the pre-rebase cycle diff is what decides it)
          echo "pushed(after-rebase)"
        else
          git rebase --abort >/dev/null 2>&1 || true
          ovn_gitb fetch -q origin "$branch" 2>/dev/null && git reset --hard "origin/$branch" >/dev/null 2>&1 || true
          echo "error-transient(push-diverged - resynced, retry next cycle)"
        fi
      fi
    elif { command -v ovn_log_has_api_error >/dev/null 2>&1 && ovn_log_has_api_error "$task_log"; } \
         || { ! command -v ovn_log_has_api_error >/dev/null 2>&1 && grep -qE "ContextWindowExceededError|BadRequestError|APIError|RateLimitError|Traceback \(most recent call last\)" "$task_log"; }; then
      # 2026-10-02 (harness Y3): narrowed to REAL API/transport markers; aider's own '# Fix any errors below' lint tracebacks no longer match
      # (see ovn_log_has_api_error in scripts/lib_item_select.sh). The lib-missing fallback keeps the old pattern.
      # Aider often exits 0 even after an internal API exception (e.g. the
      # model asking for more files than fit in context) - it just prints the
      # error and stops, which looks identical to a genuine "nothing needed
      # changing" no-op unless we check the log content too. Without this, a
      # systematically-broken task would report "no-op" forever and never trip
      # the safety valve. error_status downgrades a transient blip so it doesn't
      # count toward the valve.
      error_status "$task_log" "error(model/API error - see log)"
    else
      # IMPLEMENT-TIME ALREADY-DONE (2026-09-28): the scout's strict VERDICT: line already
      # gets ALREADY-DONE short-circuited to no-op(ALREADY-DONE) (benign - see the scout
      # block above and ovn_outcome_buckets.py's canonical classifier). But when the scout
      # says PROCEED and the IMPLEMENT pass then independently concludes mid-attempt that
      # the target is already correct/passing and makes no change, that fell through to a
      # bare "no-op" - bucketed BAD (a real flail) even though it's the exact same benign
      # situation, just discovered one step later. Confirmed live on iptv_apps: this exact
      # shape happened and was wrongly counted as a failure. Look for the SAME real-world
      # already-done phrasing calibrated for ovn_credit_already_satisfied.sh's crediting
      # fix (see that script's own 2026-09-28 header for the full phrase list + evidence)
      # in the tail of this attempt's own log - a lighter-touch heuristic than the scout's
      # strict VERDICT format (there is no equivalent structured field mid-implement), but
      # scoped to the LAST ~4000 chars (the model's final concluding remarks) rather than
      # the whole log, so a phrase quoted deep in an earlier file dump/repo-map can't cause
      # a false benign classification. Conservative by construction: this only reduces a
      # bare no-op (already the "nothing landed" case) to a milder bucket when there is a
      # concrete positive signal the model concluded no change was needed - it can never
      # cause a genuine flail (no such language) to be misclassified as benign, and it can
      # never cause a real code change to be discarded (AFTER_SHA already equals BEFORE_SHA
      # to even reach this branch).
      if [ "${_ovn_del_already:-0}" = 1 ] && [ "$AFTER_SHA" = "$BEFORE_SHA" ]; then
        echo "no-op(ALREADY-DONE)"   # h13: every DELETE: target was already deleted by an earlier commit
      elif tail -c 4000 "$task_log" 2>/dev/null | grep -qiE "already (fully |correctly |completely |essentially |be )*(done|implemented|imported|present|in place|use|uses|has|have|correct|handled|handles|satisfied|satisfies|been|exists?|contains?|defined|defines|covers?|tests?|validates?|guards?|fine|good|complete)|no (code |further |additional )*changes? (are |is )?(needed|required|necessary)|nothing to (change|do|add)|is already (there|the case)|already (passes|passing)|does not (need|require) (any )?changes?"; then
        echo "no-op(ALREADY-DONE)"
      else
        echo "no-op"
      fi
    fi
  )
}

run_train_job_task() {
  local id="$1" project="$2" task_name="$3" engine="$4" version="$5" task_log="$6"

  {
    echo "=== Stopping inference container (${INFERENCE_CONTAINER}) to free the GPU ==="
    docker stop "${INFERENCE_CONTAINER}"
  } >> "$task_log" 2>&1
  STOP_EXIT=$?

  TRAIN_EXIT=1
  if [ "$STOP_EXIT" -eq 0 ]; then
    {
      echo ""
      echo "=== Running training job: ${project}/${task_name} (engine=${engine}, version=${version}) ==="
      cd "$TRAINING_DIR" && . .venv/bin/activate && python scripts/train.py \
        --project "${project}" --task "${task_name}" --engine "${engine}" --version "${version}"
    } >> "$task_log" 2>&1
    TRAIN_EXIT=$?
  else
    echo "Skipping training run: failed to stop the inference container (see log)." >> "$task_log"
  fi

  # ALWAYS restart inference afterward, regardless of stop/train success.
  {
    echo ""
    echo "=== Restarting inference container ==="
    docker start "${INFERENCE_CONTAINER}"
    HEALTHY=0
    for i in $(seq 1 24); do
      HEALTH="$(docker inspect --format='{{.State.Health.Status}}' "${INFERENCE_CONTAINER}" 2>/dev/null || echo unknown)"
      echo "  [$i] health: ${HEALTH}"
      [ "$HEALTH" = "healthy" ] && { HEALTHY=1; break; }
      sleep 5
    done
  } >> "$task_log" 2>&1
  # 2026-09-30: RESTART_EXIT used to be the exit status of the LAST `sleep` (always 0), so "trained-but-inference-restart-failed" was unreachable
  if [ "${HEALTHY:-0}" = 1 ]; then RESTART_EXIT=0; else RESTART_EXIT=1; fi

  if [ "$STOP_EXIT" -ne 0 ]; then
    echo "error(could not stop inference, exit=${STOP_EXIT})"
  elif [ "$TRAIN_EXIT" -ne 0 ]; then
    echo "error(training exit=${TRAIN_EXIT}, inference restart exit=${RESTART_EXIT})"
  elif [ "$RESTART_EXIT" -ne 0 ]; then
    echo "trained-but-inference-restart-failed(exit=${RESTART_EXIT}) — check manually"
  else
    echo "trained"
  fi
}

# Consecutive-failure tracking: bumps a per-task counter file on error/no-op,
# resets it on any non-error outcome. If a task hits MAX_CONSECUTIVE_FAILURES,
# auto-disable THAT TASK (not the whole queue - see header comment) rather
# than keep burning GPU time on it every 2 hours indefinitely.
check_and_record_failure() {
  local id="$1" status="$2"
  local count_file="$FAIL_DIR/${id}.count"
  case "$status" in
    error-transient*|committed-but-push-failed*|push-diverged*|*push-diverged*)
      # A LiteLLM/network blip — do NOT count toward the valve (and don't reset
      # a real streak either): just leave the counter untouched so a run of
      # transient failures can't disable a healthy task, and a real failure
      # before/after still accumulates correctly.
      log "transient error for ${id} — not counted toward the safety valve"
      ;;
    reverted*)
      local count=0
      [ -f "$count_file" ] && count="$(cat "$count_file")"
      count=$((count + 1))
      echo "$count" > "$count_file"
      if [ "$count" -ge "$MAX_CONSECUTIVE_FAILURES" ]; then
        jq --arg id "$id" '(.[] | select(.id == $id)).enabled = false' "$TASKS_FILE" > "$TASKS_FILE.tmp" && mv "$TASKS_FILE.tmp" "$TASKS_FILE"
        log "SAFETY VALVE: task '${id}' has failed ${count} times in a row — auto-disabled THIS TASK ONLY (the rest of the queue keeps running). Check ${FAIL_DIR}/${id}.count and its log, fix the issue, then 'queue.sh enable ${id}'."
        emit_alert crit "$id" "AUTO-DISABLED after ${count} consecutive failures (last: ${status}) — check: queue.sh log ${id}"
      fi
      ;;
    *)
      rm -f "$count_file"
      ;;
  esac
}

# No-op streak tracking (2026-08-25 Tier-2 hardening). Separate from the failure
# valve: a no-op is not a failure, so it never disables a task — but a long
# no-op streak means a task has silently stopped making progress (stuck item, or
# an exhausted backlog it isn't refilling). Alert exactly once at the threshold
# (== not >=) so it surfaces without spamming every subsequent cycle. Any real
# pushed progress resets the streak.
track_progress_signal() {
  local id="$1" status="$2"
  local noop_file="$NOOP_DIR/${id}.count"
  case "$status" in
    no-op)
      local c=0
      [ -f "$noop_file" ] && c="$(cat "$noop_file")"
      c=$((c + 1))
      echo "$c" > "$noop_file"
      if [ "$c" -eq "$NOOP_STREAK_ALERT" ]; then
        emit_alert warn "$id" "no-op'd ${c} cycles in a row — likely a stuck item or an unrefilled backlog; check its Next Steps."
      fi
      ;;
    pushed*)
      rm -f "$noop_file"
      ;;
    *)
      : # errors are the failure valve's job; leave the no-op streak as-is
      ;;
  esac
}

# ============================================================================
# Coder-30B fast-batch (2026-09-02). OFF by default (OVN_CODER_FAST=0). When ON,
# batches SIMPLE (classifier T1/T2) discrete items into ONE coder GPU window
# (stop 27B -> serve coder-30b -> process via the SAME run_aider_fix_task + ALL
# gates, model=coder-30b + --edit-format diff -> restore 27B). Below the
# break-even batch size, no swap (items run on 27B normally). Fully reversible:
# with the toggle OFF, CODER_DONE stays empty and OVN_ACTIVE_MODEL/OVN_EDIT_FORMAT
# stay unset, so every existing code path is byte-for-byte unchanged.
# ============================================================================
OVN_CODER_ALIAS="${OVN_CODER_ALIAS:-coder-30b}"
OVN_CODER_GGUF="${OVN_CODER_GGUF:-Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf}"
OVN_CODER_CTX="${OVN_CODER_CTX:-32768}"
OVN_SERVE_EVAL="${OVN_SERVE_EVAL:-/run/media/mhintermeister/secondary_drive1/LocalProjects/shrike-ai-lab/scripts/serve-eval.sh}"
CODER_DONE=""

coder_window_open() {
  mkdir -p "$STATE_DIR"; touch "$STATE_DIR/coder_window.hold"
  log "CODER WINDOW: hold set; stopping 27B (${INFERENCE_CONTAINER}); serving ${OVN_CODER_GGUF}"
  docker stop "$INFERENCE_CONTAINER" >/dev/null 2>&1 || true
  local i
  for i in $(seq 1 30); do [ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits 2>/dev/null | head -1)" -lt 3000 ] && break; sleep 2; done
  bash "$OVN_SERVE_EVAL" "$OVN_CODER_GGUF" "$OVN_CODER_CTX" >/dev/null 2>&1 || { log "CODER WINDOW: serve-eval failed"; return 1; }
  for i in $(seq 1 40); do [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8083/health 2>/dev/null)" = "200" ] && break; sleep 3; done
  [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8083/health 2>/dev/null)" = "200" ] || { log "CODER WINDOW: coder backend not healthy"; return 1; }
  local ok; ok="$(curl -s "$LITELLM_BASE/v1/chat/completions" -H 'Content-Type: application/json' -H "Authorization: Bearer $LITELLM_MASTER_KEY" -d "{\"model\":\"$OVN_CODER_ALIAS\",\"messages\":[{\"role\":\"user\",\"content\":\"ok\"}],\"max_tokens\":3}" 2>/dev/null | grep -c '"choices"')"
  [ "$ok" -ge 1 ] || { log "CODER WINDOW: LiteLLM did not route ${OVN_CODER_ALIAS}"; return 1; }
  log "CODER WINDOW: coder up + LiteLLM routing ${OVN_CODER_ALIAS}."
  return 0
}

coder_window_close() {
  log "CODER WINDOW: stopping coder; restoring 27B (${INFERENCE_CONTAINER})"
  docker rm -f shrike-eval >/dev/null 2>&1 || true
  docker start "$INFERENCE_CONTAINER" >/dev/null 2>&1 || true
  local i
  for i in $(seq 1 30); do [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8081/health 2>/dev/null)" = "200" ] && break; sleep 3; done
  rm -f "$STATE_DIR/coder_window.hold"
  if [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8081/health 2>/dev/null)" = "200" ]; then
    log "CODER WINDOW: 27B restored + healthy."
  else
    log "CODER WINDOW: WARNING 27B not healthy after restore — gpu_autoswap watcher will retry."
    emit_alert warn "coder-window" "27B did not health-check after a coder window; watcher should restore it. Check docker ps."
  fi
}

coder_process_index() {
  local i="$1"
  local ID TYPE ENABLED TASK_LOG REPO REPO_BASENAME HOLD_FILE PROMPT PERSISTENT MAP_TOKENS SKIP_AGENTS_MD MAX_FILES PROTECTED_FILES TIMEOUT_SECS BRANCH STATUS VERSION_OR_BRANCH
  ID="$(jq -r ".[$i].id" "$TASKS_FILE")"
  if [ "${OVN_CODER_FAST:-0}" = "1" ]; then case " ${CODER_DONE:-} " in *" ${ID} "*) return 0;; esac; fi
  TYPE="$(jq -r ".[$i].type // \"aider_fix\"" "$TASKS_FILE")"
  ENABLED="$(jq -r ".[$i].enabled | if . == null then true else . end" "$TASKS_FILE")"
  TASK_LOG="$LOG_RUN_DIR/${ID}.log"
  : > "$TASK_LOG.headbefore" 2>/dev/null; : > "$TASK_LOG.stagefr" 2>/dev/null   # P4: per-cycle sidecars start empty
  [ "$ENABLED" = "true" ] || return 0
  [ "$TYPE" = "aider_fix" ] || return 0
  REPO="$(jq -r ".[$i].repo" "$TASKS_FILE")"
  REPO_BASENAME="$(basename "$REPO")"; HOLD_FILE="$STATE_DIR/HOLD_${REPO_BASENAME}"
  if [ -f "$HOLD_FILE" ]; then
    if [ -n "$(find "$HOLD_FILE" -mmin +$((HOLD_MAX_HOURS * 60)) 2>/dev/null)" ]; then rm -f "$HOLD_FILE"; else
      log "[CODER] Task ${ID} skipped — repo ${REPO_BASENAME} on hold."; return 0; fi
  fi
  PROMPT="$(jq -r ".[$i].prompt" "$TASKS_FILE")"
  PERSISTENT="$(jq -r ".[$i].persistent_branch // false" "$TASKS_FILE")"
  MAP_TOKENS="$(jq -r ".[$i].map_tokens // \"\"" "$TASKS_FILE")"
  SKIP_AGENTS_MD="$(jq -r ".[$i].skip_agents_md // false" "$TASKS_FILE")"
  MAX_FILES="$(jq -r ".[$i].max_files // 2" "$TASKS_FILE")"
  PROTECTED_FILES="$(jq -r ".[$i].protected_files // [] | join(\",\")" "$TASKS_FILE")"
  TIMEOUT_SECS="$(jq -r ".[$i].timeout_secs // 600" "$TASKS_FILE")"
  if [ "$PERSISTENT" = "true" ]; then BRANCH="overnight/feature"; else BRANCH="overnight/${RUN_KEY}/${ID}"; fi
  log "=== [CODER] Task ${ID} (model=${OVN_CODER_ALIAS}, edit-format=diff) ==="
  export OVN_ACTIVE_MODEL="$OVN_CODER_ALIAS" OVN_EDIT_FORMAT="diff"
  STATUS="$(run_aider_fix_task "$ID" "$REPO" "$PROMPT" "$BRANCH" "$PERSISTENT" "$TASK_LOG" "$MAP_TOKENS" "$SKIP_AGENTS_MD" "$MAX_FILES" "$PROTECTED_FILES" "$TIMEOUT_SECS")"
  unset OVN_ACTIVE_MODEL OVN_EDIT_FORMAT
  VERSION_OR_BRANCH="$BRANCH"
  log "Task ${ID}: ${STATUS}"
  echo "| ${ID} | ${TYPE} | ${STATUS} (coder) | ${VERSION_OR_BRANCH} | ${TASK_LOG} |" >> "$REPORT_FILE"
  [ -x "$SCRIPT_DIR/scripts/ovn_item_guard.sh" ] && "$SCRIPT_DIR/scripts/ovn_item_guard.sh" "$REPO" "$STATUS" "$STATE_DIR" "$ID" "${TASK_LOG:-}" 2>/dev/null || true
  check_and_record_failure "$ID" "$STATUS"
  [ -x "$SCRIPT_DIR/scripts/ovn_cycle_triage.sh" ] && "$SCRIPT_DIR/scripts/ovn_cycle_triage.sh" "$REPO" "$STATUS" "$TASK_LOG" "$STATE_DIR" "$ID" 2>/dev/null || true
  track_progress_signal "$ID" "$STATUS"
  CODER_DONE="${CODER_DONE} ${ID}"
}

coder_fast_prepass() {
  local min="${OVN_CODER_MIN_BATCH:-4}" i explicit persist prompt tag
  local idxs=""
  for i in $(seq 0 $((TASK_COUNT - 1))); do
    [ "$(jq -r ".[$i].type // \"aider_fix\"" "$TASKS_FILE")" = "aider_fix" ] || continue
    [ "$(jq -r ".[$i].enabled | if . == null then true else . end" "$TASKS_FILE")" = "true" ] || continue
    explicit="$(jq -r ".[$i].coder_eligible | if . == null then \"\" else tostring end" "$TASKS_FILE")"   # 2026-09-30: jq `//` treats false as empty, so coder_eligible:false was ignored
    [ "$explicit" = "false" ] && continue
    if [ "$explicit" = "true" ]; then idxs="${idxs} ${i}"; continue; fi
    persist="$(jq -r ".[$i].persistent_branch // false" "$TASKS_FILE")"
    if [ "$persist" = "true" ] && [ "${OVN_CODER_INCLUDE_PERSISTENT:-0}" != "1" ]; then continue; fi
    prompt="$(jq -r ".[$i].prompt" "$TASKS_FILE")"
    tag="$(ovn_hto 60 classify python3 "$SCRIPT_DIR/scripts/ovn_classify.py" --tag "$prompt" 2>/dev/null || echo '')"
    case "$tag" in *"·T1·"*|*"·T2·"*) idxs="${idxs} ${i}";; esac
  done
  local n; n="$(echo $idxs | wc -w)"
  if [ "$n" -lt "$min" ]; then
    log "CODER FAST BATCH: ${n} eligible simple item(s) < break-even ${min} — NO coder swap; all items run on 27B."
    return 0
  fi
  log "CODER FAST BATCH: ${n} eligible simple item(s) >= break-even ${min} — opening coder window."
  if ! coder_window_open; then
    log "CODER FAST BATCH: window open FAILED — restoring 27B, all items fall back to 27B."
    coder_window_close
    CODER_DONE=""
    return 0
  fi
  for i in $idxs; do coder_process_index "$i"; done
  coder_window_close
  log "CODER FAST BATCH: done (${n} item(s)); handing remaining items to 27B."
}


# OVN_SOURCE_ONLY: TEST SEAM - `source`ing this file with it set defines every function (record_outcome, run_repo_verification,
# run_aider_fix_task, ...) and returns before the main task loop, so unit tests can call them directly. Unset in production.
if [ -n "${OVN_SOURCE_ONLY:-}" ] && (return 0 2>/dev/null); then return 0; fi

if [ "${OVN_CODER_FAST:-0}" = "1" ]; then coder_fast_prepass; fi

REMAINING_SKIPPED=0
for i in $(seq 0 $((TASK_COUNT - 1))); do
  if [ -f "$PAUSE_FLAG" ]; then
    REMAINING_NOW=$((TASK_COUNT - i))
    log "Queue paused mid-run (${PAUSE_FLAG} exists) — stopping before task $((i + 1))/${TASK_COUNT}. ${REMAINING_NOW} task(s) skipped."
    for j in $(seq "$i" $((TASK_COUNT - 1))); do
      SKIPPED_ID="$(jq -r ".[$j].id" "$TASKS_FILE")"
      echo "| ${SKIPPED_ID} | - | skipped(paused) | - | - |" >> "$REPORT_FILE"
    done
    REMAINING_SKIPPED=1
    break
  fi

  ID="$(jq -r ".[$i].id" "$TASKS_FILE")"
  TYPE="$(jq -r ".[$i].type // \"aider_fix\"" "$TASKS_FILE")"
  ENABLED="$(jq -r ".[$i].enabled | if . == null then true else . end" "$TASKS_FILE")"
  TASK_LOG="$LOG_RUN_DIR/${ID}.log"
  : > "$TASK_LOG.headbefore" 2>/dev/null; : > "$TASK_LOG.stagefr" 2>/dev/null   # P4: per-cycle sidecars start empty

  if [ "$ENABLED" != "true" ]; then
    log "Task ${ID} (type=${TYPE}) is disabled — skipping"
    echo "| ${ID} | ${TYPE} | disabled | - | - |" >> "$REPORT_FILE"
    continue
  fi
  # 2026-09-30: a task already processed in the coder fast-batch window must not run a second time on the 27B (CODER_DONE was only
  # consulted inside coder_process_index, never here, so every coder-window task produced two report rows / two runs)
  if [ "${OVN_CODER_FAST:-0}" = "1" ]; then case " ${CODER_DONE:-} " in *" ${ID} "*) continue;; esac; fi

  log "=== Task ${ID} (type=${TYPE}) ==="
  _TASK_START_TS="$(date +%s)"

  if [ "$TYPE" = "train_job" ]; then
    PROJECT="$(jq -r ".[$i].project" "$TASKS_FILE")"
    TASK_NAME="$(jq -r ".[$i].task" "$TASKS_FILE")"
    ENGINE="$(jq -r ".[$i].engine // \"unsloth\"" "$TASKS_FILE")"
    VERSION="$(jq -r ".[$i].version // \"overnight-${RUN_KEY}-${ID}\"" "$TASKS_FILE")"
    STATUS="$(run_train_job_task "$ID" "$PROJECT" "$TASK_NAME" "$ENGINE" "$VERSION" "$TASK_LOG")"
    VERSION_OR_BRANCH="$VERSION"
  else
    REPO="$(jq -r ".[$i].repo" "$TASKS_FILE")"

    # Human-hold check (2026-08-25 Tier-2 hardening): skip a repo a human is
    # actively editing, so live manual fixes don't race the working-tree reset.
    # Safer than `disable` — doesn't touch the failure counter. Auto-expires.
    REPO_BASENAME="$(basename "$REPO")"
    HOLD_FILE="$STATE_DIR/HOLD_${REPO_BASENAME}"
    if [ -f "$HOLD_FILE" ]; then
      if [ -n "$(find "$HOLD_FILE" -mmin +$((HOLD_MAX_HOURS * 60)) 2>/dev/null)" ]; then
        log "Hold on ${REPO_BASENAME} is older than ${HOLD_MAX_HOURS}h — auto-expiring and proceeding."
        rm -f "$HOLD_FILE"
        emit_alert warn "$ID" "auto-expired a stale ${HOLD_MAX_HOURS}h+ hold on ${REPO_BASENAME}"
      else
        log "Task ${ID} skipped — repo ${REPO_BASENAME} is on hold (queue.sh release ${REPO_BASENAME} to clear)."
        echo "| ${ID} | ${TYPE} | held(${REPO_BASENAME}) | - | - |" >> "$REPORT_FILE"
        continue
      fi
    fi

    PROMPT="$(jq -r ".[$i].prompt" "$TASKS_FILE")"
    PERSISTENT="$(jq -r ".[$i].persistent_branch // false" "$TASKS_FILE")"
    MAP_TOKENS="$(jq -r ".[$i].map_tokens // \"\"" "$TASKS_FILE")"
    SKIP_AGENTS_MD="$(jq -r ".[$i].skip_agents_md // false" "$TASKS_FILE")"
    MAX_FILES="$(jq -r ".[$i].max_files // 2" "$TASKS_FILE")"
    PROTECTED_FILES="$(jq -r ".[$i].protected_files // [] | join(\",\")" "$TASKS_FILE")"
    # Per-task implement timeout (2026-08-25). Default 600s; set "timeout_secs"
    # in a task for a legitimately larger piece of work so it isn't killed
    # mid-generation and falsely counted toward the safety valve.
    TIMEOUT_SECS="$(jq -r ".[$i].timeout_secs // 600" "$TASKS_FILE")"
    if [ "$PERSISTENT" = "true" ]; then
      BRANCH="overnight/feature"
    else
      BRANCH="overnight/${RUN_KEY}/${ID}"
    fi
    STATUS="$(run_aider_fix_task "$ID" "$REPO" "$PROMPT" "$BRANCH" "$PERSISTENT" "$TASK_LOG" "$MAP_TOKENS" "$SKIP_AGENTS_MD" "$MAX_FILES" "$PROTECTED_FILES" "$TIMEOUT_SECS")"
    # Best-of-N pilot (2026-09-04, gated OVN_BESTOF_N>1): a HARD item that did not land gets
    # re-solved from a fresh baseline up to N times; the test gate keeps the first that lands.
    _bestn="${OVN_BESTOF_N:-1}"; _btry=1; _bn_stop=""
    if [ "$_bestn" -gt 1 ] && grep -qiE '\[T[345]\]|refactor|multi-file|multiple files' "$TASK_LOG" 2>/dev/null; then
      # 2026-10-02: schema/migration/model items get a larger N (OVN_BESTOF_N_SCHEMA, default N+2; ovn_schema_budget in lib_item_select.sh): measured
      # gitlark oauth item converged 195F+292E -> 14F -> 1F across attempts then died at 3/3 one failing test short. Other items: N unchanged.
      if command -v ovn_schema_budget >/dev/null 2>&1; then
        _bon_top="$(ovn_resolve_top_item "${REPO:-.}" "$TASK_LOG" 2>/dev/null)"
        _bestn="$(ovn_schema_budget bestn "$_bestn" "${_bon_top#*:} ${PROMPT:-}")"
      fi
      # 2026-10-02 (harness Y1): a DETERMINISTIC failure repeated is not luck. iptv 'add last_event_ms column' spent 5 inner attempts in one row
      # (fork, drift, drift, drift, fork) under the schema budget. (a) After a migration-drift/fork failure the budget is capped at 2
      # (OVN_BESTOF_N_DRIFT_CAP); (b) REPEAT BREAKER: the same non-empty failing test-id set on OVN_REPEAT_BREAKER_N (default 2) consecutive attempts
      # of the same item stops the retries and leaves a marker in the log that ovn_item_guard.sh turns into a needs-human park.
      _bn_prevkey=""; _bn_streak=1; _bn_eff="$_bestn"
      # 2026-10-02 (bugs-first): a manual-test bug gets at most OVN_BUG_ATTEMPT_CAP (default 2) tries in total - best-of-N may not stretch it to N, and
      # the guard counts every try (OVN_GUARD_ATTEMPTS below). The schema N+2 above never applies to a bug (ovn_is_schema_item excludes it).
      [ -n "${_bon_top:-}" ] || _bon_top="$(ovn_resolve_top_item "${REPO:-.}" "$TASK_LOG" 2>/dev/null)"
      if ovn_is_manual_bug_text "${_bon_top#*:}"; then
        _bugcap="${OVN_BUG_ATTEMPT_CAP:-2}"; case "$_bugcap" in ''|*[!0-9]*|0) _bugcap=2;; esac
        [ "$_bestn" -gt "$_bugcap" ] && _bestn="$_bugcap"
      fi
      # scout-unworkable (2026-10-02): the guard refused the plan deterministically - retrying from a fresh baseline just repeats it
      while [ "$_btry" -lt "$_bestn" ] && ! echo "$STATUS" | grep -qF 'bug-handled' && echo "$STATUS" | grep -qiE 'revert|no-op|noop|error' && ! echo "$STATUS" | grep -qiE 'oversized|blocked|needs-decision|exhausted|skip|scout-unworkable'; do   # bug-handled (2026-10-02): the staged runner already counted/escalated the bug; a retry would re-run it and double-count
        if command -v ovn_attempt_signature >/dev/null 2>&1; then
          _bn_sig="$(ovn_attempt_signature "$STATUS" "$TASK_LOG")"
          _bn_eff="$(ovn_bestn_after_failure "$_bestn" "$_bn_sig")"
          _bn_h=""
          if command -v ovn_item_hash >/dev/null 2>&1; then
            _bn_top="$(ovn_resolve_top_item "${REPO:-.}" "$TASK_LOG" 2>/dev/null)"; _bn_h="$(ovn_item_hash "${_bn_top#*:}")"
          fi
          # 2026-10-11 (gutparity X3): every failing test id of the attempt that just reverted was ALREADY red at the repo baseline (and the NO-NEW-RED subtraction could not decide):
          # nothing the model did, a fresh attempt fails identically - stop instead of burning attempts 2..N. OVN_BESTN_BASELINE_STOP=off disables.
          if command -v ovn_bestn_baseline_stop >/dev/null 2>&1 && ovn_bestn_baseline_stop "$TASK_LOG" "${REPO:-.}" "${STATE_DIR:-$SCRIPT_DIR/state}" "$STATUS"; then
            _bn_stop="baseline-red"
            log "best-of-N: item ${ID} stopped after attempt ${_btry}: every failing test was already red at the repo baseline (not caused by this item)"
            echo "--- best-of-N stop: every failing test id was already red at the repo baseline ($(ovn_failing_ids "$TASK_LOG" | head -3 | tr '\n' ' ')) - not retrying ---" >> "$TASK_LOG"
            break
          fi
          _bn_key="$(ovn_repeat_key "$_bn_h" "$TASK_LOG" "${REPO:-.}" "${STATE_DIR:-$SCRIPT_DIR/state}")"
          _bn_streak="$(ovn_repeat_streak "$_bn_prevkey" "$_bn_key" "$_bn_streak")"; _bn_prevkey="$_bn_key"
          if [ -n "$_bn_key" ] && [ "$_bn_streak" -ge "${OVN_REPEAT_BREAKER_N:-2}" ]; then
            _bn_stop="repeat-breaker"
            log "best-of-N: item ${ID} stopped after attempt ${_btry}: the same failing test set repeated ${_bn_streak}x (deterministic, not luck)"
            echo "--- repeat-breaker: same failing tests on ${_bn_streak} consecutive attempts of the same item: $(ovn_failing_ids "$TASK_LOG" | ovn_hto 60 repeat_ids python3 "$SCRIPT_DIR/scripts/ovn_repeat_ids.py" filter "$(basename "${REPO:-.}")" "${STATE_DIR:-$SCRIPT_DIR/state}" "$_bn_h" 2>/dev/null | head -5 | tr '\n' ' ')---" >> "$TASK_LOG"
            break
          fi
          if [ "$_btry" -ge "$_bn_eff" ]; then
            _bn_stop="drift-cap"
            log "best-of-N: item ${ID} stopped after attempt ${_btry}/${_bn_eff}: migration-chain failure is deterministic (budget ${_bestn} capped)"
            break
          fi
        fi
        _btry=$((_btry+1))
        log "best-of-N: item ${ID} attempt ${_btry}/${_bn_eff} (prev: ${STATUS})"
        STATUS="$(run_aider_fix_task "$ID" "$REPO" "$PROMPT" "$BRANCH" "$PERSISTENT" "$TASK_LOG" "$MAP_TOKENS" "$SKIP_AGENTS_MD" "$MAX_FILES" "$PROTECTED_FILES" "$TIMEOUT_SECS")"
      done
    fi
    VERSION_OR_BRANCH="$BRANCH"
  fi

  _TASK_DURATION_S=$(( $(date +%s) - ${_TASK_START_TS:-$(date +%s)} ))
  log "Task ${ID}: ${STATUS} (${_TASK_DURATION_S}s)"
  echo "| ${ID} | ${TYPE} | ${STATUS} | ${VERSION_OR_BRANCH} | ${TASK_LOG} | ${_TASK_DURATION_S}s |" >> "$REPORT_FILE"
  # 2026-10-18 (D4): head_before = the base sha the implement step logged (first attempt), head_after = the repo HEAD now; record_outcome derives commits=[...] from the pair.
  _oa_hb="$(ovn_hb_read "${TASK_LOG:-}")"
  _oa_ha=""; [ "$TYPE" != "train_job" ] && [ -n "${REPO:-}" ] && _oa_ha="$(ovn_oa_head "$REPO" 2>/dev/null)"
  ovn_phase post-gates start
  record_outcome "$ID" "${REPO_BASENAME:-}" "$STATUS" "${PROMPT:-}" "$TYPE" "${_btry:-1}" "${TASK_LOG:-}" "${_TASK_DURATION_S:-0}" "${REPO:-}" "${_bn_stop:-}" "$_oa_hb" "$_oa_ha"
  # reconcile held commits that reached origin since (additive landed-late rows), throttled + backgrounded; OVN_OUTCOME_RECONCILE=off disables
  if [ "${OVN_OUTCOME_RECONCILE:-on}" != off ] && [ -f "$SCRIPT_DIR/scripts/ovn_outcome_acct.py" ] && [ "$TYPE" != "train_job" ]; then
    _oa_stamp="$STATE_DIR/outcome_reconcile.stamp"
    if [ -z "$(find "$_oa_stamp" -mmin -"${OVN_OUTCOME_RECONCILE_MIN:-10}" 2>/dev/null)" ]; then
      : > "$_oa_stamp" 2>/dev/null
      ( timeout 60 python3 "$SCRIPT_DIR/scripts/ovn_outcome_acct.py" reconcile --state-dir "$STATE_DIR" --repos-dir "$SCRIPT_DIR/repos" >> "$LOG_DIR/outcome_reconcile.log" 2>&1 200>&- < /dev/null & ) 2>/dev/null   # 200>&-: never inherit run.lock (flock belongs to the open file description; a child would keep the lock held after the runner releases it)
    fi
  fi
  # 2026-10-09 (harness-credit-integrity item 11a/c): count the lanes this pass worked and how many of them were idle; on a repo's FIRST exhausted pass kick the work
  # supply in the background (state/exhausted_since_<repo>); any other status clears that marker so the next exhaustion kicks again.
  if [ "$TYPE" != "train_job" ]; then
    _ovn_lanes_seen=$(( ${_ovn_lanes_seen:-0} + 1 ))
    case "$STATUS" in
      skip*exhausted*)
        _ovn_lanes_idle=$(( ${_ovn_lanes_idle:-0} + 1 ))
        # 2026-10-13 (n3-qwen-research): the exploratory researcher (scripts/ovn_qwen_explore.py) is kicked here too, on EVERY exhausted pass but behind cheap gates (cooldown stamp, locks, fuel
        # check) so an idle lane forks nothing most passes; background, never blocks the pass (lib_fixup.sh ovn_qwen_explore_kick).
        declare -F ovn_qwen_explore_kick >/dev/null 2>&1 && ovn_qwen_explore_kick "${REPO_BASENAME:-}" "$STATE_DIR" "$SCRIPT_DIR" exhausted || true
        declare -F ovn_exhausted_supply_kick >/dev/null 2>&1 && ovn_exhausted_supply_kick "${REPO_BASENAME:-}" "$STATE_DIR" "$SCRIPT_DIR" ;;
      *) declare -F ovn_exhausted_clear >/dev/null 2>&1 && ovn_exhausted_clear "${REPO_BASENAME:-}" "$STATE_DIR" ;;
    esac
  fi
  # Per-item fail cap runs FIRST (2026-08-30): if ONE bad item hits the cap it
  # parks itself AND resets the task-valve counter, so a single broken item can't
  # auto-disable the whole repo (the double-jeopardy that kept disabling shrike).
  # check_and_record_failure runs AFTER and sees the reset counter -> only a repo
  # where MANY DIFFERENT items fail still trips the valve.
  # 2026-10-02 (bugs-first): OVN_GUARD_ATTEMPTS = how many tries this cycle used (best-of-N), so a manual bug's 2-attempt cap counts tries, not just cycles.
  [ "$TYPE" != "train_job" ] && [ -x "$SCRIPT_DIR/scripts/ovn_item_guard.sh" ] && \
    OVN_GUARD_ATTEMPTS="${_btry:-1}" "$SCRIPT_DIR/scripts/ovn_item_guard.sh" "$REPO" "$STATUS" "$STATE_DIR" "$ID" "${TASK_LOG:-}" 2>/dev/null || true
  check_and_record_failure "$ID" "$STATUS"
  [ "$TYPE" != "train_job" ] && [ -x "$SCRIPT_DIR/scripts/ovn_cycle_triage.sh" ] && \
    "$SCRIPT_DIR/scripts/ovn_cycle_triage.sh" "$REPO" "$STATUS" "$TASK_LOG" "$STATE_DIR" "$ID" 2>/dev/null || true
  track_progress_signal "$ID" "$STATUS"
  ovn_phase post-gates end
done

# End-of-cycle auto-planning + refill (race-free — run.lock is still held here). ovn_planner
# decomposes the next [ready] roadmap feature into backlog items when a backlog runs low;
# queue_refill then pulls backlog -> the live queue. This is where the fleet self-sustains from
# roadmap/<repo>.md — done HERE (not a separate cron) because a full cycle holds the lock ~16min,
# which was starving fleet_autofix's refill. 2026-09-07.
# timeout-GUARDED so a slow/hung 27B call can NEVER wedge the whole fleet (2026-09-07: an old prework
# process infinite-looped here for 2.5h holding run.lock -> zero cycles. never again).
[ -f "$SCRIPT_DIR/ovn_planner.sh" ] && timeout 240 bash "$SCRIPT_DIR/ovn_planner.sh" >> "$SCRIPT_DIR/logs/ovn_planner.log" 2>&1 || true
[ -f "$SCRIPT_DIR/queue_refill.sh" ] && MIN_DOABLE=15 timeout 180 bash "$SCRIPT_DIR/queue_refill.sh" >> "$SCRIPT_DIR/logs/queue_refill.log" 2>&1 || true
# NOTE: prework (the 27B briefing Claude-bound tasks) is DELIBERATELY NOT here anymore — it competes
# with the fleet for the GPU and, when it hung, wedged the whole loop. It now runs as its own
# timeout-guarded cron (ovn_prework cron) OUT of the fleet's critical path.

if [ "$REMAINING_SKIPPED" -eq 1 ]; then
  log "Run ${RUN_KEY} stopped early due to pause. Report: ${REPORT_FILE}"
else
  log "Run ${RUN_KEY} complete. Report: ${REPORT_FILE}"
fi

[ -x "$SCRIPT_DIR/cycle_notify.sh" ] && ovn_hto 60 cycle_notify "$SCRIPT_DIR/cycle_notify.sh" "$REPORT_FILE" 2>/dev/null || true

# IDLE WAIT (2026-10-09, harness-credit-integrity item 11a): when EVERY lane this pass was skip(exhausted) there is nothing to do; exiting at once makes systemd restart the
# unit immediately (restart spam). Release run.lock first (other lock users must not wait out the idle time; the supply child never inherits it), then wait up to
# OVN_IDLE_SLEEP_S (default 60) in 5 s steps, waking early on state/supply_kick, and exit as before - the unit restarts exactly as it always did.
if [ "${_ovn_lanes_seen:-0}" -gt 0 ] && [ "${_ovn_lanes_idle:-0}" -eq "${_ovn_lanes_seen:-0}" ] && [ "${OVN_IDLE_SLEEP_S:-60}" != 0 ] && declare -F ovn_idle_wait >/dev/null 2>&1; then
  exec 200>&-   # NOT '2>/dev/null' here: on a bare exec the redirection would stay on the shell's stderr for the rest of the run (journald loses everything after)
  # 2026-10-13 (night review platform P9): the wait grows 60 -> 300 s once every lane has been idle for over an hour (ovn_idle_wait_seconds in lib_fixup.sh; OVN_IDLE_GROW=off = flat)
  _ovn_idle_s="${OVN_IDLE_SLEEP_S:-60}"; declare -F ovn_idle_wait_seconds >/dev/null 2>&1 && _ovn_idle_s="$(ovn_idle_wait_seconds "$STATE_DIR")"
  log "all ${_ovn_lanes_seen} lane(s) idle (skip(exhausted)) - waiting up to ${_ovn_idle_s}s (wakes early on state/supply_kick) before exiting"
  _ovn_idle_res="$(ovn_idle_wait "$STATE_DIR" "$_ovn_idle_s")"
  log "idle wait over (${_ovn_idle_res})"
elif [ "${_ovn_lanes_seen:-0}" -gt 0 ] && declare -F ovn_idle_clear >/dev/null 2>&1; then
  ovn_idle_clear "$STATE_DIR"   # a pass with work ends the all-idle streak: the next idle pass starts at the base wait again
fi
# 2026-10-13 (n3-qwen-research): the unit is KillMode=control-group and this script exits after every pass, so an explorer still running in the background would be killed with it.
# Let it finish first (bounded, OVN_QE_WAIT_S default 600; returns at once when none runs). run.lock is already released on the idle path; on the busy path the pass is over anyway.
if declare -F ovn_qwen_explore_wait >/dev/null 2>&1; then
    exec 200>&-   # nothing after this point needs run.lock: never hold it while waiting (same bare-exec form as the idle block above, no stderr redirect)
    ovn_qwen_explore_wait "$STATE_DIR" "" "${_ovn_lanes_seen:-0}" "${_ovn_lanes_idle:-0}" || true   # busy lanes (idle < seen): a short wait (OVN_QE_WAIT_BUSY_S 90), all idle: the long one (OVN_QE_WAIT_S 600)
fi

# --- daily branch hygiene: REMOVED 2026-09-20 ---
# The per-cycle "branch_hygiene.sh --from-config" call here was dead code: it reads
# recurring_tasks.json for persistent_branch repos, but that file never existed on
# this box, so every invocation logged "no repos to process" and exited (94x over the
# prior 3 days, confirmed via journalctl). Real branch hygiene already runs via the
# separate, working cron jobs (hourly + every-3h, --repos-dir with explicit repo
# paths, see crontab -l) which actively merge overnight/feature and claude/feature
# into develop. Removed rather than fixed the config, since the working cron path
# already covers every fleet repo.
