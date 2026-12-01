# Grooming proposal — billwatch — 2026-12-01 04:00

## Current Next Steps
```
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] billwatch-backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: ________________ ERROR collecting tests/test_http_cache_etag.py ________________;ERROR tests/test_http_cache_etag.py Files to read and fix: `billwatch-backend/tests/test_http_cache_etag.py`
```

## Proposed (LLM re-evaluation — review before applying)
1. Fix collection error in `billwatch-backend/tests/test_http_cache_etag.py` by resolving import or syntax issues to allow pytest to run the suite.
2. Run full `billwatch-backend` pytest suite and fix any remaining failing tests to achieve a green state.
3. Add unit tests for `digest_subject` helper function in `billwatch-backend` to verify email subject generation logic.
4. Add unit tests for `compute_years_in_office` and `compute_` helpers in `billwatch-backend` to ensure legislator stats accuracy.
5. Verify `LegislatorDetailResponse` schema updates in `billwatch-backend/app/schemas.py` align with new helper function outputs.
