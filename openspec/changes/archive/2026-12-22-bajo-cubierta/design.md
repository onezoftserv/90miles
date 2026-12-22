# Design: bajo-cubierta

## Decisions

**D1. The ground says it, as the mangrove does.** `GridTerrain.is_roofed` asks `TerrainQuery.under_deck`, true for the two floors only a ship has (`WRECK_INTERIOR`, `ROTTEN_DECK`). Rejected: writing her cells into `shaded` when she is stamped. That list is the island's text and its painted shade, and it is where the generator asks for the camp, so the layouts, their pins and the look of her floors would all have changed to say something the ground already says.

**D2. A roof, not only shade.** A mangrove's canopy lets the rain through; a deck does not. So it answers all three questions alike (`is_shaded`, `is_roofed`, `is_sheltered`), and a new rule that asks one of them is right aboard without knowing of ships.

**D3. A hole and the engine room are water.** The plate that gives turns to shallow water, and the engine room is deep. Water already cools whoever stands in it and wets them, roof or no roof, so nothing is added.

**D4. No painted shade on her floors.** `TerrainPaint` laid the shelter's soft shade wherever `is_roofed` said yes. The ship draws her own dark, so the painter reads the shelters' cells (`shaded`) now. That is the same set of cells as before this change on every island.

## Reference games

- **Brogue CE** (`Globals.c`, `SUNLIGHT_POOL`: a lit patch comes through cracks in the ceiling of a place that is otherwise under a roof). Borrowed: being under a roof is the ground's own state and the open sky the exception, as our hole in the deck.
- **Shattered Pixel Dungeon** (`actors/blobs/Foliage.java`, `evolve`: a garden's cells keep the `Shadows` buff on the hero while they stand there). Borrowed: the place gives the shelter, with nothing to press.
- **DCSS** (`terrain.cc`, `feat_is_*`): one small function per question about a cell's feature, asked by every system. The form of `under_deck`.
- **Don't Starve Together** (wiki, *Overheating*, *Caves*): under a tree's shade the heat climbs less, and down in the caves the summer sun does not reach. Borrowed: indoors is out of the sun altogether.

## Risks

- The ship is a safer place to wait out a noon or a squall. She still has no water, and the grey sky still counts the minutes (`el-norte`).
- A later island with these floors under the open sky would be shade by mistake. It would want a floor of its own, as the buoy has.
