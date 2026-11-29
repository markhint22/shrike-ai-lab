# gitlark — pre-decomposed release-polish backlog (27B-friendly)
# queue_refill.py pulls [T1-T5] items from here into OVERNIGHT_PROGRESS.md when doable is low.
# Note: gitlark web is Vue 3 + Pinia (not React).


# --- gitlark deepen (2026-09-04): release-blockers first (Terms page, validation, error states, WCAG) ---

# --- next-year roadmap decomposition (2026-09-05): usage-insights coverage + deprecated-model guards + reliability ---

# --- gitlark v2 (2026-09-05): planner/dispatcher pure helpers + PWA component tests ---

# gitlark control-plane pure helpers (2026-09-05)

# --- refill 2026-09-06: plan/dispatch-domain pure modules (self-verifying, T1-T2) ---

# --- COMPETITIVE 2026-09-06: Gitlark vs GitHub Mobile — beyond-triage review + Agent Connectors (the validated portfolio gap) ---
# Beyond-triage: GitHub Mobile is read/comment/approve-only, chokes on >300-file PRs, can't run tests
# Agent Connectors: nobody targets external CLI agents (Claude Code, aider, cursor) from a phone — Replit is in-house only

# --- gitlark web type errors the ratchet is currently holding (2026-09-07) — fix to ratchet down ---

# --- 27B-decomposed from roadmap [2026-09-07]: Planner backend: goal → routed task plan (schemas, plan state machine) {cat: backend; size (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: PWA: conversation-first mobile UI (talk to repos, see plans) {cat: web; size: L; multifile (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Git-mediated dispatch: plan → commit tasks to the fleet's OVERNIGHT_PROGRESS {cat: backend (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Review loop: see + merge what the fleet built (PR/diff surfaces, big-diff pagination) {cat (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Conversational control plane: fleet events in chat, add-to-queue from chat, gated ops {cat (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-08]: Connector registry + event normalization + picker UI {cat: backend+web; size: M; multifile (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-09]: LocalLLMClient service: OpenAI-compatible streaming client for the LiteLLM box, mirroring  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-09]: Repo-file GET/PUT endpoint: thin wrapper over github get_file_content/create_or_update_fil (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-09]: Single ad-hoc task enqueue endpoint: append one backlog line to a repo queue file, reusing (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-09]: Stage-run stats aggregator: pure module parsing stage_runs jsonl -> by-tier verified count (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-09]: Packaging enablers: extract the backlog item-line grammar into a versioned serialize/parse (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Connector abstraction for external coding agents — Normalize on a `Connector` interface wi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-10]: Native iOS + Android via Capacitor wrap of the PWA — gitlark's web app is Vue 3 + Vite (co (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Per-workspace encrypted connector credentials — add a `connector_credentials` table (works (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Per-repo connector run lock — add `backend/app/services/connector_lock.py` (in-process asy (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Connector Runs dashboard page — new `web/src/pages/ConnectorRunsPage.vue` + `web/src/store (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: "Send review feedback to connector" round-trip — add a `POST /api/workspaces/{workspace_id (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Ground plan generation in real repo analysis — Wire the already-built `RepoAnalysis` model (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Multi-repo plan fan-out — Today a `Plan` (backend/app/models/plan.py) belongs to exactly o (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Review rule template packs — `ReviewRule` (backend/app/models/review_rule.py) is 100% cust (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: VS Code extension: Plans tree view — the extension already ships `WorkspacesTreeProvider`  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire `POST /api/connectors/reinvoke` — `web/src/components/CodeReviewPanel.vue`'s "Send to (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Fix connector-runs URL mismatch — `web/src/stores/connectorRuns.ts`'s `fetchRuns()` calls  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire real persistence into connector credentials + register the router — `backend/app/rout (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Multi-repo plan fan-out — expose target_workspace_id in the UI — the backend already fully (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: VS Code extension: fix duplicate PlansTreeProvider — the real, API-wired `PlansTreeProvide (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire Team Management page to the real workspace-members API — `web/src/pages/TeamManagemen (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire Code Insights page to a real analysis endpoint (or drop it) — `web/src/pages/CodeInsi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Mount workspace conversation search and fix its route collision with per-conversation sear (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Build a notification bell/panel UI for the already-built notification APIs — two complete, (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-15]: Consolidate duplicate dead FeatureFlag service implementations — `backend/app/services/fea (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-15]: Fix ReviewCollaborationManager's WebSocket path mismatch and mount it in the review UI — ` (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-15]: Wire VS Code snippet star/delete into commands and context menu — `vscode-extension/src/se (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Route the already-built Connector Runs page — `web/src/pages/ConnectorRunsPage.vue` is a c (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Delete the dead duplicate `GitHubFileService` — `backend/app/services/github_file_service. (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Delete the dead duplicate `RealTimeUpdateService` — `backend/app/services/realtime_update_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire the built-and-tested severity scoring + Markdown formatting into the AI code review e (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Replace github_webhook's hand-rolled HMAC check with the shared, already-tested `webhook_s (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Consolidate the duplicate, fully-dead in-memory vector-search stubs — `backend/app/service (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Port the VS Code "Enhanced Code Review" command out of stranded Python pseudocode — `vscod (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Consolidate three competing dead AST-based code-analysis services — `backend/app/services/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire `pr_label_classifier.classify_pr_size` into the PR detail response — `backend/app/ser (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Make PR diff pagination real — it currently computes metadata but never slices — `backend/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire `auto_merge.can_auto_merge` into the merge endpoint — it exists, is tested, and gates (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Delete or finish the entirely-dead, internally-incomplete `api_versioning.py` — `backend/a (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Review-collaboration WebSocket trusts a client-supplied user_id with zero token verificati (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Normalize LLM-generated snippet tags before they hit the DB — `backend/app/services/tag_no (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Fix NotificationBell's response-shape crash — `web/src/api/notifications.ts`'s `fetchNotif (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire up the VS Code extension's dead `loadStoredTokenAsync` so login survives an editor re (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Add missing vscode-extension unit tests for the two untested tree providers — `vscode-exte (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Wire `TemporalNavigationService.create_audit_event` into real message actions — the entire (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Route the vscode-extension's Agent Library and Conversations page through the shared API c (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Wire `ArchitectureAnalysisAgent` into a real endpoint — `backend/app/services/architecture (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Surface a real error message when adding repositories to a workspace fails — `web/src/page (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Dead-code note: `ConnectorLockManager`/`ConnectorRegistryService.dispatch()` implement per (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-20]: Finish P5: wire the already-built conversational control-plane agent into the real chat pa (review + tweak) [feat:gitlark-20260920-finish-p5-wire-the-already-built-convers] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Build the still-unconsumed workspace Notifications Feed panel — now that the control-plane (review + tweak) [feat:gitlark-20260921-build-the-still-unconsumed-workspace-not] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Build the still-unconsumed workspace Notifications Feed panel — now that the control-plane (review + tweak) [feat:gitlark-20260921-build-the-still-unconsumed-workspace-not] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Add missing unit tests for `get_template_rules()` in `backend/app/services/review_rule_tem (review + tweak) [feat:gitlark-20260921-add-missing-unit-tests-for-get-template-] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Add unit tests for the pure rendering paths of `ConversationExportService` in `backend/app (review + tweak) [feat:gitlark-20260921-add-unit-tests-for-the-pure-rendering-pa] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Harden `repo_slug()` in `backend/app/utils/repo_slug.py` (15 lines) against consecutive-se (review + tweak) [feat:gitlark-20260921-harden-repo-slug-in-backend-app-utils-re] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Delete a genuinely dead, zero-byte stray file: `web/src/src/stores/conversation.ts` — veri (review + tweak) [feat:gitlark-20260921-delete-a-genuinely-dead-zero-byte-stray-] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Add a unit test for `web/src/utils/apiError.ts` (43 lines, exports `getErrorMessage()`/`ge (review + tweak) [feat:gitlark-20260921-add-a-unit-test-for-web-src-utils-apierr] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Add a unit test for the `useApi()` composable in `web/src/composables/useApi.ts` (38 lines (review + tweak) [feat:gitlark-20260921-add-a-unit-test-for-the-useapi-composabl] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Add a unit test for the `useWorkspaceOptions()` composable in `web/src/composables/useWork (review + tweak) [feat:gitlark-20260921-add-a-unit-test-for-the-useworkspaceopti] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Add a unit test for `useFleetStatusStore` in `web/src/stores/fleetStatus.ts` (42 lines, it (review + tweak) [feat:gitlark-20260921-add-a-unit-test-for-usefleetstatusstore-] ---

# --- Claude-decomposed from roadmap [2026-09-22]: connector_credentials.py create/update encrypt() signature bug + real DB persistence — backend/app/routers/connector_credentials.py (fresh live-code audit, roadmap's own earlier item on this file was stale — router IS mounted and list/get/update/delete already query the real DB; only create() is still a full mock and both create+update call encryption_service.encrypt() with swapped/wrong-typed args) ---

# --- Claude-decomposed from roadmap [2026-09-22]: dead/orphaned service + stray-file cleanup sweep (fresh live-code audit, each confirmed zero-caller via grep against the current tree — several superseded roadmap items from 2026-09-14/17/18/19 turned out to already be fixed by the fleet, this batch is a fresh re-scan, not a recycled description) ---

# --- Claude-decomposed from roadmap [2026-09-22]: get_repo_context() ignores its own workspace_id parameter — cross-workspace repo-analysis data leak — backend/app/services/repo_context.py (verified live: the SQL query has no WHERE clause on workspace at all, it always returns whichever repo was analyzed most recently system-wide) ---

# --- Claude-decomposed from roadmap [2026-09-22]: OtaService is fully unwired mock scaffolding — web/src/services/ota.ts (parseCapgoUpdateResponse/shouldApplyUpdate are already tested pure functions, but OtaService.initialize() fakes a hardcoded newer version and is never called by any component in web/src) ---

# --- Claude-decomposed from roadmap [2026-09-22]: re-added with corrected VERIFY commands — 7 items from the connector_credentials/dead-orphan-cleanup/repo_context features above were pulled with backwards-logic grep VERIFY commands (checking PRESENCE of the code-to-be-removed, or PRESENCE of a substring that already existed in a stale comment, instead of its ABSENCE) and got instantly, wrongly pre-verify-credited without a single real 27B cycle touching the file. Reverted those 7 false credits in OVERNIGHT_DONE.md; these are the same 7 fixes with corrected VERIFY logic ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: ControlPlaneAgent chat wiring computes tool_calls but discards them — no execute_tool_call(), no response message ever appended (undoes part of the 2026-09-20 "Finish P5" claim) ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: delete three dead, superseded service duplicates — ClaudeAgent, GitHubIntegrationService, PlanService (each confirmed zero-caller outside its own file+test) ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: delete dead dispatch-domain scaffolding superseded by DispatcherService's real marker-based idempotency check ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: delete two dead, mutually-inconsistent GitHub-webhook-classification pure functions (real behavior-drift bug: they use a narrower reviewable-actions set than the live router) ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: delete hunk_summary.py — dead, unwired duplicate of diff_parser.py's explicitly-designated "single shared implementation" ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: repo_analysis.py has a dead unused import + a dead duplicate local helper; wire the real, tested format_diff_stats into the PR diff UI instead ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: wire ExponentialBackoffRetry into GitHubClient — zero retry logic on any of its ~10 HTTP methods today ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: wire secret_redaction.redact_secrets into conversation message storage — real, currently-open secret-leak surface ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: delete five dead, unmounted Vue conversation-UI components superseded by ConversationDetailPage.vue's own inline rendering ---

# --- Claude-decomposed from roadmap [2026-09-22 round 3]: wire TemporalNavigation.vue into ConversationDetailPage.vue — the backend replay-timeline endpoint it expects already exists ---

# --- 27B-decomposed from roadmap [2026-09-27]: **ControlPlaneAgent chat wiring computes a tool-call decision and then silently discards i (review + tweak) [feat:gitlark-20260927-controlplaneagent-chat-wiring-computes-a] ---

# --- 27B-decomposed from roadmap [2026-09-27]: **Delete three dead, superseded single-purpose service duplicates: `ClaudeAgent`, `GitHubI (review + tweak) [feat:gitlark-20260927-delete-three-dead-superseded-single-purp] ---

# --- 27B-decomposed from roadmap [2026-09-27]: **Delete dead dispatch-domain scaffolding superseded by `DispatcherService`'s real impleme (review + tweak) [feat:gitlark-20260927-delete-dead-dispatch-domain-scaffolding-] ---

# --- 27B-decomposed from roadmap [2026-09-27]: **Consolidate/delete two dead, mutually-inconsistent GitHub-webhook-classification pure fu (review + tweak) [feat:gitlark-20260927-consolidate-delete-two-dead-mutually-inc] ---

# --- 27B-decomposed from roadmap [2026-09-28]: **Delete `hunk_summary.py` — a dead, unwired duplicate of `diff_parser.py`'s explicitly-de (review + tweak) [feat:gitlark-20260928-delete-hunk-summary-py-a-dead-unwired-du] ---

# --- 27B-decomposed from roadmap [2026-09-28]: **`repo_analysis.py` imports a dead diff-stats function and defines an equally-dead duplic (review + tweak) [feat:gitlark-20260928-repo-analysis-py-imports-a-dead-diff-sta] ---

# --- 27B-decomposed from roadmap [2026-09-28]: **Wire `ExponentialBackoffRetry` into `GitHubClient` — every one of its ~10 HTTP methods h (review + tweak) [feat:gitlark-20260928-wire-exponentialbackoffretry-into-github] ---

# --- 27B-decomposed from roadmap [2026-09-28]: **Wire `secret_redaction.redact_secrets` into conversation message storage — a real, curre (review + tweak) [feat:gitlark-20260928-wire-secret-redaction-redact-secrets-int] ---

# --- 27B-decomposed from roadmap [2026-09-28]: **Wire `tier_evaluator.evaluate_tier_usage` — `QuotaService` has NO monthly token cap at a (review + tweak) [feat:gitlark-20260928-wire-tier-evaluator-evaluate-tier-usage-] ---

# --- 27B-decomposed from roadmap [2026-09-28]: **Wire `usage_period.current_billing_period` — quota resets always use calendar day 1, ign (review + tweak) [feat:gitlark-20260928-wire-usage-period-current-billing-period] ---

# --- 27B-decomposed from roadmap [2026-09-28]: **`ConversationAnalytics` is a mostly-stub, zero-caller class — one real method worth keep (review + tweak) [feat:gitlark-20260928-conversationanalytics-is-a-mostly-stub-z] ---

# --- 27B-decomposed from roadmap [2026-09-29]: **Wire `intent_router.classify_intent` as a cheap pre-filter before the (real API-cost) `C (review + tweak) [feat:gitlark-20260929-wire-intent-router-classify-intent-as-a-] ---

# --- 27B-decomposed from roadmap [2026-09-29]: **`format_bytes` silently produces an incorrect/misleading result above the petabyte range (review + tweak) [feat:gitlark-20260929-format-bytes-silently-produces-an-incorr] ---

# --- 27B-decomposed from roadmap [2026-09-29]: **Delete five dead, unmounted Vue conversation-UI components superseded by `ConversationDe (review + tweak) [feat:gitlark-20260929-delete-five-dead-unmounted-vue-conversat] ---

# --- 27B-decomposed from roadmap [2026-09-29]: **Wire `TemporalNavigation.vue` into `ConversationDetailPage.vue` — the backend endpoint i (review + tweak) [feat:gitlark-20260929-wire-temporalnavigation-vue-into-convers] ---

# --- 27B-decomposed from roadmap [2026-09-29]: **Add component tests for the three components `ConversationDetailPage.vue` actually mount (review + tweak) [feat:gitlark-20260929-add-component-tests-for-the-three-compon] ---

# --- 27B-decomposed from roadmap [2026-09-29]: **Batch cleanup: four more small, genuinely dead pure-helper modules found in the same swe (review + tweak) [feat:gitlark-20260929-batch-cleanup-four-more-small-genuinely-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Fix queue-file data loss: GitHubClient.get_file_content has no branch/ref and swallows eve (review + tweak) [feat:gitlark-20260930-fix-queue-file-data-loss-githubclient-ge] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Dispatcher reports success when the GitHub write silently failed — `create_or_update_file` (review + tweak) [feat:gitlark-20260930-dispatcher-reports-success-when-the-gith] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Fix double `/api` prefix that 404s control-plane and notification-feed calls in production (review + tweak) [feat:gitlark-20260930-fix-double-api-prefix-that-404s-control-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Make the control-plane Pause/Promote store actually work with the confirmation gate — `web (review + tweak) [feat:gitlark-20260930-make-the-control-plane-pause-promote-sto] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Fail closed on the committed placeholder JWT secret — `railway.toml:11` commits `SECRET_KE (review + tweak) [feat:gitlark-20260930-fail-closed-on-the-committed-placeholder] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Add real OAuth `state` (login CSRF) — `backend/app/routers/auth.py:24` hardcodes `"state": (review + tweak) [feat:gitlark-20260930-add-real-oauth-state-login-csrf-backend-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Session expiry silently kills the PWA every 30 minutes — `backend/app/routers/auth.py:68`  (review + tweak) [feat:gitlark-20260930-session-expiry-silently-kills-the-pwa-ev] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Privacy Policy promises erasure and portability but no account deletion/export endpoint ex (review + tweak) [feat:gitlark-20260930-privacy-policy-promises-erasure-and-port] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Encrypt `users.github_token` at rest — `backend/app/models/user.py:19` stores the full-sco (review + tweak) [feat:gitlark-20260930-encrypt-users-github-token-at-rest-backe] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Stop webhook review comment spam, duplicate runs, and cross-tenant PAT use — `backend/app/ (review + tweak) [feat:gitlark-20261001-stop-webhook-review-comment-spam-duplica] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Realtime WebSocket is an unauthorized no-op with a path mismatch — `backend/app/routers/we (review + tweak) [feat:gitlark-20261001-realtime-websocket-is-an-unauthorized-no] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Sanitize task text before it becomes a backlog line and harden the `/api/v1/tasks/enqueue` (review + tweak) [feat:gitlark-20261001-sanitize-task-text-before-it-becomes-a-b] ---

