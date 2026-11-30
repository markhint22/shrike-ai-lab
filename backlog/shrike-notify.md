# shrike-notify — RELEASE-READINESS backlog (27B-friendly), release-blockers FIRST
# queue_refill.py pulls [T1-T5] items top-down, so blockers get worked first.

# --- refill (2026-09-05): remaining uncovered guards/bounds (service is well-tested) ---

# --- refill 2026-09-06: new self-contained pure modules + pytest (landable T1-T2) ---

# --- refill 2026-09-06: build-out toward a usable pub/sub service (publish/subscribe/messages already wired) ---

# --- refill 2026-09-06b: more pub/sub build-out ---

# --- 27B-decomposed from roadmap [2026-09-07]: Tokens endpoint + scoped auth (require_auth path) {cat: backend; size: M; multifile: yes;  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Retention caps + message TTL + topic list/stats endpoints {cat: backend; size: M; multifil (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Priority/tag validation + quiet-hours delivery gating {cat: backend; size: S; multifile: n (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Health details + rate-limit headers + a publish client helper (dogfood) {cat: backend; siz (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Gate GET /tokens and POST /tokens/revoke behind require_auth — currently in `backend/app/r (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Wire the already-built TokenStore into token issue/revoke so persistence is consistent wit (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Make NOTIFY_MAX_MESSAGE_LENGTH actually control the publish body limit — `backend/app/conf (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Delete domain-irrelevant orphaned utility modules with zero call sites — `backend/app/util (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Remove the dead duplicate TTL-expiry implementation before freeze — `backend/app/utils/ttl (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Fix phantom `get_token_store` import crashing persisted-auth wiring — `backend/app/depende (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Fix `is_expired()` signature/type mismatch vs. its only caller — `backend/app/services/ttl (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Close token-revocation authorization gap on POST /tokens/revoke — `backend/app/routers/mes (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Delete the duplicate QuietHoursConfig/should_defer_delivery landmine in `backend/app/utils (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Evict expired/revoked entries from the in-memory `_issued_tokens` registry — `backend/app/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Delete 8 garbage tracked files whose names are leftover LLM/aider chat text, not real sour (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Persist and return the validated `severity` field instead of discarding it after validatio (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire `get_auth_manager()`/`AuthManager` into the actual token endpoints so persisted token (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire quiet-hours delivery gating into the actual publish path — `backend/app/services/brok (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Expose `min_priority`/`tag` query filters on `GET /{topic}/messages` — `backend/app/servic (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Delete the orphaned `delivery_receipt()` helper in `backend/app/services/receipt.py` — thi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire rate-limit response headers into the publish endpoint — `backend/app/services/rate_he (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Wire `settings.quiet_hours_config` onto the process-wide broker singleton at startup — `ba (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Add a message-TTL `Settings` field and wire it into the broker singleton — `backend/app/co (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Enforce retention cap and TTL on the persisted message store, not just in-memory history — (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Delete the unverified-signature `validate_scope_token()`/`token_allows()` pair in `backend (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: `QuietHoursConfig.timezone` is a fully dead field — modeled, tested, never configurable or (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Remove the duplicate `is_quiet_hours_active()` definition in `backend/app/utils/quiet_hour (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire up or delete the fully-orphaned `backend/app/services/topic_stats.py` — `summarize_to (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Remove the unused `get_greeting()` demo function — `backend/app/utils/garbage.py` defines  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Consolidate the duplicated quiet-hours/delivery-decision helpers — only one code path is a (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Wire or delete `publish_message()` in `app/utils/publish_client.py` — this async HTTP-clie (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: A revoked token becomes valid again after any process restart, even with `NOTIFY_PERSIST=1 (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: `app/models.py::Message` declares the `severity` field twice, back to back — lines 112-113 (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Delete the orphaned `truncate_body()` helper in `app/models.py` — `truncate_body(body, max (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Delete the orphaned `severity_rank()`/`is_actionable()` pair in `app/utils/severity.py` —  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Delete the orphaned `normalize_topic()` helper in `app/utils/topic_slug.py` — this lenient (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-20]: Close the token-issuance auth bypass: `POST /tokens` is wide open even when `NOTIFY_REQUIR (review + tweak) [feat:shrike-notify-20260920-close-the-token-issuance-auth-bypass-pos] ---

# --- 27B-decomposed from roadmap [2026-09-20]: Retry/backoff-hardened Python publish client for real automation callers: `backend/app/uti (review + tweak) [feat:shrike-notify-20260920-retry-backoff-hardened-python-publish-cl] ---

# --- 27B-decomposed from roadmap [2026-09-20]: Pre-cutover smoke-check CLI: extend `backend/scripts/notify_cli.py` (or add a new `backend (review + tweak) [feat:shrike-notify-20260920-pre-cutover-smoke-check-cli-extend-backe] ---

# --- 27B-decomposed from roadmap [2026-09-20]: Cross-repo publish-contract regression test: `shared/scripts/overnight-queue/shrike_notify (review + tweak) [feat:shrike-notify-20260920-cross-repo-publish-contract-regression-t] ---

# --- 27B-decomposed from roadmap [2026-09-20]: Token minting/rotation helper for automation clients, with the scope tradeoff surfaced exp (review + tweak) [feat:shrike-notify-20260920-token-minting-rotation-helper-for-automa] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Close the token-issuance auth bypass: `POST /tokens` is wide open even when `NOTIFY_REQUIR (review + tweak) [feat:shrike-notify-20260921-close-the-token-issuance-auth-bypass-pos] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Retry/backoff-hardened Python publish client for real automation callers: `backend/app/uti (review + tweak) [feat:shrike-notify-20260921-retry-backoff-hardened-python-publish-cl] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Pre-cutover smoke-check CLI: extend `backend/scripts/notify_cli.py` (or add a new `backend (review + tweak) [feat:shrike-notify-20260921-pre-cutover-smoke-check-cli-extend-backe] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Cross-repo publish-contract regression test: `shared/scripts/overnight-queue/shrike_notify (review + tweak) [feat:shrike-notify-20260921-cross-repo-publish-contract-regression-t] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Token minting/rotation helper for automation clients, with the scope tradeoff surfaced exp (review + tweak) [feat:shrike-notify-20260921-token-minting-rotation-helper-for-automa] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Actually persist token revocation so it survives a restart — add a `revoked`/`revoked_at`  (review + tweak) [feat:shrike-notify-20260921-actually-persist-token-revocation-so-it-] ---

# --- 27B-decomposed from roadmap [2026-09-22]: `QuietHoursConfig.timezone`/`NOTIFY_QUIET_HOURS_TZ` is configurable but never actually applied to the real quiet-hours delivery decision — `backend/app/utils/quiet_hours.py`'s `resolve_timezone(tz_name)` is fully implemented and directly unit-tested (`tests/test_quiet_hours.py::test_resolve_timezone_valid`/`_invalid`) but has ZERO call sites anywhere outside its own test (confirmed via `grep -rn resolve_timezone app/` matching only its own definition). `is_within_quiet_hours()`/`should_deliver_now()` (called from `app/services/broker.py`'s `publish()`) always call `in_quiet_hours(dt.hour, ...)` using the message's raw UTC hour, never converting `dt` into the configured timezone first — so `NOTIFY_QUIET_HOURS_TZ`/`config.quiet_hours_config.timezone` has no actual effect on which hours count as "quiet" for any non-UTC deployment, despite being fully plumbed through `Settings`. (review + tweak) [feat:shrike-notify-20260922-wire-resolve-timezone-into-quiet-hours] ---

# --- 27B-decomposed from roadmap [2026-09-22]: The unverified-signature `validate_scope_token()`/`token_allows()` pair in `backend/app/security/scope.py` was never actually deleted despite an earlier roadmap item flagging it — re-verified 2026-09-22: `grep -rn 'validate_scope_token\|token_allows' backend/app backend/tests` still shows both functions have ZERO callers anywhere outside their own dedicated `tests/test_scope.py`, and TWO other test files (`tests/test_subscribe_api.py::test_subscribe_no_security_scope_imports`, `tests/test_dependencies.py::test_no_security_scope_references`) already assert other modules must NOT use them — confirming these functions are intentionally meant to stay dead/unused, just never actually removed. Only `require_wildcard_token` (imported by `app/routers/messages.py`) is real, live code in this file. (review + tweak) [feat:shrike-notify-20260922-delete-dead-scope-token-pair] ---

# --- 27B-decomposed from roadmap [2026-09-22]: `backend/app/utils/garbage.py` and `backend/tests/test_garbage.py` are both now fully-empty orphaned leftovers — `garbage.py` (1 byte) previously held the already-deleted `get_greeting()` demo function, and `test_garbage.py` (1 byte) is its equally-emptied test counterpart; neither is referenced anywhere (confirmed via `grep -rn 'utils.garbage\|utils import garbage' backend/app` returning nothing, and `backend/tests/test_cleanup_garbage.py` is a fully separate file testing an unrelated `scripts/cleanup_garbage.py`). (review + tweak) [feat:shrike-notify-20260922-delete-empty-garbage-files] ---

# --- 27B-decomposed from roadmap [2026-09-22]: `first_present()` in `backend/app/utils/coalesce.py` is fully implemented and unit-tested but has ZERO call sites anywhere in app/ (confirmed via `grep -rn 'utils.coalesce\|utils import coalesce\|first_present' app/` matching only its own module) — meanwhile `app/config.py`'s `message_ttl_seconds` field already hand-rolls the exact "first non-None of several env vars, else a default" pattern `first_present()` exists to express: `int(os.getenv("NOTIFY_TTL_SECONDS", os.getenv("NOTIFY_MESSAGE_TTL_SECONDS", "0")))`. (review + tweak) [feat:shrike-notify-20260922-wire-first-present-into-config] ---

# --- 27B-decomposed from roadmap [2026-09-22]: `validate_tags()` in `backend/app/utils/dedupe.py` is fully implemented and unit-tested (enforces non-empty, <=64-char, deduplicated tags) but has ZERO call sites anywhere in app/ (confirmed via `grep -rn 'utils.dedupe\|utils import dedupe\|validate_tags' app/` matching only its own module) — the real publish path (`app/routers/publish.py` line 63) instead calls `app.models.parse_tags()`, which silently strips/dedupes tags but enforces NO length cap and NO explicit rejection of invalid input, so an over-length tag is silently accepted rather than rejected with a clear error. (review + tweak) [feat:shrike-notify-20260922-wire-validate-tags-into-publish] ---

# --- 27B-decomposed from roadmap [2026-09-22]: `backend/scripts/token_mint.py` contains two full duplicate top-level script bodies back-to (review + tweak) [feat:shrike-notify-20260922-dedupe-token-mint-script] ---

# --- 27B-decomposed from roadmap [2026-09-22]: CORRECTION — tests/test_token_mint.py's duplicate test_cli_bootstrap_mint/test_cli_scope_wa (review + tweak) [feat:shrike-notify-20260922-dedupe-test-token-mint-tests] ---

# --- 27B-decomposed from roadmap [2026-09-22]: backend/tests/test_persistence.py::test_prune_by_ttl is defined EIGHT times in the same fil (review + tweak) [feat:shrike-notify-20260922-dedupe-test-prune-by-ttl] ---

# --- 27B-decomposed from roadmap [2026-09-22]: Delete the dead, differently-configured duplicate retry_delay() in backend/app/utils/backoff (review + tweak) [feat:shrike-notify-20260922-delete-dead-retry-delay] ---

# --- 27B-decomposed from roadmap [2026-09-22]: GET /tokens (list_tokens() in backend/app/routers/messages.py) always reads the in-memory, (review + tweak) [feat:shrike-notify-20260922-wire-persisted-tokens-into-list-tokens] ---

# --- 27B-decomposed from roadmap [2026-09-22]: backend/app/models.py::check_message_field_duplicates() is called TWICE at module leve (review + tweak) [feat:shrike-notify-20260922-dedupe-check-message-field-duplicates-call] ---

# --- 27B-decomposed from roadmap [2026-09-22]: backend/tests/test_ratelimit.py::test_bucket_count_tracks_distinct_keys is defined twice (review + tweak) [feat:shrike-notify-20260922-delete-empty-bucket-count-stub] ---

# --- research pass 2026-09-23: starvation-triggered grounded audit (dead code, test-coverage gaps, incomplete error handling) — cross-checked against existing backlog/roadmap entries to avoid duplicating the utils/ttl.py, validate_scope_token, quiet-hours-wiring, and token-persistence items already tracked there. ---

# --- research pass 2026-09-24: fresh grounded audit after the 2026-09-22 batch (delete-empty-garbage-files, wire-first-present-into-config, wire-persisted-tokens-into-list-tokens, wire-resolve-timezone-into-quiet-hours, wire-validate-tags-into-publish) landed and the backlog hit zero unchecked items. Re-verified two 2026-09-22 findings (`app/utils/garbage.py`, `app/security/scope.py::validate_scope_token`) are STILL present/unresolved in the current `overnight/feature` checkout despite being decomposed before — re-flagged below with fresh evidence rather than assumed-done. New findings driven by a full `pytest --cov=app --cov-report=term-missing` run (503 passed, 95% overall) plus manual read of every app/ module. ---

# --- 27B-decomposed from roadmap [2026-09-25]: Add a permanent AST-based duplicate-top-level-definition guard test across `backend/app/`  (review + tweak) [feat:shrike-notify-20260925-add-a-permanent-ast-based-duplicate-top-] ---

# --- 27B-decomposed from roadmap [2026-09-25]: Finally close the oscillating `backend/app/utils/ttl.py` duplicate with a permanent regres (review + tweak) [feat:shrike-notify-20260925-finally-close-the-oscillating-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-09-25]: Verify and, if still broken, fix `GET /tokens` reading only the in-memory token registry i (review + tweak) [feat:shrike-notify-20260925-verify-and-if-still-broken-fix-get-token] ---

# --- 27B-decomposed from roadmap [2026-09-25]: **[HUMAN/design]** Decide and land the fate of the orphaned `severity_rank()`/`is_actionab (review + tweak) [feat:shrike-notify-20260925-human-design-decide-and-land-the-fate-of] ---

# --- 27B-decomposed from roadmap [2026-09-25]: **[HUMAN/design]** Decide and land the fate of `QuietHoursConfig.timezone`/`NOTIFY_QUIET_H (review + tweak) [feat:shrike-notify-20260925-human-design-decide-and-land-the-fate-of] ---

# --- 27B-decomposed from roadmap [2026-09-25]: Add a `tail`/`watch` subcommand to `backend/scripts/notify_cli.py` that subscribes to a to (review + tweak) [feat:shrike-notify-20260925-add-a-tail-watch-subcommand-to-backend-s] ---

