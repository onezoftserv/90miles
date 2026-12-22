## Why

When a raft breaks, two riders cling to its inner tubes and tire at half the rate (`el-salvavidas`). Nobody can see who: they are drawn like any swimmer, and only the host knows.

## What Changes

- The crossing's play state carries who clings, so every peer knows, a late joiner too.
- Whoever clings is drawn in an inner tube, its far side behind the body and its near side over the chest. So is a swimmer with an inner tube of their own in hand.
- **Solo:** the lone player sees themself in the tube, offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: ADDED "Who clings, on every peer".
- `art-pass`: ADDED "A swimmer in a tube".

## Impact

`crossing.gd` (one key of the play state), `player_look`, one drawn piece (`swim_tube.png`, a new "tube" kind of `tools/art/fx.py`). No rule changes.