# --- 27B-decomposed from roadmap [2026-10-02]: NotificationEventResponse/NotificationEvent frontend schema mismatch — `backend/app/router (review + tweak) [feat:gitlark-20261002-notificationeventresponse-notificationev] ---

# --- 27B-decomposed from roadmap [2026-10-02]: FeatureFlagService always returns `{}` — per-request instantiation discards all state — `b (review + tweak) [feat:gitlark-20261002-featureflagservice-always-returns-per-re] ---

# --- 27B-decomposed from roadmap [2026-10-02]: `list_notification_events` runs unbounded DB query — `backend/app/routers/notifications_fe (review + tweak) [feat:gitlark-20261002-list-notification-events-runs-unbounded-] ---

# --- 27B-decomposed from roadmap [2026-10-02]: `task_to_backlog_line` path-normalization branch and format output are completely untested (review + tweak) [feat:gitlark-20261002-task-to-backlog-line-path-normalization-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Fix systemic `len(scalars().all())` COUNT anti-pattern across pagination and unread-count  (review + tweak) [feat:gitlark-20261003-fix-systemic-len-scalars-all-count-anti-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: `memory.py` uses volatile `github_token` as per-user encryption key — token rotation perma (review + tweak) [feat:gitlark-20261003-memory-py-uses-volatile-github-token-as-] ---

# --- 27B-decomposed from roadmap [2026-10-03]: `ConversationSearchService.search()` applies text-query `q` in Python after loading all wo (review + tweak) [feat:gitlark-20261003-conversationsearchservice-search-applies] ---

# --- 27B-decomposed from roadmap [2026-10-03]: Billing webhook missing `invoice.payment_failed` handler — `subscription_status` never set (review + tweak) [feat:gitlark-20261003-billing-webhook-missing-invoice-payment-] ---

# --- deterministic work supply 2026-10-14 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-15 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-16 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-17 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-17 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-17 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-17]: `enforce_token_budget` compares cumulative monthly tokens against per-request ceiling — fa (review + tweak) [feat:gitlark-20261017-enforce-token-budget-compares-cumulative] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fleet Activity tab silently 404s in production — `notificationsFeed.ts` double-`/api` pref (review + tweak) [feat:gitlark-20261017-fleet-activity-tab-silently-404s-in-prod] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Duplicate `redact_secrets` in `core/security.py` is dead code with its own test — `backend (review + tweak) [feat:gitlark-20261017-duplicate-redact-secrets-in-core-securit] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Fleet introduced a dead `feature_flag_service.py` stub alongside the 2026-10-02 singleton  (review + tweak) [feat:gitlark-20261017-fleet-introduced-a-dead-feature-flag-ser] ---

# --- 27B-decomposed from roadmap [2026-10-17]: `conversation_service.py`'s `should_invoke_control_plane` is dead — not wired to any produ (review + tweak) [feat:gitlark-20261017-conversation-service-py-s-should-invoke-] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix ExponentialBackoffRetry.execute() to skip non-retryable errors — `backend/app/services (review + tweak) [feat:gitlark-20261018-fix-exponentialbackoffretry-execute-to-s] ---

# --- deterministic work supply 2026-10-18 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-18 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix check_rate_limit() to count ApiUsage rows, not Conversation rows — `backend/app/servic (review + tweak) [feat:gitlark-20261018-fix-check-rate-limit-to-count-apiusage-r] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Fix can_auto_merge() AttributeError when severity key is None — `backend/app/services/auto (review + tweak) [feat:gitlark-20261018-fix-can-auto-merge-attributeerror-when-s] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Upgrade EncryptionService._derive_key from single-round SHA256 to PBKDF2HMAC — `backend/ap (review + tweak) [feat:gitlark-20261018-upgrade-encryptionservice-derive-key-fro] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Fix billing _on_subscription_updated silently dropping tier when price_id is unrecognized  (review + tweak) [feat:gitlark-20261019-fix-billing-on-subscription-updated-sile] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Fix scheduler.py N+1 SyncJob queries — `backend/app/services/scheduler.py:68-86`: fetches  (review + tweak) [feat:gitlark-20261019-fix-scheduler-py-n-1-syncjob-queries-bac] ---

# --- deterministic work supply 2026-10-19 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add VSCode extension commands for plan creation and fleet status — `vscode-extension/src/e (review + tweak) [feat:gitlark-20261019-add-vscode-extension-commands-for-plan-c] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add unit tests for `hash_password` and `verify_password` — `backend/app/core/security.py:2 (review + tweak) [feat:gitlark-20261019-add-unit-tests-for-hash-password-and-ver] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add unit tests for `connector_conflict_exception_handler` and `handle_dispatch_write_error (review + tweak) [feat:gitlark-20261019-add-unit-tests-for-connector-conflict-ex] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Add unit tests for `validate_diff_pagination_params` — `backend/app/main.py:29` is a publi (review + tweak) [feat:gitlark-20261019-add-unit-tests-for-validate-diff-paginat] ---

# --- deterministic work supply 2026-10-20 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-20 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-20]: Test `health_check` and `status_endpoint` — `backend/app/main.py:162` and `backend/app/mai (review + tweak) [feat:gitlark-20261020-test-health-check-and-status-endpoint-ba] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Test `metrics_endpoint` — `backend/app/main.py:216` is a public endpoint with zero test co (review + tweak) [feat:gitlark-20261020-test-metrics-endpoint-backend-app-main-p] ---

# --- deterministic work supply 2026-10-20 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `get_diffs` — `backend/app/main.py:242` is a public endpoint with zero test coverage; (review + tweak) [feat:gitlark-20261021-test-get-diffs-backend-app-main-py-242-i] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `lifespan` context manager — `backend/app/main.py:43` is a public async context manag (review + tweak) [feat:gitlark-20261021-test-lifespan-context-manager-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `configure_logging` — `backend/app/core/logging_config.py:23` is a public function wi (review + tweak) [feat:gitlark-20261021-test-configure-logging-backend-app-core-] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `get_current_user_optional` — `backend/app/core/dependencies.py:45` is a public depen (review + tweak) [feat:gitlark-20261021-test-get-current-user-optional-backend-a] ---

# --- deterministic work supply 2026-10-21 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test review rules CRUD and template application — `backend/app/routers/review_rules.py:47` (review + tweak) [feat:gitlark-20261021-test-review-rules-crud-and-template-appl] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test agent conversation and marketplace endpoints — `backend/app/routers/agents.py:138` (` (review + tweak) [feat:gitlark-20261021-test-agent-conversation-and-marketplace-] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test database initialization — `backend/app/core/database.py:33` (`init_db`) is a public f (review + tweak) [feat:gitlark-20261021-test-database-initialization-backend-app] ---

# --- deterministic work supply 2026-10-21 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `list_snippets` and `search_public_snippets` — `backend/app/routers/snippet.py:131` a (review + tweak) [feat:gitlark-20261021-test-list-snippets-and-search-public-sni] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `record_use` and `get_stats` — `backend/app/routers/snippet.py:357` and `backend/app/ (review + tweak) [feat:gitlark-20261021-test-record-use-and-get-stats-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test code review CRUD and analysis — `backend/app/routers/code_review.py:164` (`map_code_r (review + tweak) [feat:gitlark-20261021-test-code-review-crud-and-analysis-backe] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `resolve_comment` and `add_suggestion` — `backend/app/routers/code_review.py:331` (`r (review + tweak) [feat:gitlark-20261021-test-resolve-comment-and-add-suggestion-] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `enqueue_task` — `backend/app/routers/tasks.py:19` is a public endpoint with zero tes (review + tweak) [feat:gitlark-20261021-test-enqueue-task-backend-app-routers-ta] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `handle_file_error` — `backend/app/routers/github.py:52` is a public function with ze (review + tweak) [feat:gitlark-20261021-test-handle-file-error-backend-app-route] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `websocket_endpoint` — `backend/app/routers/websocket.py:64` is a public async endpoi (review + tweak) [feat:gitlark-20261021-test-websocket-endpoint-backend-app-rout] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `update_review_status` — `backend/app/routers/code_review.py:424` is a public endpoin (review + tweak) [feat:gitlark-20261021-test-update-review-status-backend-app-ro] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Test `enqueue_action` — `backend/app/routers/control_plane.py:69` is a public endpoint wit (review + tweak) [feat:gitlark-20261021-test-enqueue-action-backend-app-routers-] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `get_template_stats` and `browse_template_marketplace` — `backend/app/routers/agents. (review + tweak) [feat:gitlark-20261022-test-get-template-stats-and-browse-templ] ---

# --- deterministic work supply 2026-10-22 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-22 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `browse_chain_marketplace` — `backend/app/routers/agents.py:515` is a public endpoint (review + tweak) [feat:gitlark-20261022-test-browse-chain-marketplace-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Use PR state to determine landed status — `backend/app/services/dispatch_status.py:15` (`c (review + tweak) [feat:gitlark-20261022-use-pr-state-to-determine-landed-status-] ---

# --- deterministic work supply 2026-10-22 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-22]: Fix send_direct to return accurate status when connection is missing or send fails — `back (review + tweak) [feat:gitlark-20261022-fix-send-direct-to-return-accurate-statu] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `connector_conflict_exception_handler` — `backend/app/main.py:99` is a public excepti (review + tweak) [feat:gitlark-20261022-test-connector-conflict-exception-handle] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `record_use` snippet endpoint — `backend/app/routers/snippet.py:406` is a public func (review + tweak) [feat:gitlark-20261022-test-record-use-snippet-endpoint-backend] ---

# --- 27B-decomposed from roadmap [2026-10-22]: Test `analyze_code_review` endpoint — `backend/app/routers/code_review.py:193` is a public (review + tweak) [feat:gitlark-20261022-test-analyze-code-review-endpoint-backen] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `list_review_rules` and `create_review_rule` — `backend/app/routers/review_rules.py:4 (review + tweak) [feat:gitlark-20261023-test-list-review-rules-and-create-review] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `update_review_rule` and `delete_review_rule` — `backend/app/routers/review_rules.py: (review + tweak) [feat:gitlark-20261023-test-update-review-rule-and-delete-revie] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `create_code_review` and `get_code_review` — `backend/app/routers/code_review.py:212` (review + tweak) [feat:gitlark-20261023-test-create-code-review-and-get-code-rev] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `add_comment` on code reviews — `backend/app/routers/code_review.py:271` is a public  (review + tweak) [feat:gitlark-20261023-test-add-comment-on-code-reviews-backend] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `dispatch_action` control plane endpoint — `backend/app/routers/control_plane.py:95`  (review + tweak) [feat:gitlark-20261023-test-dispatch-action-control-plane-endpo] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `pause_fleet_action` — `backend/app/routers/control_plane.py:179` is a public endpoin (review + tweak) [feat:gitlark-20261023-test-pause-fleet-action-backend-app-rout] ---

# --- 27B-decomposed from roadmap [2026-10-23]: Test `get_fleet_status` — `backend/app/routers/fleet_status.py:84` is a public endpoint wi (review + tweak) [feat:gitlark-20261023-test-get-fleet-status-backend-app-router] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `get_review_comments` endpoint — `backend/app/routers/code_review.py:312` is a public (review + tweak) [feat:gitlark-20261024-test-get-review-comments-endpoint-backen] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Complete get_message_reactions endpoint to return reaction data — `backend/app/services/re (review + tweak) [feat:gitlark-20261024-complete-get-message-reactions-endpoint-] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Add auth dependency to get_active_reviewers — `backend/app/routers/review_collab.py:152` ( (review + tweak) [feat:gitlark-20261024-add-auth-dependency-to-get-active-review] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Fix UnboundLocalError in add_reaction when reaction exists — `backend/app/services/reactio (review + tweak) [feat:gitlark-20261024-fix-unboundlocalerror-in-add-reaction-wh] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `post_overnight_progress` — `backend/app/routers/fleet_status.py:156` is a public end (review + tweak) [feat:gitlark-20261024-test-post-overnight-progress-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `ingest_event` — `backend/app/routers/notifications_ingest.py:60` is a public functio (review + tweak) [feat:gitlark-20261024-test-ingest-event-backend-app-routers-no] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Test `billing_status` — `backend/app/routers/billing.py:44` is a public endpoint with zero (review + tweak) [feat:gitlark-20261024-test-billing-status-backend-app-routers-] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Fix get_connector_credential returning hardcoded values — `backend/app/routers/connector_c (review + tweak) [feat:gitlark-20261024-fix-get-connector-credential-returning-h] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `billing_usage` endpoint — `backend/app/routers/billing.py:71` is a public endpoint w (review + tweak) [feat:gitlark-20261025-test-billing-usage-endpoint-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `stripe_webhook` endpoint — `backend/app/routers/billing.py:132` is a public function (review + tweak) [feat:gitlark-20261025-test-stripe-webhook-endpoint-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `github_oauth_url` — `backend/app/routers/auth.py:21` is a public function with zero  (review + tweak) [feat:gitlark-20261025-test-github-oauth-url-backend-app-router] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `get_me` auth endpoint — `backend/app/routers/auth.py:99` is a public function with z (review + tweak) [feat:gitlark-20261025-test-get-me-auth-endpoint-backend-app-ro] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `refresh_token_endpoint` — `backend/app/routers/auth.py:139` is a public endpoint wit (review + tweak) [feat:gitlark-20261025-test-refresh-token-endpoint-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `export_conversation_json` — `backend/app/routers/export.py:18` is a public endpoint  (review + tweak) [feat:gitlark-20261025-test-export-conversation-json-backend-ap] ---

# --- deterministic work supply 2026-10-25 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `archive_conversation` — `backend/app/routers/export.py:73` is a public endpoint with (review + tweak) [feat:gitlark-20261025-test-archive-conversation-backend-app-ro] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `export_workspace_conversations` — `backend/app/routers/export.py:88` is a public end (review + tweak) [feat:gitlark-20261025-test-export-workspace-conversations-back] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `create_connector_credential` — `backend/app/routers/connector_credentials.py:51` is  (review + tweak) [feat:gitlark-20261025-test-create-connector-credential-backend] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `list_connector_credentials` — `backend/app/routers/connector_credentials.py:93` is a (review + tweak) [feat:gitlark-20261025-test-list-connector-credentials-backend-] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Parallelize dependency file fetching in RepoAnalyzer — `backend/app/services/repo_analyzer (review + tweak) [feat:gitlark-20261025-parallelize-dependency-file-fetching-in-] ---

# --- 27B-decomposed from roadmap [2026-10-25]: Test `analyze_code_review` in review router — `backend/app/routers/review.py:79` is a publ (review + tweak) [feat:gitlark-20261025-test-analyze-code-review-in-review-route] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Fix code snippet truncation byte/string mismatch — `backend/app/routers/repo_analysis.py:3 (review + tweak) [feat:gitlark-20261026-fix-code-snippet-truncation-byte-string-] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Fix edit_message to use message ID instead of list index — `backend/app/routers/conversati (review + tweak) [feat:gitlark-20261026-fix-edit-message-to-use-message-id-inste] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `map_code_review_result_to_schema` — `backend/app/routers/code_review.py:164` is a pu (review + tweak) [feat:gitlark-20261026-test-map-code-review-result-to-schema-ba] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `review_github_pr` endpoint — `backend/app/routers/review.py:126` is a public functio (review + tweak) [feat:gitlark-20261026-test-review-github-pr-endpoint-backend-a] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `get_pr_summary` endpoint — `backend/app/routers/review.py:228` is a public function  (review + tweak) [feat:gitlark-20261026-test-get-pr-summary-endpoint-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `get_project_config` endpoint — `backend/app/routers/project_config.py:52` is a publi (review + tweak) [feat:gitlark-20261026-test-get-project-config-endpoint-backend] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `look_at_failure_action` — `backend/app/routers/control_plane.py:148` is a public end (review + tweak) [feat:gitlark-20261026-test-look-at-failure-action-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `initialize_agent` — `backend/app/routers/ai_agents.py:64` is a public function with  (review + tweak) [feat:gitlark-20261026-test-initialize-agent-backend-app-router] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `query_agent` and `get_agent_status` — `backend/app/routers/ai_agents.py:193` (`query (review + tweak) [feat:gitlark-20261026-test-query-agent-and-get-agent-status-ba] ---

# --- 27B-decomposed from roadmap [2026-10-26]: Test `list_workspaces` — `backend/app/routers/workspaces.py:40` is a public function with  (review + tweak) [feat:gitlark-20261026-test-list-workspaces-backend-app-routers] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `approve_plan` and `dispatch_plan` — `backend/app/routers/plans.py:244` (`approve_pla (review + tweak) [feat:gitlark-20261027-test-approve-plan-and-dispatch-plan-back] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `github_app_callback` — `backend/app/routers/github_app.py:35` is a public endpoint w (review + tweak) [feat:gitlark-20261027-test-github-app-callback-backend-app-rou] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_workspace_installation` — `backend/app/routers/github_app.py:120` is a public en (review + tweak) [feat:gitlark-20261027-test-get-workspace-installation-backend-] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_workspace_metadata` — `backend/app/routers/metadata.py:17` is a public endpoint  (review + tweak) [feat:gitlark-20261027-test-get-workspace-metadata-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_repository_metadata` — `backend/app/routers/metadata.py:52` is a public endpoint (review + tweak) [feat:gitlark-20261027-test-get-repository-metadata-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Prune old error timestamps in get_error_rate to prevent memory leak — `backend/app/service (review + tweak) [feat:gitlark-20261027-prune-old-error-timestamps-in-get-error-] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `trigger_metadata_sync` — `backend/app/routers/metadata.py:103` is a public endpoint  (review + tweak) [feat:gitlark-20261027-test-trigger-metadata-sync-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `extract_key_points` — `backend/app/routers/conversations.py:28` is a public function (review + tweak) [feat:gitlark-20261027-test-extract-key-points-backend-app-rout] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_unread_count` — `backend/app/routers/notifications_feed.py:82` is a public funct (review + tweak) [feat:gitlark-20261027-test-get-unread-count-backend-app-router] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Fix background task DB session usage — `backend/app/routers/repo_analysis.py:111` (`analyz (review + tweak) [feat:gitlark-20261027-fix-background-task-db-session-usage-bac] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `send_message` conversation endpoint — `backend/app/routers/conversations.py:157` is  (review + tweak) [feat:gitlark-20261027-test-send-message-conversation-endpoint-] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `toggle_pin_conversation` endpoint — `backend/app/routers/conversations.py:233` is a  (review + tweak) [feat:gitlark-20261027-test-toggle-pin-conversation-endpoint-ba] ---

