# test-automation-agent (SpecPilot) — RELEASE-READINESS backlog (27B-friendly), blockers FIRST
# Backend is saturated with tests; the real release gaps are the thin Vue frontend.

# --- next-year roadmap decomposition (2026-09-05): surface backend features + CI/scheduling ---

# --- refill (2026-09-05): frontend store/page coverage (backend near-exhausted) ---

# --- refill 2026-09-06: new self-contained pure modules (pytest + vitest, landable T1-T2) ---

# --- refill 2026-09-06: test-run-domain pure modules (self-verifying, T1-T2) ---

# --- refill 2026-09-06b: more test-run domain pure modules ---

# --- 27B-decomposed from roadmap [2026-09-07]: Test-run summaries, status, retry/rerun decisions, flake ratios (pure logic + endpoints) { (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Run dashboard UI: status colors, durations, pass/flake surfaces {cat: web; size: M; multif (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Knowledge-base / test-selection helpers {cat: backend; size: M; multifile: no; research: r (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-09]: CI integrations (GitHub Actions/Jenkins) result ingestion — researched 2026-09-09: GitHub  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Flake-state Slack/webhook alerts — When a test's rolling flake ratio crosses a configured  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: "Fix-first" ranking view — Add a dashboard view/API endpoint that ranks tests by (flake-ra (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: "Fix-first" ranking view — Add a dashboard view/API endpoint that ranks tests by (flake-ra (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Per-test flake-rate trend chart — On each test's detail page, render a time-series/sparkli (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: PR-comment run summary — Post a single upserted PR comment (via the same GitHub App/token  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Rerun-failed-only endpoint — Add `POST /api/test-runs/{run_id}/rerun-failed` (backend/app/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Auto-release stale quarantines — backend/app/services/flake_detection.py's record_result() (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Wire PR-comment upsert into the GitHub API — backend/app/utils/pr_comment_body.py (build_p (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Visual-regression diff flagging — backend/app/utils/visual_diff.py (diff_ratio, is_visual_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Remove dead fix-first stub router — backend/app/routers/fix_first.py is a leftover stub (` (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Surface overall suite health badge on Flake Dashboard — backend/app/utils/suite_health.py' (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Wire tiered flake-severity badges into the Flake Dashboard — backend/app/utils/flake_indic (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Consolidate duplicate status-color helpers and wire flaky coloring into the run list — thr (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Remove dead duplicate select_by_tag helper — backend/app/utils/test_selection.py's `select (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Add unit tests for the flakes Pinia store — frontend/src/stores/flakes.js (fetchFlakes, se (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire flake-trend direction into the per-test trend endpoint — `GET /api/flakes/{test_name} (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire selector_scoring.score_selector into the optimizer's ranking — backend/app/utils/sele (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Remove dead duplicate rbac.py — backend/app/utils/rbac.py's `has_permission`/`role_rank` ( (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Remove dead org_scoping.py — backend/app/utils/org_scoping.py's `can_access`/`require_owne (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Delete duplicate get_relevant_tests method in knowledge_base.py — backend/app/services/kno (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Remove dead duplicate duration_format.py — backend/app/utils/duration_format.py's `format_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Fix test-plan selection endpoint that always returns empty — `POST /api/test-plans/{plan_i (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire step_histogram helpers into orchestrator's difficulty heuristic — backend/app/agents/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Remove dead duplicate webhook event-matcher — backend/app/utils/event_pattern.py's `event_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Remove dead duplicate result-summarization helpers — backend/app/utils/allure_summary.py's (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Remove three-way duplicate/conflicting secret-masking helpers — backend/app/utils/mask.py' (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Add p50/p95 duration percentiles to the dashboard summary — backend/app/utils/dashboard_me (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Consolidate duplicate duration-bucket helpers and add a duration-distribution histogram to (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Fix the non-functional upload confirm/status/list/delete flow — `POST /api/uploads/test-pl (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Wire kb_index.build_index() into a real endpoint — backend/app/utils/kb_index.py's `build_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Add unit tests for the webhooks Pinia store — frontend/src/stores/webhooks.js (121 lines:  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Remove dead flakes_quarantine.py helpers — backend/app/utils/flakes_quarantine.py's `apply (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Consolidate divergent, zero-caller sanitize-filename helpers — backend/app/utils/sanitize_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Remove dead orphaned frontend/src/views/TestRunDetailPage.vue — this 17-line file (the onl (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire the Upload model into the upload confirm/status/list/delete endpoints — round-5's fin (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Finish wiring kb_index.build_index()/build_index_from_rows() — round-5's "Wire kb_index.bu (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Fix the dead-code-removal mechanism leaving empty tracked stub files instead of deleting t (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Remove dead duplicate PR-comment helpers left behind in execution_engine.py — the real, wi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Add unit tests for the Vue Router auth guard — frontend/src/router/index.js's `router.befo (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Add unit tests for the ci Pinia store — frontend/src/stores/ci.js (109 lines: fetchIntegra (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire plan_normalizer.normalize_test_plan() into the upload/test-plan flow — backend/app/ut (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Remove the live-request-path call to process_dead_code_removal() from the orchestrator's Y (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Fix the SSRF hole in webhook URL validation — backend/app/routers/webhooks.py's `validate_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire mask_email() into the three log lines that print raw customer email addresses — backe (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Add jitter to webhook delivery retry backoff — backend/app/utils/backoff_jitter.py's `jitt (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Wire GET /api/test-runs/dashboard/summary into DashboardPage.vue instead of computing wron (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Add unit tests for the auth Pinia store — frontend/src/stores/auth.ts (signup, login, swit (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Wire the orphaned pct() util into testRuns.js's duplicate passRate calculation — frontend/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: `is_safe_url()`'s blocking DNS resolution runs synchronously inside async request/delivery (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Dead duplicate scheduling-due-check in `utils/schedule.py`, superseded by `cron_match.py`  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Dead duplicate `event_matches()` in `utils/event_pattern.py` that also disagrees with the  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Wire `throughput.tests_per_minute()` into the dashboard summary, following the exact prece (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-20]: Actually wire visual-regression diffing — the earlier "Visual-regression diff flagging" de (review + tweak) [feat:test-automation-agent-20260920-actually-wire-visual-regression-diffing-] ---

# --- 27B-decomposed from roadmap [2026-09-20]: Harden test coverage on the three lowest-covered, highest-risk routers — measured directly (review + tweak) [feat:test-automation-agent-20260920-harden-test-coverage-on-the-three-lowest] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Actually wire visual-regression diffing — the earlier "Visual-regression diff flagging" de (review + tweak) [feat:test-automation-agent-20260921-actually-wire-visual-regression-diffing-] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Harden test coverage on the three lowest-covered, highest-risk routers — measured directly (review + tweak) [feat:test-automation-agent-20260921-harden-test-coverage-on-the-three-lowest] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Two aider-authored files landed inside `backend/app/utils/` instead of `backend/tests/`, s (review + tweak) [feat:test-automation-agent-20260921-two-aider-authored-files-landed-inside-b] ---

# --- Claude-decomposed from roadmap [2026-09-22]: Fix a live PII-masking divergence bug in email_service.py's mask_email import (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: Delete backend/app/utils/mask.py for real this time (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: Remove dead duplicate backend/app/utils/ssrf.py, superseded by ssrf_guard.py (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: git rm the still-empty backend/app/utils/schedule.py stub (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: Wire run_status.derive_run_status() into execution_engine.py (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: Remove dead duplicate kb_index builders build_index()/build_index_from_objects() (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: Remove dead format_dashboard_summary()/format_priority_score()/_format_duration() from dashboard_metrics.py (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: Remove dead backend/app/utils/pagination.py (review + tweak) ---

# --- Claude-decomposed from roadmap [2026-09-22]: Remove dead sync validate_url() wrapper in webhooks.py (review + tweak) ---

# --- Claude-decomposed refuel [2026-09-22]: Fix broken derive_run_status()/_ci_state calls in execution_engine.py's GitHub check-run update paths (real TypeError bug, silently swallowed) [feat:test-automation-agent-20260922-fix-derive-run-status-ci-check-run-bug] ---

# --- Claude-decomposed refuel [2026-09-22]: Remove dead format_dashboard_summary()/format_priority_score()/_format_duration() from dashboard_metrics.py (zero callers, duplicate test coverage across two files) [feat:test-automation-agent-20260922-remove-dead-dashboard-metrics-formatters] ---

# --- Claude-decomposed refuel [2026-09-22]: Add unit tests for the webhooks Pinia store, frontend/src/stores/webhooks.js (zero coverage today, largest untested store in the repo) [feat:test-automation-agent-20260922-webhooks-store-unit-tests] ---

# --- Claude-decomposed refuel [2026-09-22]: Add unit tests for the Vue Router auth guard, frontend/src/router/index.js (sole authorization boundary for all requiresAuth routes, zero test coverage today) [feat:test-automation-agent-20260922-router-auth-guard-unit-tests] ---

# --- Claude-decomposed refuel [2026-09-22]: Delete two dead/orphaned backend utility files (pagination.py, ssrf.py) that are already empty or fully superseded [feat:test-automation-agent-20260922-remove-dead-pagination-and-ssrf] ---

# --- Claude-decomposed refuel [2026-09-22]: Actually wire visual-regression diffing into the run pipeline and surface it end-to-end (still permanently false in production — perform_visual_regression_check() has zero callers, the report endpoint doesn't return the field, and the frontend badge doesn't exist) [feat:test-automation-agent-20260922-wire-visual-regression-end-to-end] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Fix false-green empty test_pct.py + delete dead backend/app/utils/pct.py [feat:test-automation-agent-20260922-fix-empty-test-pct-and-delete-dead-pct] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Wire the real backend suite_health field + suiteBadge.ts into FlakeDashboardPage.vue [feat:test-automation-agent-20260922-wire-real-suite-health-into-dashboard] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Resolve ambiguous duplicate pct.js/pct.ts + add missing test coverage [feat:test-automation-agent-20260922-resolve-duplicate-pct-js-ts] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Delete dead duplicate getStatusColor() in frontend/src/utils/status.ts [feat:test-automation-agent-20260922-delete-dead-status-ts] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Extract triplicated formatDate() into a shared, tested util [feat:test-automation-agent-20260922-extract-shared-formatdate-util] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Add unit tests for the orgs Pinia store [feat:test-automation-agent-20260922-orgs-store-unit-tests] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Add unit tests for the apiKeys Pinia store [feat:test-automation-agent-20260922-apikeys-store-unit-tests] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Add unit tests for the billing Pinia store [feat:test-automation-agent-20260922-billing-store-unit-tests] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Add unit tests for the selfHealing Pinia store [feat:test-automation-agent-20260922-selfhealing-store-unit-tests] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Add unit tests for the usageMetrics Pinia store [feat:test-automation-agent-20260922-usagemetrics-store-unit-tests] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Add unit tests for the useAsyncState composable [feat:test-automation-agent-20260922-useasyncstate-composable-tests] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Remove dead calculate_trend_scores() from flake_trend.py [feat:test-automation-agent-20260922-remove-dead-calculate-trend-scores] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Remove duplicate chunk()/chunk_list() (list_chunk.py vs chunking.py) [feat:test-automation-agent-20260922-remove-dead-chunking-py] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Consolidate divergent parse_bool.py vs env_flag.py truthy() [feat:test-automation-agent-20260922-consolidate-parse-bool-env-flag] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Remove dead split_name.py [feat:test-automation-agent-20260922-remove-dead-split-name] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Make the upload size limit configurable via parse_bytes/human_bytes [feat:test-automation-agent-20260922-configurable-upload-size-limit] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Delete the now-fully-dead sanitize() left behind in sanitize_filename.py [feat:test-automation-agent-20260922-delete-dead-sanitize-loser] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Remove orphaned utils batch 1 (ordinal, parse_kv, count_words, pct_bar, smart_title) [feat:test-automation-agent-20260922-remove-orphaned-utils-batch-1] ---

# --- Claude-decomposed refuel round 3 [2026-09-22]: Remove orphaned utils batch 2 (group_consecutive, moving_average, percent_change, stable_hash, duration_parse, time_ago) [feat:test-automation-agent-20260922-remove-orphaned-utils-batch-2] ---

# --- grounded research pass (2026-09-24): fresh-streak refill after backlog file emptied out to header-only records; META backlog had 0 real unchecked items, live queue (OVERNIGHT_PROGRESS.md) had 34 unchecked (several AUTO-SKIP/staged) ---

# --- 27B-decomposed from roadmap [2026-09-25]: Add a test-plan field to the CI Integrations dashboard forms so GitHub-triggered and cron- (review + tweak) [feat:test-automation-agent-20260925-add-a-test-plan-field-to-the-ci-integrat] ---

# --- 27B-decomposed from roadmap [2026-09-25]: Replace fabricated duration/cost estimates in `GET /api/usage/metrics` with real data alre (review + tweak) [feat:test-automation-agent-20260925-replace-fabricated-duration-cost-estimat] ---

# --- 27B-decomposed from roadmap [2026-09-25]: **[HUMAN/design]** Track real per-run LLM token usage so `/api/usage/metrics` cost figures (review + tweak) [feat:test-automation-agent-20260925-human-design-track-real-per-run-llm-toke] ---

# --- 27B-decomposed from roadmap [2026-09-25]: Expose browser selection on the actual upload flow, not just the separate YAML-editor tool (review + tweak) [feat:test-automation-agent-20260925-expose-browser-selection-on-the-actual-u] ---

# --- 27B-decomposed from roadmap [2026-09-26]: **[HUMAN/design]** CI schedules/integrations each embed an independent raw `test_plan` cop (review + tweak) [feat:test-automation-agent-20260926-human-design-ci-schedules-integrations-e] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Add duration-regression detection per test, mirroring the already-shipped visual-regressio (review + tweak) [feat:test-automation-agent-20260926-add-duration-regression-detection-per-te] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Add an HTML export option to the test-run report, closing the gap against PRODUCT_ROADMAP. (review + tweak) [feat:test-automation-agent-20260926-add-an-html-export-option-to-the-test-ru] ---


# --- grounded research pass (2026-09-27): backlog hit zero open items; fresh batch from a real codebase read (backend routers/services/utils, frontend pages/stores). Focus per repo's own header note ("Backend is saturated with tests; the real release gaps are the thin Vue frontend") plus a confirmed recurrence of the dead-code-removal-leaves-orphan bug the repo has hit before. ---

