## Why

Once the unit tests use every core (2026-12-22), the four-player co-op run is the longest check: 13 minutes on every pull request, nearly all of it game time that passes while a raft is built or a sea is crossed.

It was also starving itself. A headless program draws frames as fast as its core allows, so its four programs kept all four cores of the runner busy (97%) while the game needed under a third of them. The slow-runner failures on record (frames of 1 to 3 s, presses that never arrived) happened in that state.

## What Changes

- The run's four programs draw 60 frames a game second, as players do, instead of as many as fit.
- `--speed=X` plays X game seconds a real second in the very same steps of 1/60 s, and CI plays at 2.
- The run's own pauses count simulated game time, so a slow machine gets the game time it was promised, and a time limit is over only once it has passed in game time and in real time.

## Impact

- `game/tests/manual/coop_full_run.gd`, `.github/workflows/ci.yml`. No game code.