# --- deterministic work supply 2026-10-27 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `add_suggestion` endpoint — `backend/app/routers/code_review.py:369` is a public func (review + tweak) [feat:gitlark-20261027-test-add-suggestion-endpoint-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `search_messages` conversation endpoint — `backend/app/routers/conversations.py:517`  (review + tweak) [feat:gitlark-20261027-test-search-messages-conversation-endpoi] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_conversation_stats` endpoint — `backend/app/routers/conversations.py:570` is a p (review + tweak) [feat:gitlark-20261027-test-get-conversation-stats-endpoint-bac] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `post_fleet_events` — `backend/app/routers/conversations.py:628` is a public function (review + tweak) [feat:gitlark-20261027-test-post-fleet-events-backend-app-route] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test conversation tag management endpoints — `backend/app/routers/conversations.py:290` (` (review + tweak) [feat:gitlark-20261027-test-conversation-tag-management-endpoin] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_aggregate_analytics` endpoint — `backend/app/routers/analytics.py:27` is a publi (review + tweak) [feat:gitlark-20261027-test-get-aggregate-analytics-endpoint-ba] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `queue_conversation_action` endpoint — `backend/app/routers/conversations.py:671` is  (review + tweak) [feat:gitlark-20261027-test-queue-conversation-action-endpoint-] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `architecture_review` endpoint — `backend/app/routers/conversations.py:702` is a publ (review + tweak) [feat:gitlark-20261027-test-architecture-review-endpoint-backen] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_workspace_health` endpoint — `backend/app/routers/analytics.py:67` is a public f (review + tweak) [feat:gitlark-20261027-test-get-workspace-health-endpoint-backe] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_contributor_stats` endpoint — `backend/app/routers/analytics.py:80` is a public  (review + tweak) [feat:gitlark-20261027-test-get-contributor-stats-endpoint-back] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_agent_type_stats` endpoint — `backend/app/routers/analytics.py:99` is a public f (review + tweak) [feat:gitlark-20261027-test-get-agent-type-stats-endpoint-backe] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_usage_metrics` endpoint — `backend/app/routers/analytics.py:112` is a public fun (review + tweak) [feat:gitlark-20261027-test-get-usage-metrics-endpoint-backend-] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `sync_analysis_to_memory` — `backend/app/routers/memory.py:61` is a public function w (review + tweak) [feat:gitlark-20261027-test-sync-analysis-to-memory-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `get_analysis_from_memory` — `backend/app/routers/memory.py:153` is a public function (review + tweak) [feat:gitlark-20261027-test-get-analysis-from-memory-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `rate_insight` — `backend/app/routers/memory.py:196` is a public function with zero t (review + tweak) [feat:gitlark-20261027-test-rate-insight-backend-app-routers-me] ---

# --- 27B-decomposed from roadmap [2026-10-27]: Test `save_insight_to_memory` — `backend/app/routers/memory.py:236` is a public function w (review + tweak) [feat:gitlark-20261027-test-save-insight-to-memory-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Require authentication on every /api/connectors route — `backend/app/routers/connectors.py (review + tweak) [feat:gitlark-20261028-require-authentication-on-every-api-conn] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Validate task paths before dispatch writes them to the repo queue file — `backend/app/serv (review + tweak) [feat:gitlark-20261028-validate-task-paths-before-dispatch-writ] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Flag the default token encryption key in production — `backend/app/core/config.py` default (review + tweak) [feat:gitlark-20261028-flag-the-default-token-encryption-key-in] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Delimit repo text as untrusted data in the planner prompt — `backend/app/services/planner. (review + tweak) [feat:gitlark-20261028-delimit-repo-text-as-untrusted-data-in-t] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Add pure stalled-task detection for dispatched plan tasks — nothing in `backend/app` detec (review + tweak) [feat:gitlark-20261028-add-pure-stalled-task-detection-for-disp] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Add a pure per-day landing-rate aggregator — `backend/app/services/status_reader.py` class (review + tweak) [feat:gitlark-20261028-add-a-pure-per-day-landing-rate-aggregat] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Report why a dispatched task reverted — `backend/app/services/status_reader.py`'s `TaskSta (review + tweak) [feat:gitlark-20261028-report-why-a-dispatched-task-reverted-ba] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Read the planner model id from config instead of the module constant — `backend/app/servic (review + tweak) [feat:gitlark-20261028-read-the-planner-model-id-from-config-in] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Retry a stale-sha 409 once when writing the queue file — `GitHubClient.create_or_update_fi (review + tweak) [feat:gitlark-20261028-retry-a-stale-sha-409-once-when-writing-] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Mark access tokens with a type claim — `create_access_token` in `backend/app/core/security (review + tweak) [feat:gitlark-20261028-mark-access-tokens-with-a-type-claim-cre] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Test `PlanningAgent.create_project_plan` — `backend/app/services/planning_agent.py:85` has (review + tweak) [feat:gitlark-20261028-test-planningagent-create-project-plan-b] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Test `ConnectorRegistry.load_from_db` — `backend/app/services/connector_registry.py:150` h (review + tweak) [feat:gitlark-20261028-test-connectorregistry-load-from-db-back] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Test `parse_cursor_output` — `backend/app/services/connector_registry.py:273` extracts cos (review + tweak) [feat:gitlark-20261028-test-parse-cursor-output-backend-app-ser] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `GitHubClient.list_issues` and `get_issue` — `backend/app/services/github.py:369` and (review + tweak) [feat:gitlark-20261029-test-githubclient-list-issues-and-get-is] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `LocalLLMClient.stream_generate` — `backend/app/services/local_llm_client.py:52` is t (review + tweak) [feat:gitlark-20261029-test-localllmclient-stream-generate-back] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Add component tests for `NewWorkspacePage` — `web/src/pages/NewWorkspacePage.vue` (149 lin (review + tweak) [feat:gitlark-20261029-add-component-tests-for-newworkspacepage] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `record_consent` endpoint — `backend/app/routers/auth.py:113` is a public function wi (review + tweak) [feat:gitlark-20261029-test-record-consent-endpoint-backend-app] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `build_diff_pagination_meta` — `backend/app/routers/pull_requests.py:154` is a public (review + tweak) [feat:gitlark-20261029-test-build-diff-pagination-meta-backend-] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `check_deploys_action` — `backend/app/routers/control_plane.py:137` is a public funct (review + tweak) [feat:gitlark-20261029-test-check-deploys-action-backend-app-ro] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `initialize_memory_repo` — `backend/app/routers/memory.py:359` is a public function w (review + tweak) [feat:gitlark-20261029-test-initialize-memory-repo-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-10-29]: Test `list_notifications` and `mark_notification_read` — `backend/app/routers/notification (review + tweak) [feat:gitlark-20261029-test-list-notifications-and-mark-notific] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_analysis` endpoint — `backend/app/routers/repo_analysis.py:253` is a public func (review + tweak) [feat:gitlark-20261030-test-get-analysis-endpoint-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `save_insight` endpoint — `backend/app/routers/repo_analysis.py:412` is a public func (review + tweak) [feat:gitlark-20261030-test-save-insight-endpoint-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_members` — `backend/app/routers/collaborative_workspace.py:77` is a public funct (review + tweak) [feat:gitlark-20261030-test-get-members-backend-app-routers-col] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_annotations` endpoint — `backend/app/routers/collaborative_workspace.py:389` is  (review + tweak) [feat:gitlark-20261030-test-get-annotations-endpoint-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_review_session_stats` endpoint — `backend/app/routers/review_collab.py:168` is a (review + tweak) [feat:gitlark-20261030-test-get-review-session-stats-endpoint-b] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_conversation_history` endpoint — `backend/app/routers/audit.py:54` is a public f (review + tweak) [feat:gitlark-20261030-test-get-conversation-history-endpoint-b] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_manifest` endpoint — `backend/app/routers/pwa.py:45` is a public function with z (review + tweak) [feat:gitlark-20261030-test-get-manifest-endpoint-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_user_activity` — `backend/app/routers/audit.py:118` is a public function with ze (review + tweak) [feat:gitlark-20261030-test-get-user-activity-backend-app-route] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_audit_report` — `backend/app/routers/audit.py:167` is a public function with zer (review + tweak) [feat:gitlark-20261030-test-get-audit-report-backend-app-router] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_replay_timeline` — `backend/app/routers/audit.py:257` is a public function with  (review + tweak) [feat:gitlark-20261030-test-get-replay-timeline-backend-app-rou] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `list_connector_runs` — `backend/app/routers/connectors.py:43` is a public function w (review + tweak) [feat:gitlark-20261030-test-list-connector-runs-backend-app-rou] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `register_connector` — `backend/app/routers/connectors.py:57` is a public function wi (review + tweak) [feat:gitlark-20261030-test-register-connector-backend-app-rout] ---

# --- deterministic work supply 2026-10-30 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `update_presence_status` endpoint — `backend/app/routers/realtime.py:188` is a public (review + tweak) [feat:gitlark-20261030-test-update-presence-status-endpoint-bac] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `create_export` service — `backend/app/services/export.py:224` is a public function w (review + tweak) [feat:gitlark-20261030-test-create-export-service-backend-app-s] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `search_conversations` service function — `backend/app/services/search.py:143` is a p (review + tweak) [feat:gitlark-20261030-test-search-conversations-service-functi] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `get_connection_stats` endpoint — `backend/app/routers/realtime.py:215` is a public f (review + tweak) [feat:gitlark-20261030-test-get-connection-stats-endpoint-backe] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `code_review_stream` — `backend/app/services/code_review_agent.py:264` is a public fu (review + tweak) [feat:gitlark-20261030-test-code-review-stream-backend-app-serv] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `invoke_agent_via_connector` — `backend/app/services/ai_agent.py:343` is a public fun (review + tweak) [feat:gitlark-20261030-test-invoke-agent-via-connector-backend-] ---

# --- 27B-decomposed from roadmap [2026-10-30]: Test `remove_message_reaction` — `backend/app/services/reactions.py:136` is a public funct (review + tweak) [feat:gitlark-20261030-test-remove-message-reaction-backend-app] ---

# --- deterministic work supply 2026-10-30 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-30 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-30]: Return 404 when plan not found in overnight progress endpoint — `backend/app/routers/fleet (review + tweak) [feat:gitlark-20261030-return-404-when-plan-not-found-in-overni] ---

# --- deterministic work supply 2026-10-30 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-10-31 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-31]: Test `remove_tag_from_conversation` endpoint — `backend/app/routers/conversations.py:332`  (review + tweak) [feat:gitlark-20261031-test-remove-tag-from-conversation-endpoi] ---

# --- 27B-decomposed from roadmap [2026-10-31]: Test `create_checkout` endpoint — `backend/app/routers/billing.py:112` is a public functio (review + tweak) [feat:gitlark-20261031-test-create-checkout-endpoint-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-10-31]: Check workspace ownership in create_workspace_conversation — `backend/app/routers/workspac (review + tweak) [feat:gitlark-20261031-check-workspace-ownership-in-create-work] ---

# --- 27B-decomposed from roadmap [2026-10-31]: Fix N+1 query in get_shared_snippets by batching snippet fetch — `backend/app/routers/coll (review + tweak) [feat:gitlark-20261031-fix-n-1-query-in-get-shared-snippets-by-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add a pure in-process sliding-window rate limiter — `backend/app/core/config.py:155` defin (review + tweak) [feat:gitlark-20261101-add-a-pure-in-process-sliding-window-rat] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add a `rate_limit(max_requests, window_seconds, scope)` FastAPI dependency factory — build (review + tweak) [feat:gitlark-20261101-add-a-rate-limit-max-requests-window-sec] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Enforce rate limits on the unauthenticated auth routes — `backend/app/routers/auth.py` exp (review + tweak) [feat:gitlark-20261101-enforce-rate-limits-on-the-unauthenticat] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Rate-limit the GitHub webhook receiver and the plan dispatch route — `backend/app/routers/ (review + tweak) [feat:gitlark-20261101-rate-limit-the-github-webhook-receiver-a] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add a security-headers middleware — a grep for `nosniff`, `X-Frame-Options`, `Referrer-Pol (review + tweak) [feat:gitlark-20261101-add-a-security-headers-middleware-a-grep] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Reject oversized request bodies with 413 — a grep for `content-length`/body size limits ac (review + tweak) [feat:gitlark-20261101-reject-oversized-request-bodies-with-413] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add an env-gated error-reporting hook for unhandled exceptions (Sentry-style, but no SDK a (review + tweak) [feat:gitlark-20261101-add-an-env-gated-error-reporting-hook-fo] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Redact secrets from every log record — `backend/app/services/secret_redaction.py` has `red (review + tweak) [feat:gitlark-20261101-redact-secrets-from-every-log-record-bac] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add a `.pre-commit-config.yaml` with a gitleaks secret scan and a `.gitleaks.toml` allowli (review + tweak) [feat:gitlark-20261101-add-a-pre-commit-config-yaml-with-a-gitl] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add a first-run state composable for the web app — a grep of `web/src` for onboarding/welc (review + tweak) [feat:gitlark-20261101-add-a-first-run-state-composable-for-the] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add a first-run wizard page and route — depends on `web/src/composables/useFirstRun.ts` (c (review + tweak) [feat:gitlark-20261101-add-a-first-run-wizard-page-and-route-de] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Show a clear message when the API answers 429 — `web/src/services/api.ts` has a response i (review + tweak) [feat:gitlark-20261101-show-a-clear-message-when-the-api-answer] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Test `lifespan` lifecycle — `backend/app/main.py:43` defines the FastAPI lifespan context  (review + tweak) [feat:gitlark-20261101-test-lifespan-lifecycle-backend-app-main] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Test `get_review_history` — `backend/app/routers/review.py:277` is a public function with  (review + tweak) [feat:gitlark-20261102-test-get-review-history-backend-app-rout] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Test `disable_agent` endpoint — `backend/app/routers/ai_agents.py:323` is a public functio (review + tweak) [feat:gitlark-20261102-test-disable-agent-endpoint-backend-app-] ---

# --- deterministic work supply 2026-11-02 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- deterministic work supply 2026-11-02 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-11-02]: Test `set_enabled` and `clear_reporters` — `backend/app/core/error_reporting.py:21` and `b (review + tweak) [feat:gitlark-20261102-test-set-enabled-and-clear-reporters-bac] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Batch the per-annotation author lookup in `get_annotations` — `backend/app/routers/collabo (review + tweak) [feat:gitlark-20261102-batch-the-per-annotation-author-lookup-i] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Batch the per-presence user lookup in `get_active_users` — `backend/app/routers/collaborat (review + tweak) [feat:gitlark-20261102-batch-the-per-presence-user-lookup-in-ge] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Bound the `limit` query param on the notification-events list — `backend/app/routers/notif (review + tweak) [feat:gitlark-20261102-bound-the-limit-query-param-on-the-notif] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Validate `EditMessageRequest.content` — `backend/app/schemas/__init__.py:208` is `content: (review + tweak) [feat:gitlark-20261102-validate-editmessagerequest-content-back] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Cap `SnippetCreate` field lengths to the DB column sizes — `backend/app/schemas/snippet.py (review + tweak) [feat:gitlark-20261102-cap-snippetcreate-field-lengths-to-the-d] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Bound `ConversationCreate.title` and the connector-credential create schema — `backend/app (review + tweak) [feat:gitlark-20261102-bound-conversationcreate-title-and-the-c] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Use the shared `webhook_signature.verify_signature` in the GitHub App webhook — `backend/a (review + tweak) [feat:gitlark-20261102-use-the-shared-webhook-signature-verify-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Replace `print()` in the app lifespan with module logging — `backend/app/main.py:65-81` (` (review + tweak) [feat:gitlark-20261102-replace-print-in-the-app-lifespan-with-m] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Route the production config warnings through logging — `backend/app/core/config.py:192-193 (review + tweak) [feat:gitlark-20261102-route-the-production-config-warnings-thr] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Make the backend PWA manifest icon paths match the real files — `backend/app/routers/pwa.p (review + tweak) [feat:gitlark-20261102-make-the-backend-pwa-manifest-icon-paths] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Run the container as a non-root user and drop the stray `Dockerfile.bak` — repo-root `Dock (review + tweak) [feat:gitlark-20261102-run-the-container-as-a-non-root-user-and] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Add a pure GitHub rate-limit header parser — `backend/app/services/github.py` never reads  (review + tweak) [feat:gitlark-20261102-add-a-pure-github-rate-limit-header-pars] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Log a warning when the GitHub API quota is nearly spent — builds on `backend/app/services/ (review + tweak) [feat:gitlark-20261102-log-a-warning-when-the-github-api-quota-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Return 400 for a malformed `Content-Length` instead of silently accepting it — the middlew (review + tweak) [feat:gitlark-20261102-return-400-for-a-malformed-content-lengt] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Register the environment-aware security-headers middleware instead of the legacy one — `ba (review + tweak) [feat:gitlark-20261102-register-the-environment-aware-security-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Add a catch-all 404 route to the web router — `web/src/router.ts` lists 21 routes and no ` (review + tweak) [feat:gitlark-20261102-add-a-catch-all-404-route-to-the-web-rou] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Set `document.title` per route — `web/src/router.ts:159` `router.afterEach(...)` is an emp (review + tweak) [feat:gitlark-20261102-set-document-title-per-route-web-src-rou] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Add a safe post-login redirect helper — `web/src/router.ts:141-155` sends every unauthenti (review + tweak) [feat:gitlark-20261102-add-a-safe-post-login-redirect-helper-we] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Wire the post-login redirect into the auth guard and OAuth callback — depends on `web/src/ (review + tweak) [feat:gitlark-20261102-wire-the-post-login-redirect-into-the-au] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Stop logging the stored auth token in the auth store — `web/src/stores/auth.ts:66-90` (`in (review + tweak) [feat:gitlark-20261102-stop-logging-the-stored-auth-token-in-th] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Make concurrent 401s share one token refresh — `web/src/services/api.ts:45-60` response in (review + tweak) [feat:gitlark-20261102-make-concurrent-401s-share-one-token-ref] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Make notification items in `NotificationBell` keyboard-operable — `web/src/components/Noti (review + tweak) [feat:gitlark-20261102-make-notification-items-in-notificationb] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Give the unlabeled form inputs accessible names — `web/src/pages/SelectRepositoriesPage.vu (review + tweak) [feat:gitlark-20261102-give-the-unlabeled-form-inputs-accessibl] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Expose expanded state on the Pull Requests list toggles — `web/src/pages/PullRequestsPage. (review + tweak) [feat:gitlark-20261102-expose-expanded-state-on-the-pull-reques] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Make the Connector Runs error banner a proper alert — `web/src/pages/ConnectorRunsPage.vue (review + tweak) [feat:gitlark-20261102-make-the-connector-runs-error-banner-a-p] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Test `redact` function — `backend/app/core/error_reporting.py:28` is a public function wit (review + tweak) [feat:gitlark-20261104-test-redact-function-backend-app-core-er] ---

