# Proposal

## Why

The 2026-11-14 design pass (`docs/art-pass/review-2026-11-14/DESIGN_PASS.md`, C5 `art-coast-slopes`) found that a beach whose edge steps one cell per row draws as a row of rounded bumps, because every cell picks one of the 16 corner tiles and none of them is a diagonal. The owner's answer to QD1 was "Ship, look again later" (a), and TASKS.md carries it as "Slope tiles for true 45° stairs on the sand and the dune (C5) and longer dune steps on the sandbar". This change is the art half of that line.

## What Changes

Art only: no synced value, simulation number, content field or behaviour changes, and no island layout changes.

- **Eight slope pieces** on rows 5 and 6 of `sand.png` and `dune.png`: four with land at one corner alone and four with water at one corner alone, each the set's full tile cut at 45 degrees between the corner tiles' own crossing points on the cell's edges, so every piece meets its neighbours exactly where the square tiles did. The sand's carries its 1 px lip along the cut; the dune's carries the ragged rim of the straight edge tile that faces its way.
- **The pick rule** (`TerrainArt.slope`): a cell with land at one corner alone slopes when both diagonal neighbours its line runs between are in the layer (a stair step, not a block corner); a cell with water at one corner alone slopes when a neighbour toward that corner is such a step. Only bare ground slopes: sand with nothing on it and no tide pool, and dune on whole sand with no brush on it.
- **Slope foam**: rows 16 to 23 of `foam.png` and `foam_still.png` hold the foam and the still rim wrapped round the eight sand slope pieces; `ShoreRule.foam_tile` gives a slope cell its slope row.
- `TerrainArtData` names the slope layers and their first row (`terrain_art.tres`), and the tile sets list the new tiles.

Not in this change: "longer dune steps on the sandbar". That reshapes the sandbar's dune runs, which is a change to the island's content and its grid, so it is left as its own follow-up.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: "Land edges" amended (design.md D11's 16-mask rule): stairs on the sand and the dune draw as 45° slopes, and the walkable-middle scenario names the one exception the slope makes.

## Impact

- Art tools: `tools/art/terrain.py` (`with_slopes`, `slope_shape`, `fringed`, slope foam rows), `terrain_tiles.json` (`"slopes"` on the sand and the dune), `test_terrain.py`.
- Built art: `game/assets/art/terrain/sand.png`, `dune.png` (64x112), `game/assets/art/sea/foam.png`, `foam_still.png` (128x384), the two tile sets, `terrain_art.tres`, licence blocks.
- Code: `scripts/art/terrain_art.gd` (`slope()`), `terrain_art_data.gd` (`slope_layers`, `slope_row`), `shore_rule.gd` (slope foam rows).
- Tests: new `test_art_rampas.gd` (with a 1-player offline test); tile counts in `test_terrain_tile_sets.gd`, the foam sheet size and the walkable-middle test in `test_terrain_art.gd`.
