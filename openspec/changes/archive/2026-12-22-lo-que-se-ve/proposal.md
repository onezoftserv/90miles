## Why

Playing island 1 as somebody new, the drawing said one thing and the rules another, twice. The player stood under the back of the hut's roof, hidden by it, was told "find a roof" and got sunstroke. Later they stood touching the raft they were building and no prompt showed, because the raft is drawn four tiles long and answered only at one cell of its end.

## What Changes

- The row of ground behind the hut, which its roof is drawn over, is shade from the sun and out of sight. Rain still gets in, and it is no part of the hut to anything else.
- The raft's building site answers along the whole raft. The finished raft's jobs do too, on its land side; the launch stays at its own cell.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `player-movement`: a long thing answers along its length.
- `survival-meters`: the back of the hut's roof is shade.

## Impact

`interactable.gd`, `interaction_picker.gd`, `press_timer.gd`, `player.gd`, `crafter.gd`, `coop_session.gd` (the deposit's reach), `build_site.gd`, `raft.gd`, `island_layout_data.gd` and `island_layout.gd`, `tide_keeper.gd`, and the three layouts with the lean-to. No network message changes; host and client read the same layout and terrain.