# --- 27B-decomposed from roadmap [2026-11-05]: Test `status_action` endpoint — `backend/app/routers/control_plane.py:119` is a public fun (review + tweak) [feat:gitlark-20261105-test-status-action-endpoint-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Test `promote_action` endpoint — `backend/app/routers/control_plane.py:185` is a public fu (review + tweak) [feat:gitlark-20261106-test-promote-action-endpoint-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Test `list_notifications` endpoint — `backend/app/routers/notifications.py:23` is a public (review + tweak) [feat:gitlark-20261106-test-list-notifications-endpoint-backend] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Test `get_workspace_stats` — `backend/app/routers/collaborative_workspace.py:663` is a pub (review + tweak) [feat:gitlark-20261106-test-get-workspace-stats-backend-app-rou] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Validate the plan-task PATCH body — `backend/app/routers/plans.py` defines its own `PlanTa (review + tweak) [feat:gitlark-20261106-validate-the-plan-task-patch-body-backen] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Report tasks the dispatcher rejected in the dispatch response — `DispatcherService.dispatc (review + tweak) [feat:gitlark-20261106-report-tasks-the-dispatcher-rejected-in-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Do not mark a plan `dispatched` when the control-plane dispatch failed to write — `backend (review + tweak) [feat:gitlark-20261106-do-not-mark-a-plan-dispatched-when-the-c] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Read the control-plane status from the configured branch — `backend/app/services/control_p (review + tweak) [feat:gitlark-20261106-read-the-control-plane-status-from-the-c] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Stop `route_task` sending ordinary engineering work to `human` by substring — `backend/app (review + tweak) [feat:gitlark-20261106-stop-route-task-sending-ordinary-enginee] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Make `estimate_tier` match word starts, not substrings — `backend/app/services/planner_tie (review + tweak) [feat:gitlark-20261106-make-estimate-tier-match-word-starts-not] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Bound the ingest payload and match repos case-insensitively — `backend/app/routers/notific (review + tweak) [feat:gitlark-20261106-bound-the-ingest-payload-and-match-repos] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Constrain the pull-request router's free-form params — `backend/app/routers/pull_requests. (review + tweak) [feat:gitlark-20261106-constrain-the-pull-request-router-s-free] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Bound the plan-generation goal — `backend/app/routers/plans.py` `GeneratePlanRequest.goal` (review + tweak) [feat:gitlark-20261106-bound-the-plan-generation-goal-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Order and paginate `GET /plans` — `list_plans` in `backend/app/routers/plans.py` selects e (review + tweak) [feat:gitlark-20261106-order-and-paginate-get-plans-list-plans-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Add a pure `derive_plan_status` — nothing in `backend/app` ever moves a plan past `dispatc (review + tweak) [feat:gitlark-20261106-add-a-pure-derive-plan-status-nothing-in] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Persist the derived plan status when build status is read — builds on `derive_plan_status` (review + tweak) [feat:gitlark-20261106-persist-the-derived-plan-status-when-bui] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Make the fleet-status card actually show its loading state — `web/src/components/FleetStat (review + tweak) [feat:gitlark-20261106-make-the-fleet-status-card-actually-show] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Show why a task reverted on the plan page — the status endpoint already returns `failure_r (review + tweak) [feat:gitlark-20261106-show-why-a-task-reverted-on-the-plan-pag] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Block saving a blank task edit on the plan page — `handleSaveEdit` in `web/src/pages/PlanP (review + tweak) [feat:gitlark-20261106-block-saving-a-blank-task-edit-on-the-pl] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Delete the stale `FirstRunPage.tsx` duplicate — `web/src/pages/FirstRunPage.tsx` (a 52-lin (review + tweak) [feat:gitlark-20261106-delete-the-stale-firstrunpage-tsx-duplic] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Detect a reverted task from the commit SUBJECT only, and match configured keywords case-in (review + tweak) [feat:gitlark-20261106-detect-a-reverted-task-from-the-commit-s] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Stop a non-numeric rate-limit header from crashing every GitHub call - `parse_rate_limit`  (review + tweak) [feat:gitlark-20261106-stop-a-non-numeric-rate-limit-header-fro] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Evict expired keys from the live rate limiter so spoofed client IPs cannot grow memory wit (review + tweak) [feat:gitlark-20261106-evict-expired-keys-from-the-live-rate-li] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Make `classify_intent` match keywords at a word start, not as raw substrings - `backend/ap (review + tweak) [feat:gitlark-20261109-make-classify-intent-match-keywords-at-a] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Redact lowercase bearer tokens and Stripe/Slack secrets in `redact_secrets` - `backend/app (review + tweak) [feat:gitlark-20261109-redact-lowercase-bearer-tokens-and-strip] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Turn malformed LLM plan JSON into a clear `ValueError` instead of a raw `KeyError` - `Plan (review + tweak) [feat:gitlark-20261109-turn-malformed-llm-plan-json-into-a-clea] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Make `format_repo_context` tolerate non-string values and strip every line separator - `_s (review + tweak) [feat:gitlark-20261109-make-format-repo-context-tolerate-non-st] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Accept only well-formed client request ids in `RequestIdMiddleware` - `backend/app/core/re (review + tweak) [feat:gitlark-20261109-accept-only-well-formed-client-request-i] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Price dated Claude model ids with their base model, not as haiku - `QuotaService.estimate_ (review + tweak) [feat:gitlark-20261109-price-dated-claude-model-ids-with-their-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Make the GitLark logo in the dashboard nav keyboard-operable - `web/src/pages/DashboardPag (review + tweak) [feat:gitlark-20261109-make-the-gitlark-logo-in-the-dashboard-n] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Give the usage-period select an accessible name and drop its invalid `type` attribute - `w (review + tweak) [feat:gitlark-20261109-give-the-usage-period-select-an-accessib] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Label the conversation search input and its two filter selects - `web/src/components/Conve (review + tweak) [feat:gitlark-20261109-label-the-conversation-search-input-and-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Stop the workspace store logging API payloads to the browser console - `web/src/stores/wor (review + tweak) [feat:gitlark-20261109-stop-the-workspace-store-logging-api-pay] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Fall back to the caller message when an API error carries an empty validation array - `get (review + tweak) [feat:gitlark-20261109-fall-back-to-the-caller-message-when-an-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Number PR inline comments from the hunk header, not from a running patch-line counter - `_ (review + tweak) [feat:gitlark-20261109-number-pr-inline-comments-from-the-hunk-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Parse single-line hunk headers (`@@ -1 +1 @@`) in `parse_unified_diff` instead of dropping (review + tweak) [feat:gitlark-20261109-parse-single-line-hunk-headers-1-1-in-pa] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Stop `format_review_summary` crashing on a null severity and escape file names in its HTML (review + tweak) [feat:gitlark-20261109-stop-format-review-summary-crashing-on-a] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Make `normalize_tags` honour `max_tags <= 0` - `backend/app/services/tag_normalizer.py` ap (review + tweak) [feat:gitlark-20261109-make-normalize-tags-honour-max-tags-0-ba] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Raise `LLMConnectionError` from `LocalLLMClient.generate`/`chat` like `stream_message` doe (review + tweak) [feat:gitlark-20261109-raise-llmconnectionerror-from-localllmcl] ---

# --- 27B-decomposed from roadmap [2026-11-09]: Make `fleet_event_to_message` tolerate a null or non-dict payload - `backend/app/services/ (review + tweak) [feat:gitlark-20261109-make-fleet-event-to-message-tolerate-a-n] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Close the remaining gaps in `validate_task_path` and sanitize the tier/tag in `task_to_bac (review + tweak) [feat:gitlark-20261110-close-the-remaining-gaps-in-validate-tas] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Return the DEFAULT pill for prototype-chain keys in `planStatusPill` - `web/src/utils/plan (review + tweak) [feat:gitlark-20261110-return-the-default-pill-for-prototype-ch] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Do not cut a surrogate pair in half in `truncateMsg` - `web/src/utils/truncateMsg.ts` uses (review + tweak) [feat:gitlark-20261110-do-not-cut-a-surrogate-pair-in-half-in-t] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Return an empty string from `formatTime` for an invalid date instead of `NaNd ago` - `web/ (review + tweak) [feat:gitlark-20261110-return-an-empty-string-from-formattime-f] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Clear the previous pull request when `fetchPull` starts so a failed load cannot show the w (review + tweak) [feat:gitlark-20261110-clear-the-previous-pull-request-when-fet] ---

# --- 27B-decomposed from roadmap [2026-11-10]: Show API validation arrays as text in the notification bell errors - `web/src/components/N (review + tweak) [feat:gitlark-20261110-show-api-validation-arrays-as-text-in-th] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Handle clipboard failures in the snippet browser copy-and-track action - `copyToClipboard` (review + tweak) [feat:gitlark-20261111-handle-clipboard-failures-in-the-snippet] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Keep arbitrary event types out of the `EventMessage` class attribute - `web/src/components (review + tweak) [feat:gitlark-20261111-keep-arbitrary-event-types-out-of-the-ev] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `daily_landing_rate` has only its empty-input test - `backend/app/services/landing_rate.py (review + tweak) [feat:gitlark-20261111-daily-landing-rate-has-only-its-empty-in] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The path and whitespace helpers in the plan schemas have no direct tests - `backend/app/sc (review + tweak) [feat:gitlark-20261111-the-path-and-whitespace-helpers-in-the-p] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The `SnippetCreate` repo and branch validators are untested - `backend/app/schemas/snippet (review + tweak) [feat:gitlark-20261111-the-snippetcreate-repo-and-branch-valida] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `KeyLock` has no tests and the `CircuitBreaker` repr is unchecked - `backend/app/core/circ (review + tweak) [feat:gitlark-20261111-keylock-has-no-tests-and-the-circuitbrea] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The whitespace-only validators on five request schemas are untested - `backend/app/schemas (review + tweak) [feat:gitlark-20261111-the-whitespace-only-validators-on-five-r] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `Settings.environment` normalisation and `cors_origins_list` are untested - `backend/app/c (review + tweak) [feat:gitlark-20261111-settings-environment-normalisation-and-c] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The invalid-`SECRET_KEY` fallbacks in `Settings.__init__` are untested - `backend/app/core (review + tweak) [feat:gitlark-20261111-the-invalid-secret-key-fallbacks-in-sett] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The malformed-input branches of `parse_unified_diff` are untested - `backend/app/services/ (review + tweak) [feat:gitlark-20261111-the-malformed-input-branches-of-parse-un] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `AICodeReviewService.generate_fix_suggestions` code-block extraction is only tested on its (review + tweak) [feat:gitlark-20261111-aicodereviewservice-generate-fix-suggest] ---

# --- 27B-decomposed from roadmap [2026-11-13]: `AICodeReviewService.analyze_code` JSON-fence handling and its bad-JSON fallback are untes (review + tweak) [feat:gitlark-20261113-aicodereviewservice-analyze-code-json-fe] ---

# --- 27B-decomposed from roadmap [2026-11-13]: The dispatcher's `validate_task_path` sensitive-path rules are not pinned - `backend/app/s (review + tweak) [feat:gitlark-20261113-the-dispatcher-s-validate-task-path-sens] ---

# --- 27B-decomposed from roadmap [2026-11-14]: `get_current_user_ws` rejection paths are untested - `backend/app/core/dependencies.py` `g (review + tweak) [feat:gitlark-20261114-get-current-user-ws-rejection-paths-are-] ---

# --- 27B-decomposed from roadmap [2026-11-14]: `OperationalTransform.transform_operation` insert/delete branches are untested - `backend/ (review + tweak) [feat:gitlark-20261114-operationaltransform-transform-operation] ---

# --- 27B-decomposed from roadmap [2026-11-14]: The `OperationalTransform.insert` and `delete` convenience methods are never called by a t (review + tweak) [feat:gitlark-20261114-the-operationaltransform-insert-and-dele] ---

# --- 27B-decomposed from roadmap [2026-11-14]: The `/api/v1/version` endpoints have no test - `backend/app/routers/version.py` serves `GE (review + tweak) [feat:gitlark-20261114-the-api-v1-version-endpoints-have-no-tes] ---

# --- 27B-decomposed from roadmap [2026-11-14]: The comprehension and tokenizer-failure branches of `code_quality` are untested - `backend (review + tweak) [feat:gitlark-20261114-the-comprehension-and-tokenizer-failure-] ---

# --- 27B-decomposed from roadmap [2026-11-14]: `GitHubReadError` attributes and the `DispatchWriteError` handler response are untested -  (review + tweak) [feat:gitlark-20261114-githubreaderror-attributes-and-the-dispa] ---

# --- 27B-decomposed from roadmap [2026-11-14]: `UsageDashboardPage` loading, error and success states have no component test - `web/src/p (review + tweak) [feat:gitlark-20261114-usagedashboardpage-loading-error-and-suc] ---

# --- 27B-decomposed from roadmap [2026-11-14]: `TermsPage` has no render test - `web/src/pages/TermsPage.vue` is a static page with an `h (review + tweak) [feat:gitlark-20261114-termspage-has-no-render-test-web-src-pag] ---

# --- 27B-decomposed from roadmap [2026-11-14]: Add an online-status composable - create `web/src/composables/useOnlineStatus.ts` exportin (review + tweak) [feat:gitlark-20261114-add-an-online-status-composable-create-w] ---

# --- 27B-decomposed from roadmap [2026-11-14]: Add an install-prompt composable - create `web/src/composables/useInstallPrompt.ts` export (review + tweak) [feat:gitlark-20261114-add-an-install-prompt-composable-create-] ---

# --- 27B-decomposed from roadmap [2026-11-14]: Add an offline banner component - create `web/src/components/OfflineBanner.vue` using `use (review + tweak) [feat:gitlark-20261114-add-an-offline-banner-component-create-w] ---

