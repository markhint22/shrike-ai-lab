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

# --- 27B-decomposed from roadmap [2026-11-28]: Result status mix - `GET /status-mix/{monitor_id}?window_seconds=86400` counts a monitor's (review + tweak) [feat:shrike-monitor-20261128-result-status-mix-get-status-mix-monitor] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Fleet summary by monitor type - `GET /type-summary` counts monitors per type (`http`, `hea (review + tweak) [feat:shrike-monitor-20261129-fleet-summary-by-monitor-type-get-type-s] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Stored data span - `GET /data-span/{monitor_id}` tells an operator how much history the st (review + tweak) [feat:shrike-monitor-20261129-stored-data-span-get-data-span-monitor-i] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Recovery speed report - `GET /recovery/{monitor_id}` reports how many checks a monitor nee (review + tweak) [feat:shrike-monitor-20261129-recovery-speed-report-get-recovery-monit] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Latency percentile ladder - `GET /ladder/{monitor_id}?window_seconds=86400` answers p50, p (review + tweak) [feat:shrike-monitor-20261129-latency-percentile-ladder-get-ladder-mon] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Consecutive success streak - `GET /streak/{monitor_id}` reports the current run of consecu (review + tweak) [feat:shrike-monitor-20261129-consecutive-success-streak-get-streak-mo] ---

# --- 27B-decomposed from roadmap [2026-11-29]: TCP probe rejects out-of-range ports instead of raising - `tcp_probe()` in `backend/app/se (review + tweak) [feat:shrike-monitor-20261129-tcp-probe-rejects-out-of-range-ports-ins] ---

# --- 27B-decomposed from roadmap [2026-11-29]: TLS probe default certificate fetch actually performs a handshake - the default `_default_ (review + tweak) [feat:shrike-monitor-20261129-tls-probe-default-certificate-fetch-actu] ---

# --- 27B-decomposed from roadmap [2026-11-29]: DNS probe compares expected addresses in canonical form - `dns_probe()` in `backend/app/se (review + tweak) [feat:shrike-monitor-20261129-dns-probe-compares-expected-addresses-in] ---

# --- 27B-decomposed from roadmap [2026-11-29]: DNS probe gets a timeout - `dns_probe()` in `backend/app/services/check_dns.py` awaits the (review + tweak) [feat:shrike-monitor-20261129-dns-probe-gets-a-timeout-dns-probe-in-ba] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Check registry delegates to the guarded probes - `backend/app/services/check_registry.py`  (review + tweak) [feat:shrike-monitor-20261129-check-registry-delegates-to-the-guarded-] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Registry result adapter accepts every probe result shape - `to_check_result()` in `backend (review + tweak) [feat:shrike-monitor-20261129-registry-result-adapter-accepts-every-pr] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Maintenance requests reject non-finite and absurd timestamps - `MaintenanceCreate` in `bac (review + tweak) [feat:shrike-monitor-20261129-maintenance-requests-reject-non-finite-a] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Maintenance list returns copies in start order and DELETE misses return JSON - `list_windo (review + tweak) [feat:shrike-monitor-20261129-maintenance-list-returns-copies-in-start] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Maintenance window coalescing and the active filter - overlapping windows for one monitor  (review + tweak) [feat:shrike-monitor-20261129-maintenance-window-coalescing-and-the-ac] ---

# --- 27B-decomposed from roadmap [2026-11-29]: CSV cells starting with a tab or carriage return are neutralised - `safe_cell()` in `backe (review + tweak) [feat:shrike-monitor-20261129-csv-cells-starting-with-a-tab-or-carriag] ---

# --- 27B-decomposed from roadmap [2026-11-29]: CSV import parser that inverts render_csv - exported result CSV (the five column header in (review + tweak) [feat:shrike-monitor-20261129-csv-import-parser-that-inverts-render-cs] ---

# --- 27B-decomposed from roadmap [2026-11-29]: Redact tokens from application logs and exception text - `configure_logging()` in `backend (review + tweak) [feat:shrike-monitor-20261129-redact-tokens-from-application-logs-and-] ---

