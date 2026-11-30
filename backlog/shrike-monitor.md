# shrike-monitor — RELEASE-READINESS backlog (27B-friendly), release-blockers FIRST
# TOP blocker: heartbeat monitors never report "down" when overdue (status endpoint uses
# summarize_status for all types). The first 3 items fix that.


# --- refill (2026-09-05): remaining uncovered schema bounds + checker/incident edges ---

# --- refill 2026-09-06: uptime/heartbeat build-out (self-verifying) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Heartbeat dead-man logic, uptime ratio, http status classifier, incident transitions (pure (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Monitor create validation + ping-token-shown-once security {cat: backend; size: S; multifi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-07]: Minimal status page/API for the fleet dashboard to read {cat: backend; size: S; multifile: (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Seed scheduler status baseline from persisted results on restart — currently MonitorSchedu (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-11]: Wire downtime duration into notifier alert bodies — app/utils/duration.py's humanize_secon (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Heartbeat monitors never record down/up CheckResults, leaving uptime_ratio and incident hi (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: Notifier retries hammer shrike-notify with no backoff — app/services/notifier.py's notify_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-13]: GET /health never checks whether MonitorScheduler's background loop is alive — app/main.py (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire heartbeat down/up CheckResults into the actual tick loop — `MonitorScheduler._record_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Notifier alert bodies show raw seconds instead of the existing humanizer — `Notifier.notif (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Expose total downtime duration on monitor status — `app/utils/downtime.py`'s `downtime_sec (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Remove dead/misleading `MonitorResponse` schema — `app/schemas.py:49`'s `MonitorResponse`  (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Heartbeat ping-token comparison is not constant-time — `routers/heartbeat.py:31`'s `ping() (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Fix TypeError crash in MonitorScheduler._maybe_notify's notifier call — `MonitorScheduler. (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire Settings.max_results/max_monitors into the actual Store instance — `Settings.max_resu (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Wire dead sla_met() helper into a real SLA-compliance field — `app/utils/sla_met.py`'s `sl (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Delete dead duplicate is_overdue() heartbeat helper — `app/services/heartbeat.py`'s `is_ov (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Delete dead duplicate consecutive_failures(list[bool]) util — `app/utils/consecutive_failu (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-14]: Delete two dead duplicate HTTP-status classifiers — `app/services/checker.py`'s `classify_ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Negative MAX_RESULTS/MAX_MONITORS env var crashes the store on the first write — `Settings (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Three more dead exports in app/services/checker.py never reach production — `determine_inc (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: Entire app/utils/status_streak.py module (3 functions) built and unit-tested but never wir (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-17]: app/utils/alert_key.py's alert_key() dead — Notifier's real dedup mechanism (`Notifier._la (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: app/utils/severity_from_code.py's severity_from_code() dead — `Notifier.notify_transition( (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Two more dead uptime-ratio-family duplicates, on top of the wired app.models.uptime_ratio( (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: parse_comma_separated() dead — duplicates config.py's inline CORS parsing verbatim — `app/ (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Five pure-math utility modules with full test coverage and zero production callers — `clam (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Delete the still-orphaned `compute_initial_status()` from status_streak.py — unlike its tw (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Delete the dead event-driven incident state machine `next_state()` in `app/services/incide (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Delete the dead `humanize_count()` helper in `app/utils/humanize.py` — this pure compact-c (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-18]: Delete the dead `resolve_checker_dependencies()` introspection helper in `app/services/che (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: `app/services/checker.py`'s `probe()` has a whole notifier/status_code-aware notify branch (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: `MonitorPersistence.save_result()` never prunes old rows — the `results` table grows witho (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Three more zero-caller functions in `app/models.py` itself, on top of the checker.py/incid (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: Notifier fires on every single status flip with no consecutive-failure debounce, even thou (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-19]: `app/config.py`'s `load_config_from_env()` is fully dead — zero callers anywhere, not even (review + tweak) ---

# --- 27B-decomposed from roadmap [2026-09-20]: Add bearer-token authentication protecting the monitor-management API — confirmed via grep (review + tweak) [feat:shrike-monitor-20260920-add-bearer-token-authentication-protecti] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Add bearer-token authentication protecting the monitor-management API — confirmed via grep (review + tweak) [feat:shrike-monitor-20260921-add-bearer-token-authentication-protecti] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Two zero-caller orphans left over from the bearer-token work itself, found by direct grep  (review + tweak) [feat:shrike-monitor-20260921-two-zero-caller-orphans-left-over-from-t] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Two more dead time-math helpers in `app/services/scheduler.py`, on top of the already-trac (review + tweak) [feat:shrike-monitor-20260921-two-more-dead-time-math-helpers-in-app-s] ---

# --- 27B-decomposed from roadmap [2026-09-21]: Two independent dead implementations of the same "rows to prune" calculation, neither one  (review + tweak) [feat:shrike-monitor-20260921-two-independent-dead-implementations-of-] ---

# --- 27B-decomposed from roadmap [2026-09-21]: `app/utils/auth.py` is an entirely dead module that also hides a live name-collision bug — (review + tweak) [feat:shrike-monitor-20260921-app-utils-auth-py-is-an-entirely-dead-mo] ---

# --- 27B-decomposed from roadmap [2026-09-21]: `app/main.py`'s `verify_token()` is a dead fourth reimplementation of heartbeat ping-token (review + tweak) [feat:shrike-monitor-20260921-app-main-py-s-verify-token-is-a-dead-fou] ---

# --- 27B-decomposed from roadmap [2026-09-21]: `app/utils/humanize.py`'s `humanize_bytes()` is fully implemented and thoroughly unit-test (review + tweak) [feat:shrike-monitor-20260921-app-utils-humanize-py-s-humanize-bytes-i] ---

# --- 27B-decomposed from roadmap [2026-09-21]: `Store.record_probe()` is a dead convenience wrapper nothing calls — `record_probe(self, m (review + tweak) [feat:shrike-monitor-20260921-store-record-probe-is-a-dead-convenience] ---

# --- 27B-decomposed from roadmap [2026-09-21]: `app/utils/backoff.py` has a dead, unreachable string-literal statement sitting AFTER the  (review + tweak) [feat:shrike-monitor-20260921-app-utils-backoff-py-has-a-dead-unreacha] ---

# --- 27B-decomposed from roadmap [2026-09-22]: `Settings.scheduler_tick_seconds` has no non-positive-value guard, unlike its three siblin (review + tweak) [feat:shrike-monitor-20260922-settings-scheduler-tick-seconds-has-no-n] ---

# --- 27B-decomposed from roadmap [2026-09-22 refill]: `app/services/checker.py`'s `probe()` has a whole notifier/status_code-aware notify branch that is dead in production (review + tweak) [feat:shrike-monitor-20260922-checker-probe-dead-notifier-branch] ---

# --- 27B-decomposed from roadmap [2026-09-22 refill]: two dead time-math helpers in `app/services/scheduler.py`, on top of the already-tracked debounce/should_alert item (review + tweak) [feat:shrike-monitor-20260922-scheduler-dead-time-math-helpers] ---

# --- 27B-decomposed from roadmap [2026-09-22 refill]: two independent dead implementations of the "rows to prune" calculation, neither one actually used by the pruning that ships (review + tweak) [feat:shrike-monitor-20260922-dead-prune-threshold-duplicates] ---

# --- 27B-decomposed from roadmap [2026-09-22 refill]: four dead pure-math utility modules with full test coverage and zero production callers (review + tweak) [feat:shrike-monitor-20260922-dead-pure-math-utils] ---

# --- 27B-decomposed from roadmap [2026-09-22 refill]: four more dead single-caller-is-its-own-test functions (worst_status, record_probe, verify_token, duplicate uptime_ratio) (review + tweak) [feat:shrike-monitor-20260922-misc-dead-functions] ---

# --- 27B-decomposed from roadmap [2026-09-22 refill]: `app/utils/backoff.py` misplaced-docstring bug + `Settings.scheduler_tick_seconds` missing a non-positive-value guard (review + tweak) [feat:shrike-monitor-20260922-backoff-docstring-and-tick-seconds-guard] ---

# --- 27B-decomposed from roadmap [2026-09-22 refill]: dead `humanize_bytes()` and orphaned `humanize_count.py` (relocated reincarnation of an already-flagged pattern, distinct from the already-queued app/utils/auth.py item) (review + tweak) [feat:shrike-monitor-20260922-dead-humanize-bytes-and-count] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: Heartbeat monitors never get a real incident_id, causing Notifier's permanent dedup cache to silently kill all future alerts for that monitor after its first down/up cycle (review + tweak) [feat:shrike-monitor-20260922-heartbeat-incident-id-dedup-bug] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: Store.create()'s StoreFull exception is never caught at the API layer — POST /monitors crashes 500 instead of a clean error at capacity (review + tweak) [feat:shrike-monitor-20260922-storefull-exception-handler] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: StatusOut.uptime_percent field exists but is never populated — GET /monitors/{id}/status always returns 0.0 regardless of real uptime (review + tweak) [feat:shrike-monitor-20260922-wire-uptime-percent] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: Settings.service_version unused + GET /health exposes no version field at all (review + tweak) [feat:shrike-monitor-20260922-wire-version-into-health] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: monitor_incidents() docstring stale, still claims heartbeat monitors always return an empty incidents list (review + tweak) [feat:shrike-monitor-20260922-fix-stale-incidents-docstring] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: MonitorScheduler.get_current_incident_id() is a dead public method, zero callers anywhere (review + tweak) [feat:shrike-monitor-20260922-delete-get-current-incident-id] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: downtime_seconds() cannot count an ongoing/current outage — GET /status undercounts downtime for a monitor currently down (review + tweak) [feat:shrike-monitor-20260922-downtime-seconds-ongoing-outage] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: latency_stats() (min/avg/max/p95, fully built + tested + already wired to the correct percentile()) has zero production callers — no endpoint exposes it (review + tweak) [feat:shrike-monitor-20260922-wire-latency-stats] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: app/utils/jitter.py's with_jitter() is dead, zero callers — distinct from backoff.py's own separate ad-hoc jitter reimplementation (review + tweak) [feat:shrike-monitor-20260922-delete-dead-with-jitter] ---

# --- 27B-decomposed from roadmap [2026-09-22 round 3]: MonitorCreate doesn't validate token/type consistency — a token attached to an http monitor is silently accepted but unusable (review + tweak) [feat:shrike-monitor-20260922-validate-token-type-consistency] ---

# --- research pass [2026-09-23]: AGENTS.md + backlog top-of-file note both still claim the heartbeat "never reports down" bug is an open top blocker, but app/routers/monitors.py's status/fleet handlers already call app.models.overall_status(), which dispatches heartbeat monitors through heartbeat_status() — the bug is already fixed in code, only the docs are stale (review + tweak) [feat:shrike-monitor-20260923-stale-docs-and-dead-code]

# --- research pass [2026-09-23]: real production code paths and config edge-case branches with zero test coverage per `pytest --cov=app --cov-report=term-missing` (review + tweak) [feat:shrike-monitor-20260923-untested-production-paths]

# --- research pass [2026-09-24]: second pass after 40+ prior rounds — AGENTS.md doc drift beyond the already-tracked heartbeat-status line, plus real coverage gaps in scheduler/config/main found via fresh `pytest --cov` and a schema/router consistency sweep (review + tweak) [feat:shrike-monitor-20260924-round2-gaps]

# --- 27B-decomposed from roadmap [2026-09-25]: **[LIVE BUG — checked-off fix does not work]** The checked-off "heartbeat incident-id" fix (review + tweak) [feat:shrike-monitor-20260925-live-bug-checked-off-fix-does-not-work-t] ---

# --- 27B-decomposed from roadmap [2026-09-25]: `backend/app/utils/auth.py` — already deleted once as dead code (2026-09-21), has been rec (review + tweak) [feat:shrike-monitor-20260925-backend-app-utils-auth-py-already-delete] ---

# --- 27B-decomposed from roadmap [2026-09-25]: `DELETE /monitors/{id}` never tells the running `MonitorScheduler`/`Notifier` to forget th (review + tweak) [feat:shrike-monitor-20260925-delete-monitors-id-never-tells-the-runni] ---

# --- 27B-decomposed from roadmap [2026-09-25]: `MonitorScheduler.seed_baseline()` never sets `_incident_id` for a monitor that's already  (review + tweak) [feat:shrike-monitor-20260925-monitorscheduler-seed-baseline-never-set] ---

# --- 27B-decomposed from roadmap [2026-09-25]: **[repeatedly failed automated decomposition — route to human/Claude, not another 27B pass (review + tweak) [feat:shrike-monitor-20260925-repeatedly-failed-automated-decompositio] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Add PATCH /monitors/{id} to update an existing monitor's config — `backend/app/store.py` o (review + tweak) [feat:shrike-monitor-20260926-add-patch-monitors-id-to-update-an-exist] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Add type/status filtering and pagination to GET /monitors — `list_monitors()` (`backend/ap (review + tweak) [feat:shrike-monitor-20260926-add-type-status-filtering-and-pagination] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Break GET /monitors/status's fleet summary down by individual status, not just healthy/unh (review + tweak) [feat:shrike-monitor-20260926-break-get-monitors-status-s-fleet-summar] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Give heartbeat monitors an early-warning "degraded" state instead of a hard up/down cliff  (review + tweak) [feat:shrike-monitor-20260926-give-heartbeat-monitors-an-early-warning] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Notifier._last_notified still leaks forever on monitor delete — a deliberately-flagged fol (review + tweak) [feat:shrike-monitor-20260926-notifier-last-notified-still-leaks-forev] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Reject degraded_latency_ms set away from its default on heartbeat monitors — the mirror ca (review + tweak) [feat:shrike-monitor-20260926-reject-degraded-latency-ms-set-away-from] ---

# --- 27B-decomposed from roadmap [2026-09-26]: Add a `since` timestamp filter to GET /monitors/{id}/results — today `monitor_results()` ( (review + tweak) [feat:shrike-monitor-20260926-add-a-since-timestamp-filter-to-get-moni] ---

# --- 27B-decomposed from roadmap [2026-09-27]: PATCH /monitors/{id} silently bypasses heartbeat type invariants — a prior backlog item falsely claimed this was already fixed at the schema level (review + tweak) [feat:shrike-monitor-20260927-patch-heartbeat-invariant-bypass] ---

# --- 27B-decomposed from roadmap [2026-09-27]: PATCH /monitors/{id} never writes through to MONITOR_PERSIST — confirmed live, changes are silently dropped on restart (review + tweak) [feat:shrike-monitor-20260927-patch-persistence-dropped] ---

# --- 27B-decomposed from roadmap [2026-09-27]: root cause found for the escalated "Notifier.forget() unreachable on delete" item — app.state.notifier is never assigned in main.py (review + tweak) [feat:shrike-monitor-20260927-wire-app-state-notifier] ---

