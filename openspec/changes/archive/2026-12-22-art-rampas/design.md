# Design

## Context

See proposal.md for why. A land layer picks each cell's tile from its corner mask (art-pass D11): 16 tiles per set, `sand.png`, `dune.png` and `brush.png` at 4x4 with picks on row 4 (and the brush's whole-cell picks on row 5). The foam sheets hold 8 frames of each of the 16 sand shapes. A one-cell stair, the commonest diagonal on the islands, alternates a single-land-corner tile and a single-water-corner tile, and the rounded corners (art-terrain-polish D9) turn it into a scalloped line.

## Decisions

### D1. Slope pieces from the corner tiles' own crossing points

Piece k (0 to 3: land at NW, NE, SW, SE alone; 4 to 7: water there alone) is cut from the set's full tile by the line between the two points where the square tile of the same mask meets the cell's edges (`slope_shape`): in the corner's own axes a pixel (u, v) is inside when `u*b + v*a < a*b`, where a and b are the tile's runs from that corner along its row and its column. So each piece's edge pixels are the square tile's, the seams with every neighbour are unchanged, and on a 1:1 stair the pieces' lines are collinear (the design pass's C5 finding). The sand's piece gets its 1 px `#d9a066` lip on the pixels beside the cut, as every other sand edge has (art-pass "The beach has the same lip on every side").

### D2. The dune's slope keeps the dune's ragged rim

A dune cut along a ruler line read as a different material beside the dune's ragged, speckled edge. `fringed` draws each pixel of a dune piece from the straight edge tile that faces the same way (mask 3 where the sea of the cut lies south, 12 where it lies north), at the same height above or below that tile's edge, so the rim, the speckles and the lip run along the 45° line. The outer 2 px of the piece (`FRINGE_BORDER`) stay the square tile's own pixels, so seams are exactly as before; deep land is the full tile.

### D3. Which cells slope

`TerrainArt.slope`: a cell with land at one corner alone slopes when both diagonal neighbours its line runs between are in the layer (NE and SW for a land corner at NW or SE, NW and SE for NE or SW), so a block's corner, whose outer diagonal neighbour is sea, stays square. A cell with water at one corner alone slopes when one of its two neighbours toward that corner is such a step, so the line runs on through it. Only bare ground slopes: on the sand, a cell of the sand alone (no dune, brush or plain on it, never a tide pool), since an upper layer's shore piece is cut by the square sand shape and would no longer sit on it; on the dune, a dune cell on whole sand with no brush on it. Rejected: sloping every single-corner cell (a block corner would turn into a chamfer, which the owner did not ask for) and a 47-tile blob set (its extra pieces do not help one-cell steps; DESIGN_PASS C3).

### D4. Slope foam on rows 16 to 23

The foam is wrapped round the sand's shape (art-pass "Shoreline overlay"), so each sand slope piece gets its own foam row, built by the same `foam_piece` from the same Eldiran frames, with no corner bends (a straight 45° line has none). The hand foam overlay applies to the 16 mask rows only. The still rim gets the same 8 rows. `ShoreRule.foam_tile` gives a cell `SLOPE_ROW + k` when the sand gives it piece k, so the foam always follows the drawn line; the shore shader steps frames along the row as before.

### D5. Built here without the packs

The network here refuses opengameart.org and itch.io, so `terrain.py` could not run its full build. The pieces were made by the same `with_slopes` over the tracked (already fixed) `sand.png` and `dune.png`, which is what `terrain.py` does after its fix overlay. The slope foam needs the Eldiran strip, so its frames were recovered from the tracked `foam.png` by inverting `foam_piece` over the 16 shapes (rebuilding the 16 mask rows from the recovered frames gives the tracked file pixel for pixel); 32 strip pixels 6 to 7 px out from the edge, which no square shape reaches but the 45° pieces do, were taken as water (their known neighbours in those rows are sparse specks). A rebuild with the packs may add a few specks there.

## References

- Shattered Pixel Dungeon: `tiles/DungeonTileSheet.java` `stitchWaterTile(top, right, bottom, left)` picks a water edge from the four orthogonal neighbours. Borrowed: neighbours, not the cell, choose the edge piece. Contrast: it has no diagonal pieces, so its coasts are always square.
- Brogue CE: `src/brogue/Architect.c` `createBlobOnGrid()` grows lakes and chasms by cellular automata, so its coasts are smoothed in the map itself. Rejected here: smoothing the grid moves the simulation; this change only draws.
- DCSS: `tileview.cc` `tile_floor_halo()` gives a cell one of eight edge tiles (the four sides and the four corners) by which neighbours are the halo's feature, with diagonal corner pieces where only a diagonal neighbour is. Borrowed: a corner-only neighbourhood picks a corner piece; our rule adds the stair test so a block corner stays square.
- Don't Starve Together (wiki, ideas only): its ground turfs meet in soft, irregular edges rather than grid squares, and the coast reads as one line. Borrowed only the idea that a material keeps its own edge character along any direction (D2). No art, names, text or numbers taken.

## Risks / Trade-offs

- On a stair step the drawn line passes about 2 px past the cell's middle on the sea side (DESIGN_PASS C5 recorded this). The grid is unchanged, so a player on that cell stands where the sea is drawn by a pixel or two. The walkable-middle scenario now names this exception; its test checks the pixel 2 px further toward the land.
- The dune's slopes sit only on whole sand, so a dune stair that reaches the beach's edge keeps its square shore pieces.
- `shade.png` and the dune, brush and plain shore sheets keep their 16 masks: shade on a slope cell is still cut square, which is under the canopy and does not show the sea.