# --- 27B-decomposed from roadmap [2026-12-02]: Remove the duplicated Notifier constructor stub and docstring - `Notifier` in `backend/app (review + tweak) [feat:shrike-monitor-20261202-remove-the-duplicated-notifier-construct] ---

# --- 27B-decomposed from roadmap [2026-12-02]: Human friendly durations in numeric environment settings - `SCHEDULER_TICK_SECONDS` and `N (review + tweak) [feat:shrike-monitor-20261202-human-friendly-durations-in-numeric-envi] ---

# --- 27B-decomposed from roadmap [2026-12-03]: Startup configuration warnings helper - risky but legal settings combinations produce no h (review + tweak) [feat:shrike-monitor-20261203-startup-configuration-warnings-helper-ri] ---
- [ ] [T3] backend/tests/test_configuration_doc.py — Extend test to read `docs/CONFIGURATION.md` and assert that the prefix of every message returned by `config_warnings` for a fully risky `Settings` instance appears in the doc content. VERIFY: `cd backend && python3 -m pytest tests/test_configuration_doc.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-startup-configuration-warnings-helper-ri]

# --- 27B-decomposed from roadmap [2026-12-03]: Monitor URL normalisation and duplicate target finder - two monitors can point at the same (review + tweak) [feat:shrike-monitor-20261203-monitor-url-normalisation-and-duplicate-] ---
- [ ] [T1] backend/app/utils/url_normalize.py — Add `normalize_url(url: str) -> str` that lower-cases scheme/host, strips default ports (80/443), removes trailing dot from host, drops fragment, normalizes empty path to `/`, and returns input unchanged if unparseable. VERIFY: `cd backend && python3 -c "from app.utils.url_normalize import normalize_url; assert normalize_url('HTTP://Example.COM:80/') == 'http://example.com/'; assert normalize_url('https://foo.com:443/x') == 'https://foo.com/x'; assert normalize_url('not a url') == 'not a url'"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-monitor-url-normalisation-and-duplicate-]
- [ ] [T2] backend/tests/test_url_normalize.py — Add unit tests for `normalize_url` covering mixed-case host, explicit default ports, trailing dot removal, fragment stripping, empty path normalization, and unparseable input passthrough. VERIFY: `cd backend && python3 -m pytest tests/test_url_normalize.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-monitor-url-normalisation-and-duplicate-]
- [ ] [T3] backend/app/utils/url_normalize.py — Add `find_duplicate_targets(monitors: list[Monitor]) -> list[list[str]]` that groups monitor IDs by normalized URL, excludes heartbeat monitors and empty URLs, and returns sorted groups of IDs (size >= 2). VERIFY: `cd backend && python3 -c "from app.models import Monitor; from app.utils.url_normalize import find_duplicate_targets; ms=[Monitor(id='a',url='http://x.com',type='http'),Monitor(id='b',url='HTTP://X.COM:80/',type='http'),Monitor(id='c',url='',type='heartbeat')]; assert find_duplicate_targets(ms)==[['a','b']]"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-monitor-url-normalisation-and-duplicate-]
- [ ] [T4] backend/tests/test_url_duplicate_targets.py — Add unit tests for `find_duplicate_targets` verifying grouping of mixed-case/variant URLs, exclusion of heartbeat monitors, handling of empty URLs, and correct sorting of IDs and groups. VERIFY: `cd backend && python3 -m pytest tests/test_url_duplicate_targets.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-monitor-url-normalisation-and-duplicate-]

# --- 27B-decomposed from roadmap [2026-12-03]: Probe retry policy helper - a single failed HTTP probe is reported as failure immediately  (review + tweak) [feat:shrike-monitor-20261203-probe-retry-policy-helper-a-single-faile] ---
- [ ] [T1] backend/app/services/probe_retry.py — Add `async def probe_with_retries(run, attempts: int = 2, sleep=None, delay_for=None) -> tuple[CheckResult, int]` that clamps attempts to 1..5, executes `run`, returns first ok or last fail with attempt count, and sleeps via injected `sleep` using `delay_for` (defaulting to `calculate_backoff_delay`). VERIFY: `cd backend && python3 -c "from app.services.probe_retry import probe_with_retries; print('ok')"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-probe-retry-policy-helper-a-single-faile]
- [ ] [T2] backend/tests/test_probe_retry_basic.py — Add tests verifying that a first-try ok uses 1 attempt and never sleeps, fail-then-ok returns ok with 2 attempts, and all-fail returns the last error with the clamped attempt count. VERIFY: `cd backend && python3 -m pytest tests/test_probe_retry_basic.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-probe-retry-policy-helper-a-single-faile]
- [ ] [T2] backend/tests/test_probe_retry_delays.py — Add tests verifying that recorded sleep values follow the backoff table, attempts 0 and 99 clamp to 1 and 5 respectively, and exceptions from `run` propagate unchanged. VERIFY: `cd backend && python3 -m pytest tests/test_probe_retry_delays.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-probe-retry-policy-helper-a-single-faile]
- [ ] [T3] docs/CHECK_TYPES.md — Add a `## Retries` section naming the `probe_with_retries` helper and its 1..5 clamp behavior. VERIFY: `grep -q "## Retries" docs/CHECK_TYPES.md && grep -q "probe_with_retries" docs/CHECK_TYPES.md`. (cat:docs; multifile:no) [feat:shrike-monitor-20261203-probe-retry-policy-helper-a-single-faile]
- [ ] [T2] backend/tests/test_check_types_doc.py — Extend the test file to assert that the `## Retries` section heading exists in `docs/CHECK_TYPES.md`. VERIFY: `cd backend && python3 -m pytest tests/test_check_types_doc.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-probe-retry-policy-helper-a-single-faile]

# --- 27B-decomposed from roadmap [2026-12-03]: Redirect chain summary helper - the HTTP prober does not follow redirects (httpx default)  (review + tweak) [feat:shrike-monitor-20261203-redirect-chain-summary-helper-the-http-p] ---
- [ ] [T1] backend/app/utils/redirects.py — Add `is_redirect_status(code: int) -> bool` returning True for 301, 302, 303, 307, 308 and False otherwise. VERIFY: `cd backend && python3 -c "from app.utils.redirects import is_redirect_status; assert is_redirect_status(301) and not is_redirect_status(300)"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-redirect-chain-summary-helper-the-http-p]
- [ ] [T1] backend/app/utils/redirects.py — Add `summarize_redirects(hops: list[tuple[int, str]], max_hops: int = 5) -> dict` calculating `hop_count`, `final_url`, `loop`, `too_many`, `https_downgrade`, and `statuses`. VERIFY: `cd backend && python3 -c "from app.utils.redirects import summarize_redirects; r=summarize_redirects([(301,'http://a.com')]); assert r['hop_count']==1 and r['final_url']=='http://a.com'"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-redirect-chain-summary-helper-the-http-p]
- [ ] [T2] backend/tests/test_redirects_status.py — Create test file verifying `is_redirect_status` returns True for 301, 302, 303, 307, 308 and False for 300, 304, 200, 399. VERIFY: `cd backend && python3 -m pytest tests/test_redirects_status.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-redirect-chain-summary-helper-the-http-p]
- [ ] [T2] backend/tests/test_redirects_summary.py — Create test file verifying `summarize_redirects` handles empty hops, single hop, loop detection, max_hops boundary (5 vs 6), https downgrade, and relative location preservation. VERIFY: `cd backend && python3 -m pytest tests/test_redirects_summary.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-redirect-chain-summary-helper-the-http-p]

# --- 27B-decomposed from roadmap [2026-12-03]: Quiet hours alert rule helper - the notifier has no notion of a time of day when low sever (review + tweak) [feat:shrike-monitor-20261203-quiet-hours-alert-rule-helper-the-notifi] ---
- [ ] [T1] backend/app/utils/quiet_hours.py — Add `parse_hhmm(text: str) -> int | None` returning minutes after midnight for valid `HH:MM` strings (00:00-23:59) and `None` for invalid input. VERIFY: `cd backend && python3 -c "from app.utils.quiet_hours import parse_hhmm; assert parse_hhmm('12:30') == 750; assert parse_hhmm('24:00') is None; assert parse_hhmm('abc') is None"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-quiet-hours-alert-rule-helper-the-notifi]
- [ ] [T1] backend/app/utils/quiet_hours.py — Add `in_quiet_hours(now: float, start: str, end: str) -> bool` handling UTC time, midnight wrap-around (e.g., 22:00-06:00), inclusive start, exclusive end, and treating equal start/end or invalid text as `False`. VERIFY: `cd backend && python3 -c "from app.utils.quiet_hours import in_quiet_hours; import time; t = time.mktime((2023,1,1,23,0,0,0,0,0)); assert in_quiet_hours(t, '22:00', '06:00') is True; assert in_quiet_hours(t, '06:00', '22:00') is False; assert in_quiet_hours(t, '12:00', '12:00') is False"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-quiet-hours-alert-rule-helper-the-notifi]
- [ ] [T1] backend/app/utils/quiet_hours.py — Add `should_hold(priority: str, now: float, start: str, end: str) -> bool` that returns `True` only if priority is 'low' or 'default' AND `in_quiet_hours` is true; returns `False` for 'high', 'urgent', or invalid priorities. VERIFY: `cd backend && python3 -c "from app.utils.quiet_hours import should_hold; import time; t = time.mktime((2023,1,1,23,0,0,0,0,0)); assert should_hold('low', t, '22:00', '06:00') is True; assert should_hold('high', t, '22:00', '06:00') is False; assert should_hold('default', t, '06:00', '22:00') is False"`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-quiet-hours-alert-rule-helper-the-notifi]
- [ ] [T2] backend/tests/test_quiet_hours_parse.py — Add unit tests for `parse_hhmm` covering valid times, boundary values (00:00, 23:59), and invalid formats (out of range, non-numeric, wrong length). VERIFY: `cd backend && python3 -m pytest tests/test_quiet_hours_parse.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-quiet-hours-alert-rule-helper-the-notifi]
- [ ] [T2] backend/tests/test_quiet_hours_window.py — Add unit tests for `in_quiet_hours` covering standard windows, wrap-around windows, boundary inclusivity/exclusivity, equal bounds, and invalid inputs. VERIFY: `cd backend && python3 -m pytest tests/test_quiet_hours_window.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-quiet-hours-alert-rule-helper-the-notifi]
- [ ] [T2] backend/tests/test_quiet_hours_hold.py — Add unit tests for `should_hold` verifying that low/default priorities are held during quiet hours, high/urgent are never held, and behavior outside quiet hours. VERIFY: `cd backend && python3 -m pytest tests/test_quiet_hours_hold.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-quiet-hours-alert-rule-helper-the-notifi]