# --- 27B-decomposed from roadmap [2026-09-25]: Re-verify and either wire or drop `backend/app/utils/coalesce.py::first_present()` into `b (review + tweak) [feat:shrike-notify-20260925-re-verify-and-either-wire-or-drop-backen] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Consolidate the duplicate `/tokens` POST+GET routes defined in both `backend/app/routers/t (review + tweak) [feat:shrike-notify-20260926-consolidate-the-duplicate-tokens-post-ge] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Wire `settings.severity_gate_threshold` onto the live broker singleton, and stop duplicati (review + tweak) [feat:shrike-notify-20260926-wire-settings-severity-gate-threshold-on] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Close a live, currently-unmatched blind spot in the garbage-filename pre-commit guard — `b (review + tweak) [feat:shrike-notify-20260926-close-a-live-currently-unmatched-blind-s] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Run the production Docker container as a non-root user — `backend/Dockerfile` (`FROM pytho (review + tweak) [feat:shrike-notify-20260926-run-the-production-docker-container-as-a] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Pin exact dependency versions in `backend/requirements.txt` instead of unbounded floors —  (review + tweak) [feat:shrike-notify-20260926-pin-exact-dependency-versions-in-backend] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Add backup/editor-artifact patterns to `.gitignore` — `.gitignore` today covers `.venv/`,  (review + tweak) [feat:shrike-notify-20260926-add-backup-editor-artifact-patterns-to-g] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Fix should_deliver_now()'s misleading quiet-hours docstring (review + tweak) [feat:shrike-notify-20260927-fix-misleading-quiet-hours-docstring] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Delete the orphaned SSE client/parsing utility pair (review + tweak) [feat:shrike-notify-20260927-delete-orphaned-sse-utils] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Delete the orphaned truncate.py helper module (review + tweak) [feat:shrike-notify-20260927-delete-orphaned-truncate-module] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Close real test-coverage gaps found in a fresh pytest --cov=app run (503->605 passed since last audit, still real gaps remain) (review + tweak) [feat:shrike-notify-20260927-close-app-coverage-gaps] ---

# --- 27B-decomposed from roadmap [2026-09-27]: Harden pre_commit_check.py + cleanup_garbage.py test coverage (pre_commit_check.py is at 10% line coverage today) (review + tweak) [feat:shrike-notify-20260927-harden-precommit-cleanup-script-tests] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Gate message-history, stats and topic-list reads behind auth when NOTIFY_REQUIRE_AUTH=1 —  (review + tweak) [feat:shrike-notify-20260930-gate-message-history-stats-and-topic-lis] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Refuse to start when NOTIFY_REQUIRE_AUTH=1 and the signing secret is the default — `backen (review + tweak) [feat:shrike-notify-20260930-refuse-to-start-when-notify-require-auth] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Apply message TTL at read time, not only on the next publish — TTL pruning runs only insid (review + tweak) [feat:shrike-notify-20260930-apply-message-ttl-at-read-time-not-only-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Make publish resilient to a failing message store — in `backend/app/services/broker.py::Br (review + tweak) [feat:shrike-notify-20260930-make-publish-resilient-to-a-failing-mess] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Stop fire-and-forget token persistence from silently losing writes — `backend/app/services (review + tweak) [feat:shrike-notify-20260930-stop-fire-and-forget-token-persistence-f] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Give SSE frames an `id:` and honor `Last-Event-ID` so reconnects don't replay everything — (review + tweak) [feat:shrike-notify-20260930-give-sse-frames-an-id-and-honor-last-eve] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Invalid `NOTIFY_QUIET_HOURS_TZ` string causes uncaught `ValueError` in `broker.publish()`  (review + tweak) [feat:shrike-notify-20261001-invalid-notify-quiet-hours-tz-string-cau] ---

# --- 27B-decomposed from roadmap [2026-10-01]: `startup_check()` creates a `TokenStore` engine that's never closed, leaking DB connection (review + tweak) [feat:shrike-notify-20261001-startup-check-creates-a-tokenstore-engin] ---

# --- 27B-decomposed from roadmap [2026-10-01]: `backend/tests/test_tokens_api.py` is missing despite 5+ roadmap items referencing it as t (review + tweak) [feat:shrike-notify-20261001-backend-tests-test-tokens-api-py-is-miss] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Hardcoded `allow_origins=["*"]` CORS with no environment override — `backend/app/main.py:4 (review + tweak) [feat:shrike-notify-20261001-hardcoded-allow-origins-cors-with-no-env] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Token endpoints have no rate limiting — `backend/app/routers/tokens.py`'s `POST /tokens`,  (review + tweak) [feat:shrike-notify-20261001-token-endpoints-have-no-rate-limiting-ba] ---

# --- 27B-decomposed from roadmap [2026-10-01]: `MessageStore.load()` fetches all rows then slices in Python instead of using SQL LIMIT —  (review + tweak) [feat:shrike-notify-20261001-messagestore-load-fetches-all-rows-then-] ---

# --- 27B-decomposed from roadmap [2026-10-02]: `_limiter` in `publish.py` is frozen at module import time — `backend/app/routers/publish. (review + tweak) [feat:shrike-notify-20261002-limiter-in-publish-py-is-frozen-at-modul] ---

# --- deterministic work supply 2026-10-14 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-17]: ⚠️ CORRECTION: invalid NOTIFY_QUIET_HOURS_TZ still 500s every publish — `broker.py:142` ca (review + tweak) [feat:shrike-notify-20261017-correction-invalid-notify-quiet-hours-tz] ---

# --- 27B-decomposed from roadmap [2026-10-17]: ⚠️ CORRECTION: `Broker.is_actionable()` silently drops severity="high" messages — `broker. (review + tweak) [feat:shrike-notify-20261017-correction-broker-is-actionable-silently] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete dead `AuthManager.revoke()` with untracked fire-and-forget task — `auth.py:262` def (review + tweak) [feat:shrike-notify-20261017-delete-dead-authmanager-revoke-with-untr] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete dead `SELECT Token` in `TokenStore.revoke_token()` — `persistence.py:283-285` execu (review + tweak) [feat:shrike-notify-20261017-delete-dead-select-token-in-tokenstore-r] ---

# --- 27B-decomposed from roadmap [2026-10-17]: Delete `test_requirements_pin.py` and `utils/versions.py` — `test_requirements_pin.py:9-12 (review + tweak) [feat:shrike-notify-20261017-delete-test-requirements-pin-py-and-util] ---

# --- 27B-decomposed from roadmap [2026-10-18]: GET /topics returns empty after process restart with NOTIFY_PERSIST=1 — `broker.topics()`  (review + tweak) [feat:shrike-notify-20261018-get-topics-returns-empty-after-process-r] ---

# --- deterministic work supply 2026-10-18 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-18]: broker.persistence_failures counter never surfaced in health endpoint — `broker.py:79,128` (review + tweak) [feat:shrike-notify-20261018-broker-persistence-failures-counter-neve] ---

# --- 27B-decomposed from roadmap [2026-10-18]: test_no_duplicate_definitions.py guard excludes tests/ — allowing duplicate test functions (review + tweak) [feat:shrike-notify-20261018-test-no-duplicate-definitions-py-guard-e] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `format_sse_frame()` in subscribe.py is dead — only its own test calls it — `subscribe.py: (review + tweak) [feat:shrike-notify-20261018-format-sse-frame-in-subscribe-py-is-dead] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `TokenStore.load_revoked_tokens()` is dead — startup_check never calls it — `persistence.p (review + tweak) [feat:shrike-notify-20261018-tokenstore-load-revoked-tokens-is-dead-s] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `require_wildcard_scope()` and `dispose_token_store()` in dependencies.py are both dead —  (review + tweak) [feat:shrike-notify-20261018-require-wildcard-scope-and-dispose-token] ---

# --- 27B-decomposed from roadmap [2026-10-18]: SSE history replay leaks `persisted: false` for DB-backed messages — `Message.persisted: b (review + tweak) [feat:shrike-notify-20261018-sse-history-replay-leaks-persisted-false] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Test `configure_logging` — `backend/app/logging_config.py:55` defines public `configure_lo (review + tweak) [feat:shrike-notify-20261018-test-configure-logging-backend-app-loggi] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Test `health_detailed` — `backend/app/main.py:227` defines public `health_detailed` with z (review + tweak) [feat:shrike-notify-20261019-test-health-detailed-backend-app-main-py] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Test `custom_openapi` — `backend/app/main.py:52` defines public `custom_openapi` with zero (review + tweak) [feat:shrike-notify-20261019-test-custom-openapi-backend-app-main-py-] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Test `require_wildcard_or_bootstrap` — Add tests for the untested public function at `back (review + tweak) [feat:shrike-notify-20261019-test-require-wildcard-or-bootstrap-add-t] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Test `list_tokens` — Add tests for the untested public function at `backend/app/routers/to (review + tweak) [feat:shrike-notify-20261019-test-list-tokens-add-tests-for-the-untes] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Health endpoint permanently returns 503 after any DB blip because it uses the lifetime cou (review + tweak) [feat:shrike-notify-20261020-health-endpoint-permanently-returns-503-] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix `broker._history` deque closure capturing wrong `history_size` — `backend/app/services (review + tweak) [feat:shrike-notify-20261020-fix-broker-history-deque-closure-capturi] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `/health/detailed` always returns `status: "ok"` even when persistence is degraded — `back (review + tweak) [feat:shrike-notify-20261020-health-detailed-always-returns-status-ok] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `schemas.py:TokenRequest` with `ge=1` constraint is a dead divergent duplicate — `backend/ (review + tweak) [feat:shrike-notify-20261020-schemas-py-tokenrequest-with-ge-1-constr] ---

# --- 27B-decomposed from roadmap [2026-10-20]: REST `GET /{topic}/messages` silently drops `persisted` field while SSE/WebSocket expose i (review + tweak) [feat:shrike-notify-20261020-rest-get-topic-messages-silently-drops-p] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `test_no_duplicate_definitions.py` has an exact-duplicate AST scan that masks the still-op (review + tweak) [feat:shrike-notify-20261020-test-no-duplicate-definitions-py-has-an-] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix smoke-check SSE check: publish before subscribing — `backend/scripts/notify_smoke_chec (review + tweak) [feat:shrike-notify-20261020-fix-smoke-check-sse-check-publish-before] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix smoke-check auth_rejection check false-fails on no-auth servers — `backend/scripts/not (review + tweak) [feat:shrike-notify-20261020-fix-smoke-check-auth-rejection-check-fal] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Fix `_resolve_health_status()` logic bug — `backend/app/main.py:199-205`: `_resolve_health (review + tweak) [feat:shrike-notify-20261021-fix-resolve-health-status-logic-bug-back] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Wire `publish.startup_check()` into app startup — `backend/app/routers/publish.py:78-82` d (review + tweak) [feat:shrike-notify-20261021-wire-publish-startup-check-into-app-star] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Delete 3 dead `Settings` fields in `config.py` — `backend/app/config.py:112-122` defines ` (review + tweak) [feat:shrike-notify-20261021-delete-3-dead-settings-fields-in-config-] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Fix normalize_topic to avoid trailing hyphens after truncation — `backend/app/utils/topic_ (review + tweak) [feat:shrike-notify-20261021-fix-normalize-topic-to-avoid-trailing-hy] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Fix SSE/WS duplicate frame delivery when a message is published during the subscribe-to-hi (review + tweak) [feat:shrike-notify-20261021-fix-sse-ws-duplicate-frame-delivery-when] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Delete empty `backend/app/utils/truncate.py` and `backend/tests/test_truncate.py` — both f (review + tweak) [feat:shrike-notify-20261021-delete-empty-backend-app-utils-truncate-] ---

# --- 27B-decomposed from roadmap [2026-10-28]: WebSocket subscribers can resume after disconnect without loss — SSE already honors `Last- (review + tweak) [feat:shrike-notify-20261028-websocket-subscribers-can-resume-after-d] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Drop slow subscribers cleanly instead of silently losing messages forever — `backend/app/s (review + tweak) [feat:shrike-notify-20261028-drop-slow-subscribers-cleanly-instead-of] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Accept webhook-style JSON bodies on publish — `PublishRequest` in `backend/app/schemas.py` (review + tweak) [feat:shrike-notify-20261028-accept-webhook-style-json-bodies-on-publ] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Token scopes can be a topic pattern, not only `*` or one exact topic — `backend/app/securi (review + tweak) [feat:shrike-notify-20261028-token-scopes-can-be-a-topic-pattern-not-] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Token listing shows when each token was last used — `TokenResult` in `backend/app/schemas. (review + tweak) [feat:shrike-notify-20261028-token-listing-shows-when-each-token-was-] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Topic stats report storage used — `GET /{topic}/stats` (`backend/app/routers/messages.py:: (review + tweak) [feat:shrike-notify-20261028-topic-stats-report-storage-used-get-topi] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Per-topic retention override — retention count is one global `history_size` (`NOTIFY_HISTO (review + tweak) [feat:shrike-notify-20261028-per-topic-retention-override-retention-c] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Quiet hours deliver one coalesced summary afterwards instead of losing deferred messages t (review + tweak) [feat:shrike-notify-20261028-quiet-hours-deliver-one-coalesced-summar] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Test `record_token_usage` and wire into token validation flow — `backend/app/services/auth (review + tweak) [feat:shrike-notify-20261028-test-record-token-usage-and-wire-into-to] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Test `get_last_used_at` for token audit trail — `backend/app/services/auth.py:370` defines (review + tweak) [feat:shrike-notify-20261028-test-get-last-used-at-for-token-audit-tr] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Keep delivering to the remaining subscribers after one slow subscriber is dropped — in `ba (review + tweak) [feat:shrike-notify-20261101-keep-delivering-to-the-remaining-subscri] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Bound the per-connection `seen_ids` dedupe set in SSE and WebSocket streams — `backend/app (review + tweak) [feat:shrike-notify-20261101-bound-the-per-connection-seen-ids-dedupe] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Cap `Broker.held_quiet_messages` per topic — `backend/app/services/broker.py::Broker.publi (review + tweak) [feat:shrike-notify-20261101-cap-broker-held-quiet-messages-per-topic] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Actually apply per-topic retention overrides in the running service — `Settings.topic_hist (review + tweak) [feat:shrike-notify-20261101-actually-apply-per-topic-retention-overr] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Stop the token usage registries leaking after revoke/expiry — `backend/app/services/auth.p (review + tweak) [feat:shrike-notify-20261101-stop-the-token-usage-registries-leaking-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Make `GET /tokens` report `last_used_at` for real — `TokenResult` in `backend/app/schemas. (review + tweak) [feat:shrike-notify-20261101-make-get-tokens-report-last-used-at-for-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Reject `*` inside topic names while still allowing it in token scopes — `backend/app/model (review + tweak) [feat:shrike-notify-20261101-reject-inside-topic-names-while-still-al] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Add subscribe-side tests for pattern-scoped tokens — pattern scopes (`ci-*`) are covered f (review + tweak) [feat:shrike-notify-20261101-add-subscribe-side-tests-for-pattern-sco] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Rate limit publishes per token scope as the roadmap's C1 requires — `backend/app/routers/p (review + tweak) [feat:shrike-notify-20261101-rate-limit-publishes-per-token-scope-as-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Document every env var in the README and guard against drift — the env table in `README.md (review + tweak) [feat:shrike-notify-20261101-document-every-env-var-in-the-readme-and] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Prove store pruning is idempotent — roadmap C5 requires "cleanup is idempotent" but `backe (review + tweak) [feat:shrike-notify-20261101-prove-store-pruning-is-idempotent-roadma] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Tokens for dotted topic names fail with a 500 although `validate_topic` allows `.` — token (review + tweak) [feat:shrike-notify-20261102-tokens-for-dotted-topic-names-fail-with-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: `GET /{topic}/messages?limit=N&min_priority=...` returns fewer than N messages for the in- (review + tweak) [feat:shrike-notify-20261102-get-topic-messages-limit-n-min-priority-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Same limit-before-filter defect on the persisted path — `backend/app/persistence.py::Messa (review + tweak) [feat:shrike-notify-20261102-same-limit-before-filter-defect-on-the-p] ---

