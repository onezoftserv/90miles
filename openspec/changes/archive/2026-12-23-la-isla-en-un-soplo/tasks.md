## 1. Making an island

- [x] 1.1 `IslandGrid.chebyshev_from` and `chamfer_walk`; the dresser's rings and shallows; each held against the plain rule on small grids.
- [x] 1.2 `PoiPlacer` looks at ground that is walked to; `IslandLayout` reads the bare ground at once; every handmade map read both ways.

## 2. Drawing it

- [x] 2.1 `TerrainArt.corner_mask` and `SeaMask.soft_channels` ask once; every corner of every layer held against its rule.
- [x] 2.2 A ground is kept once worked out; test with one offline player whose island begins again.

## 3. The catalog

- [x] 3.1 The game's own folders are listed once; a folder that can change is read each time.

## 4. Checks

- [x] 4.1 Every type of island and each variant equal before and after (`design.md`); the generator, art and content tests, smoke, `openspec validate la-isla-en-un-soplo`; the full suite in the pull request's CI.