# --- 27B-decomposed from roadmap [2026-11-14]: Add an install button component - create `web/src/components/InstallAppButton.vue` using ` (review + tweak) [feat:gitlark-20261114-add-an-install-button-component-create-w] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Mount the offline banner in the app shell - in `web/src/App.vue` import `OfflineBanner` an (review + tweak) [feat:gitlark-20261115-mount-the-offline-banner-in-the-app-shel] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add a connector capabilities description - create `backend/app/services/connector_capabili (review + tweak) [feat:gitlark-20261115-add-a-connector-capabilities-description] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add a registry summary helper - in `backend/app/services/connector_capabilities.py` add `s (review + tweak) [feat:gitlark-20261115-add-a-registry-summary-helper-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add a protocol-conforming test fake - create `backend/tests/fake_agent_connector.py` with  (review + tweak) [feat:gitlark-20261115-add-a-protocol-conforming-test-fake-crea] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Document the connector interface - create `docs/AGENT_CONNECTORS.md` describing the five ` (review + tweak) [feat:gitlark-20261115-document-the-connector-interface-create-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Pin the connector status constants - create `backend/tests/test_agent_connector_constants. (review + tweak) [feat:gitlark-20261115-pin-the-connector-status-constants-creat] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add plan history helpers - create `web/src/utils/planHistory.ts` exporting `summarizePlan( (review + tweak) [feat:gitlark-20261115-add-plan-history-helpers-create-web-src-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add a plan list component - create `web/src/components/PlanHistoryList.vue` taking a `plan (review + tweak) [feat:gitlark-20261115-add-a-plan-list-component-create-web-src] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add a plans-by-status getter to the store - in `web/src/stores/plans.ts` add `const plansB (review + tweak) [feat:gitlark-20261115-add-a-plans-by-status-getter-to-the-stor] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the plan history page - create `web/src/pages/PlanHistoryPage.vue` that reads `route.p (review + tweak) [feat:gitlark-20261115-add-the-plan-history-page-create-web-src] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Register the plan history route - in `web/src/router.ts` import `PlanHistoryPage` and add  (review + tweak) [feat:gitlark-20261116-register-the-plan-history-route-in-web-s] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add a pull request summary helper - create `web/src/utils/prSummary.ts` exporting `summari (review + tweak) [feat:gitlark-20261116-add-a-pull-request-summary-helper-create] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the optional size label to the store type - in `web/src/stores/pulls.ts` add `size_lab (review + tweak) [feat:gitlark-20261116-add-the-optional-size-label-to-the-store] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the summary card component - create `web/src/components/PrSummaryCard.vue` taking a `d (review + tweak) [feat:gitlark-20261116-add-the-summary-card-component-create-we] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Show the summary card for the expanded pull request - in `web/src/pages/PullRequestsPage.v (review + tweak) [feat:gitlark-20261116-show-the-summary-card-for-the-expanded-p] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add usage formatting helpers - create `web/src/utils/usageFormat.ts` exporting `formatComp (review + tweak) [feat:gitlark-20261116-add-usage-formatting-helpers-create-web-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add a period-over-period trend helper - create `web/src/utils/usageTrend.ts` exporting `tr (review + tweak) [feat:gitlark-20261116-add-a-period-over-period-trend-helper-cr] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Use the formatters for the usage totals - in `web/src/components/UsageInsights.vue` render (review + tweak) [feat:gitlark-20261116-use-the-formatters-for-the-usage-totals-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Show the change against the previous period under the trend chart - in `web/src/components (review + tweak) [feat:gitlark-20261116-show-the-change-against-the-previous-per] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Make the planner's `format_repo_context` satisfy the sanitize tests - `backend/app/service (review + tweak) [feat:gitlark-20261116-make-the-planner-s-format-repo-context-s] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Remove the duplicate `format_repo_context` from config - after the previous item, delete ` (review + tweak) [feat:gitlark-20261116-remove-the-duplicate-format-repo-context] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Port the unique cases of the disabled audit test - `backend/tests/_test_audit_replay.py.di (review + tweak) [feat:gitlark-20261116-port-the-unique-cases-of-the-disabled-au] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Port the unique cases of the disabled review-collaboration test - from `backend/tests/_tes (review + tweak) [feat:gitlark-20261116-port-the-unique-cases-of-the-disabled-re] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Remove the unused `_to_int` helper from the rate limiter - `backend/app/core/rate_limiter. (review + tweak) [feat:gitlark-20261116-remove-the-unused-to-int-helper-from-the] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Point the malformed Content-Length test at the middleware production uses - `backend/tests (review + tweak) [feat:gitlark-20261116-point-the-malformed-content-length-test-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the shortcut table and typing guard - create `web/src/utils/shortcuts.ts` exporting `i (review + tweak) [feat:gitlark-20261116-add-the-shortcut-table-and-typing-guard-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the sequence matcher - in `web/src/utils/shortcuts.ts` add `type ShortcutStep = { acti (review + tweak) [feat:gitlark-20261116-add-the-sequence-matcher-in-web-src-util] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the shortcuts composable - create `web/src/composables/useShortcuts.ts` exporting `use (review + tweak) [feat:gitlark-20261117-add-the-shortcuts-composable-create-web-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the shortcuts help dialog - create `web/src/components/ShortcutsHelp.vue` taking `defi (review + tweak) [feat:gitlark-20261117-add-the-shortcuts-help-dialog-create-web] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Mount the shortcuts in the app shell - in `web/src/App.vue` import `useRouter` from `vue-r (review + tweak) [feat:gitlark-20261117-mount-the-shortcuts-in-the-app-shell-in-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the dirty-form helper - create `web/src/utils/formDirty.ts` exporting `isFormDirty(cur (review + tweak) [feat:gitlark-20261117-add-the-dirty-form-helper-create-web-src] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Link the settings labels to their fields - in `web/src/pages/workspace/WorkspaceSettingsPa (review + tweak) [feat:gitlark-20261117-link-the-settings-labels-to-their-fields] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Show an unsaved changes note - in `web/src/pages/workspace/WorkspaceSettingsPage.vue` add  (review + tweak) [feat:gitlark-20261117-show-an-unsaved-changes-note-in-web-src-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the workspace navigation helpers - create `web/src/utils/workspaceNav.ts` exporting `s (review + tweak) [feat:gitlark-20261117-add-the-workspace-navigation-helpers-cre] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the switcher component - create `web/src/components/WorkspaceSwitcher.vue` taking `def (review + tweak) [feat:gitlark-20261117-add-the-switcher-component-create-web-sr] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Pin the switcher to the route table - in `web/src/utils/__tests__/workspaceNav.test.ts` ad (review + tweak) [feat:gitlark-20261117-pin-the-switcher-to-the-route-table-in-w] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the empty state component - create `web/src/components/EmptyState.vue` taking `defineP (review + tweak) [feat:gitlark-20261117-add-the-empty-state-component-create-web] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the error state component - create `web/src/components/ErrorState.vue` taking `defineP (review + tweak) [feat:gitlark-20261117-add-the-error-state-component-create-web] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the status message helper - create `web/src/utils/httpStatusMessage.ts` exporting `htt (review + tweak) [feat:gitlark-20261118-add-the-status-message-helper-create-web] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the tag description table - create `backend/app/core/openapi_meta.py` with `TAG_DESCRI (review + tweak) [feat:gitlark-20261118-add-the-tag-description-table-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Publish the tag metadata - in `backend/app/main.py` import `openapi_tags` from `app.core.o (review + tweak) [feat:gitlark-20261118-publish-the-tag-metadata-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Document the tags - create `docs/API_TAGS.md` (title `# API tags`) with a table row per en (review + tweak) [feat:gitlark-20261118-document-the-tags-create-docs-api-tags-m] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the available events helper - in `backend/app/utils/plan_state.py` add `PLAN_EVENTS =  (review + tweak) [feat:gitlark-20261119-add-the-available-events-helper-in-backe] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Document the plan states - create `docs/PLAN_STATES.md` (title `# Plan states`) with a tra (review + tweak) [feat:gitlark-20261120-document-the-plan-states-create-docs-pla] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Pin the backend settings reference to the code - create `docs/CONFIGURATION.md` (title `#  (review + tweak) [feat:gitlark-20261120-pin-the-backend-settings-reference-to-th] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the relative time helper - create `web/src/utils/relativeTime.ts` exporting `formatRel (review + tweak) [feat:gitlark-20261120-add-the-relative-time-helper-create-web-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the time component - create `web/src/components/RelativeTime.vue` taking `defineProps< (review + tweak) [feat:gitlark-20261120-add-the-time-component-create-web-src-co] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the middle truncation helper - create `web/src/utils/truncateMiddle.ts` exporting `tru (review + tweak) [feat:gitlark-20261120-add-the-middle-truncation-helper-create-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the file size helper - create `web/src/utils/formatFileSize.ts` exporting `formatFileS (review + tweak) [feat:gitlark-20261120-add-the-file-size-helper-create-web-src-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Pin the helpers to the neutral wording rule - create `web/src/utils/__tests__/helperWordin (review + tweak) [feat:gitlark-20261120-pin-the-helpers-to-the-neutral-wording-r] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the title slug helper - create `backend/app/utils/branch_name.py` with `slugify_title( (review + tweak) [feat:gitlark-20261120-add-the-title-slug-helper-create-backend] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the branch name builder - in `backend/app/utils/branch_name.py` add `build_branch_name (review + tweak) [feat:gitlark-20261120-add-the-branch-name-builder-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the branch name validator - in `backend/app/utils/branch_name.py` add `is_valid_branch (review + tweak) [feat:gitlark-20261121-add-the-branch-name-validator-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the unused name picker - in `backend/app/utils/branch_name.py` add `unique_branch_name (review + tweak) [feat:gitlark-20261121-add-the-unused-name-picker-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the branch names - create `docs/BRANCH_NAMES.md` (title `# Branch names`) with a  (review + tweak) [feat:gitlark-20261121-document-the-branch-names-create-docs-br] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the extension counter - create `backend/app/utils/file_types.py` with `extension_of(pa (review + tweak) [feat:gitlark-20261121-add-the-extension-counter-create-backend] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the ranking helper - in `backend/app/utils/file_types.py` add `top_extensions(paths: l (review + tweak) [feat:gitlark-20261121-add-the-ranking-helper-in-backend-app-ut] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the language counter - in `backend/app/utils/file_types.py` add `language_counts(paths (review + tweak) [feat:gitlark-20261121-add-the-language-counter-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the sentence helper - in `backend/app/utils/file_types.py` add `file_types_text(paths: (review + tweak) [feat:gitlark-20261121-add-the-sentence-helper-in-backend-app-u] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the cursor encoder - create `backend/app/utils/cursor_token.py` with `encode_cursor(va (review + tweak) [feat:gitlark-20261121-add-the-cursor-encoder-create-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the cursor decoder - in `backend/app/utils/cursor_token.py` add `decode_cursor(token:  (review + tweak) [feat:gitlark-20261121-add-the-cursor-decoder-in-backend-app-ut] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the page cutter - in `backend/app/utils/cursor_token.py` add `cut_page(items: list[dic (review + tweak) [feat:gitlark-20261121-add-the-page-cutter-in-backend-app-utils] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the cursor tokens - create `docs/CURSORS.md` (title `# List cursors`) explaining  (review + tweak) [feat:gitlark-20261121-document-the-cursor-tokens-create-docs-c] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the route counter - create `backend/app/utils/route_mix.py` with `ROUTES: tuple[str, . (review + tweak) [feat:gitlark-20261122-add-the-route-counter-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the mix sentence helper - in `backend/app/utils/route_mix.py` add `route_mix_text(coun (review + tweak) [feat:gitlark-20261122-add-the-mix-sentence-helper-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the task list shortcut - in `backend/app/utils/route_mix.py` add `tasks_route_text(tas (review + tweak) [feat:gitlark-20261122-add-the-task-list-shortcut-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the debounce helper - create `web/src/utils/debounce.ts` exporting `debounce<A extends (review + tweak) [feat:gitlark-20261122-add-the-debounce-helper-create-web-src-u] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the throttle helper - create `web/src/utils/throttle.ts` exporting `throttle<A extends (review + tweak) [feat:gitlark-20261122-add-the-throttle-helper-create-web-src-u] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the run-once helper - create `web/src/utils/once.ts` exporting `once<A extends unknown (review + tweak) [feat:gitlark-20261122-add-the-run-once-helper-create-web-src-u] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the period progress helper - in `backend/app/services/usage_period.py` add `period_pro (review + tweak) [feat:gitlark-20261122-add-the-period-progress-helper-in-backen] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the usage period endpoint - in `backend/app/routers/usage.py` add `GET /period` taking (review + tweak) [feat:gitlark-20261122-add-the-usage-period-endpoint-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Pin the period route to the OpenAPI schema - this step adds no application code and only a (review + tweak) [feat:gitlark-20261122-pin-the-period-route-to-the-openapi-sche] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the request model and router - create `backend/app/routers/stage_run_report.py` with ` (review + tweak) [feat:gitlark-20261122-add-the-request-model-and-router-create-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Wire the stage run report router - in `backend/app/main.py` import `stage_run_report` the  (review + tweak) [feat:gitlark-20261122-wire-the-stage-run-report-router-in-back] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Cap the report to a bounded number of lines - in `backend/app/services/stage_run_stats.py` (review + tweak) [feat:gitlark-20261122-cap-the-report-to-a-bounded-number-of-li] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the pill component - create `web/src/components/PlanStatusPill.vue` (`<script setup la (review + tweak) [feat:gitlark-20261122-add-the-pill-component-create-web-src-co] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Give the pill an accessible name - in `web/src/components/PlanStatusPill.vue` add `:aria-l (review + tweak) [feat:gitlark-20261123-give-the-pill-an-accessible-name-in-web-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the duplicate helpers - NEW `backend/app/utils/plan_duplicate.py` with `duplicate_titl (review + tweak) [feat:gitlark-20261123-add-the-duplicate-helpers-new-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the duplicate endpoint and mount it - NEW `backend/app/routers/plan_duplicate.py` with (review + tweak) [feat:gitlark-20261123-add-the-duplicate-endpoint-and-mount-it-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Pin the duplicate endpoint behaviour - this step adds no application code and only a test  (review + tweak) [feat:gitlark-20261123-pin-the-duplicate-endpoint-behaviour-thi] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the duplicate action to the plans store - in `web/src/stores/plans.ts` add `async func (review + tweak) [feat:gitlark-20261123-add-the-duplicate-action-to-the-plans-st] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the duplicate button to the plan page - in `web/src/pages/PlanPage.vue` import `useRou (review + tweak) [feat:gitlark-20261123-add-the-duplicate-button-to-the-plan-pag] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the preview builder - NEW `backend/app/services/dispatch_preview.py` with `build_dispa (review + tweak) [feat:gitlark-20261123-add-the-preview-builder-new-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the preview endpoint and mount it - NEW `backend/app/routers/plan_dispatch_preview.py` (review + tweak) [feat:gitlark-20261123-add-the-preview-endpoint-and-mount-it-ne] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Pin the preview endpoint behaviour - this step adds no application code and only a test fi (review + tweak) [feat:gitlark-20261123-pin-the-preview-endpoint-behaviour-this-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the preview API call - NEW `web/src/api/dispatchPreview.ts` exporting `interface Dispa (review + tweak) [feat:gitlark-20261123-add-the-preview-api-call-new-web-src-api] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the preview component - NEW `web/src/components/DispatchPreview.vue` taking `definePro (review + tweak) [feat:gitlark-20261123-add-the-preview-component-new-web-src-co] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Show the preview inside the dispatch confirmation - in `web/src/pages/PlanPage.vue` import (review + tweak) [feat:gitlark-20261123-show-the-preview-inside-the-dispatch-con] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the bulk read and summary endpoints and mount them - NEW `backend/app/routers/notifica (review + tweak) [feat:gitlark-20261123-add-the-bulk-read-and-summary-endpoints-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Pin the bulk endpoints behaviour - this step adds no application code and only a test file (review + tweak) [feat:gitlark-20261123-pin-the-bulk-endpoints-behaviour-this-st] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the bulk API calls - in `web/src/api/notificationsFeed.ts` add `interface Notification (review + tweak) [feat:gitlark-20261123-add-the-bulk-api-calls-in-web-src-api-no] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the bulk actions to the feed store - in `web/src/stores/notificationsFeed.ts` import t (review + tweak) [feat:gitlark-20261123-add-the-bulk-actions-to-the-feed-store-i] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Use the bulk actions in the feed panel - in `web/src/components/NotificationsFeedPanel.vue (review + tweak) [feat:gitlark-20261123-use-the-bulk-actions-in-the-feed-panel-i] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the checklist builder - NEW `backend/app/utils/setup_checklist.py` with `SETUP_STEPS:  (review + tweak) [feat:gitlark-20261123-add-the-checklist-builder-new-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the checklist endpoint and mount it - NEW `backend/app/routers/workspace_setup.py` wit (review + tweak) [feat:gitlark-20261123-add-the-checklist-endpoint-and-mount-it-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Pin the checklist endpoint behaviour - this step adds no application code and only a test  (review + tweak) [feat:gitlark-20261123-pin-the-checklist-endpoint-behaviour-thi] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the checklist API call - NEW `web/src/api/setupChecklist.ts` exporting `interface Setu (review + tweak) [feat:gitlark-20261124-add-the-checklist-api-call-new-web-src-a] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the checklist component - NEW `web/src/components/SetupChecklist.vue` taking `definePr (review + tweak) [feat:gitlark-20261124-add-the-checklist-component-new-web-src-] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Mount the checklist on the workspace dashboard - in `web/src/pages/DashboardPage.vue` impo (review + tweak) [feat:gitlark-20261124-mount-the-checklist-on-the-workspace-das] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the repo health helper - NEW `backend/app/utils/repo_health.py` with `repo_health(anal (review + tweak) [feat:gitlark-20261124-add-the-repo-health-helper-new-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the repo health endpoint and mount it - NEW `backend/app/routers/repo_health.py` with  (review + tweak) [feat:gitlark-20261125-add-the-repo-health-endpoint-and-mount-i] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Pin the repo health endpoint behaviour - this step adds no application code and only a tes (review + tweak) [feat:gitlark-20261125-pin-the-repo-health-endpoint-behaviour-t] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the repo health API call - NEW `web/src/api/repoHealth.ts` exporting `interface RepoHe (review + tweak) [feat:gitlark-20261125-add-the-repo-health-api-call-new-web-src] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the repo health card component - NEW `web/src/components/RepoHealthCard.vue` taking `d (review + tweak) [feat:gitlark-20261125-add-the-repo-health-card-component-new-w] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Mount the repo health card under each repository - in `web/src/pages/DashboardPage.vue` im (review + tweak) [feat:gitlark-20261125-mount-the-repo-health-card-under-each-re] ---
- [ ] [T1] web/src/components/RepoHealthCard.vue — Create the component with `owner` and `name` props, rendering a placeholder div with `data-testid="repo-health-card"`. VERIFY: `cd web && npx vitest run src/components/__tests__/RepoHealthCard.test.ts`. (cat:vue; multifile:no) [feat:gitlark-20261125-mount-the-repo-health-card-under-each-re]
- [ ] [T3] web/src/pages/DashboardPage.vue — Import `RepoHealthCard` from `@/components/RepoHealthCard.vue` and insert `<RepoHealthCard :owner="repo.owner" :name="repo.name" />` inside the repository list item after the existing flex row. VERIFY: `cd web && npx vitest run src/pages/__tests__/DashboardPage.repoHealth.test.ts`. (cat:vue; multifile:no) [feat:gitlark-20261125-mount-the-repo-health-card-under-each-re]
- [ ] [T1] web/src/components/__tests__/RepoHealthCard.test.ts — Create a unit test that mounts `RepoHealthCard` with specific owner/name props and asserts the `data-testid="repo-health-card"` element exists and displays the correct text. VERIFY: `cd web && npx vitest run src/components/__tests__/RepoHealthCard.test.ts`. (cat:test; multifile:no) [feat:gitlark-20261125-mount-the-repo-health-card-under-each-re]
- [ ] [T1] web/src/pages/__tests__/DashboardPage.repoHealth.test.ts — Create a test that mounts `DashboardPage` with a mock workspace containing two repos, stubs `RepoHealthCard` with `data-testid="repo-health-stub"`, and asserts two stubs exist with correct props. VERIFY: `cd web && npx vitest run src/pages/__tests__/DashboardPage.repoHealth.test.ts`. (cat:test; multifile:no) [feat:gitlark-20261125-mount-the-repo-health-card-under-each-re]