# --- 27B-decomposed from roadmap [2026-11-02]: A malformed or non-positive env var crashes every request instead of falling back to its d (review + tweak) [feat:shrike-notify-20261102-a-malformed-or-non-positive-env-var-cras] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Bound the number of concurrent subscribers per topic — `backend/app/services/broker.py::Br (review + tweak) [feat:shrike-notify-20261102-bound-the-number-of-concurrent-subscribe] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Quiet-hours flush summary ignores messages evicted by the per-topic cap and never resets t (review + tweak) [feat:shrike-notify-20261102-quiet-hours-flush-summary-ignores-messag] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Let HTTP pollers fetch only new messages with `after_id` on `GET /{topic}/messages` — SSE  (review + tweak) [feat:shrike-notify-20261102-let-http-pollers-fetch-only-new-messages] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Accept `last_event_id` as a query parameter on the SSE endpoint, matching the WebSocket ro (review + tweak) [feat:shrike-notify-20261102-accept-last-event-id-as-a-query-paramete] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Send proxy-safe headers on the SSE stream — `backend/app/routers/subscribe.py::subscribe`  (review + tweak) [feat:shrike-notify-20261102-send-proxy-safe-headers-on-the-sse-strea] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Surface live broker state on `/health/detailed` — `backend/app/services/broker.py::Broker. (review + tweak) [feat:shrike-notify-20261102-surface-live-broker-state-on-health-deta] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Quiet-hours held messages are only flushed by the NEXT publish to the same topic, so a top (review + tweak) [feat:shrike-notify-20261104-quiet-hours-held-messages-are-only-flush] ---

# --- 27B-decomposed from roadmap [2026-11-04]: `Broker._drop_counts` leaks every unsubscribed queue that ever dropped a message, and `sum (review + tweak) [feat:shrike-notify-20261104-broker-drop-counts-leaks-every-unsubscri] ---

# --- 27B-decomposed from roadmap [2026-11-04]: `NOTIFY_MAX_SUBSCRIBERS_PER_TOPIC=0` cannot disable the cap although the README and the Se (review + tweak) [feat:shrike-notify-20261104-notify-max-subscribers-per-topic-0-canno] ---

# --- 27B-decomposed from roadmap [2026-11-04]: README env table documents defaults and formats that do not match the code, and nothing ch (review + tweak) [feat:shrike-notify-20261104-readme-env-table-documents-defaults-and-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: `publish_with_retry` ignores the server's `Retry-After` on 429 even though the publish end (review + tweak) [feat:shrike-notify-20261104-publish-with-retry-ignores-the-server-s-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: SSE/WS replay on connect is capped at the global `NOTIFY_HISTORY_SIZE`, ignoring per-topic (review + tweak) [feat:shrike-notify-20261104-sse-ws-replay-on-connect-is-capped-at-th] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Browser `EventSource` clients cannot authenticate to the SSE endpoint — `backend/app/depen (review + tweak) [feat:shrike-notify-20261104-browser-eventsource-clients-cannot-authe] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Token and revoked-token DB rows are never pruned, so `tokens`/`revoked_tokens` grow foreve (review + tweak) [feat:shrike-notify-20261104-token-and-revoked-token-db-rows-are-neve] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Test `request_validation_handler` — `backend/app/main.py:96` defines public `request_valid (review + tweak) [feat:shrike-notify-20261104-test-request-validation-handler-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Test `max_body_bytes` middleware — `backend/app/middleware.py:9` defines public `max_body_ (review + tweak) [feat:shrike-notify-20261104-test-max-body-bytes-middleware-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Test `get_current_user_scoped_sse` — `backend/app/dependencies.py:118` defines public `get (review + tweak) [feat:shrike-notify-20261106-test-get-current-user-scoped-sse-backend] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Test `require_topic_and_auth_sse` — `backend/app/dependencies.py:100` defines public `requ (review + tweak) [feat:shrike-notify-20261106-test-require-topic-and-auth-sse-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The WebSocket endpoint `GET /{topic}/ws` is dead in the deployed container because no WebS (review + tweak) [feat:shrike-notify-20261106-the-websocket-endpoint-get-topic-ws-is-d] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A non-string `severity` makes `POST /{topic}` return 500 and a boolean `priority` is silen (review + tweak) [feat:shrike-notify-20261106-a-non-string-severity-makes-post-topic-r] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The README env-table check is vacuous (always SKIPPED) and README documents wrong defaults (review + tweak) [feat:shrike-notify-20261106-the-readme-env-table-check-is-vacuous-al] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `validate_topic`/`validate_scope` accept a trailing newline — `backend/app/models.py` uses (review + tweak) [feat:shrike-notify-20261106-validate-topic-validate-scope-accept-a-t] ---

# --- 27B-decomposed from roadmap [2026-11-06]: One test sleeps 180 s of real time and eats a third of the 351 s suite — `backend/tests/te (review + tweak) [feat:shrike-notify-20261106-one-test-sleeps-180-s-of-real-time-and-e] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Browser JS on another origin cannot read the rate-limit, Retry-After or request-id headers (review + tweak) [feat:shrike-notify-20261106-browser-js-on-another-origin-cannot-read] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `GET /{topic}/messages?after_id=` returns the NEWEST `limit` messages after the id, so a p (review + tweak) [feat:shrike-notify-20261106-get-topic-messages-after-id-returns-the-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The OpenAPI schema omits auth and the 401/429 responses on the token and history routes ev (review + tweak) [feat:shrike-notify-20261106-the-openapi-schema-omits-auth-and-the-40] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `POST /{topic}` documents 401/422/429 but not the 400 (NUL byte) and 413 (body too large)  (review + tweak) [feat:shrike-notify-20261106-post-topic-documents-401-422-429-but-not] ---

# --- 27B-decomposed from roadmap [2026-11-06]: README API section is stale versus the real routes and shows a token format that no longer (review + tweak) [feat:shrike-notify-20261106-readme-api-section-is-stale-versus-the-r] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `app/middleware.py::max_body_bytes()` re-implements `Settings.max_body_bytes` (the same `m (review + tweak) [feat:shrike-notify-20261106-app-middleware-py-max-body-bytes-re-impl] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `Broker.topics()` (and so `GET /topics`) keeps listing topics whose retained messages have (review + tweak) [feat:shrike-notify-20261106-broker-topics-and-so-get-topics-keeps-li] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `_env_float` accepts `nan` and `inf`, so one bad env value silently breaks severity gating (review + tweak) [feat:shrike-notify-20261106-env-float-accepts-nan-and-inf-so-one-bad] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `NOTIFY_REQUIRE_AUTH=true` (or `True`, `yes`, `on`) silently leaves the service OPEN with  (review + tweak) [feat:shrike-notify-20261106-notify-require-auth-true-or-true-yes-on-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A JSON body containing `NaN`/`Infinity` or a lone UTF-16 surrogate makes `POST /{topic}` r (review + tweak) [feat:shrike-notify-20261106-a-json-body-containing-nan-infinity-or-a] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A single publish with a lone-surrogate tag poisons the whole topic: `GET /{topic}/messages (review + tweak) [feat:shrike-notify-20261106-a-single-publish-with-a-lone-surrogate-t] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `notify_cli.py watch` dies after 5 seconds of silence with an empty error message, so it c (review + tweak) [feat:shrike-notify-20261106-notify-cli-py-watch-dies-after-5-seconds] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Tags `null` and nested values are silently turned into the strings `"None"`, `"['x']"` and (review + tweak) [feat:shrike-notify-20261106-tags-null-and-nested-values-are-silently] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `publish_with_retry` sleeps for `nan` seconds when the server sends `Retry-After: nan` - ` (review + tweak) [feat:shrike-notify-20261106-publish-with-retry-sleeps-for-nan-second] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `notify_cli.load_payload` accepts JSON that is not an object and crashes with a traceback  (review + tweak) [feat:shrike-notify-20261106-notify-cli-load-payload-accepts-json-tha] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `MessageStore.prune(max_count=0)` deletes nothing, so a topic configured to retain zero me (review + tweak) [feat:shrike-notify-20261106-messagestore-prune-max-count-0-deletes-n] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `cleanup_garbage.find_garbage_paths` skips `.github` (and any directory with `.git`/`venv` (review + tweak) [feat:shrike-notify-20261106-cleanup-garbage-find-garbage-paths-skips] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `NOTIFY_DATABASE_URL` in the form hosting providers hand out crashes startup with a confus (review + tweak) [feat:shrike-notify-20261106-notify-database-url-in-the-form-hosting-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `notify_cli.fetch_sse_stream` (the engine behind the `watch` subcommand) has no test that  (review + tweak) [feat:shrike-notify-20261106-notify-cli-fetch-sse-stream-the-engine-b] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `TokenStore.prune_expired` has no test for the rows it must keep - `backend/app/persistenc (review + tweak) [feat:shrike-notify-20261106-tokenstore-prune-expired-has-no-test-for] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `backoff_delay`/`retry_delay` raise OverflowError for a large attempt number instead of re (review + tweak) [feat:shrike-notify-20261109-backoff-delay-retry-delay-raise-overflow] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `QuietHoursManager(max_held=0)` crashes with IndexError on the first `hold()`, and `is_wit (review + tweak) [feat:shrike-notify-20261109-quiethoursmanager-max-held-0-crashes-wit] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `summarize_topic` and `get_topic_stats` crash on the dict messages their docstrings say th (review + tweak) [feat:shrike-notify-20261109-summarize-topic-and-get-topic-stats-cras] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `filter_expired` reads the wrong key, so real message dicts (which carry `created_at`) are (review + tweak) [feat:shrike-notify-20261109-filter-expired-reads-the-wrong-key-so-re] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `normalize_priority` raises OverflowError for an infinite float instead of falling back to (review + tweak) [feat:shrike-notify-20261109-normalize-priority-raises-overflowerror-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `normalize_topic` with a non-positive `max_length` slices from the wrong end and returns a (review + tweak) [feat:shrike-notify-20261109-normalize-topic-with-a-non-positive-max-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `notify_smoke_check.check_publish_roundtrip` crashes with a traceback instead of reporting (review + tweak) [feat:shrike-notify-20261109-notify-smoke-check-check-publish-roundtr] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `notify_cli.check_sse_reception` has no timeout, so `run_smoke_checks` hangs forever on a  (review + tweak) [feat:shrike-notify-20261109-notify-cli-check-sse-reception-has-no-ti] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `test_startup_sets_broker_ttl` and `test_startup_sets_broker_severity_gate_threshold` asse (review + tweak) [feat:shrike-notify-20261109-test-startup-sets-broker-ttl-and-test-st] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `test_startup_check_initializes_limiter` never asserts that the limiter was initialised -  (review + tweak) [feat:shrike-notify-20261109-test-startup-check-initializes-limiter-n] ---

# --- 27B-decomposed from roadmap [2026-11-09]: The container image has no `.dockerignore`, so `COPY . .` in `backend/Dockerfile` bakes lo (review + tweak) [feat:shrike-notify-20261109-the-container-image-has-no-dockerignore-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: A deploy/restart waits forever on open SSE/WebSocket connections because uvicorn has no gr (review + tweak) [feat:shrike-notify-20261109-a-deploy-restart-waits-forever-on-open-s] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `parse_tags` raises TypeError for a non-iterable scalar tags value instead of returning an (review + tweak) [feat:shrike-notify-20261110-parse-tags-raises-typeerror-for-a-non-it] ---

# --- 27B-decomposed from roadmap [2026-11-10]: No test checks that the Railway healthcheck path is a real route, so renaming `/health` wo (review + tweak) [feat:shrike-notify-20261110-no-test-checks-that-the-railway-healthch] ---

