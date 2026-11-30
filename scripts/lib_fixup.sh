#!/usr/bin/env bash
# lib_fixup.sh - cause-aware direction for the Tier-2 fix-up (2026-10-01, feedback-loops analysis).
# The old prompt always said "prefer fixing the TEST's expectation, do not change the source unless clearly the bug". That is right for a test the
# model JUST ADDED, and exactly backwards for a test that PASSED before the change: there the model's own source edit broke existing behaviour
# (230 NO-NEW-RED 'source broke a previously-green test' cases in 14 days; the fix-up rescued 3).
#   ovn_fixup_kind <failure-summary> <newline-separated list of test files ADDED by the red commit> [<before_sha> <failing ids>]
#     -> prints "own-test"  when the failure names one of the added test files (the model's new test is wrong or mis-mocked)
#     -> prints "source-broke-green" otherwise (no new tests, or the failing test is an older one)
#   2026-10-09 (harness-credit-integrity item 3): with the optional <before_sha> + failing test ids the decision is made PER ID, not from added-file
#   basenames. `git diff --diff-filter=A` is blank whenever a placeholder stub was committed first ("Placeholder - the implement step fills this in."),
#   because the model's commit then MODIFIES the stub: its brand-new failing test was classed source-broke-green and the fix-up was told to restore the
#   old behaviour (the item was undone). A failing id is OWN when at BEFORE_SHA (a) its file is absent, or (b) the file does not define the test
#   function/name, or (c) the file is only the harness placeholder stub. OVN_OWN_TEST_IDS=off keeps the old basename rule.
#   A third answer is UNKNOWN: the id's file is absent at BEFORE_SHA AND cannot be found at the after-commit either (a path relative to some subproject dir,
#   or a test deleted again), or a subproject-relative id matches SEVERAL tracked paths. Claiming "own" there would flip the fix-up direction for tests that
#   already passed (the original bug in reverse) and skip the NEEDS-DECISION park, so UNKNOWN ids fall back to the old added-file-basename rule.
type ovn_hto >/dev/null 2>&1 || . "$(dirname "${BASH_SOURCE[0]}")/lib_helper_timeout.sh" 2>/dev/null || { ovn_hto(){ shift 2; "$@"; }; ovn_hto_open(){ shift 2; "$@"; }; }   # helper wall-clock cap (hotfix-scout-hang)
OVN_FIXUP_PLACEHOLDER_TEXT="Placeholder - the implement step fills this in"
# portable in-place sed (GNU on the box, BSD on the Mac where the tests run): GNU sed accepts `-i` alone, BSD sed needs `-i ''`
_ovn_sed_i() { if sed --version >/dev/null 2>&1; then sed -i "$@"; else sed -i '' "$@"; fi; }
_OVN_LF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"   # this library's directory (scripts/): locates ovn_doc_postcheck.py and the ovn dir above it


# _ovn_fx_split_id <id> -> sets _FX_FILE (path as written in the id) and _FX_NAME (test function/name, may be empty for a file-level id)
#   pytest  tests/test_x.py::TestC::test_name[param]   vitest/jest  src/a.spec.ts > describe > test name
_ovn_fx_split_id() {
  local id="${1:-}" rest
  _FX_FILE=""; _FX_NAME=""
  case "$id" in
    *::*) _FX_FILE="${id%%::*}"; rest="${id#*::}"; _FX_NAME="${rest##*::}"; _FX_NAME="${_FX_NAME%%\[*}" ;;
    *" > "*) _FX_FILE="${id%% > *}"; rest="${id#* > }"; _FX_NAME="${rest##* > }" ;;
    *) _FX_FILE="$id" ;;
  esac
  _FX_FILE="${_FX_FILE#./}"
}

# _ovn_fx_resolve_at <sha> <path>: prints the path as tracked at <sha> (exact, else the unique '*/<path>' suffix match, e.g. an id relative to a subproject
# directory); prints nothing when the file does not exist there and the sentinel AMBIGUOUS when several tracked paths match the suffix. Pure bash membership
# (no pipe into grep -q: pipefail/SIGPIPE flaky for big trees).
_ovn_fx_resolve_at() {
  local sha="$1" path="$2" tree cand hit="" n=0
  [ -n "$path" ] || return 0
  if git cat-file -e "${sha}:${path}" 2>/dev/null; then printf '%s\n' "$path"; return 0; fi
  tree="$(git ls-tree -r --name-only "$sha" 2>/dev/null)"
  while IFS= read -r cand; do
    case "$cand" in */"$path") hit="$cand"; n=$((n + 1)) ;; esac
  done <<< "$tree"
  if [ "$n" = 1 ]; then printf '%s\n' "$hit"; elif [ "$n" -gt 1 ]; then printf 'AMBIGUOUS\n'; fi
  return 0
}

# ovn_test_id_is_own <before_sha> <id> [<after_ref>=HEAD]: rc 0 when the failing test id is the change's OWN (see the rules above), rc 1 when it already
# existed at <before_sha>, rc 2 when it cannot be decided (UNKNOWN: file absent at BEFORE and not at <after_ref> either, or an ambiguous path suffix).
ovn_test_id_is_own() {
  local sha="$1" id="${2:-}" after="${3:-HEAD}" f tmp own=1
  _ovn_fx_split_id "$id"
  [ -n "$_FX_FILE" ] || return 1
  case "$_FX_FILE" in *.*) ;; *) return 1 ;; esac            # not a file-shaped id (no extension): cannot judge, never claim "own"
  f="$(_ovn_fx_resolve_at "$sha" "$_FX_FILE")"
  [ "$f" = AMBIGUOUS ] && return 2                           # several tracked paths share the suffix: cannot tell which one the id meant
  if [ -z "$f" ]; then                                       # (a) file absent at BEFORE: own only when the change really has it (added/created); else unknown
    f="$(_ovn_fx_resolve_at "$after" "$_FX_FILE")"
    [ -n "$f" ] && [ "$f" != AMBIGUOUS ] && return 0
    return 2
  fi
  tmp="$(mktemp 2>/dev/null)" || return 1
  git show "${sha}:${f}" > "$tmp" 2>/dev/null
  if grep -qF -- "$OVN_FIXUP_PLACEHOLDER_TEXT" "$tmp"; then own=0   # (c) the file was only the placeholder stub
  elif [ -n "$_FX_NAME" ]; then
    case "$_FX_NAME" in
      *[!A-Za-z0-9_]*) grep -qF -- "$_FX_NAME" "$tmp" || own=0 ;;   # JS-style test title: fixed-string substring
      *) grep -qwF -- "$_FX_NAME" "$tmp" || own=0 ;;                 # (b) python/gd identifier: whole word, so test_foo is not 'present' because test_foo_bar is
    esac
  fi
  rm -f "$tmp"
  return "$own"
}

# ovn_fixup_own_test_ids <before_sha> <newline-separated ids> [<after_ref>]: prints the ids that are OWN, one per line (empty when none).
ovn_fixup_own_test_ids() {
  local sha="$1" ids="${2:-}" after="${3:-HEAD}" id
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    ovn_test_id_is_own "$sha" "$id" "$after"
    [ $? = 0 ] && printf '%s\n' "$id"
  done <<< "$ids"
  return 0
}

# ovn_fixup_unknown_test_ids <before_sha> <ids> [<after_ref>]: prints the ids ovn_test_id_is_own cannot decide (rc 2), one per line.
ovn_fixup_unknown_test_ids() {
  local sha="$1" ids="${2:-}" after="${3:-HEAD}" id
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    ovn_test_id_is_own "$sha" "$id" "$after"
    [ $? = 2 ] && printf '%s\n' "$id"
  done <<< "$ids"
  return 0
}

# _ovn_fx_added_basename_hit <before_sha> <after_ref> <ids>: the OLD rule - rc 0 when an id's file basename equals the basename of a file ADDED between the two.
_ovn_fx_added_basename_hit() {
  local before="$1" after="$2" ids="${3:-}" added id b
  added="$(git diff --name-only --diff-filter=A "$before" "$after" -- . 2>/dev/null)"
  [ -n "$added" ] || return 1
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    _ovn_fx_split_id "$id"; b="${_FX_FILE##*/}"
    [ -n "$b" ] || continue
    case $'\n'"$added"$'\n' in *"/$b"$'\n'*|*$'\n'"$b"$'\n'*) return 0 ;; esac
  done <<< "$ids"
  return 1
}

# ovn_item_leading_path <item line>: the item's own leading path token ("- [ ] [T2] tests/test_x.py - Add ..." -> tests/test_x.py), backticks and :line stripped.
ovn_item_leading_path() {
  local b="${1:-}"
  b="${b#- \[ \] }"; b="${b#- \[x\] }"; b="${b#- \[X\] }"
  while :; do
    case "$b" in
      "["*"]"*) b="${b#*]}"; b="${b# }" ;;
      "("*")"*) b="${b#*)}"; b="${b# }" ;;
      *) break ;;
    esac
  done
  b="${b%% *}"; b="${b//\`/}"; b="${b%%:*}"
  printf '%s\n' "$b"
}

# ovn_fixup_ids_hit_target <item line> <ids>: rc 0 when the failing test file of ANY id is the item's own target file (path equal, or one is a path-suffix of the other).
ovn_fixup_ids_hit_target() {
  local tgt id
  tgt="$(ovn_item_leading_path "${1:-}")"
  [ -n "$tgt" ] || return 1
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    _ovn_fx_split_id "$id"
    [ -n "$_FX_FILE" ] || continue
    case "$_FX_FILE" in "$tgt"|*/"$tgt") return 0 ;; esac
    case "$tgt" in "$_FX_FILE"|*/"$_FX_FILE") return 0 ;; esac
  done <<< "${2:-}"
  return 1
}

# ovn_fixup_ids_old_only <before_sha> <ids> [item line] [after_ref=HEAD]: rc 0 when there ARE ids, NONE of them is own and (when an item line is given) NONE of
# their files is the item's own target - i.e. the failing tests are pre-existing ones the change broke. UNKNOWN ids (see above) are judged by the old rule: own
# only when a file with that basename was ADDED between <before_sha> and <after_ref>. This is the NEEDS-DECISION guard's precondition (OVN_OWN_TEST_IDS=off: the
# caller falls back to the old added-file-basename test).
ovn_fixup_ids_old_only() {
  local sha="$1" ids="${2:-}" item="${3:-}" after="${4:-HEAD}" unk
  [ -n "$ids" ] || return 1
  [ -z "$(ovn_fixup_own_test_ids "$sha" "$ids" "$after")" ] || return 1
  unk="$(ovn_fixup_unknown_test_ids "$sha" "$ids" "$after")"
  if [ -n "$unk" ] && _ovn_fx_added_basename_hit "$sha" "$after" "$unk"; then return 1; fi
  if [ -n "$item" ] && ovn_fixup_ids_hit_target "$item" "$ids"; then return 1; fi
  return 0
}

ovn_fixup_kind() {
  local summary="${1:-}" newtests="${2:-}" before="${3:-}" ids="${4:-}" nt base unk
  if [ -n "$before" ] && [ -n "$ids" ] && [ "${OVN_OWN_TEST_IDS:-on}" != off ]; then
    if [ -n "$(ovn_fixup_own_test_ids "$before" "$ids")" ]; then echo "own-test"; return 0; fi
    unk="$(ovn_fixup_unknown_test_ids "$before" "$ids")"
    [ -z "$unk" ] && { echo "source-broke-green"; return 0; }
    # UNKNOWN ids (file unresolvable / ambiguous): fall through to the old added-file rule below instead of claiming own OR old
  fi
  while IFS= read -r nt; do
    [ -n "$nt" ] || continue
    base="$(basename "$nt")"
    case "$summary" in *"$base"*) echo "own-test"; return 0;; esac
  done <<< "$newtests"
  echo "source-broke-green"
}
# ovn_fixup_direction <kind> -> the sentence appended to the fix-up prompt
ovn_fixup_direction() {
  case "${1:-}" in
    own-test) echo "The failing test is NEW: the committed change added it (or filled in its placeholder stub): prefer fixing the TEST's expectation/mocks to match the real behaviour of the source shown, or the NEW code when that is clearly the bug. Never restore old behaviour and never delete or empty the new test or undo the committed change: it is the task." ;;
    *) echo "This failing test PASSED before the committed change, so that change broke existing behaviour. Fix the SOURCE change so the existing test passes again (restore the old behaviour). Only edit that existing test if the item text explicitly says this behaviour must change." ;;
  esac
}

# ovn_is_delete_intent <text>: 0 when the item text's LEADING instruction is a whole-FILE delete (ovn_delete_executor.py intent), 1 otherwise.
# 2026-10-09 (harness-credit-integrity item 2): replaces the runner's inline "delete/remove ... file(s)" regex, which also matched "Remove the unused
# import(s) in this file: ..." and told the model to write a DELETE: trailer instead of editing the file. OVN_DELETE_INTENT=legacy restores the old regex.
ovn_is_delete_intent() {
  local text="${1:-}" _py
  _py="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/ovn_delete_executor.py"
  # OVN_DELETE_INTENT=legacy, or ovn_delete_executor.py not deployed next to this lib: the old regex (same fallback run_overnight.sh uses when THIS lib is missing,
  # so a half-deployed tree never silently stops injecting the DELETE-trailer hint for a real delete item)
  if [ "${OVN_DELETE_INTENT:-new}" = legacy ] || [ ! -f "$_py" ]; then
    grep -qiE '\b(delete|deletes|deleting|deleted|remove|removes|removing|removed)\b.{0,60}\bfiles?\b|\bfiles?\b.{0,60}\b(delete|deletes|deleting|deleted|remove|removes|removing|removed)\b' <<< "$text"
    return $?
  fi
  ovn_hto 30 delete_intent python3 "$_py" intent "$text" >/dev/null 2>&1
}

# ovn_delete_sidecars <repo_dir> <path>...  (2026-10-12, package uidcredit): after <path> was deleted, remove the Godot sidecars it left behind (`<path>.uid`, `<path>.import`:
# tracked, staged or only on disk) with `git rm` + rm, and print each removed path. A deleted `X.gd` whose `X.gd.uid` stays is an orphan that trips
# tests/test_uid_hygiene.gd::test_no_orphaned_uid_files (xlite 2026-10-12: delete-aoe-is-destructible-type reverted 2x, parked NEEDS-DECISION). Never touches a path whose base
# file still exists. OVN_DELETE_SIDECARS=off: prints nothing, removes nothing. Always rc 0 (best effort; the caller's own verification is the safety net).
ovn_delete_sidecars() {
  local repo="${1:-.}" py c
  shift || true
  [ "${OVN_DELETE_SIDECARS:-on}" = off ] && return 0
  [ "$#" -gt 0 ] || return 0
  py="$_OVN_LF_DIR/ovn_delete_executor.py"; [ -f "$py" ] || return 0
  while IFS= read -r c; do
    [ -n "$c" ] || continue
    git -C "$repo" --literal-pathspecs rm -q -f --ignore-unmatch -- "$c" >/dev/null 2>&1
    rm -f -- "$repo/$c"
    printf '%s\n' "$c"
  done < <(timeout 30 python3 "$py" orphans "$repo" "$@" 2>/dev/null)
  return 0
}

