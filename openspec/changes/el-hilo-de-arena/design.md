## Context

A land tile is picked by its four corners, and a corner is land when the four cells round it are (art-pass D11). That joins everything two cells wide or more. A strip one cell wide has no land corner at all, so every cell of it was mask 0, the islet, and each islet stood three pixels inside its cell. The terrain said "a bar you can walk"; the picture said "stepping stones".

Counted on 115 islands (every generated chain at two places of the journey and eight seeds, and the three drawn maps), 74 had some: rock on 54 (1,615 cells), sand on 24, mud on 16, hammock on 15, cliff on 2, the buoy's deck on 1. And that is before any tide: two tides in, most of the last bar is one tile wide.

## Decisions

**D1. The corners stay; a cell gains links.** A cell is linked across a side when the neighbour there counts for the layer and both corners of that side are water. With the corners as they are, that is the only way two neighbours can be drawn apart, so linking those cells mends every case and changes no other tile. A mask and its links can go together in 31 ways (`TerrainArt.THIN_PIECES`, `THINS` in `terrain.py`: 15 with no corner, 12 with one, 4 with two on one side).
*Rejected:* a second set picked by sides alone, for every cell. It would redraw every beach to mend the narrow ones.

**D2. A thin piece is the tile of its mask and an arm.** An arm is a strip with two banks of its own (`STRIP_DOWN`, `STRIP_ALONG`), eight to ten pixels wide. At the cell's ends the banks lie on the line of the wide shores, so a strip runs into a wide beach and out again without a step; between, each swells by a pixel, one early and one late. The nicks where an arm meets the rest are filled and the crook of a bend rounded by a pixel, an end keeps the islet's round shape, and an arm that leaves a corner of wider ground starts at that ground's own shore. The builder refuses a piece that leaves out a pixel of its mask's tile, that does not meet the next cell, or that runs out where nothing joins it.
*Rejected, after a second reading:* the first arm, which was what the two straight tiles have in common. It was narrower than the islet it ran through, so a strip swelled on both sides at the same place in every tile and read as a bamboo cane. A bank as straight as a ruler was tried too, and any nick in it showed the grid again.

**D3. The sand's pieces are painted; the rest are cut.** `ground.py` paints the sand's like the rest of the beach. A plain ground is one flat key colour inside a shape, so its pieces are its full tile cut to the sand's, with its own rim, lip and face, by the steps that already cut its other tiles.

**D3b. On dry sand a painted ground ends in a short nose.** A third of the thin cells of rock on 434 islands are a single cell that sticks out of a wide slab, up to four on one slab. With the strip's round end each was a peg, and a slab with four of them a tap handle or a turtle; before, those cells were loose stones beside a clean slab. So on whole sand the four end pieces are "tips" (`own_tips.png`, painted by `ground.py`): six pixels long, drawing in to a blunt nose a little to one side. And an arm widens three pixels deep where it leaves wider ground (`FLARE`), for the sand too, so a tip is a point of the slab. At the sea a tip would show a ring of sand, so there the round end stays, and the buoy's deck ends square ("sawn").
*Rejected:* a long taper to a sharp point: the strips read as bones and fish.

**D4. A plain ground's piece is cut to the sand under it, one row a sand mask.** Rock can be one tile wide on whole sand, or where the sand itself ends at the sea. The first try had one piece for all of those, and in 196 of the pairs of a piece and the sand under it the mud hung over the water: found by a test that lays every arrangement of eight neighbours round a tile, not by looking. So the sheet of a ground has 31 pieces by 16 sand masks, of which 352 can happen.

**D5. A sheet and a source a ground, for the six grounds that need them.** Godot reads a source slower the more tiles it has: all ten grounds in one source of 3,520 tiles took the tile set from 16 ms to 227 ms to load, and six sources of 352 take 35 ms. The grounds left out are the casuarina's needles, the reef flat, the coral and the wreck's inside, which has its own walls drawn over it. None lies one tile wide on any island.

**D6. The foam follows, and stops short.** Each foam sheet has a row for each thin piece, made from the sand's own tile by the step that makes the others. A strip has foam along both sides and none across the way it goes on. On a wide beach the top of the wave washes three pixels of sand; from both sides of a strip that left one or two pixels dry, and the strip was dots again for a moment in every wave. So on these rows the wash keeps to the last two steps of each bank, as it already did where a shore turns, and at least four pixels stay dry in every frame.

**D7. The scrub and the dune keep theirs.** A cell of scrub by itself is a bush, and a row of them is a row of bushes: that is what one sees on a beach. The dune under them is the sand's own tone, and its islets cannot be told apart from it. Cells that meet only at a corner stay apart too: they share no side, and one gets from one to the other through the water. On the last bar such a tail of islets can follow a strip, and it says the truth about the way.

**D8. A tide pool stands by itself, and by the rock it has a rim of stones.** A pool's cell counts as land to the sand's corners, so the links gave eleven pools of the reefs a neck of sand to the rock beside them, like a frying pan's handle. A pool has no arm and none reaches it. Looking at them showed the older fault: 22 of the 25 pools on 115 islands lie in the shallows against rock, and all wore the sandbar's rim of wet sand, a thin tan hoop on the sea. Those now have a second tile, still water in a ring of uneven stones. Which one a pool takes is asked of the island as it was built, so the tide cannot change it.
*Rejected:* the ring of stones for every pool. On the sandbar there is no rock, and the pool there is a dip in the sand (art round 2, K39).

**D9. No pebbles on a vein.** The pebbles at the foot of a rock lie on the strip of bare sand along its straight side. Where a vein leaves by that side they would lie on its rim, so that cell has none.

**D10. The face over a spit stays.** Where a spit of sand one tile wide leaves a rock shore to the south, the rock's dark face runs on above it (3 cells on 2 of 54 islands). It reads as a ledge with a spit coming out from under it, and a gap in the ledge would look worse. A face one pixel wide with none beside it, where a rim only steps in on its way down a side, is left out.

## Reference games

- **Shattered Pixel Dungeon** (`tiles/DungeonTileSheet.java`: `stitchWaterTile`, which adds 1, 2, 4 and 8 for the four sides that are not water). **Borrowed**: a side by itself is enough to say that two cells join. **Rejected**: sides instead of corners for all tiles, since our shores turn on the corner and touch on the diagonal (art-pass, design.md row 17).
- **DCSS** (`tilecell.cc`: the `TILE_WAVE_*` overlays, each picked by which neighbours are water). **Borrowed**: the shore's foam is asked by the same neighbours as the ground, never by a rule of its own. **Rejected**: overlays laid over whole square floors, which leave the grid in sight.
- **Brogue CE** draws ground as letters with colours and has no joins between cells. Nothing to borrow.
- **Don't Starve Together** (wiki: *Turfs*). **Borrowed**: a single tile of turf still reads as part of the ground beside it when it is the same turf. **Rejected**: its blurred borders between turfs; ours are hard pixel edges.

## Solo

Drawing only, on every peer by itself. A solo player on the last bar sees the way to the raft as one strip while the tide takes the rest.
