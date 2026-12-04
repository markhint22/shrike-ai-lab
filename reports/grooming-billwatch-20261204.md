# Grooming proposal — billwatch — 2026-12-04 04:00

## Current Next Steps
```
- [x] (already-satisfied in code, implement-verified) [EMERGENCY][T2] billwatch-backend pytest suite is RED — TRIAGE then FIX: decide whether the CODE is wrong (fix the code) or the TEST is stale/flaky (fix or update the test), then get the whole suite green. Failing: ________________ ERROR collecting tests/test_http_cache_etag.py ________________;ERROR tests/test_http_cache_etag.py Files to read and fix: `billwatch-backend/tests/test_http_cache_etag.py`
```

## Proposed (LLM re-evaluation — review before applying)
1. Fix collection error in `billwatch-backend/tests/test_http_cache_etag.py` by verifying file existence and import paths, then run `pytest tests/test_http_cache_etag.py -v` to isolate specific assertion failures.
2. Update or fix the failing assertions in `billwatch-backend/tests/test_http_cache_etag.py` based on the output from step 1, ensuring the HTTP cache ETag logic matches current backend behavior.
3. Run the full `billwatch-backend` pytest suite (`pytest`) to confirm all tests are green and no regressions were introduced by the ETag fix.
4. Add a unit test for the `highlight` prop in `UnifiedBillCard.vue` to verify that search query terms are correctly wrapped in highlight tags within the component's render output.
5. Create a smoke test for the Android `BillsRepository.kt` to ensure the API client correctly parses the `Bill` model from a mocked JSON response.
