## Why

A pull request that only archives merged OpenSpec changes or edits the docs waits for the whole suite: 24 to 39 minutes and about 80 minutes of runners (2026-12-22), to test code it cannot have changed. About one pull request in six is documents only, and while one runs it takes runners from the others.

## What Changes

- CI first asks what a pull request changed (`tools/ci/changed.py`). When every changed file is a document (under `docs/` or `openspec/`, or a Markdown file at the top of the repository), the unit tests and the co-op run are skipped. The import, the smoke run and the tool tests still run.
- The verdict ("Godot headless checks") accepts skipped unit tests only when that question was answered and the answer was "documents only".
- A push to `main` always runs everything.

## Impact

- `.github/workflows/ci.yml`, `tools/ci/changed.py`, `tools/ci/test_changed.py`.
- No game code.