# ovn_uid_orphan_fixup <before_sha> <after_sha> [task_log]: the deterministic fix-up that runs BEFORE the red-run revert decision (and before the model's Tier-2 fix-up).
# When the cycle's own commits (before..after) deleted a file whose Godot sidecar(s) are still around, git rm the sidecar(s) and commit that as one small commit on top.
# rc 0 = sidecar(s) removed (OVN_UIDFX_REMOVED = the paths; the caller re-verifies), rc 1 = nothing to do. Pure bug-fix gate (a deleted file's sidecar is never wanted):
# OVN_UID_FIXUP=off disables it (and OVN_DELETE_SIDECARS=off disables the underlying removal).
OVN_UIDFX_REMOVED=""
ovn_uid_orphan_fixup() {
  local before="$1" after="$2" tl="${3:-}" f removed="" staged="" p
  local -a deleted=() stagedarr=()
  OVN_UIDFX_REMOVED=""
  [ "${OVN_UID_FIXUP:-on}" = off ] && return 1
  [ "${OVN_DELETE_SIDECARS:-on}" = off ] && return 1
  [ -n "$before" ] && [ -n "$after" ] || return 1
  while IFS= read -r f; do [ -n "$f" ] && deleted+=("$f"); done < <(git diff --no-renames --name-only --diff-filter=D "$before" "$after" -- . 2>/dev/null)   # --no-renames: a moved file leaves its old sidecar behind just the same
  [ "${#deleted[@]}" -gt 0 ] || return 1
  removed="$(ovn_delete_sidecars "$PWD" "${deleted[@]}")"
  [ -n "$removed" ] || return 1
  while IFS= read -r p; do [ -n "$p" ] && stagedarr+=("$p"); done < <(git diff --cached --name-only 2>/dev/null)
  if [ "${#stagedarr[@]}" -gt 0 ]; then
    git commit -q -m "chore: remove orphaned Godot sidecar(s) left behind by this cycle's delete (deterministic fix-up)" -- "${stagedarr[@]}" >/dev/null 2>&1 || {
      _ovn_fxi_log "$tl" "UID-FIXUP: could not commit the sidecar removal (${removed//$'\n'/ }); leaving the tree as it is"; return 1; }
  fi
  OVN_UIDFX_REMOVED="${removed//$'\n'/ }"
  _ovn_fxi_log "$tl" "UID-FIXUP: removed orphaned Godot sidecar(s) of the cycle's own delete: ${OVN_UIDFX_REMOVED}"
  return 0
}

# ovn_fixup_nd_precondition <before_sha> <after_sha> <failing ids>: the NEEDS-DECISION guard's first test - rc 0 when every failing id is a PRE-EXISTING test (none
# was added/filled-in by the change). Id-based (ovn_fixup_ids_old_only); OVN_OWN_TEST_IDS=off restores the old rule (no added-file basename matches a failing file).
ovn_fixup_nd_precondition() {
  local before="$1" after="$2" ids="${3:-}"
  if [ "${OVN_OWN_TEST_IDS:-on}" != off ]; then ovn_fixup_ids_old_only "$before" "$ids" "" "$after"; return $?; fi
  [ -z "$(git diff --name-only --diff-filter=A "$before" "$after" -- . 2>/dev/null | grep -F -f <(printf '%s\n' "$ids" | sed -E 's#::.*##; s#.*/##' | grep .))" ]
}

# =====================================================================================================================================================
# FIX-UP MUST NOT UNDO THE ITEM (2026-10-09, harness-credit-integrity item 5)
# xlite remove/restore ping-pong (12 and 9 landed cycles, 21 pairs) and iptv fix-ups that deleted the model's own tests: the Tier-2 / BUILD-GATE fix-up fixes the
# red by undoing the committed change, the net diff on the item's own file is empty and the cycle still lands as a "pass".
#   (a) NET-ZERO GUARD, ENFORCED by default (OVN_FIXUP_UNDO_GUARD=off disables): the main commit changed the item's target file but BEFORE_SHA..HEAD has no net
#       diff on it => git reset --hard BEFORE_SHA, status no-op(fixup-undid-item). ovn_item_guard.sh bills it to the FAIL cap and keeps the text as lastfail.
#   (b) VERIFY RE-RUN, SHADOW by default (OVN_FIXUP_REVERIFY=shadow|enforce|off): the item's own VERIFY (shadow_check, lib_verify_clause.sh, unchanged) must
#       still pass after the fix-up; FAIL => '[fixup-verify-fail]' in the task log + alerts.log (info); enforce => reset + the same status.
#   (c) TEST-NAME RETENTION, same flag: every test function the main commit ADDED (test files, +lines of git diff -U0) must still exist at HEAD.
#   (d) TEST-ONLY GUARD, SHADOW by default (OVN_TESTONLY_GUARD=shadow|enforce|off): a test item (target under tests/ or cat:test) whose cycle diff touches files
#       outside tests/ and its target => '[prod-touch]' (status + alerts.log); enforce => reset, status reverted(test-item-touched-prod). Motivating incident: a
#       notifications 429 test item rewrote app/core/rate_limiting.py and reached prod.
# Every function is fail-safe: a missing lib or an unresolvable item means "no opinion" (gate returns 0 = keep).
# =====================================================================================================================================================

# _ovn_fx_is_testpath <path>: 0 for a test file/dir path (tests/, __tests__/, test_*.py, *_test.py|gd, *.test.*, *.spec.*, test_*.gd)
_ovn_fx_is_testpath() {
  case "${1:-}" in
    tests/*|test/*|*/tests/*|*/test/*|__tests__/*|*/__tests__/*|test_*|*/test_*|*_test.py|*_test.gd|*.test.*|*.spec.*) return 0 ;;
  esac
  return 1
}

# lib_safe_tmp.sh (fail-closed mktemp/rm helpers, 2026-10-16 HOME-deletion incident).
# 2026-11-03 (S1-suite-repair, suite.json F1): the helper used to be located ONLY as "$(dirname BASH_SOURCE)/test/lib_safe_tmp.sh". A symlink/copy tree (test fixtures: lib_ro_core.sh,
# the executor shadow-log mutation runs) has no test/ dir next to the linked lib, so safe_mktemp_dir stayed undefined, ovn_fixup_item_line returned empty and every post-commit gate
# (doc post-check, fixup-verify, prod-touch) silently became a no-op. Locate it robustly (override > own dir > symlink target dir > $OVN_DIR / $OVN_QUEUE_DIR scripts/test) and when it is
# STILL missing say so loudly: one stderr line + ONE alerts.log warn per run (_OVN_FX_NOHELPER_WARNED), never a silent gate disablement. Callers keep failing safe (rc 0 = keep).
_ovn_fx_find_safe_tmp() {
  local c d here real
  if [ -n "${OVN_SAFE_TMP_LIB:-}" ]; then [ -f "$OVN_SAFE_TMP_LIB" ] && { printf '%s\n' "$OVN_SAFE_TMP_LIB"; return 0; }; fi
  here="${BASH_SOURCE[0]:-$0}"
  real="$(readlink -f "$here" 2>/dev/null)"
  for d in "$(cd "$(dirname "$here")" 2>/dev/null && pwd)" "$( [ -n "$real" ] && cd "$(dirname "$real")" 2>/dev/null && pwd)" "${OVN_DIR:+$OVN_DIR/scripts}" "${OVN_QUEUE_DIR:+$OVN_QUEUE_DIR/scripts}"; do
    [ -n "$d" ] || continue
    c="$d/test/lib_safe_tmp.sh"
    [ -f "$c" ] && { printf '%s\n' "$c"; return 0; }
  done
  return 1
}
_ovn_fx_warn_nohelper() {
  [ -z "${_OVN_FX_NOHELPER_WARNED:-}" ] || return 0
  _OVN_FX_NOHELPER_WARNED=1
  echo "lib_fixup.sh: WARNING test/lib_safe_tmp.sh not found - safe_mktemp_dir is undefined, the post-commit fix-up gates (doc-postcheck, fixup-verify, prod-touch) are DISABLED this run" >&2
  local al="${OVN_ALERTS_LOG:-${OVN_DIR:-${OVN_QUEUE_DIR:-}}/state/alerts.log}"
  [ -n "${OVN_ALERTS_LOG:-}" ] || [ -n "${OVN_DIR:-}${OVN_QUEUE_DIR:-}" ] || return 0
  [ -d "$(dirname "$al")" ] && printf '[%s] WARN | fixup-integrity | lib_fixup.sh cannot find test/lib_safe_tmp.sh: post-commit gates disabled (set OVN_SAFE_TMP_LIB)\n' "$(date '+%F %T')" >> "$al" 2>/dev/null
  return 0
}
if ! declare -F safe_mktemp_dir >/dev/null 2>&1; then
  _ovn_fx_lib="$(_ovn_fx_find_safe_tmp)" && . "$_ovn_fx_lib"
  declare -F safe_mktemp_dir >/dev/null 2>&1 || _ovn_fx_warn_nohelper
fi

# ovn_fixup_item_line <before_sha> <task_log>: prints "N:text" of the item the cycle worked, resolved against the BEFORE tree's OVERNIGHT_PROGRESS.md (the model's
# commit has usually ticked its own item, so the post-commit file would point at the NEXT item). Empty when unresolvable.
ovn_fixup_item_line() {
  local before="${1:-}" tl="${2:-}" d out=""
  declare -F ovn_resolve_top_item >/dev/null 2>&1 || return 0
  [ -n "$before" ] || return 0
  declare -F safe_mktemp_dir >/dev/null 2>&1 || { _ovn_fx_warn_nohelper; return 0; }
  d="$(safe_mktemp_dir ovnfx 2>/dev/null)" || return 0
  [ -n "$d" ] && [ -d "$d" ] || return 0   # 2026-10-16: an empty result (rc 0) must not become "$d/OVERNIGHT_PROGRESS.md" = /OVERNIGHT_PROGRESS.md
  if git show "${before}:OVERNIGHT_PROGRESS.md" > "$d/OVERNIGHT_PROGRESS.md" 2>/dev/null; then out="$(ovn_resolve_top_item "$d" "$tl" 2>/dev/null)"; fi
  safe_rm_rf "$d"
  # Wrong-item guard (harness-credit-integrity review): ovn_resolve_top_item falls back to the TOP of the file when the scout named files that no open item mentions.
  # That top item is then probably NOT what the cycle worked, and the gates below (which can reset the tree in enforce mode) must not act on it: when the log carries
  # scout file tokens and the resolved item text contains none of them, answer "unresolvable". No scout tokens at all => the top item is the best answer there is.
  if [ -n "$out" ] && [ "${OVN_FIXUP_ITEM_STRICT:-on}" != off ] && [ -n "$tl" ] && [ -f "$tl" ]; then
    local scouted f hit=0
    scouted="$( { grep -A4 -hiE "VERDICT:[[:space:]]*(PROCEED|NEEDS-DECISION)" "$tl" 2>/dev/null; grep -hiE "FILES:" "$tl" 2>/dev/null; } | grep -oE "[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}" | grep -vE "\.md$" | sort -u)"
    if [ -n "$scouted" ]; then
      while IFS= read -r f; do
        [ -n "$f" ] || continue
        case "${out#*:}" in *"$f"*) hit=1; break ;; esac
      done <<< "$scouted"
      [ "$hit" = 1 ] || out=""
    fi
  fi
  printf '%s' "$out"
}

