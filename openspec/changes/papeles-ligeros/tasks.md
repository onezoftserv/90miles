## 1. The question

- [x] `tools/ci/changed.py` answers `full=true` or `full=false`; `tools/ci/test_changed.py` covers documents, the game, a move, a push and a missing base
- [x] Guard test: no game script or unit test reads the documents

## 2. The workflow

- [x] Job `changes`; the unit tests and the co-op run need its "full"; the verdict accepts a skip only with "documents only"
- [ ] A documents-only pull request goes green on the light path, and a code pull request still runs everything