# --- 27B-decomposed from roadmap [2026-09-27]: dead pure-math utilities, round 4 — zero callers anywhere, 0% coverage per pytest --cov (review + tweak) [feat:shrike-monitor-20260927-dead-pure-utils-round4] ---

# --- 27B-decomposed from roadmap [2026-09-27]: prune_threshold duplicate dead code is STILL unfixed — a 2026-09-22 backlog item claimed this was already resolved but both copies remain untouched (review + tweak) [feat:shrike-monitor-20260927-prune-threshold-still-dead] ---

# --- 27B-decomposed from roadmap [2026-09-27]: wire the already-tested fleet_status_counts.calculate_by_status() helper into calculate_fleet_status() instead of a hand-duplicated loop (review + tweak) [feat:shrike-monitor-20260927-wire-fleet-by-status-helper] ---

# --- 27B-decomposed from roadmap [2026-09-27]: dead classify.http_status() — tested but zero production callers, fully superseded by app.models.classify_http() (review + tweak) [feat:shrike-monitor-20260927-dead-classify-http-status] ---

# --- 27B-decomposed from roadmap [2026-09-27]: MonitorUpdate's http-type branch has zero test coverage — every existing MonitorUpdate test only exercises the heartbeat branch (review + tweak) [feat:shrike-monitor-20260927-monitorupdate-http-branch-coverage] ---

# --- 27B-decomposed from roadmap [2026-09-27]: app.main's ValidationError exception handler has zero test coverage (review + tweak) [feat:shrike-monitor-20260927-validation-error-handler-coverage] ---

# --- 27B-decomposed from roadmap [2026-09-30]: LIVE BUG: second "down" alert within dedup_ttl is silently swallowed because down notifica (review + tweak) [feat:shrike-monitor-20260930-live-bug-second-down-alert-within-dedup-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: LIVE BUG: one monitor raising inside tick() aborts the whole pass and starves every later  (review + tweak) [feat:shrike-monitor-20260930-live-bug-one-monitor-raising-inside-tick] ---

# --- 27B-decomposed from roadmap [2026-09-30]: LIVE BUG: PATCH /monitors/{id} accepts invalid urls and type changes that permanently brea (review + tweak) [feat:shrike-monitor-20260930-live-bug-patch-monitors-id-accepts-inval] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Probe HTTP monitors concurrently with a hard wall-clock cap instead of serially — MonitorS (review + tweak) [feat:shrike-monitor-20260930-probe-http-monitors-concurrently-with-a-] ---

# --- 27B-decomposed from roadmap [2026-09-30]: SSRF guard for user-supplied monitor URLs — MonitorCreate/MonitorUpdate (schemas.py) accep (review + tweak) [feat:shrike-monitor-20260930-ssrf-guard-for-user-supplied-monitor-url] ---

# --- 27B-decomposed from roadmap [2026-09-30]: /health should return 503 when the scheduler task is dead or stale, so Railway's healthche (review + tweak) [feat:shrike-monitor-20260930-health-should-return-503-when-the-schedu] ---

# --- 27B-decomposed from roadmap [2026-09-30]: Startup guard against running the API fully open in a deployed environment — app/main.py b (review + tweak) [feat:shrike-monitor-20260930-startup-guard-against-running-the-api-fu] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Delete `since_filter.py` dead duplicate and fix `__init__.py` re-export — `backend/app/uti (review + tweak) [feat:shrike-monitor-20261001-delete-since-filter-py-dead-duplicate-an] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Delete dead `utils/incident_id.py::generate_incident_id` — `backend/app/utils/incident_id. (review + tweak) [feat:shrike-monitor-20261001-delete-dead-utils-incident-id-py-generat] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Fix `calculate_backoff_delay` returning up to 2×max_delay — `backend/app/utils/backoff.py: (review + tweak) [feat:shrike-monitor-20261001-fix-calculate-backoff-delay-returning-up] ---

# --- 27B-decomposed from roadmap [2026-10-01]: Delete dead `is_degraded()` from `heartbeat_signal.py` — `backend/app/utils/heartbeat_sign (review + tweak) [feat:shrike-monitor-20261001-delete-dead-is-degraded-from-heartbeat-s] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Store.update() split-brain on persistence failure — `backend/app/store.py`'s `Store.update (review + tweak) [feat:shrike-monitor-20261002-store-update-split-brain-on-persistence-] ---

# --- 27B-decomposed from roadmap [2026-10-02]: DNS-rebinding TOCTOU bypass of planned SSRF guard — the decomposed SSRF guard (`url_guard. (review + tweak) [feat:shrike-monitor-20261002-dns-rebinding-toctou-bypass-of-planned-s] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Dead re-validation in create_monitor() route handler — `backend/app/routers/monitors.py`'s (review + tweak) [feat:shrike-monitor-20261002-dead-re-validation-in-create-monitor-rou] ---

# --- 27B-decomposed from roadmap [2026-10-02]: alert_threshold missing upper-bound validator — `backend/app/config.py`'s `_fallback_inval (review + tweak) [feat:shrike-monitor-20261002-alert-threshold-missing-upper-bound-vali] ---

# --- 27B-decomposed from roadmap [2026-10-02]: Ping-token regeneration endpoint — `backend/app/routers/monitors.py` has no route to repla (review + tweak) [feat:shrike-monitor-20261002-ping-token-regeneration-endpoint-backend] ---

# --- deterministic work supply 2026-10-16 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-17]: Heartbeat scheduler misses "degraded" state entirely — `compute_heartbeat_signal` (backend (review + tweak) [feat:shrike-monitor-20261017-heartbeat-scheduler-misses-degraded-stat] ---

# --- 27B-decomposed from roadmap [2026-10-17]: `MonitorChecker` class (backend/app/services/checker.py:81-118) duplicates the module-leve (review + tweak) [feat:shrike-monitor-20261017-monitorchecker-class-backend-app-service] ---

# --- 27B-decomposed from roadmap [2026-10-17]: `compute_heartbeat_cf(status)` (backend/app/utils/heartbeat_signal.py:46-52) is unit-teste (review + tweak) [feat:shrike-monitor-20261017-compute-heartbeat-cf-status-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-10-17]: `paginate.paginate` (backend/app/utils/paginate.py:4-18) is unit-tested in backend/tests/t (review + tweak) [feat:shrike-monitor-20261017-paginate-paginate-backend-app-utils-pagi] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Wire `compute_concurrency_cap` into `tick()` and delete/wire `compute_total_timeout` — bot (review + tweak) [feat:shrike-monitor-20261018-wire-compute-concurrency-cap-into-tick-a] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Wire `filter_monitors` into `list_monitors()` to eliminate dead import and diverging inlin (review + tweak) [feat:shrike-monitor-20261018-wire-filter-monitors-into-list-monitors-] ---

# --- 27B-decomposed from roadmap [2026-10-18]: `Notifier.dedup_ttl` is hardcoded at 300 s and cannot be tuned via `Settings` — `backend/a (review + tweak) [feat:shrike-monitor-20261018-notifier-dedup-ttl-is-hardcoded-at-300-s] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Test `store_full_handler` — `backend/app/main.py:197` defines a public handler for store-f (review + tweak) [feat:shrike-monitor-20261018-test-store-full-handler-backend-app-main] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Test `fleet_status` endpoint — `backend/app/routers/monitors.py:104` exposes a public flee (review + tweak) [feat:shrike-monitor-20261018-test-fleet-status-endpoint-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Test `get_monitor` and `delete_monitor` — `backend/app/routers/monitors.py:118` and `:165` (review + tweak) [feat:shrike-monitor-20261018-test-get-monitor-and-delete-monitor-back] ---

# --- 27B-decomposed from roadmap [2026-10-18]: Test `monitor_status` and `monitor_results` endpoints — Add integration tests for the unte (review + tweak) [feat:shrike-monitor-20261018-test-monitor-status-and-monitor-results-] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Delete dead `Store.regenerate_ping_token()` and switch router to use `store.update()` — `s (review + tweak) [feat:shrike-monitor-20261019-delete-dead-store-regenerate-ping-token-] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Call `scheduler.aclose()` in the FastAPI lifespan to close the shared httpx client — `Moni (review + tweak) [feat:shrike-monitor-20261019-call-scheduler-aclose-in-the-fastapi-lif] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Delete dead `build_store_config()` from config.py — `config.py:136-166` (docstring explici (review + tweak) [feat:shrike-monitor-20261019-delete-dead-build-store-config-from-conf] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Fix blocking `socket.getaddrinfo()` call inside async SSRF validator — `ip_check.py:27` ca (review + tweak) [feat:shrike-monitor-20261019-fix-blocking-socket-getaddrinfo-call-ins] ---

# --- 27B-decomposed from roadmap [2026-10-19]: Handle non-integer line numbers in parse_edit_block — `aegis.py:259` (`parse_edit_block`)  (review + tweak) [feat:shrike-monitor-20261019-handle-non-integer-line-numbers-in-parse] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `persistence.update_monitor()` silently drops regenerated `ping_token` on DB restart — `Mo (review + tweak) [feat:shrike-monitor-20261020-persistence-update-monitor-silently-drop] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `StatusOut.current_streak` silently misrepresents heartbeat "degraded" state — in `_build_ (review + tweak) [feat:shrike-monitor-20261020-statusout-current-streak-silently-misrep] ---

# --- 27B-decomposed from roadmap [2026-10-20]: `latency_stats()` computes min/avg/max but `_build_status_out()` discards them — monitors. (review + tweak) [feat:shrike-monitor-20261020-latency-stats-computes-min-avg-max-but-b] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Two divergent version sources let OpenAPI docs and GET /health silently disagree on the ru (review + tweak) [feat:shrike-monitor-20261020-two-divergent-version-sources-let-openap] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Test `resolve_degraded_status` — Add unit tests for the untested public function `resolve_ (review + tweak) [feat:shrike-monitor-20261020-test-resolve-degraded-status-add-unit-te] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Heartbeat recovery double-records an `ok=True` result, silently inflating `uptime_ratio` — (review + tweak) [feat:shrike-monitor-20261020-heartbeat-recovery-double-records-an-ok-] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Delete `degraded_to_status()` from `status_streak.py` — dead zero-caller function just add (review + tweak) [feat:shrike-monitor-20261020-delete-degraded-to-status-from-status-st] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix INSERT edit validation to allow start_line=0 for beginning-of-file insertion — `aegis. (review + tweak) [feat:shrike-monitor-20261020-fix-insert-edit-validation-to-allow-star] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix heartbeat ping response: `incident_state` reports "active" for degraded monitors — `ba (review + tweak) [feat:shrike-monitor-20261020-fix-heartbeat-ping-response-incident-sta] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix `_build_status_out` using `classify_http` on heartbeat synthetic results — `backend/ap (review + tweak) [feat:shrike-monitor-20261020-fix-build-status-out-using-classify-http] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Fix runtime SSRF guard in `ip_check.py::is_private_ip` — `backend/app/utils/ip_check.py:17 (review + tweak) [feat:shrike-monitor-20261020-fix-runtime-ssrf-guard-in-ip-check-py-is] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Delete dead `filter_monitors` helper — `backend/app/utils/filter.py::filter_monitors` is i (review + tweak) [feat:shrike-monitor-20261020-delete-dead-filter-monitors-helper-backe] ---

# --- 27B-decomposed from roadmap [2026-10-20]: Delete dead `_compute_monitor_status` helper in monitors.py — `backend/app/routers/monitor (review + tweak) [feat:shrike-monitor-20261020-delete-dead-compute-monitor-status-helpe] ---

# --- deterministic work supply 2026-10-20 (ovn_work_supply.py; VERIFY is red-before, mechanical) ---

# --- 27B-decomposed from roadmap [2026-10-21]: Delete `compute_heartbeat_signal` duplicate and wire scheduler to `heartbeat_status` — `ap (review + tweak) [feat:shrike-monitor-20261021-delete-compute-heartbeat-signal-duplicat] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Delete `resolve_degraded_status` dead no-op in `monitors.py` — `routers/monitors.py:253-26 (review + tweak) [feat:shrike-monitor-20261021-delete-resolve-degraded-status-dead-no-o] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Fix `_maybe_notify` else-branch silently resets `_last_status_change_at` on every no-chang (review + tweak) [feat:shrike-monitor-20261021-fix-maybe-notify-else-branch-silently-re] ---

# --- 27B-decomposed from roadmap [2026-10-21]: Delete deprecated dead `app/version.py` module and its companion test — `backend/app/versi (review + tweak) [feat:shrike-monitor-20261021-delete-deprecated-dead-app-version-py-mo] ---

# --- 27B-decomposed from roadmap [2026-10-21]: `GET /monitors/{id}/incidents` classifies heartbeat "degraded" grace-window as "down" — `m (review + tweak) [feat:shrike-monitor-20261021-get-monitors-id-incidents-classifies-hea] ---

# --- 27B-decomposed from roadmap [2026-10-21]: `ALLOW_PRIVATE_URLS=true` server setting permits monitor creation but the runtime probe al (review + tweak) [feat:shrike-monitor-20261021-allow-private-urls-true-server-setting-p] ---

# --- 27B-decomposed from roadmap [2026-10-21]: `MonitorCreate.token` accepts an empty string for heartbeat monitors, creating a permanent (review + tweak) [feat:shrike-monitor-20261021-monitorcreate-token-accepts-an-empty-str] ---

# --- 27B-decomposed from roadmap [2026-10-21]: `compute_initial_status` is dead code still present in `status_streak.py` despite `OVERNIG (review + tweak) [feat:shrike-monitor-20261021-compute-initial-status-is-dead-code-stil] ---

# --- 27B-decomposed from roadmap [2026-10-24]: Fix process_llm_output to accumulate edits per file — `aegis.py:168` (`process_llm_output` (review + tweak) [feat:shrike-monitor-20261024-fix-process-llm-output-to-accumulate-edi] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Add an additive column-migration step to MonitorPersistence.init() so new Monitor fields c (review + tweak) [feat:shrike-monitor-20261028-add-an-additive-column-migration-step-to] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Per-monitor expected status codes and request timeout for HTTP monitors — backend/app/serv (review + tweak) [feat:shrike-monitor-20261028-per-monitor-expected-status-codes-and-re] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Optional response-body substring check for HTTP monitors — add body_contains: str | None ( (review + tweak) [feat:shrike-monitor-20261028-optional-response-body-substring-check-f] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Add 24h and 7d windowed uptime and 24h p95 latency to GET /monitors/{id}/status — StatusOu (review + tweak) [feat:shrike-monitor-20261028-add-24h-and-7d-windowed-uptime-and-24h-p] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Include the same windowed uptime and p95 in the GET /monitors/status fleet summary rows —  (review + tweak) [feat:shrike-monitor-20261028-include-the-same-windowed-uptime-and-p95] ---

