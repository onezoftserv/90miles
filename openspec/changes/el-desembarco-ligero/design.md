# Design

## Decisions

- **D1 A reading is given away, not shared.** An island may write on its own reading, so `IslandSource.take_built` gives each one out once and drops it. It is given only to the very layout it was read from; any other layout, even with the same hash, is read again.
- **D2 The island reads on demand.** `built`, `terrain` and `bounds` are worked out when first asked, so an instance that is given another layout before it enters the tree never reads the default one.
- **D3 One list of spawnable cells, in the grid's order.** The spawner's dice draw from the order of the cells, so the list keeps it and every rule's choice stays the same. The tests compare each rule of each creature with a scan of the whole grid, on two islands.
- **D4 The caller passes the sea.** `shore_water_cell` still works it out when none is given, for callers that ask once.
- **Rejected: building the island's nodes over several frames.** Half an island would be visible to rules, to the co-op session and to saves.

## Measured

Same container, seed 1, solo, headless, prepared islands; landing plus its first frame, one run each on a noisy machine:

| | before both changes | el-suelo-sin-tirones | with this |
|---|---|---|---|
| reef 6 | 1,389 + 967 ms | 656 + 292 ms | 466 + 191 ms |
| mangrove 4 | 762 + 562 ms | 405 + 99 ms | 280 + 123 ms |

Three seeded bot runs (seeds 1 and 2 solo, seed 3 with four players) give the same tables as before the change.

## Reference games

No mechanic is designed here, so Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