# --- 27B-decomposed from roadmap [2026-09-27]: Dead-code cleanup batch A — an emptied-not-deleted file and 3 orphaned pure utils left behind by prior "remove orphaned X" commits that deleted only the paired test file (review + tweak) [feat:test-automation-agent-20260927-dead-code-cleanup-batch-a] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Dead-code cleanup batch B — 4 more orphaned pure utils, same incomplete-removal signature (review + tweak) [feat:test-automation-agent-20260927-dead-code-cleanup-batch-b] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Dead-code cleanup batch C — 2 more orphaned pure utils plus 2 dead duplicate functions living inside otherwise-real, used files (review + tweak) [feat:test-automation-agent-20260927-dead-code-cleanup-batch-c] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Fix 3 misplaced test files under app/utils/ that pytest's own config silently never runs — confirmed via OVERNIGHT_PROGRESS.md:1307, where a properly-targeted `backend/tests/test_html_report.py` item was auto-retired as "dead path" because this misplaced file already squatted a similar name (review + tweak) [feat:test-automation-agent-20260927-fix-misplaced-uncollected-tests] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Resolve a stale duplicate frontend test file for FlakeDashboardPage — same "two files, one drifted" pattern the repo already fixed once for pct.js/pct.ts (review + tweak) [feat:test-automation-agent-20260927-resolve-flakedashboard-duplicate-spec] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Add unit test coverage for untested Vue pages, batch A (auth + account-management pages, zero existing test files) (review + tweak) [feat:test-automation-agent-20260927-frontend-page-tests-batch-a] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Add unit test coverage for untested Vue pages, batch B (ops/monitoring dashboards, zero existing test files) (review + tweak) [feat:test-automation-agent-20260927-frontend-page-tests-batch-b] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Frontend polish — lightweight smoke tests for the remaining untested pages/components (mostly-static content, small diffs) (review + tweak) [feat:test-automation-agent-20260927-frontend-polish-tests] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Replace retired Claude model IDs (every LLM call 404s) — backend/app/core/config.py lines  (review + tweak) [feat:test-automation-agent-20260930-replace-retired-claude-model-ids-every-l] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Stop the sync Anthropic client from blocking the event loop — backend/app/services/llm_ser (review + tweak) [feat:test-automation-agent-20260930-stop-the-sync-anthropic-client-from-bloc] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Authenticate and tenant-scope the run WebSocket and broadcast/notify endpoints — backend/a (review + tweak) [feat:test-automation-agent-20260930-authenticate-and-tenant-scope-the-run-we] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Fix cross-tenant baseline lookup in visual regression — backend/app/services/execution_eng (review + tweak) [feat:test-automation-agent-20260930-fix-cross-tenant-baseline-lookup-in-visu] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Fix cross-tenant data mixing in the flake index — backend/app/services/flake_detection.py  (review + tweak) [feat:test-automation-agent-20260930-fix-cross-tenant-data-mixing-in-the-flak] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Enforce billing quota and metering on every run-creation path — only backend/app/routers/t (review + tweak) [feat:test-automation-agent-20260930-enforce-billing-quota-and-metering-on-ev] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Derive tier and role from the DB, not the 24h JWT claims — backend/app/core/auth.py `get_c (review + tweak) [feat:test-automation-agent-20260930-derive-tier-and-role-from-the-db-not-the] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Actually apply rate limiting (slowapi limiter is created but never used) — backend/app/mai (review + tweak) [feat:test-automation-agent-20260930-actually-apply-rate-limiting-slowapi-lim] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Harden Stripe webhook handling — backend/app/services/billing.py `apply_webhook_event`: no (review + tweak) [feat:test-automation-agent-20261001-harden-stripe-webhook-handling-backend-a] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Enforce a global browser concurrency cap — backend/app/services/playwright_service.py crea (review + tweak) [feat:test-automation-agent-20261001-enforce-a-global-browser-concurrency-cap] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Block SSRF via test-plan app_url and navigate steps — backend/app/agents/executor.py (line (review + tweak) [feat:test-automation-agent-20261002-block-ssrf-via-test-plan-app-url-and-nav] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Recover runs orphaned by restarts/deploys — execution_engine.py tracks live runs only in t (review + tweak) [feat:test-automation-agent-20261002-recover-runs-orphaned-by-restarts-deploy] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Add graceful-shutdown drain to the app lifespan — `backend/app/main.py`'s lifespan `yield` (review + tweak) [feat:test-automation-agent-20261002-add-graceful-shutdown-drain-to-the-app-l] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Audit and delete or wire `validate_upload_integrity()` in the uploads service — `backend/a (review + tweak) [feat:test-automation-agent-20261002-audit-and-delete-or-wire-validate-upload] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Audit `backend/app/utils/baseline_lookup.py` for zero callers — this util exists in the ut (review + tweak) [feat:test-automation-agent-20261002-audit-backend-app-utils-baseline-lookup-] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Add DB indexes on `TestFlakeStat.customer_id` and `TestFlakeStat.test_name` — every reques (review + tweak) [feat:test-automation-agent-20261002-add-db-indexes-on-testflakestat-customer] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Rate limiter ignores real client IP on Fly.io — `backend/app/core/rate_limiting.py` uses ` (review + tweak) [feat:test-automation-agent-20261003-rate-limiter-ignores-real-client-ip-on-f] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Misplaced `test_html_report.py` silently drops XSS guard test — `backend/app/utils/test_ht (review + tweak) [feat:test-automation-agent-20261003-misplaced-test-html-report-py-silently-d] ---

# --- 27B-decomposed from roadmap [2026-10-03]: `browser_defaults_test.py` doubly undiscoverable — wrong directory and wrong naming conven (review + tweak) [feat:test-automation-agent-20261003-browser-defaults-test-py-doubly-undiscov] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Add CGN (100.64.0.0/10) and IPv6 ULA SSRF protection to ssrf_guard.py — `backend/app/utils (review + tweak) [feat:test-automation-agent-20261003-add-cgn-100-64-0-0-10-and-ipv6-ula-ssrf-] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Wire `eta.remaining_seconds()` into WebSocket progress events or delete — `backend/app/uti (review + tweak) [feat:test-automation-agent-20261013-wire-eta-remaining-seconds-into-websocke] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Wire `moving_average()` into flake trend smoothing or delete — `backend/app/utils/moving_a (review + tweak) [feat:test-automation-agent-20261013-wire-moving-average-into-flake-trend-smo] ---

# --- 27B-decomposed from roadmap [2026-10-13]: Wire `validate_selection_coverage()` into dry-run response or delete — `backend/app/servic (review + tweak) [feat:test-automation-agent-20261013-wire-validate-selection-coverage-into-dr] ---

# --- deterministic work supply 2026-10-16 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fix `get_live_role` returning wrong role for multi-org users — `backend/app/routers/usage. (review + tweak) [feat:test-automation-agent-20261017-fix-get-live-role-returning-wrong-role-f] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fix `_run_summary()` in public API always returning null `duration_human` — `backend/app/r (review + tweak) [feat:test-automation-agent-20261017-fix-run-summary-in-public-api-always-ret] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fix `derive_run_status` returning "flaky" which is not a valid `TestRunStatus` enum — `bac (review + tweak) [feat:test-automation-agent-20261017-fix-derive-run-status-returning-flaky-wh] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fix `InviteRequest.role` advertising "viewer" as valid but VALID_ROLES rejects it — `backe (review + tweak) [feat:test-automation-agent-20261017-fix-inviterequest-role-advertising-viewe] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fix `_finalize` storing a naive `completed_at` in a timezone-aware column — `backend/app/s (review + tweak) [feat:test-automation-agent-20261017-fix-finalize-storing-a-naive-completed-a] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete dead `get_previous_screenshot_path` function with an inverted filter — `backend/app (review + tweak) [feat:test-automation-agent-20261017-delete-dead-get-previous-screenshot-path] ---

# --- deterministic work supply 2026-10-18 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-18 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-18]: `start_test_run` allows re-executing terminal runs — `backend/app/routers/test_runs.py:216 (review + tweak) [feat:test-automation-agent-20261018-start-test-run-allows-re-executing-termi] ---

# --- 27B-decomposed from roadmap [2026-10-18]: HTML report format=html silently returns empty content — `backend/app/routers/test_runs.py (review + tweak) [feat:test-automation-agent-20261018-html-report-format-html-silently-returns] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `cancel_test_run` overwrites terminal-status runs — `backend/app/routers/test_runs.py:539- (review + tweak) [feat:test-automation-agent-20261018-cancel-test-run-overwrites-terminal-stat] ---

# --- deterministic work supply 2026-10-18 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-18]: `TERMINAL_STATUSES` and `VALID_STATUSES` missing `"flaky"` — `backend/app/utils/run_status (review + tweak) [feat:test-automation-agent-20261018-terminal-statuses-and-valid-statuses-mis] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `run.recovered` webhook event not subscribable — `backend/app/services/recovery.py:77` dis (review + tweak) [feat:test-automation-agent-20261018-run-recovered-webhook-event-not-subscrib] ---

# --- 27B-decomposed from roadmap [2026-10-18]: FLAKY run status is unreachable: call site never passes flaky count — `backend/app/service (review + tweak) [feat:test-automation-agent-20261018-flaky-run-status-is-unreachable-call-sit] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `pause_test_run` and `resume_test_run` lack terminal-state guards — `backend/app/routers/t (review + tweak) [feat:test-automation-agent-20261018-pause-test-run-and-resume-test-run-lack-] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add tests for WebSocket authentication and broadcast logic — `backend/app/utils/ws_auth.py (review + tweak) [feat:test-automation-agent-20261019-add-tests-for-websocket-authentication-a] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add tests for Flake API endpoints — `backend/app/routers/flakes.py:38` (`validate_fix_firs (review + tweak) [feat:test-automation-agent-20261019-add-tests-for-flake-api-endpoints-backen] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add tests for Webhook management endpoints — `backend/app/routers/webhooks.py:125` (`list_ (review + tweak) [feat:test-automation-agent-20261019-add-tests-for-webhook-management-endpoin] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add tests for billing endpoints — `backend/app/routers/billing.py:63` (`get_usage`), `back (review + tweak) [feat:test-automation-agent-20261019-add-tests-for-billing-endpoints-backend-] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add tests for API auth principal resolution — `backend/app/core/api_auth.py:34` (`get_api_ (review + tweak) [feat:test-automation-agent-20261019-add-tests-for-api-auth-principal-resolut] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add tests for visual diffs listing — `backend/app/routers/visual_diffs.py:43` (`list_visua (review + tweak) [feat:test-automation-agent-20261019-add-tests-for-visual-diffs-listing-backe] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add tests for auth endpoints — `backend/app/routers/auth.py:30` (`get_current_user_endpoin (review + tweak) [feat:test-automation-agent-20261019-add-tests-for-auth-endpoints-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `rerun_failed_tests` bypasses monthly run quota — `backend/app/routers/test_runs.py:rerun_ (review + tweak) [feat:test-automation-agent-20261020-rerun-failed-tests-bypasses-monthly-run-] ---

# --- 27B-decomposed from roadmap [2026-10-20]: HTML report always shows "Started: N/A" — `backend/app/utils/html_report.py:27` reads `run (review + tweak) [feat:test-automation-agent-20261020-html-report-always-shows-started-n-a-bac] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `TestRun.flaky_tests` column missing — flaky count discarded after every run — `backend/ap (review + tweak) [feat:test-automation-agent-20261020-testrun-flaky-tests-column-missing-flaky] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `POST /{run_id}/start` silently re-executes PAUSED runs from scratch, discarding all progr (review + tweak) [feat:test-automation-agent-20261020-post-run-id-start-silently-re-executes-p] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `duration_regression` is always NULL for FLAKY runs — `backend/app/services/execution_engi (review + tweak) [feat:test-automation-agent-20261020-duration-regression-is-always-null-for-f] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Delete dead `backend/app/utils/recovery.py` (`find_stale_run_ids`) — zero callers anywhere (review + tweak) [feat:test-automation-agent-20261020-delete-dead-backend-app-utils-recovery-p] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Delete batch of post-round-5 zero-caller utils added since the 2026-09-22 audit — confirme (review + tweak) [feat:test-automation-agent-20261020-delete-batch-of-post-round-5-zero-caller] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Test `get_api_principal` resolution logic — Add unit tests for `backend/app/core/api_auth. (review + tweak) [feat:test-automation-agent-20261020-test-get-api-principal-resolution-logic-] ---

# --- deterministic work supply 2026-10-21 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-21 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-21 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `broadcast_update` and `notify_clients` WebSocket logic — Add unit tests for `backend (review + tweak) [feat:test-automation-agent-20261021-test-broadcast-update-and-notify-clients] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `validate_fix_first_limit` and `list_flakes` — Add unit tests for `backend/app/router (review + tweak) [feat:test-automation-agent-20261021-test-validate-fix-first-limit-and-list-f] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `get_flake_analysis` and `get_fix_first` — Add unit tests for `backend/app/routers/fl (review + tweak) [feat:test-automation-agent-20261021-test-get-flake-analysis-and-get-fix-firs] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `get_flakes_index` and `get_test_trend` — Add unit tests for `backend/app/routers/fla (review + tweak) [feat:test-automation-agent-20261021-test-get-flakes-index-and-get-test-trend] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `list_webhooks` and `get_webhook` — Add unit tests for `backend/app/routers/webhooks. (review + tweak) [feat:test-automation-agent-20261021-test-list-webhooks-and-get-webhook-add-u] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `update_webhook` and `retry_webhook_delivery` — Add unit tests for `backend/app/route (review + tweak) [feat:test-automation-agent-20261021-test-update-webhook-and-retry-webhook-de] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `issue_key` and `revoke_key` — Add unit tests for `backend/app/routers/api_keys.py:68 (review + tweak) [feat:test-automation-agent-20261021-test-issue-key-and-revoke-key-add-unit-t] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `get_healing_history` and `get_healing_stats` — Add unit tests for `backend/app/route (review + tweak) [feat:test-automation-agent-20261021-test-get-healing-history-and-get-healing] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `get_webhook_deliveries` delivery history — Add unit tests for `backend/app/routers/w (review + tweak) [feat:test-automation-agent-20261021-test-get-webhook-deliveries-delivery-his] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test org management endpoints (list, create, switch) — Add unit tests for `backend/app/rou (review + tweak) [feat:test-automation-agent-20261021-test-org-management-endpoints-list-creat] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test org member and invite management — Add unit tests for `backend/app/routers/orgs.py:16 (review + tweak) [feat:test-automation-agent-20261021-test-org-member-and-invite-management-ad] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `update_project_webhook` and invite management — Add unit tests for `backend/app/rout (review + tweak) [feat:test-automation-agent-20261021-test-update-project-webhook-and-invite-m] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test CI integration CRUD endpoints — Add unit tests for `backend/app/routers/ci.py:96` (`c (review + tweak) [feat:test-automation-agent-20261021-test-ci-integration-crud-endpoints-add-u] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test GitHub webhook handlers — Add unit tests for `backend/app/routers/ci.py:245` (`github (review + tweak) [feat:test-automation-agent-20261021-test-github-webhook-handlers-add-unit-te] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `login_user` and `revoke_token` auth flows — Add unit tests for `backend/app/routers/ (review + tweak) [feat:test-automation-agent-20261022-test-login-user-and-revoke-token-auth-fl] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `stripe_webhook` event processing — Add unit tests for `backend/app/routers/billing.p (review + tweak) [feat:test-automation-agent-20261022-test-stripe-webhook-event-processing-add] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Fix O(N) cron scan in _calculate_next_run — `backend/app/routers/ci.py:396` (`_calculate_n (review + tweak) [feat:test-automation-agent-20261022-fix-o-n-cron-scan-in-calculate-next-run-] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Add type="button" to BillingPage upgrade buttons — `frontend/src/pages/BillingPage.vue:33` (review + tweak) [feat:test-automation-agent-20261022-add-type-button-to-billingpage-upgrade-b] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Add aria-label to BrowserSelector select element — `frontend/src/components/BrowserSelecto (review + tweak) [feat:test-automation-agent-20261022-add-aria-label-to-browserselector-select] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Add role="alert" to CiIntegrationsPage error div — `frontend/src/pages/CiIntegrationsPage. (review + tweak) [feat:test-automation-agent-20261022-add-role-alert-to-ciintegrationspage-err] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `update_member_role` and `remove_member` — Add unit tests for `backend/app/routers/or (review + tweak) [feat:test-automation-agent-20261022-test-update-member-role-and-remove-membe] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `create_invite` and `accept_invite` — Add unit tests for `backend/app/routers/orgs.py (review + tweak) [feat:test-automation-agent-20261022-test-create-invite-and-accept-invite-add] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `get_usage` billing endpoint — Add unit tests for `backend/app/routers/billing.py:63` (review + tweak) [feat:test-automation-agent-20261023-test-get-usage-billing-endpoint-add-unit] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `get_artifact` endpoint — Add unit tests for `backend/app/routers/artifacts.py:74` (` (review + tweak) [feat:test-automation-agent-20261023-test-get-artifact-endpoint-add-unit-test] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `create_schedule` CI endpoint — Add unit tests for `backend/app/routers/ci.py:386` (` (review + tweak) [feat:test-automation-agent-20261023-test-create-schedule-ci-endpoint-add-uni] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Reject empty or whitespace-only test names in uploads — `backend/app/routers/uploads.py:10 (review + tweak) [feat:test-automation-agent-20261023-reject-empty-or-whitespace-only-test-nam] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Return 409 for duplicate GitHub integrations per tenant — `backend/app/routers/ci.py:103`  (review + tweak) [feat:test-automation-agent-20261023-return-409-for-duplicate-github-integrat] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `list_integrations` and `delete_integration` — Add unit tests for `backend/app/router (review + tweak) [feat:test-automation-agent-20261023-test-list-integrations-and-delete-integr] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `list_schedules` and `delete_schedule` — Add unit tests for `backend/app/routers/ci.p (review + tweak) [feat:test-automation-agent-20261023-test-list-schedules-and-delete-schedule-] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `run_due` CI scheduler logic — Add unit tests for `backend/app/routers/ci.py:459` (`r (review + tweak) [feat:test-automation-agent-20261023-test-run-due-ci-scheduler-logic-add-unit] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `get_user_by_email` and `list_memberships_for_user` — Add unit tests for `backend/app (review + tweak) [feat:test-automation-agent-20261024-test-get-user-by-email-and-list-membersh] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `list_members` tenancy service — Add unit tests for `backend/app/services/tenancy.py: (review + tweak) [feat:test-automation-agent-20261024-test-list-members-tenancy-service-add-un] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `revoke_key` API key service — Add unit tests for `backend/app/services/api_keys.py:1 (review + tweak) [feat:test-automation-agent-20261024-test-revoke-key-api-key-service-add-unit] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `email_configured` service function — Add unit tests for `backend/app/services/email_ (review + tweak) [feat:test-automation-agent-20261024-test-email-configured-service-function-a] ---