# --- 27B-decomposed from roadmap [2026-11-10]: No test guarantees that every third-party package imported by `backend/app` and `backend/s (review + tweak) [feat:shrike-notify-20261110-no-test-guarantees-that-every-third-part] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `app/utils/dedupe.py` carries two byte-for-byte identical LRU set classes, `_BoundedSeen`  (review + tweak) [feat:shrike-notify-20261110-app-utils-dedupe-py-carries-two-byte-for] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `validate_topic`'s exact length boundary and non-string rejection are not pinned: the exis (review + tweak) [feat:shrike-notify-20261110-validate-topic-s-exact-length-boundary-a] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `Message.to_ntfy_dict()` hands out the message's own `tags` list, so a caller that appends (review + tweak) [feat:shrike-notify-20261110-message-to-ntfy-dict-hands-out-the-messa] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `_redact_param` (the per-parameter core of query-token log redaction) has no direct test - (review + tweak) [feat:shrike-notify-20261110-redact-param-the-per-parameter-core-of-q] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `RedactTokenFilter.filter` fallback for a record whose arguments do not match its format s (review + tweak) [feat:shrike-notify-20261110-redacttokenfilter-filter-fallback-for-a-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `AuthManager.revoke` for a token that is not in the in-memory registry has untested outcom (review + tweak) [feat:shrike-notify-20261110-authmanager-revoke-for-a-token-that-is-n] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `AuthService.get_last_used_at` and the usage counters are untested together - `backend/app (review + tweak) [feat:shrike-notify-20261110-authservice-get-last-used-at-and-the-usa] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `AuthManager.list_active` with a persistent store skips expired and malformed token ids, w (review + tweak) [feat:shrike-notify-20261110-authmanager-list-active-with-a-persisten] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `issue_token` persistence failure outside an event loop is untested - `backend/app/service (review + tweak) [feat:shrike-notify-20261111-issue-token-persistence-failure-outside-] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `record_token_usage` store failure outside an event loop is untested - `backend/app/servic (review + tweak) [feat:shrike-notify-20261111-record-token-usage-store-failure-outside] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `should_deliver_now` timezone override and priority rules in broker.py are untested - `bac (review + tweak) [feat:shrike-notify-20261111-should-deliver-now-timezone-override-and] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The guarded-name branch of `cleanup_garbage` is untested - `backend/scripts/cleanup_garbag (review + tweak) [feat:shrike-notify-20261111-the-guarded-name-branch-of-cleanup-garba] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `MaxBodyBytesMiddleware` with a non-numeric `Content-Length` is untested - `backend/app/mi (review + tweak) [feat:shrike-notify-20261111-maxbodybytesmiddleware-with-a-non-numeri] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `notify_cli.check_health` and `check_auth_rejection` failure paths are untested - `backend (review + tweak) [feat:shrike-notify-20261111-notify-cli-check-health-and-check-auth-r] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `notify_cli.check_sse_reception` and the default smoke payload are untested - `backend/scr (review + tweak) [feat:shrike-notify-20261111-notify-cli-check-sse-reception-and-the-d] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `notify_cli.main` smoke-check dispatch and missing publish arguments are untested - `backe (review + tweak) [feat:shrike-notify-20261111-notify-cli-main-smoke-check-dispatch-and] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `notify_cli.main` bootstrap-token secret handling and publish error exits are untested - ` (review + tweak) [feat:shrike-notify-20261111-notify-cli-main-bootstrap-token-secret-h] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `pre_commit_check.check_script_executable_and_syntax` has no test - `backend/scripts/pre_c (review + tweak) [feat:shrike-notify-20261111-pre-commit-check-check-script-executable] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `pre_commit_check.main` filename rules and exit codes have no test - `backend/scripts/pre_ (review + tweak) [feat:shrike-notify-20261111-pre-commit-check-main-filename-rules-and] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `token_mint --list-topics` and the invalid-scope guard in `mint_tokens` are untested - `ba (review + tweak) [feat:shrike-notify-20261111-token-mint-list-topics-and-the-invalid-s] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add file backend/tests/test_redact_param.py: `_redact_param` has no direct test - `backend (review + tweak) [feat:shrike-notify-20261111-add-file-backend-tests-test-redact-param] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add backend/.dockerignore so `COPY . .` stops baking local state into the image - `backend (review + tweak) [feat:shrike-notify-20261111-add-backend-dockerignore-so-copy-stops-b] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The WebSocket endpoint's invalid-topic close and auth-required close are untested - `backe (review + tweak) [feat:shrike-notify-20261111-the-websocket-endpoint-s-invalid-topic-c] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `format_sse` frame layout with and without `id` and `event` is not pinned directly - `back (review + tweak) [feat:shrike-notify-20261111-format-sse-frame-layout-with-and-without] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `Broker.unsubscribe` for a topic that was never subscribed is untested - `backend/app/serv (review + tweak) [feat:shrike-notify-20261111-broker-unsubscribe-for-a-topic-that-was-] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add a bounded in-memory delivery log module - create `backend/app/services/delivery_log.py (review + tweak) [feat:shrike-notify-20261111-add-a-bounded-in-memory-delivery-log-mod] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Record a delivery receipt for every accepted publish - in `backend/app/routers/publish.py` (review + tweak) [feat:shrike-notify-20261111-record-a-delivery-receipt-for-every-acce] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add `GET /{topic}/messages/{message_id}` returning one retained message - in `backend/app/ (review + tweak) [feat:shrike-notify-20261111-add-get-topic-messages-message-id-return] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add `GET /{topic}/messages/{message_id}/receipt` - in `backend/app/routers/messages.py` de (review + tweak) [feat:shrike-notify-20261111-add-get-topic-messages-message-id-receip] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Return the new message id in an `X-Message-ID` response header - in `backend/app/routers/p (review + tweak) [feat:shrike-notify-20261111-return-the-new-message-id-in-an-x-messag] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Expose `X-Message-ID` to browser clients - in `backend/app/main.py` add `"X-Message-ID"` t (review + tweak) [feat:shrike-notify-20261111-expose-x-message-id-to-browser-clients-i] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Document the lookup and receipt endpoints in the README - in `README.md` add two rows to t (review + tweak) [feat:shrike-notify-20261111-document-the-lookup-and-receipt-endpoint] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add a safe placeholder renderer - create `backend/app/utils/templating.py` with `render_te (review + tweak) [feat:shrike-notify-20261111-add-a-safe-placeholder-renderer-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Support a default value in a placeholder - in `backend/app/utils/templating.py` let `{{ na (review + tweak) [feat:shrike-notify-20261111-support-a-default-value-in-a-placeholder] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Accept an optional `vars` object on the publish body - in `backend/app/schemas.py` add `va (review + tweak) [feat:shrike-notify-20261111-accept-an-optional-vars-object-on-the-pu] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Render `vars` into the title and body when publishing - in `backend/app/routers/publish.py (review + tweak) [feat:shrike-notify-20261111-render-vars-into-the-title-and-body-when] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Document `vars` in the README - in `README.md` add a short "Templating" subsection under E (review + tweak) [feat:shrike-notify-20261112-document-vars-in-the-readme-in-readme-md] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add a pure topic-overview builder - create `backend/app/services/topic_overview.py` with ` (review + tweak) [feat:shrike-notify-20261112-add-a-pure-topic-overview-builder-create] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add `GET /topics/overview` as its own router - create `backend/app/routers/topic_admin.py` (review + tweak) [feat:shrike-notify-20261112-add-get-topics-overview-as-its-own-route] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Wire the topic admin router into the app - in `backend/app/main.py` import `topic_admin` n (review + tweak) [feat:shrike-notify-20261112-wire-the-topic-admin-router-into-the-app] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add `prefix` and `limit` query parameters to the overview - in `backend/app/routers/topic_ (review + tweak) [feat:shrike-notify-20261112-add-prefix-and-limit-query-parameters-to] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Document the overview endpoint - in `README.md` add one API table row `GET /topics/overvie (review + tweak) [feat:shrike-notify-20261112-document-the-overview-endpoint-in-readme] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add the `NOTIFY_METRICS_ENABLED` setting - in `backend/app/config.py` add `metrics_enabled (review + tweak) [feat:shrike-notify-20261112-add-the-notify-metrics-enabled-setting-i] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add a tiny counter registry with Prometheus text output - create `backend/app/services/met (review + tweak) [feat:shrike-notify-20261112-add-a-tiny-counter-registry-with-prometh] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Count publish outcomes - in `backend/app/routers/publish.py` call `metrics.inc("notify_pub (review + tweak) [feat:shrike-notify-20261112-count-publish-outcomes-in-backend-app-ro] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add the `GET /metrics` router, disabled by default - create `backend/app/routers/metrics_r (review + tweak) [feat:shrike-notify-20261112-add-the-get-metrics-router-disabled-by-d] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Wire the metrics router into the app - in `backend/app/main.py` import `metrics_router` an (review + tweak) [feat:shrike-notify-20261112-wire-the-metrics-router-into-the-app-in-] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add a read-only per-topic rate-limit status route - create `backend/app/routers/rate_statu (review + tweak) [feat:shrike-notify-20261112-add-a-read-only-per-topic-rate-limit-sta] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Wire the rate-status router into the app - in `backend/app/main.py` import `rate_status` a (review + tweak) [feat:shrike-notify-20261112-wire-the-rate-status-router-into-the-app] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Document metrics and limits in the README - in `README.md` add the `NOTIFY_METRICS_ENABLED (review + tweak) [feat:shrike-notify-20261112-document-metrics-and-limits-in-the-readm] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add client snippets - create `docs/SDK_SNIPPETS.md` with fenced `bash` (curl publish and s (review + tweak) [feat:shrike-notify-20261112-add-client-snippets-create-docs-sdk-snip] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Document retention and pruning - create `docs/RETENTION.md` describing, from reading `back (review + tweak) [feat:shrike-notify-20261112-document-retention-and-pruning-create-do] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Document subscribing and resuming - create `docs/SUBSCRIBING.md` covering SSE (`GET /{topi (review + tweak) [feat:shrike-notify-20261112-document-subscribing-and-resuming-create] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Document the health endpoints - create `docs/OPERATIONS.md` with a table of the keys retur (review + tweak) [feat:shrike-notify-20261112-document-the-health-endpoints-create-doc] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Link the new docs from the README - in `README.md` add a "Docs" section listing `docs/SDK_ (review + tweak) [feat:shrike-notify-20261112-link-the-new-docs-from-the-readme-in-rea] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add the message filter helpers - create `backend/app/utils/message_filter.py` with `parse_ (review + tweak) [feat:shrike-notify-20261112-add-the-message-filter-helpers-create-ba] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add the `q` filter to the history route - in `backend/app/routers/messages.py` import `fil (review + tweak) [feat:shrike-notify-20261112-add-the-q-filter-to-the-history-route-in] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the `since` and `until` window - in `backend/app/routers/messages.py` add `since: str  (review + tweak) [feat:shrike-notify-20261113-add-the-since-and-until-window-in-backen] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the `severity` filter - in `backend/app/routers/messages.py` add `severity: str | None (review + tweak) [feat:shrike-notify-20261113-add-the-severity-filter-in-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Document the history filters - in `README.md` change the `GET /{topic}/messages` table row (review + tweak) [feat:shrike-notify-20261113-document-the-history-filters-in-readme-m] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the tag counting helper - create `backend/app/utils/tag_counts.py` with `count_tags(me (review + tweak) [feat:shrike-notify-20261113-add-the-tag-counting-helper-create-backe] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the tags router - create `backend/app/routers/tags.py` with `router = APIRouter(tags=[ (review + tweak) [feat:shrike-notify-20261113-add-the-tags-router-create-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Wire the tags router into the app - in `backend/app/main.py` change the import line `from  (review + tweak) [feat:shrike-notify-20261113-wire-the-tags-router-into-the-app-in-bac] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Document the tags route - in `README.md` add an API table row `| GET | /{topic}/tags?prefi (review + tweak) [feat:shrike-notify-20261113-document-the-tags-route-in-readme-md-add] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the message line formatter - in `backend/scripts/notify_cli.py` add `format_message_li (review + tweak) [feat:shrike-notify-20261113-add-the-message-line-formatter-in-backen] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the history fetch helper - in `backend/scripts/notify_cli.py` add `async def fetch_his (review + tweak) [feat:shrike-notify-20261115-add-the-history-fetch-helper-in-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the `history` subcommand arguments - in `parse_args()` of `backend/scripts/notify_cli. (review + tweak) [feat:shrike-notify-20261115-add-the-history-subcommand-arguments-in-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Dispatch the `history` subcommand - in `main()` of `backend/scripts/notify_cli.py` add `el (review + tweak) [feat:shrike-notify-20261115-dispatch-the-history-subcommand-in-main-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the two fields to the stats schema - in `backend/app/schemas.py` add `subscribers: int (review + tweak) [feat:shrike-notify-20261115-add-the-two-fields-to-the-stats-schema-i] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Report live subscribers in the stats route - in `get_stats` of `backend/app/routers/messag (review + tweak) [feat:shrike-notify-20261115-report-live-subscribers-in-the-stats-rou] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Report held quiet-hours messages in the stats route - in `get_stats` pass `held=len(broker (review + tweak) [feat:shrike-notify-20261115-report-held-quiet-hours-messages-in-the-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Document the stats route - in `README.md` add the API table row `| GET | /{topic}/stats |  (review + tweak) [feat:shrike-notify-20261115-document-the-stats-route-in-readme-md-ad] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the NDJSON encoder - create `backend/app/utils/ndjson.py` with `to_ndjson(rows: list[d (review + tweak) [feat:shrike-notify-20261115-add-the-ndjson-encoder-create-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the export router - create `backend/app/routers/export.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261116-add-the-export-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Make the export a download - in `backend/app/routers/export.py` pass `headers={'Content-Di (review + tweak) [feat:shrike-notify-20261116-make-the-export-a-download-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Wire the export router into the app - in `backend/app/main.py` import `export` from `app.r (review + tweak) [feat:shrike-notify-20261116-wire-the-export-router-into-the-app-in-b] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Document the export route - in `README.md` add the API table row `| GET | /{topic}/export? (review + tweak) [feat:shrike-notify-20261116-document-the-export-route-in-readme-md-a] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the retry schedule helper - create `backend/app/utils/retry_schedule.py` with `retry_s (review + tweak) [feat:shrike-notify-20261116-add-the-retry-schedule-helper-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the total wait helper - in `backend/app/utils/retry_schedule.py` add `total_retry_wait (review + tweak) [feat:shrike-notify-20261116-add-the-total-wait-helper-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the schedule text formatter - in `backend/app/utils/retry_schedule.py` add `format_ret (review + tweak) [feat:shrike-notify-20261116-add-the-schedule-text-formatter-in-backe] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Pin the retry defaults to the real client - create `backend/tests/test_retry_defaults_matc (review + tweak) [feat:shrike-notify-20261116-pin-the-retry-defaults-to-the-real-clien] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Pin the retry doc to the helper - create `backend/tests/test_retry_doc_pinned.py` that rea (review + tweak) [feat:shrike-notify-20261116-pin-the-retry-doc-to-the-helper-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the settings rows helper - create `backend/app/utils/settings_report.py` with `setting (review + tweak) [feat:shrike-notify-20261116-add-the-settings-rows-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the settings report formatter - in `backend/app/utils/settings_report.py` add `format_ (review + tweak) [feat:shrike-notify-20261116-add-the-settings-report-formatter-in-bac] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the advisory notes helper - in `backend/app/utils/settings_report.py` add `settings_no (review + tweak) [feat:shrike-notify-20261117-add-the-advisory-notes-helper-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the unknown environment variable check - create `backend/app/utils/env_check.py` with  (review + tweak) [feat:shrike-notify-20261117-add-the-unknown-environment-variable-che] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the malformed value check - in `backend/app/utils/env_check.py` add `malformed_env_val (review + tweak) [feat:shrike-notify-20261117-add-the-malformed-value-check-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the config report builder - create `backend/app/utils/config_command.py` with `build_c (review + tweak) [feat:shrike-notify-20261117-add-the-config-report-builder-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the `config` subcommand - in `backend/scripts/notify_cli.py` add `config_parser = subp (review + tweak) [feat:shrike-notify-20261117-add-the-config-subcommand-in-backend-scr] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the topics fetch helper - in `backend/scripts/notify_cli.py` add `async def fetch_topi (review + tweak) [feat:shrike-notify-20261117-add-the-topics-fetch-helper-in-backend-s] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the `topics` subcommand - in `backend/scripts/notify_cli.py` add a `topics` subparser  (review + tweak) [feat:shrike-notify-20261117-add-the-topics-subcommand-in-backend-scr] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the retention report helper - create `backend/app/services/retention_report.py` with ` (review + tweak) [feat:shrike-notify-20261117-add-the-retention-report-helper-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the retention router - create `backend/app/routers/retention.py` with `router = APIRou (review + tweak) [feat:shrike-notify-20261117-add-the-retention-router-create-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Wire the retention router - in `backend/app/main.py` import `retention` in the `from app.r (review + tweak) [feat:shrike-notify-20261117-wire-the-retention-router-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Document the retention route - in `README.md` add an API table row `| GET | /{topic}/reten (review + tweak) [feat:shrike-notify-20261117-document-the-retention-route-in-readme-m] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add an example to `PublishRequest` - in `backend/app/schemas.py` extend `PublishRequest.mo (review + tweak) [feat:shrike-notify-20261117-add-an-example-to-publishrequest-in-back] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add examples to `MessageOut` and `PublishResult` - in `backend/app/schemas.py` add `model_ (review + tweak) [feat:shrike-notify-20261117-add-examples-to-messageout-and-publishre] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add examples to `TopicStatsOut` and `TokenResult` - in `backend/app/schemas.py` add `model (review + tweak) [feat:shrike-notify-20261117-add-examples-to-topicstatsout-and-tokenr] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Pin that the examples validate - create `backend/tests/test_openapi_examples_validate.py`  (review + tweak) [feat:shrike-notify-20261117-pin-that-the-examples-validate-create-ba] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the hourly counts helper - create `backend/app/utils/activity.py` with `hourly_counts( (review + tweak) [feat:shrike-notify-20261117-add-the-hourly-counts-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the busiest-hour helper - in `backend/app/utils/activity.py` add `busiest_bucket(count (review + tweak) [feat:shrike-notify-20261117-add-the-busiest-hour-helper-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the activity router - create `backend/app/routers/activity.py` with `router = APIRoute (review + tweak) [feat:shrike-notify-20261117-add-the-activity-router-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Wire the activity router - in `backend/app/main.py` import `activity` in the `from app.rou (review + tweak) [feat:shrike-notify-20261117-wire-the-activity-router-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the message line renderer - create `backend/app/utils/render.py` with `render_message_ (review + tweak) [feat:shrike-notify-20261117-add-the-message-line-renderer-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the digest renderer with a length cap - in `backend/app/utils/render.py` add `truncate (review + tweak) [feat:shrike-notify-20261117-add-the-digest-renderer-with-a-length-ca] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the digest router - create `backend/app/routers/digest.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261118-add-the-digest-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Wire the digest router - in `backend/app/main.py` import `digest` in the `from app.routers (review + tweak) [feat:shrike-notify-20261118-wire-the-digest-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the delivery summary helper - create `backend/app/services/delivery_summary.py` with ` (review + tweak) [feat:shrike-notify-20261119-add-the-delivery-summary-helper-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the delivery summary router - create `backend/app/routers/delivery_summary.py` with `r (review + tweak) [feat:shrike-notify-20261119-add-the-delivery-summary-router-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Wire the delivery summary router - in `backend/app/main.py` import `delivery_summary` in t (review + tweak) [feat:shrike-notify-20261119-wire-the-delivery-summary-router-in-back] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the next change helper - create `backend/app/utils/quiet_status.py` with `next_quiet_c (review + tweak) [feat:shrike-notify-20261119-add-the-next-change-helper-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the status dict helper - in `backend/app/utils/quiet_status.py` add `quiet_hours_statu (review + tweak) [feat:shrike-notify-20261119-add-the-status-dict-helper-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the body splitter - create `backend/app/utils/split_body.py` with `split_body(body: st (review + tweak) [feat:shrike-notify-20261119-add-the-body-splitter-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the part numbering helper - in `backend/app/utils/split_body.py` add `number_parts(par (review + tweak) [feat:shrike-notify-20261119-add-the-part-numbering-helper-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the batch publish helper - create `backend/app/utils/publish_batch.py` with `async def (review + tweak) [feat:shrike-notify-20261119-add-the-batch-publish-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the batch summary line - in `backend/app/utils/publish_batch.py` add `summarize_batch( (review + tweak) [feat:shrike-notify-20261119-add-the-batch-summary-line-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the topic suggestion helper - create `backend/app/utils/topic_hint.py` with `suggest_t (review + tweak) [feat:shrike-notify-20261120-add-the-topic-suggestion-helper-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the priority and severity reference doc - create `docs/PRIORITY_AND_SEVERITY.md` (titl (review + tweak) [feat:shrike-notify-20261120-add-the-priority-and-severity-reference-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the module map doc - create `docs/MODULES.md` (title `# Module map`) with a section `# (review + tweak) [feat:shrike-notify-20261120-add-the-module-map-doc-create-docs-modul] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the scope description helper - create `backend/app/utils/scope_text.py` with `describe (review + tweak) [feat:shrike-notify-20261120-add-the-scope-description-helper-create-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the scope overlap helper - in `backend/app/utils/scope_text.py` add `scopes_overlap(a: (review + tweak) [feat:shrike-notify-20261120-add-the-scope-overlap-helper-in-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the token scopes doc pinned to the helpers - create `docs/TOKEN_SCOPES.md` (title `# T (review + tweak) [feat:shrike-notify-20261120-add-the-token-scopes-doc-pinned-to-the-h] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the priority breakdown helper - create `backend/app/utils/breakdown.py` with `priority (review + tweak) [feat:shrike-notify-20261120-add-the-priority-breakdown-helper-create] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the severity breakdown helper - in `backend/app/utils/breakdown.py` add `severity_brea (review + tweak) [feat:shrike-notify-20261120-add-the-severity-breakdown-helper-in-bac] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the breakdown router - create `backend/app/routers/breakdown.py` with `router = APIRou (review + tweak) [feat:shrike-notify-20261120-add-the-breakdown-router-create-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Wire the breakdown router - in `backend/app/main.py` import `breakdown` in the `from app.r (review + tweak) [feat:shrike-notify-20261120-wire-the-breakdown-router-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Document the breakdown - create `docs/BREAKDOWN.md` (title `# Priority and severity breakd (review + tweak) [feat:shrike-notify-20261120-document-the-breakdown-create-docs-break] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the message size helper - create `backend/app/utils/size_report.py` with `message_byte (review + tweak) [feat:shrike-notify-20261120-add-the-message-size-helper-create-backe] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the size summary helper - in `backend/app/utils/size_report.py` add `size_summary(mess (review + tweak) [feat:shrike-notify-20261120-add-the-size-summary-helper-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the size histogram helper - in `backend/app/utils/size_report.py` add `size_buckets(me (review + tweak) [feat:shrike-notify-20261120-add-the-size-histogram-helper-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the sizes router - create `backend/app/routers/sizes.py` with `router = APIRouter(tags (review + tweak) [feat:shrike-notify-20261120-add-the-sizes-router-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Wire the sizes router - in `backend/app/main.py` import `sizes` in the `from app.routers i (review + tweak) [feat:shrike-notify-20261121-wire-the-sizes-router-in-backend-app-mai] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the time-to-expiry helper - create `backend/app/utils/expiry.py` with `seconds_until_e (review + tweak) [feat:shrike-notify-20261121-add-the-time-to-expiry-helper-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the expiry summary helper - in `backend/app/utils/expiry.py` add `expiry_summary(creat (review + tweak) [feat:shrike-notify-20261121-add-the-expiry-summary-helper-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the expiry router - create `backend/app/routers/expiry.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261121-add-the-expiry-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Wire the expiry router - in `backend/app/main.py` import `expiry` in the `from app.routers (review + tweak) [feat:shrike-notify-20261121-wire-the-expiry-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the expiry report - create `docs/EXPIRY.md` (title `# Message expiry`) naming the (review + tweak) [feat:shrike-notify-20261121-document-the-expiry-report-create-docs-e] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the duration parser - create `backend/app/utils/duration.py` with `parse_duration(text (review + tweak) [feat:shrike-notify-20261121-add-the-duration-parser-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the duration formatter - in `backend/app/utils/duration.py` add `format_duration(secon (review + tweak) [feat:shrike-notify-20261121-add-the-duration-formatter-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the age and lifetime phrases - in `backend/app/utils/duration.py` add `age_text(create (review + tweak) [feat:shrike-notify-20261121-add-the-age-and-lifetime-phrases-in-back] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the duration helpers - create `docs/DURATIONS.md` (title `# Duration text`) with  (review + tweak) [feat:shrike-notify-20261121-document-the-duration-helpers-create-doc] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the shortcode table and lookup - create `backend/app/utils/tag_emoji.py` with `EMOJI_S (review + tweak) [feat:shrike-notify-20261121-add-the-shortcode-table-and-lookup-creat] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the tag splitter - in `backend/app/utils/tag_emoji.py` add `split_emoji_tags(tags: lis (review + tweak) [feat:shrike-notify-20261121-add-the-tag-splitter-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the title prefix helper - in `backend/app/utils/tag_emoji.py` add `title_with_emoji(ti (review + tweak) [feat:shrike-notify-20261121-add-the-title-prefix-helper-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the shortcodes - create `docs/TAG_EMOJI.md` (title `# Tag emoji shortcodes`) with (review + tweak) [feat:shrike-notify-20261121-document-the-shortcodes-create-docs-tag-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the publish request reference - create `docs/PUBLISH_REQUEST.md` (title `# Publish req (review + tweak) [feat:shrike-notify-20261121-add-the-publish-request-reference-create] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the response header reference - create `docs/RESPONSE_HEADERS.md` (title `# Response h (review + tweak) [feat:shrike-notify-20261122-add-the-response-header-reference-create] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the latest message helper - create `backend/app/utils/latest.py` with `latest_message( (review + tweak) [feat:shrike-notify-20261122-add-the-latest-message-helper-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the message summary helper - in `backend/app/utils/latest.py` add `message_summary(mes (review + tweak) [feat:shrike-notify-20261122-add-the-message-summary-helper-in-backen] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the age helper - in `backend/app/utils/latest.py` add `age_seconds(created_at: float,  (review + tweak) [feat:shrike-notify-20261122-add-the-age-helper-in-backend-app-utils-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the latest router - create `backend/app/routers/latest.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261122-add-the-latest-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Wire the latest router - in `backend/app/main.py` add `latest` to the existing `from app.r (review + tweak) [feat:shrike-notify-20261122-wire-the-latest-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the gap list helper - create `backend/app/utils/gaps.py` with `gap_seconds(messages: l (review + tweak) [feat:shrike-notify-20261122-add-the-gap-list-helper-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the gap statistics helper - in `backend/app/utils/gaps.py` add `gap_stats(gaps: list[f (review + tweak) [feat:shrike-notify-20261122-add-the-gap-statistics-helper-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the since last helper - in `backend/app/utils/gaps.py` add `since_last(messages: list[ (review + tweak) [feat:shrike-notify-20261122-add-the-since-last-helper-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the gaps router - create `backend/app/routers/gaps.py` with `router = APIRouter(tags=[ (review + tweak) [feat:shrike-notify-20261122-add-the-gaps-router-create-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Wire the gaps router - in `backend/app/main.py` add `gaps` to the existing `from app.route (review + tweak) [feat:shrike-notify-20261122-wire-the-gaps-router-in-backend-app-main] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the duplicate key helper - create `backend/app/utils/duplicates.py` with `duplicate_ke (review + tweak) [feat:shrike-notify-20261122-add-the-duplicate-key-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the duplicate grouping helper - in `backend/app/utils/duplicates.py` add `find_duplica (review + tweak) [feat:shrike-notify-20261122-add-the-duplicate-grouping-helper-in-bac] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the duplicates router - create `backend/app/routers/duplicates.py` with `router = APIR (review + tweak) [feat:shrike-notify-20261122-add-the-duplicates-router-create-backend] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Wire the duplicates router - in `backend/app/main.py` add `duplicates` to the existing `fr (review + tweak) [feat:shrike-notify-20261122-wire-the-duplicates-router-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the pair counting helper - create `backend/app/utils/tag_pairs.py` with `count_tag_pai (review + tweak) [feat:shrike-notify-20261122-add-the-pair-counting-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the ranked pair list - in `backend/app/utils/tag_pairs.py` add `top_tag_pairs(counts:  (review + tweak) [feat:shrike-notify-20261122-add-the-ranked-pair-list-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the tag pairs router - create `backend/app/routers/tag_pairs.py` with `router = APIRou (review + tweak) [feat:shrike-notify-20261122-add-the-tag-pairs-router-create-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the tag pairs router - in `backend/app/main.py` add `tag_pairs` to the existing `from (review + tweak) [feat:shrike-notify-20261123-wire-the-tag-pairs-router-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the field usage counter - create `backend/app/utils/field_usage.py` with `field_usage( (review + tweak) [feat:shrike-notify-20261123-add-the-field-usage-counter-create-backe] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the percentage helper - in `backend/app/utils/field_usage.py` add `usage_percent(count (review + tweak) [feat:shrike-notify-20261123-add-the-percentage-helper-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the fields router - create `backend/app/routers/fields.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261123-add-the-fields-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the fields router - in `backend/app/main.py` add `fields` to the existing `from app.r (review + tweak) [feat:shrike-notify-20261123-wire-the-fields-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the hour counting helper - create `backend/app/utils/hours.py` with `hour_counts(messa (review + tweak) [feat:shrike-notify-20261123-add-the-hour-counting-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the busiest hour helper - in `backend/app/utils/hours.py` add `busiest_hour(counts: li (review + tweak) [feat:shrike-notify-20261123-add-the-busiest-hour-helper-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the hours router - create `backend/app/routers/hours.py` with `router = APIRouter(tags (review + tweak) [feat:shrike-notify-20261123-add-the-hours-router-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the hours router - in `backend/app/main.py` add `hours` to the existing `from app.rou (review + tweak) [feat:shrike-notify-20261123-wire-the-hours-router-in-backend-app-mai] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the day counting helper - create `backend/app/utils/daily.py` with `day_key(created_at (review + tweak) [feat:shrike-notify-20261123-add-the-day-counting-helper-create-backe] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the recent days helper - in `backend/app/utils/daily.py` add `recent_days(counts: dict (review + tweak) [feat:shrike-notify-20261123-add-the-recent-days-helper-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the daily router - create `backend/app/routers/daily.py` with `router = APIRouter(tags (review + tweak) [feat:shrike-notify-20261123-add-the-daily-router-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the daily router - in `backend/app/main.py` add `daily` to the existing `from app.rou (review + tweak) [feat:shrike-notify-20261123-wire-the-daily-router-in-backend-app-mai] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the weekday counting helper - create `backend/app/utils/weekdays.py` with `weekday_cou (review + tweak) [feat:shrike-notify-20261123-add-the-weekday-counting-helper-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the weekday naming helper - in `backend/app/utils/weekdays.py` add `WEEKDAY_NAMES = (' (review + tweak) [feat:shrike-notify-20261123-add-the-weekday-naming-helper-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the weekdays router - create `backend/app/routers/weekdays.py` with `router = APIRoute (review + tweak) [feat:shrike-notify-20261123-add-the-weekdays-router-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the weekdays router - in `backend/app/main.py` add `weekdays` to the existing `from a (review + tweak) [feat:shrike-notify-20261123-wire-the-weekdays-router-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the word splitting helper - create `backend/app/utils/words.py` with `STOP_WORDS = fro (review + tweak) [feat:shrike-notify-20261123-add-the-word-splitting-helper-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the top words helper - in `backend/app/utils/words.py` add `top_words(messages: list[M (review + tweak) [feat:shrike-notify-20261123-add-the-top-words-helper-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the words router - create `backend/app/routers/words.py` with `router = APIRouter(tags (review + tweak) [feat:shrike-notify-20261123-add-the-words-router-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the words router - in `backend/app/main.py` add `words` to the existing `from app.rou (review + tweak) [feat:shrike-notify-20261123-wire-the-words-router-in-backend-app-mai] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the URL extraction helper - create `backend/app/utils/links.py` with `extract_urls(tex (review + tweak) [feat:shrike-notify-20261123-add-the-url-extraction-helper-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the link host helper - in `backend/app/utils/links.py` add `link_hosts(messages: list[ (review + tweak) [feat:shrike-notify-20261124-add-the-link-host-helper-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the links router - create `backend/app/routers/links.py` with `router = APIRouter(tags (review + tweak) [feat:shrike-notify-20261124-add-the-links-router-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Wire the links router - in `backend/app/main.py` add `links` to the existing `from app.rou (review + tweak) [feat:shrike-notify-20261124-wire-the-links-router-in-backend-app-mai] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the burst finder - create `backend/app/utils/bursts.py` with `find_bursts(messages: li (review + tweak) [feat:shrike-notify-20261125-add-the-burst-finder-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the burst summary helper - in `backend/app/utils/bursts.py` add `burst_summary(bursts: (review + tweak) [feat:shrike-notify-20261125-add-the-burst-summary-helper-in-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the bursts router - create `backend/app/routers/bursts.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261125-add-the-bursts-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Wire the bursts router - in `backend/app/main.py` add `bursts` to the existing `from app.r (review + tweak) [feat:shrike-notify-20261125-wire-the-bursts-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the urgent message helper - create `backend/app/utils/urgent.py` with `urgent_messages (review + tweak) [feat:shrike-notify-20261125-add-the-urgent-message-helper-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the urgent share helper - in `backend/app/utils/urgent.py` add `urgent_share(urgent: i (review + tweak) [feat:shrike-notify-20261125-add-the-urgent-share-helper-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the urgent router - create `backend/app/routers/urgent.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261125-add-the-urgent-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Wire the urgent router - in `backend/app/main.py` add `urgent` to the existing `from app.r (review + tweak) [feat:shrike-notify-20261125-wire-the-urgent-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the title counting helper - create `backend/app/utils/titles.py` with `title_counts(me (review + tweak) [feat:shrike-notify-20261125-add-the-title-counting-helper-create-bac] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the top titles helper - in `backend/app/utils/titles.py` add `top_titles(counts: dict[ (review + tweak) [feat:shrike-notify-20261125-add-the-top-titles-helper-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Add the titles router - create `backend/app/routers/titles.py` with `router = APIRouter(ta (review + tweak) [feat:shrike-notify-20261125-add-the-titles-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Wire the titles router - in `backend/app/main.py` add `titles` to the existing `from app.r (review + tweak) [feat:shrike-notify-20261125-wire-the-titles-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-26]: Add the last seen helper - create `backend/app/utils/tag_recency.py` with `last_seen_by_ta (review + tweak) [feat:shrike-notify-20261126-add-the-last-seen-helper-create-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-26]: Add the recent tags helper - in `backend/app/utils/tag_recency.py` add `recent_tags(last_s (review + tweak) [feat:shrike-notify-20261126-add-the-recent-tags-helper-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-26]: Add the tag recency router - create `backend/app/routers/tag_recency.py` with `router = AP (review + tweak) [feat:shrike-notify-20261126-add-the-tag-recency-router-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-26]: Wire the tag recency router - in `backend/app/main.py` add `tag_recency` to the existing ` (review + tweak) [feat:shrike-notify-20261126-wire-the-tag-recency-router-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Add the priority run helper - create `backend/app/utils/streaks.py` with `priority_runs(me (review + tweak) [feat:shrike-notify-20261127-add-the-priority-run-helper-create-backe] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Add the longest run helper - in `backend/app/utils/streaks.py` add `longest_run(runs: list (review + tweak) [feat:shrike-notify-20261127-add-the-longest-run-helper-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Add the streaks router - create `backend/app/routers/streaks.py` with `router = APIRouter( (review + tweak) [feat:shrike-notify-20261127-add-the-streaks-router-create-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Wire the streaks router - in `backend/app/main.py` add `streaks` to the existing `from app (review + tweak) [feat:shrike-notify-20261127-wire-the-streaks-router-in-backend-app-m] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Add the highest priority helper - create `backend/app/utils/tag_priority.py` with `highest (review + tweak) [feat:shrike-notify-20261127-add-the-highest-priority-helper-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Add the ranked rows helper - in `backend/app/utils/tag_priority.py` add `rank_rows(highest (review + tweak) [feat:shrike-notify-20261127-add-the-ranked-rows-helper-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Add the tag priority router - create `backend/app/routers/tag_priority.py` with `router =  (review + tweak) [feat:shrike-notify-20261127-add-the-tag-priority-router-create-backe] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Wire the tag priority router - in `backend/app/main.py` add `tag_priority` to the existing (review + tweak) [feat:shrike-notify-20261128-wire-the-tag-priority-router-in-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Let an operator purge one topic's retained history over HTTP — `Broker.clear(topic)` in `b (review + tweak) [feat:shrike-notify-20261128-let-an-operator-purge-one-topic-s-retain] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Filter live subscriptions by priority, tag, severity and text — `GET /{topic}/sse` and `/{ (review + tweak) [feat:shrike-notify-20261128-filter-live-subscriptions-by-priority-ta] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Report quiet-hours status through the API — `quiet_hours_status(config, now)` in `backend/ (review + tweak) [feat:shrike-notify-20261128-report-quiet-hours-status-through-the-ap] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Make publishing idempotent with an `Idempotency-Key` header — `POST /{topic}` in `backend/ (review + tweak) [feat:shrike-notify-20261129-make-publishing-idempotent-with-an-idemp] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Suggest a valid topic name when a request uses an invalid one — `suggest_topic_name(name:  (review + tweak) [feat:shrike-notify-20261129-suggest-a-valid-topic-name-when-a-reques] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Show every active publish rate-limit bucket through `GET /limits` — `GET /{topic}/limits`  (review + tweak) [feat:shrike-notify-20261129-show-every-active-publish-rate-limit-buc] ---
- [ ] [T3] backend/app/routers/rate_status.py — Add `GET /limits` route with wildcard dependency, query params, and response from `build_limits_overview`. VERIFY: `cd backend && python3 -m pytest tests/test_limits_overview_route.py -q` (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-show-every-active-publish-rate-limit-buc]
- [ ] [T1] backend/tests/test_limits_overview.py — Create test file verifying key splitting variants, used calculation/sorting, scope/prefix filters, and count cap behavior. VERIFY: `cd backend && python3 -m pytest tests/test_limits_overview.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-show-every-active-publish-rate-limit-buc]
- [ ] [T1] backend/tests/test_limits_overview_route.py — Create test file verifying route wiring, bucket ordering, prefix filtering, limit capping, and empty state. VERIFY: `cd backend && python3 -m pytest tests/test_limits_overview_route.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-show-every-active-publish-rate-limit-buc]
- [ ] [T1] backend/tests/test_limits_overview_auth.py — Create test file verifying 401 for scoped tokens, 200 for wildcard tokens, and OpenAPI path registration. VERIFY: `cd backend && python3 -m pytest tests/test_limits_overview_auth.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-show-every-active-publish-rate-limit-buc]

# --- 27B-decomposed from roadmap [2026-11-29]: Add a per-topic subscriber report at `GET /topics/subscribers` — `Broker.subscriber_count( (review + tweak) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get] ---
- [ ] [T1] backend/app/services/subscriber_report.py — Add `build_subscriber_report(counts: dict[str, int], prefix: str | None = None, limit: int = 100, include_idle: bool = False) -> dict` that filters by prefix, drops zero-count topics unless `include_idle`, sorts by subscribers desc then topic asc, applies limit, and returns `{"total": sum(matching), "count": len(listed), "topics": [{"topic": t, "subscribers": n}]}`. VERIFY: `cd backend && python3 -c "from app.services.subscriber_report import build_subscriber_report; r=build_subscriber_report({'beta':1,'alpha':2,'idle':0}); assert r=={'total':3,'count':2,'topics':[{'topic':'alpha','subscribers':2},{'topic':'beta','subscribers':1}]}"`. (cat:python; multifile:no) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get]
- [ ] [T2] backend/app/routers/subscriber_report.py — Add `router = APIRouter(tags=["topics"])` with `@router.get("/subscribers")` accepting `prefix`, `limit: int = Query(100, ge=1, le=500)`, `include_idle: bool = False`, and `_wildcard: None = Depends(require_wildcard_token)`, building counts from `broker.topics()` and returning `build_subscriber_report` output. VERIFY: `cd backend && python3 -c "from app.routers.subscriber_report import router; assert len(router.routes) == 1"`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get]
- [ ] [T3] backend/app/routers/topic_admin.py — Append `from app.routers import subscriber_report` and `router.include_router(subscriber_report.router)` at the end of the file. VERIFY: `cd backend && python3 -c "from app.main import app; assert '/topics/subscribers' in app.openapi()['paths']"`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get]
- [ ] [T1] backend/tests/test_subscriber_report.py — Add tests for `build_subscriber_report` covering default behavior, `include_idle=True`, `prefix="al"`, `limit=1`, and empty dict `{}`. VERIFY: `cd backend && python3 -m pytest tests/test_subscriber_report.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get]
- [ ] [T2] backend/tests/test_subscriber_report_route.py — Add tests using a local `FastAPI` instance with the subscriber report router, mocking `broker` to verify subscriber counts, idle topic handling, prefix filtering, and limit behavior. VERIFY: `cd backend && python3 -m pytest tests/test_subscriber_report_route.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get]
- [ ] [T3] backend/tests/test_subscriber_report_wired.py — Add tests using `TestClient(app)` to verify `GET /topics/subscribers` returns 200 with correct subscriber data for a real topic and that the path exists in OpenAPI schema. VERIFY: `cd backend && python3 -m pytest tests/test_subscriber_report_wired.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get]
- [ ] [T4] backend/tests/test_subscriber_report_auth.py — Add tests verifying that a topic-scoped token returns 401 and a wildcard token returns 200 for `GET /topics/subscribers` when auth is required. VERIFY: `cd backend && python3 -m pytest tests/test_subscriber_report_auth.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-per-topic-subscriber-report-at-get]

