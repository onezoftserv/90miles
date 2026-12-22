## Why

The bestiary's lightning "strikes the tallest point (mast, palm, you); lower the mast, stay low", in squalls. `los-rayos` built it ashore, on the storm key. At sea, where most squalls are met and the raft is the tallest thing for miles, there was only thunder.

## What Changes

- A crossing's squall brings bolts, the first with the blow and one about every 5 s until it ends.
- With the sail set, a bolt goes for the mast: it burns the sail (the same loss as the blow's rip) and takes 20 health from a rider aboard within a tile of the mast, unless crouched or tied down.
- With the sail down, or no sail, every bolt falls in the water and hurts nobody.
- **Solo:** the same for one player, offline; the lone rider's longer hold from the seat lowers the sail in time.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crossing`: ADDED "Lightning at sea".

## Impact

`SeaLightning`, a child of the crossing that reuses the storm key's `LightningKeeper` (drawing, thunder, messages). Two numbers in `lightning_tuning.tres`. No change to a raft without a sail beyond the sight of it.