# --- deterministic work supply 2026-10-24 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `notify_recovered_runs` recovery notification logic — Add unit tests for `backend/app (review + tweak) [feat:test-automation-agent-20261024-test-notify-recovered-runs-recovery-noti] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `should_update_github_ci` execution logic — Add unit tests for `backend/app/services/ (review + tweak) [feat:test-automation-agent-20261024-test-should-update-github-ci-execution-l] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `create_rerun_run` execution engine logic — Add unit tests for `backend/app/services/ (review + tweak) [feat:test-automation-agent-20261024-test-create-rerun-run-execution-engine-l] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Use SQL aggregate for monthly usage instead of loading all runs — `backend/app/routers/usa (review + tweak) [feat:test-automation-agent-20261024-use-sql-aggregate-for-monthly-usage-inst] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Remove duplicate query execution in get_failure_patterns — `backend/app/services/knowledge (review + tweak) [feat:test-automation-agent-20261024-remove-duplicate-query-execution-in-get-] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Add type attribute to UploadPage upload button — `frontend/src/pages/UploadPage.vue:30` (` (review + tweak) [feat:test-automation-agent-20261025-add-type-attribute-to-uploadpage-upload-] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Add aria-live to TestPlanEditor result badge for screen reader announcement — `frontend/sr (review + tweak) [feat:test-automation-agent-20261025-add-aria-live-to-testplaneditor-result-b] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `list_visual_diffs` endpoint — Add unit tests for `backend/app/routers/visual_diffs.p (review + tweak) [feat:test-automation-agent-20261025-test-list-visual-diffs-endpoint-add-unit] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Parallelize LLM difficulty classification in plan_phase — `backend/app/agents/orchestrator (review + tweak) [feat:test-automation-agent-20261025-parallelize-llm-difficulty-classificatio] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `get_current_user_endpoint` auth resolution — Add unit tests for `backend/app/routers (review + tweak) [feat:test-automation-agent-20261025-test-get-current-user-endpoint-auth-reso] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `list_org_members` endpoint — Add unit tests for `backend/app/routers/orgs.py:169` (` (review + tweak) [feat:test-automation-agent-20261026-test-list-org-members-endpoint-add-unit-] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Add scope attribute to FlakeDashboard table headers — `frontend/src/pages/FlakeDashboardPa (review + tweak) [feat:test-automation-agent-20261027-add-scope-attribute-to-flakedashboard-ta] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Fix division by zero in SQL order_by for knowledge base queries — `backend/app/services/kn (review + tweak) [feat:test-automation-agent-20261027-fix-division-by-zero-in-sql-order-by-for] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Python SDK typed errors and retries with mocked-transport tests (C3) — `sdk/python/specpil (review + tweak) [feat:test-automation-agent-20261028-python-sdk-typed-errors-and-retries-with] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Public API flake listing plus SDK `list_flakes` (C3/C5) — `backend/app/routers/public_api. (review + tweak) [feat:test-automation-agent-20261028-public-api-flake-listing-plus-sdk-list-f] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Deduplicate GitHub webhook deliveries by `X-GitHub-Delivery` (C7) — `backend/app/routers/c (review + tweak) [feat:test-automation-agent-20261028-deduplicate-github-webhook-deliveries-by] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Retry transient failures when posting GitHub commit statuses (C7) — `backend/app/services/ (review + tweak) [feat:test-automation-agent-20261028-retry-transient-failures-when-posting-gi] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Link the SpecPilot run from the GitHub commit status (C7) — `backend/app/routers/ci.py` `g (review + tweak) [feat:test-automation-agent-20261028-link-the-specpilot-run-from-the-github-c] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Usage page limit warning at 80 percent (C10) — `frontend/src/pages/UsagePage.vue` only tur (review + tweak) [feat:test-automation-agent-20261028-usage-page-limit-warning-at-80-percent-c] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Approve a visual diff as the new baseline (C2) — `backend/app/routers/visual_diffs.py` has (review + tweak) [feat:test-automation-agent-20261028-approve-a-visual-diff-as-the-new-baselin] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Test `should_process_delivery` CI logic — Add unit tests for `backend/app/routers/ci.py:18 (review + tweak) [feat:test-automation-agent-20261028-test-should-process-delivery-ci-logic-ad] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `build_run_url` CI result utility — Add unit tests for `backend/app/utils/ci_result.p (review + tweak) [feat:test-automation-agent-20261029-test-build-run-url-ci-result-utility-add] ---

# --- deterministic work supply 2026-10-29 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-30]: Add 'element_not_exists' assertion for absence checks — `backend/app/agents/executor.py:33 (review + tweak) [feat:test-automation-agent-20261030-add-element-not-exists-assertion-for-abs] ---

# --- 27B-decomposed from roadmap [2026-10-31]: Add aria-label to period selector in UsagePage — `frontend/src/pages/UsagePage.vue:5` (`te (review + tweak) [feat:test-automation-agent-20261031-add-aria-label-to-period-selector-in-usa] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Approve a visual diff from the Visual Regressions page (C2) — `frontend/src/stores/visualD (review + tweak) [feat:test-automation-agent-20261101-approve-a-visual-diff-from-the-visual-re] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Rerun-failed button on the run detail page (C1) — `POST /api/test-runs/{run_id}/rerun-fail (review + tweak) [feat:test-automation-agent-20261101-rerun-failed-button-on-the-run-detail-pa] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Behavioral tests for the rerun-failed endpoint (C1) — `rerun_failed_tests` in `backend/app (review + tweak) [feat:test-automation-agent-20261101-behavioral-tests-for-the-rerun-failed-en] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Deterministic ordering and status filter for public API run listing (C3) — `list_runs` in  (review + tweak) [feat:test-automation-agent-20261101-deterministic-ordering-and-status-filter] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Cancel a run through the public API and SDK (C3) — the public API in `backend/app/routers/ (review + tweak) [feat:test-automation-agent-20261101-cancel-a-run-through-the-public-api-and-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Per-test results endpoint on the public API plus SDK `get_run_results` (C3) — `GET /api/v1 (review + tweak) [feat:test-automation-agent-20261101-per-test-results-endpoint-on-the-public-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: SDK `wait_for_run` polling helper (C3) — `sdk/python/specpilot_sdk/client.py` forces every (review + tweak) [feat:test-automation-agent-20261101-sdk-wait-for-run-polling-helper-c3-sdk-p] ---

# --- 27B-decomposed from roadmap [2026-11-01]: SDK `iter_runs` auto-pagination generator (C3) — `SpecPilotClient.list_runs(skip, limit)`  (review + tweak) [feat:test-automation-agent-20261101-sdk-iter-runs-auto-pagination-generator-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Document `GET /v1/flakes` and the `flakes:read` scope on the developer docs page (C3) — `f (review + tweak) [feat:test-automation-agent-20261101-document-get-v1-flakes-and-the-flakes-re] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Unit tests for `validate_yaml_plan` (C4) — `backend/app/services/test_plan_validation.py:2 (review + tweak) [feat:test-automation-agent-20261101-unit-tests-for-validate-yaml-plan-c4-bac] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Test `webhook_pr_comment` comment processing — Add unit tests for `backend/app/routers/ci. (review + tweak) [feat:test-automation-agent-20261102-test-webhook-pr-comment-comment-processi] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Plan validation rejects executor-supported actions check/uncheck/clear/reload (C4) — `back (review + tweak) [feat:test-automation-agent-20261102-plan-validation-rejects-executor-support] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Plan-level SSRF check reads the wrong key for navigate steps (C4) — `_extract_urls_from_st (review + tweak) [feat:test-automation-agent-20261102-plan-level-ssrf-check-reads-the-wrong-ke] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Run detail screenshots, videos and traces cannot load in the browser because artifact link (review + tweak) [feat:test-automation-agent-20261102-run-detail-screenshots-videos-and-traces] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Visual regression baseline and current images cannot load in the browser because they carr (review + tweak) [feat:test-automation-agent-20261102-visual-regression-baseline-and-current-i] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Plan validator warns that `element_not_exists` is an unknown assertion prefix (C4) — `VALI (review + tweak) [feat:test-automation-agent-20261102-plan-validator-warns-that-element-not-ex] ---

# --- 27B-decomposed from roadmap [2026-11-02]: `cron_matches` disagrees with standard cron and with `next_cron_match` (C8) — in `backend/ (review + tweak) [feat:test-automation-agent-20261102-cron-matches-disagrees-with-standard-cro] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Schedule next-run preview scans minute by minute (C8) — `next_cron_match` in `backend/app/ (review + tweak) [feat:test-automation-agent-20261102-schedule-next-run-preview-scans-minute-b] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Webhook delivery retries permanent 4xx responses (C8) — `_attempt_delivery` in `backend/ap (review + tweak) [feat:test-automation-agent-20261102-webhook-delivery-retries-permanent-4xx-r] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Deterministic ordering for the test run list endpoint (C3) — `list_test_runs` in `backend/ (review + tweak) [feat:test-automation-agent-20261102-deterministic-ordering-for-the-test-run-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Flake dashboard never loads or colors the suite health badge (C5) — `frontend/src/pages/Fl (review + tweak) [feat:test-automation-agent-20261102-flake-dashboard-never-loads-or-colors-th] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Add run_id filter to self-healing history endpoint — `backend/app/routers/self_healing.py: (review + tweak) [feat:test-automation-agent-20261104-add-run-id-filter-to-self-healing-histor] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Plan validation rejects legitimate falsy step values such as `value: 0` (C4) — `validate_p (review + tweak) [feat:test-automation-agent-20261104-plan-validation-rejects-legitimate-falsy] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Executor passes non-string YAML scalars straight to Playwright so numeric inputs fail at r (review + tweak) [feat:test-automation-agent-20261104-executor-passes-non-string-yaml-scalars-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: GitHub webhook triggers a run for every `pull_request` action and for branch deletions (C7 (review + tweak) [feat:test-automation-agent-20261104-github-webhook-triggers-a-run-for-every-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Self-healing history returns too few or no events because LIMIT is applied to results, not (review + tweak) [feat:test-automation-agent-20261104-self-healing-history-returns-too-few-or-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Run detail and public results endpoints return results in undefined order (C3) — `get_test (review + tweak) [feat:test-automation-agent-20261104-run-detail-and-public-results-endpoints-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Login and Signup pages have unannounced errors and no autofill or length hints (C1) — `fro (review + tweak) [feat:test-automation-agent-20261104-login-and-signup-pages-have-unannounced-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: ApiKeys, Notifications and SelfHealing pages show errors without `role="alert"` (C1) — `fr (review + tweak) [feat:test-automation-agent-20261104-apikeys-notifications-and-selfhealing-pa] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Billing, Usage and VisualDiffs pages show errors without `role="alert"` (C1) — `frontend/s (review + tweak) [feat:test-automation-agent-20261104-billing-usage-and-visualdiffs-pages-show] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `POST /api/test-runs` returns an unhandled 500 when the YAML plan's `tests` is null, a num (review + tweak) [feat:test-automation-agent-20261106-post-api-test-runs-returns-an-unhandled-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Run detail page always shows an empty result count, 0% pass rate and never offers "Rerun F (review + tweak) [feat:test-automation-agent-20261106-run-detail-page-always-shows-an-empty-re] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Dashboard stat tiles are always 0 because the page reads camelCase keys the dashboard summ (review + tweak) [feat:test-automation-agent-20261106-dashboard-stat-tiles-are-always-0-becaus] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `POST /api/test-plans/dry-run` crashes with 500 instead of returning `valid: false` for a  (review + tweak) [feat:test-automation-agent-20261106-post-api-test-plans-dry-run-crashes-with] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `validate_plan` raises TypeError (500 on `/api/test-plans/validate` and `/dry-run`) for a  (review + tweak) [feat:test-automation-agent-20261106-validate-plan-raises-typeerror-500-on-ap] ---

# --- 27B-decomposed from roadmap [2026-11-06]: HTML run report lists every test as "Unknown" (C1) — the `format=html` branch of `get_test (review + tweak) [feat:test-automation-agent-20261106-html-run-report-lists-every-test-as-unkn] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A failed test whose exception has an empty message is saved with an empty error (C1) — `Te (review + tweak) [feat:test-automation-agent-20261106-a-failed-test-whose-exception-has-an-emp] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Approving a visual diff leaves it flagged, so it reappears in the Visual Regressions list  (review + tweak) [feat:test-automation-agent-20261106-approving-a-visual-diff-leaves-it-flagge] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Run detail page never updates while a run is in flight (C1) — `frontend/src/pages/TestRunD (review + tweak) [feat:test-automation-agent-20261106-run-detail-page-never-updates-while-a-ru] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Run detail page offers "Resume" on pending runs and "Pause" on initializing runs, both of  (review + tweak) [feat:test-automation-agent-20261106-run-detail-page-offers-resume-on-pending] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Test Runs page silently shows only the 10 newest runs (C1) — `TestRunsPage.vue` calls `sto (review + tweak) [feat:test-automation-agent-20261106-test-runs-page-silently-shows-only-the-1] ---

# --- 27B-decomposed from roadmap [2026-11-06]: GitHub integration accepts unknown event names that can never fire (C7) — `IntegrationCrea (review + tweak) [feat:test-automation-agent-20261106-github-integration-accepts-unknown-event] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Webhook list and detail responses omit `channel`, and the list has no stable order, so the (review + tweak) [feat:test-automation-agent-20261106-webhook-list-and-detail-responses-omit-c] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Notification form controls have no accessible names and the HMAC secret is typed in clear  (review + tweak) [feat:test-automation-agent-20261106-notification-form-controls-have-no-acces] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Placeholder-only inputs on the API Keys, Organizations and CI Integrations pages (C1) — `A (review + tweak) [feat:test-automation-agent-20261106-placeholder-only-inputs-on-the-api-keys-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `cron_matches` in backend/app/utils/cron_match.py only validates the fields it happens to  (review + tweak) [feat:test-automation-agent-20261106-cron-matches-in-backend-app-utils-cron-m] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `verify_github_signature` in backend/app/services/github_ci.py raises TypeError for a non- (review + tweak) [feat:test-automation-agent-20261106-verify-github-signature-in-backend-app-s] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `select_tests_by_risk` in backend/app/utils/test_selection.py crashes the whole run on a m (review + tweak) [feat:test-automation-agent-20261106-select-tests-by-risk-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `backoff_delay_ms` in backend/app/utils/retry_backoff.py raises OverflowError for large at (review + tweak) [feat:test-automation-agent-20261106-backoff-delay-ms-in-backend-app-utils-re] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `build_artifact_path` in backend/app/utils/artifact_paths.py slugifies `test_name` but joi (review + tweak) [feat:test-automation-agent-20261106-build-artifact-path-in-backend-app-utils] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `post_or_update_pr_comment` in backend/app/services/github_ci.py looks for its marker comm (review + tweak) [feat:test-automation-agent-20261106-post-or-update-pr-comment-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `verify_signature` in backend/app/utils/webhook_signing.py: `verify_signature(secret, body (review + tweak) [feat:test-automation-agent-20261106-verify-signature-in-backend-app-utils-we] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `redact_secrets` in backend/app/utils/redact.py both over-redacts and under-redacts: `_SK_ (review + tweak) [feat:test-automation-agent-20261106-redact-secrets-in-backend-app-utils-reda] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `extract_host` in backend/app/utils/hostname.py mangles IPv6 literals and URLs with creden (review + tweak) [feat:test-automation-agent-20261106-extract-host-in-backend-app-utils-hostna] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `detect_type` and `normalize` in backend/app/utils/selector_normalize.py only recognise XP (review + tweak) [feat:test-automation-agent-20261106-detect-type-and-normalize-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-06]: App shell has no skip-to-content link and the `<main>` landmark is not focusable: frontend (review + tweak) [feat:test-automation-agent-20261106-app-shell-has-no-skip-to-content-link-an] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The SPA never updates `document.title` on navigation: frontend/src/router/index.js defines (review + tweak) [feat:test-automation-agent-20261106-the-spa-never-updates-document-title-on-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: frontend/src/pages/TestRunsPage.vue results table has column headers without `scope` and a (review + tweak) [feat:test-automation-agent-20261106-frontend-src-pages-testrunspage-vue-resu] ---

