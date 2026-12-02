#!/usr/bin/env bash
# ovn_classify_fail.sh — read an item's task_log and print a SINGLE failure-cause tag, so we stop
# lumping everything as "flailing" and can see + fix the actual pain points per higher-tier item.
#
# Usage: ovn_classify_fail.sh <task_log> <status>   -> prints one of:
#   context-exceeded | diff-not-applied | no-edit | api-mismatch | syntax-error |
#   test-red | verify-timeout | build-red | migration-fork | ts-regression | plan-only | timeout | oversized |
#   needs-decision | model-api-error | queue-exhausted | stage-unverified | scout-unworkable | net-zero | comment-only | fixup-undone | landed | verify-malformed | unknown
#
# Ordered most-specific-first; the FIRST signature that hits wins. Signatures are drawn from real
# aider/gate output. Keep this cheap (greps only) — it runs once per item in record_outcome.
set -uo pipefail
tl="${1:-}"; status="$(printf '%s' "${2:-}" | tr 'A-Z' 'a-z')"
[ -f "$tl" ] || { echo "unknown"; exit 0; }

# landed/expected states first (not failures)
case "$status" in
  *land*|*done*|*ok*)                 echo "landed"; exit 0;;
  *needs-decision*|*needs_decision*|*blocked*) echo "needs-decision"; exit 0;;
  *oversized*)                        echo "oversized"; exit 0;;
  # 2026-09-10: run_overnight.sh's own error_status() already correctly identified these as an
  # LLM/API-layer failure (ContextWindowExceededError/BadRequestError/APIError/RateLimitError/a
  # raw Traceback, or a non-zero aider exit) BEFORE this classifier ever runs. Trust that
  # up-front signal instead of falling through to the log-content scan below — a stack trace or
  # error dump frequently contains incidental text (the word "assert", "failing", etc.) that the
  # test-red regex matches, mislabeling a genuine infra/API hiccup as a code-quality problem.
  # Confirmed 2026-09-10: 8 of billwatch's 9 overnight "test-red" entries were actually this.
  *"error(model/api"*|*"error(exit="*|*"error-transient("*) echo "model-api-error"; exit 0;;
  # 2026-09-10: skip(exhausted) means "repo has zero doable items right now" (run_overnight.sh's
  # own exhausted-repo skip) - a benign, expected state, not a failure at all. It was the single
  # largest contributor to fail_reason=unknown (219 of 295, 74%) because the task_log it writes
  # ("--- skip: 0 doable items ... ---") never matches any of the log-content patterns below,
  # so it fell all the way through to the generic fallback - masking how many outcomes were
  # ACTUALLY unclassified underneath this one dominant, well-understood, non-failure case.
  *"skip(exhausted)"*)                echo "queue-exhausted"; exit 0;;
  # 2026-09-10: the STATUS ITSELF already names the cause precisely (build-break / reverted-red)
  # — these used to fall through to the log-content scan below, which frequently missed them
  # (34 + 22 = 56 records landed in fail_reason=unknown despite the status saying exactly what
  # happened). Trust the status text the same way model-api-error already does above.
  *"reverted(build-break)"*)          echo "build-red"; exit 0;;
  # 2026-10-17 (iptv review): a revert whose verify ended rc=124 (the 600s cap in run_overnight.sh killed the suite) is NOT evidence of red. After the home-dir-wipe rebuild
  # iptv's venv lacked pytest-xdist, the serial suite took ~14min, and all 29 cycles were reverted/held as "test-red" (items then parked). Its own tag keeps it out of
  # the code-quality bucket and makes the env gap visible. Only the rc=124 marker (written by _ovn_red_mark) triggers it; any other red stays test-red.
  # 2026-10-18 (D4): the bounded verify-timeout HOLD (OVN_VERIFY_TIMEOUT_HOLD=enforce) names its own status; same tag as the rc=124 revert it replaces.
  *"verify-timeout-held"*)            echo "verify-timeout"; exit 0;;
  *"reverted-red"*)                   if grep -aqE 'verify-suite-red: .* rc=124( |$)' "$tl" 2>/dev/null; then echo "verify-timeout"; else echo "test-red"; fi; exit 0;;
  # 2026-09-15: found while investigating gitlark's "test-red" spike — every single one of 12
  # occurrences was actually status=reverted(migration-fork) (the alembic migration-safety gate
  # catching a colliding/forked revision id), misclassified as test-red because alembic's error
  # output happens to contain generic "failed"-shaped text that matches the test-red regex below.
  # This masked the real, single root cause (one stale queue item with a hardcoded colliding
  # revision) behind a generic "code doesn't pass tests" label. Trust the status text, as above.
  *"reverted(migration-fork)"*|*"reverted(migration-edit)"*)       echo "migration-fork"; exit 0;;
  # 2026-09-15: same bug class, found by inspecting branch_hygiene.sh's full status vocabulary —
  # this one hadn't fired yet in outcomes.jsonl, but would have hit the exact same generic
  # test-red/build-red fallthrough the first time it did. Give it its own tag proactively.
  *"reverted(ts-regression)"*)        echo "ts-regression"; exit 0;;
  # 2026-09-14: same shape of bug as skip(exhausted) above, one layer up — the higher-tier
  # stage runner's own "no-op(stage-unverified)" status (run_overnight.sh's OVN_INLINE_STAGE
  # echo when ovn_stage_runner.sh ran but couldn't confirm a verified push) doesn't match any
  # log-content pattern below (there's often no failure text at all, just an unverified stage),
  # so it fell through to the generic "unknown" fallback — 61 occurrences in 4 days, still
  # live as of today, and the single largest chunk of the T3-T5 "unknown" bucket. The status
  # already names the cause precisely; trust it the same way the other *_status cases above do.
  *"no-op(stage-unverified)"*)        echo "stage-unverified"; exit 0;;
  # 2026-10-10 (harness R10, IPTV-3): the cycle's commits cancelled out (empty net code diff); the runner reset it. The status names the cause.
  *"no-op(net-zero)"*)                echo "net-zero"; exit 0;;
  # 2026-10-17: the cycle's whole net diff was blank/comment lines for a non-doc item (xlite `# Verified:` landings); the runner reset it. The status names the cause.
  *"no-op(comment-only)"*)            echo "comment-only"; exit 0;;
  # 2026-11-24 (q-order): no-op(fixup-undid-item) = the build-gate fix-up undid the committed item and the runner reset it (lib_fixup.sh). The status names the cause; it used to fall to the
  # log scan and land as timeout/unknown (digest 17 'timeout': a fix-up round's own 'timed out' text), inflating the timeout cluster. Pure bugfix; OVN_CLASSIFY_FIXUP_UNDONE=off restores the scan.
  *"no-op(fixup-undid-item"*)         if [ "${OVN_CLASSIFY_FIXUP_UNDONE:-on}" != off ]; then echo "fixup-undone"; exit 0; fi;;
  # 2026-10-02: the scout-file guard (run_overnight.sh) refused to run aider on a plan that needs a banned/oversize file; the status names the cause.
  *"no-op(scout-unworkable"*)         echo "scout-unworkable"; exit 0;;
  # 2026-10-02 (harness Y2): the scout's planned files were all fictional/ambiguous (ovn_scout_ground.py); the status names the cause.
  *"no-op(scout-ungrounded)"*)        echo "scout-ungrounded"; exit 0;;
