# el-palo-a-la-vista: the raft hides neither the buoy's mast nor the domino box

## Why

The buoy is a deck of thirty to forty-five cells with its mast in the middle and the party's raft tied on the rim. The raft is drawn four tiles long, leaning inland, so when it is tied on the mast's own row or the one below it lies over the mast: the lower half and the painted CANAL 68 are gone from the picture, on 10 of 100 run seeds. The mast is what the island is about, and its number is how the fisherman is called.

The domino box and its clue are laid on free ground anywhere, and the ground under the raft counts as free: on one of the buoys looked at, the clue's board stood in the raft's planks.

## What Changes

- On a chain whose raft is tied at the water's edge (the buoy), the raft's site is a cell from which the raft does not lie over the ground kept for the signature POI.
- The domino box and its clue are never laid on the ground the raft is drawn over, on any island.

## Capabilities

### New Requirements

- `island-generation`: "Nothing to read under the raft".

## Impact

- `IslandLayout.raft_ground()`, `PoiPlacer._place_raft_site`, `DominoKeeper`.
- The buoy's raft moves on the seeds where it hid the mast; every other generated island keeps its hash. The domino box and clue may lie elsewhere than before for the same seed.
