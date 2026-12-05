# Grooming proposal — test-automation-agent — 2026-12-05 04:00

## Current Next Steps
```
- [x] [EMERGENCY][T2] backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: FAILED tests/test_test_plan_actions_doc.py::test_doc_has_no_unknown_actions Files to read and fix: `backend/tests/test_test_plan_actions_doc.py` <!-- closed 2026-11-23: doc fixed in ecdaf3b4; baseline green -->
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] frontend vitest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: [31m[1m[7m FAIL [27m[22m[39m src/pages/testplaneditor-a11y.test.ts[2m > [22mTestPlanEditorPage Accessibility[2m > [22mshould have aria-live="polite" and role="status" on the validation result badge Files to read and fix: `frontend/src/pages/testplaneditor-a11y.test.ts`
```

## Proposed (LLM re-evaluation — review before applying)
1. [QUICK WIN] Consolidate duplicate CI workflow files — there are 3+ deploy workflows (deploy-backend.yml, backend-deploy.yml, fly-deploy.yml) and 4+ test workflows (node-tests.yml, python-tests.yml, test-suite.yml, tests.yml); audit each for redundancy, merge or remove stale ones to reduce CI cost and confusion.
2. [QUICK WIN] Prune stale status/roadmap docs at repo root — files like PHASE_1_COMPLETE.md, PHASE_1_SUMMARY.md, PHASE_2_GUIDE.md, PHASE_2_RELEASE.md, PHASE_2_STATUS.md, PHASE_3_COMPLETE.md, PHASE_3_GUIDE.md, DEPLOYMENT_FLY_IO_COMPLETE.md, and DEPLOYMENT_FLY_IO_GUIDE.md are likely superseded; consolidate into a single CHANGELOG or archive them to reduce onboarding noise.
3. [QUICK WIN] Remove committed keystore from version control — `android/app/keystores/specpilot.jks` should not be in the repo; add it to .gitignore, rotate the credential, and use a secrets manager or CI secret instead.
4. [MEDIUM] Audit backend Alembic migration chain for conflicts — there are two 0005 migrations (`0005_add_indexes_to_testflakestat_model.py` and `0005_add_stripe_processed_events.py`) plus a merge migration (0006); verify the head is linear, no orphaned branches exist, and `alembic upgrade head` runs cleanly from scratch.
5. [MEDIUM] Add backend API integration smoke tests — create a lightweight test file that spins up the FastAPI app with a test DB and hits the core endpoints (health check, test-plan CRUD, upload) to catch regressions that unit tests miss.
6. [LARGER] Expand frontend accessibility test coverage beyond the single `testplaneditor-a11y.test.ts` — audit key pages/components for missing ARIA attributes, keyboard navigation traps, and color-contrast issues; add targeted vitest + testing-library assertions per page.