esac

# scan the tail of the log (the last attempt's output is what matters)
buf="$(tail -c 24000 "$tl" 2>/dev/null)"
has(){ printf '%s' "$buf" | grep -qiE "$1"; }

# 2026-10-12 (uidcredit X7): the aider attempt ended with verdict no-edit-unfenced, or the model tried to udiff-delete a file ("'/dev/null' is not in the subpath of ..."), and NO
# verification ever ran: the transcript's own deliberation text ("assert", "expected to equal") matched the test-red regex below (xlite 2026-10-12: a udiff-delete attempt was
# recorded fail_reason=test-red with no GUT run in the log). A verification marker in the log ('--- verify', GUT-FAIL-ID) keeps the old scan. OVN_CLASSIFY_NOEDIT_FIRST=off restores it.
# 2026-10-27 (P6c): the plain 'verdict: no-edit' line (an attempt that produced nothing) takes the same short-circuit, same verification-marker guard and same switch (4 rows in the 10-26 window were test-red).
# 2026-10-15 (A2, reworked by P2 after review): a VERIFY that can never run (npx tsc with no local compiler, `from app.x` run from the wrong cwd, pytest node not found)
# is verify-malformed, not a code failure. Default is OFF: the old chain below runs unchanged and fail_reason is never changed by this block.
#   OVN_CLASSIFY_MALFORMED=on      print verify-malformed for a matching signature (explicit opt-in)
#   OVN_CLASSIFY_MALFORMED=shadow  print the old tag; append one line to OVN_VERIFY_MALFORMED_SHADOW_LOG when it would have matched
#   off (default)                  no effect at all
# The signature for "ERROR: not found" is anchored to the pytest verify-clause shape ("ERROR: not found: <path>::<node> (no match in any of"), so a real test-red
# line such as a Playwright "ERROR: not found: #login-button" never matches.
_vm_mode="$(printf '%s' "${OVN_CLASSIFY_MALFORMED:-off}" | tr 'A-Z' 'a-z')"
_vm_sig='To get access to the TypeScript compiler|ERROR: not found: [^ ]+::[^ ]+ \(no match in any of|No module named .?(app|src).?$'
if [ "$_vm_mode" = on ] && has "$_vm_sig"; then
  echo "verify-malformed"; exit 0
