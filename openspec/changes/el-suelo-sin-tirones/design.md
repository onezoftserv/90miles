# Design

## Context

Setting 10,000 tiles takes about 3 ms. Choosing them takes 0.4 to 1.1 s of GDScript: corner masks, slopes, foam, still water, the softened sea mask. All of it is pure and reads only the grid.

## Decisions

- **D1 Data first, nodes after.** `TerrainPaint` copies what it reads on the main thread (3 ms), so the tide can turn again while a thread works on the old state. The view then shows it and looks again for a newer revision.
- **D2 Only what a change reaches.** A cell's tile reads at most 4 cells away (a slope asks the next cell, whose stair asks a diagonal, whose dune asks a palm's sides), so changed cells are grown by 4 and only those are worked out again. Still water is a property of a whole body of water, so it is found again whole and the shore beside water that turned is redone. The tests compare every step with the whole paint, on four islands, for the tide, a flood and 60 random cells.
- **D3 The island's first ground is never late.** With nothing drawn yet there is nothing to keep on screen: the paint kept by the island's preparation is used, or it is worked out at once. A kept paint is used only when its ground is equal cell by cell.
- **D4 High priority on the pool.** The next island may be generating on the few low-priority threads for seconds; the tide must not wait behind it.
- **D5 The noise lattice's cache is the caller's.** It was a static dictionary, which two threads would have shared.
- **D6 No `load` on the threads.** In Godot 4.7.2 each `load` on a worker thread leaves one object behind, even for a resource already loaded, so what a paint reads is held from `warm`.
- **Rejected: spreading the work over frames.** Half-turned masks would show mismatched edges, and it would still cost the main thread the whole second.

## Measured

Same container, seed 1, solo, headless, islands prepared ahead as in a run:

| | before | after |
|---|---|---|
| reef 6, worst frame through a day | 782 ms | 29 ms |
| mangrove 4, worst frame through a day | 383 ms | 27 ms |
| reef 6, landing plus its first frame | 1,389 + 967 ms | 656 + 292 ms |
| mangrove 4, landing plus its first frame | 762 + 562 ms | 405 + 99 ms |

## Reference games

No mechanic is designed here, so Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
