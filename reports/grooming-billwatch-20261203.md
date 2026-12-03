# Grooming proposal — billwatch — 2026-12-03 04:00

## Current Next Steps
```
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] billwatch-backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: ________________ ERROR collecting tests/test_http_cache_etag.py ________________;ERROR tests/test_http_cache_etag.py Files to read and fix: `billwatch-backend/tests/test_http_cache_etag.py`
```

## Proposed (LLM re-evaluation — review before applying)
1. Fix collection error in `billwatch-backend/tests/test_http_cache_etag.py` by verifying imports and mocking dependencies to ensure the test suite runs without import failures.
2. Run the full `billwatch-backend` pytest suite to identify any remaining failing tests beyond the collection error and triage them for code vs. test fixes.
3. Add unit tests for `billwatch-android/app/src/main/java/com/billwatch/data/repository/BillsRepository.kt` to verify data fetching and caching logic.
4. Implement basic input validation in `billwatch-android/app/src/main/java/com/billwatch/ui/screens/AuthViewModel.kt` for login credentials before API calls.
5. Add error handling and retry logic to `billwatch-android/app/src/main/java/com/billwatch/data/api/BillWatchApi.kt` for network timeouts and 5xx responses.