# --- 27B-decomposed from roadmap [2026-11-29]: Search messages across every topic with `GET /search` — `GET /{topic}/messages?q=` in `bac (review + tweak) [feat:shrike-notify-20261129-search-messages-across-every-topic-with-] ---
- [ ] [T1] backend/app/services/search_hits.py — Add `build_search_hits` function that validates `q`, filters messages per topic using `filter_messages`, constructs hit dicts with required fields, sorts by `created_at` desc then topic then id, and caps at `limit`. VERIFY: `cd backend && python3 -c "from app.services.search_hits import build_search_hits; print('ok')"` (cat:python; multifile:no) [feat:shrike-notify-20261129-search-messages-across-every-topic-with-]
- [ ] [T3] backend/app/routers/search.py — Add `APIRouter` with `GET /search` endpoint that accepts `q`, `prefix`, `severity`, `limit` and wildcard dependency, queries broker topics, calls `build_search_hits`, and returns structured response with 422 mapping for blank query. VERIFY: `cd backend && python3 -c "from app.routers.search import router; print('ok')"` (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-search-messages-across-every-topic-with-]
- [ ] [T5] backend/app/routers/tags.py — Append `from app.routers import search` and `router.include_router(search.router)` as the last lines to mount the search router. VERIFY: `cd backend && python3 -c "from app.main import app; assert '/search' in app.openapi()['paths']; print('ok')"` (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-search-messages-across-every-topic-with-]
- [ ] [T2] backend/tests/test_search_hits.py — Add unit tests for `build_search_hits` covering topic sorting, limit capping, severity filtering, empty results, and ValueError on blank query. VERIFY: `cd backend && python3 -m pytest tests/test_search_hits.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-search-messages-across-every-topic-with-]
- [ ] [T4] backend/tests/test_search_route.py — Add integration tests for `/search` endpoint verifying newest-first ordering, topic field presence, prefix filtering, and 422 responses for invalid/missing query. VERIFY: `cd backend && python3 -m pytest tests/test_search_route.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-search-messages-across-every-topic-with-]

