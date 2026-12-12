# Tasks: la-red-fantasma

Built on 2026-12-12 in its own checkout, after `el-nido` and `a-bordo` (PR #181).

## 1. Data
- [x] 1.1 `pois/red_fantasma.tres`: "La red fantasma" / "The ghost net", shoreline rock beside the shallows, 12 tiles from every POI, no loot
- [x] 1.2 `reef_traps.tres`: the `turtle` row's `starter_poi_id = &"red_fantasma"` and its hint; the net's walk band in the template and in each reef row of `island_growth.tres`
- [x] 1.3 `IslandLayoutData.route_starts` and `route_start_pois`

## 2. Code
- [x] 2.1 `PoiPlacer.place_starters` (`starters`, `starters_missed`), `_find_spot` and `_take` split out of `_place_poi` with the same draws, `_anchor_fits` keeps starters apart
- [x] 2.2 `IslandGenerator.STAGES` gains `starters`; `attempt_island` runs the step on an attempt with no failure
- [x] 2.3 `IslandLayoutWriter`: `emit` records the starts, `write` adds the `start` lines, `parse` reads and refuses them
- [x] 2.4 `IslandLayout`: `route_starts`, each start in `decor` under its POI id, problems for a bad start
- [x] 2.5 `IslandRoutes.place_sightings` places started routes first, nearest their start; `SandbarIsland.furnish` passes `built.route_starts`

## 3. Art
- [x] 3.1 `structures/red_fantasma.png` (one 32x16 frame) from `tools/art/fixes/structures/red_fantasma.png` via `structure_sheets.json`, its look in `decor_art.tres`; both License.txt; `docs/ASSETS.md` row

## 4. Tests
- [x] 4.1 `test_la_red_fantasma.gd`: data; the step on a painted grid (own dice, only with its route, apart from POIs, fits nowhere); real reefs with the turtle forced (the net placed by its rules, nothing else moves); the text round trip and refusals; an island without a start keeps its text
- [x] 4.2 `test_la_red_fantasma_solo.gd` (exactly 1 player, offline): on a real generated reef Vieja waits beside her net, the net is drawn and kept clear, and one player frees, feeds and rides her; without a start she waits by the raft
- [x] 4.3 `test_la_red_fantasma_net.gd`: host and a client built from the host's text put Vieja at the same cell beside the net and draw it on the same cell
- [x] 4.4 Generator, layout, reef, route, turtle, nest, sighting, decor and art test files run one at a time; moved pins re-pinned with dated comments

## 5. After
- [x] 5.1 `TASKS.md`: the ghost net ticked; `docs/ISLANDS.md` reef POI row
