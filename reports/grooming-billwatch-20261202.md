# Grooming proposal — billwatch — 2026-12-02 04:00

## Current Next Steps
```
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] billwatch-backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: ________________ ERROR collecting tests/test_http_cache_etag.py ________________;ERROR tests/test_http_cache_etag.py Files to read and fix: `billwatch-backend/tests/test_http_cache_etag.py`
```

## Proposed (LLM re-evaluation — review before applying)
1. Fix collection error in `billwatch-backend/tests/test_http_cache_etag.py` by verifying module imports and test file syntax to restore suite green status.
2. Add unit tests for `get_chamber_label` edge cases (unknown/None inputs) in `billwatch-backend` to verify recent helper implementation.
3. Implement `chamber_label` computation logic in the bill data model or service layer to utilize the new `committee_chamber_label` helper.
4. Create a basic `BillDetailViewModel` in `billwatch-android` to handle state for the existing `BillDetailScreen.kt`.
5. Add a `Makefile` target for running backend pytest suite with coverage report to streamline local verification.
