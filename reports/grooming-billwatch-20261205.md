# Grooming proposal — billwatch — 2026-12-05 04:00

## Current Next Steps
```
- [ ] [EMERGENCY][T2] billwatch-web vitest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: [31m[1m[7m FAIL [27m[22m[39m src/__tests__/UnifiedBillCardAccessibility.test.ts[2m > [22mUnifiedBillCard Accessibility[2m > [22mshould have focus ring classes on the root div Files to read and fix: `billwatch-web/src/__tests__/UnifiedBillCardAccessibility.test.ts`
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] billwatch-backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: ________________ ERROR collecting tests/test_http_cache_etag.py ________________;ERROR tests/test_http_cache_etag.py Files to read and fix: `billwatch-backend/tests/test_http_cache_etag.py`
```

## Proposed (LLM re-evaluation — review before applying)
1. [T2] Fix the failing vitest test `UnifiedBillCardAccessibility.test.ts` — triage whether the component is missing focus-ring classes or the test assertion is stale, then update code or test to get it green. File: `billwatch-web/src/__tests__/UnifiedBillCardAccessibility.test.ts`
2. [T3] Audit and deduplicate GitHub Actions workflows — there are 17+ workflow files with overlapping concerns (e.g., multiple deploy, test, and security workflows); consolidate into a minimal set to reduce CI noise and maintenance burden. Files: `.github/workflows/*.yml`
3. [T3] Add a `vitest.config.ts` or verify existing vitest config in `billwatch-web` includes proper coverage thresholds and path aliases so the test suite runs reliably in CI. File: `billwatch-web/vitest.config.ts` (or equivalent)
4. [T3] Create a shared API client or request utility in `billwatch-web` to centralize fetch/axios configuration, error handling, and auth headers — check if one exists and wire it into the bills store and any remaining ad-hoc fetch calls. Files: `billwatch-web/src/stores/`, `billwatch-web/src/lib/` or `src/api/`
5. [T3] Add input validation and rate-limiting middleware to the backend API endpoints — review existing FastAPI/Flask routes for missing request-body validation (e.g., Pydantic models on POST/PUT) and ensure a 422 response is returned on bad input. Files: `billwatch-backend/` route/endpoint modules
