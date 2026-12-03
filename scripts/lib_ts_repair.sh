#!/usr/bin/env bash
# scripts/lib_ts_repair.sh - bounded REPAIR ATTEMPT for a ts-regression revert (q-gate-diag, 2026-12-01). Sourced by run_overnight.sh at the TS-RATCHET block.
#
# Why: the TS ratchet reverted 30 commits between 11-29 and 12-01 (state/ts_fixup_shadow.log) with ZERO repair attempts, while the test-red path gets one bounded Tier-2 fix-up.
# 21 of the 30 (70 %) added three or fewer net-new errors (median 1); the error codes are the small, mechanical kind (TS2503 / TS6133 unused / TS2322 / TS2345 / TS2307 / TS2304).
# That clears the 60 % bar, so the attempt exists - but it ships OFF.
#
#   OVN_TS_REPAIR=off|shadow|on     default off. shadow = journal the decision (state/ts_repair.log, "mode=shadow decision=ok ...") and make NO aider call; on = ONE aider fix-up.
#   OVN_TS_REPAIR_MAX_ADDED         the largest net-new error count worth an attempt (default: OVN_TS_FIXUP_MAX_ADDED, else 3)
#   OVN_TS_REPAIR_TIMEOUT           seconds for the single aider call (default 240; never more than the day budget has left)
#   OVN_TS_REPAIR_DAY_SECS          GPU-seconds the attempts may use per UTC day, across all repos (default 1800)
# Hard caps: ONE attempt per (repo, item id) per UTC day (marker written BEFORE the call, so a crash still counts), the per-attempt timeout, the day budget. The caller keeps the revert
# for every case but "the attempt produced a commit AND the TS ratchet is clean AND the verify is not red" (anything else = the old revert, byte for byte).
#
#   ovn_ts_repair_mode                                     -> off|shadow|on (anything unknown = off)
#   ovn_ts_repair_decide <added> <repo> <id> <state_dir>   -> "ok <timeout>" | "skip <reason>"   (read-only)
#   ovn_ts_repair_errors <before> <after>                  stdin = the tsc gate output -> the error lines that sit in files this commit touched (max 12)
#   ovn_ts_repair_files <before> <after> <max>             stdin = those error lines -> the touched repo files to pre-load (max N, existing only)
#   ovn_ts_repair_run <timeout> <repo> <id> <before> <after> <errors> <task_log> -- <aider args...>   one aider call; rc 0 = HEAD moved, 3 = no change, 4 = no aider
#   ovn_ts_repair_journal <state_dir> <repo> <id> <mode> <decision> <added> [extra]
#
# Never edits a file by itself, never pushes, never touches the ratchet baseline. Needs git + (for run) aider and timeout on PATH.

ovn_ts_repair_mode() {
  case "${OVN_TS_REPAIR:-off}" in on|shadow) printf '%s\n' "$OVN_TS_REPAIR";; *) printf 'off\n';; esac
}

ovn_ts_repair_journal() {   # <state_dir> <repo> <id> <mode> <decision> <added> [extra]
  local sd="${1:-}"; [ -n "$sd" ] || return 0
  mkdir -p "$sd" 2>/dev/null || return 0
  printf '%s %s id=%s mode=%s decision=%s added=%s%s\n' "$(date '+%F %T')" "$(basename "${2:-repo}")" "${3:-?}" "${4:-?}" "${5:-?}" "${6:-?}" "${7:+ $7}" >> "$sd/ts_repair.log" 2>/dev/null
  return 0
}

_ovn_ts_repair_used() {   # <state_dir> <day> -> seconds already used that day
  local f="$1/ts_repair/gpu_secs_$2" n=0
  [ -f "$f" ] && read -r n < "$f" 2>/dev/null
  case "$n" in ''|*[!0-9]*) n=0;; esac
  printf '%s\n' "$n"
}

ovn_ts_repair_decide() {   # <added> <repo> <id> <state_dir>
  local added="${1:-}" repo id sd="${4:-}" day max cap used rem to
  repo="$(basename "${2:-repo}")"; id="${3:-?}"
  [ "$(ovn_ts_repair_mode)" = off ] && { echo "skip off"; return 0; }
  case "$added" in ''|*[!0-9]*) echo "skip added-unknown"; return 0;; esac
  max="${OVN_TS_REPAIR_MAX_ADDED:-${OVN_TS_FIXUP_MAX_ADDED:-3}}"; case "$max" in ''|*[!0-9]*) max=3;; esac
  [ "$added" -le "$max" ] || { echo "skip too-many-errors"; return 0; }
  day="$(date -u +%F)"
  [ -n "$sd" ] || { echo "skip no-state-dir"; return 0; }
  [ -e "$sd/ts_repair/attempted/${repo}__${id//[^A-Za-z0-9._-]/_}__$day" ] && { echo "skip item-already-tried"; return 0; }
  cap="${OVN_TS_REPAIR_DAY_SECS:-1800}"; case "$cap" in ''|*[!0-9]*) cap=1800;; esac
  used="$(_ovn_ts_repair_used "$sd" "$day")"
  [ "$used" -lt "$cap" ] || { echo "skip day-gpu-budget"; return 0; }
  rem=$((cap - used)); to="${OVN_TS_REPAIR_TIMEOUT:-240}"; case "$to" in ''|*[!0-9]*) to=240;; esac
  [ "$to" -le "$rem" ] || to="$rem"
  [ "$to" -ge 30 ] || { echo "skip day-gpu-budget"; return 0; }
  echo "ok $to"
}