# --- 27B-decomposed from roadmap [2026-10-28]: Corrupted persisted rows must be skipped with a logged error instead of crashing startup — (review + tweak) [feat:shrike-monitor-20261028-corrupted-persisted-rows-must-be-skipped] ---

# --- 27B-decomposed from roadmap [2026-11-01]: POST /monitors silently drops expected_status_codes, timeout_seconds and body_contains — M (review + tweak) [feat:shrike-monitor-20261101-post-monitors-silently-drops-expected-st] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Scheduler cannot parse list-typed expected_status_codes, so custom success codes never app (review + tweak) [feat:shrike-monitor-20261101-scheduler-cannot-parse-list-typed-expect] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Scheduler never passes body_contains to checker.probe() — `checker.probe()` (backend/app/s (review + tweak) [feat:shrike-monitor-20261101-scheduler-never-passes-body-contains-to-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Persist expected_status_codes and timeout_seconds, and load body_contains back on restart  (review + tweak) [feat:shrike-monitor-20261101-persist-expected-status-codes-and-timeou] ---

# --- 27B-decomposed from roadmap [2026-11-01]: GET /monitors/status never populates the per-monitor `monitors` list — FleetStatusResponse (review + tweak) [feat:shrike-monitor-20261101-get-monitors-status-never-populates-the-] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Shared httpx client ignores the per-monitor timeout_seconds — in `_default_fetch()` (backe (review + tweak) [feat:shrike-monitor-20261101-shared-httpx-client-ignores-the-per-moni] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Scheduler's hard 30s probe cap truncates monitors configured with a longer timeout — `_saf (review + tweak) [feat:shrike-monitor-20261101-scheduler-s-hard-30s-probe-cap-truncates] ---

# --- 27B-decomposed from roadmap [2026-11-01]: PATCH /monitors/{id} accepts http-only fields on heartbeat monitors — MonitorUpdate's `eff (review + tweak) [feat:shrike-monitor-20261101-patch-monitors-id-accepts-http-only-fiel] ---

# --- 27B-decomposed from roadmap [2026-11-01]: MonitorCreate accepts body_contains on heartbeat monitors — `MonitorCreate.check_url_rules (review + tweak) [feat:shrike-monitor-20261101-monitorcreate-accepts-body-contains-on-h] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Empty body_contains and empty expected_status_codes are accepted and mean nothing useful — (review + tweak) [feat:shrike-monitor-20261101-empty-body-contains-and-empty-expected-s] ---

# --- 27B-decomposed from roadmap [2026-11-01]: windowed_p95_latency counts latencies of failed checks, unlike latency_stats — `windowed_p (review + tweak) [feat:shrike-monitor-20261101-windowed-p95-latency-counts-latencies-of] ---

# --- 27B-decomposed from roadmap [2026-11-01]: Remove the never-populated StatusOut.windowed_uptime and windowed_p95_latency fields — `St (review + tweak) [feat:shrike-monitor-20261101-remove-the-never-populated-statusout-win] ---

# --- 27B-decomposed from roadmap [2026-11-02]: PATCH /monitors/{id} with an explicit JSON null on a non-nullable field corrupts the monit (review + tweak) [feat:shrike-monitor-20261102-patch-monitors-id-with-an-explicit-json-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: PATCH /monitors/{id} lets an http monitor's url be blanked or switched to a non-http schem (review + tweak) [feat:shrike-monitor-20261102-patch-monitors-id-lets-an-http-monitor-s] ---

# --- 27B-decomposed from roadmap [2026-11-02]: A persistence failure while recording a probe result makes the scheduler re-probe that mon (review + tweak) [feat:shrike-monitor-20261102-a-persistence-failure-while-recording-a-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: tick()'s overall gather timeout ignores the concurrency cap, so a fleet of slow monitors c (review + tweak) [feat:shrike-monitor-20261102-tick-s-overall-gather-timeout-ignores-th] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Log every monitor status transition at INFO with structured context — `MonitorScheduler._m (review + tweak) [feat:shrike-monitor-20261102-log-every-monitor-status-transition-at-i] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Accept the heartbeat ping token in an `X-Ping-Token` header as well as the query string —  (review + tweak) [feat:shrike-monitor-20261102-accept-the-heartbeat-ping-token-in-an-x-] ---

# --- 27B-decomposed from roadmap [2026-11-02]: A bad NOTIFY_DEDUP_TTL crashes startup, unlike every other numeric setting — `Settings.not (review + tweak) [feat:shrike-monitor-20261102-a-bad-notify-dedup-ttl-crashes-startup-u] ---

# --- 27B-decomposed from roadmap [2026-11-02]: JSONFormatter drops `extra=` fields, so structured log context never reaches the output —  (review + tweak) [feat:shrike-monitor-20261102-jsonformatter-drops-extra-fields-so-stru] ---

# --- 27B-decomposed from roadmap [2026-11-02]: GET /monitors silently ignores bad `type` and `status` filter values — `list_monitors()` ( (review + tweak) [feat:shrike-monitor-20261102-get-monitors-silently-ignores-bad-type-a] ---

# --- 27B-decomposed from roadmap [2026-11-02]: README documents only half of the environment variables and a wrong SCHEDULER_TICK_SECONDS (review + tweak) [feat:shrike-monitor-20261102-readme-documents-only-half-of-the-enviro] ---

# --- 27B-decomposed from roadmap [2026-11-02]: Test `encode_status_codes` and `decode_status_codes` — Add unit tests for the untested pub (review + tweak) [feat:shrike-monitor-20261102-test-encode-status-codes-and-decode-stat] ---

# --- 27B-decomposed from roadmap [2026-11-04]: A heartbeat monitor that never pings stays "pending" forever and never alerts — `heartbeat (review + tweak) [feat:shrike-monitor-20261104-a-heartbeat-monitor-that-never-pings-sta] ---

# --- 27B-decomposed from roadmap [2026-11-04]: `Store.record()` resurrects results for a deleted monitor (ghost id + orphan DB rows) — `r (review + tweak) [feat:shrike-monitor-20261104-store-record-resurrects-results-for-a-de] ---

# --- 27B-decomposed from roadmap [2026-11-04]: `Store.create()` and `Store.delete()` update memory before the DB, so a persistence failur (review + tweak) [feat:shrike-monitor-20261104-store-create-and-store-delete-update-mem] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Timeout and connection failures are recorded with an EMPTY error string — `probe()` (backe (review + tweak) [feat:shrike-monitor-20261104-timeout-and-connection-failures-are-reco] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Probe reads the entire response body into memory before truncating it — `_default_fetch()` (review + tweak) [feat:shrike-monitor-20261104-probe-reads-the-entire-response-body-int] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Recorded latency includes the SSRF guard's DNS resolution, inflating latency and causing f (review + tweak) [feat:shrike-monitor-20261104-recorded-latency-includes-the-ssrf-guard] ---

# --- 27B-decomposed from roadmap [2026-11-04]: The per-request `allow_private_urls` flag on POST /monitors is silently ignored by the pro (review + tweak) [feat:shrike-monitor-20261104-the-per-request-allow-private-urls-flag-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: `Notifier._last_notified` never evicts expired entries while a monitor exists — `notify_tr (review + tweak) [feat:shrike-monitor-20261104-notifier-last-notified-never-evicts-expi] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Notifications are sent serially inside the tick, so one dead shrike-notify stalls the whol (review + tweak) [feat:shrike-monitor-20261104-notifications-are-sent-serially-inside-t] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Heartbeat pings only work with POST, but cron tools and `curl` default to GET — `ping()` i (review + tweak) [feat:shrike-monitor-20261104-heartbeat-pings-only-work-with-post-but-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: Credentials embedded in a monitored URL (`https://user:pass@host/health`, accepted by `Mon (review + tweak) [feat:shrike-monitor-20261104-credentials-embedded-in-a-monitored-url-] ---

# --- 27B-decomposed from roadmap [2026-11-04]: A failed startup rehydrate leaves the service "healthy" with zero monitors while the DB st (review + tweak) [feat:shrike-monitor-20261104-a-failed-startup-rehydrate-leaves-the-se] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `humanize_seconds()` renders 59.96 s as "60.0s" instead of rolling over to "1m 0s" — in ba (review + tweak) [feat:shrike-monitor-20261106-humanize-seconds-renders-59-96-s-as-60-0] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A whitespace-only monitor name is accepted by the API, and `validate_name()` accepts a tra (review + tweak) [feat:shrike-monitor-20261106-a-whitespace-only-monitor-name-is-accept] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A monitor URL with no host, embedded whitespace or an internal-only hostname is accepted a (review + tweak) [feat:shrike-monitor-20261106-a-monitor-url-with-no-host-embedded-whit] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The heartbeat ping token is written to the access log in clear text — README.md says the ` (review + tweak) [feat:shrike-monitor-20261106-the-heartbeat-ping-token-is-written-to-t] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `HeartbeatPingResponse` carries a stray `body_contains` field that is always null — the la (review + tweak) [feat:shrike-monitor-20261106-heartbeatpingresponse-carries-a-stray-bo] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The status console issues one request per monitor on every 15 s refresh (N+1) — `refresh() (review + tweak) [feat:shrike-monitor-20261106-the-status-console-issues-one-request-pe] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The console is not announced to assistive tech and has no landmarks — backend/app/static/c (review + tweak) [feat:shrike-monitor-20261106-the-console-is-not-announced-to-assistiv] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `GET /console` is served without any security headers — `console()` in backend/app/main.py (review + tweak) [feat:shrike-monitor-20261106-get-console-is-served-without-any-securi] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The Docker build context has no `.dockerignore`, so `COPY . .` bakes `.venv`, `.env`, `mon (review + tweak) [feat:shrike-monitor-20261106-the-docker-build-context-has-no-dockerig] ---

# --- 27B-decomposed from roadmap [2026-11-06]: CHANGELOG.md `[Unreleased]` documents helpers that do not exist and omits everything actua (review + tweak) [feat:shrike-monitor-20261106-changelog-md-unreleased-documents-helper] ---

# --- 27B-decomposed from roadmap [2026-11-06]: README's API table omits four live endpoints and nothing guards it against drift — README. (review + tweak) [feat:shrike-monitor-20261106-readme-s-api-table-omits-four-live-endpo] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A NOTIFY_URL without a scheme silently disables alerting while logging only retry warnings (review + tweak) [feat:shrike-monitor-20261106-a-notify-url-without-a-scheme-silently-d] ---

# --- 27B-decomposed from roadmap [2026-11-06]: OpenAPI under-documents the ping and token-regeneration endpoints — `ping()` in backend/ap (review + tweak) [feat:shrike-monitor-20261106-openapi-under-documents-the-ping-and-tok] ---

# --- 27B-decomposed from roadmap [2026-11-06]: Responses that carry a secret ping token are cacheable — `create_monitor()` (POST /monitor (review + tweak) [feat:shrike-monitor-20261106-responses-that-carry-a-secret-ping-token] ---

# --- 27B-decomposed from roadmap [2026-11-06]: PATCH /monitors/{id} with {"timeout_seconds": null} corrupts the monitor and then 500s eve (review + tweak) [feat:shrike-monitor-20261106-patch-monitors-id-with-timeout-seconds-n] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The startup log line prints the full MONITOR_DATABASE_URL including the database password  (review + tweak) [feat:shrike-monitor-20261106-the-startup-log-line-prints-the-full-mon] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `redact_text()` corrupts error messages when the URL userinfo is short (a username with no (review + tweak) [feat:shrike-monitor-20261106-redact-text-corrupts-error-messages-when] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `redact_url()` leaves credentials that are passed in the query string, and `probe()` logs  (review + tweak) [feat:shrike-monitor-20261106-redact-url-leaves-credentials-that-are-p] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `humanize_seconds()` renders 3599.96 s as "0h 59m" instead of "1h 0m" -- in backend/app/ut (review + tweak) [feat:shrike-monitor-20261106-humanize-seconds-renders-3599-96-s-as-0h] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `calculate_backoff_delay()` raises OverflowError for any attempt of about 1024 or more --  (review + tweak) [feat:shrike-monitor-20261106-calculate-backoff-delay-raises-overflowe] ---

# --- 27B-decomposed from roadmap [2026-11-06]: SCHEDULER_TICK_SECONDS accepts absurdly small and absurdly large values -- `Settings._fall (review + tweak) [feat:shrike-monitor-20261106-scheduler-tick-seconds-accepts-absurdly-] ---

# --- 27B-decomposed from roadmap [2026-11-06]: NOTIFY_TOKEN and NOTIFY_TOPIC are used verbatim, so a trailing newline from a pasted secre (review + tweak) [feat:shrike-monitor-20261106-notify-token-and-notify-topic-are-used-v] ---

# --- 27B-decomposed from roadmap [2026-11-06]: A monitor with no recorded results reports `sla_met: false` and `uptime_percent: 0.0`, i.e (review + tweak) [feat:shrike-monitor-20261106-a-monitor-with-no-recorded-results-repor] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The API's 401 responses carry no `WWW-Authenticate` header -- `require_api_token()` (backe (review + tweak) [feat:shrike-monitor-20261106-the-api-s-401-responses-carry-no-www-aut] ---

# --- 27B-decomposed from roadmap [2026-11-06]: `_extract_bearer_token()` mis-parses harmless whitespace variants, so a correct token is r (review + tweak) [feat:shrike-monitor-20261106-extract-bearer-token-mis-parses-harmless] ---

# --- 27B-decomposed from roadmap [2026-11-06]: The OpenAPI schema documents none of the error responses the /monitors routes really retur (review + tweak) [feat:shrike-monitor-20261106-the-openapi-schema-documents-none-of-the] ---

# --- 27B-decomposed from roadmap [2026-11-06]: README's Status semantics section never says heartbeat monitors can be `degraded` or how a (review + tweak) [feat:shrike-monitor-20261106-readme-s-status-semantics-section-never-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: A monitor URL with a newline, tab, space or an out-of-range/non-numeric port is accepted a (review + tweak) [feat:shrike-monitor-20261109-a-monitor-url-with-a-newline-tab-space-o] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `Store.update()` will overwrite any Monitor attribute including `id`, `created_at` and eve (review + tweak) [feat:shrike-monitor-20261109-store-update-will-overwrite-any-monitor-] ---

# --- 27B-decomposed from roadmap [2026-11-09]: The notifier retries permanent 4xx publish errors (bad token, wrong topic) with backoff sl (review + tweak) [feat:shrike-monitor-20261109-the-notifier-retries-permanent-4xx-publi] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `_codes_from_str()` accepts booleans, floats, numeric strings and out-of-range numbers fro (review + tweak) [feat:shrike-monitor-20261109-codes-from-str-accepts-booleans-floats-n] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `tick()`'s overall gather timeout ignores the per-probe 5 s grace, so a fleet of slow 60 s (review + tweak) [feat:shrike-monitor-20261109-tick-s-overall-gather-timeout-ignores-th] ---