# --- 27B-decomposed from roadmap [2026-11-06]: frontend/src/pages/VisualDiffsPage.vue list table has an empty column header, no header sc (review + tweak) [feat:test-automation-agent-20261106-frontend-src-pages-visualdiffspage-vue-l] ---

# --- 27B-decomposed from roadmap [2026-11-08]: Test `issue_key` API key issuance logic — Add unit tests for `backend/app/routers/api_keys (review + tweak) [feat:test-automation-agent-20261108-test-issue-key-api-key-issuance-logic-ad] ---

# --- 27B-decomposed from roadmap [2026-11-08]: Test `remove_member` org membership deletion — Add unit tests for `backend/app/routers/org (review + tweak) [feat:test-automation-agent-20261108-test-remove-member-org-membership-deleti] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Test `approve_visual_diff` state transition — Add unit tests for `backend/app/routers/visu (review + tweak) [feat:test-automation-agent-20261109-test-approve-visual-diff-state-transitio] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Test webhook CRUD endpoints — Add unit tests for `list_webhooks`, `get_webhook`, and `upda (review + tweak) [feat:test-automation-agent-20261109-test-webhook-crud-endpoints-add-unit-tes] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Test `switch_org` context switching logic — Add unit tests for `backend/app/routers/orgs.p (review + tweak) [feat:test-automation-agent-20261109-test-switch-org-context-switching-logic-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `_attempt_delivery` in backend/app/services/notification_dispatcher.py crashes with TypeEr (review + tweak) [feat:test-automation-agent-20261109-attempt-delivery-in-backend-app-services] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `render_email` in backend/app/services/email_service.py lets a newline in the payload titl (review + tweak) [feat:test-automation-agent-20261109-render-email-in-backend-app-services-ema] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `ConnectionManager.broadcast` in backend/app/services/websocket_service.py raises TypeErro (review + tweak) [feat:test-automation-agent-20261109-connectionmanager-broadcast-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `human_bytes` in backend/app/utils/human_bytes.py shows "1024.0 KB" / "1024.0 MB" just bel (review + tweak) [feat:test-automation-agent-20261109-human-bytes-in-backend-app-utils-human-b] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `sanitize_filename` in backend/app/utils/sanitize_filename.py returns the dot-only names " (review + tweak) [feat:test-automation-agent-20261109-sanitize-filename-in-backend-app-utils-s] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `selector_strength` in backend/app/utils/selector_strength.py rates an XPath `@data-testid (review + tweak) [feat:test-automation-agent-20261109-selector-strength-in-backend-app-utils-s] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `build_healing_event` in backend/app/utils/healing_event.py turns a NaN confidence into th (review + tweak) [feat:test-automation-agent-20261109-build-healing-event-in-backend-app-utils] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `format_duration_ms` and `humanize_duration` in backend/app/utils/duration.py produce garb (review + tweak) [feat:test-automation-agent-20261109-format-duration-ms-and-humanize-duration] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `extract_browser_type` in backend/app/utils/plan_normalizer.py keeps whitespace and mixed  (review + tweak) [feat:test-automation-agent-20261109-extract-browser-type-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `summarize_results` in backend/app/utils/results_summary.py raises ValueError for a NaN or (review + tweak) [feat:test-automation-agent-20261109-summarize-results-in-backend-app-utils-r] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `render_html_report` in backend/app/utils/html_report.py writes the per-test duration into (review + tweak) [feat:test-automation-agent-20261109-render-html-report-in-backend-app-utils-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `create_plan_snapshot` in backend/app/utils/plan_snapshot.py raises TypeError for plans th (review + tweak) [feat:test-automation-agent-20261109-create-plan-snapshot-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `validate_upload_integrity` in backend/app/services/ci_service.py rejects a correct digest (review + tweak) [feat:test-automation-agent-20261109-validate-upload-integrity-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `FailureAnalyzer.categorize_error` in backend/app/agents/analyzer.py crashes with Attribut (review + tweak) [feat:test-automation-agent-20261109-failureanalyzer-categorize-error-in-back] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `ConnectionManager.connect` in backend/app/services/websocket_service.py leaves a dead soc (review + tweak) [feat:test-automation-agent-20261109-connectionmanager-connect-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `validate_plan_async` crashes with AttributeError for a plan that is not a mapping, althou (review + tweak) [feat:test-automation-agent-20261110-validate-plan-async-crashes-with-attribu] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `validate_plan` emits one warning per CHARACTER when a test's `assertions` is a plain stri (review + tweak) [feat:test-automation-agent-20261110-validate-plan-emits-one-warning-per-char] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `validate_email_address` accepts an address with a trailing newline, so `"a@b.co\n"` or `" (review + tweak) [feat:test-automation-agent-20261110-validate-email-address-accepts-an-addres] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `_detect_test_command` treats any comment that merely starts with the letters "/test" as t (review + tweak) [feat:test-automation-agent-20261110-detect-test-command-treats-any-comment-t] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `extract_pr_number` accepts booleans, zero, negative numbers and truncates floats, so a ma (review + tweak) [feat:test-automation-agent-20261110-extract-pr-number-accepts-booleans-zero-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `select_tests` treats a plain-string `tags` value as a set of single characters, so `inclu (review + tweak) [feat:test-automation-agent-20261110-select-tests-treats-a-plain-string-tags-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `build_index_from_rows` never copies a row's `tags` into the index, so the `by_tag` map it (review + tweak) [feat:test-automation-agent-20261110-build-index-from-rows-never-copies-a-row] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `should_retry` raises AttributeError when a failed test's error is not a string, which abo (review + tweak) [feat:test-automation-agent-20261110-should-retry-raises-attributeerror-when-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `normalize_flake_score` turns a NaN score into the maximum flakiness 1.0 - `backend/app/ut (review + tweak) [feat:test-automation-agent-20261110-normalize-flake-score-turns-a-nan-score-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `percentile` fails with the misleading "cannot convert float NaN to integer" for `p=nan` i (review + tweak) [feat:test-automation-agent-20261110-percentile-fails-with-the-misleading-can] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `remaining_seconds` returns a negative ETA when the elapsed time is negative and NaN when  (review + tweak) [feat:test-automation-agent-20261110-remaining-seconds-returns-a-negative-eta] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `validate_yaml_plan` has no test for its two parse-failure branches - `backend/app/service (review + tweak) [feat:test-automation-agent-20261110-validate-yaml-plan-has-no-test-for-its-t] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `_classify_difficulty` in the plan validator has no direct test of its easy/medium/hard ru (review + tweak) [feat:test-automation-agent-20261110-classify-difficulty-in-the-plan-validato] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `select_tests_by_risk` string-score coercion is untested - `backend/app/utils/test_selecti (review + tweak) [feat:test-automation-agent-20261110-select-tests-by-risk-string-score-coerci] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `_event_timestamp` (Stripe `created` to datetime) has no test for its reject branches - `b (review + tweak) [feat:test-automation-agent-20261110-event-timestamp-stripe-created-to-dateti] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `verify_webhook_signature` success and invalid-signature wrapping are untested - `backend/ (review + tweak) [feat:test-automation-agent-20261110-verify-webhook-signature-success-and-inv] ---

# --- 27B-decomposed from roadmap [2026-11-10]: The zero-size-image branches of the visual diff helpers are untested - `backend/app/utils/ (review + tweak) [feat:test-automation-agent-20261110-the-zero-size-image-branches-of-the-visu] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `authenticate_ws_token` swallows the HTTP auth failure and rejects an expired token, but n (review + tweak) [feat:test-automation-agent-20261110-authenticate-ws-token-swallows-the-http-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `is_missing_step_param` and the private `_is_missing_param` in the orchestrator are not te (review + tweak) [feat:test-automation-agent-20261110-is-missing-step-param-and-the-private-is] ---

# --- 27B-decomposed from roadmap [2026-11-10]: The malformed-argument messages of `element_count_equals` and the page-title failure messa (review + tweak) [feat:test-automation-agent-20261110-the-malformed-argument-messages-of-eleme] ---

# --- 27B-decomposed from roadmap [2026-11-10]: The malformed-argument messages of `element_count_at_least` are untested - `backend/app/ag (review + tweak) [feat:test-automation-agent-20261110-the-malformed-argument-messages-of-eleme] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `validate_upload_integrity` is untested for its unreadable-path and hash-mismatch outcomes (review + tweak) [feat:test-automation-agent-20261110-validate-upload-integrity-is-untested-fo] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `_parse_pr_comment_event` raises AttributeError for a webhook whose `comment` is null and  (review + tweak) [feat:test-automation-agent-20261110-parse-pr-comment-event-raises-attributee] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `calculate_usage_metrics` raises TypeError when a run's `total_tests` is None - `backend/a (review + tweak) [feat:test-automation-agent-20261110-calculate-usage-metrics-raises-typeerror] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `_get_installation_token` always fails in the deployed environment because it imports the  (review + tweak) [feat:test-automation-agent-20261110-get-installation-token-always-fails-in-t] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `_get_installation_token` argument validation is untested - `backend/app/services/github_c (review + tweak) [feat:test-automation-agent-20261111-get-installation-token-argument-validati] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `validate_plan` malformed `steps` shapes are untested - `backend/app/services/test_plan_va (review + tweak) [feat:test-automation-agent-20261111-validate-plan-malformed-steps-shapes-are] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `email_service._smtp_send` is never executed by any test - `backend/app/services/email_ser (review + tweak) [feat:test-automation-agent-20261111-email-service-smtp-send-is-never-execute] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `next_cron_match` with only day-of-week restricted is untested - `backend/app/utils/cron_m (review + tweak) [feat:test-automation-agent-20261111-next-cron-match-with-only-day-of-week-re] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `DeliveryDedupe.__len__` is untested - `backend/app/utils/delivery_dedupe.py` `DeliveryDed (review + tweak) [feat:test-automation-agent-20261111-deliverydedupe-len-is-untested-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `normalize_test_plan` error paths are untested - `backend/app/utils/plan_normalizer.py` `n (review + tweak) [feat:test-automation-agent-20261111-normalize-test-plan-error-paths-are-unte] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `validate_ws_token` has no test for its rejection branches - `backend/app/utils/ws_auth.py (review + tweak) [feat:test-automation-agent-20261111-validate-ws-token-has-no-test-for-its-re] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `ConnectionManager.send_personal` error handling is untested - `backend/app/services/webso (review + tweak) [feat:test-automation-agent-20261111-connectionmanager-send-personal-error-ha] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `get_flake_index_data` without a customer and the empty-list shortcut of `get_flake_index_ (review + tweak) [feat:test-automation-agent-20261111-get-flake-index-data-without-a-customer-] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `KnowledgeBaseService.store_success` upsert behaviour is untested - `backend/app/services/ (review + tweak) [feat:test-automation-agent-20261111-knowledgebaseservice-store-success-upser] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The billing webhook's Stripe-unavailable 503 paths are untested - `backend/app/routers/bil (review + tweak) [feat:test-automation-agent-20261111-the-billing-webhook-s-stripe-unavailable] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `is_retryable_status` is never called by a test - `backend/app/utils/retry_backoff.py` `is (review + tweak) [feat:test-automation-agent-20261111-is-retryable-status-is-never-called-by-a] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `update_check_run` summary output and its 65535-character cap are untested - `backend/app/ (review + tweak) [feat:test-automation-agent-20261111-update-check-run-summary-output-and-its-] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `list_uploads` status filter is untested at the service level - `backend/app/services/uplo (review + tweak) [feat:test-automation-agent-20261111-list-uploads-status-filter-is-untested-a] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `update_upload_status` ownership and not-found behaviour are untested - `backend/app/servi (review + tweak) [feat:test-automation-agent-20261111-update-upload-status-ownership-and-not-f] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Remove the duplicated input guard in `duration_bucket.bucket` - `backend/app/utils/duratio (review + tweak) [feat:test-automation-agent-20261111-remove-the-duplicated-input-guard-in-dur] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `tests/utils/test_suite_health.py` contains three identical copies of two tests - `backend (review + tweak) [feat:test-automation-agent-20261111-tests-utils-test-suite-health-py-contain] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `test_websocket_service_type_hints.py` defines `test_cleanup_run_has_return_type_hint` twi (review + tweak) [feat:test-automation-agent-20261111-test-websocket-service-type-hints-py-def] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Run report exports: JUnit XML and CSV — `GET /api/test-runs/{run_id}/report` only offers J (review + tweak) [feat:test-automation-agent-20261111-run-report-exports-junit-xml-and-csv-get] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Run history filter by plan name — the run lists can filter only by status; a user can narr (review + tweak) [feat:test-automation-agent-20261111-run-history-filter-by-plan-name-the-run-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Python SDK convenience methods — the SDK cannot cancel a run, page through results, or cre (review + tweak) [feat:test-automation-agent-20261112-python-sdk-convenience-methods-the-sdk-c] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Flake dashboard: recent results, sorting and filtering — `FlakeDashboardPage.vue` shows on (review + tweak) [feat:test-automation-agent-20261112-flake-dashboard-recent-results-sorting-a] ---

# --- 27B-decomposed from roadmap [2026-11-12]: OpenAPI documentation quality — the generated OpenAPI has no description, no tag descripti (review + tweak) [feat:test-automation-agent-20261112-openapi-documentation-quality-the-genera] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Starter test plan templates — the plan editor opens with one hard-coded example; a user ca (review + tweak) [feat:test-automation-agent-20261112-starter-test-plan-templates-the-plan-edi] ---

# --- 27B-decomposed from roadmap [2026-11-12]: API keys page: choose scopes and copy the new key — `frontend/src/pages/ApiKeysPage.vue` a (review + tweak) [feat:test-automation-agent-20261112-api-keys-page-choose-scopes-and-copy-the] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Self-healing page: filter, search and sort the healed selectors — `frontend/src/pages/Self (review + tweak) [feat:test-automation-agent-20261113-self-healing-page-filter-search-and-sort] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Dashboard pass rate — `frontend/src/pages/DashboardPage.vue` shows total, active, passed a (review + tweak) [feat:test-automation-agent-20261113-dashboard-pass-rate-frontend-src-pages-d] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Organizations page: ordered members, a marker for yourself and a two-step remove — `fronte (review + tweak) [feat:test-automation-agent-20261113-organizations-page-ordered-members-a-mar] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Test plan editor: action reference from the schema endpoint — `GET /api/test-plans/schema` (review + tweak) [feat:test-automation-agent-20261113-test-plan-editor-action-reference-from-t] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Visual diffs page: paging through all flagged results — `GET /api/visual-diffs` already ac (review + tweak) [feat:test-automation-agent-20261115-visual-diffs-page-paging-through-all-fla] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Notification history shows when, which HTTP status and why — `frontend/src/pages/Notificat (review + tweak) [feat:test-automation-agent-20261116-notification-history-shows-when-which-ht] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Run comparison page — a user who wants to know what changed between two runs of a plan has (review + tweak) [feat:test-automation-agent-20261116-run-comparison-page-a-user-who-wants-to-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Schedule form: plain-language cron hint, presets and labelled remove buttons — `frontend/s (review + tweak) [feat:test-automation-agent-20261116-schedule-form-plain-language-cron-hint-p] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Public API reference doc pinned to the OpenAPI schema — the public `/api/v1` API has docst (review + tweak) [feat:test-automation-agent-20261116-public-api-reference-doc-pinned-to-the-o] ---

