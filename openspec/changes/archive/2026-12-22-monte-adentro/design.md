# Design

## Context

`TerrainArt.tile()` picks each land cell's tile from the four corners it shares with its neighbours, and a whole cell takes one of a few picks by hash. `TerrainPaint` works the ground out on a thread and `TerrainView` shows it. The picks of a whole cell share their corner quarters, so a wide patch cannot help but repeat them.

## Decisions

- **D1 The inside is a second ground with corners of its own.** A whole cell of scrub, mangrove or hammock reads four more corners: a smooth value noise over the layout's id says whether the ground's feature (a clump, black water, a drift of leaves) covers the corner. Corners are shared, so the 16 tiles of a sheet join by themselves, over any shape, and four variants of each keep them from repeating. `InlandLook` holds the sheet, how much of the ground the feature covers and how many cells a patch is wide, as data.
- **D2 The edge of a ground keeps its rule.** Scrub's outline is still the wave 1 bushes: the feature is always on at a scrub edge (`on_edges`), and a scrub cell with a bush on every corner keeps the brush sheet's own picks. Water never touches the edge of the mangrove.
- **D3 What grows is worked out with the ground, by the ground's own hash.** `GrowthRule.pieces` walks the blocks of each look, one try a block, so two trees never touch and the count follows the area. It never rolls the run's dice, so every peer draws the same wood and no simulation roll moves.
- **D4 It keeps clear of the island.** No piece on a cell a layout row takes (`IslandLayout.taken_cells()`), and no tall piece where it would stand in front of one: two rows above and one column to each side. The places, the paths of the maze and the starting beach keep a margin of two cells.
- **D5 The tide does not touch it.** The growth is made from the island as built and kept by reference on every tide change, so a tree stands in the flood as a mangrove does, and a late joiner sees the same trees.
- **D6 You see through a tree, only where somebody is.** The growth is sorted by its foot with the players and the palms, and its shader opens a round hole over the feet of each player, creature, person, companion, loose item and structure behind the piece, 16 points at most and nearest the picture's middle first. Fading the whole tree was rejected: with a tree every four cells the wood would flicker as one walks. A creature that is hidden from this player opens nothing, so the art gives no secret away.
- **D7 A front for the undergrowth.** `_draw_bush_front` copies the ground's tile over the body, which suits a bush on a clear tile and not an opaque ground. The thicket has a front sheet in the same layout, clear above and tall grass below, named by the look.
- **D8 Seven sheets drawn by this project.** No pack has a red mangrove. They are drawn pixel by pixel on the master palette, with the 1 px outline and the light from the upper left; the thicket's clumps reuse the brush sheet's bush (CC0).

## Rejected

- Trees as island rows with a body: that is a map change (paths, hiding, the bot) and not an art one. The maze's walls stay what they are.
- Dropping bushes from the old sheet by hash: it left rows of polka dots.

## Reference games

- **Shattered Pixel Dungeon**: `DungeonTileSheet.getVisualWithAlts()` swaps a tile for an alternative by a per-level `tileVariance` array that the level's generator never reads, the same split as D3. `RaisedTerrainTilemap` draws high grass a second time over whoever stands in it, which is D7. Rejected: its alternatives are single tiles with no patch, fine for a 5-cell room and not for a 60-cell wood.
- **Brogue CE**: `IO.c` varies a cell's colour from its own cosmetic dice, away from the seeded one. Borrowed: the rule (own dice), not the colours.
- **DCSS**: `tilepick.cc`'s `tileidx_feature_base()` and the per-cell flavour of floor tiles, chosen once for the level: every cell keeps its look for the whole visit. Same as D3.
- **Don't Starve Together** (wiki pages *Mangrove*, *Turf*, *Marsh*, *Evergreen*): a biome is read from what stands on its turf more than from the turf. That is the reason for D3 and D4. Nothing of its art or placement was used.

## Measured

- Working the ground out: the mangrove maze 351 ms before, 466 ms after, both on the worker thread while the crossing plays. Tide changes reuse the growth.
- Drawing: `perf_probe` on the mangrove, 500 frames, 6.29 ms a frame before and 6.02 after (noise); the view's own script is 0.03 to 0.06 ms.