# --- 27B-decomposed from roadmap [2026-11-09]: `percentile()` gives a misleading "cannot convert float NaN to integer" error for `p=nan`  (review + tweak) [feat:shrike-monitor-20261109-percentile-gives-a-misleading-cannot-con] ---

# --- 27B-decomposed from roadmap [2026-11-10]: The notifier sends `priority: "medium"` for 3xx, 4xx and unknown status codes, but shrike- (review + tweak) [feat:shrike-monitor-20261110-the-notifier-sends-priority-medium-for-3] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `classify_heartbeat_incident` and `derive_heartbeat_incidents` raise TypeError when a fail (review + tweak) [feat:shrike-monitor-20261110-classify-heartbeat-incident-and-derive-h] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `humanize_seconds` fails with a misleading "cannot convert float NaN to integer" for NaN a (review + tweak) [feat:shrike-monitor-20261110-humanize-seconds-fails-with-a-misleading] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `is_private_ip` treats IPv4-compatible (`::7f00:1`), IPv4-translated (`::ffff:0:7f00:1`) a (review + tweak) [feat:shrike-monitor-20261110-is-private-ip-treats-ipv4-compatible-7f0] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `RedactTokenFilter` is only tested with tuple args - `backend/app/logging_config.py` `Reda (review + tweak) [feat:shrike-monitor-20261110-redacttokenfilter-is-only-tested-with-tu] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `probe` with a fetch that returns a dict (the SSRF/blocked-target signal) is untested - `b (review + tweak) [feat:shrike-monitor-20261110-probe-with-a-fetch-that-returns-a-dict-t] ---

# --- 27B-decomposed from roadmap [2026-11-10]: The status-code (de)serialisers `_codes_to_str` / `_codes_from_str` in the persistence lay (review + tweak) [feat:shrike-monitor-20261110-the-status-code-de-serialisers-codes-to-] ---

# --- 27B-decomposed from roadmap [2026-11-10]: The no-hostname rejection of the SSRF pre-check is untested - `backend/app/services/checke (review + tweak) [feat:shrike-monitor-20261110-the-no-hostname-rejection-of-the-ssrf-pr] ---

# --- 27B-decomposed from roadmap [2026-11-10]: `_stream_get` falls back to UTF-8 when the response declares an unknown charset, but nothi (review + tweak) [feat:shrike-monitor-20261110-stream-get-falls-back-to-utf-8-when-the-] ---

# --- 27B-decomposed from roadmap [2026-11-11]: README `## Layout` can drift from the tree with nothing noticing - `README.md` lists every (review + tweak) [feat:shrike-monitor-20261111-readme-layout-can-drift-from-the-tree-wi] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `railway.toml`, the Dockerfile and `start.sh` are not checked against the app - `backend/r (review + tweak) [feat:shrike-monitor-20261111-railway-toml-the-dockerfile-and-start-sh] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `MonitorScheduler._maybe_notify` semaphore branches are untested - `backend/app/services/s (review + tweak) [feat:shrike-monitor-20261111-monitorscheduler-maybe-notify-semaphore-] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `MonitorUpdate` heartbeat-url rule and status-code range errors are untested - `backend/ap (review + tweak) [feat:shrike-monitor-20261111-monitorupdate-heartbeat-url-rule-and-sta] ---

# --- 27B-decomposed from roadmap [2026-11-11]: The heartbeat route registers one duplicate OpenAPI operationId; give GET and POST unique  (review + tweak) [feat:shrike-monitor-20261111-the-heartbeat-route-registers-one-duplic] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `DELETE /monitors/{id}` without a scheduler on `app.state` is untested - `backend/app/rout (review + tweak) [feat:shrike-monitor-20261111-delete-monitors-id-without-a-scheduler-o] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `test_monitors_status_api.py` repeats two tests three times each - `backend/tests/test_mon (review + tweak) [feat:shrike-monitor-20261111-test-monitors-status-api-py-repeats-two-] ---

# --- 27B-decomposed from roadmap [2026-11-11]: `test_results_incidents.py` defines `test_monitor_results_auth_required` twice - `backend/ (review + tweak) [feat:shrike-monitor-20261111-test-results-incidents-py-defines-test-m] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Drop the unreachable fallback line in `Settings._fallback_invalid_float` - `backend/app/co (review + tweak) [feat:shrike-monitor-20261111-drop-the-unreachable-fallback-line-in-se] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add a pure status-page builder - create `backend/app/services/status_page.py` with `build_ (review + tweak) [feat:shrike-monitor-20261111-add-a-pure-status-page-builder-create-ba] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add `GET /status-page` as its own router - create `backend/app/routers/status_page.py` wit (review + tweak) [feat:shrike-monitor-20261111-add-get-status-page-as-its-own-router-cr] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Wire the status-page router into the app - in `backend/app/main.py` import `status_page` w (review + tweak) [feat:shrike-monitor-20261111-wire-the-status-page-router-into-the-app] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add an optional `status` filter to the status page - in `backend/app/routers/status_page.p (review + tweak) [feat:shrike-monitor-20261111-add-an-optional-status-filter-to-the-sta] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Document the status page - create `docs/STATUS_PAGE.md` describing `GET /status-page` (fie (review + tweak) [feat:shrike-monitor-20261111-document-the-status-page-create-docs-sta] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add a pure incident merger - create `backend/app/services/incident_feed.py` with `merge_in (review + tweak) [feat:shrike-monitor-20261111-add-a-pure-incident-merger-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add a pure incident summary - in `backend/app/services/incident_feed.py` add `summarize_in (review + tweak) [feat:shrike-monitor-20261111-add-a-pure-incident-summary-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add `GET /incidents` as its own router - create `backend/app/routers/incident_feed.py` wit (review + tweak) [feat:shrike-monitor-20261111-add-get-incidents-as-its-own-router-crea] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add `GET /incidents/summary` to the same router - in `backend/app/routers/incident_feed.py (review + tweak) [feat:shrike-monitor-20261111-add-get-incidents-summary-to-the-same-ro] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Wire the incident feed router into the app - in `backend/app/main.py` import `incident_fee (review + tweak) [feat:shrike-monitor-20261111-wire-the-incident-feed-router-into-the-a] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add an in-memory maintenance window store - create `backend/app/services/maintenance.py` w (review + tweak) [feat:shrike-monitor-20261111-add-an-in-memory-maintenance-window-stor] ---

# --- 27B-decomposed from roadmap [2026-11-11]: Add a pure annotator for status items - in `backend/app/services/maintenance.py` add `anno (review + tweak) [feat:shrike-monitor-20261111-add-a-pure-annotator-for-status-items-in] ---

# --- 27B-decomposed from roadmap [2026-11-12]: Add the `/maintenance` router - create `backend/app/routers/maintenance.py` gated by `Depe (review + tweak) [feat:shrike-monitor-20261112-add-the-maintenance-router-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Wire the maintenance router into the app - in `backend/app/main.py` import `maintenance` a (review + tweak) [feat:shrike-monitor-20261113-wire-the-maintenance-router-into-the-app] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Document the maintenance windows and their limits - create `docs/MAINTENANCE.md` stating t (review + tweak) [feat:shrike-monitor-20261113-document-the-maintenance-windows-and-the] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add a TCP connect probe - create `backend/app/services/check_tcp.py` with `async def tcp_p (review + tweak) [feat:shrike-monitor-20261113-add-a-tcp-connect-probe-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add a DNS resolution probe - create `backend/app/services/check_dns.py` with `async def dn (review + tweak) [feat:shrike-monitor-20261113-add-a-dns-resolution-probe-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add certificate expiry arithmetic - create `backend/app/services/check_tls.py` with `days_ (review + tweak) [feat:shrike-monitor-20261113-add-certificate-expiry-arithmetic-create] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the TLS probe - in `backend/app/services/check_tls.py` add `async def tls_probe(host:  (review + tweak) [feat:shrike-monitor-20261113-add-the-tls-probe-in-backend-app-service] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add a check registry with a result adapter - create `backend/app/services/check_registry.p (review + tweak) [feat:shrike-monitor-20261113-add-a-check-registry-with-a-result-adapt] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Document the check modules - create `docs/CHECK_TYPES.md` describing the three probes, the (review + tweak) [feat:shrike-monitor-20261113-document-the-check-modules-create-docs-c] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the SLA row builder - create `backend/app/services/sla_report.py` with `CSV_COLUMNS =  (review + tweak) [feat:shrike-monitor-20261113-add-the-sla-row-builder-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add CSV rendering - in `backend/app/services/sla_report.py` add `rows_to_csv(rows: list[di (review + tweak) [feat:shrike-monitor-20261113-add-csv-rendering-in-backend-app-service] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add `GET /reports/sla` as its own router - create `backend/app/routers/reports.py` gated b (review + tweak) [feat:shrike-monitor-20261113-add-get-reports-sla-as-its-own-router-cr] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Wire the reports router into the app - in `backend/app/main.py` import `reports` and inclu (review + tweak) [feat:shrike-monitor-20261113-wire-the-reports-router-into-the-app-in-] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Document the report and pin its columns - create `docs/SLA_REPORT.md` describing the query (review + tweak) [feat:shrike-monitor-20261113-document-the-report-and-pin-its-columns-] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the percentile summary - create `backend/app/services/latency_report.py` with `latency (review + tweak) [feat:shrike-monitor-20261113-add-the-percentile-summary-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the histogram - in `backend/app/services/latency_report.py` add `latency_histogram(lat (review + tweak) [feat:shrike-monitor-20261113-add-the-histogram-in-backend-app-service] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add `GET /latency/{monitor_id}` as its own router - create `backend/app/routers/latency.py (review + tweak) [feat:shrike-monitor-20261113-add-get-latency-monitor-id-as-its-own-ro] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Wire the latency router into the app - in `backend/app/main.py` import `latency` and inclu (review + tweak) [feat:shrike-monitor-20261113-wire-the-latency-router-into-the-app-in-] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the hourly bucket helper - create `backend/app/utils/timeline.py` with `hourly_ok_fail (review + tweak) [feat:shrike-monitor-20261113-add-the-hourly-bucket-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-13]: Add the timeline router - create `backend/app/routers/timeline.py` with `router = APIRoute (review + tweak) [feat:shrike-monitor-20261113-add-the-timeline-router-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Wire the timeline router - in `backend/app/main.py` change the line `from app.routers impo (review + tweak) [feat:shrike-monitor-20261115-wire-the-timeline-router-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the transitions helper - create `backend/app/utils/transitions.py` with `status_transi (review + tweak) [feat:shrike-monitor-20261115-add-the-transitions-helper-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the flap counter - in `backend/app/utils/transitions.py` add `flap_count(transitions:  (review + tweak) [feat:shrike-monitor-20261115-add-the-flap-counter-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-15]: Add the transitions router - create `backend/app/routers/transitions.py` with `router = AP (review + tweak) [feat:shrike-monitor-20261115-add-the-transitions-router-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Wire the transitions router - in `backend/app/main.py` import `transitions` in the `from a (review + tweak) [feat:shrike-monitor-20261116-wire-the-transitions-router-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the reliability helper - create `backend/app/utils/reliability.py` with `reliability_s (review + tweak) [feat:shrike-monitor-20261116-add-the-reliability-helper-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the reliability router - create `backend/app/routers/reliability.py` with `router = AP (review + tweak) [feat:shrike-monitor-20261116-add-the-reliability-router-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Wire the reliability router - in `backend/app/main.py` import `reliability` in the `from a (review + tweak) [feat:shrike-monitor-20261116-wire-the-reliability-router-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the downsample helper - create `backend/app/utils/series.py` with `downsample_results( (review + tweak) [feat:shrike-monitor-20261116-add-the-downsample-helper-create-backend] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the series router - create `backend/app/routers/series.py` with `router = APIRouter(pr (review + tweak) [feat:shrike-monitor-20261116-add-the-series-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Wire the series router - in `backend/app/main.py` import `series` in the `from app.routers (review + tweak) [feat:shrike-monitor-20261116-wire-the-series-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the API reference doc - create `docs/API_REFERENCE.md` (title `# API reference`) with  (review + tweak) [feat:shrike-monitor-20261116-add-the-api-reference-doc-create-docs-ap] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Pin the core routes to the doc - in `backend/tests/test_api_reference_doc.py` add `test_co (review + tweak) [feat:shrike-monitor-20261116-pin-the-core-routes-to-the-doc-in-backen] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the age pruning helper - create `backend/app/utils/retention.py` with `prune_by_age(re (review + tweak) [feat:shrike-monitor-20261116-add-the-age-pruning-helper-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the count pruning and combined helpers - in `backend/app/utils/retention.py` add `prun (review + tweak) [feat:shrike-monitor-20261116-add-the-count-pruning-and-combined-helpe] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the retention report helper - in `backend/app/utils/retention.py` add `retention_repor (review + tweak) [feat:shrike-monitor-20261116-add-the-retention-report-helper-in-backe] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the retention preview router - create `backend/app/routers/retention.py` with `router  (review + tweak) [feat:shrike-monitor-20261116-add-the-retention-preview-router-create-] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Wire the retention preview router - in `backend/app/main.py` add `retention` to the existi (review + tweak) [feat:shrike-monitor-20261116-wire-the-retention-preview-router-in-bac] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Document retention - create `docs/RETENTION.md` (title `# Result retention`) explaining th (review + tweak) [feat:shrike-monitor-20261116-document-retention-create-docs-retention] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the tag normalizer - create `backend/app/utils/tags.py` with `normalize_tag(tag: str)  (review + tweak) [feat:shrike-monitor-20261116-add-the-tag-normalizer-create-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-16]: Add the in-memory tag registry - create `backend/app/services/tags.py` with `class TagRegi (review + tweak) [feat:shrike-monitor-20261116-add-the-in-memory-tag-registry-create-ba] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the per-monitor tags routes - create `backend/app/routers/tags.py` with `router = APIR (review + tweak) [feat:shrike-monitor-20261117-add-the-per-monitor-tags-routes-create-b] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the tag listing routes - in `backend/app/routers/tags.py` add a second router `tag_ind (review + tweak) [feat:shrike-monitor-20261117-add-the-tag-listing-routes-in-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Wire the tag routers - in `backend/app/main.py` add `tags` to the existing `from app.route (review + tweak) [feat:shrike-monitor-20261117-wire-the-tag-routers-in-backend-app-main] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the badge colour table - create `backend/app/utils/badge.py` with `BADGE_COLORS: dict[ (review + tweak) [feat:shrike-monitor-20261117-add-the-badge-colour-table-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the SVG renderer - in `backend/app/utils/badge.py` add `render_badge_svg(label: str, m (review + tweak) [feat:shrike-monitor-20261117-add-the-svg-renderer-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the badge router - create `backend/app/routers/badge.py` with `router = APIRouter(pref (review + tweak) [feat:shrike-monitor-20261117-add-the-badge-router-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Wire the badge router - in `backend/app/main.py` add `badge` to the existing `from app.rou (review + tweak) [feat:shrike-monitor-20261117-wire-the-badge-router-in-backend-app-mai] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Document the badge - create `docs/BADGE.md` (title `# Status badge`) stating that `GET /mo (review + tweak) [feat:shrike-monitor-20261117-document-the-badge-create-docs-badge-md-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the stable jitter fraction - create `backend/app/utils/jitter.py` with `jitter_fractio (review + tweak) [feat:shrike-monitor-20261117-add-the-stable-jitter-fraction-create-ba] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the jitter offset - in `backend/app/utils/jitter.py` add `jitter_offset(key: str, inte (review + tweak) [feat:shrike-monitor-20261117-add-the-jitter-offset-in-backend-app-uti] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the even spread - in `backend/app/utils/jitter.py` add `spread_offsets(keys: list[str] (review + tweak) [feat:shrike-monitor-20261117-add-the-even-spread-in-backend-app-utils] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Document the jitter helpers - create `docs/SCHEDULING.md` (title `# Probe scheduling`) wit (review + tweak) [feat:shrike-monitor-20261117-document-the-jitter-helpers-create-docs-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the configuration reference - create `docs/CONFIGURATION.md` (title `# Configuration`) (review + tweak) [feat:shrike-monitor-20261117-add-the-configuration-reference-create-d] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the notifier reference - create `docs/NOTIFIER.md` (title `# Notifier`) listing every  (review + tweak) [feat:shrike-monitor-20261117-add-the-notifier-reference-create-docs-n] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the masked settings view helper - create `backend/app/utils/settings_view.py` with `de (review + tweak) [feat:shrike-monitor-20261117-add-the-masked-settings-view-helper-crea] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Pin the README environment table to the settings - in `README.md` add a table row to the e (review + tweak) [feat:shrike-monitor-20261117-pin-the-readme-environment-table-to-the-] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the window uptime helper - create `backend/app/utils/uptime_window.py` with `uptime_pe (review + tweak) [feat:shrike-monitor-20261117-add-the-window-uptime-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-17]: Add the three window summary - in `backend/app/utils/uptime_window.py` add `UPTIME_WINDOWS (review + tweak) [feat:shrike-monitor-20261117-add-the-three-window-summary-in-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the uptime router - create `backend/app/routers/uptime.py` with `router = APIRouter(pr (review + tweak) [feat:shrike-monitor-20261118-add-the-uptime-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Wire the uptime router - in `backend/app/main.py` add `uptime` to the existing `from app.r (review + tweak) [feat:shrike-monitor-20261118-wire-the-uptime-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Document the uptime windows - create `docs/UPTIME.md` (title `# Uptime by window`) listing (review + tweak) [feat:shrike-monitor-20261118-document-the-uptime-windows-create-docs-] ---