# ovn_fixup_item_target <item text>: the item's own leading file path normalised against the tracked files (empty when the item names no concrete file)
ovn_fixup_item_target() {
  local p
  p="$(ovn_item_leading_path "${1:-}")"
  case "$p" in ''|*[\*\?\[]*|http*|/*|.|..) return 0 ;; esac
  case "$p" in *.*) ;; *) return 0 ;; esac
  if declare -F ovn_normalize_path >/dev/null 2>&1; then p="$(ovn_normalize_path "$PWD" "$p")"; fi
  printf '%s' "$p"
}

# ovn_fixup_undid_item <before_sha> <main_sha> <target>: rc 0 when the MAIN commit changed <target> but HEAD carries no net diff against BEFORE for it
ovn_fixup_undid_item() {
  local before="$1" main="$2" tgt="${3:-}"
  [ -n "$tgt" ] || return 1
  git --literal-pathspecs diff --quiet "$before" "$main" -- "$tgt" 2>/dev/null && return 1   # the main commit never touched it: nothing to undo
  git --literal-pathspecs diff --quiet "$before" HEAD -- "$tgt" 2>/dev/null
}

# ovn_fixup_undid_item_ws <before> <main> <tgt>: 0 when the main commit made a REAL (non-whitespace, non-blank-line) change to <tgt> but BEFORE..HEAD differs only by whitespace /
# blank lines - i.e. the fix-up restored the old code and merely re-added a blank line, so the exact-equality net-zero test (ovn_fixup_undid_item) misses it. Live (xlite
# 2026-10-18 07:29-07:30 CDT): 55824bee removed `on_faction_codex_update`, the build-gate fix-up 80c33bb3 restored it plus one blank line; the cycle landed pushed(tests:pass)
# (class landed-uncredited) for zero behaviour change. A main commit that was itself whitespace-only (a format item) is NOT flagged. 1 otherwise / on any git error.
ovn_fixup_undid_item_ws() {
  local before="$1" main="$2" tgt="${3:-}"
  [ -n "$tgt" ] || return 1
  git --literal-pathspecs diff --quiet --ignore-all-space --ignore-blank-lines "$before" "$main" -- "$tgt" 2>/dev/null; [ $? -eq 1 ] || return 1   # main made a real change (rc 1; 0 = ws-only, 128 = git error)
  git --literal-pathspecs diff --quiet --ignore-all-space --ignore-blank-lines "$before" HEAD -- "$tgt" 2>/dev/null                                  # net is ws/blank-only
}

# ovn_fixup_undo_frac <before> <main> <tgt>: prints "<kept> <added>" and returns 0 when the MAIN commit added >= OVN_FIXUP_UNDO_FRAC_MIN (default 5) non-blank lines to <tgt> and HEAD keeps at most
# (100 - OVN_FIXUP_UNDO_FRAC_PCT)% of them (default PCT 80: the fix-up removed >= 80% of the item's added lines, a PARTIAL undo that the exact net-zero test (ovn_fixup_undid_item) misses).
# Multiset match on whitespace-trimmed lines. 1 otherwise / on any git error. (Z8b-C, 2026-11-10)
ovn_fixup_undo_frac() {
  local before="$1" main="$2" tgt="${3:-}" min="${OVN_FIXUP_UNDO_FRAC_MIN:-5}" pct="${OVN_FIXUP_UNDO_FRAC_PCT:-80}" tmp res added kept
  [ -n "$tgt" ] || return 1
  git cat-file -e "${before}^{commit}" 2>/dev/null && git cat-file -e "${main}^{commit}" 2>/dev/null || return 1
  case "$min" in ''|*[!0-9]*) min=5;; esac; case "$pct" in ''|*[!0-9]*) pct=80;; esac
  tmp="$(mktemp 2>/dev/null)" || return 1
  git --literal-pathspecs diff -U0 --no-color "$before" "$main" -- "$tgt" 2>/dev/null | sed -n 's/^+\([^+].*\)$/\1/p; s/^+$//p' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$' > "$tmp"
  res="$(git show "HEAD:${tgt}" 2>/dev/null | awk 'NR==FNR { add[++n]=$0; next } { gsub(/^[ \t]+|[ \t]+$/, ""); if ($0 != "") have[$0]++ } END { k=0; for (i=1;i<=n;i++) if (have[add[i]] > 0) { have[add[i]]--; k++ } print k, n }' "$tmp" - 2>/dev/null)"
  rm -f "$tmp"
  kept="${res% *}"; added="${res#* }"
  case "$kept$added" in ''|*[!0-9]*) return 1;; esac
  printf '%s %s\n' "$kept" "$added"
  [ "$added" -ge "$min" ] 2>/dev/null || return 1
  # removed% = (added-kept)*100/added >= pct
  [ $(( (added - kept) * 100 )) -ge $(( pct * added )) ]
}

# ovn_fixup_added_test_names <before_sha> <main_sha>: "file<TAB>name" for every test function/title the main commit ADDED (python def test_*, gdscript func test_*,
# JS it()/test() titles) in test files
ovn_fixup_added_test_names() {
  local line f="" t=0 q="'" re_py re_js
  re_py='^[[:space:]]*(async[[:space:]]+)?(def|func)[[:space:]]+(test_[A-Za-z0-9_]*)'
  re_js="^[[:space:]]*(it|test)(\.[a-z]+)?\([[:space:]]*[${q}\"\`]([^${q}\"\`]+)[${q}\"\`]"
  while IFS= read -r line; do
    case "$line" in
      "+++ "*) f="${line#+++ }"; f="${f#b/}"; t=0; if _ovn_fx_is_testpath "$f"; then t=1; fi ;;
      "---"*) ;;
      "+"*)
        [ "$t" = 1 ] || continue
        line="${line:1}"
        if [[ $line =~ $re_py ]]; then printf '%s\t%s\n' "$f" "${BASH_REMATCH[3]}"
        elif [[ $line =~ $re_js ]]; then printf '%s\t%s\n' "$f" "${BASH_REMATCH[3]}"; fi ;;
    esac
  done < <(git diff -U0 --no-color "$1" "$2" -- . 2>/dev/null)
}

# ovn_fixup_lost_tests <before_sha> <main_sha>: prints "file::name" for each test the main commit added that is missing at HEAD (empty = all kept)
ovn_fixup_lost_tests() {
  local before="$1" main="$2" f n tmp
  while IFS=$'\t' read -r f n; do
    [ -n "$f" ] && [ -n "$n" ] || continue
    if ! git cat-file -e "HEAD:${f}" 2>/dev/null; then printf '%s::%s\n' "$f" "$n"; continue; fi
    tmp="$(mktemp 2>/dev/null)" || continue
    git show "HEAD:${f}" > "$tmp" 2>/dev/null
    case "$n" in
      *[!A-Za-z0-9_]*) grep -qF -- "$n" "$tmp" || printf '%s::%s\n' "$f" "$n" ;;
      *) grep -qwF -- "$n" "$tmp" || printf '%s::%s\n' "$f" "$n" ;;
    esac
    rm -f "$tmp"
  done <<< "$(ovn_fixup_added_test_names "$before" "$main" | sort -u)"
  return 0
}

# _ovn_fx_gut_reason <path> <file text>: prints the reason GUT would not run this GDScript test file (empty = fine / not judged). Pure text judgement, shared by the HEAD
# and the BEFORE side of ovn_fixup_gut_unrunnable so the two cannot drift.
_ovn_fx_gut_reason() {
  local f="$1" txt="$2" base ext
  base="${f##*/}"
  case "$base" in
    test_*.gd|*_test.gd) ;;
    *) grep -qE '^[[:space:]]*func[[:space:]]+test_' <<< "$txt" || return 0 ;;   # a helper under tests/ that has no test function is not a test file
  esac
  ext="$(grep -m1 -E '^extends[[:space:]]' <<< "$txt")"
  ext="${ext%%#*}"; ext="${ext%$'\r'}"; ext="${ext#extends}"; ext="$(printf '%s' "$ext" | tr -d '[:space:]')"
  if ! grep -qE '^[[:space:]]*func[[:space:]]+test_' <<< "$txt"; then
    case "$ext" in
      GutTest|\"res://addons/gut/test.gd\"|"'res://addons/gut/test.gd'") printf 'extends GutTest but no test function left: nothing runs' ;;
      *) printf 'no test function left: GUT ignores it' ;;
    esac
    return 0
  fi
  case "$ext" in
    "") printf 'no extends GutTest: GUT ignores it' ;;
    GutTest|\"res://addons/gut/test.gd\"|"'res://addons/gut/test.gd'") ;;
    Node|Node2D|Node3D|Control|RefCounted|Object|Resource|Reference|CanvasLayer|CanvasItem|GUTTest|GutTests|GutTestCase) printf 'extends %s, not GutTest: GUT ignores it' "$ext" ;;
  esac
  return 0
}

# ovn_fixup_gut_unrunnable <before_sha>: "path (reason)" for every GDScript TEST file the cycle ADDED or MODIFIED (before..HEAD, still present at HEAD) that GUT would silently
# IGNORE ('Ignoring script ... does not extend GutTest', exit 0, the tests never run): no `func test_*` left (emptied / comment-only / placeholder), no `extends`, or an
# `extends` of a plain engine class / the 'GUTTest' typo. A custom base class (extends SomeBase / "res://...") is NOT judged (cannot be resolved in shell). Empty = fine.
# Only files that were GUT-valid BEFORE the cycle (or are new) are reported: a file the cycle merely touched that was already unrunnable at <before_sha> (an
# earlier cycle emptied it, or it is a helper with no tests) is not this cycle's doing and must not be reset under OVN_FIXUP_GUTSKIP=enforce (reviewer r2 minor 2).
# 2026-10-10 (xlite df1de23 emptied test_mission_hub_debug_gate.gd, 091a8df / c024575 blanked test_scatter / test_unit_faction): a static twin of lib_gut_xml's gut-skips alert,
# scoped to the files THIS cycle touched. Fail-safe: git trouble = empty output.
ovn_fixup_gut_unrunnable() {
  local before="${1:-}" f txt btxt why bwhy
  [ -n "$before" ] || return 0
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$f" in addons/*|*/addons/*) continue ;; esac
    txt="$(git show "HEAD:${f}" 2>/dev/null)" || continue
    why="$(_ovn_fx_gut_reason "$f" "$txt")"
    [ -n "$why" ] || continue
    if btxt="$(git show "${before}:${f}" 2>/dev/null)"; then
      bwhy="$(_ovn_fx_gut_reason "$f" "$btxt")"
      [ -n "$bwhy" ] && continue   # already unrunnable before this cycle
    fi
    printf '%s (%s)\n' "$f" "$why"
  done < <(git diff --name-only --diff-filter=AM "$before" HEAD -- '*.gd' 2>/dev/null)
  return 0
}

# ovn_testonly_is_test_item <item text> <target>: 0 when the item is a test item (target is a test path, or cat:test in the text)
ovn_testonly_is_test_item() {
  _ovn_fx_is_testpath "${2:-}" && return 0
  case "$(printf '%s' "${1:-}" | tr 'A-Z' 'a-z')" in *"cat:test"*) return 0 ;; esac
  return 1
}

# _ovn_tp_sibling_info <before_sha> <head> <item text>: prints "FILE <token>" for every file named (before its VERIFY clause) by a SIBLING of the worked item - any line of
# OVERNIGHT_PROGRESS.md (BEFORE or HEAD tree) carrying the same [feat:ID] tag, or ticked by this cycle - and "PRODSTEP" when the cycle ticked a staged step
# ('<!-- staged p/n DONE -->') whose own target is a production path (not cat:test). 2026-11-02 (outcomes F6): 3 of 3 inspected [prod-touch] alerts were legitimate sibling-step
# work (shrike-notify [T3] backend/app/main.py was 'staged 1/1 DONE' in the same cycle but the guard picked the sibling [T2] cat:test line as 'the item'). Fail-safe: no output.
_ovn_tp_sibling_info() {
  local before="${1:-}" head="${2:-HEAD}" text="${3:-}" d
  [ -n "$before" ] || return 0
  d="$(safe_mktemp_dir ovntp 2>/dev/null)" || return 0
  [ -n "$d" ] && [ -d "$d" ] || return 0
  git show "${before}:OVERNIGHT_PROGRESS.md" > "$d/b.md" 2>/dev/null || { safe_rm_rf "$d"; return 0; }
  git show "${head}:OVERNIGHT_PROGRESS.md" > "$d/h.md" 2>/dev/null || : > "$d/h.md"
  python3 -I - "$d/b.md" "$d/h.md" "$text" <<'PY' 2>/dev/null
import re, sys
b = open(sys.argv[1], encoding="utf-8", errors="replace").read().splitlines()
h = open(sys.argv[2], encoding="utf-8", errors="replace").read().splitlines()
text = sys.argv[3]
TOK = re.compile(r'[A-Za-z0-9_./-]+\.[A-Za-z0-9]{1,8}')
def is_test(p):
    return bool(re.match(r'^(tests?/|.*/tests?/|__tests__/|.*/__tests__/|test_|.*/test_)', p) or re.search(r'(_test\.(py|gd)|\.test\.|\.spec\.)', p))
def body(line):
    line = re.sub(r'<!--.*?-->', '', line)
    return line.split('VERIFY:')[0]
m = re.search(r'\[feat:([A-Za-z0-9_.-]+)\]', text)
tag = '[feat:%s]' % m.group(1) if m else None
sib, ticked = [], []
bopen = set(l.rstrip() for l in b)
for l in b + h:
    if tag and l.lstrip().startswith('- [') and tag in l:
        sib.append(l)
for l in h:
    if l.startswith('- [x] '):
        norm = re.sub(r'\s*<!--\s*staged .*?-->', '', l).rstrip()
        if ('- [ ] ' + norm[6:]) in bopen:
            ticked.append(l)
seen = set()
for l in sib + ticked:
    for t in TOK.findall(body(l)):
        t = t.lstrip('./')
        if t and not t.startswith('http') and t not in seen:
            seen.add(t); print('FILE ' + t)
for l in ticked:
    if '<!-- staged' not in l or 'cat:test' in l.lower():
        continue
    toks = TOK.findall(body(re.sub(r'^- \[x\] (\[[A-Za-z0-9]+\] )*', '', l)))
    if toks and not is_test(toks[0].lstrip('./')):
        print('PRODSTEP'); break
PY
  safe_rm_rf "$d"
  return 0
}

# ovn_testonly_prod_touch <before_sha> <head> <item text> <target>: prints the files the cycle changed outside tests/ and the item target (bookkeeping files
# excluded); rc 0 when the item is a test item and there is at least one. OVN_PRODTOUCH_SIBLINGS (default on = a pure false-positive fix, off = old behaviour) also
# excludes files named by sibling items of the same staged feature / items ticked this cycle and treats a cycle that ticked a staged production step as not test-only.
ovn_testonly_prod_touch() {
  local before="$1" head="$2" text="$3" tgt="${4:-}" f out="" info="" sib="" t skip prodstep=0
  ovn_testonly_is_test_item "$text" "$tgt" || return 1
  if [ "${OVN_PRODTOUCH_SIBLINGS:-on}" != off ]; then
    info="$(_ovn_tp_sibling_info "$before" "$head" "$text")"
    case "$info" in *PRODSTEP*) prodstep=1 ;; esac
    sib="$(printf '%s\n' "$info" | sed -n 's/^FILE //p')"
  fi
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$f" in OVERNIGHT_PROGRESS.md|OVERNIGHT_DONE.md) continue ;; esac
    _ovn_fx_is_testpath "$f" && continue
    [ -n "$tgt" ] && [ "$f" = "$tgt" ] && continue
    skip=0
    if [ -n "$sib" ]; then
      while IFS= read -r t; do
        [ -n "$t" ] || continue
        if [ "$f" = "$t" ] || [ "${f%/"$t"}" != "$f" ]; then skip=1; break; fi
      done <<< "$sib"
    fi
    [ "$skip" = 1 ] && continue
    out="${out:+$out }$f"
  done <<< "$(git diff --name-only "$before" "$head" -- . 2>/dev/null)"
  [ -n "$out" ] || return 1
  if [ "$prodstep" = 1 ]; then
    # PRODSTEP: the cycle ticked a staged production step => never alert (false-positive fix), but a cycle that ALSO touched unrelated production files is a blind spot:
    # write one TSV shadow row (ts_utc, repo, item hash, files) so it is measurable. OVN_PRODSTEP_SHADOW_LOG overrides the path; best effort.
    local _pl="${OVN_PRODSTEP_SHADOW_LOG:-$HOME/overnight-queue/state/prodstep_blindspot_shadow.log}" _rp _ih
    _rp="$(basename "$(git rev-parse --show-toplevel 2>/dev/null)" 2>/dev/null)"
    _ih="$(printf '%s' "$text" | cksum | awk '{print $1}')"
    { mkdir -p "$(dirname "$_pl")" && printf '%s\t%s\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "${_rp:-?}" "$_ih" "$out" >> "$_pl"; } 2>/dev/null || true
    return 1
  fi
  printf '%s\n' "$out"
}

_ovn_fxi_alert() { if declare -F emit_alert >/dev/null 2>&1; then emit_alert "$1" "${2:-fixup-integrity}" "$3" 2>/dev/null; fi; return 0; }
_ovn_fxi_log() { [ -n "${1:-}" ] && printf '%s\n' "--- $2 ---" >> "$1"; return 0; }
_ovn_fxi_reset() { git reset --hard "$1" --quiet 2>/dev/null; git clean -fd --quiet 2>/dev/null; return 0; }