# --- 27B-decomposed from roadmap [2026-11-16]: SDK command line — a CI job that only needs to list runs or wait for one has to write Pyth (review + tweak) [feat:test-automation-agent-20261116-sdk-command-line-a-ci-job-that-only-need] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Notification endpoint form: readable, grouped event choices — `frontend/src/pages/Notifica (review + tweak) [feat:test-automation-agent-20261116-notification-endpoint-form-readable-grou] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Test plan editor: label the YAML box, name the result table columns and validate from the  (review + tweak) [feat:test-automation-agent-20261116-test-plan-editor-label-the-yaml-box-name] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Test runs list: sort order, a count line and the flaky status — `frontend/src/pages/TestRu (review + tweak) [feat:test-automation-agent-20261116-test-runs-list-sort-order-a-count-line-a] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Run detail timeline: filter by status and search by test name — `frontend/src/pages/TestRu (review + tweak) [feat:test-automation-agent-20261116-run-detail-timeline-filter-by-status-and] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Run detail: copy a failure summary — after a failed run a user has to copy test names and  (review + tweak) [feat:test-automation-agent-20261116-run-detail-copy-a-failure-summary-after-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Usage page: tests remaining this month — `frontend/src/pages/UsagePage.vue` shows `used /  (review + tweak) [feat:test-automation-agent-20261116-usage-page-tests-remaining-this-month-fr] ---

# --- 27B-decomposed from roadmap [2026-11-16]: SDK result summary helpers — a CI script that fetches run results with `SpecPilotClient.ge (review + tweak) [feat:test-automation-agent-20261116-sdk-result-summary-helpers-a-ci-script-t] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Run status reference pinned to the code — the allowed run statuses and transitions live on (review + tweak) [feat:test-automation-agent-20261117-run-status-reference-pinned-to-the-code-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Markdown run report, step 1 of 3 - NEW `backend/app/utils/markdown_report.py` with `escape (review + tweak) [feat:test-automation-agent-20261117-markdown-run-report-step-1-of-3-new-back] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Markdown run report, step 2 of 3 - the module `backend/app/utils/markdown_report.py` from  (review + tweak) [feat:test-automation-agent-20261117-markdown-run-report-step-2-of-3-the-modu] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Markdown run report, step 3 of 3 - the module `backend/app/utils/markdown_report.py` from  (review + tweak) [feat:test-automation-agent-20261117-markdown-run-report-step-3-of-3-the-modu] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Failure grouping by error message, step 1 of 3 - NEW `backend/app/utils/failure_groups.py` (review + tweak) [feat:test-automation-agent-20261117-failure-grouping-by-error-message-step-1] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Failure grouping by error message, step 2 of 3 - the module `backend/app/utils/failure_gro (review + tweak) [feat:test-automation-agent-20261117-failure-grouping-by-error-message-step-2] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Failure grouping by error message, step 3 of 3 - the module `backend/app/utils/failure_gro (review + tweak) [feat:test-automation-agent-20261117-failure-grouping-by-error-message-step-3] ---

# --- 27B-decomposed from roadmap [2026-11-17]: One-line run summary text, step 1 of 2 - NEW `backend/app/utils/run_summary_text.py` with  (review + tweak) [feat:test-automation-agent-20261117-one-line-run-summary-text-step-1-of-2-ne] ---

# --- 27B-decomposed from roadmap [2026-11-17]: One-line run summary text, step 2 of 2 - the module `backend/app/utils/run_summary_text.py (review + tweak) [feat:test-automation-agent-20261117-one-line-run-summary-text-step-2-of-2-th] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Dashboard: relative time and the latest failed run, step 1 of 3 - NEW `frontend/src/utils/ (review + tweak) [feat:test-automation-agent-20261117-dashboard-relative-time-and-the-latest-f] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Dashboard: relative time and the latest failed run, step 2 of 3 - `frontend/src/pages/Dash (review + tweak) [feat:test-automation-agent-20261117-dashboard-relative-time-and-the-latest-f] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Dashboard: relative time and the latest failed run, step 3 of 3 - `frontend/src/pages/Dash (review + tweak) [feat:test-automation-agent-20261117-dashboard-relative-time-and-the-latest-f] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Page window helper for list responses, step 1 of 2 - NEW `backend/app/utils/page_window.py (review + tweak) [feat:test-automation-agent-20261117-page-window-helper-for-list-responses-st] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Page window helper for list responses, step 2 of 2 - the module `backend/app/utils/page_wi (review + tweak) [feat:test-automation-agent-20261117-page-window-helper-for-list-responses-st] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Dashboard metrics reference pinned to the code, step 1 of 1 - NEW `docs/DASHBOARD_METRICS. (review + tweak) [feat:test-automation-agent-20261117-dashboard-metrics-reference-pinned-to-th] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Usage text helpers shared by the web pages, step 1 of 2 - NEW `frontend/src/utils/compactN (review + tweak) [feat:test-automation-agent-20261119-usage-text-helpers-shared-by-the-web-pag] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Usage text helpers shared by the web pages, step 2 of 2 - NEW `frontend/src/utils/passRate (review + tweak) [feat:test-automation-agent-20261119-usage-text-helpers-shared-by-the-web-pag] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Test plan statistics, step 1 of 2 - NEW `backend/app/utils/plan_stats.py` with `plan_stats (review + tweak) [feat:test-automation-agent-20261119-test-plan-statistics-step-1-of-2-new-bac] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Test plan statistics, step 2 of 2 - the module `backend/app/utils/plan_stats.py` from the  (review + tweak) [feat:test-automation-agent-20261119-test-plan-statistics-step-2-of-2-the-mod] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Test plan action reference pinned to the orchestrator, step 1 of 2 - NEW `docs/TEST_PLAN_A (review + tweak) [feat:test-automation-agent-20261120-test-plan-action-reference-pinned-to-the] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Test plan action reference pinned to the orchestrator, step 2 of 2 - `docs/TEST_PLAN_ACTIO (review + tweak) [feat:test-automation-agent-20261120-test-plan-action-reference-pinned-to-the] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Test duration summary helpers, step 1 of 3 - NEW `backend/app/utils/duration_stats.py` wit (review + tweak) [feat:test-automation-agent-20261120-test-duration-summary-helpers-step-1-of-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Test duration summary helpers, step 2 of 3 - the module `backend/app/utils/duration_stats. (review + tweak) [feat:test-automation-agent-20261120-test-duration-summary-helpers-step-2-of-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Test duration summary helpers, step 3 of 3 - the module `backend/app/utils/duration_stats. (review + tweak) [feat:test-automation-agent-20261120-test-duration-summary-helpers-step-3-of-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Shared run status badge classes for the web, step 1 of 2 - NEW `frontend/src/utils/statusB (review + tweak) [feat:test-automation-agent-20261121-shared-run-status-badge-classes-for-the-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Shared run status badge classes for the web, step 2 of 2 - NEW `frontend/src/utils/__tests (review + tweak) [feat:test-automation-agent-20261121-shared-run-status-badge-classes-for-the-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Run result comparison, step 1 of 5 - NEW `backend/app/utils/run_compare.py` with `status_b (review + tweak) [feat:test-automation-agent-20261121-run-result-comparison-step-1-of-5-new-ba] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Run result comparison, step 2 of 5 - the module `backend/app/utils/run_compare.py` from th (review + tweak) [feat:test-automation-agent-20261121-run-result-comparison-step-2-of-5-the-mo] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Run result comparison, step 3 of 5 - the module `backend/app/utils/run_compare.py` and NEW (review + tweak) [feat:test-automation-agent-20261121-run-result-comparison-step-3-of-5-the-mo] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Run result comparison, step 4 of 5 - the module `backend/app/utils/run_compare.py` and NEW (review + tweak) [feat:test-automation-agent-20261121-run-result-comparison-step-4-of-5-the-mo] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Run result comparison, step 5 of 5 - NEW `docs/RUN_COMPARE.md` (title `# Run result compar (review + tweak) [feat:test-automation-agent-20261121-run-result-comparison-step-5-of-5-new-do] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Test plan lint warnings, step 1 of 5 - NEW `backend/app/utils/plan_lint.py` with `PLAN_LIN (review + tweak) [feat:test-automation-agent-20261121-test-plan-lint-warnings-step-1-of-5-new-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Test plan lint warnings, step 2 of 5 - the module `backend/app/utils/plan_lint.py` and NEW (review + tweak) [feat:test-automation-agent-20261121-test-plan-lint-warnings-step-2-of-5-the-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Test plan lint warnings, step 3 of 5 - the module `backend/app/utils/plan_lint.py` and NEW (review + tweak) [feat:test-automation-agent-20261122-test-plan-lint-warnings-step-3-of-5-the-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Test plan lint warnings, step 4 of 5 - the module `backend/app/utils/plan_lint.py` and NEW (review + tweak) [feat:test-automation-agent-20261122-test-plan-lint-warnings-step-4-of-5-the-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Test plan lint warnings, step 5 of 5 - NEW `docs/PLAN_LINT.md` (title `# Test plan lint`)  (review + tweak) [feat:test-automation-agent-20261122-test-plan-lint-warnings-step-5-of-5-new-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Browser and viewport matrix helpers, step 1 of 4 - NEW `backend/app/utils/browser_matrix.p (review + tweak) [feat:test-automation-agent-20261122-browser-and-viewport-matrix-helpers-step] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Browser and viewport matrix helpers, step 2 of 4 - the module `backend/app/utils/browser_m (review + tweak) [feat:test-automation-agent-20261122-browser-and-viewport-matrix-helpers-step] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Browser and viewport matrix helpers, step 3 of 4 - the module `backend/app/utils/browser_m (review + tweak) [feat:test-automation-agent-20261122-browser-and-viewport-matrix-helpers-step] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Browser and viewport matrix helpers, step 4 of 4 - NEW `docs/BROWSER_MATRIX.md` (title `#  (review + tweak) [feat:test-automation-agent-20261122-browser-and-viewport-matrix-helpers-step] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Cron schedule preview, step 1 of 3 - NEW `backend/app/utils/cron_preview.py` with `next_cr (review + tweak) [feat:test-automation-agent-20261122-cron-schedule-preview-step-1-of-3-new-ba] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Cron schedule preview, step 2 of 3 - the module `backend/app/utils/cron_preview.py` and NE (review + tweak) [feat:test-automation-agent-20261122-cron-schedule-preview-step-2-of-3-the-mo] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Cron schedule preview, step 3 of 3 - NEW `docs/CRON_PREVIEW.md` (title `# Cron schedule pr (review + tweak) [feat:test-automation-agent-20261122-cron-schedule-preview-step-3-of-3-new-do] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Webhook event reference pinned to the validator, step 1 of 1 - NEW `docs/WEBHOOK_EVENTS.md (review + tweak) [feat:test-automation-agent-20261122-webhook-event-reference-pinned-to-the-va] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Text helpers for the web app, step 1 of 3 - NEW `frontend/src/utils/listText.ts` exporting (review + tweak) [feat:test-automation-agent-20261123-text-helpers-for-the-web-app-step-1-of-3] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Text helpers for the web app, step 2 of 3 - NEW `frontend/src/utils/truncateMiddle.ts` exp (review + tweak) [feat:test-automation-agent-20261123-text-helpers-for-the-web-app-step-2-of-3] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Text helpers for the web app, step 3 of 3 - NEW `frontend/src/utils/parseDurationInput.ts` (review + tweak) [feat:test-automation-agent-20261123-text-helpers-for-the-web-app-step-3-of-3] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the duration list helper - create `backend/app/utils/duration_report.py` with `duratio (review + tweak) [feat:test-automation-agent-20261123-add-the-duration-list-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the slowest tests helper - in `backend/app/utils/duration_report.py` add `slowest_test (review + tweak) [feat:test-automation-agent-20261123-add-the-slowest-tests-helper-in-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the run durations router - create `backend/app/routers/run_durations.py` with `router  (review + tweak) [feat:test-automation-agent-20261123-add-the-run-durations-router-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the run durations router - in `backend/app/main.py` add `run_durations` to the existi (review + tweak) [feat:test-automation-agent-20261123-wire-the-run-durations-router-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the pass rate to the run summary - in `get_test_run_summary` of `backend/app/routers/t (review + tweak) [feat:test-automation-agent-20261123-add-the-pass-rate-to-the-run-summary-in-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the run link to the run summary - in `get_test_run_summary` of `backend/app/routers/te (review + tweak) [feat:test-automation-agent-20261123-add-the-run-link-to-the-run-summary-in-g] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the fix priority to the flake item - in `_serialize` of `backend/app/routers/flakes.py (review + tweak) [feat:test-automation-agent-20261123-add-the-fix-priority-to-the-flake-item-i] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the sort parameter to the flake list - in `list_flakes` of `backend/app/routers/flakes (review + tweak) [feat:test-automation-agent-20261123-add-the-sort-parameter-to-the-flake-list] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the progress percent helper - create `backend/app/utils/run_progress.py` with `progres (review + tweak) [feat:test-automation-agent-20261123-add-the-progress-percent-helper-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the elapsed helper - in `backend/app/utils/run_progress.py` add `elapsed_seconds(start (review + tweak) [feat:test-automation-agent-20261123-add-the-elapsed-helper-in-backend-app-ut] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the run progress router - create `backend/app/routers/run_progress.py` with `router =  (review + tweak) [feat:test-automation-agent-20261123-add-the-run-progress-router-create-backe] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the run progress router - in `backend/app/main.py` add `run_progress` to the existing (review + tweak) [feat:test-automation-agent-20261123-wire-the-run-progress-router-in-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Make the healing event sort robust to missing values - in `backend/app/utils/sort_healing_ (review + tweak) [feat:test-automation-agent-20261123-make-the-healing-event-sort-robust-to-mi] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the sort parameter to the healing history - in `get_healing_history` of `backend/app/r (review + tweak) [feat:test-automation-agent-20261123-add-the-sort-parameter-to-the-healing-hi] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the comparison table builder - NEW `backend/app/utils/run_compare_table.py` with `comp (review + tweak) [feat:test-automation-agent-20261123-add-the-comparison-table-builder-new-bac] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the compare router and mount it before the run routes - NEW `backend/app/routers/run_c (review + tweak) [feat:test-automation-agent-20261123-add-the-compare-router-and-mount-it-befo] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Pin the compare endpoint behaviour - this step adds no application code and only a test fi (review + tweak) [feat:test-automation-agent-20261123-pin-the-compare-endpoint-behaviour-this-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Register the compare page route - in `frontend/src/router/index.js` add `{ path: '/runs/co (review + tweak) [feat:test-automation-agent-20261123-register-the-compare-page-route-in-front] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Link the runs page to the compare page - in `frontend/src/pages/TestRunsPage.vue` add `<ro (review + tweak) [feat:test-automation-agent-20261123-link-the-runs-page-to-the-compare-page-i] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the run deletion service - NEW `backend/app/services/run_deletion.py` with `async def  (review + tweak) [feat:test-automation-agent-20261123-add-the-run-deletion-service-new-backend] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the delete endpoint and mount it - NEW `backend/app/routers/run_delete.py` with `route (review + tweak) [feat:test-automation-agent-20261123-add-the-delete-endpoint-and-mount-it-new] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Pin the delete endpoint behaviour - this step adds no application code and only a test fil (review + tweak) [feat:test-automation-agent-20261124-pin-the-delete-endpoint-behaviour-this-s] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the delete action to the web store - NEW `frontend/src/stores/runDelete.js` exporting  (review + tweak) [feat:test-automation-agent-20261124-add-the-delete-action-to-the-web-store-n] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add a delete button to the run detail page - in `frontend/src/pages/TestRunDetailPage.vue` (review + tweak) [feat:test-automation-agent-20261124-add-a-delete-button-to-the-run-detail-pa] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the public run report endpoint and mount it - NEW `backend/app/routers/public_reports. (review + tweak) [feat:test-automation-agent-20261124-add-the-public-run-report-endpoint-and-m] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Pin the public run report behaviour - this step adds no application code and only a test f (review + tweak) [feat:test-automation-agent-20261124-pin-the-public-run-report-behaviour-this] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the public flake export endpoint - in `backend/app/routers/public_reports.py` add `GET (review + tweak) [feat:test-automation-agent-20261124-add-the-public-flake-export-endpoint-in-] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Let the SDK read a text response - in `sdk/python/specpilot_sdk/client.py` make `_request` (review + tweak) [feat:test-automation-agent-20261125-let-the-sdk-read-a-text-response-in-sdk-] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the SDK report and flake export methods - in `sdk/python/specpilot_sdk/client.py` add  (review + tweak) [feat:test-automation-agent-20261125-add-the-sdk-report-and-flake-export-meth] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Document the exports in the SDK readme and pin the doc to the client - in `sdk/python/READ (review + tweak) [feat:test-automation-agent-20261125-document-the-exports-in-the-sdk-readme-a] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the settings projection - NEW `backend/app/utils/public_settings.py` with `SECRET_FIEL (review + tweak) [feat:test-automation-agent-20261125-add-the-settings-projection-new-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the settings endpoint and mount it - NEW `backend/app/routers/system_settings.py` with (review + tweak) [feat:test-automation-agent-20261125-add-the-settings-endpoint-and-mount-it-n] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Pin the settings endpoint behaviour - this step adds no application code and only a test f (review + tweak) [feat:test-automation-agent-20261127-pin-the-settings-endpoint-behaviour-this] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Document the settings pinned to the settings class - NEW `docs/LOCAL_SETTINGS.md` (title ` (review + tweak) [feat:test-automation-agent-20261127-document-the-settings-pinned-to-the-sett] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Add the archive builder - NEW `backend/app/utils/artifact_bundle.py` with `unique_member_n (review + tweak) [feat:test-automation-agent-20261127-add-the-archive-builder-new-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Add the archive endpoint and mount it - NEW `backend/app/routers/artifact_bundle.py` with  (review + tweak) [feat:test-automation-agent-20261128-add-the-archive-endpoint-and-mount-it-ne] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Pin the archive endpoint behaviour - this step adds no application code and only a test fi (review + tweak) [feat:test-automation-agent-20261128-pin-the-archive-endpoint-behaviour-this-] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Add the archive download to the web - NEW `frontend/src/stores/artifactBundle.js` exportin (review + tweak) [feat:test-automation-agent-20261129-add-the-archive-download-to-the-web-new-] ---
- [ ] [T1] frontend/src/stores/__tests__/artifactBundle.test.js — Create test file mocking axios and URL methods, including `test('requests the zip as a blob')` to verify GET request with responseType blob. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/artifactBundle.test.js -t "requests the zip as a blob"`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-add-the-archive-download-to-the-web-new-]
- [ ] [T1] frontend/src/stores/artifactBundle.js — Create Pinia setup store exporting `useArtifactBundleStore` with `downloading` and `error` refs and `downloadBundle(runId)` function that performs the blob download logic. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/artifactBundle.test.js -t "requests the zip as a blob"`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-add-the-archive-download-to-the-web-new-]
- [ ] [T2] frontend/src/stores/__tests__/artifactBundle.test.js — Add `test('sets the download filename')` to verify the anchor element has the correct download attribute `run-${runId}-artifacts.zip`. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/artifactBundle.test.js -t "sets the download filename"`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-add-the-archive-download-to-the-web-new-]
- [ ] [T2] frontend/src/stores/__tests__/artifactBundle.test.js — Add `test('failure sets the error')` to verify error ref is set from response detail or fallback message on axios failure. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/artifactBundle.test.js -t "failure sets the error"`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-add-the-archive-download-to-the-web-new-]
- [ ] [T3] frontend/src/stores/artifactBundle.js — Ensure `downloadBundle` correctly handles the success path by creating object URL, clicking anchor, and revoking URL as per spec. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/artifactBundle.test.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-add-the-archive-download-to-the-web-new-]

