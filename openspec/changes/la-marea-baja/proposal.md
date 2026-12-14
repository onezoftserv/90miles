# Proposal: la-marea-baja

## Why

TASKS (wave 3, open): "a structure built on exposed sand ends in shallows at high tide". A fire, a still or a catcher laid on the band at low tide stood in the water six hours later. The islands thread also found that the king tide's flooded cells never reached the creatures' grids (`TideKeeper._push_nav` and `_unstick` read only the band, the chamber and the final bar), so crabs walked the flooded cay as dry sand. The same work showed a third gap: the sandbar's king-tide run flag stands into the next island's set-up until the host clears it, and the keeper's first step reads it, so the next island could flood for a frame (and wash what lay there) if the party landed between midday and dusk.

## What changes

- `GridTerrain.tidal`: land the sea takes back at times. The tide keeper marks the band on every tidal island, and the king tide's ground while the run flag is set (following the flag both ways). `SitePlacer.ground_fits` and `free_cell` refuse tidal cells, so no site or ground craft goes there.
- The king tide's cells go to the creatures' grids with the rest of the tide, in and out, and a creature stranded on them is moved like one on the band.
- `TideKeeper.king_ground`: only a layout the king tide covers (the sandbar) gets flood cells, whatever the run flag says.

## Capabilities

### Modified
- `weather-daynight`: tides (nothing built on tidal ground; the king tide on the creatures' grids; king tide ground only on its own island).

## Impact

`GridTerrain` (one dictionary), `SitePlacer` (one check), `TideKeeper` (marks, nav push, unstick, `king_ground`). No new sync: every peer's keeper marks the same cells from the same layout and run flag. `test_fire_anywhere_solo` is unchanged and passes.