# ovn_fixup_integrity_gate <phase> <before_sha> <main_sha> <task_log> [id]: run (a)+(b)+(c) after a fix-up commit. rc 0 = keep; rc 1 = the tree was reset to
# BEFORE_SHA and OVN_FXI_STATUS holds the status the caller must return (OVN_FXI_TEXT = the lastfail text, also logged as '--- fixup-integrity: ... ---').
OVN_FXI_STATUS=""; OVN_FXI_TEXT=""
ovn_fixup_integrity_gate() {
  local phase="$1" before="$2" main="$3" tl="${4:-}" id="${5:-fixup-integrity}" item text tgt sym ids mode lost
  OVN_FXI_STATUS=""; OVN_FXI_TEXT=""
  [ -n "$before" ] && [ -n "$main" ] || return 0
  item="$(ovn_fixup_item_line "$before" "$tl")"
  [ -n "$item" ] || return 0
  text="${item#*:}"; tgt="$(ovn_fixup_item_target "$text")"
  # (a) net-zero => the fix-up undid the item (enforced)
  if [ "${OVN_FIXUP_UNDO_GUARD:-on}" != off ] && ovn_fixup_undid_item "$before" "$main" "$tgt"; then
    sym=""; _bt=$'\x60'; _re="${_bt}([A-Za-z_][A-Za-z0-9_.]*)${_bt}"   # first backticked identifier of the item text
    if [[ $text =~ $_re ]]; then sym="${BASH_REMATCH[1]}"; fi
    ids="$(printf '%s' "${OVN_RI_NEW:-}" | head -3 | tr '\n' ' ' | sed 's/ *$//')"
    OVN_FXI_TEXT="fix-up reverted the item; tests ${ids:-that exercise it} still reference ${sym:-the changed code}; edit them in the same step"
    _ovn_fxi_log "$tl" "fixup-integrity: ${OVN_FXI_TEXT}"
    _ovn_fxi_log "$tl" "FIXUP-INTEGRITY (${phase}): the fix-up left no net change on ${tgt} - the committed item was undone; resetting to ${before:0:12}"
    _ovn_fxi_reset "$before"
    _ovn_fxi_alert warn "$id" "${phase} fix-up undid the item (no net diff on ${tgt}); reset to ${before:0:12}"
    OVN_FXI_STATUS="no-op(fixup-undid-item)"
    return 1
  fi
  # (a2) 2026-10-18: net change on the target is whitespace/blank-line only after the fix-up (the fix-up undid the item and left a stray blank line). SHADOW by default
  # (OVN_FIXUP_UNDO_WS=shadow|enforce|off): logs/alerts and says what enforce would reset; enforce resets exactly like (a).
  local wmode="${OVN_FIXUP_UNDO_WS:-shadow}"
  if [ "$wmode" != off ] && ovn_fixup_undid_item_ws "$before" "$main" "$tgt"; then
    OVN_FXI_TEXT="the ${phase} fix-up left only whitespace/blank-line changes on ${tgt}: the committed item was undone"
    _ovn_fxi_log "$tl" "[fixup-undo-ws] (${phase}, mode=${wmode}) ${OVN_FXI_TEXT}"
    _ovn_fxi_alert info "$id" "[fixup-undo-ws] ${OVN_FXI_TEXT} (mode=${wmode})"
    if [ "$wmode" = enforce ]; then
      _ovn_fxi_log "$tl" "fixup-integrity: ${OVN_FXI_TEXT}"
      _ovn_fxi_reset "$before"; OVN_FXI_STATUS="no-op(fixup-undid-item)"; return 1
    fi
    _ovn_fxi_log "$tl" "[fixup-undo-ws] shadow: WOULD RESET to ${before:0:12} and report no-op(fixup-undid-item) under OVN_FIXUP_UNDO_WS=enforce (kept: mode=${wmode})"
  fi
  # (a3) 2026-11-10 (Z8b-C): PARTIAL undo. outcomes 2026-11-09/10: 8 no-op(fixup-undid-item) rows / 3.6k s; the net-zero guard (a) resets those after the ~450 s fix-up round, and a fix-up that deletes
  # MOST of the item's added lines (but leaves a remnant) passes (a) and lands a hollow item. SHADOW by default (OVN_FIXUP_UNDO_FRAC=shadow|enforce|off; PCT 80, MIN 5): logs `[fixup-undo-frac] shadow: WOULD REJECT`;
  # enforce resets to BEFORE exactly like (a) and reports no-op(fixup-undid-item). Corpus (14 d, 150 LANDED staged repair commits): 3 trip it, 0 can be shown to be a bad item: stays shadow.
  local fmode="${OVN_FIXUP_UNDO_FRAC:-shadow}" frac
  if [ "$fmode" != off ] && frac="$(ovn_fixup_undo_frac "$before" "$main" "$tgt")"; then
    OVN_FXI_TEXT="the ${phase} fix-up removed most of the item's added lines on ${tgt} (kept ${frac% *} of ${frac#* })"
    _ovn_fxi_log "$tl" "[fixup-undo-frac] (${phase}, mode=${fmode}) ${OVN_FXI_TEXT}"
    _ovn_fxi_alert info "$id" "[fixup-undo-frac] ${OVN_FXI_TEXT} (mode=${fmode})"
    if [ "$fmode" = enforce ]; then
      _ovn_fxi_log "$tl" "fixup-integrity: ${OVN_FXI_TEXT}"
      _ovn_fxi_reset "$before"; OVN_FXI_STATUS="no-op(fixup-undid-item)"; return 1
    fi
    _ovn_fxi_log "$tl" "[fixup-undo-frac] shadow: WOULD REJECT the repair round (reset to ${before:0:12}, no-op(fixup-undid-item)) under OVN_FIXUP_UNDO_FRAC=enforce (kept: mode=${fmode})"
  fi
  mode="${OVN_FIXUP_REVERIFY:-shadow}"
  [ "$mode" = off ] && return 0
  # (b) the item's own VERIFY must still pass (shadow_check unchanged; INDETERMINATE results - timeout/unrunnable - are not a failure)
  if declare -F shadow_check >/dev/null 2>&1; then
    local PROG SHADOW_LOG _REPO_LABEL VERIFY_TIMEOUT_SECS="${OVN_FIXUP_VERIFY_TIMEOUT:-300}" VERIFY_TIMEOUT_HEAVY_SECS="${OVN_FIXUP_VERIFY_TIMEOUT_HEAVY:-900}" _VC_MEMO="" _VC_MEMO_ON=0
    PROG="$(mktemp 2>/dev/null)" && {
      printf '%s\n' "$text" > "$PROG"
      SHADOW_LOG="${OVN_VERIFY_SHADOW_LOG:-$HOME/overnight-queue/state/verify_gate_shadow.log}"; mkdir -p "$(dirname "$SHADOW_LOG")" 2>/dev/null
      _REPO_LABEL="$(basename "$PWD")"
      shadow_check 1
      rm -f "$PROG"
      if [ "${_LAST_VERIFY_RESULT:-}" = FAIL ]; then
        OVN_FXI_TEXT="after the ${phase} fix-up the item's own VERIFY no longer passes"
        _ovn_fxi_log "$tl" "[fixup-verify-fail] (${phase}, mode=${mode}) ${OVN_FXI_TEXT}"
        _ovn_fxi_alert info "$id" "[fixup-verify-fail] ${phase} fix-up: ${OVN_FXI_TEXT} (mode=${mode})"
        if [ "$mode" = enforce ]; then
          _ovn_fxi_log "$tl" "fixup-integrity: ${OVN_FXI_TEXT}"
          _ovn_fxi_reset "$before"; OVN_FXI_STATUS="no-op(fixup-undid-item)"; return 1
        fi
      fi
    }
  fi
  # (c) the tests the main commit added must still exist
  lost="$(ovn_fixup_lost_tests "$before" "$main" | head -5 | tr '\n' ' ' | sed 's/ *$//')"
  if [ -n "$lost" ]; then
    OVN_FXI_TEXT="the ${phase} fix-up removed test(s) the item added: ${lost}"
    _ovn_fxi_log "$tl" "[fixup-tests-lost] (${phase}, mode=${mode}) ${OVN_FXI_TEXT}"
    _ovn_fxi_alert info "$id" "[fixup-tests-lost] ${OVN_FXI_TEXT} (mode=${mode})"
    # 2026-10-10: shadow mode says what ENFORCE would have done, so the shadow data shows the reset count before anyone flips OVN_FIXUP_REVERIFY=enforce
    [ "$mode" = enforce ] || _ovn_fxi_log "$tl" "[fixup-tests-lost] shadow: WOULD RESET to ${before:0:12} and report no-op(fixup-undid-item) under OVN_FIXUP_REVERIFY=enforce (kept: mode=${mode})"
    if [ "$mode" = enforce ]; then
      _ovn_fxi_log "$tl" "fixup-integrity: ${OVN_FXI_TEXT}; edit them in the same step instead of deleting them"
      OVN_FXI_TEXT="${OVN_FXI_TEXT}; edit them in the same step instead of deleting them"
      _ovn_fxi_reset "$before"; OVN_FXI_STATUS="no-op(fixup-undid-item)"; return 1
    fi
  fi
  # (c2) 2026-10-10: a GDScript test file this cycle added/modified that GUT would silently ignore (emptied, no extends GutTest). SHADOW by default
  # (OVN_FIXUP_GUTSKIP=shadow|enforce|off): logs/alerts and says what enforce would reset; enforce resets like (c).
  local gmode="${OVN_FIXUP_GUTSKIP:-shadow}" gskip
  if [ "$gmode" != off ]; then
    gskip="$(ovn_fixup_gut_unrunnable "$before" | head -5 | tr '\n' ';' | sed 's/;$//')"
    if [ -n "$gskip" ]; then
      OVN_FXI_TEXT="the cycle left GDScript test file(s) that GUT silently ignores (they would never run): ${gskip}"
      _ovn_fxi_log "$tl" "[fixup-gut-skip] (${phase}, mode=${gmode}) ${OVN_FXI_TEXT}"
      _ovn_fxi_alert info "$id" "[fixup-gut-skip] ${OVN_FXI_TEXT} (mode=${gmode})"
      if [ "$gmode" = enforce ]; then
        OVN_FXI_TEXT="${OVN_FXI_TEXT}; keep a real test function and 'extends GutTest' in every test file you touch (or git rm the file)"
        _ovn_fxi_log "$tl" "fixup-integrity: ${OVN_FXI_TEXT}"
        _ovn_fxi_reset "$before"; OVN_FXI_STATUS="no-op(fixup-undid-item)"; return 1
      fi
      _ovn_fxi_log "$tl" "[fixup-gut-skip] shadow: WOULD RESET to ${before:0:12} and report no-op(fixup-undid-item) under OVN_FIXUP_GUTSKIP=enforce (kept: mode=${gmode})"
    fi
  fi
  return 0
}

# ovn_testonly_guard <before_sha> <task_log> [id]: (d). rc 0 = keep (OVN_TOGUARD_TAG is '[prod-touch]' in shadow mode when it would have fired, else empty);
# rc 1 = enforce mode reset the tree (OVN_FXI_STATUS = reverted(test-item-touched-prod)).
OVN_TOGUARD_TAG=""
ovn_testonly_guard() {
  local before="$1" tl="${2:-}" id="${3:-testonly-guard}" mode="${OVN_TESTONLY_GUARD:-shadow}" item text tgt files
  OVN_TOGUARD_TAG=""; OVN_FXI_STATUS=""; OVN_FXI_TEXT=""
  [ "$mode" = off ] && return 0
  item="$(ovn_fixup_item_line "$before" "$tl")"
  [ -n "$item" ] || return 0
  text="${item#*:}"; tgt="$(ovn_fixup_item_target "$text")"
  files="$(ovn_testonly_prod_touch "$before" HEAD "$text" "$tgt")" || return 0
  OVN_FXI_TEXT="a test item changed production file(s): ${files:0:200}"
  _ovn_fxi_log "$tl" "[prod-touch] (mode=${mode}) ${OVN_FXI_TEXT}"
  _ovn_fxi_alert warn "$id" "[prod-touch] ${OVN_FXI_TEXT} (mode=${mode})"
  if [ "$mode" = enforce ]; then
    _ovn_fxi_log "$tl" "fixup-integrity: ${OVN_FXI_TEXT}; a test item may only change tests"
    _ovn_fxi_reset "$before"; OVN_FXI_STATUS="reverted(test-item-touched-prod)"; return 1
  fi
  OVN_TOGUARD_TAG="[prod-touch]"
  return 0
}