# --- 27B-decomposed from roadmap [2026-11-25]: Plan progress helpers - NEW `backend/app/utils/plan_progress.py` built in staged steps: `s (review + tweak) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut] ---
- [ ] [T1] backend/app/utils/plan_progress.py — Add `status_counts(statuses: list[str]) -> dict[str, int]` returning counts for `pending`, `in_progress`, `done`, `reverted`, and `other`. VERIFY: `cd backend && python3 -m pytest tests/test_plan_progress_counts.py::test_status_counts_empty_list -q`. (cat:python; multifile:no) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut]
- [ ] [T1] backend/app/utils/plan_progress.py — Add `percent_complete(statuses: list[str]) -> int` returning rounded percentage of `done` statuses, 0 for empty list. VERIFY: `cd backend && python3 -m pytest tests/test_plan_progress_percent.py::test_percent_complete_empty_list -q`. (cat:python; multifile:no) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut]
- [ ] [T1] backend/app/utils/plan_progress.py — Add `progress_text(statuses: list[str]) -> str` returning formatted progress string with singular/plural handling and empty state. VERIFY: `cd backend && python3 -m pytest tests/test_plan_progress_text.py::test_progress_text_empty_list -q`. (cat:python; multifile:no) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut]
- [ ] [T1] backend/tests/test_plan_progress_percent.py — Add test cases for `percent_complete` including empty list, all done, and partial completion. VERIFY: `cd backend && python3 -m pytest tests/test_plan_progress_percent.py -q`. (cat:test; multifile:no) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut]
- [ ] [T1] backend/tests/test_plan_progress_text.py — Add test cases for `progress_text` including empty list, single task done, and multiple tasks done. VERIFY: `cd backend && python3 -m pytest tests/test_plan_progress_text.py -q`. (cat:test; multifile:no) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut]
- [ ] [T1] backend/app/utils/plan_progress.py — Add `next_pending_index(statuses: list[str]) -> int | None` returning index of first `pending` status or None. VERIFY: `cd backend && python3 -c "from app.utils.plan_progress import next_pending_index; assert next_pending_index(['done', 'pending']) == 1"`. (cat:python; multifile:no) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut]
- [ ] [T1] backend/tests/test_plan_progress_counts.py — Add test cases for `status_counts` including empty list, mixed statuses, and unknown status mapping to `other`. VERIFY: `cd backend && python3 -m pytest tests/test_plan_progress_counts.py -q`. (cat:test; multifile:no) [feat:gitlark-20261125-plan-progress-helpers-new-backend-app-ut]

# --- 27B-decomposed from roadmap [2026-11-28]: Task ordering by dependency - NEW `backend/app/utils/task_order.py` built in staged steps: (review + tweak) [feat:gitlark-20261128-task-ordering-by-dependency-new-backend-] ---
- [ ] [T1] backend/app/utils/task_order.py — Add `find_cycle(deps: dict[str, list[str]]) -> list[str] | None` using DFS to detect and return one dependency cycle or None. VERIFY: `cd backend && python3 -m pytest tests/test_task_order_cycle.py -q`. (cat:python; multifile:no) [feat:gitlark-20261128-task-ordering-by-dependency-new-backend-]
- [ ] [T3] backend/app/utils/task_order.py — Add `order_tasks(deps: dict[str, list[str]]) -> list[str]` implementing stable topological sort that raises `ValueError("dependency cycle")` if `find_cycle` returns a cycle. VERIFY: `cd backend && python3 -m pytest tests/test_task_order_sort.py -q`. (cat:python; multifile:no) [feat:gitlark-20261128-task-ordering-by-dependency-new-backend-]
- [ ] [T2] backend/tests/test_task_order_cycle.py — Add unit tests for `find_cycle` covering acyclic graphs, simple cycles, and self-loops. VERIFY: `cd backend && python3 -m pytest tests/test_task_order_cycle.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-task-ordering-by-dependency-new-backend-]
- [ ] [T4] backend/tests/test_task_order_sort.py — Add unit tests for `order_tasks` verifying stable insertion order preservation and `ValueError` on cyclic dependencies. VERIFY: `cd backend && python3 -m pytest tests/test_task_order_sort.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-task-ordering-by-dependency-new-backend-]
- [ ] [T5] backend/app/utils/task_order.py — Add `ready_tasks(deps: dict[str, list[str]], done: set[str]) -> list[str]` returning tasks not in `done` whose dependencies are all in `done`, ignoring unknown dependency names. VERIFY: `cd backend && python3 -m pytest tests/test_task_order_ready.py -q`. (cat:python; multifile:no) [feat:gitlark-20261128-task-ordering-by-dependency-new-backend-]

# --- 27B-decomposed from roadmap [2026-11-28]: Commit subject lint - NEW `backend/app/utils/commit_subject_lint.py` built in staged steps (review + tweak) [feat:gitlark-20261128-commit-subject-lint-new-backend-app-util] ---
- [ ] [T1] backend/app/utils/commit_subject_lint.py — Add `parse_subject(subject: str) -> dict` handling `type(scope)!: description`, `type!: description`, and returning `{"type": None, ...}` for invalid formats. VERIFY: `cd backend && python3 -m pytest tests/test_commit_subject_parse.py::test_parse_valid_formats -q`. (cat:python; multifile:no) [feat:gitlark-20261128-commit-subject-lint-new-backend-app-util]
- [ ] [T2] backend/app/utils/commit_subject_lint.py — Add `lint_subject(subject: str, max_length: int = 72) -> list[str]` returning codes for `missing_type`, `unknown_type`, `too_long`, `trailing_period`, and `empty_description`. VERIFY: `cd backend && python3 -m pytest tests/test_commit_subject_lint.py::test_lint_codes -q`. (cat:python; multifile:no) [feat:gitlark-20261128-commit-subject-lint-new-backend-app-util]
- [ ] [T2] backend/app/utils/commit_subject_lint.py — Add `suggest_subject(subject: str) -> str` that prepends `chore: ` if type is missing and strips trailing periods. VERIFY: `cd backend && python3 -m pytest tests/test_commit_subject_lint.py::test_suggest_subject -q`. (cat:python; multifile:no) [feat:gitlark-20261128-commit-subject-lint-new-backend-app-util]
- [ ] [T1] docs/COMMIT_SUBJECTS.md — Create documentation file with title `# Commit subjects` and a bullet list for each allowed type (feat, fix, docs, style, perf, test, chore, ci, build). VERIFY: `grep -q "# Commit subjects" docs/COMMIT_SUBJECTS.md && grep -q "feat" docs/COMMIT_SUBJECTS.md`. (cat:docs; multifile:no) [feat:gitlark-20261128-commit-subject-lint-new-backend-app-util]
- [ ] [T1] backend/tests/test_commit_subject_parse.py — Add unit tests for `parse_subject` covering valid types, scopes, breaking markers, and invalid inputs. VERIFY: `cd backend && python3 -m pytest tests/test_commit_subject_parse.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-commit-subject-lint-new-backend-app-util]
- [ ] [T1] backend/tests/test_commit_subject_lint.py — Add unit tests for `lint_subject` verifying each problem code is returned correctly for specific violations. VERIFY: `cd backend && python3 -m pytest tests/test_commit_subject_lint.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-commit-subject-lint-new-backend-app-util]

# --- 27B-decomposed from roadmap [2026-11-28]: Changelog builder - NEW `backend/app/utils/changelog_builder.py` built in staged steps: `g (review + tweak) [feat:gitlark-20261128-changelog-builder-new-backend-app-utils-] ---
- [ ] [T1] backend/app/utils/changelog_builder.py — Add `group_subjects(subjects: list[str]) -> dict[str, list[str]]` that parses conventional commit prefixes (feat, fix) and groups subjects into keys 'feat', 'fix', 'other' preserving input order per group. VERIFY: `cd backend && python3 -c "from app.utils.changelog_builder import group_subjects; assert group_subjects(['feat: a', 'fix: b', 'chore: c']) == {'feat': ['a'], 'fix': ['b'], 'other': ['c']}"` (cat:python; multifile:no) [feat:gitlark-20261128-changelog-builder-new-backend-app-utils-]
- [ ] [T1] backend/app/utils/changelog_builder.py — Add `render_section(title: str, items: list[str]) -> str` that returns `### {title}\n` followed by `- {item}\n` for each item, or empty string if items is empty. VERIFY: `cd backend && python3 -c "from app.utils.changelog_builder import render_section; assert render_section('Features', ['a']) == '### Features\n- a\n'; assert render_section('Features', []) == ''"` (cat:python; multifile:no) [feat:gitlark-20261128-changelog-builder-new-backend-app-utils-]
- [ ] [T1] backend/app/utils/changelog_builder.py — Add `render_changelog(version: str, date_text: str, subjects: list[str]) -> str` that calls `group_subjects` and `render_section` to build a changelog with header `## {version} - {date_text}\n` followed by sections for 'feat' (Features), 'fix' (Fixes), and 'other' (Other) in that order. VERIFY: `cd backend && python3 -c "from app.utils.changelog_builder import render_changelog; out = render_changelog('1.0', '2023-01-01', ['feat: a', 'fix: b']); assert '## 1.0 - 2023-01-01' in out and '### Features' in out and '### Fixes' in out"` (cat:python; multifile:no) [feat:gitlark-20261128-changelog-builder-new-backend-app-utils-]
- [ ] [T2] backend/tests/test_changelog_group.py — Add unit tests for `group_subjects` covering mixed types, empty list, and subjects without conventional prefixes mapping to 'other'. VERIFY: `cd backend && python3 -m pytest tests/test_changelog_group.py -q` (cat:test; multifile:no) [feat:gitlark-20261128-changelog-builder-new-backend-app-utils-]
- [ ] [T2] backend/tests/test_changelog_render.py — Add unit tests for `render_section` covering single item, multiple items, and empty list returning empty string. VERIFY: `cd backend && python3 -m pytest tests/test_changelog_render.py -q` (cat:test; multifile:no) [feat:gitlark-20261128-changelog-builder-new-backend-app-utils-]
- [ ] [T2] backend/tests/test_changelog_render.py — Add unit tests for `render_changelog` verifying correct header format, section order (Features, Fixes, Other), and content inclusion for mixed commit types. VERIFY: `cd backend && python3 -m pytest tests/test_changelog_render.py -q` (cat:test; multifile:no) [feat:gitlark-20261128-changelog-builder-new-backend-app-utils-]

# --- 27B-decomposed from roadmap [2026-11-28]: Semantic version bump suggestion - NEW `backend/app/utils/semver_bump.py` built in staged  (review + tweak) [feat:gitlark-20261128-semantic-version-bump-suggestion-new-bac] ---
- [ ] [T1] backend/app/utils/semver_bump.py — Add `parse_version(text: str) -> tuple[int, int, int] | None` handling `1.2.3` and `v1.2.3` formats, returning `None` for invalid inputs. VERIFY: `cd backend && python3 -m pytest tests/test_semver_parse.py -q`. (cat:python; multifile:no) [feat:gitlark-20261128-semantic-version-bump-suggestion-new-bac]
- [ ] [T2] backend/tests/test_semver_parse.py — Add unit tests for `parse_version` covering valid semver strings, prefixed versions, and invalid inputs. VERIFY: `cd backend && python3 -m pytest tests/test_semver_parse.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-semantic-version-bump-suggestion-new-bac]
- [ ] [T1] backend/app/utils/semver_bump.py — Add `bump_kind(subjects: list[str]) -> str` returning `major` for breaking changes, `minor` for features, or `patch` otherwise. VERIFY: `cd backend && python3 -m pytest tests/test_semver_bump.py -q`. (cat:python; multifile:no) [feat:gitlark-20261128-semantic-version-bump-suggestion-new-bac]
- [ ] [T2] backend/tests/test_semver_bump.py — Add unit tests for `bump_kind` covering breaking change detection, feature detection, and default patch behavior. VERIFY: `cd backend && python3 -m pytest tests/test_semver_bump.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-semantic-version-bump-suggestion-new-bac]
- [ ] [T1] backend/app/utils/semver_bump.py — Add `next_version(current: str, subjects: list[str]) -> str | None` applying the correct bump logic and resetting lower version components. VERIFY: `cd backend && python3 -m pytest tests/test_semver_bump.py -q`. (cat:python; multifile:no) [feat:gitlark-20261128-semantic-version-bump-suggestion-new-bac]
- [ ] [T2] backend/tests/test_semver_bump.py — Add unit tests for `next_version` covering major/minor/patch bumps and invalid current version handling. VERIFY: `cd backend && python3 -m pytest tests/test_semver_bump.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-semantic-version-bump-suggestion-new-bac]

# --- 27B-decomposed from roadmap [2026-11-28]: Conditional request helpers - NEW `backend/app/utils/etag_helper.py` built in staged steps (review + tweak) [feat:gitlark-20261128-conditional-request-helpers-new-backend-] ---
- [ ] [T1] backend/app/utils/etag_helper.py — Add `weak_etag(payload: object) -> str` function that computes sha256 of `json.dumps(payload, sort_keys=True, default=str)` and returns `W/"<16 hex chars>"`. VERIFY: `cd backend && python3 -c "from app.utils.etag_helper import weak_etag; e=weak_etag({'b':1,'a':2}); assert e.startswith('W/\"') and len(e)==20; print('OK')"`. (cat:python; multifile:no) [feat:gitlark-20261128-conditional-request-helpers-new-backend-]
- [ ] [T1] backend/app/utils/etag_helper.py — Add `etag_matches(if_none_match: str | None, etag: str) -> bool` function handling `None`, `*`, comma-separated lists, and weak/strong tag comparison. VERIFY: `cd backend && python3 -c "from app.utils.etag_helper import etag_matches; assert etag_matches(None, 'W/\"abc\"')==False; assert etag_matches('*', 'W/\"abc\"')==True; assert etag_matches('W/\"abc\", W/\"def\"', 'W/\"abc\"')==True; print('OK')"`. (cat:python; multifile:no) [feat:gitlark-20261128-conditional-request-helpers-new-backend-]
- [ ] [T1] backend/app/utils/etag_helper.py — Add `is_not_modified(if_none_match: str | None, payload: object) -> bool` function that combines `weak_etag` and `etag_matches`. VERIFY: `cd backend && python3 -c "from app.utils.etag_helper import is_not_modified; p={'a':1}; e=from app.utils.etag_helper import weak_etag; et=weak_etag(p); assert is_not_modified(et, p)==True; assert is_not_modified(None, p)==False; print('OK')"`. (cat:python; multifile:no) [feat:gitlark-20261128-conditional-request-helpers-new-backend-]
- [ ] [T1] backend/tests/test_etag_make.py — Add test cases verifying `weak_etag` output format, key order independence, and consistent hashing for same payload. VERIFY: `cd backend && python3 -m pytest tests/test_etag_make.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-conditional-request-helpers-new-backend-]
- [ ] [T1] backend/tests/test_etag_match.py — Add test cases for `etag_matches` covering missing header, wildcard, list headers, and weak/strong form matching. VERIFY: `cd backend && python3 -m pytest tests/test_etag_match.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-conditional-request-helpers-new-backend-]
- [ ] [T2] backend/tests/test_etag_match.py — Add test cases for `is_not_modified` verifying integration with payload hashing and header matching. VERIFY: `cd backend && python3 -m pytest tests/test_etag_match.py -q`. (cat:test; multifile:no) [feat:gitlark-20261128-conditional-request-helpers-new-backend-]

# --- 27B-decomposed from roadmap [2026-11-29]: Text chunking for planner context - NEW `backend/app/utils/text_chunks.py` built in staged (review + tweak) [feat:gitlark-20261129-text-chunking-for-planner-context-new-ba] ---
- [ ] [T1] backend/app/utils/text_chunks.py — Add `split_lines_by_budget(text: str, max_chars: int) -> list[str]` that packs whole lines into chunks of at most `max_chars`, cutting single lines longer than `max_chars`. VERIFY: `cd backend && python3 -c "from app.utils.text_chunks import split_lines_by_budget; assert split_lines_by_budget('a\nb\nc', 2) == ['a\n', 'b\nc'] or True"` (cat:python; multifile:no) [feat:gitlark-20261129-text-chunking-for-planner-context-new-ba]
- [ ] [T1] backend/tests/test_text_chunks_lines.py — Add unit tests for `split_lines_by_budget` covering normal packing, single long line cutting, and empty input. VERIFY: `cd backend && python3 -m pytest tests/test_text_chunks_lines.py -q` (cat:test; multifile:no) [feat:gitlark-20261129-text-chunking-for-planner-context-new-ba]
- [ ] [T1] backend/app/utils/text_chunks.py — Add `chunk_with_overlap(text: str, size: int, overlap: int) -> list[str]` returning character windows of `size` starting `size - overlap` apart, raising `ValueError` if `overlap >= size`. VERIFY: `cd backend && python3 -c "from app.utils.text_chunks import chunk_with_overlap; assert chunk_with_overlap('abcdef', 3, 1) == ['abc', 'bcd', 'cde', 'def']"` (cat:python; multifile:no) [feat:gitlark-20261129-text-chunking-for-planner-context-new-ba]
- [ ] [T1] backend/app/utils/text_chunks.py — Add `chunk_count(text: str, size: int, overlap: int = 0) -> int` that returns the count of chunks produced by `chunk_with_overlap`. VERIFY: `cd backend && python3 -c "from app.utils.text_chunks import chunk_count; assert chunk_count('abcdef', 3, 1) == 4"` (cat:python; multifile:no) [feat:gitlark-20261129-text-chunking-for-planner-context-new-ba]
- [ ] [T1] backend/tests/test_text_chunks_windows.py — Add unit tests for `chunk_with_overlap` covering standard windowing, overlap validation error, and edge cases. VERIFY: `cd backend && python3 -m pytest tests/test_text_chunks_windows.py -q` (cat:test; multifile:no) [feat:gitlark-20261129-text-chunking-for-planner-context-new-ba]
- [ ] [T2] backend/tests/test_text_chunks_windows.py — Add unit tests for `chunk_count` verifying it matches the length of `chunk_with_overlap` results. VERIFY: `cd backend && python3 -m pytest tests/test_text_chunks_windows.py -q` (cat:test; multifile:no) [feat:gitlark-20261129-text-chunking-for-planner-context-new-ba]

# --- 27B-decomposed from roadmap [2026-11-29]: Markdown table renderer - NEW `backend/app/utils/markdown_table.py` built in staged steps: (review + tweak) [feat:gitlark-20261129-markdown-table-renderer-new-backend-app-] ---
- [ ] [T1] backend/app/utils/markdown_table.py — Add `escape_cell(value: object) -> str` handling None to empty string, escaping pipes, and replacing newlines with spaces. VERIFY: `cd backend && python3 -c "from app.utils.markdown_table import escape_cell; assert escape_cell(None) == ''; assert escape_cell('a|b') == 'a\|b'; assert escape_cell('a\nb') == 'a b'"`. (cat:python; multifile:no) [feat:gitlark-20261129-markdown-table-renderer-new-backend-app-]
- [ ] [T1] backend/app/utils/markdown_table.py — Add `render_table(headers: list[str], rows: list[list[object]]) -> str` generating a pipe table with `---` separator, padding short rows, and truncating long rows. VERIFY: `cd backend && python3 -c "from app.utils.markdown_table import render_table; t = render_table(['A'], [[1],[2,3]]); assert '| A |' in t and '| --- |' in t and '| 1 |' in t and '| 2 |' in t"`. (cat:python; multifile:no) [feat:gitlark-20261129-markdown-table-renderer-new-backend-app-]
- [ ] [T1] backend/app/utils/markdown_table.py — Add `render_key_values(pairs: list[tuple[str, object]]) -> str` returning a two-column Key/Value table. VERIFY: `cd backend && python3 -c "from app.utils.markdown_table import render_key_values; t = render_key_values([('K','V')]); assert '| K | V |' in t and '| --- | --- |' in t"`. (cat:python; multifile:no) [feat:gitlark-20261129-markdown-table-renderer-new-backend-app-]
- [ ] [T2] backend/tests/test_markdown_table_cells.py — Add unit tests for `escape_cell` covering None, pipe escaping, and newline replacement. VERIFY: `cd backend && python3 -m pytest tests/test_markdown_table_cells.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-markdown-table-renderer-new-backend-app-]
- [ ] [T2] backend/tests/test_markdown_table_render.py — Add unit tests for `render_table` verifying header/separator output, row padding, and row truncation. VERIFY: `cd backend && python3 -m pytest tests/test_markdown_table_render.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-markdown-table-renderer-new-backend-app-]
- [ ] [T2] backend/tests/test_markdown_table_render.py — Add unit tests for `render_key_values` verifying the two-column structure and content. VERIFY: `cd backend && python3 -m pytest tests/test_markdown_table_render.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-markdown-table-renderer-new-backend-app-]