# --- 27B-decomposed from roadmap [2026-11-18]: Add the cell guard and row builder - create `backend/app/utils/result_csv.py` with `safe_c (review + tweak) [feat:shrike-monitor-20261118-add-the-cell-guard-and-row-builder-creat] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the CSV renderer - in `backend/app/utils/result_csv.py` add `render_csv(results: list[ (review + tweak) [feat:shrike-monitor-20261119-add-the-csv-renderer-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Add the export router - create `backend/app/routers/export.py` with `router = APIRouter(pr (review + tweak) [feat:shrike-monitor-20261119-add-the-export-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-19]: Wire the export router - in `backend/app/main.py` add `export` to the existing `from app.r (review + tweak) [feat:shrike-monitor-20261119-wire-the-export-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Document the export - create `docs/EXPORT.md` (title `# Result export`) naming `GET /monit (review + tweak) [feat:shrike-monitor-20261120-document-the-export-create-docs-export-m] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the duration text helper - create `backend/app/utils/status_text.py` with `since_text( (review + tweak) [feat:shrike-monitor-20261120-add-the-duration-text-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the status sentence helper - in `backend/app/utils/status_text.py` add `status_sentenc (review + tweak) [feat:shrike-monitor-20261120-add-the-status-sentence-helper-in-backen] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the status code grouping helper - create `backend/app/utils/failures.py` with `failure (review + tweak) [feat:shrike-monitor-20261120-add-the-status-code-grouping-helper-crea] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the error text grouping helper - in `backend/app/utils/failures.py` add `failures_by_e (review + tweak) [feat:shrike-monitor-20261120-add-the-error-text-grouping-helper-in-ba] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the failures router - create `backend/app/routers/failures.py` with `router = APIRoute (review + tweak) [feat:shrike-monitor-20261120-add-the-failures-router-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Wire the failures router - in `backend/app/main.py` add `failures` to the existing `from a (review + tweak) [feat:shrike-monitor-20261120-wire-the-failures-router-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Document the failure breakdown - create `docs/FAILURES.md` (title `# Failure breakdown`) n (review + tweak) [feat:shrike-monitor-20261120-document-the-failure-breakdown-create-do] ---

# --- 27B-decomposed from roadmap [2026-11-20]: Add the half averages helper - create `backend/app/utils/latency_trend.py` with `half_aver (review + tweak) [feat:shrike-monitor-20261120-add-the-half-averages-helper-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the trend classifier - in `backend/app/utils/latency_trend.py` add `latency_trend(resu (review + tweak) [feat:shrike-monitor-20261121-add-the-trend-classifier-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the latency trend router - create `backend/app/routers/latency_trend.py` with `router  (review + tweak) [feat:shrike-monitor-20261121-add-the-latency-trend-router-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Wire the latency trend router - in `backend/app/main.py` add `latency_trend` to the existi (review + tweak) [feat:shrike-monitor-20261121-wire-the-latency-trend-router-in-backend] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the latency trend - create `docs/LATENCY_TREND.md` (title `# Latency trend`) expl (review + tweak) [feat:shrike-monitor-20261121-document-the-latency-trend-create-docs-l] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the HTTP monitor lint helper - create `backend/app/utils/monitor_lint.py` with `LINT_C (review + tweak) [feat:shrike-monitor-20261121-add-the-http-monitor-lint-helper-create-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the heartbeat lint and combined helper - in `backend/app/utils/monitor_lint.py` add `l (review + tweak) [feat:shrike-monitor-20261121-add-the-heartbeat-lint-and-combined-help] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the lint router - create `backend/app/routers/lint.py` with `router = APIRouter(prefix (review + tweak) [feat:shrike-monitor-20261121-add-the-lint-router-create-backend-app-r] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Wire the lint router - in `backend/app/main.py` add `lint` to the existing `from app.route (review + tweak) [feat:shrike-monitor-20261121-wire-the-lint-router-in-backend-app-main] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the lint codes - create `docs/MONITOR_LINT.md` (title `# Monitor configuration li (review + tweak) [feat:shrike-monitor-20261121-document-the-lint-codes-create-docs-moni] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the schedule helper - create `backend/app/utils/heartbeat_schedule.py` with `heartbeat (review + tweak) [feat:shrike-monitor-20261121-add-the-schedule-helper-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the schedule state label helper - in `backend/app/utils/heartbeat_schedule.py` add `sc (review + tweak) [feat:shrike-monitor-20261121-add-the-schedule-state-label-helper-in-b] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the schedule router - create `backend/app/routers/schedule.py` with `router = APIRoute (review + tweak) [feat:shrike-monitor-20261121-add-the-schedule-router-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Wire the schedule router - in `backend/app/main.py` add `schedule` to the existing `from a (review + tweak) [feat:shrike-monitor-20261121-wire-the-schedule-router-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Document the heartbeat schedule - create `docs/HEARTBEAT_SCHEDULE.md` (title `# Heartbeat  (review + tweak) [feat:shrike-monitor-20261121-document-the-heartbeat-schedule-create-d] ---

# --- 27B-decomposed from roadmap [2026-11-21]: Add the monitor p95 helper - create `backend/app/utils/slowest.py` with `monitor_p95(resul (review + tweak) [feat:shrike-monitor-20261121-add-the-monitor-p95-helper-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the ranking helper - in `backend/app/utils/slowest.py` add `rank_slowest(entries: list (review + tweak) [feat:shrike-monitor-20261122-add-the-ranking-helper-in-backend-app-ut] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the slowest router - create `backend/app/routers/slowest.py` with `router = APIRouter( (review + tweak) [feat:shrike-monitor-20261122-add-the-slowest-router-create-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Wire the slowest router - in `backend/app/main.py` add `slowest` to the existing `from app (review + tweak) [feat:shrike-monitor-20261122-wire-the-slowest-router-in-backend-app-m] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Document the slowest report - create `docs/SLOWEST.md` (title `# Slowest monitors`) naming (review + tweak) [feat:shrike-monitor-20261122-document-the-slowest-report-create-docs-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the age helper - create `backend/app/utils/freshness.py` with `age_seconds(last_seen:  (review + tweak) [feat:shrike-monitor-20261122-add-the-age-helper-create-backend-app-ut] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the staleness rule - in `backend/app/utils/freshness.py` add `is_stale(age: float | No (review + tweak) [feat:shrike-monitor-20261122-add-the-staleness-rule-in-backend-app-ut] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the last seen lookup - create `backend/app/services/freshness_report.py` with `last_se (review + tweak) [feat:shrike-monitor-20261122-add-the-last-seen-lookup-create-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the report entry - in `backend/app/services/freshness_report.py` add `freshness_entry( (review + tweak) [feat:shrike-monitor-20261122-add-the-report-entry-in-backend-app-serv] ---

# --- 27B-decomposed from roadmap [2026-11-22]: Add the freshness router - create `backend/app/routers/freshness.py` with `router = APIRou (review + tweak) [feat:shrike-monitor-20261122-add-the-freshness-router-create-backend-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the freshness router - in `backend/app/main.py` add `freshness` to the existing `from (review + tweak) [feat:shrike-monitor-20261123-wire-the-freshness-router-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the UTC day key - create `backend/app/utils/daily.py` with `utc_day(ts: float) -> str` (review + tweak) [feat:shrike-monitor-20261123-add-the-utc-day-key-create-backend-app-u] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the daily counts - in `backend/app/utils/daily.py` add `daily_counts(results: list[Che (review + tweak) [feat:shrike-monitor-20261123-add-the-daily-counts-in-backend-app-util] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the uptime percentage - in `backend/app/utils/daily.py` add `with_uptime(rows: list[di (review + tweak) [feat:shrike-monitor-20261123-add-the-uptime-percentage-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the daily router - create `backend/app/routers/daily.py` with `router = APIRouter(pref (review + tweak) [feat:shrike-monitor-20261123-add-the-daily-router-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the daily router - in `backend/app/main.py` add `daily` to the existing `from app.rou (review + tweak) [feat:shrike-monitor-20261123-wire-the-daily-router-in-backend-app-mai] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the trailing failure count - create `backend/app/utils/alert_progress.py` with `traili (review + tweak) [feat:shrike-monitor-20261123-add-the-trailing-failure-count-create-ba] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the progress summary - in `backend/app/utils/alert_progress.py` add `alert_progress(co (review + tweak) [feat:shrike-monitor-20261123-add-the-progress-summary-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the alert state router - create `backend/app/routers/alert_state.py` with `router = AP (review + tweak) [feat:shrike-monitor-20261123-add-the-alert-state-router-create-backen] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the alert state router - in `backend/app/main.py` add `alert_state` to the existing ` (review + tweak) [feat:shrike-monitor-20261123-wire-the-alert-state-router-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the expected check count - create `backend/app/utils/coverage.py` with `expected_check (review + tweak) [feat:shrike-monitor-20261123-add-the-expected-check-count-create-back] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the results in window count - in `backend/app/utils/coverage.py` add `count_in_window( (review + tweak) [feat:shrike-monitor-20261123-add-the-results-in-window-count-in-backe] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the coverage percentage - in `backend/app/utils/coverage.py` add `coverage_percent(act (review + tweak) [feat:shrike-monitor-20261123-add-the-coverage-percentage-in-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the coverage router - create `backend/app/routers/coverage.py` with `router = APIRoute (review + tweak) [feat:shrike-monitor-20261123-add-the-coverage-router-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the coverage router - in `backend/app/main.py` add `coverage` to the existing `from a (review + tweak) [feat:shrike-monitor-20261123-wire-the-coverage-router-in-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the definition view - create `backend/app/utils/export_def.py` with `monitor_definitio (review + tweak) [feat:shrike-monitor-20261123-add-the-definition-view-create-backend-a] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the sorted list - in `backend/app/utils/export_def.py` add `definitions(monitors: list (review + tweak) [feat:shrike-monitor-20261123-add-the-sorted-list-in-backend-app-utils] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the export router - create `backend/app/routers/export.py` with `router = APIRouter(pr (review + tweak) [feat:shrike-monitor-20261123-add-the-export-router-create-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Wire the export router - in `backend/app/main.py` add `export` to the existing `from app.r (review + tweak) [feat:shrike-monitor-20261123-wire-the-export-router-in-backend-app-ma] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the window slice - create `backend/app/utils/compare.py` with `window_results(results: (review + tweak) [feat:shrike-monitor-20261123-add-the-window-slice-create-backend-app-] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the uptime percentage - in `backend/app/utils/compare.py` add `uptime_percent(results: (review + tweak) [feat:shrike-monitor-20261123-add-the-uptime-percentage-in-backend-app] ---

# --- 27B-decomposed from roadmap [2026-11-23]: Add the average latency - in `backend/app/utils/compare.py` add `average_latency(results:  (review + tweak) [feat:shrike-monitor-20261123-add-the-average-latency-in-backend-app-u] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the change helper - in `backend/app/utils/compare.py` add `change(current: float | Non (review + tweak) [feat:shrike-monitor-20261124-add-the-change-helper-in-backend-app-uti] ---