# =====================================================================================================================================================
# AIDER ATTEMPT VERDICTS (2026-10-09, harness-credit-integrity item 10)
# The implement loop treated every aider invocation alike: a commit => stop (even a PARTIAL one), no commit => 'maybe scan for more files, else stop'. Real xlite shapes:
#   - enemy_scaling.gd / enemy_faction_map.gd: 'UnifiedDiffNoMatch: hunk failed to apply!' AFTER earlier hunks applied => aider commits the half-applied edit
#     ('Commit c1d004f ...', here even an empty file at a mistyped path) and the cycle then lands/gets reverted on a mutilated change;
#   - dot_damage.gd / tech_tree.gd: the model wrote the diff INLINE (no fenced ```diff block: aider rendered '--- p +++ p @@ ...' as one markdown paragraph with '+' lines turned
#     into bullets), nothing applied, the loop gave up with 'no commit';
#   - platform.gd: a fenced diff whose hunk was blank-only / had no context lines: nothing applied.
# ovn_aider_attempt_verdict <log-slice-file> prints ONE of (the slice = this aider invocation's output only):
#   applied            'Applied edit to ...' (and/or a 'Commit <sha>' line) and no NoMatch AFTER the last applied edit (a NoMatch that aider recovered from is still 'applied')
#   nomatch-partial    a NoMatch error is the LAST edit event and something was applied/committed before it (half-applied edit)
#   no-edit-unfenced   nothing applied, no NoMatch, but the reply carries diff-looking text that aider could not use: headers collapsed onto one line (inline diff), a stray
#                      '@@' with no code block, or a diff block whose hunk is blank-only / has no context lines
#   no-edit            anything else (prose only, 'no changes needed', or a NoMatch with nothing applied: the existing flow handles those)
# Aider's own strings: 'Applied edit to', 'UnifiedDiffNoMatch' / 'hunk failed to apply' / 'does not contain lines that match' / 'does not contain these N exact lines',
# 'did not match' (only counted next to aider's 'did not conform to the edit format' frame), the '```diff' fence, '^Commit <sha>'.
# Runner policy (run_overnight.sh implement loop, OVN_UDIFF_RETRY=off disables): nomatch-partial => git reset --hard to the pre-attempt sha and retry ONCE;
# no-edit-unfenced => retry ONCE in the same cycle with ovn_udiff_nudge_text appended to the prompt instead of breaking the loop.
# =====================================================================================================================================================
ovn_aider_attempt_verdict() {
  local f="${1:-}"
  [ -f "$f" ] || { echo "no-edit"; return 0; }
  python3 - "$f" <<'PYEOF' 2>/dev/null || echo "no-edit"
import re, sys
t = open(sys.argv[1], errors="replace").read()
lines = t.split("\n")
NOM = re.compile(r"UnifiedDiffNoMatch|hunk failed to apply|does not contain lines that match|does not contain these \d+ exact lines")
APP = re.compile(r"^Applied edit to ")
COM = re.compile(r"^Commit [0-9a-f]{6,}")
conform = "did not conform to the edit format" in t
pn = pa = -1
first_app = None
has_commit = False
for i, ln in enumerate(lines):
    if NOM.search(ln) or (conform and re.search(r"\bdid not match\b", ln)):
        pn = i
    if APP.match(ln):
        pa = i
        if first_app is None:
            first_app = i
    if COM.match(ln):
        has_commit = True
if pn >= 0:
    if pa > pn:
        print("applied")
    elif has_commit or (first_app is not None and first_app < pn):
        print("nomatch-partial")
    else:
        print("no-edit")
    sys.exit(0)
if pa >= 0 or has_commit:
    print("applied")
    sys.exit(0)
# nothing applied, no NoMatch: is there diff-looking text aider could not use?
fence = re.search(r"^```diff[ \t]*$", t, re.M)
own = re.search(r"^--- \S+[ \t]*\n\+\+\+ \S+[ \t]*\n@@ ", t, re.M)
inline = re.search(r"^--- \S+ \+\+\+ \S+", t, re.M)
stray = re.search(r"^@@ ", t, re.M)
body = None
if fence:
    m = re.search(r"^```diff[ \t]*\n(.*?)(^```|\Z)", t, re.M | re.S)
    body = m.group(1) if m else ""
elif own:
    m = re.search(r"^--- \S+[ \t]*\n\+\+\+ \S+[ \t]*\n(.*?)(\n[ \t]*\n[ \t]*\n|^Tokens:|\Z)", t[own.start():], re.M | re.S)
    body = m.group(1) if m else ""
if body is not None:
    real = [l for l in body.split("\n") if re.match(r"^[+-](?!--|\+\+)", l) and l[1:].strip()]
    ctx = [l for l in body.split("\n") if l.startswith(" ") and l.strip()]
    if not real or not ctx:
        print("no-edit-unfenced")   # blank-only hunk / zero-context hunk that did not apply
    else:
        print("no-edit")
elif inline or stray:
    print("no-edit-unfenced")
else:
    print("no-edit")
PYEOF
}

# ovn_udiff_retry_decision <verdict> <already_retried_nomatch 0|1> <already_retried_unfenced 0|1> <tree_moved 0|1>: prints reset-retry | nudge-retry | none.
#   nomatch-partial  + not yet retried + the attempt left something behind (commit or dirty tree) => reset-retry   (OVN_UDIFF_RETRY=off => none, checked by the caller)
#   no-edit-unfenced + not yet retried + the attempt changed nothing                              => nudge-retry
# Each shape is retried at most once per cycle.
ovn_udiff_retry_decision() {
  local verdict="${1:-}" nm="${2:-0}" unf="${3:-0}" moved="${4:-0}"
  [ "${OVN_UDIFF_RETRY:-on}" = off ] && { echo none; return 0; }
  if [ "$verdict" = nomatch-partial ] && [ "$nm" = 0 ] && [ "$moved" = 1 ]; then echo reset-retry; return 0; fi
  if [ "$verdict" = no-edit-unfenced ] && [ "$unf" = 0 ] && [ "$moved" = 0 ]; then echo nudge-retry; return 0; fi
  echo none
}

# the one-time nudge appended to the prompt for a no-edit-unfenced retry
ovn_udiff_nudge_text() {
  printf '%s' 'Your reply had no fenced ```diff block or used a zero-context hunk. Resend the change as a fenced ```diff block with at least 3 lines of unchanged context and the exact enclosing `func`/`def` line.'
}

# =====================================================================================================================================================
# UNANCHORED UDIFF HUNKS ON LARGE FILES (2026-10-13, night review xlite F6)
# aider's udiff coder APPENDS a hunk that has no context line and no removed line to the END of the file. On a ~1100-line unit.gd the 27B's `@@ -1,0 +1,2 @@` hunk (two '+'
# lines meant for display_name()) landed after _draw(): parse error -> build-gate fix-up removed the lines -> NET-ZERO GUARD reset. Three identical cycles in a row (421 s, plus a
# 330k-token auto-skip), because nothing ever told the model its hunk had no anchor. The verdict above calls such an attempt 'applied', so it needs its own check:
#   ovn_udiff_unanchored_scan <log-slice-file> <repo-dir> <pre-attempt-sha>: prints '<path>\t<lines>\t<hunk header>' per unanchored hunk against an existing file of more than
#       OVN_UDIFF_UNANCHORED_MIN_LINES (default 300) lines (scripts/ovn_udiff_anchor.py; prints nothing on any error).
#       Python exemption (2026-10-13 review): in a .py file a hunk whose added lines are all module-level def/class/decorator/import/assignment is not reported (it still works at EOF;
#       4 such cycles landed on the box). OVN_UDIFF_PY_EOF_OK=off reports them again. The OVN_UDIFF_UNANCHORED=shadow switch is the way to measure the refuse leg before enforcing it.
#   ovn_udiff_unanchored_decision <found 0|1> <already_retried 0|1> <mode>: prints reset-retry | refuse | shadow | none.
#       mode = OVN_UDIFF_UNANCHORED (on default | shadow = log only | off). found + not retried => reset-retry; found + retried => refuse (reset, no-op(unanchored-hunk)).
#   ovn_udiff_unanchored_nudge_text <scan-output>: the retry prompt suffix; names the file, its length and the rule (3 lines of context, or the last lines of the file for a real append).
# =====================================================================================================================================================
ovn_udiff_unanchored_scan() {
  local slice="${1:-}" repo="${2:-.}" rev="${3:-}" here="$_OVN_LF_DIR"
  [ -f "$slice" ] || return 0
  [ -f "$here/ovn_udiff_anchor.py" ] || return 0
  if [ -n "$rev" ]; then ovn_hto 60 udiff_anchor python3 "$here/ovn_udiff_anchor.py" "$slice" "$repo" --rev "$rev" 2>/dev/null || true
  else ovn_hto 60 udiff_anchor python3 "$here/ovn_udiff_anchor.py" "$slice" "$repo" 2>/dev/null || true; fi
}

ovn_udiff_unanchored_decision() {
  local found="${1:-0}" retried="${2:-0}" mode="${3:-${OVN_UDIFF_UNANCHORED:-on}}"
  [ "$found" = 1 ] || { echo none; return 0; }
  case "$mode" in
    off) echo none ;;
    shadow) echo shadow ;;
    *) if [ "$retried" = 0 ]; then echo reset-retry; else echo refuse; fi ;;
  esac
}

ovn_udiff_unanchored_nudge_text() {
  local scan="${1:-}" path lines hdr
  IFS=$'\t' read -r path lines hdr <<< "$(printf '%s\n' "$scan" | head -n1)"
  printf 'Your previous diff for %s had a hunk (%s) with NO context lines and no removed lines, so aider could not place it and appended it to the END of the file (%s lines long); that edit was discarded. Resend it as a fenced ```diff block whose hunk starts with at least 3 unchanged lines copied EXACTLY from the target spot (for example the enclosing `func`/`def` line and the lines right before the insertion point). A pure insertion without such context lines is never acceptable in a file this long, unless you really mean to append at the very end, in which case copy the last 3 lines of the file as context.' "${path:-the file}" "${hdr:-@@}" "${lines:-many}"
}

# =====================================================================================================================================================
# IDLE BEHAVIOUR (2026-10-09, harness-credit-integrity item 11)
# When every lane has nothing doable the pass ends in seconds, systemd restarts the unit at once and the cycle repeats: restart spam, a skip(exhausted) outcomes row per
# lane per pass (hundreds of identical rows), and no one asks the supply to produce more work.
#   (a) ovn_idle_wait <state_dir> [sleep_s] [step_s]: sleep OVN_IDLE_SLEEP_S (default 60) in OVN_IDLE_STEP_S (default 5) second steps, waking early when state/supply_kick exists
#       (deleted on wake). Prints 'kick' or 'timeout'. The runner calls it only after an all-exhausted pass, AFTER releasing run.lock; the unit restarts as before.
#   (b) ovn_skip_row_should_write <repo> <state_dir>: record_outcome writes at most ONE skip(exhausted) row per repo per hour. rc 0 = write (and the hour starts now),
#       rc 1 = suppress. The first skip after any non-skip row is written (ovn_skip_row_reset clears the hour); OVN_SKIP_ROW_DEDUPE=off writes every row.
#   (c) ovn_exhausted_supply_kick <repo> <state_dir> <ovn_dir>: on the FIRST exhausted pass per repo (state/exhausted_since_<repo> absent) start
#       `python3 scripts/ovn_work_supply.py <repo> --on-exhausted >> logs/work_supply.log` in the background (the supply script owns its own 5-minute lock and rate limit;
#       run.lock's fd 200 is closed for the child so it can never hold the runner's lock). ovn_exhausted_clear removes the marker when the repo has work again.
#       OVN_EXHAUSTED_SUPPLY=off disables the launch (the marker is still maintained); default 'auto' launches only when the deployed ovn_work_supply.py contains
#       '--on-exhausted' (i.e. supply-v2 is deployed and owns the lock); 'on' forces the launch.
# =====================================================================================================================================================
ovn_idle_wait() {
  local sd="${1:-state}" total="${2:-${OVN_IDLE_SLEEP_S:-60}}" step="${3:-${OVN_IDLE_STEP_S:-5}}" waited=0
  case "$total" in ''|*[!0-9]*) total=60 ;; esac
  case "$step" in ''|*[!0-9]*|0) step=5 ;; esac
  while [ "$waited" -lt "$total" ]; do
    if [ -e "$sd/supply_kick" ]; then rm -f "$sd/supply_kick"; echo kick; return 0; fi
    sleep "$step"; waited=$((waited + step))
  done
  if [ -e "$sd/supply_kick" ]; then rm -f "$sd/supply_kick"; echo kick; return 0; fi
  echo timeout
  return 0
}

# (d) GROWING IDLE WAIT (2026-10-13, night review platform P9): a fleet that is skip(exhausted) on every lane for hours still ran a pass every ~65 s (863 restarts, run dirs
# and reports per day: 46k run dirs / 40k reports on the box). ovn_idle_wait_seconds <state_dir> [now]: prints the wait for THIS all-idle pass. state/idle_since holds the epoch of
# the first pass of the current all-idle streak (written here when absent; ovn_idle_clear removes it after any pass that had work). Idle for <= OVN_IDLE_GROW_AFTER_S (default
# 3600) => OVN_IDLE_SLEEP_S (60); after that the wait DOUBLES every OVN_IDLE_GROW_STEP_S (default 1800): 120, 240, capped at OVN_IDLE_SLEEP_MAX_S (default 300). So a report is still
# written every <= ~5 min (box_deadman's stalled threshold is 20 min; ovn_notify's silent-queue note 40 min) and state/supply_kick still wakes the wait early.
# OVN_IDLE_GROW=off keeps the flat OVN_IDLE_SLEEP_S wait. Non-numeric env values fall back to the defaults; never prints less than the base or more than the cap.
ovn_idle_wait_seconds() {
  local sd="${1:-state}" now="${2:-$(date +%s)}" base="${OVN_IDLE_SLEEP_S:-60}" max="${OVN_IDLE_SLEEP_MAX_S:-300}" after="${OVN_IDLE_GROW_AFTER_S:-3600}" step="${OVN_IDLE_GROW_STEP_S:-1800}" since d w
  case "$base" in ''|*[!0-9]*) base=60 ;; esac
  case "$max" in ''|*[!0-9]*) max=300 ;; esac
  case "$after" in ''|*[!0-9]*) after=3600 ;; esac
  case "$step" in ''|*[!0-9]*|0) step=1800 ;; esac
  case "$now" in ''|*[!0-9]*) now="$(date +%s)" ;; esac
  [ "$max" -lt "$base" ] && max="$base"
  if [ "${OVN_IDLE_GROW:-on}" = off ]; then echo "$base"; return 0; fi
  since="$(cat "$sd/idle_since" 2>/dev/null)"
  case "$since" in ''|*[!0-9]*) since="$now"; mkdir -p "$sd" 2>/dev/null; printf '%s' "$now" > "$sd/idle_since" 2>/dev/null ;; esac
  d=$(( now - since )); [ "$d" -lt 0 ] && d=0
  w="$base"
  if [ "$d" -gt "$after" ]; then
    w=$(( base * 2 ))
    d=$(( d - after ))
    while [ "$d" -ge "$step" ] && [ "$w" -lt "$max" ]; do w=$(( w * 2 )); d=$(( d - step )); done
  fi
  [ "$w" -gt "$max" ] && w="$max"
  echo "$w"
}
ovn_idle_clear() { rm -f "${1:-state}/idle_since" 2>/dev/null; return 0; }

ovn_skip_row_should_write() {
  local repo="${1:-none}" sd="${2:-state}" f now last
  [ "${OVN_SKIP_ROW_DEDUPE:-on}" = off ] && return 0
  f="$sd/skip_row_ts_${repo}"; now="$(date +%s)"
  last="$(cat "$f" 2>/dev/null)"; case "$last" in ''|*[!0-9]*) last=0 ;; esac
  if [ $((now - last)) -ge 3600 ]; then printf '%s' "$now" > "$f" 2>/dev/null; return 0; fi
  return 1
}
ovn_skip_row_reset() { rm -f "${2:-state}/skip_row_ts_${1:-none}" 2>/dev/null; return 0; }

