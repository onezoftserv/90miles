## Why

On the evening of 2026-12-22 the 20 runners the free plan gives were all busy for eight hours, and a pull request waited 35 minutes (median of 121 whole runs) for checks that take 13. Its jobs joined the queue in three turns: "What changed", which takes six seconds, then the unit tests and the co-op run, then "Godot headless checks", which takes six seconds more. Each turn starts at the end of the queue, so a run waited three times, 23 minutes in all. The longer a pull request waits, the likelier it is that main moves under it and it must run again: 22 runs that evening were of a pull request that had been green and then clashed with main.

## What Changes

- Every job of `ci.yml` starts at once. The unit tests and the co-op run ask by themselves whether only documents changed (`tools/ci/changed.py`), and skip their other steps if so.
- "What changed" and "Godot headless checks" go. Nothing they checked goes with them: the same tests run, for the same changes.
- `tools/ci/merge_check.py`, given a pull request's number, ends by asking GitHub about its checks, and says "merge it now" only when every job of `ci.yml` is there and green. Until now a person or a thread had to look.

## Impact

- `.github/workflows/ci.yml`, `tools/ci/changed.py` (its note), `tools/ci/merge_check.py` and the tests of both, `CLAUDE.md`.
- No game code. Nothing changes for one player or for several.