# --- 27B-decomposed from roadmap [2026-11-29]: Show the archive button on the run detail page - in `frontend/src/pages/TestRunDetailPage. (review + tweak) [feat:test-automation-agent-20261129-show-the-archive-button-on-the-run-detai] ---
- [ ] [T1] frontend/src/stores/artifactBundle.js — Add `downloadBundle(runId)` action that triggers a mock download or fetch for the given run ID. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/artifactBundle.spec.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-show-the-archive-button-on-the-run-detai]
- [ ] [T1] frontend/src/pages/__tests__/TestRunDetailPage-bundle.spec.js — Create test file mocking `artifactBundle` store and other dependencies, including tests for button visibility when no artifacts and click behavior. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/TestRunDetailPage-bundle.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-show-the-archive-button-on-the-run-detai]
- [ ] [T3] frontend/src/pages/TestRunDetailPage.vue — Import `useArtifactBundleStore`, instantiate `bundleStore`, and add the "Download all" button with `v-if="store.artifacts.length > 0"` in the Artifacts section header. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/TestRunDetailPage-bundle.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-show-the-archive-button-on-the-run-detai]
- [ ] [T1] frontend/src/stores/__tests__/artifactBundle.spec.js — Create unit test verifying `downloadBundle` is called with the correct run ID and that `artifacts` state is accessible. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/artifactBundle.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-show-the-archive-button-on-the-run-detai]
- [ ] [T2] frontend/src/pages/__tests__/TestRunDetailPage-bundle.spec.js — Add test case `button is hidden when the run has no artifacts` asserting the button is not rendered when `store.artifacts` is empty. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/TestRunDetailPage-bundle.spec.js -t "button is hidden"`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-show-the-archive-button-on-the-run-detai]
- [ ] [T2] frontend/src/pages/__tests__/TestRunDetailPage-bundle.spec.js — Add test case `button click downloads the bundle for the run id` asserting `bundleStore.downloadBundle` is called with `store.currentRun.id` on click. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/TestRunDetailPage-bundle.spec.js -t "button click"`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-show-the-archive-button-on-the-run-detai]

# --- 27B-decomposed from roadmap [2026-11-29]: Pause and resume schedules — `POST /api/ci/schedules` creates a cron schedule and `DELETE` (review + tweak) [feat:test-automation-agent-20261129-pause-and-resume-schedules-post-api-ci-s] ---
- [ ] [T2] backend/tests/test_ci_schedule_pause.py — Create async tests for pause/resume, tenant isolation, and validation errors using `authenticated_client` and `test_session_factory` VERIFY: `cd backend && python3 -m pytest tests/test_ci_schedule_pause.py -q` (cat:test; multifile:no) [feat:test-automation-agent-20261129-pause-and-resume-schedules-post-api-ci-s]
- [ ] [T3] backend/app/routers/ci.py — Add `ScheduleUpdate` model and `PATCH /schedules/{schedule_id}` endpoint with tenant isolation and 404 handling VERIFY: `cd backend && python3 -m pytest tests/test_ci_schedule_pause.py -q` (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-pause-and-resume-schedules-post-api-ci-s]
- [ ] [T2] frontend/src/stores/ci.js — Add `setScheduleActive(id, active)` function that PATCHes the schedule, updates local state, and handles errors VERIFY: `cd frontend && npx vitest run src/stores/__tests__/ci-schedule-pause.test.js` (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-pause-and-resume-schedules-post-api-ci-s]
- [ ] [T2] frontend/src/stores/__tests__/ci-schedule-pause.test.js — Create unit tests for `setScheduleActive` covering success, state update, and error handling VERIFY: `cd frontend && npx vitest run src/stores/__tests__/ci-schedule-pause.test.js` (cat:test; multifile:no) [feat:test-automation-agent-20261129-pause-and-resume-schedules-post-api-ci-s]
- [ ] [T2] frontend/src/pages/__tests__/CiIntegrationsPage-pause.spec.js — Create component tests verifying button visibility, badge display, and `setScheduleActive` invocation with flipped flag VERIFY: `cd frontend && npx vitest run src/pages/__tests__/CiIntegrationsPage-pause.spec.js` (cat:test; multifile:no) [feat:test-automation-agent-20261129-pause-and-resume-schedules-post-api-ci-s]
- [ ] [T3] frontend/src/pages/CiIntegrationsPage.vue — Add pause/resume button and paused badge to schedule rows with correct `data-testid` attributes and click handlers VERIFY: `cd frontend && npx vitest run src/pages/__tests__/CiIntegrationsPage-pause.spec.js` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-pause-and-resume-schedules-post-api-ci-s]

# --- 27B-decomposed from roadmap [2026-11-29]: Revoke a pending invitation — `POST /api/orgs/{org_id}/invitations` creates an invitation  (review + tweak) [feat:test-automation-agent-20261129-revoke-a-pending-invitation-post-api-org] ---
- [ ] [T1] backend/app/routers/orgs.py — Add `DELETE /{org_id}/invitations/{invite_id}` endpoint with role check, 404/409/403 validation, and row deletion. VERIFY: `cd backend && python3 -m pytest tests/test_orgs_revoke_invite.py -q`. (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-revoke-a-pending-invitation-post-api-org]
- [ ] [T1] frontend/src/stores/orgs.js — Add `async function revokeInvite(orgId, inviteId)` that calls `axios.delete`, updates `invites.value`, and handles errors. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/orgs-revoke-invite.test.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-revoke-a-pending-invitation-post-api-org]
- [ ] [T2] frontend/src/stores/__tests__/orgs-revoke-invite.test.js — Create tests for `revokeInvite` verifying URL construction, list removal on success, and error state preservation on failure. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/orgs-revoke-invite.test.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-revoke-a-pending-invitation-post-api-org]
- [ ] [T1] frontend/src/pages/OrgsPage.vue — Add `<button>` with `data-testid="revoke-invite"` and conditional visibility based on `invite.accepted` status in the invitation list. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/OrgsPage-revoke-invite.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-revoke-a-pending-invitation-post-api-org]
- [ ] [T2] backend/tests/test_orgs_revoke_invite.py — Create test file verifying admin revokes member invite, member gets 403, accepted gets 409, unknown/other-org gets 404, and owner-invite permission logic. VERIFY: `cd backend && python3 -m pytest tests/test_orgs_revoke_invite.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-revoke-a-pending-invitation-post-api-org]
- [ ] [T2] frontend/src/pages/__tests__/OrgsPage-revoke-invite.spec.js — Create tests verifying revoke button visibility for pending/accepted invites and correct store method invocation with IDs. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/OrgsPage-revoke-invite.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-revoke-a-pending-invitation-post-api-org]

# --- 27B-decomposed from roadmap [2026-11-29]: Rename an organization — an organization name is set once at `POST /api/orgs` and the `Org (review + tweak) [feat:test-automation-agent-20261129-rename-an-organization-an-organization-n] ---
- [ ] [T1] backend/app/routers/orgs.py — Add `RenameOrgRequest` model with `name` field validation and `PATCH /{org_id}` endpoint that updates `Organization.name` and `updated_at` for admin/owner roles. VERIFY: `cd backend && python3 -m pytest tests/test_orgs_rename.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-rename-an-organization-an-organization-n]
- [ ] [T1] frontend/src/stores/orgs.js — Add `renameOrg` async function that performs PATCH request, updates local state on success, and handles errors with specific detail message. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/orgs-rename.test.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-rename-an-organization-an-organization-n]
- [ ] [T2] frontend/src/stores/__tests__/orgs-rename.test.js — Create unit tests for `renameOrg` verifying correct API call, state update on success, and error handling. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/orgs-rename.test.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-rename-an-organization-an-organization-n]
- [ ] [T2] frontend/src/pages/__tests__/OrgsPage-rename.spec.js — Create component tests verifying rename button visibility by role, editor interaction flow, and store method invocation. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/OrgsPage-rename.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-rename-an-organization-an-organization-n]
- [ ] [T3] frontend/src/pages/OrgsPage.vue — Add conditional `Rename` button for owner/admin roles that toggles an inline editor with input, Save, and Cancel buttons wired to the store. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/OrgsPage-rename.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-rename-an-organization-an-organization-n]
- [ ] [T2] backend/tests/test_orgs_rename.py — Create test file covering owner/admin rename success, member 403, non-member 404, blank name 422, and name trimming behavior. VERIFY: `cd backend && python3 -m pytest tests/test_orgs_rename.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-rename-an-organization-an-organization-n]

# --- 27B-decomposed from roadmap [2026-11-29]: Accept an invitation from a link — `POST /api/orgs/invitations/{token}/accept` exists and  (review + tweak) [feat:test-automation-agent-20261129-accept-an-invitation-from-a-link-post-ap] ---
- [ ] [T1] frontend/src/stores/auth.ts — Add `acceptInvite` function that POSTs to `/orgs/invitations/{token}/accept`, persists session on success, and handles 404/server errors. VERIFY: `cd frontend && npx vitest run src/tests/auth-accept-invite.test.ts`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-accept-an-invitation-from-a-link-post-ap]
- [ ] [T3] frontend/src/pages/AcceptInvitePage.vue — Create Vue component that reads `route.params.token`, calls `acceptInvite`, and displays status/alert with router links based on result. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/AcceptInvitePage.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-accept-an-invitation-from-a-link-post-ap]
- [ ] [T2] frontend/src/tests/auth-accept-invite.test.ts — Create test file mocking axios to verify `acceptInvite` posts encoded token, persists session, handles 404 with plain message, and keeps server detail. VERIFY: `cd frontend && npx vitest run src/tests/auth-accept-invite.test.ts`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-accept-an-invitation-from-a-link-post-ap]
- [ ] [T4] frontend/src/pages/__tests__/AcceptInvitePage.spec.js — Create test file mocking auth store and router to verify component calls `acceptInvite` with token, shows dashboard link on success, and shows alert on failure. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/AcceptInvitePage.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-accept-an-invitation-from-a-link-post-ap]
- [ ] [T5] frontend/src/router/index.js — Import `AcceptInvitePage` and add route `{ path: '/invite/:token', name: 'AcceptInvite', component: AcceptInvitePage, meta: { requiresAuth: true, title: 'Accept invitation' } }` after `/notifications`. VERIFY: `cd frontend && npx vitest run src/tests/accept-invite-route.test.ts`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-accept-an-invitation-from-a-link-post-ap]

# --- 27B-decomposed from roadmap [2026-11-29]: Not found page for unknown web addresses — `frontend/src/router/index.js` has no catch-all (review + tweak) [feat:test-automation-agent-20261129-not-found-page-for-unknown-web-addresses] ---
- [ ] [T1] frontend/src/pages/NotFoundPage.vue — Add a Vue SFC with `<h1>Page not found</h1>`, `<p>The page you asked for does not exist.</p>`, and `<router-link to="/dashboard">Go to the dashboard</router-link>` VERIFY: `cd frontend && npx vitest run src/pages/__tests__/NotFoundPage.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-not-found-page-for-unknown-web-addresses]
- [ ] [T1] frontend/src/pages/__tests__/NotFoundPage.spec.js — Add Vitest suite stubbing `router-link`, asserting the heading text and the link target/text VERIFY: `cd frontend && npx vitest run src/pages/__tests__/NotFoundPage.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-not-found-page-for-unknown-web-addresses]
- [ ] [T3] frontend/src/router/index.js — Import `NotFoundPage` and append `{ path: '/:pathMatch(.*)*', name: 'NotFound', component: NotFoundPage, meta: { requiresAuth: false, title: 'Page not found' } }` as the last route VERIFY: `cd frontend && npx vitest run src/tests/not-found-route.test.ts`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-not-found-page-for-unknown-web-addresses]
- [ ] [T1] frontend/src/tests/not-found-route.test.ts — Add tests asserting `router.resolve('/no/such/page').name === 'NotFound'`, `/runs` resolves to its specific name, and `NotFound` meta has `requiresAuth: false` VERIFY: `cd frontend && npx vitest run src/tests/not-found-route.test.ts`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-not-found-page-for-unknown-web-addresses]
- [ ] [T2] frontend/src/tests/not-found-route.test.ts — Add test pushing `/missing`, awaiting `router.isReady()`, and asserting `document.title === 'Page not found - SpecPilot'` VERIFY: `cd frontend && npx vitest run src/tests/not-found-route.test.ts`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-not-found-page-for-unknown-web-addresses]