# --- 27B-decomposed from roadmap [2026-12-03]: Escalation ladder helper - an incident that stays down only ever produces one alert. Stage (review + tweak) [feat:shrike-monitor-20261203-escalation-ladder-helper-an-incident-tha] ---
- [ ] [T1] backend/app/utils/escalation.py — Add `DEFAULT_LADDER` constant and `escalation_level` function returning the index of the highest reached step or -1 for negative input. VERIFY: `cd backend && python3 -m pytest tests/test_escalation_level.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-escalation-ladder-helper-an-incident-tha]
- [ ] [T1] backend/app/utils/escalation.py — Add `due_escalations` function returning a list of `(index, priority)` tuples for steps above `already_sent` that have been reached. VERIFY: `cd backend && python3 -m pytest tests/test_escalation_due.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-escalation-ladder-helper-an-incident-tha]
- [ ] [T1] backend/app/utils/escalation.py — Add `validate_ladder` function returning a list of error strings for invalid ladder configurations (non-zero start, non-increasing seconds, unknown priorities). VERIFY: `cd backend && python3 -m pytest tests/test_escalation_validate.py -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261203-escalation-ladder-helper-an-incident-tha]
- [ ] [T2] backend/tests/test_escalation_level.py — Add unit tests verifying `escalation_level` returns correct indices for boundary values, negative inputs, and custom ladders. VERIFY: `cd backend && python3 -m pytest tests/test_escalation_level.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-escalation-ladder-helper-an-incident-tha]
- [ ] [T2] backend/tests/test_escalation_due.py — Add unit tests verifying `due_escalations` correctly filters steps based on `already_sent` and returns them in order. VERIFY: `cd backend && python3 -m pytest tests/test_escalation_due.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-escalation-ladder-helper-an-incident-tha]
- [ ] [T2] backend/tests/test_escalation_validate.py — Add unit tests verifying `validate_ladder` detects all specified validation errors and returns empty list for valid ladders. VERIFY: `cd backend && python3 -m pytest tests/test_escalation_validate.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261203-escalation-ladder-helper-an-incident-tha]