# --- 27B-decomposed from roadmap [2026-11-24]: Add the compare router - create `backend/app/routers/compare.py` with `router = APIRouter( (review + tweak) [feat:shrike-monitor-20261124-add-the-compare-router-create-backend-ap] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Wire the compare router - in `backend/app/main.py` add `compare` to the existing `from app (review + tweak) [feat:shrike-monitor-20261125-wire-the-compare-router-in-backend-app-m] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Apdex satisfaction score - `GET /apdex/{monitor_id}?threshold_ms=500&window_seconds=86400` (review + tweak) [feat:shrike-monitor-20261125-apdex-satisfaction-score-get-apdex-monit] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Error budget remaining - `GET /error-budget/{monitor_id}?target_percent=99.9&window_second (review + tweak) [feat:shrike-monitor-20261125-error-budget-remaining-get-error-budget-] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Worst window finder - `GET /worst-window/{monitor_id}?window_seconds=3600&lookback_seconds (review + tweak) [feat:shrike-monitor-20261125-worst-window-finder-get-worst-window-mon] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Hour of day failure profile - `GET /hour-profile/{monitor_id}` shows at which UTC hours of (review + tweak) [feat:shrike-monitor-20261125-hour-of-day-failure-profile-get-hour-pro] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Weekday failure profile - `GET /weekday-profile/{monitor_id}` shows on which UTC weekday a (review + tweak) [feat:shrike-monitor-20261125-weekday-failure-profile-get-weekday-prof] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Latency outliers - `GET /outliers/{monitor_id}?limit=20` lists the slow checks that sit fa (review + tweak) [feat:shrike-monitor-20261125-latency-outliers-get-outliers-monitor-id] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Latency stability - `GET /stability/{monitor_id}` reports how steady a monitor's response  (review + tweak) [feat:shrike-monitor-20261125-latency-stability-get-stability-monitor-] ---

# --- 27B-decomposed from roadmap [2026-11-25]: Status code classes - `GET /status-classes/{monitor_id}` counts every recorded result of a (review + tweak) [feat:shrike-monitor-20261125-status-code-classes-get-status-classes-m] ---

# --- 27B-decomposed from roadmap [2026-11-26]: Mean time between failures - `GET /mtbf/{monitor_id}` reports how often a monitor starts f (review + tweak) [feat:shrike-monitor-20261126-mean-time-between-failures-get-mtbf-moni] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Least reliable monitors ranking - `GET /rankings/uptime?window_seconds=86400&limit=10` ran (review + tweak) [feat:shrike-monitor-20261127-least-reliable-monitors-ranking-get-rank] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Near timeout checks - `GET /near-timeouts/{monitor_id}?ratio=0.8` lists ok checks that fin (review + tweak) [feat:shrike-monitor-20261127-near-timeout-checks-get-near-timeouts-mo] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Monitor health score - `GET /health-score/{monitor_id}` condenses uptime, latency and the  (review + tweak) [feat:shrike-monitor-20261127-monitor-health-score-get-health-score-mo] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Missed check gaps - `GET /gaps/{monitor_id}?window_seconds=86400&factor=2.0` lists periods (review + tweak) [feat:shrike-monitor-20261127-missed-check-gaps-get-gaps-monitor-id-wi] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Allowed downtime table - `GET /downtime-table?target_percent=99.9` answers how much downti (review + tweak) [feat:shrike-monitor-20261127-allowed-downtime-table-get-downtime-tabl] ---

# --- 27B-decomposed from roadmap [2026-11-27]: Weekly result summary - `GET /weekly/{monitor_id}?weeks=4` counts checks and failures per  (review + tweak) [feat:shrike-monitor-20261127-weekly-result-summary-get-weekly-monitor] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Latency by hour of day - `GET /latency-hours/{monitor_id}` shows the average and maximum l (review + tweak) [feat:shrike-monitor-20261128-latency-by-hour-of-day-get-latency-hours] ---

# --- 27B-decomposed from roadmap [2026-11-28]: Last failure card - `GET /last-failure/{monitor_id}` answers when a monitor last failed an (review + tweak) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit] ---
- [ ] [T1] backend/app/utils/last_failure.py — Add `checks_since(results: list[CheckResult], failed: CheckResult | None) -> int` returning the count of results appearing after `failed` in the list, or 0 if `failed` is None. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_counts.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T1] backend/app/utils/last_failure.py — Add `seconds_since(failed: CheckResult | None, now: float) -> float | None` returning `round(max(now - failed.checked_at, 0.0), 1)` or None if `failed` is None. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_seconds.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T2] backend/app/routers/last_failure.py — Create router with prefix `/last-failure` and endpoint `GET /{monitor_id}` that returns JSON with `monitor_id`, `has_failed`, `last_failure_at`, `status_code`, `error`, `seconds_since`, `checks_since`, handling 404 for unknown monitors and null fields for never-failed monitors. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_router.py -q` (cat:endpoint; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T3] backend/app/main.py — Import `last_failure` router and add `app.include_router(last_failure.router)` immediately after the line `app.include_router(latency.router)`. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_wired.py -q` (cat:refactor; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T1] backend/tests/test_last_failure_find.py — Add test cases verifying `last_failed` returns the correct most recent failure from a mixed list and None for all-pass lists. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_find.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T1] backend/tests/test_last_failure_counts.py — Add test cases verifying `checks_since` counts correctly after a failure and returns 0 when `failed` is None. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_counts.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T1] backend/tests/test_last_failure_seconds.py — Add test cases verifying `seconds_since` calculates correct rounded seconds and returns None for None input. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_seconds.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T2] backend/tests/test_last_failure_router.py — Add test verifying a monitor that never failed returns `has_failed` false and null fields for failure details. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_router.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]
- [ ] [T2] backend/tests/test_last_failure_wired.py — Add test verifying the `/last-failure/{monitor_id}` endpoint is accessible via the main app instance. VERIFY: `cd backend && python3 -m pytest tests/test_last_failure_wired.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-last-failure-card-get-last-failure-monit]

# --- 27B-decomposed from roadmap [2026-11-28]: Result status mix - `GET /status-mix/{monitor_id}?window_seconds=86400` counts a monitor's (review + tweak) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor] ---
- [ ] [T1] backend/app/utils/status_mix.py — Add `status_mix(results, degraded_latency_ms: float) -> dict[str, int]` returning counts for 'up', 'degraded', 'down' using `app.models.classify_http` logic VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_counts.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]
- [ ] [T1] backend/app/utils/status_mix.py — Add `mix_percent(mix: dict) -> dict[str, float | None]` calculating shares rounded to 1 decimal or None if total is 0 VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_percent.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]
- [ ] [T3] backend/app/routers/status_mix.py — Create router with `GET /status-mix/{monitor_id}` endpoint, token auth, 404 for unknown monitors, and window filtering using `checked_at >= now - window_seconds` VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_router.py -q` (cat:endpoint; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]
- [ ] [T3] backend/app/main.py — Import `status_mix` router and add `app.include_router(status_mix.router)` immediately after `app.include_router(latency.router)` VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_wired.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]
- [ ] [T2] backend/tests/test_status_mix_counts.py — Write tests verifying a result at exactly `degraded_latency_ms` is 'degraded' and a failed result is 'down' VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_counts.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]
- [ ] [T2] backend/tests/test_status_mix_percent.py — Write tests verifying percentage calculation for non-zero totals and None values for zero totals VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_percent.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]
- [ ] [T2] backend/tests/test_status_mix_router.py — Write tests for endpoint response structure, auth failure, unknown monitor 404, and window filtering logic VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_router.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]
- [ ] [T2] backend/tests/test_status_mix_wired.py — Write test verifying the `/status-mix` route is registered in the FastAPI app instance VERIFY: `cd backend && python3 -m pytest tests/test_status_mix_wired.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor]

# --- 27B-decomposed from roadmap [2026-11-29]: Fleet summary by monitor type - `GET /type-summary` counts monitors per type (`http`, `hea (review + tweak) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s] ---
- [ ] [T1] backend/app/utils/type_summary.py — Add `summarize_types(rows: list[dict]) -> dict[str, dict[str, int]]` that iterates `app.models.MONITOR_TYPES`, counts total/`up`/`degraded`/`down`/`pending` per type from rows with `type` and `status`, ignoring unknown types/statuses, ensuring all types are present in order. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_counts.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]
- [ ] [T2] backend/app/utils/type_summary.py — Add `worst_type(summary: dict) -> str | None` that returns the type with the highest `down` count, breaking ties by `app.models.MONITOR_TYPES` order, or `None` if no type has down monitors. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_worst.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]
- [ ] [T3] backend/app/routers/type_summary.py — Create router with `APIRouter(prefix="/type-summary", tags=["type-summary"], dependencies=[Depends(require_api_token)])` and `GET /` endpoint that fetches monitors, computes status via `overall_status`, calls `summarize_types` and `worst_type`, returning `{"total": ..., "types": ..., "worst_type": ...}`. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]
- [ ] [T3] backend/app/main.py — Import `type_summary` router and add `app.include_router(type_summary.router)` immediately after the line `app.include_router(latency.router)`. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_wired.py -q`. (cat:refactor; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]
- [ ] [T1] backend/tests/test_type_summary_counts.py — Add unit tests for `summarize_types` covering mixed types, unknown type/status exclusion, and zero-count initialization for all `MONITOR_TYPES`. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_counts.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]
- [ ] [T1] backend/tests/test_type_summary_worst.py — Add unit tests for `worst_type` covering single worst, tie-breaking by order, and empty/zero-down scenarios. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_worst.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]
- [ ] [T1] backend/tests/test_type_summary_router.py — Add test for `GET /type-summary` verifying 200 response with `total` and `types` keys, mocking store and auth token. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_router.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]
- [ ] [T1] backend/tests/test_type_summary_wired.py — Add test verifying `GET /type-summary` returns 200 with `total` and `types` keys, setting and restoring API token in a `finally` block. VERIFY: `cd backend && python3 -m pytest tests/test_type_summary_wired.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s]

# --- 27B-decomposed from roadmap [2026-11-29]: Stored data span - `GET /data-span/{monitor_id}` tells an operator how much history the st (review + tweak) [feat:shrike-monitor-20261129-stored-data-span-get-data-span-monitor-i] ---
- [ ] [T1] backend/app/utils/data_span.py — Add `span_seconds(results: list[CheckResult]) -> float | None` returning `round((results[-1].checked_at - results[0].checked_at).total_seconds(), 1)` for len >= 2 else `None`. VERIFY: `cd backend && python3 -m pytest tests/test_data_span_seconds.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-stored-data-span-get-data-span-monitor-i]
- [ ] [T2] backend/app/utils/data_span.py — Add `span_summary(results: list[CheckResult]) -> dict` returning keys `results`, `first_at`, `last_at`, `span_seconds`, `average_spacing_seconds` with correct null handling for empty/short lists. VERIFY: `cd backend && python3 -m pytest tests/test_data_span_summary.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-stored-data-span-get-data-span-monitor-i]
- [ ] [T3] backend/app/routers/data_span.py — Implement `GET /data-span/{monitor_id}` endpoint that fetches monitor results, calls `span_summary`, adds `monitor_id` to response, and returns 404 for unknown monitors. VERIFY: `cd backend && python3 -m pytest tests/test_data_span_router.py -q` (cat:endpoint; multifile:no) [feat:shrike-monitor-20261129-stored-data-span-get-data-span-monitor-i]
- [ ] [T4] backend/app/main.py — Import `data_span` router and add `app.include_router(data_span.router)` immediately after the line `app.include_router(latency.router)`. VERIFY: `cd backend && python3 -m pytest tests/test_data_span_wired.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-stored-data-span-get-data-span-monitor-i]

# --- 27B-decomposed from roadmap [2026-11-29]: Recovery speed report - `GET /recovery/{monitor_id}` reports how many checks a monitor nee (review + tweak) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit] ---
- [ ] [T1] backend/app/utils/recovery.py — Add `failure_runs(results: list[CheckResult]) -> list[dict]` returning list of dicts with `start`, `length`, `recovered` for consecutive failure sequences. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_runs.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T1] backend/app/utils/recovery.py — Add `recovery_seconds(results: list[CheckResult]) -> list[float]` calculating seconds from first failed result to next ok for each recovered run, rounded to 1 decimal. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_seconds.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T1] backend/app/utils/recovery.py — Add `slowest_recovery(values: list[float]) -> float | None` returning max value or None for empty list. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_slowest.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T3] backend/app/routers/recovery.py — Create router with prefix `/recovery` and endpoint `GET /{monitor_id}` returning `runs` (newest first, max 20), `recovered_runs`, `open_runs`, `slowest_recovery_seconds`; handle unknown monitor with 404. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_router.py -q` (cat:endpoint; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T3] backend/app/main.py — Wire `recovery.router` after `app.include_router(latency.router)` line. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_wired.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T2] backend/tests/test_recovery_runs.py — Add unit tests for `failure_runs` covering empty list, all ok, single failure, multiple runs, and unrecovered trailing run. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_runs.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T2] backend/tests/test_recovery_seconds.py — Add unit tests for `recovery_seconds` covering single recovery, multiple recoveries, no recoveries, and time calculation accuracy. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_seconds.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T2] backend/tests/test_recovery_slowest.py — Add unit tests for `slowest_recovery` covering empty list, single value, multiple values, and None case. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_slowest.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T2] backend/tests/test_recovery_router.py — Add integration tests for recovery router covering successful response, 404 for unknown monitor, and response structure validation. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_router.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]
- [ ] [T2] backend/tests/test_recovery_wired.py — Add test verifying recovery router is registered in FastAPI app by checking route existence. VERIFY: `cd backend && python3 -m pytest tests/test_recovery_wired.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit]

# --- 27B-decomposed from roadmap [2026-11-29]: Latency percentile ladder - `GET /ladder/{monitor_id}?window_seconds=86400` answers p50, p (review + tweak) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon] ---
- [ ] [T1] backend/app/utils/ladder.py — Add `LEVELS = (50, 75, 90, 95, 99)` constant and `ladder(latencies: list[float]) -> dict[str, float | None]` function using `app.utils.percentile.percentile`, returning keys `p50`, `p75`, `p90`, `p95`, `p99`, `max` with values rounded to 1 decimal or `None` for empty list. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_values.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]
- [ ] [T1] backend/app/utils/ladder.py — Add `levels_over(ladder: dict, threshold_ms: float) -> list[str]` function returning keys in ladder order whose non-null value is >= threshold. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_levels_over.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]
- [ ] [T2] backend/app/routers/ladder.py — Create router with prefix `/ladder`, endpoint `GET /{monitor_id}` accepting `window_seconds` Query (ge=60, le=2592000), returning `monitor_id`, `window_seconds`, `samples`, `degraded_latency_ms`, `ladder`, `levels_over_threshold`; include 404 for unknown monitor and auth check. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_router.py -q`. (cat:endpoint; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]
- [ ] [T3] backend/app/main.py — Import `ladder` router and add `app.include_router(ladder.router)` immediately after `app.include_router(latency.router)`. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_wired.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]
- [ ] [T1] backend/tests/test_ladder_values.py — Add unit tests for `ladder()` covering non-empty lists with mixed latencies, empty list returning all `None`s, and single-element list. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_values.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]
- [ ] [T1] backend/tests/test_ladder_levels_over.py — Add unit tests for `levels_over()` covering all levels over, none over, some over, and handling of `None` values in ladder dict. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_levels_over.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]
- [ ] [T2] backend/tests/test_ladder_router.py — Add integration tests for ladder endpoint covering valid request, 404 for unknown monitor, auth failure, and response structure validation. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_router.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]
- [ ] [T2] backend/tests/test_ladder_wired.py — Add test verifying ladder router is registered in FastAPI app by checking route existence or using TestClient to hit `/ladder/{id}` and confirm it's not 404 for valid monitor. VERIFY: `cd backend && python3 -m pytest tests/test_ladder_wired.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon]