ovn_exhausted_supply_kick() {
  local repo="${1:-}" sd="${2:-state}" od="${3:-.}"
  [ -n "$repo" ] || return 0
  [ -e "$sd/exhausted_since_${repo}" ] && return 0       # not the first exhausted pass for this repo
  mkdir -p "$sd" 2>/dev/null; date +%s > "$sd/exhausted_since_${repo}" 2>/dev/null
  [ "${OVN_EXHAUSTED_SUPPLY:-auto}" = off ] && return 0
  [ -f "$od/scripts/ovn_work_supply.py" ] || return 0
  # auto (default): launch only when the deployed supply script actually implements --on-exhausted (it then owns its 5-minute lock + rate limit). A supply script that
  # ignores the flag would run a normal pass that can overlap the :07/:37 cron run and rewrite backlog/state files non-atomically. OVN_EXHAUSTED_SUPPLY=on forces.
  if [ "${OVN_EXHAUSTED_SUPPLY:-auto}" != on ] && ! grep -qF -- '--on-exhausted' "$od/scripts/ovn_work_supply.py" 2>/dev/null; then return 0; fi
  mkdir -p "$od/logs" 2>/dev/null
  ( python3 "$od/scripts/ovn_work_supply.py" "$repo" --on-exhausted >> "$od/logs/work_supply.log" 2>&1 < /dev/null 200>&- & ) 2>/dev/null
  return 0
}
ovn_exhausted_clear() { rm -f "${2:-state}/exhausted_since_${1:-none}" 2>/dev/null; return 0; }

# =====================================================================================================================================================
# QWEN EXPLORER HOOK (2026-10-13, package n3-qwen-research): the event-driven twin of ovn_exhausted_supply_kick.
# When a lane reports skip(exhausted) (or is low on work: doable <= 3 and its backlog empty) the queue loop starts scripts/ovn_qwen_explore.py <repo> in the background:
# the local Qwen reads the repo, proposes mechanically verified [ready] roadmap features, and chains planner + refill itself. NO cron: the loop's own pass is the trigger.
#   ovn_qwen_explore_kick <repo> <state_dir> <ovn_dir> [exhausted|low]
#     CHEAP GATES FIRST, so an idle lane does not fork a process every pass (a lane re-reports skip(exhausted) every ~20-60 s):
#       OVN_QWEN_EXPLORE=off kill switch | script not deployed | state/PAUSED | state/qwen_explore/next_<repo> (epoch the explorer itself writes: cooldown after a productive /
#       empty pass, daily cap, self-throttle pause, GPU-busy deferral) | the global one-explorer-at-a-time lock is held | OVN_QE_READY_CAP (default 4) [ready] features already queued |
#       'low' mode only: the repo's backlog still has pullable T-items.
#     Launch: nohup + nice -n 15, run.lock's fd 200 closed for the child, stdout/stderr to logs/qwen_explore.stdout, never blocking, always rc 0. The kick stamps next_<repo> =
#     now + OVN_QE_DEBOUNCE_S (300) so a second pass cannot double-launch while the first is still running; the explorer overwrites it when it finishes.
#   ovn_qwen_explore_wait <state_dir> [max_s] [lanes_seen] [lanes_idle]
#     The unit is KillMode=control-group and run_overnight.sh exits after every pass, so a still-running explorer would be killed when the pass ends. Called at the very end of the
#     pass: while an explorer holds the global lock (or was launched < 15 s ago) wait (OVN_QE_WAIT_STEP_S, default 5 s steps, at most OVN_QE_WAIT_S, default 600) so it can finish; its supply_kick wakes nothing
#     here, the next pass simply finds the work. Returns at once when nothing runs. DELAY: a long wait only when every lane is idle (nobody to delay); when some lane did real work this pass
#     (lanes_idle < lanes_seen) the wait is capped at OVN_QE_WAIT_BUSY_S (default 90) because the other lanes' next pass waits for it.
# =====================================================================================================================================================
# K6 (2026-11-03, next.json F6): the explorer is queue-hook driven, not a cron. Its python pass logs EVERY pass (also skip-*), but the cheap shell gates below return before forking it, so a gated
# explorer left logs/qwen_explore.log silent for 15 h and 'gated by design' looked like 'dead'. Each gated repo now writes ONE line per OVN_QE_BEAT_S (default 1800 s) saying which gate held it.
# The line has no lens=/result= fields (ovn_supply_report.parse_qwen_log ignores it). OVN_QE_GATE_BEAT=off disables. Never fails, never prints.
ovn_qe_gate_beat() {   # $1 od  $2 qd  $3 repo  $4 reason
  [ "${OVN_QE_GATE_BEAT:-on}" = off ] && return 0
  local f="$2/gate_beat_$3" now last
  now="$(date +%s 2>/dev/null)"; last="$(cat "$f" 2>/dev/null)"
  case "$now" in ''|*[!0-9]*) return 0 ;; esac
  case "$last" in ''|*[!0-9]*) last=0 ;; esac
  [ $((now - last)) -lt "${OVN_QE_BEAT_S:-1800}" ] && return 0
  mkdir -p "$2" "$1/logs" 2>/dev/null || return 0
  printf '%s\n' "$now" > "$f" 2>/dev/null || return 0
  { printf '%s %s gate-skip: %s (explorer idle by design; one heartbeat per %ss)\n' "$(date '+%F %T' 2>/dev/null)" "$3" "$4" "${OVN_QE_BEAT_S:-1800}" >> "$1/logs/qwen_explore.log"; } 2>/dev/null
  return 0
}

ovn_qwen_explore_kick() {
  local repo="${1:-}" sd="${2:-state}" od="${3:-.}" mode="${4:-exhausted}" qd now nxt rdy backlog_open
  [ -n "$repo" ] || return 0
  [ "${OVN_QWEN_EXPLORE:-on}" = off ] && return 0
  [ -f "$od/scripts/ovn_qwen_explore.py" ] || return 0
  qd="$sd/qwen_explore"; now="$(date +%s)"
  [ -e "$sd/PAUSED" ] && { ovn_qe_gate_beat "$od" "$qd" "$repo" "queue paused"; return 0; }
  nxt="$(cat "$qd/next_${repo}" 2>/dev/null)"; case "$nxt" in ''|*[!0-9]*) nxt=0 ;; esac
  [ "$now" -lt "$nxt" ] && { ovn_qe_gate_beat "$od" "$qd" "$repo" "next pass in $((nxt - now))s"; return 0; }
  if [ -e "$qd/lock_global" ] && type -P flock >/dev/null 2>&1 && ! ( flock -n 9 ) 9>"$qd/lock_global" 2>/dev/null; then ovn_qe_gate_beat "$od" "$qd" "$repo" "another explorer pass holds the lock"; return 0; fi
  rdy="$(grep -cE '^- \[ \] \[P[1-4]\] \[ready\]' "$od/roadmap/$repo.md" 2>/dev/null)"; case "$rdy" in ''|*[!0-9]*) rdy=0 ;; esac
  [ "$rdy" -ge "${OVN_QE_READY_CAP:-4}" ] && { ovn_qe_gate_beat "$od" "$qd" "$repo" "$rdy [ready] features already queued"; return 0; }
  if [ "$mode" = low ]; then
    backlog_open="$(grep -cE '^- \[ \] \[T[1-5]\]' "$od/backlog/$repo.md" 2>/dev/null)"; case "$backlog_open" in ''|*[!0-9]*) backlog_open=0 ;; esac
    [ "$backlog_open" -gt 0 ] && { ovn_qe_gate_beat "$od" "$qd" "$repo" "$backlog_open open backlog item(s) (low-supply kick waits for an empty backlog)"; return 0; }
  fi
  mkdir -p "$qd" "$od/logs" 2>/dev/null
  printf '%s\n' "$(( now + ${OVN_QE_DEBOUNCE_S:-300} ))" > "$qd/next_${repo}" 2>/dev/null
  printf '%s\n' "$now" > "$qd/launching_${repo}" 2>/dev/null
  ( cd "$od" 2>/dev/null; nohup nice -n 15 python3 "$od/scripts/ovn_qwen_explore.py" "$repo" --from-queue 200>&- < /dev/null >> "$od/logs/qwen_explore.stdout" 2>&1 & ) 2>/dev/null
  return 0
}

ovn_qwen_explore_wait() {
  local sd="${1:-state}" max="${2:-${OVN_QE_WAIT_S:-600}}" seen="${3:-0}" idle="${4:-0}" step="${OVN_QE_WAIT_STEP_S:-5}" waited=0 qd="${1:-state}/qwen_explore" running f now ts
  [ "${OVN_QWEN_EXPLORE:-on}" = off ] && return 0
  case "$max" in ''|*[!0-9]*) max=600 ;; esac
  # [lanes_seen lanes_idle]: when some lane did REAL work this pass (idle < seen) every other lane's next pass waits for us, so the wait is short (OVN_QE_WAIT_BUSY_S, default 90): the explorer has
  # had the whole pass already, and one that is still running is killed with the pass (its accepted items are committed and its ledger written before the planner/refill chain - the chain is resumable).
  # All lanes idle (nobody to delay): the long wait (OVN_QE_WAIT_S / arg 2).
  case "$seen$idle" in *[!0-9]*) seen=0; idle=0 ;; esac
  if [ "$seen" -gt "$idle" ] && [ "$max" -gt "${OVN_QE_WAIT_BUSY_S:-90}" ]; then max="${OVN_QE_WAIT_BUSY_S:-90}"; fi
  case "$step" in ''|*[!0-9]*|0) step=5 ;; esac
  type -P flock >/dev/null 2>&1 || return 0
  while [ "$waited" -lt "$max" ]; do
    running=0; now="$(date +%s)"
    if [ -e "$qd/lock_global" ] && ! ( flock -n 9 ) 9>"$qd/lock_global" 2>/dev/null; then running=1; fi
    if [ "$running" = 0 ]; then
      for f in "$qd"/launching_*; do
        [ -f "$f" ] || continue
        ts="$(cat "$f" 2>/dev/null)"; case "$ts" in ''|*[!0-9]*) continue ;; esac
        [ $((now - ts)) -lt 15 ] && running=1
      done
    fi
    [ "$running" = 0 ] && return 0
    sleep "$step"; waited=$((waited + step))
  done
  return 0
}

# --- 2026-10-10 (package docexec; analysis[6] BX-01 / analysis[0] F4) ---------------------------------------------------------------------------------
# WHY the shadow evidence never existed (reproduced in a scratch clone): the hook DID log '--- DOC-EXECUTOR (shadow): would apply ---' into the cycle's task log, but
# (1) run_overnight.sh launches the scout with `> "$task_log"` (truncate) AFTER the executor block, erasing every line this hook (and the delete executor) wrote earlier in
# the cycle; (2) a lane with no doable item (every open doc gap parked 'AUTO-SKIP after 2 credit refusals') returns skip(exhausted) BEFORE the block, and the block only ever
# looked at doable lines, so parked gaps were never offered to the executor; (3) only the top item is offered. Fix: every hook verdict is ALSO appended, never truncated, to
#   $OVN_EXECUTOR_LOG (default <ovn_dir>/state/executor_shadow.log), one TSV row:  ts_utc  repo  kind  mode  verdict  item_hash  detail  cycle_dir
# (verdicts: would-apply | skip | applied | fail | no-candidate, kind doc|ruff, plus kind doc-postcheck rows ok|flag from ovn_doc_postcheck_gate). Read it with
# scripts/ovn_executor_ctl.py summary|readiness. The mode (off|shadow|on, default shadow) comes from OVN_DOC_EXECUTOR / OVN_RUFF_EXECUTOR when set, else from
# <ovn_dir>/state/executor_mode (lines `kind=mode` or `kind:repo=mode`, written by ovn_executor_ctl.py enable|disable; most specific line wins), else shadow.
ovn_executor_mode() {  # <doc|ruff> <ovn_dir> <repo_dir> -> off|shadow|on
  local kind="${1:-doc}" od="${2:-}" rd="${3:-.}" var m="" repo
  case "$kind" in doc) var=OVN_DOC_EXECUTOR ;; ruff) var=OVN_RUFF_EXECUTOR ;; move) var=OVN_MOVE_EXECUTOR ;; *) var="" ;; esac
  [ -n "$var" ] && m="${!var:-}"
  if [ -z "$m" ] && [ -f "$od/state/executor_mode" ]; then
    repo="$(basename "$rd")"
    m="$(awk -F= -v k="$kind" -v r="$repo" '
      { gsub(/[ \t\r]/, "") }
      $0 ~ /^#/ || NF < 2 { next }
      $1 == k ":" r { spec = $2 }
      $1 == k       { gen = $2 }
      END { if (spec != "") print spec; else if (gen != "") print gen }' "$od/state/executor_mode" 2>/dev/null)"
  fi
  case "$m" in off|shadow|on) printf '%s' "$m" ;; *) printf 'shadow' ;; esac
}

