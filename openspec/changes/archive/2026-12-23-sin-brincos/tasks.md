## 1. The host's clock

- [x] 1.1 `HostClock`: the line's quickest state, the wait, the drawn time; tests with even, uneven, lossy and changing lines, and a host that stood still.
- [x] 1.2 `SnapshotInterpolator` carries on and tells a jump from a walk; `NetMotion` lets go of an error in a few frames; tests.

## 2. What is drawn by it

- [x] 2.1 Players: the step travels with the state; teammates and a downed or held player are drawn by the session's clock; tests.
- [x] 2.2 Creatures and companions: their place and step travel instead of `position`; a client walks them along; a patrol off its loop settles; tests over a real connection.
- [x] 2.3 `SyncPace`: 20 times a second while it changes, twice at rest; tests, one with exactly one player.

## 3. Checks

- [x] 3.1 `tools/net/bad_line.py`, `game/tests/manual/bad_line.gd` and the relay's cuts, holds, runs of losses and upload limit; the relay's own tests in CI.
- [x] 3.2 Two copies over four lines before and after (design.md); host and client run by hand.
- [x] 3.3 Import, the related tests, smoke, `openspec validate sin-brincos`; the full suite in CI.
- [x] 3.4 A second reading by somebody who did not write it: a patrol's heading and its clock at the dominoes, and the waits after a line that stood still; tests that fail without each.