ovn_ts_repair_errors() {   # <before> <after>; stdin = tsc gate output
  local before="${1:-}" after="${2:-HEAD}" touched
  touched="$(git diff --name-only "$before" "$after" 2>/dev/null | grep -E '\.(ts|tsx|vue)$')"
  [ -n "$touched" ] || return 0
  grep -E 'error TS[0-9]' | T="$touched" awk 'BEGIN{n=split(ENVIRON["T"],a,"\n")} {p=$0; sub(/\(.*/,"",p); sub(/:[0-9]+:[0-9]+.*/,"",p); for(i=1;i<=n;i++){t=a[i]; if(t==p || (length(t)>length(p) && substr(t,length(t)-length(p))=="/" p)){print; break}}}' | head -n 12
}

ovn_ts_repair_only2307() {   # stdin = tsc output / error lines; rc 0 when there is at least one `error TS` line and EVERY one is TS2307 (missing module = an orphan test item, q-ts-recorder 2026-12-03)
  [ "${OVN_TS_2307_EXCLUDE:-on}" = off ] && return 1
  # review 2026-12-03: ovn_tsc_gate.sh prints only the FIRST 12 error lines of the whole type-check (pre-existing errors included) after a header `type errors B -> C (this commit added N ...)`.
  # A sample that is all TS2307 proves nothing when C counts more errors than were printed (a net-new TS2322 can sit past line 12): then it is NOT an only-TS2307 revert. No header = bare lines, judged as given.
  awk '/error TS[0-9]+/ { n++; if ($0 !~ /error TS2307:/) o++ }
       /type errors [0-9]+ -> [0-9]+/ { if (match($0, /type errors [0-9]+ -> [0-9]+/)) { h = substr($0, RSTART, RLENGTH); sub(/.*-> /, "", h); c += h; hn++ } }
       END { exit !(n > 0 && o == 0 && (hn == 0 || n >= c)) }'
}

ovn_ts_repair_files() {   # <before> <after> <max>; stdin = error lines
  local before="${1:-}" after="${2:-HEAD}" max="${3:-4}" touched p t seen=0 out="" l
  touched="$(git diff --name-only "$before" "$after" 2>/dev/null | grep -E '\.(ts|tsx|vue)$')"
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    p="${l%%(*}"; p="${p%%:[0-9]*}"
    while IFS= read -r t; do
      [ -n "$t" ] || continue
      if [ "$t" = "$p" ] || [ "${t%/"$p"}" != "$t" ]; then
        [ -f "$t" ] || continue
        printf '%s\n' "$out" | grep -qxF -- "$t" && break
        out="${out:+$out$'\n'}$t"; seen=$((seen + 1)); break
      fi
    done <<EOT
$touched
EOT
    [ "$seen" -lt "$max" ] || break
  done
  [ -z "$out" ] || printf '%s\n' "$out"
}

ovn_ts_repair_run() {   # <timeout> <repo> <id> <before> <after> <errors> <task_log> -- <aider args...>
  local to="${1:-240}" repo id="${3:-?}" before="${4:-}" after="${5:-}" errs="${6:-}" tl="${7:-/dev/null}" sd="${OVN_TS_REPAIR_STATE_DIR:-${SCRIPT_DIR:-.}/state}" day msg t0 dur head rc used
  repo="$(basename "${2:-repo}")"; shift 7; [ "${1:-}" = "--" ] && shift
  command -v aider >/dev/null 2>&1 || return 4
  day="$(date -u +%F)"
  mkdir -p "$sd/ts_repair/attempted" 2>/dev/null && : > "$sd/ts_repair/attempted/${repo}__${id//[^A-Za-z0-9._-]/_}__$day" 2>/dev/null   # the cap marker: written BEFORE the call
  if declare -F ovn_fixup_prompt >/dev/null 2>&1; then
    msg="$(ovn_fixup_prompt "The change below was just committed and it added net-new TypeScript type errors." "$before" "$after" "$errs" "Fix exactly these type errors (they are the net-new ones in the files this change touched): correct the types, add the missing import/declaration, or remove the unused binding. Do not touch unrelated files, do not loosen tsconfig, do not add ts-ignore or any casts to unknown. Keep the rest of the committed change as-is if it works.")"
  else
    msg="The change below was just committed and it added net-new TypeScript type errors. Ignore any example from your instructions.

$errs

Fix exactly these type errors. Do not touch unrelated files, do not add ts-ignore."
  fi
  t0="$(date +%s)"
  echo "--- TS-REPAIR: one bounded aider attempt (timeout ${to}s) at the net-new type errors before reverting ---" >> "$tl" 2>/dev/null
  timeout "$to" aider "$@" --message "$msg" >> "$tl" 2>&1; rc=$?
  dur=$(( $(date +%s) - t0 ))
  used="$(_ovn_ts_repair_used "$sd" "$day")"; printf '%s\n' $((used + dur)) > "$sd/ts_repair/gpu_secs_$day" 2>/dev/null
  echo "--- TS-REPAIR attempt done in ${dur}s (aider rc=$rc) ---" >> "$tl" 2>/dev/null
  head="$(git rev-parse HEAD 2>/dev/null)"
  [ -n "$head" ] && [ "$head" != "$after" ] && return 0
  return 3
}