# --- 27B-decomposed from roadmap [2026-11-29]: Let operators see and release quiet-hours held messages — `Broker._route` in `backend/app/ (review + tweak) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour] ---
- [ ] [T1] backend/app/services/broker.py — Add `held_messages`, `held_overflow`, and `release_held` methods immediately after `flush_due_held`. VERIFY: `cd backend && python3 -m pytest tests/test_broker_release_held.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour]
- [ ] [T1] backend/app/routers/held.py — Create router with `GET /{topic}/held` and `POST /{topic}/held/release` endpoints using `require_topic_and_auth`. VERIFY: `cd backend && python3 -m pytest tests/test_held_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour]
- [ ] [T2] backend/tests/test_broker_release_held.py — Create test file verifying held message listing, overflow counting, and release fan-out behavior. VERIFY: `cd backend && python3 -m pytest tests/test_broker_release_held.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour]
- [ ] [T2] backend/tests/test_held_router.py — Create test file verifying held message list response structure and release action response. VERIFY: `cd backend && python3 -m pytest tests/test_held_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour]
- [ ] [T2] backend/tests/test_held_wired.py — Create test file verifying end-to-end held message flow via TestClient with quiet hours enabled. VERIFY: `cd backend && python3 -m pytest tests/test_held_wired.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour]
- [ ] [T3] backend/app/routers/subscribe.py — Import `held` router and include it in the main router. VERIFY: `cd backend && python3 -m pytest tests/test_held_wired.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour]
- [ ] [T2] backend/tests/test_held_auth.py — Create test file verifying 401 responses for unauthorized access to held endpoints. VERIFY: `cd backend && python3 -m pytest tests/test_held_auth.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-let-operators-see-and-release-quiet-hour]

# --- 27B-decomposed from roadmap [2026-11-29]: Add a publish dry-run at `POST /{topic}/dry-run` — a publisher cannot learn whether a payl (review + tweak) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-] ---
- [ ] [T1] backend/app/services/publish_preview.py — Add `preview_publish(message: Message, broker: Broker) -> dict` computing `gated`, `held_for_quiet_hours`, and `would_deliver` based on broker state and quiet hours logic. VERIFY: `cd backend && python3 -m pytest tests/test_publish_preview.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-]
- [ ] [T2] backend/app/routers/dry_run.py — Add `router = APIRouter(tags=["publish"])` and `POST /{topic}/dry-run` endpoint that constructs a message, validates tags/template, and returns preview dict with rate limit info without publishing. VERIFY: `cd backend && python3 -m pytest tests/test_dry_run_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-]
- [ ] [T1] backend/tests/test_publish_preview.py — Add unit tests verifying `preview_publish` returns correct `gated`, `held_for_quiet_hours`, and `subscribers` counts for various broker configurations. VERIFY: `cd backend && python3 -m pytest tests/test_publish_preview.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-]
- [ ] [T3] backend/app/routers/rate_status.py — Append `from app.routers import dry_run` and `router.include_router(dry_run.router)` to mount the dry-run routes. VERIFY: `cd backend && python3 -m pytest tests/test_dry_run_wired.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-]
- [ ] [T2] backend/tests/test_dry_run_router.py — Add tests for the dry-run endpoint verifying successful preview, 422 errors for invalid tags/variables, and that no messages are persisted or rate limits consumed. VERIFY: `cd backend && python3 -m pytest tests/test_dry_run_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-]
- [ ] [T3] backend/tests/test_dry_run_wired.py — Add integration test verifying the dry-run route is accessible via the main app, returns 200, does not persist messages, and does not increment publish metrics. VERIFY: `cd backend && python3 -m pytest tests/test_dry_run_wired.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-]
- [ ] [T4] backend/tests/test_dry_run_auth.py — Add tests verifying that dry-run requests with invalid topic scope return 401 and valid scope returns 200. VERIFY: `cd backend && python3 -m pytest tests/test_dry_run_auth.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-publish-dry-run-at-post-topic-dry-]

# --- 27B-decomposed from roadmap [2026-11-29]: Rank tags across all topics with `GET /topics/tag-counts` — `GET /{topic}/tags` in `backen (review + tweak) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top] ---
- [ ] [T1] backend/app/utils/tag_spread.py — Add `tag_spread(histories: dict[str, list]) -> dict[str, dict]` that aggregates tag counts and distinct topic counts, skipping non-list tags and non-string entries. VERIFY: `cd backend && python3 -m pytest tests/test_tag_spread.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top]
- [ ] [T1] backend/app/utils/tag_spread.py — Add `rank_tag_spread(spread: dict[str, dict], prefix: str | None = None, limit: int | None = None) -> list[dict]` that returns sorted tag stats with optional case-insensitive prefix filtering and limit. VERIFY: `cd backend && python3 -m pytest tests/test_tag_spread_rank.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top]
- [ ] [T1] backend/tests/test_tag_spread.py — Add unit tests for `tag_spread` covering the standard aggregation case, empty histories, and skipping of non-list/non-string tags. VERIFY: `cd backend && python3 -m pytest tests/test_tag_spread.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top]
- [ ] [T1] backend/tests/test_tag_spread_rank.py — Add unit tests for `rank_tag_spread` covering tie-breaking by tag name, prefix filtering, and limit behavior including zero limit. VERIFY: `cd backend && python3 -m pytest tests/test_tag_spread_rank.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top]
- [ ] [T3] backend/app/routers/tags.py — Add `GET /topics/tag-counts` route gated by wildcard token that aggregates tag spread across all topics and returns ranked results with `prefix` and `limit` query parameters. VERIFY: `cd backend && python3 -m pytest tests/test_tag_counts_route.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top]
- [ ] [T1] backend/tests/test_tag_counts_route.py — Add integration test for the `/topics/tag-counts` route using a local app with mocked broker to verify correct aggregation and prefix filtering. VERIFY: `cd backend && python3 -m pytest tests/test_tag_counts_route.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top]
- [ ] [T4] backend/tests/test_tag_counts_wired.py — Add end-to-end test using `TestClient(app)` from `app.main` to verify tag counting across multiple topics and 401 response for topic-scoped tokens when auth is required. VERIFY: `cd backend && python3 -m pytest tests/test_tag_counts_wired.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-rank-tags-across-all-topics-with-get-top]

# --- 27B-decomposed from roadmap [2026-11-29]: Show per-token usage through `GET /tokens/usage` — `record_token_usage` in `backend/app/se (review + tweak) [feat:shrike-notify-20261129-show-per-token-usage-through-get-tokens-] ---
- [ ] [T1] backend/app/utils/token_mask.py — Add `mask_token(token: str) -> str` that splits via `rsplit(".", 3)` and returns `f"{scope}...{sig[-4:]}"` for valid 4-part tokens with sig >= 8 chars, else `"invalid"`. VERIFY: `cd backend && python3 -c "from app.utils.token_mask import mask_token; assert mask_token('alerts.1700000000.3600.abcdef0123456789') == 'alerts...6789' and mask_token('ci.prod.1700000000.0.deadbeefcafe') == 'ci.prod...cafe' and mask_token('garbage') == 'invalid' and mask_token('a.1.2.abc') == 'invalid'"`. (cat:python; multifile:no) [feat:shrike-notify-20261129-show-per-token-usage-through-get-tokens-]
- [ ] [T2] backend/tests/test_token_mask.py — Add tests verifying `mask_token` outputs for valid scopes, dotted scopes, invalid formats, and ensuring full signatures are never present in results. VERIFY: `cd backend && python3 -m pytest tests/test_token_mask.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-show-per-token-usage-through-get-tokens-]
- [ ] [T3] backend/app/services/token_usage.py — Add `build_token_usage(entries: list[dict], count_for, scope: str | None = None, limit: int = 100) -> dict` that filters by scope, sorts by usage_count desc/issued_at/hint, caps at limit, and returns masked token hints with usage counts. VERIFY: `cd backend && python3 -c "from app.services.token_usage import build_token_usage; r = build_token_usage([{'token':'t1','scope':'a','issued_at':1,'expires_at':2,'last_used_at':3}], lambda t: 5); assert r['count'] == 1 and r['tokens'][0]['usage_count'] == 5 and 'token' not in r['tokens'][0]"`. (cat:python; multifile:no) [feat:shrike-notify-20261129-show-per-token-usage-through-get-tokens-]
- [ ] [T5] backend/app/routers/tokens.py — Add `GET /tokens/usage` endpoint with wildcard auth, rate limiting, and query params for scope/limit, returning `build_token_usage` results from active tokens. VERIFY: `cd backend && python3 -c "from app.routers.tokens import router; paths = [r.path for r in router.routes]; assert '/tokens/usage' in paths"`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-show-per-token-usage-through-get-tokens-]
- [ ] [T4] backend/tests/test_token_usage.py — Add tests for `build_token_usage` covering ordering, scope filtering, limit capping with accurate total count, and absence of raw token keys. VERIFY: `cd backend && python3 -m pytest tests/test_token_usage.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-show-per-token-usage-through-get-tokens-]

