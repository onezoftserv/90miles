## Why

A review of a crossing's start and end found two faults:

- A player seized by the crocodile who leaves by a route is still held at sea: the crocodile jumps out to their board and finishes its bite there.
- After a death at sea the crossing goes on behind the summary, and its end fades the screen to black over it.

## What Changes

- **An island does not count whoever rides a crossing** (`CreatureWorld.players()`), so its creatures let go of them, and raids and packs stop going for them.
- **A crossing that ends after its run is over covers nothing.**
- **Solo:** the same for one player offline. Co-op: the host decides who the creatures see; the fade is each peer's own screen.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: added "A creature of the island lets go of a rider".
- `ui-shell`: "Fade at the run's end".

## Impact

- `scripts/ai/creature_world.gd`, `scenes/shell/game_shell.gd`.
- Tests: `tests/unit/test_el_cocodrilo_se_queda.gd`.