# --- 27B-decomposed from roadmap [2026-11-29]: Clean terminal color codes out of failure messages — Playwright error text carries ANSI es (review + tweak) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur] ---
- [ ] [T1] backend/tests/test_run_report_ansi.py — Add async test seeding a failed run with ANSI error message and asserting cleaned output in report endpoint. VERIFY: `cd backend && python3 -m pytest tests/test_run_report_ansi.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T3] backend/app/services/execution_engine.py — Import `strip_ansi` from `app.utils.strip_ansi` and apply it to `error_message` in `_persist_result` before storing. VERIFY: `cd backend && python3 -m pytest tests/test_persist_result_ansi.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T1] backend/tests/utils/test_strip_ansi_cases.py — Add tests for `strip_ansi` covering color codes, cursor codes, plain text, None/empty, and multiple sequences. VERIFY: `cd backend && python3 -m pytest tests/utils/test_strip_ansi_cases.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T1] backend/tests/test_persist_result_ansi.py — Add test monkeypatching session factory to verify `_persist_result` stores cleaned error message. VERIFY: `cd backend && python3 -m pytest tests/test_persist_result_ansi.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T1] frontend/src/utils/stripAnsi.js — Export `stripAnsi(text)` function that removes ANSI escape sequences using regex and returns empty string for non-strings. VERIFY: `cd frontend && npx vitest run src/utils/__tests__/stripAnsi.test.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T3] frontend/src/pages/TestRunDetailPage.vue — Import `stripAnsi` from `@/utils/stripAnsi` and apply it to `step.error_message` in failure paragraph rendering and copy-summary line. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/TestRunDetailPage-ansi.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T3] backend/app/routers/test_runs.py — Import `strip_ansi` from `app.utils.strip_ansi` and apply it to `error_message` in `get_test_run_report` timeline entries before passing to `diagnoser.categorize_error`. VERIFY: `cd backend && python3 -m pytest tests/test_run_report_ansi.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T1] frontend/src/utils/__tests__/stripAnsi.test.js — Add tests for `stripAnsi` covering color code removal, plain text passthrough, and non-string input. VERIFY: `cd frontend && npx vitest run src/utils/__tests__/stripAnsi.test.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]
- [ ] [T1] frontend/src/pages/__tests__/TestRunDetailPage-ansi.spec.js — Add test mocking stores and verifying ANSI codes are stripped from rendered error messages. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/TestRunDetailPage-ansi.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-clean-terminal-color-codes-out-of-failur]

# --- 27B-decomposed from roadmap [2026-11-29]: Request id and security headers on every response — `backend/app/main.py` adds only the ra (review + tweak) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every] ---
- [ ] [T1] backend/app/utils/response_headers.py — Add `SECURITY_HEADERS` dict and `clean_request_id` function with regex validation and UUID fallback VERIFY: `cd backend && python3 -m pytest tests/utils/test_response_headers.py -q` (cat:python; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]
- [ ] [T2] backend/tests/utils/test_response_headers.py — Add unit tests for `clean_request_id` handling valid, invalid, missing, and security header names VERIFY: `cd backend && python3 -m pytest tests/utils/test_response_headers.py -q` (cat:test; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]
- [ ] [T1] backend/app/core/headers_middleware.py — Add `ResponseHeadersMiddleware` class that injects `X-Request-ID` and security headers into responses VERIFY: `cd backend && python3 -m pytest tests/test_headers_middleware.py -q` (cat:python; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]
- [ ] [T2] backend/tests/test_headers_middleware.py — Add integration tests for middleware behavior including ID generation, echoing, replacement, and header preservation VERIFY: `cd backend && python3 -m pytest tests/test_headers_middleware.py -q` (cat:test; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]
- [ ] [T3] backend/app/main.py — Register `ResponseHeadersMiddleware` after rate limit middleware and update CORS to expose `X-Request-ID` VERIFY: `cd backend && python3 -m pytest tests/test_headers_wired.py -q` (cat:python; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]
- [ ] [T2] backend/tests/test_headers_wired.py — Add end-to-end tests verifying headers are present on `/health` and request IDs are correctly echoed or generated VERIFY: `cd backend && python3 -m pytest tests/test_headers_wired.py -q` (cat:test; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]
- [ ] [T1] docs/RESPONSE_HEADERS.md — Create documentation file with sections for Request ID and Security Headers listing all configured headers VERIFY: `cd backend && python3 -m pytest tests/test_response_headers_doc.py -q` (cat:docs; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]
- [ ] [T2] backend/tests/test_response_headers_doc.py — Add test that validates documentation structure and ensures security header bullets match `SECURITY_HEADERS` dict VERIFY: `cd backend && python3 -m pytest tests/test_response_headers_doc.py -q` (cat:test; multifile:no) [feat:test-automation-agent-20261129-request-id-and-security-headers-on-every]

# --- 27B-decomposed from roadmap [2026-11-29]: Commit and pull request on test runs — `TestRun.commit_sha` and `TestRun.pr_number` are sa (review + tweak) [feat:test-automation-agent-20261129-commit-and-pull-request-on-test-runs-tes] ---
- [ ] [T1] backend/app/utils/run_filters.py — Add `parse_commit_filter` function to validate and normalize commit SHA strings VERIFY: `cd backend && python3 -m pytest tests/utils/test_run_filters.py -q` (cat:python; multifile:no) [feat:test-automation-agent-20261129-commit-and-pull-request-on-test-runs-tes]
- [ ] [T2] backend/tests/utils/test_run_filters.py — Add unit tests for `parse_commit_filter` covering blank, short hex, non-hex, too short, and too long cases VERIFY: `cd backend && python3 -m pytest tests/utils/test_run_filters.py -q` (cat:test; multifile:no) [feat:test-automation-agent-20261129-commit-and-pull-request-on-test-runs-tes]
- [ ] [T4] backend/tests/test_run_list_commit_filter.py — Add async integration tests for list filtering by commit prefix, PR number, combined filters, and invalid commit error handling VERIFY: `cd backend && python3 -m pytest tests/test_run_list_commit_filter.py -q` (cat:test; multifile:no) [feat:test-automation-agent-20261129-commit-and-pull-request-on-test-runs-tes]
- [ ] [T3] backend/app/routers/test_runs.py — Update `list_test_runs` to accept `commit_sha` and `pr_number` query params, apply filters to query/count, and include both fields in response items VERIFY: `cd backend && python3 -m pytest tests/test_run_list_commit_filter.py -q` (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-commit-and-pull-request-on-test-runs-tes]
- [ ] [T5] backend/app/routers/test_runs.py — Update `get_test_run` to include `commit_sha` and `pr_number` in the returned run dictionary VERIFY: `cd backend && python3 -m pytest tests/test_run_detail_commit.py -q` (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-commit-and-pull-request-on-test-runs-tes]

# --- 27B-decomposed from roadmap [2026-11-29]: Slower than usual badge from the stored duration regression flag — `TestRun.duration_regre (review + tweak) [feat:test-automation-agent-20261129-slower-than-usual-badge-from-the-stored-] ---
- [ ] [T1] frontend/src/utils/regressionBadge.js — Add new file exporting `regressionBadge(value)` returning `{ label: 'Slower than usual', cls: 'bg-orange-100 text-orange-800' }` for `true` and `null` otherwise. VERIFY: `cd frontend && npx vitest run src/utils/__tests__/regressionBadge.test.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-slower-than-usual-badge-from-the-stored-]
- [ ] [T3] backend/app/routers/public_api.py — Modify `_run_summary` to include `"duration_regression": run.duration_regression` after `"created_at"`. VERIFY: `cd backend && python3 -m pytest tests/test_public_api_duration_regression.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-slower-than-usual-badge-from-the-stored-]
- [ ] [T5] frontend/src/pages/TestRunDetailPage.vue — Add `regression` computed property using `regressionBadge` and render `<span data-testid="duration-regression">` badge next to status. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/TestRunDetailPage-regression.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-slower-than-usual-badge-from-the-stored-]
- [ ] [T2] frontend/src/utils/__tests__/regressionBadge.test.js — Add new test file with cases for `true`, `false`/`null`, and non-booleans verifying `regressionBadge` output. VERIFY: `cd frontend && npx vitest run src/utils/__tests__/regressionBadge.test.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-slower-than-usual-badge-from-the-stored-]
- [ ] [T4] backend/tests/test_public_api_duration_regression.py — Add new test file verifying `GET /api/v1/runs/{id}` returns `duration_regression` as `True`/`None` and list endpoint includes the key. VERIFY: `cd backend && python3 -m pytest tests/test_public_api_duration_regression.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-slower-than-usual-badge-from-the-stored-]

# --- 27B-decomposed from roadmap [2026-11-29]: Flake scoring reference pinned to the code — the flake score, the badge tiers, the quarant (review + tweak) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co] ---
- [ ] [T1] docs/FLAKE_SCORING.md — Add new document with title `# Flake scoring` and section `## Score` containing the formula description and example bullets `- pass, fail, pass, fail: 1.0` and `- pass, pass, fail: 0.5`. VERIFY: `grep -q "# Flake scoring" docs/FLAKE_SCORING.md && grep -q "## Score" docs/FLAKE_SCORING.md`. (cat:docs; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T1] backend/tests/test_flake_scoring_doc.py — Add new test file asserting `compute_flake_score([True, False, True, False]) == 1.0` and `compute_flake_score([True, True, False]) == 0.5` from `app.utils.flake_score`. VERIFY: `cd backend && python3 -m pytest tests/test_flake_scoring_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T2] backend/tests/test_flake_scoring_doc.py — Extend test to read `docs/FLAKE_SCORING.md` via `Path(__file__).resolve().parents[2] / 'docs' / 'FLAKE_SCORING.md'`, asserting the presence of the title, `## Score` heading, and the two specific example bullets. VERIFY: `cd backend && python3 -m pytest tests/test_flake_scoring_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T1] backend/tests/test_flake_scoring_doc.py — Add assertions for `get_flake_badge(s)["label"]` from `app.utils.flake_indicator` for scores 0.0, 0.05, 0.2, 0.4, and 0.5 mapping to "Stable", "Low", "Medium", "High", and "Critical" respectively. VERIFY: `cd backend && python3 -m pytest tests/test_flake_scoring_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T1] docs/FLAKE_SCORING.md — Add section `## Badges` with bullets `- Stable: 0.0 or less`, `- Low: below 0.1`, `- Medium: below 0.3`, `- High: below 0.5`, and `- Critical: 0.5 or more`. VERIFY: `grep -q "## Badges" docs/FLAKE_SCORING.md && grep -q "- Stable: 0.0 or less" docs/FLAKE_SCORING.md`. (cat:docs; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T2] backend/tests/test_flake_scoring_doc.py — Extend test to verify the five badge labels appear as bullets in `docs/FLAKE_SCORING.md` matching the order and text defined in the `## Badges` section. VERIFY: `cd backend && python3 -m pytest tests/test_flake_scoring_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T1] backend/tests/test_flake_scoring_doc.py — Add assertions for `should_quarantine` and `should_release` from `app.utils.flake_indicator` (or relevant module) verifying logic: `should_quarantine(0.5, 4, 0.5, 4)` is True, `should_quarantine(0.5, 3, 0.5, 4)` is False, `should_release(5, 5)` is True, `should_release(4, 5)` is False. VERIFY: `cd backend && python3 -m pytest tests/test_flake_scoring_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T1] docs/FLAKE_SCORING.md — Add section `## Quarantine` with bullets `- flake_history_window (default 20)`, `- flake_quarantine_threshold (default 0.5)`, `- flake_min_runs_for_quarantine (default 4)`, and `- flake_quarantine_release_after (default 5)`. VERIFY: `grep -q "## Quarantine" docs/FLAKE_SCORING.md && grep -q "- flake_history_window (default 20)" docs/FLAKE_SCORING.md`. (cat:docs; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T2] backend/tests/test_flake_scoring_doc.py — Extend test to import `Settings` from `app.core.config`, compare the four quarantine setting names in the doc against `Settings.model_fields[name].default`, and verify the bullet text matches the defaults. VERIFY: `cd backend && python3 -m pytest tests/test_flake_scoring_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T1] backend/tests/test_flake_scoring_doc.py — Add assertions for `get_flake_status` from `app.utils.flake_indicator` verifying `[1]*19 + [0]` returns "stable", `[1]*7 + [0]*3` returns "flaky", and `[1, 0, 0, 0]` returns "broken". VERIFY: `cd backend && python3 -m pytest tests/test_flake_scoring_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]
- [ ] [T1] docs/FLAKE_SCORING.md — Add section `## Pass rate status` with bullets `- stable: pass rate 95% or more`, `- flaky: pass rate 70% or more`, and `- broken: below 70%`. VERIFY: `grep - [feat:test-automation-agent-20261129-flake-scoring-reference-pinned-to-the-co]

# --- 27B-decomposed from roadmap [2026-11-29]: Sample payloads for webhook events — a user registering a notification endpoint gets only  (review + tweak) [feat:test-automation-agent-20261129-sample-payloads-for-webhook-events-a-use] ---
- [ ] [T1] backend/app/routers/webhooks.py — Extract the event list literal from `list_available_events` into a module-level tuple `AVAILABLE_EVENTS` and update the function to return `list(AVAILABLE_EVENTS)`. VERIFY: `cd backend && python3 -c "from app.routers.webhooks import AVAILABLE_EVENTS; assert len(AVAILABLE_EVENTS) == 11"`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-sample-payloads-for-webhook-events-a-use]
- [ ] [T3] backend/app/utils/webhook_samples.py — Create module with `sample_payload(event: str) -> dict | None` returning structured sample bodies for all events in `AVAILABLE_EVENTS` using fixed run ID `00000000-0000-0000-0000-000000000000`, and `None` for unknown events. VERIFY: `cd backend && python3 -c "from app.utils.webhook_samples import sample_payload; assert sample_payload('run.completed')['data']['passed'] == 3"`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-sample-payloads-for-webhook-events-a-use]
- [ ] [T5] backend/app/routers/webhooks.py — Add `GET /events/{event}/sample` endpoint after `list_available_events` that returns `sample_payload(event)` or 404 with "Unknown event" if None, authenticated like neighboring routes. VERIFY: `cd backend && python3 -c "from app.routers.webhooks import router; assert any(r.path == '/events/{event}/sample' for r in router.routes)"`. (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-sample-payloads-for-webhook-events-a-use]
- [ ] [T2] backend/tests/test_webhook_available_events.py — Create test file verifying `AVAILABLE_EVENTS` has 11 unique entries, contains `run.completed` and `test.failed`, and that the endpoint response matches `list(AVAILABLE_EVENTS)`. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_available_events.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-sample-payloads-for-webhook-events-a-use]
- [ ] [T4] backend/tests/test_webhook_samples.py — Create test file with `test_every_available_event_has_a_sample`, `test_unknown_event_is_none`, `test_run_completed_counts`, and `test_test_events_carry_the_test_name` validating sample payload structure. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_samples.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-sample-payloads-for-webhook-events-a-use]

# --- 27B-decomposed from roadmap [2026-11-29]: Slack messages with the run link and counts — `_slack_body` in `backend/app/services/notif (review + tweak) [feat:test-automation-agent-20261129-slack-messages-with-the-run-link-and-cou] ---
- [ ] [T1] backend/app/utils/slack_message.py — Add `build_slack_text(event: str, payload: dict, base_url: str = "") -> str` that formats title, message, run link (if `run_id` and `base_url` present), and counts line (if `passed`, `failed`, `skipped` present) VERIFY: `cd backend && python3 -c "from app.utils.slack_message import build_slack_text; print(build_slack_text('test', {'title': 'T', 'message': 'M'}))"`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-slack-messages-with-the-run-link-and-cou]
- [ ] [T3] backend/app/services/notification_dispatcher.py — Modify `_slack_body` to return `json.dumps({"text": build_slack_text(event, payload, settings.public_frontend_url)}).encode("utf-8")` and import `build_slack_text` VERIFY: `cd backend && python3 -c "from app.services.notification_dispatcher import _slack_body; print(_slack_body('e', {'title': 'T'}))"`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-slack-messages-with-the-run-link-and-cou]
- [ ] [T2] backend/tests/utils/test_slack_message.py — Add tests `test_title_and_message_only`, `test_run_link_needs_a_base_url`, `test_run_link_format`, `test_counts_line`, `test_non_dict_data_is_ignored`, and `test_event_name_replaces_a_missing_title` for `build_slack_text` VERIFY: `cd backend && python3 -m pytest tests/utils/test_slack_message.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-slack-messages-with-the-run-link-and-cou]
- [ ] [T4] backend/tests/test_notification_dispatcher_slack_text.py — Add tests verifying `_slack_body` includes run link and counts when payload has `data.run_id` and counts, and preserves legacy format when missing VERIFY: `cd backend && python3 -m pytest tests/test_notification_dispatcher_slack_text.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-slack-messages-with-the-run-link-and-cou]
- [ ] [T5] backend/tests/test_notification_dispatcher_slack_text.py — Add async test `test_slack_delivery_body_has_the_link` that mocks `_send_request` and asserts the captured Slack body contains the run link for a `run.completed` event VERIFY: `cd backend && python3 -m pytest tests/test_notification_dispatcher_slack_text.py::test_slack_delivery_body_has_the_link -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-slack-messages-with-the-run-link-and-cou]

# --- 27B-decomposed from roadmap [2026-11-29]: Compare two test plans — a user editing a plan has no way to see what changed against the  (review + tweak) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-] ---
- [ ] [T1] backend/app/utils/plan_diff.py — Add `diff_plans(old, new) -> dict` returning added/removed/changed lists, unchanged count, and settings_changed flag based on `create_plan_snapshot` hashes. VERIFY: `cd backend && python3 -m pytest tests/utils/test_plan_diff_tests.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]
- [ ] [T1] backend/app/utils/plan_diff.py — Add `step_changes(old_test, new_test) -> list[str]` comparing steps by position with 1-based indexing for added/removed/changed. VERIFY: `cd backend && python3 -m pytest tests/utils/test_plan_diff_steps.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]
- [ ] [T1] backend/app/utils/plan_diff.py — Add `format_plan_diff(old, new) -> str` generating human-readable diff lines with prefixes and indented step details. VERIFY: `cd backend && python3 -m pytest tests/utils/test_plan_diff_text.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]
- [ ] [T2] backend/tests/utils/test_plan_diff_tests.py — Add tests for added/removed names, changed steps, unchanged count, settings flag, nameless skipping, and non-dict inputs. VERIFY: `cd backend && python3 -m pytest tests/utils/test_plan_diff_tests.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]
- [ ] [T2] backend/tests/utils/test_plan_diff_steps.py — Add tests for step changes, additions, removals, and identical tests returning empty list. VERIFY: `cd backend && python3 -m pytest tests/utils/test_plan_diff_steps.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]
- [ ] [T2] backend/tests/utils/test_plan_diff_text.py — Add tests for formatted output lines, order of added/removed/changed, and no-difference case. VERIFY: `cd backend && python3 -m pytest tests/utils/test_plan_diff_text.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]
- [ ] [T2] backend/tests/test_test_plans_diff.py — Add async tests for successful diff, identical plans, missing body validation error, and unauthenticated access. VERIFY: `cd backend && python3 -m pytest tests/test_test_plans_diff.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]
- [ ] [T3] backend/app/routers/test_plans.py — Add `DiffBody` model and `POST /diff` endpoint returning diff dict and formatted text, authenticated like `/validate`. VERIFY: `cd backend && python3 -m pytest tests/test_test_plans_diff.py -q`. (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-compare-two-test-plans-a-user-editing-a-]