# --- 27B-decomposed from roadmap [2026-11-29]: Report message rate over trailing windows with `GET /{topic}/rate` — the history routes li (review + tweak) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window] ---
- [ ] [T1] backend/app/utils/rate_windows.py — Add `WINDOWS` constant and `window_counts` function to calculate message counts for trailing time windows VERIFY: `cd backend && python3 -m pytest tests/test_rate_windows_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]
- [ ] [T1] backend/app/utils/rate_windows.py — Add `per_minute` and `rate_rows` functions to format window counts into API response rows VERIFY: `cd backend && python3 -m pytest tests/test_rate_windows_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]
- [ ] [T1] backend/app/routers/rate_windows.py — Create new router with `GET /{topic}/rate` endpoint that fetches history and returns window stats VERIFY: `cd backend && python3 -m pytest tests/test_rate_windows_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]
- [ ] [T3] backend/app/main.py — Import `rate_windows` router and include it in the FastAPI app instance VERIFY: `cd backend && python3 -m pytest tests/test_main_rate_windows.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]
- [ ] [T2] backend/tests/test_rate_windows_utils.py — Create test file validating `window_counts` logic including empty lists, boundary conditions, and future dates VERIFY: `cd backend && python3 -m pytest tests/test_rate_windows_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]
- [ ] [T2] backend/tests/test_rate_windows_utils.py — Extend tests to cover `per_minute` calculation and `rate_rows` structure for non-zero and zero counts VERIFY: `cd backend && python3 -m pytest tests/test_rate_windows_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]
- [ ] [T2] backend/tests/test_rate_windows_router.py — Create router test mocking broker history to verify response structure and window values VERIFY: `cd backend && python3 -m pytest tests/test_rate_windows_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]
- [ ] [T2] backend/tests/test_main_rate_windows.py — Create integration test verifying `/never-used-topic/rate` returns 200 with zero counts via TestClient VERIFY: `cd backend && python3 -m pytest tests/test_main_rate_windows.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-report-message-rate-over-trailing-window]

# --- 27B-decomposed from roadmap [2026-11-29]: Compare the last hour with the previous hour through `GET /{topic}/trend` — operators can  (review + tweak) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-] ---
- [ ] [T1] backend/app/utils/trend.py — Add `period_counts(messages: list[Message], now: float, period: float = 3600.0) -> tuple[int, int]` that counts messages in `(now - period, now]` and `(now - 2*period, now - period]`. VERIFY: `cd backend && python3 -m pytest tests/test_trend_utils.py::test_period_counts_empty -q` (cat:python; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]
- [ ] [T1] backend/app/utils/trend.py — Add `classify_trend(current: int, previous: int) -> str` returning "new", "quiet", "rising", "falling", or "steady" based on the specified thresholds, and `change_percent(current: int, previous: int) -> float | None` returning `None` if previous is 0 else rounded percentage change. VERIFY: `cd backend && python3 -m pytest tests/test_trend_utils.py::test_classify_trend_labels -q` (cat:python; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]
- [ ] [T1] backend/app/routers/trend.py — Add `GET /{topic}/trend` endpoint with `Depends(require_topic_and_auth)`, parsing `period` param via `parse_duration` (returning 422 for ValueError or <60s), and returning JSON with topic, period_seconds, current, previous, change_percent, and trend. VERIFY: `cd backend && python3 -m pytest tests/test_trend_router.py::test_trend_endpoint_structure -q` (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]
- [ ] [T1] backend/tests/test_trend_utils.py — Add `test_period_counts_empty` asserting `(0, 0)` for empty list, and `test_period_counts_placement` asserting correct buckets for messages at 10s and 3700s old, and `test_period_counts_exclusion` asserting a 2-hour-old message is in neither bucket. VERIFY: `cd backend && python3 -m pytest tests/test_trend_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]
- [ ] [T1] backend/tests/test_trend_utils.py — Add `test_classify_trend_labels` covering one case for each of "new", "quiet", "rising", "falling", and "steady", and `test_change_percent_values` verifying `None` for zero previous and correct rounded floats for non-zero. VERIFY: `cd backend && python3 -m pytest tests/test_trend_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]
- [ ] [T3] backend/app/main.py — Import `trend` router and add `app.include_router(trend.router)` to the FastAPI app instance. VERIFY: `cd backend && python3 -c "from backend.app.main import app; assert any(r.path == '/{topic}/trend' for r in app.routes)"` (cat:python; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]
- [ ] [T1] backend/tests/test_trend_router.py — Add `test_trend_endpoint_structure` verifying 200 response keys, and `test_trend_invalid_period` verifying 422 for `?period=bogus`, plus one test case per trend label using patched `broker.history`. VERIFY: `cd backend && python3 -m pytest tests/test_trend_router.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]
- [ ] [T1] backend/tests/test_main_trend.py — Add `test_main_trend_wiring` using `TestClient(app)` to GET `/never-used-topic/trend` and assert status 200 and response JSON contains `"trend": "quiet"`. VERIFY: `cd backend && python3 -m pytest tests/test_main_trend.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-compare-the-last-hour-with-the-previous-]

# --- 27B-decomposed from roadmap [2026-11-29]: Add a dead-man heartbeat check at `GET /{topic}/heartbeat` — a cron job or monitor that pu (review + tweak) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to] ---
- [ ] [T1] backend/app/utils/heartbeat.py — Add `heartbeat_status(last_created_at: float | None, now: float, max_age: float) -> str` returning "never" for None, "ok" if `now - last_created_at <= max_age` (including future timestamps), else "stale". VERIFY: `cd backend && python3 -m pytest tests/test_heartbeat_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]
- [ ] [T1] backend/app/utils/heartbeat.py — Add `overdue_seconds(last_created_at: float | None, now: float, max_age: float) -> float` returning 0.0 for None or non-stale, else `round(now - last_created_at - max_age, 3)`. VERIFY: `cd backend && python3 -m pytest tests/test_heartbeat_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]
- [ ] [T2] backend/app/routers/heartbeat.py — Add `GET /{topic}/heartbeat` endpoint using `Depends(require_topic_and_auth)`, parsing `max_age` via `parse_duration` (422 on error), fetching max `created_at` from `broker.history`, and returning status payload. VERIFY: `cd backend && python3 -m pytest tests/test_heartbeat_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]
- [ ] [T3] backend/app/main.py — Import and include the `heartbeat` router in the FastAPI app instance. VERIFY: `cd backend && python3 -m pytest tests/test_main_heartbeat.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]
- [ ] [T1] backend/tests/test_heartbeat_utils.py — Add tests for `heartbeat_status` covering None, fresh, exactly at limit, one second over, and future timestamp. VERIFY: `cd backend && python3 -m pytest tests/test_heartbeat_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]
- [ ] [T1] backend/tests/test_heartbeat_utils.py — Add tests for `overdue_seconds` covering None, ok status, and stale status with precise rounding. VERIFY: `cd backend && python3 -m pytest tests/test_heartbeat_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]
- [ ] [T2] backend/tests/test_heartbeat_router.py — Add tests for heartbeat router covering ok, stale, never, and invalid `max_age` using patched `broker.history`. VERIFY: `cd backend && python3 -m pytest tests/test_heartbeat_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]
- [ ] [T3] backend/tests/test_main_heartbeat.py — Add integration test requesting `/never-used-topic/heartbeat` via `TestClient(app)` expecting status "never". VERIFY: `cd backend && python3 -m pytest tests/test_main_heartbeat.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-add-a-dead-man-heartbeat-check-at-get-to]