ovn_executor_log() {  # <ovn_dir> <repo_dir> <kind> <mode> <verdict> <item_hash> <detail> [task_log]
  local od="${1:-}" rd="${2:-.}" log tl="${8:-}" cyc="-" d
  [ "${OVN_EXECUTOR_LOG_OFF:-0}" = 1 ] && return 0
  log="${OVN_EXECUTOR_LOG:-$od/state/executor_shadow.log}"
  case "$tl" in */*) cyc="$(basename "$(dirname "$tl")")" ;; esac
  d="$(printf '%s' "${7:-}" | tr '\t\r\n' '   ' | cut -c1-300)"
  mkdir -p "$(dirname "$log")" 2>/dev/null
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(basename "$rd")" "${3:-?}" "${4:-?}" "${5:-?}" "${6:--}" "$d" "$cyc" >> "$log" 2>/dev/null
  # bounded: keep the newest 20000 rows once the file passes 4 MB (one writer at a time - the fleet lane runs under run.lock)
  if [ "$(wc -c < "$log" 2>/dev/null | tr -d ' ')" -gt 4194304 ] 2>/dev/null; then tail -n 20000 "$log" > "$log.tmp.$$" 2>/dev/null && mv -f "$log.tmp.$$" "$log" 2>/dev/null; fi
  return 0
}

# ovn_parked_idle_should_log <state_dir> <repo> <count>: the shadow 'parked-idle' breadcrumb used to be written on EVERY idle pass (656 identical rows in 2 days). rc 0 = write it:
# the count changed since the last breadcrumb for this repo, or OVN_PARKED_IDLE_DEDUPE_S (default 3600) passed. state/parked_idle_<repo> holds 'epoch count'.
# OVN_PARKED_IDLE_DEDUPE=off writes every row (old behaviour). Never fails the caller.
ovn_parked_idle_should_log() {
  local sd="${1:-state}" repo="${2:-none}" n="${3:-0}" f now last lastn win
  [ "${OVN_PARKED_IDLE_DEDUPE:-on}" = off ] && return 0
  win="${OVN_PARKED_IDLE_DEDUPE_S:-3600}"; case "$win" in ''|*[!0-9]*) win=3600 ;; esac
  f="$sd/parked_idle_${repo}"; now="$(date +%s)"
  { read -r last lastn < "$f"; } 2>/dev/null || { last=0; lastn=""; }
  case "$last" in ''|*[!0-9]*) last=0 ;; esac
  if [ "$lastn" != "$n" ] || [ $((now - last)) -ge "$win" ]; then mkdir -p "$sd" 2>/dev/null; printf '%s %s\n' "$now" "$n" > "$f" 2>/dev/null; return 0; fi
  return 1
}

# _ovn_doc_shadow_check_parked <od> <rd> <script> <prog> <ere>: SHADOW evidence for parked gaps (2026-10-10, docexec round 2). A lane whose only open doc items are parked never
# reaches ovn_executor_hook, so without this the would-apply rate (and the readiness gates) would depend entirely on operator-run `rehearse`. Runs the executor's read-only `check`
# over up to OVN_DOC_SHADOW_PARKED_MAX (default 5) parked lines per call that have no shadow would-apply/skip row yet (so successive idle cycles walk the whole list and the log does
# not fill with repeats) and logs would-apply|skip rows with mode=shadow. `check` never edits anything. OVN_DOC_SHADOW_PARKED_MAX=0 disables.
_ovn_doc_shadow_check_parked() {
  local od="$1" rd="$2" script="$3" prog="$4" ere="$5" max="${OVN_DOC_SHADOW_PARKED_MAX:-5}" log line h out done_n=0 tab
  tab="$(printf '\t')"
  case "$max" in ''|*[!0-9]*) max=5 ;; esac
  [ "$max" -gt 0 ] || return 0
  log="${OVN_EXECUTOR_LOG:-$od/state/executor_shadow.log}"
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    [ "$done_n" -lt "$max" ] || break
    h="$(ovn_item_hash "$line" 2>/dev/null)"; [ -n "$h" ] || continue
    [ -e "$od/state/exec_failed/$h" ] && continue
    if [ -f "$log" ] && grep -aqE "^[^${tab}]*${tab}$(basename "$rd")${tab}doc${tab}shadow${tab}(would-apply|skip)${tab}${h}${tab}" "$log" 2>/dev/null; then continue; fi
    # a check that keeps printing nothing (60s timeout every idle cycle) is retried at most 3 times, so a persistently crashing item cannot eat 60s of every idle cycle
    if [ -f "$log" ] && [ "$(grep -acE "^[^${tab}]*${tab}$(basename "$rd")${tab}doc${tab}shadow${tab}check-empty${tab}${h}${tab}" "$log" 2>/dev/null)" -ge 3 ] 2>/dev/null; then continue; fi
    out="$(cd "$rd" && timeout 60 python3 "$script" check "$rd" "$line" 2>/dev/null)"
    done_n=$((done_n + 1))
    case "$out" in
      OK*) ovn_executor_log "$od" "$rd" doc shadow would-apply "$h" "$(printf '%s' "$out" | cut -f2) (parked gap)" "" ;;
      # empty output (60s timeout / crash) is inconclusive: a distinct verdict the would-apply|skip dedupe above ignores, so the item is re-checked on a later idle cycle
      # instead of a transient failure standing as its permanent shadow 'skip'
      '') ovn_executor_log "$od" "$rd" doc shadow check-empty "$h" "check printed nothing (timeout or crash) (parked gap)" "" ;;
      *) ovn_executor_log "$od" "$rd" doc shadow skip "$h" "${out#SKIP${tab}} (parked gap)" "" ;;
    esac
  done <<< "$(grep -E '^- \[ \] ' "$prog" 2>/dev/null | grep -F 'supply:gd-missing-doc' | grep -E "$ere" | grep -vE 'HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]|\(retired-' | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}")"
  return 0
}

# ovn_doc_reroute_item <ovn_dir> <repo_dir> <task id>: prints the first open `supply:gd-missing-doc` line parked '[AUTO-SKIP after N credit refusals: ...]' (the model could
# not land it; ERE override OVN_DOC_REROUTE_ERE) that the doc executor's `check` accepts and that has no exec_failed marker. Prints nothing unless the doc executor mode for
# this repo is ON (shadow/off: behaviour is unchanged; shadow only logs `check` evidence rows), the lane is an ongoing-* lane and OVN_DOC_REROUTE != off.
# The runner calls it ONLY when the lane has no doable item (re-route is idle-only: while doable items exist the normal path serves them). The runner uses it (a) to not skip(exhausted) a lane whose
# only open items are such parked doc gaps and (b) as the DOC-EXECUTOR block's candidate when no doable item exists.
ovn_doc_reroute_item() {
  local od="${1:-}" rd="${2:-.}" id="${3:-}" script prog line h out ere m n
  [ "${OVN_DOC_REROUTE:-on}" = off ] && return 0
  case "$id" in ongoing-*) ;; *) return 0 ;; esac
  script="$od/scripts/ovn_doc_executor.py"; prog="$rd/OVERNIGHT_PROGRESS.md"
  [ -f "$script" ] && [ -f "$prog" ] || return 0
  ere="${OVN_DOC_REROUTE_ERE:-\[AUTO-SKIP after [0-9]+ credit refusals}"
  m="$(ovn_executor_mode doc "$od" "$rd")"
  if [ "$m" != on ]; then   # shadow: breadcrumbs + `check`-only evidence (never edits); off: silent. Behaviour is unchanged either way.
    if [ "$m" = shadow ]; then
      n="$(grep -E '^- \[ \] ' "$prog" 2>/dev/null | grep -F 'supply:gd-missing-doc' | grep -E "$ere" | grep -vE 'HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]|\(retired-' | grep -vcE "${OVN_PARKED_CS_ERE:-BLOCKED}")"
      if [ "${n:-0}" -gt 0 ] 2>/dev/null; then
        if ovn_parked_idle_should_log "$od/state" "$(basename "$rd")" "$n"; then   # 2026-10-13 (P9): one breadcrumb per repo per hour (or when the count changes), not one per idle pass
          ovn_executor_log "$od" "$rd" doc shadow parked-idle - "${n} parked gd-missing-doc gap(s) idle; they re-route to the executor only when mode=on" ""
        fi
        _ovn_doc_shadow_check_parked "$od" "$rd" "$script" "$prog" "$ere"
      fi
    fi
    return 0
  fi
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    h="$(ovn_item_hash "$line" 2>/dev/null)"; [ -n "$h" ] || continue
    [ -e "$od/state/exec_failed/$h" ] && continue
    out="$(cd "$rd" && timeout 60 python3 "$script" check "$rd" "$line" 2>/dev/null)"
    case "$out" in OK*) printf '%s' "$line"; return 0 ;; esac
  done <<< "$(grep -E '^- \[ \] ' "$prog" 2>/dev/null | grep -F 'supply:gd-missing-doc' | grep -E "$ere" | grep -vE 'HUMAN-ONLY|human/|HARD FILE BAN|\[CLAUDE\]|\(retired-' | grep -vE "${OVN_PARKED_CS_ERE:-BLOCKED}")"
  return 0
}

# ovn_doc_postcheck_gate <before_sha> <task_log> [id]: BX-01 net-diff post-check (scripts/ovn_doc_postcheck.py) for a model-written `supply:gd-missing-doc` cycle.
# OVN_DOC_POSTCHECK=off|shadow|enforce (default SHADOW). shadow: log '[doc-postcheck]' + a doc-postcheck row in executor_shadow.log and set OVN_DPC_TAG='[doc-postcheck]' (the runner
# appends it to the push status so flagged landings are countable); enforce: reset the tree to BEFORE and OVN_FXI_STATUS='no-op(doc-postcheck)' (rc 1). rc 0 = keep.
# shellcheck disable=SC2034  # OVN_DPC_TAG / OVN_FXI_STATUS / OVN_FXI_TEXT are the gate's result channel to run_overnight.sh
OVN_DPC_TAG=""
ovn_doc_postcheck_gate() {
  local before="${1:-}" tl="${2:-}" id="${3:-doc-postcheck}" mode="${OVN_DOC_POSTCHECK:-shadow}" bin item text out code detail h od
  OVN_DPC_TAG=""; OVN_FXI_STATUS=""; OVN_FXI_TEXT=""
  case "$mode" in off) return 0 ;; shadow|enforce) ;; *) mode=shadow ;; esac
  od="${SCRIPT_DIR:-$(cd "$_OVN_LF_DIR/.." 2>/dev/null && pwd)}"
  bin="${OVN_DOC_POSTCHECK_BIN:-$_OVN_LF_DIR/ovn_doc_postcheck.py}"
  [ -f "$bin" ] && [ -n "$before" ] || return 0
  # cheap early exit (this gate runs every cycle of every repo): gd-missing-doc items exist only in repos that track GDScript, so a repo with no tracked *.gd cannot have one.
  # (Deliberately NOT "the diff touches no .gd": a wrong-file commit credited for a gd-missing-doc item is exactly the no-net-doc case the gate must still catch.)
  [ -n "$(git ls-files -- '*.gd' 2>/dev/null | head -n 1)" ] || return 0
  item="$(ovn_fixup_item_line "$before" "$tl")"
  [ -n "$item" ] || return 0
  text="${item#*:}"
  case "$text" in *supply:gd-missing-doc*) ;; *) return 0 ;; esac
  out="$(timeout 60 python3 "$bin" check "$PWD" "$before" HEAD "$text" 2>>"${tl:-/dev/null}")"
  h="$(ovn_item_hash "$text" 2>/dev/null)"
  case "$out" in
    OK*) ovn_executor_log "$od" "$PWD" doc-postcheck "$mode" ok "$h" "$(printf '%s' "$out" | cut -f2,3 | tr '\t' ' ')" "$tl"; return 0 ;;
    FLAG*) ;;
    *) return 0 ;;
  esac
  code="$(printf '%s' "$out" | cut -f2)"; detail="$(printf '%s' "$out" | cut -f3)"
  OVN_FXI_TEXT="doc item net diff: ${code} (${detail:0:200})"
  _ovn_fxi_log "$tl" "[doc-postcheck] (mode=${mode}) ${OVN_FXI_TEXT}"
  _ovn_fxi_alert info "$id" "[doc-postcheck] ${OVN_FXI_TEXT} (mode=${mode})"
  ovn_executor_log "$od" "$PWD" doc-postcheck "$mode" flag "$h" "${code}: ${detail}" "$tl"
  if [ "$mode" = enforce ]; then
    _ovn_fxi_log "$tl" "doc-postcheck: ${OVN_FXI_TEXT}; resetting to ${before:0:12}"
    _ovn_fxi_reset "$before"; OVN_FXI_STATUS="no-op(doc-postcheck)"; return 1
  fi
  OVN_DPC_TAG="[doc-postcheck]"
  return 0
}

# =====================================================================================================================================================
# DETERMINISTIC EXECUTOR HOOKS (2026-10-09, harness-credit-integrity item 12) - contract only; the executors themselves are built elsewhere
# (scripts/ovn_doc_executor.py by package supply-v2, scripts/ovn_ruff_fix_executor.py by xlite-godot-lane). Beside the DELETE-EXECUTOR block run_overnight.sh calls
#   ovn_executor_hook <doc|ruff> <ovn_dir> <repo_dir> <item line> <branch> <task_log> <before_sha>
# for the ongoing-* lanes. Contract of an executor script X (X = scripts/ovn_doc_executor.py | scripts/ovn_ruff_fix_executor.py):
#   python3 X check <repo_dir> "<item line>"   prints  OK<TAB><files>  |  SKIP<TAB><why>
#   python3 X apply <repo_dir> "<item line>"   edits the WORKING TREE ONLY (no commit); prints  APPLIED<TAB><files><TAB><summary>  |  FAIL<TAB><why>; leaves the tree clean on FAIL
# The hook: git add the declared files, commit 'chore(supply): <kind> via deterministic executor', run_repo_verification, run the item's OWN VERIFY via shadow_check
# (it must PASS), credit the item like DELETE-EXECUTOR, push with the same rebase-retry and print 'pushed(tests:pass) <kind>-executor' (rc 0). ANY failure resets to
# BEFORE_SHA, remembers the item in <ovn_dir>/state/exec_failed/<hash> (a verification that could not run ('skip') is not remembered) and returns rc 1 = fall through to
# the normal model path. A commit that stages anything beyond the declared files is a failure too.
# Mode: OVN_DOC_EXECUTOR / OVN_RUFF_EXECUTOR = off | shadow | on, default SHADOW (run `check` only and log 'would apply: <files>'; never edits anything).
# A missing executor script is skipped silently. Needs run_repo_verification (runner) and shadow_check (lib_verify_clause.sh); without them the hook does nothing.
# =====================================================================================================================================================
ovn_executor_hook() {
  local kind="${1:-}" od="${2:-}" rd="${3:-.}" item="${4:-}" branch="${5:-}" tl="${6:-/dev/null}" before="${7:-}"
  local script modevar mode hash failed out act files summary v ln staged f extra okc PROG SHADOW_LOG _REPO_LABEL
  case "$kind" in
    doc)  script="$od/scripts/ovn_doc_executor.py";      modevar=OVN_DOC_EXECUTOR ;;
    ruff) script="$od/scripts/ovn_ruff_fix_executor.py"; modevar=OVN_RUFF_EXECUTOR ;;
    move) script="$od/scripts/ovn_move_executor.py";     modevar=OVN_MOVE_EXECUTOR ;;   # 2026-10-11 (delplan F8): SHADOW by default (ovn_executor_ctl.py does not know this kind: no `enable` flips it)
    *) return 1 ;;
  esac
  mode="$(ovn_executor_mode "$kind" "$od" "$rd")"            # env OVN_*_EXECUTOR, else state/executor_mode, else shadow
  [ "$mode" = off ] && return 1
  [ -f "$script" ] || return 1                               # absent executor: silent
  [ -n "$item" ] && [ -n "$before" ] || return 1
  hash="$(ovn_item_hash "$item" 2>/dev/null)"; [ -n "$hash" ] || return 1
  failed="$od/state/exec_failed/$hash"
  if [ -e "$failed" ]; then ovn_executor_log "$od" "$rd" "$kind" "$mode" skip "$hash" "previously failed (state/exec_failed marker)" "$tl"; return 1; fi   # tried (and failed) once already
  out="$(cd "$rd" && timeout 60 python3 "$script" check "$rd" "$item" 2>>"$tl")"
  case "$out" in
    OK*) files="$(printf '%s' "$out" | cut -f2)" ;;
    *) [ -n "$out" ] && echo "--- ${kind}-executor: ${out#SKIP	} ---" >> "$tl"
       # 2026-10-11 (docexec round 3): (a) empty output (timeout/crash) is INCONCLUSIVE - logged as 'check-empty', never as a 'skip' that would stand as the item's permanent verdict;
       # (b) the executor declining a NON-doc top item ('not a gd-missing-doc supply item') is the normal case on every mixed lane, not evidence about a doc gap: no row (it would
       # also dilute the would-apply share and bloat the log; the cycle's no-candidate/would-apply rows still show what was offered)
       if [ -z "$out" ]; then ovn_executor_log "$od" "$rd" "$kind" "$mode" check-empty "$hash" "check printed nothing (timeout or crash)" "$tl"
       elif [ "$kind" = doc ] && case "$out" in *"not a gd-missing-doc supply item"*) true ;; *) false ;; esac; then :
       elif [ "$kind" = move ] && case "$out" in *"not a move/rename item"*|*"disabled or usage"*) true ;; *) false ;; esac; then :   # the normal case on every non-move top item
       else ovn_executor_log "$od" "$rd" "$kind" "$mode" skip "$hash" "${out#SKIP	}" "$tl"; fi
       return 1 ;;
  esac
  if [ "$mode" = shadow ]; then
    echo "--- ${kind^^}-EXECUTOR (shadow): would apply: ${files} ---" >> "$tl"
    ovn_executor_log "$od" "$rd" "$kind" "$mode" would-apply "$hash" "$files" "$tl"   # persistent: the scout's `> task_log` erases the line above later in the cycle
    return 1
  fi
  declare -F run_repo_verification >/dev/null 2>&1 && declare -F shadow_check >/dev/null 2>&1 || return 1
  _ex_fail() {  # reset to BEFORE_SHA, remember (unless the verification itself could not run), log why
    echo "--- ${kind^^}-EXECUTOR: $1 - reset, normal path continues ---" >> "$tl"
    ovn_executor_log "$od" "$rd" "$kind" "$mode" fail "$hash" "$1" "$tl"
    git -C "$rd" reset -q --hard "$before" >>"$tl" 2>&1; git -C "$rd" clean -fdq >>"$tl" 2>&1
    if [ "${2:-remember}" = remember ]; then mkdir -p "$od/state/exec_failed" 2>/dev/null; : > "$failed"; fi
    return 1
  }
  act="$(cd "$rd" && timeout 300 python3 "$script" apply "$rd" "$item" 2>>"$tl")"
  case "$act" in
    APPLIED*) files="$(printf '%s' "$act" | cut -f2)"; summary="$(printf '%s' "$act" | cut -f3)" ;;
    # a model/endpoint outage is transient: the item is not at fault, so do not poison it with an exec_failed marker (it is retried next cycle)
    *) case "$act" in *"model call failed"*) _ex_fail "apply failed (${act#FAIL	})" noremember ;; *) _ex_fail "apply failed (${act#FAIL	})" ;; esac; return 1 ;;
  esac
  [ -n "$files" ] || { _ex_fail "apply declared no files"; return 1; }
  # shellcheck disable=SC2086
  # 2026-10-11 (delplan F8): a declared path may be one a MOVE removed (neither in the worktree nor in the index: `git mv` already staged its removal), and `git add -- <such path>` aborts
  # the whole add ("pathspec did not match"): add only the declared paths that exist or are still tracked. Doc / ruff declare existing files, so for them this is the same single add.
  for f in $files; do
    if [ -e "$rd/$f" ] || git -C "$rd" ls-files --error-unmatch -- "$f" >/dev/null 2>&1; then git -C "$rd" add -- "$f" >>"$tl" 2>&1; fi
  done
  staged="$(git -C "$rd" diff --cached --name-only 2>/dev/null)"
  [ -n "$staged" ] || { _ex_fail "apply changed nothing"; return 1; }
  extra=""
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case " $files " in *" $f "*) ;; *) extra="$extra $f" ;; esac
  done <<< "$staged"
  [ -z "$extra" ] || { _ex_fail "staged files beyond the declared set:${extra}"; return 1; }
  # the working tree must hold nothing the executor did not declare (it would be swept into later commits or silently lost)
  [ -z "$(git -C "$rd" status --porcelain --untracked-files=no 2>/dev/null | grep -v '^A  \|^M  \|^D  \|^R  ')" ] || { _ex_fail "working tree has changes beyond the declared files"; return 1; }
  git -C "$rd" commit -q -m "chore(supply): ${kind} via deterministic executor" -m "${summary}" >>"$tl" 2>&1 || { _ex_fail "commit failed"; return 1; }
  v="$(cd "$rd" && run_repo_verification)"
  if [ "$v" != pass ]; then
    if [ "$v" = skip ]; then _ex_fail "verification=${v} (could not run; not remembered)" noremember; else _ex_fail "verification=${v} (not pass)"; fi
    return 1
  fi
  # the item's OWN VERIFY must pass (PASS only: an item that cannot be proven done is left to the normal path)
  PROG="$(mktemp 2>/dev/null)" || { _ex_fail "no temp file for the VERIFY check"; return 1; }
  printf '%s\n' "$item" > "$PROG"
  SHADOW_LOG="${OVN_VERIFY_SHADOW_LOG:-$od/state/verify_gate_shadow.log}"; mkdir -p "$(dirname "$SHADOW_LOG")" 2>/dev/null
  _REPO_LABEL="$(basename "$rd")"
  ( cd "$rd" && shadow_check 1; echo "$_LAST_VERIFY_RESULT" > "$PROG.res" )
  okc="$(cat "$PROG.res" 2>/dev/null)"; rm -f "$PROG" "$PROG.res"
  [ "$okc" = PASS ] || { _ex_fail "the item's own VERIFY did not pass (${okc:-no verdict})"; return 1; }
  ln="$(grep -nF -- "$item" "$rd/OVERNIGHT_PROGRESS.md" 2>/dev/null | head -1 | cut -d: -f1)"
  if [ -n "$ln" ]; then
    _ovn_sed_i "${ln}s/^- \[ \] /- [x] (${kind} via deterministic executor, verified) /" "$rd/OVERNIGHT_PROGRESS.md"
    git -C "$rd" add OVERNIGHT_PROGRESS.md
    git -C "$rd" commit -q -m "chore(queue): credit deterministic ${kind} change (${files})" -- OVERNIGHT_PROGRESS.md >>"$tl" 2>&1
  fi
  if timeout 30 git -C "$rd" push origin "$branch" --quiet 2>>"$tl" || { timeout 30 git -C "$rd" pull --rebase origin "$branch" >>"$tl" 2>&1 && timeout 30 git -C "$rd" push origin "$branch" --quiet 2>>"$tl"; }; then
    echo "--- ${kind^^}-EXECUTOR: verified green and pushed ---" >> "$tl"
    ovn_executor_log "$od" "$rd" "$kind" "$mode" applied "$hash" "${files}: ${summary}" "$tl"
    echo "pushed(tests:pass) ${kind}-executor"
    return 0
  fi
  git -C "$rd" rebase --abort >/dev/null 2>&1 || true
  _ex_fail "push failed after rebase-retry"
  return 1
}

# =====================================================================================================================================================
# 2026-10-18 (xlite reverted(build-break) x2, 21:32Z / 22:04Z): the BUILD-GATE fix-up "restored" a deleted GDScript function and aider's udiff applied the
# restore hunk at TWO places (get_phase_name defined at line 61 AND line 146 of turn_manager.gd: reverted commit 0551207). A duplicate function name is a
# compile error, so the re-verify failed on "Could not resolve class TurnManager", the cycle was reverted after ~45 min of GUT runs, and the same item was
# retried (it only landed on the 3rd attempt). run_overnight.sh already de-duplicates byte-identical re-added definitions after the MAIN aider call, but
# never after a FIX-UP call - the one aider call that is told to "restore" code and so is the most likely to repeat a block.
#   ovn_fixup_dedupe_defs <from_sha>      (cwd = the repo; <from_sha> = the sha before the fix-up commit)
#     runs dedupe_gd_duplicate_functions.py / dedupe_python_duplicate_defs.py over every .gd / .py file changed in <from_sha>..HEAD and commits what they
#     removed as ONE commit. Only byte-identical later copies are removed (the scripts' own contract). Prints one line per changed file to stdout; rc 0 always;
#     never leaves a dirty index. OVN_FIXUP_DEDUPE=off disables it.
# =====================================================================================================================================================
# q-mon-fixes (2026-11-23): billwatch 858e1492 "fix: auto-remove duplicate Python class/function definition(s)" added a 0-BYTE tests/test_notification_preview.py.
#   ovn_dedupe_is_change <dedupe stdout> <file>   rc 0 only when the dedupe script answered "removed duplicate(s): ..." AND the file is non-empty on disk (an empty answer from a
#     timeout/crash, or an empty file, is never a change worth staging).
#   ovn_empty_test_files_added <from_sha> <to_sha> prints every test-shaped file the range ADDED with size 0 (an empty __init__.py / conftest is legitimate and never listed).
ovn_dedupe_is_change() {
  case "${1:-}" in "removed duplicate"*) ;; *) return 1;; esac
  [ -s "${2:-/nonexistent}" ]
}
ovn_empty_test_files_added() {
  local from="$1" to="${2:-HEAD}" f sz
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$f" in
      */test_*.py|test_*.py|*_test.py|*.test.ts|*.test.tsx|*.test.js|*.test.jsx|*.spec.ts|*.spec.tsx|*.spec.js|*_test.go|*Test.java|*Tests.swift|test_*.gd|*/test_*.gd) ;;
      *) continue;;
    esac
    sz="$(git cat-file -s "$to:$f" 2>/dev/null)" || continue
    [ "$sz" = 0 ] && echo "$f"
  done < <(git diff --name-only -z --diff-filter=A "$from" "$to" 2>/dev/null | tr '\0' '\n')   # -z: non-ASCII names are C-quoted otherwise and silently skipped
  return 0
}

