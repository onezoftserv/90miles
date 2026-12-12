# Tasks: el-varadero

Built on 2026-12-12 in its own checkout, on top of `la-red-fantasma` (the starter-POI step). Closes `wreck-repair` 4.2.

## 1. Data
- [x] 1.1 `pois/varadero.tres`: "El varadero" / "The haul-out", shoreline beach beside the shallows, 12 tiles from every POI, no loot
- [x] 1.2 `reef_traps.tres`: the `wreck_repair` row's `starter_poi_id = &"varadero"` and its hint; the haul-out's walk band (from 6 s) in the template and in each reef row of `island_growth.tres`

## 2. Code
- [x] 2.1 `NpcPlacement._taken` counts decor cells, so an NPC by a starter POI stands beside it (Papo beside the rollers) and a role's `free_cells` keep off scenery

## 3. Art
- [x] 3.1 `structures/varadero.png` (one 32x16 frame) from `tools/art/fixes/structures/varadero.png` via `structure_sheets.json`, its look in `decor_art.tres`; both License.txt; `docs/ASSETS.md` row

## 4. Tests
- [x] 4.1 `test_el_varadero.gd`: data and look; real reefs with the wreck forced (placed by its rules, nothing else moves, the text round trip); the launch beside it and Papo beside it, never on it; NPCs off scenery; the net and the haul-out on one island
- [x] 4.2 `test_el_varadero_solo.gd` (exactly 1 player, offline): on a real generated reef the haul-out is drawn and kept clear, the launch lies beside it, Papo stands at it through the real shell, and one player bails, mends and sails the launch
- [x] 4.3 Generator, layout, reef, route, wreck, Papo, NPC, sighting, decor and art test files run one at a time; moved pins re-pinned with dated comments (`test_la_red_fantasma.gd` clears the haul-out from its net-only copies, `test_reef_traps_data.gd` pins the haul-out's band, `test_island_zones.gd` re-records the reef's fallback island, which offers the wreck)

## 5. After
- [x] 5.1 `TASKS.md`: `el-varadero` entry; `wreck-repair` 4.2 ticked in its archived tasks; `docs/ISLANDS.md` reef POI row
