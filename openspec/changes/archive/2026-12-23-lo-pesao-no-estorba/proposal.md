## Why

A drum, a battery or a motor that rode in beside the raft was laid on the very cell she is mended from, and it takes the press: on 25 of 40 reefs the raft could not be mended until somebody dragged the thing away, and nothing said why. The careful bot landed 0 of 4 runs with one aboard against 3 of 4 without. Reading the same code turned up three more faults: what sails was measured from the raft's first cell though she lies four tiles long, so a drum left at her other end stayed behind in silence; of two things near her the first in the list went, not the nearest; and a raft the cutter rams kept her cargo when her boards were still sound.

## What Changes

- What rode in lies beside the raft but never on the spot she is worked from, nor on her berth or the arrow post's cell, and near enough to go into a job on her without being dragged and to sail again if nobody moves it.
- Beside the raft is beside any part of her. The nearest thing goes.
- The launch prompt names what goes with her: "Va en la balsa: Motor."
- A raft the cutter takes is taken with her cargo, sound or not. A split party whose friends are taken no longer finds their raft on the beach where it swam in.

## Capabilities

### Modified Capabilities
- `player-movement`: "Delivering a heavy find" says where the find lies, what counts as beside the raft, which goes when there are two, and what a capture takes.

## Impact

`heavy_loads.gd`, `raft.gd` (the work side as a pure function), `island_travel.gd`, `interact_prompt.gd`, one line in `hud_text.tres`. Nothing new on the wire: the prompt reads what every peer already holds.