# q-stage-budget (2026-11-29): the twin of ovn_empty_test_files_added for a test file that existed (size > 0 at <from>) and was MODIFIED down to 0 bytes at <to> (a whole-file edit that wrote nothing). Prints the paths.
# 45-day replay over origin/overnight/feature of 7 clones (about 20k commits): 0 such commits (25 0-byte ADDS, 0 modify-to-empty) - the detector is a shadow tripwire with no corpus hit, no false positive.
ovn_truncated_test_files() {
  local from="$1" to="${2:-HEAD}" f sz osz
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$f" in
      */test_*.py|test_*.py|*_test.py|*.test.ts|*.test.tsx|*.test.js|*.test.jsx|*.spec.ts|*.spec.tsx|*.spec.js|*_test.go|*Test.java|*Tests.swift|test_*.gd|*/test_*.gd) ;;
      *) continue;;
    esac
    sz="$(git cat-file -s "$to:$f" 2>/dev/null)" || continue
    [ "$sz" = 0 ] || continue
    osz="$(git cat-file -s "$from:$f" 2>/dev/null)" || continue
    [ "${osz:-0}" -gt 0 ] && echo "$f"
  done < <(git diff --name-only -z --diff-filter=M "$from" "$to" 2>/dev/null | tr '\0' '\n')
  return 0
}

ovn_fixup_dedupe_defs() {
  local from="${1:-}" od f out ext py changed=0 files=()
  [ "${OVN_FIXUP_DEDUPE:-on}" = off ] && return 0
  [ -n "$from" ] || return 0
  od="${SCRIPT_DIR:-$(cd "$_OVN_LF_DIR/.." 2>/dev/null && pwd)}"
  while IFS= read -r f; do
    [ -n "$f" ] && [ -f "$f" ] || continue
    case "$f" in *.gd) py="$od/dedupe_gd_duplicate_functions.py";; *.py) py="$od/dedupe_python_duplicate_defs.py";; *) continue;; esac
    [ -f "$py" ] || continue
    out="$(ovn_hto 60 dedupe python3 "$py" "$f" 2>/dev/null)"
    if ovn_dedupe_is_change "$out" "$f"; then
      echo "${f}: ${out}"
      git add -- "$f" >/dev/null 2>&1 && { changed=1; files+=("$f"); }
    fi
  done < <(git diff --name-only --diff-filter=AM "$from" HEAD -- '*.gd' '*.py' 2>/dev/null)
  if [ "$changed" = 1 ] && ! git diff --cached --quiet -- "${files[@]}" 2>/dev/null; then
    # commit BY PATHSPEC: a bare commit also swept anything already staged (q-mon-fixes, the 0-byte test file)
    git commit -q -m "fix: auto-remove duplicate definition(s) a fix-up introduced" -- "${files[@]}" >/dev/null 2>&1 || git reset -q -- "${files[@]}" >/dev/null 2>&1
  fi
  return 0
}

# ovn_aider_commit_rescue <head sha before the aider call> <task_log> <log byte offset before the call> <commit message>
# 2026-10-20 (xlite 20261020-181928): aider 0.86.2 crashes while COMMITTING some applied udiff hunks ("unsupported operand type(s) for +: 'NoneType' and 'str'" / "Unable to commit: unsupported
# operand type(s) for /: 'PosixPath' and 'NoneType'"). The edit is already on disk, HEAD did not move, and the caller read that as '--- fix-up made no change ---', throwing away a correct
# repair (6 task logs in 4 days; the xlite build-break revert). If - and only if - HEAD is unchanged, the log written since the offset carries that crash signature, and tracked files are modified, commit
# the TRACKED changes (git commit -a: never untracked files, never `git add -A`) so the normal re-verify + integrity gates judge the repair. rc 0 = rescued (new HEAD committed), rc 1 = nothing to do.
# Without the signature nothing happens, so an honest no-op fix-up is unchanged. OVN_AIDER_COMMIT_RESCUE=off disables.
ovn_aider_commit_rescue() {
  local before="$1" log="$2" off="${3:-0}" msg="${4:-fix: aider fix-up (commit rescued)}"
  [ "${OVN_AIDER_COMMIT_RESCUE:-on}" = off ] && return 1
  [ "$(git rev-parse HEAD 2>/dev/null)" = "$before" ] || return 1
  [ -f "$log" ] || return 1
  tail -c +"$((off + 1))" "$log" 2>/dev/null | grep -qE "Unable to commit: |unsupported operand type\(s\) for \+: 'NoneType' and 'str'" || return 1
  git diff --quiet 2>/dev/null && return 1
  git commit -a -q -m "$msg" >/dev/null 2>&1 || return 1
  [ "$(git rev-parse HEAD 2>/dev/null)" != "$before" ] || return 1
  echo "--- aider-crash: commit crashed after applying the edit; rescued the tracked changes as $(git rev-parse --short HEAD) ---" >> "$log"
  return 0
}