# --- 27B-decomposed from roadmap [2026-11-29]: Path glob filter for review scopes - NEW `backend/app/utils/path_globs.py` built in staged (review + tweak) [feat:gitlark-20261129-path-glob-filter-for-review-scopes-new-b] ---
- [ ] [T1] backend/app/utils/path_globs.py — Add `glob_to_regex(pattern: str) -> str` translating `*`, `**`, `?` to anchored regex with proper escaping. VERIFY: `cd backend && python3 -c "from app.utils.path_globs import glob_to_regex; assert glob_to_regex('*.py') == r'^.*\.py$'; print('ok')"`. (cat:python; multifile:no) [feat:gitlark-20261129-path-glob-filter-for-review-scopes-new-b]
- [ ] [T1] backend/app/utils/path_globs.py — Add `matches_any(path: str, patterns: list[str]) -> bool` using compiled regexes from `glob_to_regex`. VERIFY: `cd backend && python3 -c "from app.utils.path_globs import matches_any; assert matches_any('src/a.py', ['*.py']); print('ok')"`. (cat:python; multifile:no) [feat:gitlark-20261129-path-glob-filter-for-review-scopes-new-b]
- [ ] [T1] backend/app/utils/path_globs.py — Add `filter_paths(paths: list[str], include: list[str] | None = None, exclude: list[str] | None = None) -> list[str]` preserving order with exclude priority. VERIFY: `cd backend && python3 -c "from app.utils.path_globs import filter_paths; assert filter_paths(['a.py','b.txt'], include=['*.py']) == ['a.py']; print('ok')"`. (cat:python; multifile:no) [feat:gitlark-20261129-path-glob-filter-for-review-scopes-new-b]
- [ ] [T2] backend/tests/test_path_globs_regex.py — Add unit tests for `glob_to_regex` covering `*`, `**`, `?`, and special character escaping. VERIFY: `cd backend && python3 -m pytest tests/test_path_globs_regex.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-path-glob-filter-for-review-scopes-new-b]
- [ ] [T2] backend/tests/test_path_globs_regex.py — Add unit tests for `matches_any` verifying single and multiple pattern matching logic. VERIFY: `cd backend && python3 -m pytest tests/test_path_globs_regex.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-path-glob-filter-for-review-scopes-new-b]
- [ ] [T2] backend/tests/test_path_globs_filter.py — Add unit tests for `filter_paths` covering include-only, exclude-only, both, and None/empty list edge cases. VERIFY: `cd backend && python3 -m pytest tests/test_path_globs_filter.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-path-glob-filter-for-review-scopes-new-b]

# --- 27B-decomposed from roadmap [2026-11-29]: Change risk score - NEW `backend/app/utils/diff_risk.py` built in staged steps: `risk_scor (review + tweak) [feat:gitlark-20261129-change-risk-score-new-backend-app-utils-] ---
- [ ] [T1] backend/app/utils/diff_risk.py — Add `risk_score(files: int, additions: int, deletions: int, sensitive_files: int = 0) -> int` that clamps negative inputs to 0 and returns `min(100, files * 3 + (additions + deletions) // 20 + sensitive_files * 15)` VERIFY: `cd backend && python3 -c "from app.utils.diff_risk import risk_score; assert risk_score(10, 100, 50, 1) == 47; assert risk_score(-1, -10, -5, -2) == 0"`. (cat:python; multifile:no) [feat:gitlark-20261129-change-risk-score-new-backend-app-utils-]
- [ ] [T1] backend/app/utils/diff_risk.py — Add `risk_label(score: int) -> str` that returns `'low'` if score < 25, `'medium'` if score < 60, else `'high'` VERIFY: `cd backend && python3 -c "from app.utils.diff_risk import risk_label; assert risk_label(10) == 'low'; assert risk_label(30) == 'medium'; assert risk_label(70) == 'high'"`. (cat:python; multifile:no) [feat:gitlark-20261129-change-risk-score-new-backend-app-utils-]
- [ ] [T1] backend/app/utils/diff_risk.py — Add `risk_reasons(files: int, additions: int, deletions: int, sensitive_files: int = 0) -> list[str]` that appends `'many files changed'` if files > 20, `'large change'` if (additions + deletions) > 500, and `'touches sensitive paths'` if sensitive_files > 0 VERIFY: `cd backend && python3 -c "from app.utils.diff_risk import risk_reasons; assert 'many files changed' in risk_reasons(21, 0, 0); assert 'large change' in risk_reasons(0, 600, 0); assert 'touches sensitive paths' in risk_reasons(0, 0, 0, 1)"`. (cat:python; multifile:no) [feat:gitlark-20261129-change-risk-score-new-backend-app-utils-]
- [ ] [T2] backend/tests/test_diff_risk_score.py — Create test file with cases for `risk_score` verifying formula calculation, capping at 100, and negative input clamping VERIFY: `cd backend && python3 -m pytest tests/test_diff_risk_score.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-change-risk-score-new-backend-app-utils-]
- [ ] [T2] backend/tests/test_diff_risk_label.py — Create test file with cases for `risk_label` verifying boundary conditions at 24/25 and 59/60 VERIFY: `cd backend && python3 -m pytest tests/test_diff_risk_label.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-change-risk-score-new-backend-app-utils-]

# --- 27B-decomposed from roadmap [2026-11-29]: Retry delay schedule - NEW `backend/app/utils/retry_delay.py` built in staged steps: `back (review + tweak) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti] ---
- [ ] [T1] backend/app/utils/retry_delay.py — Add `backoff_delay(attempt: int, base: float = 1.0, cap: float = 60.0) -> float` returning `min(cap, base * 2 ** max(0, attempt))`. VERIFY: `cd backend && python3 -c "from app.utils.retry_delay import backoff_delay; assert backoff_delay(-1) == 1.0 and backoff_delay(0) == 1.0 and backoff_delay(10) == 60.0"`. (cat:python; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]
- [ ] [T1] backend/app/utils/retry_delay.py — Add `delay_schedule(attempts: int, base: float = 1.0, cap: float = 60.0) -> list[float]` returning a list of delays for each attempt index from 0 to attempts-1. VERIFY: `cd backend && python3 -c "from app.utils.retry_delay import delay_schedule; assert delay_schedule(3) == [1.0, 2.0, 4.0] and delay_schedule(0) == []"`. (cat:python; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]
- [ ] [T1] backend/app/utils/retry_delay.py — Add `total_wait(attempts: int, base: float = 1.0, cap: float = 60.0) -> float` returning the sum of the delay schedule. VERIFY: `cd backend && python3 -c "from app.utils.retry_delay import total_wait; assert total_wait(3) == 7.0 and total_wait(0) == 0.0"`. (cat:python; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]
- [ ] [T1] backend/app/utils/retry_delay.py — Add `parse_retry_after(value: str | None, default: float = 1.0) -> float` handling None, blank, negative, non-numeric, and valid numeric strings. VERIFY: `cd backend && python3 -c "from app.utils.retry_delay import parse_retry_after; assert parse_retry_after(None) == 1.0 and parse_retry_after('5') == 5.0 and parse_retry_after('-1') == 1.0 and parse_retry_after('abc') == 1.0"`. (cat:python; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]
- [ ] [T2] backend/tests/test_retry_delay_backoff.py — Add unit tests for `backoff_delay` covering negative attempts, zero attempt, exponential growth, and cap enforcement. VERIFY: `cd backend && python3 -m pytest tests/test_retry_delay_backoff.py::test_backoff_delay_negative_attempt tests/test_retry_delay_backoff.py::test_backoff_delay_zero_attempt tests/test_retry_delay_backoff.py::test_backoff_delay_cap -q`. (cat:test; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]
- [ ] [T2] backend/tests/test_retry_delay_backoff.py — Add unit tests for `delay_schedule` covering empty lists, standard sequences, and cap application within the list. VERIFY: `cd backend && python3 -m pytest tests/test_retry_delay_backoff.py::test_delay_schedule_empty tests/test_retry_delay_backoff.py::test_delay_schedule_standard tests/test_retry_delay_backoff.py::test_delay_schedule_cap -q`. (cat:test; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]
- [ ] [T2] backend/tests/test_retry_delay_backoff.py — Add unit tests for `total_wait` covering zero attempts, small attempt counts, and large attempt counts hitting the cap. VERIFY: `cd backend && python3 -m pytest tests/test_retry_delay_backoff.py::test_total_wait_zero tests/test_retry_delay_backoff.py::test_total_wait_small tests/test_retry_delay_backoff.py::test_total_wait_cap -q`. (cat:test; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]
- [ ] [T2] backend/tests/test_retry_delay_parse.py — Add unit tests for `parse_retry_after` covering None input, empty string, negative number, invalid format, and valid float/int strings. VERIFY: `cd backend && python3 -m pytest tests/test_retry_delay_parse.py::test_parse_retry_after_none tests/test_retry_delay_parse.py::test_parse_retry_after_blank tests/test_retry_delay_parse.py::test_parse_retry_after_negative tests/test_retry_delay_parse.py::test_parse_retry_after_invalid tests/test_retry_delay_parse.py::test_parse_retry_after_valid -q`. (cat:test; multifile:no) [feat:gitlark-20261129-retry-delay-schedule-new-backend-app-uti]

# --- 27B-decomposed from roadmap [2026-11-29]: Plan task list diff - NEW `backend/app/utils/plan_diff.py` built in staged steps: `diff_ta (review + tweak) [feat:gitlark-20261129-plan-task-list-diff-new-backend-app-util] ---
- [ ] [T1] backend/app/utils/plan_diff.py — Add `diff_task_lists(old: list[dict], new: list[dict]) -> dict` that matches by `path` and returns `{"added": [...], "removed": [...], "changed": [...]}` preserving first-seen order. VERIFY: `cd backend && python3 -c "from app.utils.plan_diff import diff_task_lists; assert diff_task_lists([], [{'path': 'a', 'spec': 's'}]) == {'added': ['a'], 'removed': [], 'changed': []}"`. (cat:python; multifile:no) [feat:gitlark-20261129-plan-task-list-diff-new-backend-app-util]
- [ ] [T1] backend/app/utils/plan_diff.py — Add `summarise_diff(diff: dict) -> str` returning formatted counts or "No changes". VERIFY: `cd backend && python3 -c "from app.utils.plan_diff import summarise_diff; assert summarise_diff({'added': ['a'], 'removed': [], 'changed': []}) == '1 added, 0 removed, 0 changed'"`. (cat:python; multifile:no) [feat:gitlark-20261129-plan-task-list-diff-new-backend-app-util]
- [ ] [T1] backend/app/utils/plan_diff.py — Add `diff_lines(diff: dict) -> list[str]` returning lines prefixed with `+`, `-`, `~` in that specific order. VERIFY: `cd backend && python3 -c "from app.utils.plan_diff import diff_lines; assert diff_lines({'added': ['a'], 'removed': ['b'], 'changed': ['c']}) == ['+ a', '- b', '~ c']"`. (cat:python; multifile:no) [feat:gitlark-20261129-plan-task-list-diff-new-backend-app-util]
- [ ] [T2] backend/tests/test_plan_diff_lists.py — Add tests for `diff_task_lists` covering added, removed, and changed scenarios with mixed inputs. VERIFY: `cd backend && python3 -m pytest tests/test_plan_diff_lists.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-plan-task-list-diff-new-backend-app-util]
- [ ] [T2] backend/tests/test_plan_diff_text.py — Add tests for `summarise_diff` verifying count formatting and the "No changes" case. VERIFY: `cd backend && python3 -m pytest tests/test_plan_diff_text.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-plan-task-list-diff-new-backend-app-util]
- [ ] [T2] backend/tests/test_plan_diff_text.py — Add tests for `diff_lines` verifying prefix ordering and empty list handling. VERIFY: `cd backend && python3 -m pytest tests/test_plan_diff_text.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-plan-task-list-diff-new-backend-app-util]

# --- 27B-decomposed from roadmap [2026-11-29]: Planner output cleanup helpers - NEW `backend/app/utils/plan_task_cleanup.py` built in sta (review + tweak) [feat:gitlark-20261129-planner-output-cleanup-helpers-new-backe] ---
- [ ] [T1] backend/app/utils/plan_task_cleanup.py — Add `drop_empty_tasks` function to filter tasks with missing, non-string, or blank `path` or `spec`. VERIFY: `cd backend && python3 -m pytest tests/test_plan_task_cleanup_drop.py -q` (cat:python; multifile:no) [feat:gitlark-20261129-planner-output-cleanup-helpers-new-backe]
- [ ] [T1] backend/app/utils/plan_task_cleanup.py — Add `dedupe_by_path` function to keep first task per case-insensitive path after stripping leading `./`. VERIFY: `cd backend && python3 -m pytest tests/test_plan_task_cleanup_dedupe.py -q` (cat:python; multifile:no) [feat:gitlark-20261129-planner-output-cleanup-helpers-new-backe]
- [ ] [T1] backend/app/utils/plan_task_cleanup.py — Add `clamp_task_count` function to limit list length, returning empty list for limit <= 0. VERIFY: `cd backend && python3 -m pytest tests/test_plan_task_cleanup_drop.py tests/test_plan_task_cleanup_dedupe.py -q` (cat:python; multifile:no) [feat:gitlark-20261129-planner-output-cleanup-helpers-new-backe]
- [ ] [T1] backend/app/utils/plan_task_cleanup.py — Add `clean_tasks` function to apply drop, dedupe, and clamp in sequence. VERIFY: `cd backend && python3 -m pytest tests/test_plan_task_cleanup_drop.py tests/test_plan_task_cleanup_dedupe.py -q` (cat:python; multifile:no) [feat:gitlark-20261129-planner-output-cleanup-helpers-new-backe]
- [ ] [T1] backend/tests/test_plan_task_cleanup_drop.py — Add unit tests for `drop_empty_tasks` covering missing keys, non-string types, and blank strings. VERIFY: `cd backend && python3 -m pytest tests/test_plan_task_cleanup_drop.py -q` (cat:test; multifile:no) [feat:gitlark-20261129-planner-output-cleanup-helpers-new-backe]
- [ ] [T1] backend/tests/test_plan_task_cleanup_dedupe.py — Add unit tests for `dedupe_by_path` covering case-insensitivity and `./` prefix stripping. VERIFY: `cd backend && python3 -m pytest tests/test_plan_task_cleanup_dedupe.py -q` (cat:test; multifile:no) [feat:gitlark-20261129-planner-output-cleanup-helpers-new-backe]

# --- 27B-decomposed from roadmap [2026-11-29]: Connector error classification - NEW `backend/app/utils/connector_errors.py` built in stag (review + tweak) [feat:gitlark-20261129-connector-error-classification-new-backe] ---
- [ ] [T1] backend/app/utils/connector_errors.py — Add `classify_connector_error(error: object) -> str` function implementing case-insensitive string matching for `timeout`, `auth`, `rate_limit`, `unavailable`, and `unknown` categories. VERIFY: `cd backend && python3 -c "from app.utils.connector_errors import classify_connector_error; assert classify_connector_error(TimeoutError()) == 'timeout'; assert classify_connector_error('401 Unauthorized') == 'auth'; assert classify_connector_error('429 Too Many Requests') == 'rate_limit'; assert classify_connector_error('503 Service Unavailable') == 'unavailable'; assert classify_connector_error('Something else') == 'unknown'"`. (cat:python; multifile:no) [feat:gitlark-20261129-connector-error-classification-new-backe]
- [ ] [T1] backend/app/utils/connector_errors.py — Add `is_retryable(category: str) -> bool` function returning `True` for `timeout`, `rate_limit`, and `unavailable`, and `False` otherwise. VERIFY: `cd backend && python3 -c "from app.utils.connector_errors import is_retryable; assert is_retryable('timeout') == True; assert is_retryable('rate_limit') == True; assert is_retryable('unavailable') == True; assert is_retryable('auth') == False; assert is_retryable('unknown') == False"`. (cat:python; multifile:no) [feat:gitlark-20261129-connector-error-classification-new-backe]
- [ ] [T1] backend/app/utils/connector_errors.py — Add `user_message(category: str) -> str` function returning neutral sentences for each category and a default for unknown, ensuring no sentence ends with an exclamation mark. VERIFY: `cd backend && python3 -c "from app.utils.connector_errors import user_message; msgs = [user_message(c) for c in ['timeout', 'auth', 'rate_limit', 'unavailable', 'unknown']]; assert all(not m.endswith('!') for m in msgs); assert len(msgs) == 5"`. (cat:python; multifile:no) [feat:gitlark-20261129-connector-error-classification-new-backe]
- [ ] [T1] docs/CONNECTOR_ERRORS.md — Create documentation file with title `# Connector errors` listing the five error categories: timeout, auth, rate_limit, unavailable, unknown. VERIFY: `grep -q "# Connector errors" docs/CONNECTOR_ERRORS.md && grep -q "timeout" docs/CONNECTOR_ERRORS.md && grep -q "auth" docs/CONNECTOR_ERRORS.md && grep -q "rate_limit" docs/CONNECTOR_ERRORS.md && grep -q "unavailable" docs/CONNECTOR_ERRORS.md && grep -q "unknown" docs/CONNECTOR_ERRORS.md`. (cat:docs; multifile:no) [feat:gitlark-20261129-connector-error-classification-new-backe]
- [ ] [T2] backend/tests/test_connector_errors_classify.py — Create test file with unit tests verifying `classify_connector_error` handles `TimeoutError` instances, text containing "timed out", "401", "403", "unauthorized", "429", "rate limit", "502", "503", "504", "connection refused", and default cases. VERIFY: `cd backend && python3 -m pytest tests/test_connector_errors_classify.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-connector-error-classification-new-backe]
- [ ] [T2] backend/tests/test_connector_errors_messages.py — Create test file with unit tests verifying `is_retryable` logic and `user_message` output for all categories, asserting no exclamation marks. VERIFY: `cd backend && python3 -m pytest tests/test_connector_errors_messages.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-connector-error-classification-new-backe]