# --- 27B-decomposed from roadmap [2026-12-04]: Optional hourly alert budget in the notifier - during a flapping storm the notifier publis (review + tweak) [feat:shrike-monitor-20261204-optional-hourly-alert-budget-in-the-noti] ---
- [ ] [T1] backend/app/utils/alert_budget.py — Add `AlertBudget` class with `__init__(max_per_hour: int, clock)`, `allow() -> bool`, `remaining() -> int`, and `reset() -> None` implementing a sliding one-hour window that clamps `max_per_hour < 1` to 1. VERIFY: `cd backend && python3 -c "from app.utils.alert_budget import AlertBudget; b=AlertBudget(2, lambda: 0); assert b.allow(); assert b.allow(); assert not b.allow(); assert b.remaining()==0; b.reset(); assert b.allow()"`. (cat:python; multifile:no) [feat:shrike-monitor-20261204-optional-hourly-alert-budget-in-the-noti]
- [ ] [T2] backend/app/services/notifier.py — Add optional `budget: AlertBudget | None = None` argument to `Notifier.__init__`, store it, and modify `notify_transition` to check `budget.allow()` before publishing, returning `False` with a warning log if denied, ensuring dedup hits do not consume budget. VERIFY: `cd backend && python3 -c "from app.services.notifier import Notifier; n=Notifier(); assert hasattr(n, 'budget') and n.budget is None"`. (cat:python; multifile:no) [feat:shrike-monitor-20261204-optional-hourly-alert-budget-in-the-noti]
- [ ] [T3] backend/app/services/notifier.py — Ensure `notify_transition` only calls `budget.allow()` immediately before a real publish attempt, not on dedup hits, and logs exactly one warning when budget is exhausted. VERIFY: `cd backend && python3 -m pytest tests/test_notifier_budget.py::test_dedup_does_not_consume_budget -q`. (cat:python; multifile:no) [feat:shrike-monitor-20261204-optional-hourly-alert-budget-in-the-noti]
- [ ] [T1] backend/tests/test_alert_budget.py — Add unit tests for `AlertBudget` covering window sliding, clamping of `max_per_hour` to 1, and `reset()` behavior. VERIFY: `cd backend && python3 -m pytest tests/test_alert_budget.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261204-optional-hourly-alert-budget-in-the-noti]
- [ ] [T1] backend/tests/test_notifier_budget.py — Add unit tests for `Notifier` with `AlertBudget` verifying that the third alert is refused with budget 2, dedup hits do not consume budget, and `None` budget allows unlimited alerts. VERIFY: `cd backend && python3 -m pytest tests/test_notifier_budget.py -q`. (cat:test; multifile:no) [feat:shrike-monitor-20261204-optional-hourly-alert-budget-in-the-noti]

# --- 27B-decomposed from roadmap [2026-12-04]: Error text classifier for failed checks - failure messages are free text (`TimeoutError`,  (review + tweak) [feat:shrike-monitor-20261204-error-text-classifier-for-failed-checks-] ---
- [ ] [T1] backend/app/utils/error_class.py — Add `ERROR_CLASSES` tuple and `classify_error` function with case-insensitive keyword matching for timeout, dns, refused, tls, blocked, body, other. VERIFY: `cd backend && python3 -c "from app.utils.error_class import classify_error; assert classify_error('TimeoutError') == 'timeout'; assert classify_error(None) is None"` (cat:python; multifile:no) [feat:shrike-monitor-20261204-error-text-classifier-for-failed-checks-]
- [ ] [T2] backend/tests/test_error_class.py — Create test file with table-driven tests for `classify_error` covering all 7 classes, `None` input, and empty string. VERIFY: `cd backend && python3 -m pytest tests/test_error_class.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-error-text-classifier-for-failed-checks-]
- [ ] [T2] backend/tests/test_error_class.py — Add test cases using `probe()` from `backend/app/services/checker.py` with stub `fetch` raising `TimeoutError`, `ConnectionRefusedError`, and returning blocked dict to verify classification of real error strings. VERIFY: `cd backend && python3 -m pytest tests/test_error_class.py::test_probe_timeout -q && python3 -m pytest tests/test_error_class.py::test_probe_refused -q && python3 -m pytest tests/test_error_class.py::test_probe_blocked -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-error-text-classifier-for-failed-checks-]
- [ ] [T1] docs/FAILURES.md — Add `## Error classes` section listing the seven values from `ERROR_CLASSES`. VERIFY: `grep -q "## Error classes" docs/FAILURES.md && grep -q "timeout" docs/FAILURES.md && grep -q "dns" docs/FAILURES.md && grep -q "refused" docs/FAILURES.md && grep -q "tls" docs/FAILURES.md && grep -q "blocked" docs/FAILURES.md && grep -q "body" docs/FAILURES.md && grep -q "other" docs/FAILURES.md` (cat:docs; multifile:no) [feat:shrike-monitor-20261204-error-text-classifier-for-failed-checks-]
- [ ] [T2] backend/tests/test_failures_doc.py — Extend test to assert every value in `ERROR_CLASSES` is present in `docs/FAILURES.md`. VERIFY: `cd backend && python3 -m pytest tests/test_failures_doc.py -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-error-text-classifier-for-failed-checks-]

# --- 27B-decomposed from roadmap [2026-12-04]: MonitorCreate boundary table tests - the field limits in `MonitorCreate` (`backend/app/sch (review + tweak) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f] ---
- [ ] [T1] backend/tests/test_monitor_create_bounds.py — Add parametrised tests for `interval_seconds` boundaries (29, 30, 86400, 86401) asserting status codes and field names in 422 details. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_bounds.py::test_interval_seconds_bounds -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
- [ ] [T1] backend/tests/test_monitor_create_bounds.py — Add parametrised tests for `grace_seconds` boundaries (-1, 0, 86400, 86401) asserting status codes and field names in 422 details. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_bounds.py::test_grace_seconds_bounds -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
- [ ] [T1] backend/tests/test_monitor_create_bounds.py — Add parametrised tests for `degraded_latency_ms` boundaries (-1, 0, 600000, 600001) asserting status codes and field names in 422 details. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_bounds.py::test_degraded_latency_ms_bounds -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
- [ ] [T1] backend/tests/test_monitor_create_bounds.py — Add parametrised tests for `timeout_seconds` boundaries (0.9, 1, 60, 60.1) asserting status codes and field names in 422 details. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_bounds.py::test_timeout_seconds_bounds -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
- [ ] [T1] backend/tests/test_monitor_create_text_bounds.py — Add parametrised tests for `name` length (80, 81), disallowed characters (`#`, `/`), and spaces-only strings asserting status codes and field names in 422 details. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_text_bounds.py::test_name_bounds -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
- [ ] [T1] backend/tests/test_monitor_create_text_bounds.py — Add parametrised tests for `url` length (2048, 2049) with valid hosts asserting status codes and field names in 422 details. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_text_bounds.py::test_url_bounds -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
- [ ] [T1] backend/tests/test_monitor_create_text_bounds.py — Add parametrised tests for `body_contains` length (200, 201) and `token` length (256, 257) asserting status codes and field names in 422 details. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_text_bounds.py::test_body_and_token_bounds -q` (cat:test; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
- [ ] [T3] backend/app/schemas.py — Verify and fix `MonitorCreate` field constraints to match the tested boundaries if any test fails, ensuring `ge`, `le`, `max_length`, and regex patterns are correctly applied. VERIFY: `cd backend && python3 -m pytest tests/test_monitor_create_bounds.py tests/test_monitor_create_text_bounds.py -q` (cat:schema; multifile:no) [feat:shrike-monitor-20261204-monitorcreate-boundary-table-tests-the-f]