fi
if [ "$_vm_mode" = shadow ] && has "$_vm_sig" && [ -n "${OVN_VERIFY_MALFORMED_SHADOW_LOG:-}" ]; then
  printf '%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$tl" >> "$OVN_VERIFY_MALFORMED_SHADOW_LOG" 2>/dev/null || true
fi
# 2026-12-01 (q-gate-diag, pure bugfix): the scout-grounding line "no such file in the repo (fictional path)" (the SCOUT dropped a planned file, then the model asked for files: verdict no-edit)
# matched `no such (file|module)` below and labelled 13 rows (billwatch 9, iptv_apps 4) api-mismatch. Review 2026-12-01: the first fix demanded ` or directory|:|<quote>|EOL` after the phrase, which also
# dropped real variants (`No such file\r` from a CRLF log, `no such file  or directory`, `No such file x`, curly quotes). The fix now removes ONLY the grounding phrase itself (any case, any run of
# spaces) from the text the api-mismatch signature sees: every other `no such file|module` form still classifies api-mismatch, and a real ImportError/traceback in the same log still wins.
# OVN_CLASSIFY_NOSUCH_TIGHT=off restores the old bare pattern (phrase not removed).
abuf="$buf"
[ "${OVN_CLASSIFY_NOSUCH_TIGHT:-on}" = off ] || abuf="$(printf '%s' "$buf" | LC_ALL=C sed -E 's/[Nn][Oo][[:space:]]+[Ss][Uu][Cc][Hh][[:space:]]+([Ff][Ii][Ll][Ee]|[Mm][Oo][Dd][Uu][Ll][Ee])[[:space:]]+[Ii][Nn][[:space:]]+[Tt][Hh][Ee][[:space:]]+[Rr][Ee][Pp][Oo]//g')"
has_api(){ printf '%s' "$abuf" | grep -qiE "$1"; }
if has 'exceed_context_size|context window|contextwindowexceeded|context size has been exceeded|context.{0,15}exceeded|context_length|prompt is too long|maximum context length|reduce the (amount|number)'; then
  echo "context-exceeded"
elif has 'searchreplacenoexactmatch|unifieddiffnomatch|did not (exactly )?match|failed to apply|no exact match|the diff (block|did not)|edit block'; then
  echo "diff-not-applied"                 # model produced a diff but it didn't apply (stale/hallucinated context lines)
elif has 'timed out|timeout|hard-killed|killed by signal|SIGTERM'; then
  echo "timeout"
elif has_api 'attributeerror|importerror|modulenotfounderror|has no attribute|is not defined|nameerror|cannot find name|undefined (name|variable)|no such (file|module)'; then
  echo "api-mismatch"                      # guessed a wrong path / method / import that does not exist
elif has 'syntaxerror|indentationerror|parse error|unexpected (token|indent|eof|character)|invalid syntax|SCRIPT ERROR'; then
  echo "syntax-error"                      # produced code that does not parse (auto-reverted)
elif [ "${OVN_CLASSIFY_NOEDIT_FIRST:-on}" != off ] && has 'verdict: no-edit(-unfenced)?([^a-z-]|$)|/dev/null.{0,6} is not in the subpath' && ! has '^--- verify|GUT-FAIL-ID|verify-suite-red'; then
  echo "no-edit"                           # uidcredit X7 (see the comment above the chain): after the context/diff/timeout/api/syntax signatures, before test-red
elif has '[0-9]+ failed|assertionerror|assert |test.*failed|FAILED tests/|✗|failing|<failure message|expected to equal|expected \[.*\] to|to equal \[|assert_eq|assert_almost|assert_true|assert_null'; then
  echo "test-red"                          # code applied + parses, but a test failed (logic wrong OR test stale). incl. GUT/godot <failure> XML + "expected X to equal Y"
elif has 'npm run build.*exited|error during build|build failed|vite.*error|tsc.*error|error ts[0-9]'; then
  echo "build-red"                         # web/type build broke
elif has 'no changes|didn.t make any changes|nothing to commit|no edits|made no changes|only 0 (file|edit)'; then
  echo "no-edit"                           # model wrote prose/plan but produced no actual diff
elif has 'architect' && ! has 'applied edit|wrote|commit'; then
  echo "plan-only"                         # architect planned but never produced an edit
else
  echo "unknown"
fi
