## 2. Project skeleton
- [x] A last check before a merge (2026-12-22): `tools/ci/merge_check.py` merges a green pull request with the main of now in a scratch checkout and runs the import, the smoke run, the tool tests and the unit tests either side changed, so two pull requests that are each green alone no longer break main together (#370 and #377 did)
