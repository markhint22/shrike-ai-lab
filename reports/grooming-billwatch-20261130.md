# Grooming proposal — billwatch — 2026-11-30 04:01

## Current Next Steps
```
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] billwatch-backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: ________________ ERROR collecting tests/test_http_cache_etag.py ________________;ERROR tests/test_http_cache_etag.py Files to read and fix: `billwatch-backend/tests/test_http_cache_etag.py`
```

## Proposed (LLM re-evaluation — review before applying)
1. Fix collection error in `billwatch-backend/tests/test_http_cache_etag.py` by verifying file existence and correcting import paths or module structure to resolve the pytest RED state.
2. Verify that `app/utils/state_names.py` is correctly imported and utilized in `LegislatorResponse` serialization logic to ensure the `state_name` computed field functions as intended.
3. Add unit tests for the `split_csv` helper function in `app/utils/` to validate edge cases such as empty strings, single values, and multi-value CSVs.
4. Refactor `find_matching_bills` to isolate the CSV parsing logic into a dedicated utility function, reducing coupling and improving testability of the matching algorithm.
5. Create a lightweight integration test for the `state_name` computation to verify that `LegislatorResponse` correctly maps state codes to full names using the new utility.
