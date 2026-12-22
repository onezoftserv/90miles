## Why

The whole-run review (`docs/reviews/2026-12-22-whole-run-review.md`, finding 6) found that islands 3 and 4 hold the most people and events of a run and get its shortest stays: most are under 2 minutes, spent on the beach mending the raft. Nothing on the screen says that anybody is there.

## What Changes

- People keep a fire: while somebody not met yet is out of view, a wisp of smoke climbs at the edge of the view in their direction, the nearest first.
- The first two times in a run, the player remarks on it.
- Somebody who hides (El Chino) makes none. A squall or fog hides it.
- **Solo:** the same with 1 player, offline.

## Impact

`SmokeSigns` on the run HUD, one flag in `NpcData`, `smoke_sign_tuning.tres`, one line. Drawing only.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: smoke inland.
