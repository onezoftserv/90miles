## Why

A four-player bot run (careful policy, seeds 2, 12 and 22 in one process) stays 52 minutes on the storm key with a mended raft and then dies of thirst. Each bot goes to the family's bed for itself. A day in it costs the friends at the raft a day of thirst and hunger, then it is their turn, and the four are never ready together.

## What Changes

- **The party goes to the bed together or not at all.** A careful bot lies down only when no friend would stand waiting for it.
- **A hit in the bed is followed by a pause.** The bot leaves the bed alone for 30 s instead of lying down again within a second.
- Nothing in the game changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `build-verification`: a new requirement for the run bot.

## Impact

- `tests/helpers/run_bot.gd`; `tests/unit/test_todos_a_la_cama.gd`.
- Balance tables can still be compared. Careful policy, main 30935b311, same seeds with the old and the new rule: four players, seeds 1-30: 15 wins both ways, 3 runs differ, 60 and 65 players alive at the end. One player, seeds 1-40: every run is the same, 30 wins.
