# Grooming proposal — billwatch — 2026-11-29 04:00

## Current Next Steps
```
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] billwatch-backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: ________________ ERROR collecting tests/test_http_cache_etag.py ________________;ERROR tests/test_http_cache_etag.py Files to read and fix: `billwatch-backend/tests/test_http_cache_etag.py`
```

## Proposed (LLM re-evaluation — review before applying)
1. Fix `billwatch-backend/tests/test_http_cache_etag.py` collection error by verifying the imported module exists and correcting the test import path or mocking strategy.
2. Add unit tests for `billwatch-android/app/src/main/java/com/billwatch/data/repository/BillsRepository.kt` to cover basic CRUD operations and error handling.
3. Implement a `formatDate` utility function in `billwatch-android/app/src/main/java/com/billwatch/util/DateUtils.kt` with corresponding unit tests for ISO 8601 parsing.