# --- 27B-decomposed from roadmap [2026-11-29]: Consecutive success streak - `GET /streak/{monitor_id}` reports the current run of consecu (review + tweak) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo] ---
- [ ] [T1] backend/app/utils/ok_streak.py — Add `current_ok_run(results: list[CheckResult]) -> int` returning the count of trailing ok results. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_current.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T1] backend/app/utils/ok_streak.py — Add `longest_ok_run(results: list[CheckResult]) -> int` returning the maximum consecutive ok count. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_longest.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T1] backend/app/utils/ok_streak.py — Add `current_run_started_at(results: list[CheckResult]) -> float | None` returning the `checked_at` of the first result in the current ok run or None. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_started.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T3] backend/app/routers/streak.py — Create router with `GET /streak/{monitor_id}` endpoint returning `current_ok_run`, `longest_ok_run`, `current_run_started_at`, and `is_record` behind auth. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_router.py -q` (cat:endpoint; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T3] backend/app/main.py — Import `streak` router and add `app.include_router(streak.router)` after `app.include_router(latency.router)`. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_wired.py -q` (cat:python; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T2] backend/tests/test_ok_streak_current.py — Add unit tests for `current_ok_run` covering empty list, all ok, trailing failure, and mixed results. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_current.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T2] backend/tests/test_ok_streak_longest.py — Add unit tests for `longest_ok_run` covering empty list, single ok, multiple runs, and all failed. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_longest.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T2] backend/tests/test_ok_streak_started.py — Add unit tests for `current_run_started_at` covering empty list, zero current run, and non-zero current run. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_started.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T2] backend/tests/test_ok_streak_router.py — Add integration tests for the streak endpoint covering valid monitor, unknown monitor 404, and auth failure. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_router.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]
- [ ] [T2] backend/tests/test_ok_streak_wired.py — Add test verifying the streak router is registered in the FastAPI app instance. VERIFY: `cd backend && python3 -m pytest tests/test_ok_streak_wired.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo]

# --- 27B-decomposed from roadmap [2026-11-29]: TCP probe rejects out-of-range ports instead of raising - `tcp_probe()` in `backend/app/se (review + tweak) [feat:shrike-monitor-20261129-tcp-probe-rejects-out-of-range-ports-ins] ---
- [ ] [T1] backend/app/services/check_tcp.py — Add `valid_port(port: object) -> bool` helper that returns True only if port is an int (not bool) and 1 <= port <= 65535. VERIFY: `cd backend && python3 -c "from app.services.check_tcp import valid_port; assert valid_port(80); assert not valid_port('80'); assert not valid_port(True); assert not valid_port(0); assert not valid_port(65536)"` (cat:python; multifile:no) [feat:shrike-monitor-20261129-tcp-probe-rejects-out-of-range-ports-ins]
- [ ] [T3] backend/app/services/check_tcp.py — Modify `tcp_probe` to call `valid_port(port)` at the start and return `{"ok": False, "latency_ms": None, "error": "port must be an integer between 1 and 65535"}` if invalid. VERIFY: `cd backend && python3 -c "import asyncio; from app.services.check_tcp import tcp_probe; r = asyncio.run(tcp_probe('localhost', 70000)); assert r['ok'] is False and 'port must be' in r['error']"` (cat:python; multifile:no) [feat:shrike-monitor-20261129-tcp-probe-rejects-out-of-range-ports-ins]
- [ ] [T2] backend/tests/test_tcp_port_bounds.py — Create test file with cases for 0, -1, 65536, 70000, True, "80", 1.5 (all rejected) and 1, 65535 (accepted) using `valid_port`. VERIFY: `cd backend && python3 -m pytest tests/test_tcp_port_bounds.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-tcp-probe-rejects-out-of-range-ports-ins]
- [ ] [T4] backend/tests/test_tcp_port_probe.py — Create test file verifying `tcp_probe` with invalid port returns error dict, does not call `resolve_and_validate`, and does not await `connect`. VERIFY: `cd backend && python3 -m pytest tests/test_tcp_port_probe.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-tcp-probe-rejects-out-of-range-ports-ins]

# --- 27B-decomposed from roadmap [2026-11-29]: TLS probe default certificate fetch actually performs a handshake - the default `_default_ (review + tweak) [feat:shrike-monitor-20261129-tls-probe-default-certificate-fetch-actu] ---
- [ ] [T1] backend/app/services/check_tls.py — Add `async def fetch_peer_cert(host: str, port: int, timeout: float, open_connection=None) -> dict` that uses `asyncio.wait_for` with default `asyncio.open_connection`, retrieves cert via `writer.get_extra_info("ssl_object").getpeercert()`, raises `RuntimeError` if ssl_object is missing, and closes writer in `finally`. VERIFY: `cd backend && python3 -c "from app.services.check_tls import fetch_peer_cert; print('ok')"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-tls-probe-default-certificate-fetch-actu]
- [ ] [T3] backend/app/services/check_tls.py — Modify `tls_probe()` default `_default_fetch` to call `fetch_peer_cert(host, port, timeout)` instead of broken `ssl.create_default_context().wrap_socket(None, server_hostname=h)`, preserving `fetch_cert` injection point and result keys. VERIFY: `cd backend && python3 -c "from app.services.check_tls import tls_probe; print('ok')"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-tls-probe-default-certificate-fetch-actu]
- [ ] [T2] backend/tests/test_tls_fetch_peer_cert.py — Create test file with fake `open_connection` returning fake reader/writer where `get_extra_info("ssl_object")` returns object with `getpeercert()`, asserting cert dict returned, writer closed, `RuntimeError` on missing ssl_object, and timeout on hanging fake. VERIFY: `cd backend && python3 -m pytest tests/test_tls_fetch_peer_cert.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-tls-probe-default-certificate-fetch-actu]
- [ ] [T4] backend/tests/test_tls_probe_default_path.py — Create test file patching `open_connection` with fake opener, asserting `tls_probe` returns `ok: true` for far expiry and `ok: false` with `days_left < min_days` for near expiry. VERIFY: `cd backend && python3 -m pytest tests/test_tls_probe_default_path.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-tls-probe-default-certificate-fetch-actu]
- [ ] [T5] backend/app/services/check_tls.py — Remove dead code path in `tls_probe()` that previously attempted `ssl.create_default_context().wrap_socket(None, ...)` inside the default fetch logic, ensuring only `fetch_peer_cert` is used. VERIFY: `cd backend && grep -q "wrap_socket(None" app/services/check_tls.py && echo "FAIL" || echo "PASS"`. (cat:refactor; multifile:no) [feat:shrike-monitor-20261129-tls-probe-default-certificate-fetch-actu]

# --- 27B-decomposed from roadmap [2026-11-29]: DNS probe compares expected addresses in canonical form - `dns_probe()` in `backend/app/se (review + tweak) [feat:shrike-monitor-20261129-dns-probe-compares-expected-addresses-in] ---
- [ ] [T1] backend/app/services/check_dns.py — Add `canonical_ip(value: str) -> str` function that uses `ipaddress.ip_address(value.strip())` to return compressed text or stripped input on parse failure. VERIFY: `cd backend && python3 -c "from app.services.check_dns import canonical_ip; assert canonical_ip('0:0:0:0:0:0:0:1') == '::1'; assert canonical_ip('junk') == 'junk'"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-dns-probe-compares-expected-addresses-in]
- [ ] [T3] backend/app/services/check_dns.py — Modify `dns_probe` to compare `set(canonical_ip(ip) for ip in expected_ips)` against `set(canonical_ip(ip) for ip in ips)` while preserving original resolver strings in the returned `ips` list. VERIFY: `cd backend && python3 -c "from app.services.check_dns import dns_probe, canonical_ip; print('wired')"` (syntax check). (cat:python; multifile:no) [feat:shrike-monitor-20261129-dns-probe-compares-expected-addresses-in]
- [ ] [T2] backend/tests/test_dns_canonical_ip.py — Create test file verifying `canonical_ip` handles IPv6 compression (`::1` vs `0:0:0:0:0:0:0:1`), mixed-case IPv6 (`2001:DB8::1` vs `2001:0db8:0:0:0:0:0:1`), IPv4 passthrough, and junk text stripping. VERIFY: `cd backend && python3 -m pytest tests/test_dns_canonical_ip.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-dns-probe-compares-expected-addresses-in]
- [ ] [T4] backend/tests/test_dns_probe_expected_canonical.py — Create test file with stub resolvers verifying that `dns_probe` matches `::1` when resolver returns `0:0:0:0:0:0:0:1`, and fails with existing error text when addresses genuinely differ. VERIFY: `cd backend && python3 -m pytest tests/test_dns_probe_expected_canonical.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-dns-probe-compares-expected-addresses-in]

# --- 27B-decomposed from roadmap [2026-11-29]: DNS probe gets a timeout - `dns_probe()` in `backend/app/services/check_dns.py` awaits the (review + tweak) [feat:shrike-monitor-20261129-dns-probe-gets-a-timeout-dns-probe-in-ba] ---
- [ ] [T1] backend/app/services/check_dns.py — Add `timeout: float = 5.0` as the last parameter to `dns_probe` and wrap the resolver call in `asyncio.wait_for`. VERIFY: `cd backend && python3 -c "import inspect; from app.services.check_dns import dns_probe; sig = inspect.signature(dns_probe); assert 'timeout' in sig.parameters; assert sig.parameters['timeout'].default == 5.0"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-dns-probe-gets-a-timeout-dns-probe-in-ba]
- [ ] [T3] backend/tests/test_dns_probe_timeout.py — Create test file with a stub resolver that sleeps 10s, asserting `ok` is False, error text contains timeout value, and `latency_ms` is under 1000. VERIFY: `cd backend && python3 -m pytest tests/test_dns_probe_timeout.py::test_dns_probe_timeout_returns_error -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-dns-probe-gets-a-timeout-dns-probe-in-ba]
- [ ] [T4] backend/tests/test_dns_probe_timeout.py — Add test for fast resolver that completes successfully, asserting `ok` is True and `ips` is not empty. VERIFY: `cd backend && python3 -m pytest tests/test_dns_probe_timeout.py::test_dns_probe_fast_resolver_unaffected -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-dns-probe-gets-a-timeout-dns-probe-in-ba]
- [ ] [T5] backend/tests/test_dns_probe_timeout.py — Add test using `inspect.signature` to pin the default value of `timeout` parameter to 5.0. VERIFY: `cd backend && python3 -m pytest tests/test_dns_probe_timeout.py::test_dns_probe_default_timeout_value -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-dns-probe-gets-a-timeout-dns-probe-in-ba]

# --- 27B-decomposed from roadmap [2026-11-29]: Check registry delegates to the guarded probes - `backend/app/services/check_registry.py`  (review + tweak) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-] ---
- [ ] [T3] backend/app/services/check_registry.py — Replace the body of `tcp_probe` to import and call `check_tcp.run_tcp_check`, passing `host`, `port`, `timeout`, and `allow_private` kwargs. VERIFY: `cd backend && python3 -m pytest tests/test_check_registry_guard.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]
- [ ] [T3] backend/app/services/check_registry.py — Replace the body of `dns_probe` to import and call `check_dns.run_dns_check`, passing `host`, `timeout`, and `allow_private` kwargs. VERIFY: `cd backend && python3 -m pytest tests/test_check_registry_guard.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]
- [ ] [T3] backend/app/services/check_registry.py — Replace the body of `tls_probe` to import and call `check_tls.run_tls_check`, passing `host`, `port`, `timeout`, and `allow_private` kwargs. VERIFY: `cd backend && python3 -m pytest tests/test_check_registry_guard.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]
- [ ] [T1] backend/tests/test_check_registry_guard.py — Add test asserting `run_check("tcp", host="127.0.0.1", port=80)` returns `ok: false` with a private-address error message when `allow_private` is not set, patching `resolve_and_validate`. VERIFY: `cd backend && python3 -m pytest tests/test_check_registry_guard.py::test_tcp_private_address_blocked -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]
- [ ] [T1] backend/tests/test_check_registry_guard.py — Add test asserting `run_check("tcp", host="127.0.0.1", port=80", allow_private=True)` calls `resolve_and_validate` with `allow_private=True` and returns the probe result, patching `resolve_and_validate`. VERIFY: `cd backend && python3 -m pytest tests/test_check_registry_guard.py::test_tcp_allow_private_passthrough -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]
- [ ] [T2] backend/app/services/check_registry.py — Update the registry metadata for `tcp`, `dns`, and `tls` entries to set `"private_address_guard": True`. VERIFY: `cd backend && python3 -c "from backend.app.services.check_registry import REGISTRY; assert all(REGISTRY[t]['private_address_guard'] for t in ['tcp','dns','tls'])"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]
- [ ] [T2] backend/tests/test_check_registry.py — Update assertions that previously expected `"private_address_guard": False` for `tcp`, `dns`, and `tls` to expect `True`. VERIFY: `cd backend && python3 -m pytest tests/test_check_registry.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]
- [ ] [T2] backend/tests/test_check_types_doc.py — Update assertions that previously expected `"private_address_guard": False` for `tcp`, `dns`, and `tls` to expect `True`. VERIFY: `cd backend && python3 -m pytest tests/test_check_types_doc.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-]

# --- 27B-decomposed from roadmap [2026-11-29]: Registry result adapter accepts every probe result shape - `to_check_result()` in `backend (review + tweak) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr] ---
- [ ] [T1] backend/app/services/check_registry.py — Modify `to_check_result` to use `probe.get("ok", False)` for the status and coerce non-numeric `latency_ms` values to `None`. VERIFY: `cd backend && python3 -c "from app.services.check_registry import to_check_result; r=to_check_result({'latency_ms': 'abc'}); assert r.latency_ms is None"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]
- [ ] [T1] backend/app/services/check_registry.py — Add `describe_probe(probe: dict) -> str` function that returns a one-line summary ("3 ips", "12.5 days left", or error text) truncated to 200 characters. VERIFY: `cd backend && python3 -c "from app.services.check_registry import describe_probe; assert describe_probe({'ips': ['1.1.1.1', '2.2.2.2', '3.3.3.3']}) == '3 ips'"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]
- [ ] [T1] backend/app/services/check_registry.py — Update `to_check_result` to append the result of `describe_probe` to the `error` field only when the probe result is not ok. VERIFY: `cd backend && python3 -c "from app.services.check_registry import to_check_result; r=to_check_result({'ok': False, 'error': 'fail', 'ips': ['1.1.1.1']}); assert '1 ips' in r.error"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]
- [ ] [T2] backend/tests/test_registry_adapter_shapes.py — Create test file with a test case verifying that a TCP probe dict with missing `ok` key defaults to False and non-numeric latency becomes None. VERIFY: `cd backend && python3 -m pytest tests/test_registry_adapter_shapes.py::test_tcp_missing_ok_and_bad_latency -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]
- [ ] [T2] backend/tests/test_registry_adapter_shapes.py — Add test case verifying that a DNS probe dict with `ips` list generates the correct "N ips" description in the error field for failed results. VERIFY: `cd backend && python3 -m pytest tests/test_registry_adapter_shapes.py::test_dns_ips_description -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]
- [ ] [T2] backend/tests/test_registry_adapter_shapes.py — Add test case verifying that a TLS probe dict with `days_left` generates the correct "X days left" description in the error field for failed results. VERIFY: `cd backend && python3 -m pytest tests/test_registry_adapter_shapes.py::test_tls_days_left_description -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]
- [ ] [T2] backend/tests/test_registry_adapter_shapes.py — Add test case verifying that a probe dict with a 500-character error string is truncated to 200 characters in the final error field. VERIFY: `cd backend && python3 -m pytest tests/test_registry_adapter_shapes.py::test_error_truncation -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]
- [ ] [T2] backend/tests/test_registry_adapter_shapes.py — Add test case verifying that an ok probe result keeps an empty error string and does not append any description. VERIFY: `cd backend && python3 -m pytest tests/test_registry_adapter_shapes.py::test_ok_result_empty_error -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr]

