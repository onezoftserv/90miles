# Tasks

Rebuild: `python -I tools/art/terrain.py` (with the packs; without them, see design D5), then `godot --headless --path game --import` twice, the smoke run and GUT.

## 1. Pieces

- [x] 1.1 `terrain.py`: `slope_shape` and `with_slopes` (design D1), `fringed` for the dune (D2), slope foam rows on the foam and still sheets (D4); `"slopes"` on the sand (`"lip"`) and the dune (`"fringe"`) in `terrain_tiles.json`; `test_terrain.py`.
- [x] 1.2 Build the tracked `sand.png`, `dune.png`, `foam.png` and `foam_still.png` (D5); licence blocks.

## 2. Drawing

- [x] 2.1 `TerrainArtData.slope_layers` and `slope_row`, set in `terrain_art.tres`; `TerrainArt.slope()` used by `tile()` (D3).
- [x] 2.2 `ShoreRule.foam_tile` gives a slope cell its slope foam row (D4); the tile sets list the new tiles.

## 3. Tests

- [x] 3.1 `test_art_rampas.gd`: the pick rule on stair, mirrored stair, block-corner, dune, brush and tide-pool fixtures, the slope foam rows, every slope tile in the tile sets, and a 1-player offline test (the solo sandbar draws slope pieces, each with its slope foam).
- [x] 3.2 Tile counts in `test_terrain_tile_sets.gd`, the foam sheet size and the walkable-middle test in `test_terrain_art.gd`.
- [x] 3.3 Import twice, the art check, smoke, a headless run, the art tool tests and the terrain, shoreline, art check and island tests pass; CI runs the full suite.