# --- 27B-decomposed from roadmap [2026-11-29]: Classify what messages contain with `GET /{topic}/body-kinds` — a topic mixes JSON payload (review + tweak) [feat:shrike-notify-20261129-classify-what-messages-contain-with-get-] ---
- [ ] [T1] backend/app/utils/body_kinds.py — Add `BODY_KINDS` tuple and `body_kind(body: str) -> str` function implementing the classification logic for empty, json, url, number, multiline, and text. VERIFY: `cd backend && python3 -m pytest tests/test_body_kinds_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-classify-what-messages-contain-with-get-]
- [ ] [T2] backend/tests/test_body_kinds_utils.py — Add test cases for each body kind including edge cases like `"nan"` as text, `"[1,2]"` as json, and `"12"` as number. VERIFY: `cd backend && python3 -m pytest tests/test_body_kinds_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-classify-what-messages-contain-with-get-]
- [ ] [T3] backend/app/utils/body_kinds.py — Add `kind_counts(messages: list[Message]) -> dict[str, int]` and `dominant_kind(counts: dict[str, int]) -> str | None` functions to the existing module. VERIFY: `cd backend && python3 -m pytest tests/test_body_kinds_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-classify-what-messages-contain-with-get-]
- [ ] [T4] backend/tests/test_body_kinds_utils.py — Extend tests to cover `kind_counts` returning all keys with zeros and `dominant_kind` handling ties and empty counts. VERIFY: `cd backend && python3 -m pytest tests/test_body_kinds_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-classify-what-messages-contain-with-get-]
- [ ] [T5] backend/app/routers/body_kinds.py — Create new router file with `GET /{topic}/body-kinds` endpoint using `require_topic_and_auth` and `broker.history` to return topic, total, counts, and dominant kind. VERIFY: `cd backend && python3 -m pytest tests/test_body_kinds_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-classify-what-messages-contain-with-get-]

# --- 27B-decomposed from roadmap [2026-11-29]: Step through history with `GET /{topic}/messages/{message_id}/neighbors` — a client holdin (review + tweak) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess] ---
- [ ] [T1] backend/app/utils/neighbors.py — Add `find_neighbors` function to locate message index and neighbors in sorted list VERIFY: `cd backend && python3 -m pytest tests/test_neighbors_utils.py -q` (cat:python; multifile:no) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]
- [ ] [T1] backend/app/utils/neighbors.py — Add `neighbor_payload` function to convert found dict to API payload with boolean flags VERIFY: `cd backend && python3 -m pytest tests/test_neighbors_utils.py -q` (cat:python; multifile:no) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]
- [ ] [T1] backend/app/routers/neighbors.py — Add `GET /{topic}/messages/{message_id}/neighbors` endpoint with auth dependency and 404 handling VERIFY: `cd backend && python3 -m pytest tests/test_neighbors_router.py -q` (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]
- [ ] [T3] backend/app/main.py — Wire `neighbors` router into the FastAPI application instance VERIFY: `cd backend && python3 -m pytest tests/test_main_neighbors.py -q` (cat:refactor; multifile:yes) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]
- [ ] [T2] backend/tests/test_neighbors_utils.py — Add unit tests for first, middle, last, single, unknown, and equal-timestamp cases VERIFY: `cd backend && python3 -m pytest tests/test_neighbors_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]
- [ ] [T2] backend/tests/test_neighbors_utils.py — Extend tests to verify `neighbor_payload` output structure and boolean flags VERIFY: `cd backend && python3 -m pytest tests/test_neighbors_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]
- [ ] [T2] backend/tests/test_neighbors_router.py — Add router tests using local app and patched broker history for success and 404 cases VERIFY: `cd backend && python3 -m pytest tests/test_neighbors_router.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]
- [ ] [T2] backend/tests/test_main_neighbors.py — Add integration test for 404 response on unknown message ID via TestClient VERIFY: `cd backend && python3 -m pytest tests/test_main_neighbors.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-step-through-history-with-get-topic-mess]

# --- 27B-decomposed from roadmap [2026-11-29]: Download history as CSV with `GET /{topic}/messages.csv` — the NDJSON export suits scripts (review + tweak) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m] ---
- [ ] [T1] backend/app/utils/csv_rows.py — Add `CSV_COLUMNS` tuple and `safe_cell(value: object) -> str` function that returns empty string for None, prepends single quote to strings starting with `=`, `+`, `-`, `@`, tab, or carriage return, and returns `str(value)` otherwise. VERIFY: `cd backend && python3 -c "from app.utils.csv_rows import safe_cell; assert safe_cell(None) == ''; assert safe_cell('=cmd') == \"'=cmd\"; assert safe_cell('text') == 'text'"`. (cat:python; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]
- [ ] [T1] backend/app/utils/csv_rows.py — Add `render_csv(messages: list[Message]) -> str` function using `csv.writer` over `io.StringIO` with `lineterminator="\n"`, writing header row from `CSV_COLUMNS` and one row per message with tags joined by space. VERIFY: `cd backend && python3 -c "from app.utils.csv_rows import render_csv; print(render_csv([]))"`. (cat:python; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]
- [ ] [T2] backend/tests/test_csv_rows_utils.py — Add tests for `safe_cell` covering None, plain text, empty string, and each dangerous leading character (`=`, `+`, `-`, `@`, tab, carriage return). VERIFY: `cd backend && python3 -m pytest tests/test_csv_rows_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]
- [ ] [T1] backend/app/routers/csv_export.py — Add `GET /{topic}/messages.csv` endpoint with `Depends(require_topic_and_auth)`, query param `limit` (default 100, ge=1, le=1000), returning `Response` with `render_csv(history[-limit:])`, media type `text/csv`, and `Content-Disposition` header. VERIFY: `cd backend && python3 -c "from app.routers.csv_export import router; print(router.routes[0].path)"`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]
- [ ] [T2] backend/tests/test_csv_rows_utils.py — Extend tests to verify `render_csv` handles empty list (header only), body with comma/quote/newline (parsed back correctly), and tags joining. VERIFY: `cd backend && python3 -m pytest tests/test_csv_rows_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]
- [ ] [T3] backend/app/main.py — Include `csv_export.router` in the FastAPI app initialization to wire the new CSV export endpoint. VERIFY: `cd backend && python3 -c "from app.main import app; assert any('/{topic}/messages.csv' in r.path for r in app.routes)"`. (cat:python; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]
- [ ] [T2] backend/tests/test_csv_export_router.py — Add tests for CSV export router verifying content type, filename header, header row presence, and limit enforcement using patched broker history. VERIFY: `cd backend && python3 -m pytest tests/test_csv_export_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]
- [ ] [T2] backend/tests/test_main_csv_export.py — Add test requesting CSV export for an unused topic expecting only the header line in response. VERIFY: `cd backend && python3 -m pytest tests/test_main_csv_export.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-download-history-as-csv-with-get-topic-m]

# --- 27B-decomposed from roadmap [2026-11-29]: Offer a subscribable Atom feed at `GET /{topic}/feed.atom` — feed readers and chat bridges (review + tweak) [feat:shrike-notify-20261129-offer-a-subscribable-atom-feed-at-get-to] ---
- [ ] [T1] backend/app/utils/atom_feed.py — Add `xml_escape(text: str) -> str` escaping `&`, `<`, `>`, quotes and removing XML 1.0 illegal control characters (below 0x20 except tab, newline, CR). VERIFY: `cd backend && python3 -m pytest tests/test_atom_feed_utils.py -q` (cat:python; multifile:no) [feat:shrike-notify-20261129-offer-a-subscribable-atom-feed-at-get-to]
- [ ] [T2] backend/tests/test_atom_feed_utils.py — Add tests verifying `xml_escape` handles special characters, removes control character "\x01", and preserves emojis. VERIFY: `cd backend && python3 -m pytest tests/test_atom_feed_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-offer-a-subscribable-atom-feed-at-get-to]
- [ ] [T3] backend/app/utils/atom_feed.py — Add `iso_utc(ts: float) -> str` returning `YYYY-MM-DDTHH:MM:SSZ` and `render_entry(message: Message) -> str` producing an `<entry>` with correct `<id>`, `<title>` (fallback to body), `<updated>`, and escaped `<content type="text">`. VERIFY: `cd backend && python3 -m pytest tests/test_atom_feed_utils.py -q` (cat:python; multifile:no) [feat:shrike-notify-20261129-offer-a-subscribable-atom-feed-at-get-to]
- [ ] [T4] backend/tests/test_atom_feed_utils.py — Extend tests to verify `iso_utc` format and `render_entry` structure including title fallback logic. VERIFY: `cd backend && python3 -m pytest tests/test_atom_feed_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-offer-a-subscribable-atom-feed-at-get-to]
- [ ] [T5] backend/app/utils/atom_feed.py — Add `render_feed(topic: str, messages: list[Message], now: float) -> str` returning a full well-formed Atom XML document with correct namespace, feed metadata, and entries sorted newest first. VERIFY: `cd backend && python3 -m pytest tests/test_atom_feed_utils.py -q` (cat:python; multifile:no) [feat:shrike-notify-20261129-offer-a-subscribable-atom-feed-at-get-to]

# --- 27B-decomposed from roadmap [2026-11-29]: Query history by tag sets with `GET /{topic}/tagged?all=&any=&none=` — the history route f (review + tweak) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic] ---
- [ ] [T1] backend/app/utils/tag_query.py — Add `parse_tag_list(raw: str | None) -> list[str]` that splits on commas, strips whitespace, lowercases, drops blanks and duplicates preserving first occurrence order, returning `[]` for None. VERIFY: `cd backend && python3 -c "from app.utils.tag_query import parse_tag_list; assert parse_tag_list(None) == []; assert parse_tag_list(' A, b ,a,,') == ['a', 'b']; print('OK')"` (cat:python; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]
- [ ] [T1] backend/app/utils/tag_query.py — Add `matches_tag_query(tags: list[str], all_of: list[str], any_of: list[str], none_of: list[str]) -> bool` that checks if every `all_of` tag is in `tags`, at least one `any_of` tag is in `tags` (if `any_of` is non-empty), and no `none_of` tag is in `tags`. VERIFY: `cd backend && python3 -c "from app.utils.tag_query import matches_tag_query; assert matches_tag_query(['a','b'], ['a'], [], []) == True; assert matches_tag_query(['a'], [], ['b'], []) == False; assert matches_tag_query(['a'], [], [], ['a']) == False; print('OK')"` (cat:python; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]
- [ ] [T2] backend/tests/test_tag_query_utils.py — Add tests for `parse_tag_list` covering None input, blank string, and mixed case/duplicate/whitespace input `" A, b ,a,,"` expecting `["a", "b"]`. VERIFY: `cd backend && python3 -m pytest tests/test_tag_query_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]
- [ ] [T3] backend/app/routers/tagged.py — Add `GET /{topic}/tagged` endpoint using `Depends(require_topic_and_auth)` with query params `all_tags`, `any_tags`, `none_tags` (aliases `all`, `any`, `none`) and `limit` (default 50, ge=1, le=500); return 422 if all three tag lists are empty, otherwise fetch history via broker and filter using `matches_tag_query`, returning newest `limit` matches in chronological order as `{"topic", "count", "messages"}`. VERIFY: `cd backend && python3 -m pytest tests/test_tagged_router.py -q` (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]
- [ ] [T2] backend/tests/test_tag_query_utils.py — Extend tests to cover `matches_tag_query` for each rule individually (all, any, none), combined rules, and a message with no tags. VERIFY: `cd backend && python3 -m pytest tests/test_tag_query_utils.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]
- [ ] [T3] backend/app/main.py — Wire the new `tagged` router into the application by including it in the router list. VERIFY: `cd backend && python3 -c "from app.main import app; routes = [r.path for r in app.routes]; assert '/{topic}/tagged' in routes or any('/tagged' in r for r in routes); print('OK')"` (cat:python; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]
- [ ] [T2] backend/tests/test_tagged_router.py — Add tests with a local FastAPI app and patched `app.routers.tagged.broker.history` to verify 200 response with correct filtering and 422 response when no tag filters are provided. VERIFY: `cd backend && python3 -m pytest tests/test_tagged_router.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]
- [ ] [T2] backend/tests/test_main_tagged.py — Add tests requesting `/never-used-topic/tagged?any=a` expecting 200 with count 0, and `/never-used-topic/tagged` expecting 422. VERIFY: `cd backend && python3 -m pytest tests/test_main_tagged.py -q` (cat:test; multifile:no) [feat:shrike-notify-20261129-query-history-by-tag-sets-with-get-topic]

# --- 27B-decomposed from roadmap [2026-11-29]: Group topics by name prefix with `GET /topics/prefixes` — topics such as `ci-build`, `ci-d (review + tweak) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top] ---
- [ ] [T1] backend/app/utils/topic_prefixes.py — Add `topic_prefix(name: str) -> str` returning the substring before the first `-`, `_`, or `.`, handling leading separators and no-separator cases. VERIFY: `cd backend && python3 -m pytest tests/test_topic_prefixes_utils.py::test_topic_prefix_basic -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T1] backend/app/utils/topic_prefixes.py — Add `group_by_prefix(topics: list[str]) -> list[dict]` returning rows with `prefix`, `count`, and sorted `topics`, ordered by count desc then prefix. VERIFY: `cd backend && python3 -m pytest tests/test_topic_prefixes_utils.py::test_group_by_prefix -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T1] backend/app/utils/topic_prefixes.py — Add `min_group(rows: list[dict], minimum: int) -> list[dict]` filtering rows where count is at least `minimum`. VERIFY: `cd backend && python3 -m pytest tests/test_topic_prefixes_utils.py::test_min_group -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T1] backend/app/routers/topic_prefixes.py — Add `router = APIRouter(prefix="/topics", tags=["topics"])` and `GET /prefixes` endpoint accepting `min_size` query param, returning grouped topic data from broker. VERIFY: `cd backend && python3 -m pytest tests/test_topic_prefixes_router.py::test_get_prefixes -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T3] backend/app/main.py — Import and include `topic_prefixes.router` in the FastAPI app. VERIFY: `cd backend && python3 -m pytest tests/test_main_topic_prefixes.py::test_topics_prefixes_endpoint -q`. (cat:python; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T2] backend/tests/test_topic_prefixes_utils.py — Add unit tests for `topic_prefix` covering each separator, no separator, leading separator, and single character. VERIFY: `cd backend && python3 -m pytest tests/test_topic_prefixes_utils.py::test_topic_prefix_basic -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T2] backend/tests/test_topic_prefixes_utils.py — Add unit tests for `group_by_prefix` and `min_group` verifying sorting, grouping logic, and filtering. VERIFY: `cd backend && python3 -m pytest tests/test_topic_prefixes_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T2] backend/tests/test_topic_prefixes_router.py — Add router test with local app and mocked `broker.topics_from_store` returning a set of topics, verifying response structure. VERIFY: `cd backend && python3 -m pytest tests/test_topic_prefixes_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]
- [ ] [T2] backend/tests/test_main_topic_prefixes.py — Add integration test using `TestClient(app)` to request `/topics/prefixes` and verify 200 status with list value. VERIFY: `cd backend && python3 -m pytest tests/test_main_topic_prefixes.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261129-group-topics-by-name-prefix-with-get-top]

# --- 27B-decomposed from roadmap [2026-11-30]: List topics that have gone quiet with `GET /topics/stale?older_than=1h` — the overview sho (review + tweak) [feat:shrike-notify-20261130-list-topics-that-have-gone-quiet-with-ge] ---
- [ ] [T1] backend/app/utils/stale_topics.py — Add `stale_rows(last_seen: dict[str, float | None], now: float, older_than: float) -> list[dict]` returning sorted stale topic rows with `idle_seconds` logic. VERIFY: `cd backend && python3 -m pytest tests/test_stale_topics_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261130-list-topics-that-have-gone-quiet-with-ge]
- [ ] [T3] backend/app/routers/stale_topics.py — Add `router = APIRouter(prefix="/topics", tags=["topics"])` and `GET /stale` endpoint parsing `older_than` and `limit`, fetching data from broker, and returning formatted response. VERIFY: `cd backend && python3 -m pytest tests/test_stale_topics_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261130-list-topics-that-have-gone-quiet-with-ge]
- [ ] [T5] backend/app/main.py — Import `stale_topics` router from `backend.app.routers.stale_topics` and include it in the FastAPI app instance. VERIFY: `cd backend && python3 -m pytest tests/test_main_stale_topics.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261130-list-topics-that-have-gone-quiet-with-ge]
- [ ] [T2] backend/tests/test_stale_topics_utils.py — Add unit tests for `stale_rows` covering fresh exclusion, old inclusion, None handling, ordering, and boundary exclusion. VERIFY: `cd backend && python3 -m pytest tests/test_stale_topics_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-list-topics-that-have-gone-quiet-with-ge]
- [ ] [T4] backend/tests/test_stale_topics_router.py — Add router tests with local app, patched broker mocks for `topics_from_store` and `history`, verifying 200 response structure and 422 for invalid duration. VERIFY: `cd backend && python3 -m pytest tests/test_stale_topics_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-list-topics-that-have-gone-quiet-with-ge]

# --- 27B-decomposed from roadmap [2026-11-30]: Summarize numeric readings with `GET /{topic}/numbers` — scripts often publish bodies such (review + tweak) [feat:shrike-notify-20261130-summarize-numeric-readings-with-get-topi] ---
- [ ] [T1] backend/app/utils/numbers.py — Add `first_number(text: str) -> float | None` returning the first finite match of `-?\d+(?:\.\d+)?` as a float, or None if absent/non-finite. VERIFY: `cd backend && python3 -m pytest tests/test_numbers_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261130-summarize-numeric-readings-with-get-topi]
- [ ] [T2] backend/tests/test_numbers_utils.py — Add tests for `first_number` covering `"cpu 93%"`, `"latency=120ms"`, `"-4.5 C"`, `"no digits"`, `"v2 build 17"` (expecting 2.0), and a 400-digit string (expecting None). VERIFY: `cd backend && python3 -m pytest tests/test_numbers_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-summarize-numeric-readings-with-get-topi]
- [ ] [T3] backend/app/utils/numbers.py — Add `series(messages: list[Message]) -> list[tuple[float, float]]` extracting `(created_at, value)` pairs for messages with numeric bodies, sorted by time. VERIFY: `cd backend && python3 -m pytest tests/test_numbers_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261130-summarize-numeric-readings-with-get-topi]
- [ ] [T4] backend/app/utils/numbers.py — Add `number_stats(values: list[float]) -> dict | None` returning `{"count", "min", "max", "mean", "last"}` rounded to 3 decimals, or None if empty. VERIFY: `cd backend && python3 -m pytest tests/test_numbers_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261130-summarize-numeric-readings-with-get-topi]
- [ ] [T5] backend/tests/test_numbers_utils.py — Extend tests to cover `series` and `number_stats` behaviors including empty lists and sorting. VERIFY: `cd backend && python3 -m pytest tests/test_numbers_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-summarize-numeric-readings-with-get-topi]

# --- 27B-decomposed from roadmap [2026-11-30]: Detect flapping status topics with `GET /{topic}/flaps` — a health topic that alternates ` (review + tweak) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t] ---
- [ ] [T1] backend/app/utils/flaps.py — Add `transitions(messages: list[Message]) -> list[dict]` that sorts by `(created_at, id)`, compares normalized bodies (`strip().lower()`), and returns a list of `{"at", "from", "to"}` dicts with original bodies truncated to 80 characters. VERIFY: `cd backend && python3 -m pytest tests/test_flaps_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
- [ ] [T1] backend/app/utils/flaps.py — Add `is_flapping(rows: list[dict], now: float, window: float = 3600.0, threshold: int = 3) -> bool` that counts rows where `now - at <= window` and returns true if count >= threshold, and `flap_summary(rows, now, window, threshold) -> dict` returning `{"transitions", "recent", "flapping", "window_seconds", "threshold"}`. VERIFY: `cd backend && python3 -m pytest tests/test_flaps_utils.py -q`. (cat:python; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
- [ ] [T1] backend/app/routers/flaps.py — Add `GET /{topic}/flaps` endpoint with `Depends(require_topic_and_auth)`, query params `window: str = "1h"` (parsed via `parse_duration`, 422 on error) and `threshold: int = Query(3, ge=2, le=100)`, returning summary plus `"topic"` and last 10 transitions. VERIFY: `cd backend && python3 -m pytest tests/test_flaps_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
- [ ] [T2] backend/tests/test_flaps_utils.py — Add unit tests for `transitions` covering empty list, single message, repeated identical bodies (no transitions), `up/down/up` sequence (2 transitions), and case-insensitive equality. VERIFY: `cd backend && python3 -m pytest tests/test_flaps_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
- [ ] [T2] backend/tests/test_flaps_utils.py — Extend tests to cover `is_flapping` boundary conditions (exactly threshold, below threshold, outside window) and `flap_summary` structure. VERIFY: `cd backend && python3 -m pytest tests/test_flaps_utils.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
- [ ] [T2] backend/tests/test_flaps_router.py — Add tests for the flaps router using a local app instance with patched `app.routers.flaps.broker.history`, verifying response structure, 422 on invalid window, and threshold constraints. VERIFY: `cd backend && python3 -m pytest tests/test_flaps_router.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
- [ ] [T3] backend/app/main.py — Wire the flaps router into the FastAPI app instance. VERIFY: `cd backend && python3 -m pytest tests/test_main_flaps.py -q`. (cat:refactor; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
- [ ] [T2] backend/tests/test_main_flaps.py — Add integration test requesting `GET /{topic}/flaps` for an unused topic, asserting `"flapping"` is false in the response. VERIFY: `cd backend && python3 -m pytest tests/test_main_flaps.py -q`. (cat:test; multifile:no) [feat:shrike-notify-20261130-detect-flapping-status-topics-with-get-t]