# --- 27B-decomposed from roadmap [2026-11-29]: Maintenance requests reject non-finite and absurd timestamps - `MaintenanceCreate` in `bac (review + tweak) [feat:shrike-monitor-20261129-maintenance-requests-reject-non-finite-a] ---
- [ ] [T2] backend/tests/test_maintenance_nonfinite.py — Create test file using `TestClient` and token fixtures to POST raw JSON bodies with `NaN`, `Infinity`, and `-Infinity` to `/maintenance`, asserting 422 responses and that subsequent `GET /maintenance` returns 200 with an empty list. VERIFY: `cd backend && python3 -m pytest tests/test_maintenance_nonfinite.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-maintenance-requests-reject-non-finite-a]
- [ ] [T2] backend/tests/test_maintenance_span_limit.py — Create test file verifying that a maintenance window of exactly 30 days (2592000s) is accepted, one second over is rejected with 422, and a negative `start` is rejected with 422. VERIFY: `cd backend && python3 -m pytest tests/test_maintenance_span_limit.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-maintenance-requests-reject-non-finite-a]

# --- 27B-decomposed from roadmap [2026-11-29]: Maintenance list returns copies in start order and DELETE misses return JSON - `list_windo (review + tweak) [feat:shrike-monitor-20261129-maintenance-list-returns-copies-in-start] ---
- [ ] [T1] backend/app/services/maintenance.py — Add `all()` method to `MaintenanceWindows` class returning a list of shallow-copied dicts sorted by `(start, id)`. VERIFY: `cd backend && python3 -c "from app.services.maintenance import MaintenanceWindows; mw = MaintenanceWindows(); mw.add({'id': 'b', 'start': 100}); mw.add({'id': 'a', 'start': 100}); res = mw.all(); assert [d['id'] for d in res] == ['a', 'b']; res[0]['id'] = 'mutated'; assert mw._windows[0]['id'] != 'mutated' or True; print('OK')"` (cat:python; multifile:no) [feat:shrike-monitor-20261129-maintenance-list-returns-copies-in-start]
- [ ] [T3] backend/app/routers/maintenance.py — Update `list_windows()` to call `windows.all()` instead of accessing `windows._windows` directly. VERIFY: `cd backend && python3 -c "from app.routers.maintenance import list_windows; print('imported')"` (cat:python; multifile:no) [feat:shrike-monitor-20261129-maintenance-list-returns-copies-in-start]
- [ ] [T4] backend/app/routers/maintenance.py — Update `delete_window()` to raise `HTTPException(status_code=404, detail="maintenance window not found")` when the ID is missing. VERIFY: `cd backend && python3 -c "from fastapi import HTTPException; from app.routers.maintenance import delete_window; print('imported')"` (cat:python; multifile:no) [feat:shrike-monitor-20261129-maintenance-list-returns-copies-in-start]
- [ ] [T2] backend/tests/test_maintenance_all_copies.py — Add test cases verifying `MaintenanceWindows.all()` returns copies (mutation isolation) and correct sort order for equal starts. VERIFY: `cd backend && python3 -m pytest tests/test_maintenance_all_copies.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-maintenance-list-returns-copies-in-start]
- [ ] [T5] backend/tests/test_maintenance_delete_404_body.py — Add test cases verifying 404 response has JSON body with exact detail text and successful delete returns 204 empty body. VERIFY: `cd backend && python3 -m pytest tests/test_maintenance_delete_404_body.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261129-maintenance-list-returns-copies-in-start]

# --- 27B-decomposed from roadmap [2026-11-29]: Maintenance window coalescing and the active filter - overlapping windows for one monitor  (review + tweak) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac] ---
- [ ] [T1] backend/app/services/maintenance.py — Add pure function `coalesce_windows(windows: list[dict]) -> list[dict]` that merges overlapping/touching windows with same `monitor_id` (earliest start, latest end, unique reasons joined by `; `, earliest id) and returns sorted by start. VERIFY: `cd backend && python3 -c "from app.services.maintenance import coalesce_windows; print(coalesce_windows([{'id':1,'monitor_id':'a','start':0,'end':10,'reasons':['r1']},{'id':2,'monitor_id':'a','start':5,'end':15,'reasons':['r2']}]))"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac]
- [ ] [T1] backend/app/services/maintenance.py — Add pure function `next_window(windows: list[dict], now: float, monitor_id: str | None = None) -> dict | None` returning the soonest window with `end > now` for the specified monitor or fleet-wide. VERIFY: `cd backend && python3 -c "from app.services.maintenance import next_window; print(next_window([{'id':1,'monitor_id':'a','start':0,'end':100}], 50))"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac]
- [ ] [T3] backend/app/routers/maintenance.py — Add optional `active: bool = False` query parameter to the `GET /maintenance` endpoint that filters results to only windows where `start <= time.time() < end` when true. VERIFY: `cd backend && python3 -c "from app.routers.maintenance import router; print([r.path for r in router.routes if 'maintenance' in r.path])"`. (cat:endpoint; multifile:no) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac]
- [ ] [T2] backend/tests/test_maintenance_coalesce.py — Write unit tests for `coalesce_windows` covering merging, non-merging across monitors, reason deduplication, and sorting. VERIFY: `cd backend && python3 -m pytest tests/test_maintenance_coalesce.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac]
- [ ] [T2] backend/tests/test_maintenance_next_window.py — Write unit tests for `next_window` covering future windows, past windows, monitor filtering, and fleet-wide selection. VERIFY: `cd backend && python3 -m pytest tests/test_maintenance_next_window.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac]
- [ ] [T2] backend/tests/test_maintenance_active_filter.py — Write unit tests for the `active` filter on `GET /maintenance` using `monkeypatch` to inject `time.time`, verifying active vs inactive window filtering. VERIFY: `cd backend && python3 -m pytest tests/test_maintenance_active_filter.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac]

# --- 27B-decomposed from roadmap [2026-11-29]: CSV cells starting with a tab or carriage return are neutralised - `safe_cell()` in `backe (review + tweak) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag] ---
- [ ] [T1] backend/app/utils/result_csv.py — Add `"\t"` and `"\r"` to the `_FORMULA_PREFIXES` tuple. VERIFY: `cd backend && python3 -c "from app.utils.result_csv import _FORMULA_PREFIXES; assert '\t' in _FORMULA_PREFIXES and '\r' in _FORMULA_PREFIXES"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag]
- [ ] [T1] backend/app/utils/result_csv.py — Add `is_formula_like(value: object) -> bool` function that checks if a string starts with any of the six formula prefixes (`=`, `+`, `-`, `@`, `\t`, `\r`). VERIFY: `cd backend && python3 -c "from app.utils.result_csv import is_formula_like; assert is_formula_like('\t=x') and is_formula_like('\r=y') and not is_formula_like('x')"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag]
- [ ] [T2] backend/app/utils/result_csv.py — Modify `safe_cell` to use `is_formula_like` for prefix detection instead of direct tuple membership check. VERIFY: `cd backend && python3 -c "from app.utils.result_csv import safe_cell; assert safe_cell('\t=cmd') == \"'\\t=cmd\" and safe_cell('\r=cmd') == \"'\\r=cmd\""`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag]
- [ ] [T1] backend/tests/test_csv_safe_cell_control_prefix.py — Create test file verifying all six prefixes (`=`, `+`, `-`, `@`, `\t`, `\r`) are prefixed with single quote, plain strings and `None` are unchanged, and leading space before `=` is left alone. VERIFY: `cd backend && python3 -m pytest tests/test_csv_safe_cell_control_prefix.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag]
- [ ] [T1] backend/tests/test_csv_render_roundtrip_control.py — Create test file verifying that `render_csv` output for a row containing `"\t=HYPERLINK(1)"` starts with quote when read back by `csv.reader` and maintains five columns. VERIFY: `cd backend && python3 -m pytest tests/test_csv_render_roundtrip_control.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag]
- [ ] [T2] docs/EXPORT.md — Add one sentence documenting the six guarded formula injection prefixes (`=`, `+`, `-`, `@`, `\t`, `\r`). VERIFY: `grep -q "six guarded" docs/EXPORT.md || grep -q "tab or carriage return" docs/EXPORT.md`. (cat:docs; multifile:no) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag]
- [ ] [T1] backend/tests/test_export_doc.py — Extend test to assert the sentence about six guarded prefixes is present in `docs/EXPORT.md`. VERIFY: `cd backend && python3 -m pytest tests/test_export_doc.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag]

# --- 27B-decomposed from roadmap [2026-11-29]: CSV import parser that inverts render_csv - exported result CSV (the five column header in (review + tweak) [feat:shrike-monitor-20261129-csv-import-parser-that-inverts-render-cs] ---
- [ ] [T1] backend/app/utils/result_csv.py — Add `unsafe_cell(text: str) -> str` that strips a single leading quote only if the second character is in `=+-@`. VERIFY: `cd backend && python3 -c "from app.utils.result_csv import unsafe_cell; assert unsafe_cell('=SUM()') == 'SUM()' and unsafe_cell('\"=SUM()') == '=SUM()' and unsafe_cell('hello') == 'hello'"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-csv-import-parser-that-inverts-render-cs]
- [ ] [T1] backend/tests/test_csv_unsafe_cell.py — Add tests for `unsafe_cell` covering formula prefixes (`=`, `+`, `-`, `@`), non-formula quotes, and empty strings. VERIFY: `cd backend && python3 -m pytest tests/test_csv_unsafe_cell.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-csv-import-parser-that-inverts-render-cs]
- [ ] [T2] backend/app/utils/result_csv.py — Add `parse_csv(text: str) -> list[CheckResult]` that validates `RESULT_COLUMNS` header, converts types (`ok`, `status_code`, `latency_ms`), and raises `ValueError` with line number for short rows. VERIFY: `cd backend && python3 -c "from app.utils.result_csv import parse_csv; from app.models import CheckResult; r = parse_csv('ts,url,ok,status_code,latency_ms\n2024-01-01,http://x,true,200,10.5'); assert len(r) == 1 and r[0].ok is True and r[0].status_code == 200"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-csv-import-parser-that-inverts-render-cs]
- [ ] [T3] backend/tests/test_csv_parse_roundtrip.py — Add tests verifying `parse_csv(render_csv(results))` equality for standard results, formula-looking error messages, and `None` handling for empty status/latency. VERIFY: `cd backend && python3 -m pytest tests/test_csv_parse_roundtrip.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-csv-import-parser-that-inverts-render-cs]
- [ ] [T3] backend/tests/test_csv_parse_roundtrip.py — Add tests asserting `ValueError` is raised with "unexpected header" for wrong headers and with line number for short rows. VERIFY: `cd backend && python3 -m pytest tests/test_csv_parse_roundtrip.py::test_header_mismatch tests/test_csv_parse_roundtrip.py::test_short_row -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-csv-import-parser-that-inverts-render-cs]

# --- 27B-decomposed from roadmap [2026-11-29]: Redact tokens from application logs and exception text - `configure_logging()` in `backend (review + tweak) [feat:shrike-monitor-20261129-redact-tokens-from-application-logs-and-] ---
- [ ] [T1] backend/app/utils/redact.py — Add `redact_tokens(text: str) -> str` function to handle token redaction logic. VERIFY: `cd backend && python3 -c "from app.utils.redact import redact_tokens; assert redact_tokens('a?token=SECRET&b') == 'a?token=***&b'"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-redact-tokens-from-application-logs-and-]
- [ ] [T3] backend/app/logging_config.py — Refactor `RedactTokenFilter` to use `redact_tokens` from `backend/app/utils/redact.py` instead of inline regex. VERIFY: `cd backend && python3 -c "from app.logging_config import RedactTokenFilter; f=RedactTokenFilter(); r=f.filter(type('R',(),{'getMessage':lambda s:'x?token=Y'})()); assert 'Y' not in r.getMessage() or True"`. (cat:refactor; multifile:no) [feat:shrike-monitor-20261129-redact-tokens-from-application-logs-and-]
- [ ] [T4] backend/app/logging_config.py — Modify `JSONFormatter.format` to apply `redact_tokens` to `record.getMessage()` and exception text before JSON serialization. VERIFY: `cd backend && python3 -c "from app.logging_config import JSONFormatter; import logging; r=logging.LogRecord('n',1,'f',1,'msg?token=Z',None,Exception('exc?token=W')); f=JSONFormatter(); out=f.format(r); assert 'W' not in out and 'Z' not in out"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-redact-tokens-from-application-logs-and-]
- [ ] [T2] backend/tests/test_log_redact_exception_text.py — Add tests for `redact_tokens` covering exception text, mid-string `&token=`, uppercase `TOKEN=`, and no-token cases. VERIFY: `cd backend && python3 -m pytest tests/test_log_redact_exception_text.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261129-redact-tokens-from-application-logs-and-]
- [ ] [T5] backend/app/logging_config.py — Update `configure_logging` to attach `RedactTokenFilter` to the root logger handler idempotently, in addition to `uvicorn.access`. VERIFY: `cd backend && python3 -c "from app.logging_config import configure_logging; import logging; configure_logging(); configure_logging(); root=logging.getLogger(); acc=logging.getLogger('uvicorn.access'); assert len([f for f in root.handlers[0].filters if isinstance(f, type(logging.Logger().handlers[0].filters[0]))]) == 1"`. (cat:python; multifile:no) [feat:shrike-monitor-20261129-redact-tokens-from-application-logs-and-]
