## Reference games

`reference/` is not cloned where this was written, so Shattered Pixel Dungeon, Brogue CE and DCSS were not read, and no page of Don't Starve Together's wiki was opened. Nothing is borrowed: no rule of play changes.

## Where the time went

A profile of eight unit test files that play runs, and of the generator's own: a third of it is one island after another being made, dressed and drawn. In order:

- Distances: `chebyshev_from` and the dresser's own copy of it walked out ring by ring, eight `Vector2i` a cell.
- `PoiPlacer`: every place for every spot asked all its rules of every cell of the map, sea included; a row laid far inland measured the whole map again for each cell of it.
- `IslandLayout`: every cell of a map was compared with every sign and every pick-up, the sea's too.
- Drawing: a corner asked about each neighbour up to four times, and the sea's soft edge was checked cell by cell in the middle of the open sea.
- A question for a thing that is not there (most of the ids a companion or a prompt asks about) read a folder from the disk.

## Decisions

- **D1. The same numbers, no approximation.** Each shorter way gives what the plain one gives. Draws are untouched: the lists they draw from hold the same cells in the same order. So no seed moves, two copies of the game with and without this still agree, and `NetVersion` stays.
- **D2. Two sweeps for the rings.** Chebyshev distance is exact with one sweep down and one up. A queue is no longer needed.
- **D3. The walk stays a bucket queue,** with its eight steps written out. It is longer to read and two and a half times quicker.
- **D4. Only a cell beside another depth is checked** when the sea's edge is softened. The shader reads a centre from its own texel and those round it; when all of them lie on one side of the cut, so does what it reads.
- **D5. Kept as the next island is.** `TerrainView` hands what it worked out to the same small store (`TerrainPaint.keep`, six grounds). `kept_for` compares the whole ground before it gives one, so an island whose tide has turned is worked out for itself.
- **D6. Only `res://` folders are remembered,** and by each catalog for itself, so a test's folder in `user://` is read each time and no two threads share a list.

## Measured

- **The same islands.** Every chain and every handmade island, the standard and each variant, 8 run seeds at stops 1 to 6: 152 islands with their hash, tries and the failures of each, the four players' starts, what stands and lies on them, and every tile, depth, soft edge, shore and foam byte. All equal before and after.
- **Processor time.** That comparison: 112 s before, 66 s after. Nine test files that play runs: 325 s before, 213 s after.
- One walk over a 110 by 110 map: 14.9 ms before, 6.3 ms after. One map of rings: 8.4 ms, 2.9 ms.

## Not here

Leaving a run right after landing still waits for the next island to be finished, as before.