# --- 27B-decomposed from roadmap [2026-11-29]: Recent results strip on the Flake Dashboard — `GET /api/flakes` already returns each test' (review + tweak) [feat:test-automation-agent-20261129-recent-results-strip-on-the-flake-dashbo] ---
- [ ] [T1] frontend/src/utils/resultStrip.js — Add `stripCells` and `stripSummary` functions handling boolean filtering, slicing to max, and label generation. VERIFY: `cd frontend && npx vitest run src/utils/__tests__/resultStrip.test.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-recent-results-strip-on-the-flake-dashbo]
- [ ] [T2] frontend/src/utils/__tests__/resultStrip.test.js — Add tests for `stripCells` keeping last max entries, skipping non-booleans, labeling pass/fail, and `stripSummary` text generation including empty case. VERIFY: `cd frontend && npx vitest run src/utils/__tests__/resultStrip.test.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-recent-results-strip-on-the-flake-dashbo]
- [ ] [T3] frontend/src/components/ResultStrip.vue — Create component accepting `history` prop, rendering `span` cells with green/red classes based on pass/fail and `aria-label` from summary. VERIFY: `cd frontend && npx vitest run src/components/__tests__/ResultStrip.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-recent-results-strip-on-the-flake-dashbo]
- [ ] [T4] frontend/src/components/__tests__/ResultStrip.spec.js — Add tests verifying cell count matches history length, failure cells have red background class, and `aria-label` contains summary text. VERIFY: `cd frontend && npx vitest run src/components/__tests__/ResultStrip.spec.js`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-recent-results-strip-on-the-flake-dashbo]
- [ ] [T5] frontend/src/pages/FlakeDashboardPage.vue — Import `ResultStrip`, add "Recent" column header after "Runs", and insert `<ResultStrip :history="flake.history" />` in the corresponding table cell. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/FlakeDashboardPage-strip.spec.js`. (cat:vue; multifile:no) [feat:test-automation-agent-20261129-recent-results-strip-on-the-flake-dashbo]

# --- 27B-decomposed from roadmap [2026-11-29]: Usage by day — `GET /api/usage/metrics` returns one total for the chosen period, so a user (review + tweak) [feat:test-automation-agent-20261129-usage-by-day-get-api-usage-metrics-retur] ---
- [ ] [T1] backend/app/utils/usage_by_day.py — Add `bucket_runs_by_day(runs: list[dict], days: int, now: datetime) -> list[dict]` returning exactly `days` entries oldest first with keys `date`, `runs`, `tests`, `passed`, `failed`, handling naive datetimes as UTC and ignoring out-of-window runs. VERIFY: `cd backend && python3 -m pytest tests/utils/test_usage_by_day.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-usage-by-day-get-api-usage-metrics-retur]
- [ ] [T2] backend/tests/utils/test_usage_by_day.py — Add tests `test_returns_one_entry_per_day_oldest_first`, `test_counts_land_on_the_right_day`, `test_runs_outside_the_window_are_ignored`, `test_naive_datetimes_count_as_utc`, `test_missing_counts_are_zero`, and `test_zero_days_is_empty`. VERIFY: `cd backend && python3 -m pytest tests/utils/test_usage_by_day.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-usage-by-day-get-api-usage-metrics-retur]
- [ ] [T3] backend/app/routers/usage.py — Add `GET /daily` endpoint with `@limiter.limit("120/minute")`, `days: int = Query(30, ge=1, le=90)`, loading customer runs in window and returning `{"days": days, "items": bucket_runs_by_day(...)}`. VERIFY: `cd backend && python3 -m pytest tests/test_usage_daily_endpoint.py -q`. (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-usage-by-day-get-api-usage-metrics-retur]
- [ ] [T4] backend/tests/test_usage_daily_endpoint.py — Add async tests verifying response structure, correct aggregation for seeded runs, tenant isolation, and 422 errors for invalid `days` values. VERIFY: `cd backend && python3 -m pytest tests/test_usage_daily_endpoint.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-usage-by-day-get-api-usage-metrics-retur]
- [ ] [T5] frontend/src/stores/usageMetrics.js — Add `daily` ref (default `[]`) and `fetchDaily(days = 30)` function that GETs `${API_BASE}/usage/daily` with params, stores `response.data.items`, and sets error on failure; export both. VERIFY: `cd frontend && npx vitest run src/stores/__tests__/usageMetrics-daily.test.js`. (cat:typescript; multifile:no) [feat:test-automation-agent-20261129-usage-by-day-get-api-usage-metrics-retur]

# --- 27B-decomposed from roadmap [2026-11-29]: Failure categories on the dashboard — `FailureAnalyzer.categorize_error` sorts a failure i (review + tweak) [feat:test-automation-agent-20261129-failure-categories-on-the-dashboard-fail] ---
- [ ] [T1] backend/app/utils/category_counts.py — Add `count_categories(categories: list[str]) -> list[dict]` that normalizes non-string/blank to 'other', calculates `share` as `round(count / total * 100, 1)`, and returns entries ordered by count desc then category asc. VERIFY: `cd backend && python3 -m pytest tests/utils/test_category_counts.py -q`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-failure-categories-on-the-dashboard-fail]
- [ ] [T3] backend/app/routers/failure_categories.py — Add `router = APIRouter(prefix="/api/test-runs", tags=["test-runs"])` and `GET /dashboard/failure-categories` endpoint that queries recent failed `TestResult`s for the customer, categorizes them using `FailureAnalyzer`, and returns `{"total": len(rows), "categories": count_categories([...])}`. VERIFY: `cd backend && python3 -m pytest tests/test_failure_categories_router.py -q`. (cat:endpoint; multifile:no) [feat:test-automation-agent-20261129-failure-categories-on-the-dashboard-fail]
- [ ] [T2] backend/tests/utils/test_category_counts.py — Add tests `test_orders_by_count_then_name`, `test_share_is_a_percentage`, `test_blank_and_non_string_count_as_other`, and `test_empty_list` for `count_categories`. VERIFY: `cd backend && python3 -m pytest tests/utils/test_category_counts.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-failure-categories-on-the-dashboard-fail]
- [ ] [T5] backend/app/main.py — Import `failure_categories` from `app.routers` and add `app.include_router(failure_categories.router)` immediately before `app.include_router(test_runs.router)`. VERIFY: `cd backend && python3 -c "from app.main import app; print('ok')"`. (cat:python; multifile:no) [feat:test-automation-agent-20261129-failure-categories-on-the-dashboard-fail]
- [ ] [T4] backend/tests/test_failure_categories_router.py — Add async tests verifying the endpoint returns correct counts for specific error messages, excludes other customers and passed results, and rejects unauthenticated requests. VERIFY: `cd backend && python3 -m pytest tests/test_failure_categories_router.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-failure-categories-on-the-dashboard-fail]

# --- 27B-decomposed from roadmap [2026-11-29]: Dashboard loading and error states — `frontend/src/pages/DashboardPage.vue` calls `fetchTe (review + tweak) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front] ---
- [ ] [T3] frontend/src/pages/DashboardPage.vue — Modify template to render `<div role="status" aria-live="polite" data-testid="runs-loading">Loading runs</div>` in place of the empty message when `store.loading` is true. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "loading replaces the empty message"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T1] frontend/src/pages/__tests__/DashboardPage-states.spec.js — Add test `empty message shows when loaded with no runs` asserting the empty state message renders when `store.loading` is false, `store.error` is null, and `testRuns` is empty. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "empty message shows when loaded with no runs"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T1] frontend/src/pages/__tests__/DashboardPage-states.spec.js — Add test `error hides the empty message` asserting the "No test runs yet" message is not rendered when `store.error` is set. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "error hides the empty message"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T3] frontend/src/pages/DashboardPage.vue — Modify template to render `<div role="alert" data-testid="dashboard-error">` with error text and a retry button above the stats grid when `store.error` is set, and hide the empty message. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "error shows in an alert"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T1] frontend/src/pages/__tests__/DashboardPage-states.spec.js — Add test `loading replaces the empty message` asserting `<div role="status" aria-live="polite" data-testid="runs-loading">Loading runs</div>` renders when `store.loading` is true and `testRuns` is empty. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "loading replaces the empty message"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T1] frontend/src/pages/__tests__/DashboardPage-states.spec.js — Add test `error shows in an alert` asserting `<div role="alert" data-testid="dashboard-error">` renders with error text when `store.error` is set. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "error shows in an alert"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T3] frontend/src/pages/DashboardPage.vue — Wire the retry button click handler to call `store.fetchTestRuns` and `store.fetchDashboardSummary`. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "retry calls both fetches"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T1] frontend/src/pages/__tests__/DashboardPage-states.spec.js — Add test `retry calls both fetches` asserting clicking `<button type="button" data-testid="dashboard-retry">Try again</button>` calls `fetchTestRuns` and `fetchDashboardSummary`. VERIFY: `cd frontend && npx vitest run src/pages/__tests__/DashboardPage-states.spec.js -t "retry calls both fetches"` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]
- [ ] [T3] frontend/src/pages/DashboardPage.test.js — Add `loading: false` and `error: null` to the `mockStore` object to ensure compatibility with the updated template logic. VERIFY: `cd frontend && npx vitest run src/pages/DashboardPage.test.js src/pages/__tests__/DashboardPage-states.spec.js` (cat:vue; multifile:no) [feat:test-automation-agent-20261129-dashboard-loading-and-error-states-front]

# --- 27B-decomposed from roadmap [2026-11-29]: Webhook signature guide pinned to the code — `sign_payload` and the `X-TAA-Signature` head (review + tweak) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co] ---
- [ ] [T1] docs/WEBHOOK_SIGNATURES.md — Add title `# Verifying webhook signatures`, `## Headers` section with bullets `- X-TAA-Event: the event name` and `- X-TAA-Signature: sha256=<hex digest>, sent only when the endpoint has a secret`, and `## Algorithm` section describing HMAC-SHA256 over raw body bytes with secret, hex encoded, prefixed `sha256=`. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q --collect-only`. (cat:docs; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
- [ ] [T1] backend/tests/test_webhook_signatures_doc.py — Create test file that reads `docs/WEBHOOK_SIGNATURES.md` via `Path(__file__).resolve().parents[2]`, asserts presence of title, both headings, and that `X-TAA-Event` and `X-TAA-Signature` appear in `backend/app/services/notification_dispatcher.py`; assert `sign_payload('s', b'x').startswith('sha256=')`. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
- [ ] [T2] docs/WEBHOOK_SIGNATURES.md — Add `## Python example` section with a fenced `python` block defining `verify(secret: str, body: bytes, header: str) -> bool` using `hmac`, `hashlib`, and `hmac.compare_digest`. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q`. (cat:docs; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
- [ ] [T2] backend/tests/test_webhook_signatures_doc.py — Extend test to extract the first Python code block from the doc using regex, `exec` it into a fresh namespace, and assert `verify('s3cret', b'{"a":1}', sign_payload('s3cret', b'{"a":1}'))` is True, while modified body or wrong secret returns False. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
- [ ] [T2] docs/WEBHOOK_SIGNATURES.md — Add `## Retries` section with bullets `- webhook_max_retries (default N)`, `- webhook_retry_base_ms (default N)`, and `- webhook_timeout_seconds (default N)` populated with actual default values from configuration. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q`. (cat:docs; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
- [ ] [T2] backend/tests/test_webhook_signatures_doc.py — Extend test to parse the retry bullets from the doc and assert each default value matches `Settings.model_fields[name].default` imported from `app.core.config`. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
- [ ] [T2] docs/WEBHOOK_SIGNATURES.md — Add `## Delivery statuses` section with one bullet each for `delivered`, `failed`, `pending`, and `skipped`, briefly describing when each status is recorded. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q`. (cat:docs; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
- [ ] [T2] backend/tests/test_webhook_signatures_doc.py — Extend test to assert the four delivery status bullets exist in the doc and that the strings `"delivered"`, `"failed"`, and `"skipped"` appear in the source text of `backend/app/services/notification_dispatcher.py`. VERIFY: `cd backend && python3 -m pytest tests/test_webhook_signatures_doc.py -q`. (cat:test; multifile:no) [feat:test-automation-agent-20261129-webhook-signature-guide-pinned-to-the-co]
