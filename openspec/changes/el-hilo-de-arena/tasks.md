## 1. Look

- [x] 1.1 Where any ground is one tile wide: counted on every chain and every drawn map, and looked at on eight islands

## 2. Draw

- [x] 2.1 `ground.py`: the sand's 31 thin pieces; `terrain.py`: `with_thins`, the foam's rows, `build_plain_thins` with a sheet a ground, `tips` for its ends on dry sand
- [x] 2.2 The two tile sets, the art data (`thin_layers`, `thin_row`, `plain_thin_sources`) and `TerrainArt.links`, `thin` and `tile`; `ShoreRule.foam_tile`
- [x] 2.3 Licence line; loading time measured

- [x] 2.4 `monte.py`: the pool in a ring of stones; `TerrainPaint.by_rock`; no pebbles on a vein

## 3. Check

- [x] 3.1 `test_el_hilo_de_arena.gd`: every arrangement round two cells and round a cell of mud, the foam, a vein of rock, the bushes, and the last bar for one offline player
- [x] 3.2 `tools/art/test_terrain.py` `ThinTests`: the pieces, the painter, what the builder refuses, the sheets of the plain grounds
- [x] 3.3 The islands before and after, in the running game (`docs/art-pass/el-hilo-de-arena/`)
- [x] 3.4 A second reading by fresh eyes (code, painters, islands): banks of their own, the dry middle, two nicks, the tips, the pools and the pebbles came of it
