## 0. Tooling
- [x] `una-sola-cola`: a pull request's checks wait in line once, not three times (2026-12-23): every job starts at once, the unit tests and the co-op run ask by themselves whether only documents changed, and `tools/ci/merge_check.py` calls a pull request ready only when every job is green. The same tests run