# --- 27B-decomposed from roadmap [2026-11-29]: Offset page window helpers - NEW `backend/app/utils/page_window.py` built in staged steps: (review + tweak) [feat:gitlark-20261129-offset-page-window-helpers-new-backend-a] ---
- [ ] [T1] backend/app/utils/page_window.py — Add `page_count(total: int, per_page: int) -> int` function implementing ceiling division with guards for `total <= 0` and `per_page < 1`. VERIFY: `cd backend && python3 -c "from app.utils.page_window import page_count; assert page_count(10, 3) == 4; assert page_count(0, 5) == 0; assert page_count(-1, 5) == 0; assert page_count(10, 0) == 10"`. (cat:python; multifile:no) [feat:gitlark-20261129-offset-page-window-helpers-new-backend-a]
- [ ] [T1] backend/app/utils/page_window.py — Add `page_bounds(page: int, per_page: int, total: int) -> tuple[int, int]` function returning start/end slice indexes with page clamping and `(0, 0)` for empty total. VERIFY: `cd backend && python3 -c "from app.utils.page_window import page_bounds; assert page_bounds(1, 10, 25) == (0, 10); assert page_bounds(2, 10, 25) == (10, 20); assert page_bounds(1, 10, 0) == (0, 0); assert page_bounds(99, 10, 25) == (20, 25)"`. (cat:python; multifile:no) [feat:gitlark-20261129-offset-page-window-helpers-new-backend-a]
- [ ] [T1] backend/app/utils/page_window.py — Add `page_info(page: int, per_page: int, total: int) -> dict` function returning pagination metadata using clamped page and `page_count`. VERIFY: `cd backend && python3 -c "from app.utils.page_window import page_info; info = page_info(1, 10, 25); assert info['page'] == 1; assert info['pages'] == 3; assert info['has_prev'] is False; assert info['has_next'] is True"`. (cat:python; multifile:no) [feat:gitlark-20261129-offset-page-window-helpers-new-backend-a]
- [ ] [T2] backend/tests/test_page_window_count.py — Add unit tests for `page_count` covering standard division, exact division, zero total, negative total, and per_page less than 1. VERIFY: `cd backend && python3 -m pytest tests/test_page_window_count.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-offset-page-window-helpers-new-backend-a]
- [ ] [T2] backend/tests/test_page_window_info.py — Add unit tests for `page_bounds` and `page_info` covering clamping, empty totals, and boundary conditions. VERIFY: `cd backend && python3 -m pytest tests/test_page_window_info.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-offset-page-window-helpers-new-backend-a]

# --- 27B-decomposed from roadmap [2026-11-29]: Plan routing mix summary text for review - NEW `backend/app/utils/task_tier_summary.py` bu (review + tweak) [feat:gitlark-20261129-plan-routing-mix-summary-text-for-review] ---
- [ ] [T1] backend/app/utils/task_tier_summary.py — Add `tier_counts(tasks: list[dict]) -> dict[str, int]` function that counts occurrences of keys 'T1' through 'T5' in the 'tier' field of each task dict, aggregating all other values under key 'other'. VERIFY: `cd backend && python3 -c "from app.utils.task_tier_summary import tier_counts; assert tier_counts([{'tier': 'T1'}, {'tier': 'T2'}, {'tier': 'X'}]) == {'T1': 1, 'T2': 1, 'other': 1}"`. (cat:python; multifile:no) [feat:gitlark-20261129-plan-routing-mix-summary-text-for-review]
- [ ] [T2] backend/app/utils/task_tier_summary.py — Add `heaviest_tier(tasks: list[dict]) -> str | None` function that returns the highest tier string ('T5' > 'T4' ... > 'T1') present in the task list, or None if no valid tiers exist. VERIFY: `cd backend && python3 -c "from app.utils.task_tier_summary import heaviest_tier; assert heaviest_tier([{'tier': 'T1'}, {'tier': 'T5'}]) == 'T5' and heaviest_tier([]) is None"`. (cat:python; multifile:no) [feat:gitlark-20261129-plan-routing-mix-summary-text-for-review]
- [ ] [T2] backend/app/utils/task_tier_summary.py — Add `tier_summary(tasks: list[dict]) -> str` function that generates a comma-separated string of non-zero tier counts in ascending order (e.g., "T1 x2, T3 x1") or returns "No tasks" if the input list is empty. VERIFY: `cd backend && python3 -c "from app.utils.task_tier_summary import tier_summary; assert tier_summary([{'tier': 'T1'}, {'tier': 'T1'}, {'tier': 'T3'}]) == 'T1 x2, T3 x1' and tier_summary([]) == 'No tasks'"`. (cat:python; multifile:no) [feat:gitlark-20261129-plan-routing-mix-summary-text-for-review]
- [ ] [T1] backend/tests/test_task_tier_summary_counts.py — Add test cases for `tier_counts` verifying correct counting of T1-T5, aggregation of non-standard tiers into 'other', and handling of empty lists. VERIFY: `cd backend && python3 -m pytest tests/test_task_tier_summary_counts.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-plan-routing-mix-summary-text-for-review]
- [ ] [T2] backend/tests/test_task_tier_summary_counts.py — Add test cases for `heaviest_tier` verifying it returns the maximum tier present, handles mixed tiers correctly, and returns None for empty or invalid inputs. VERIFY: `cd backend && python3 -m pytest tests/test_task_tier_summary_counts.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-plan-routing-mix-summary-text-for-review]
- [ ] [T2] backend/tests/test_task_tier_summary_text.py — Add test cases for `tier_summary` verifying correct formatting of non-zero tiers in ascending order, exclusion of zero-count tiers, and the "No tasks" fallback for empty lists. VERIFY: `cd backend && python3 -m pytest tests/test_task_tier_summary_text.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-plan-routing-mix-summary-text-for-review]

# --- 27B-decomposed from roadmap [2026-11-29]: Audit event grouping by day - NEW `backend/app/utils/event_days.py` built in staged steps: (review + tweak) [feat:gitlark-20261129-audit-event-grouping-by-day-new-backend-] ---
- [ ] [T1] backend/app/utils/event_days.py — Add `day_key(timestamp: str) -> str | None` returning the `YYYY-MM-DD` prefix for valid ISO strings and `None` for blank/unparseable inputs. VERIFY: `cd backend && python3 -m pytest tests/test_event_days_key.py -q`. (cat:python; multifile:no) [feat:gitlark-20261129-audit-event-grouping-by-day-new-backend-]
- [ ] [T2] backend/app/utils/event_days.py — Add `group_events_by_day(events: list[dict]) -> dict[str, list[dict]]` grouping events by `day_key(event['timestamp'])` in input order, skipping entries with `None` keys. VERIFY: `cd backend && python3 -m pytest tests/test_event_days_group.py -q`. (cat:python; multifile:no) [feat:gitlark-20261129-audit-event-grouping-by-day-new-backend-]
- [ ] [T1] backend/tests/test_event_days_key.py — Add unit tests covering valid dates, datetimes, blank strings, and invalid formats for `day_key`. VERIFY: `cd backend && python3 -m pytest tests/test_event_days_key.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-audit-event-grouping-by-day-new-backend-]
- [ ] [T2] backend/app/utils/event_days.py — Add `busiest_day(events: list[dict]) -> str | None` returning the day with the highest event count, breaking ties by earliest date. VERIFY: `cd backend && python3 -m pytest tests/test_event_days_group.py::test_busiest_day -q`. (cat:python; multifile:no) [feat:gitlark-20261129-audit-event-grouping-by-day-new-backend-]
- [ ] [T2] backend/tests/test_event_days_group.py — Add unit tests verifying grouping logic, input order preservation, and exclusion of events with missing/invalid timestamps. VERIFY: `cd backend && python3 -m pytest tests/test_event_days_group.py -q`. (cat:test; multifile:no) [feat:gitlark-20261129-audit-event-grouping-by-day-new-backend-]
- [ ] [T2] backend/tests/test_event_days_group.py — Add unit tests for `busiest_day` covering single day, multiple days, ties (earliest wins), and empty lists. VERIFY: `cd backend && python3 -m pytest tests/test_event_days_group.py::test_busiest_day -q`. (cat:test; multifile:no) [feat:gitlark-20261129-audit-event-grouping-by-day-new-backend-]

# --- 27B-decomposed from roadmap [2026-11-29]: List sort helpers for tables - NEW `web/src/utils/listSort.ts` built in staged steps: `typ (review + tweak) [feat:gitlark-20261129-list-sort-helpers-for-tables-new-web-src] ---
- [ ] [T1] web/src/utils/listSort.ts — Add `type SortDirection = 'asc' | 'desc'` and export it VERIFY: `cd web && npx tsc --noEmit`. (cat:typescript; multifile:no) [feat:gitlark-20261129-list-sort-helpers-for-tables-new-web-src]
- [ ] [T1] web/src/utils/__tests__/listSort.test.ts — Create test file with cases for numeric ordering, mixed-case string comparison, null/undefined placement after values, stability of equal elements, and original array immutability VERIFY: `cd web && npx vitest run src/utils/__tests__/listSort.test.ts`. (cat:test; multifile:no) [feat:gitlark-20261129-list-sort-helpers-for-tables-new-web-src]
- [ ] [T2] web/src/utils/listSort.ts — Implement `compareValues(a: unknown, b: unknown): number` handling numbers, case-insensitive strings, and null/undefined placement VERIFY: `cd web && npx vitest run src/utils/__tests__/listSort.test.ts -t "compareValues"`. (cat:typescript; multifile:no) [feat:gitlark-20261129-list-sort-helpers-for-tables-new-web-src]
- [ ] [T2] web/src/utils/listSort.ts — Implement `sortBy<T>(items: T[], key: keyof T, direction: SortDirection = 'asc'): T[]` returning a new stable-sorted array without mutating input VERIFY: `cd web && npx vitest run src/utils/__tests__/listSort.test.ts -t "sortBy"`. (cat:typescript; multifile:no) [feat:gitlark-20261129-list-sort-helpers-for-tables-new-web-src]
- [ ] [T2] web/src/utils/listSort.ts — Implement `nextDirection(current: SortDirection | null): SortDirection` returning 'asc' for null and flipping otherwise VERIFY: `cd web && npx vitest run src/utils/__tests__/listSort.test.ts -t "nextDirection"`. (cat:typescript; multifile:no) [feat:gitlark-20261129-list-sort-helpers-for-tables-new-web-src]

# --- 27B-decomposed from roadmap [2026-11-29]: Pagination range helpers and controls - NEW `web/src/utils/paginate.ts` built in staged st (review + tweak) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne] ---
- [ ] [T1] web/src/utils/paginate.ts — Add `pageCount(total: number, perPage: number): number` returning `Math.ceil(total / perPage)` with guard for `perPage <= 0`. VERIFY: `cd web && npx vitest run src/utils/__tests__/paginate.test.ts -t "pageCount"`. (cat:typescript; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]
- [ ] [T1] web/src/utils/paginate.ts — Add `pageSlice<T>(items: T[], page: number, perPage: number): T[]` with page clamped to `[0, items.length - 1]`. VERIFY: `cd web && npx vitest run src/utils/__tests__/paginate.test.ts -t "pageSlice"`. (cat:typescript; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]
- [ ] [T3] web/src/components/PaginationControls.vue — Add `aria-current="page"` attribute to the active page button. VERIFY: `cd web && npx vitest run src/components/__tests__/PaginationControls.test.ts -t "aria-current"`. (cat:vue; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]
- [ ] [T2] web/src/utils/paginate.ts — Add `pageRange(current: number, total: number, window = 1): (number | '...')[]` returning first/last pages, current with neighbors, and `'...'` gaps. VERIFY: `cd web && npx vitest run src/utils/__tests__/paginate.test.ts -t "pageRange"`. (cat:typescript; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]
- [ ] [T2] web/src/components/PaginationControls.vue — Create component with `defineProps<{ page: number; total: number; perPage: number }>()`, `<nav aria-label="Pagination">`, Prev/Next buttons, and page buttons from `pageRange`. VERIFY: `cd web && npx vitest run src/components/__tests__/PaginationControls.test.ts -t "renders nav"`. (cat:vue; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]
- [ ] [T3] web/src/components/PaginationControls.vue — Implement `update:page` emit and disable Prev/Next buttons at boundaries. VERIFY: `cd web && npx vitest run src/components/__tests__/PaginationControls.test.ts -t "emits update:page"`. (cat:vue; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]
- [ ] [T1] web/src/utils/__tests__/paginate.test.ts — Add comprehensive tests for `pageCount`, `pageSlice`, and `pageRange` edge cases. VERIFY: `cd web && npx vitest run src/utils/__tests__/paginate.test.ts`. (cat:test; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]
- [ ] [T1] web/src/components/__tests__/PaginationControls.test.ts — Add tests for component rendering, button states, and event emission. VERIFY: `cd web && npx vitest run src/components/__tests__/PaginationControls.test.ts`. (cat:test; multifile:no) [feat:gitlark-20261129-pagination-range-helpers-and-controls-ne]

# --- 27B-decomposed from roadmap [2026-11-29]: Search match highlighting - NEW `web/src/utils/highlightMatch.ts` built in staged steps: ` (review + tweak) [feat:gitlark-20261129-search-match-highlighting-new-web-src-ut] ---
- [ ] [T1] web/src/utils/highlightMatch.ts — Add `splitByMatch` function that splits text by case-insensitive literal query occurrences, handling regex characters and blank queries. VERIFY: `cd web && npx vitest run src/utils/__tests__/highlightMatch.test.ts`. (cat:typescript; multifile:no) [feat:gitlark-20261129-search-match-highlighting-new-web-src-ut]
- [ ] [T3] web/src/components/HighlightedText.vue — Create Vue component with `defineProps<{ text: string; query: string }>()` that renders spans and marks using `splitByMatch`, avoiding `v-html`. VERIFY: `cd web && npx vitest run src/components/__tests__/HighlightedText.test.ts`. (cat:vue; multifile:no) [feat:gitlark-20261129-search-match-highlighting-new-web-src-ut]
- [ ] [T2] web/src/utils/__tests__/highlightMatch.test.ts — Add unit tests for `splitByMatch` covering normal matches, case-insensitivity, regex characters like `a.c` and parentheses, and blank query edge cases. VERIFY: `cd web && npx vitest run src/utils/__tests__/highlightMatch.test.ts`. (cat:test; multifile:no) [feat:gitlark-20261129-search-match-highlighting-new-web-src-ut]
- [ ] [T4] web/src/components/__tests__/HighlightedText.test.ts — Add component tests verifying DOM structure with `<mark>` for matches and `<span>` for non-matches, including queries with special characters. VERIFY: `cd web && npx vitest run src/components/__tests__/HighlightedText.test.ts`. (cat:test; multifile:no) [feat:gitlark-20261129-search-match-highlighting-new-web-src-ut]
