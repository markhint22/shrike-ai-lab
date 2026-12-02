#!/usr/bin/env bash
# scripts/lib_aider_ignore.sh - keep OVERNIGHT_PROGRESS.md / OVERNIGHT_DONE.md out of aider's chat (q-gate-diag, 2026-12-01).
# iptv_apps run 20261201-074828: the architect quoted the AGENTS.md note that names OVERNIGHT_PROGRESS.md, aider (--yes-always) auto-added the mentioned file and the request carried 548k tokens
# (ContextWindowExceeded, a whole cycle lost). aider refuses to add a file listed in its ignore file, so a one-line ignore file removes the whole class.
#   ovn_aider_ignore_args <repo dir> <state dir>   -> prints `--aiderignore <file>` (two lines: flag, path) or nothing
#   OVN_AIDER_IGNORE_PROGRESS=off (default) | on     default OFF: aider's behaviour with an ignore file was not exercised end to end on the box (see docs/Q_GATE_DIAG_2026-12-01.md)
# A repo that has its own .aiderignore is left alone (the flag would replace it). The harness itself reads the progress file directly, never through aider.
ovn_aider_ignore_args() {
  local repo="${1:-.}" sd="${2:-}" f
  [ "${OVN_AIDER_IGNORE_PROGRESS:-off}" = on ] || return 0
  [ -n "$sd" ] || return 0
  [ -f "$repo/.aiderignore" ] && return 0
  f="$sd/aiderignore_progress"
  { mkdir -p "$sd" && [ -f "$f" ] || printf 'OVERNIGHT_PROGRESS.md\nOVERNIGHT_DONE.md\n' > "$f"; } 2>/dev/null
  [ -f "$f" ] || return 0
  printf '%s\n%s\n' --aiderignore "$f"
}
