# Tasks: island-zones

Built 2026-12-08 on `claude/project-thread-3u4dwd`, in a checkout shared with three other changes: single test files were run, not the whole suite (the coordinator runs it).

## 1. Measure first
- [x] 1.1 Baseline on the old template (run seeds 1–10, islands 3 and 6): 1,010–1,263 land cells, tour 37–53 s, 1.20 attempts, 248 ms per island, 207 ms per attempt, island text 6.8 KB
- [x] 1.2 `ReefSamples.tour_seconds` (nearest-neighbour tour over pick-ups and palms, ending at the raft site)

## 2. A bigger, deeper reef
- [x] 2.1 `reef_traps.tres`: grid (128, 96), land (2000, 2600), inland 16, raft site 3–8 s, far end 25–45 s
- [x] 2.2 Spine 80–110 and half-width 10–16 tried and measured (far end 21.5–27.8 s); replaced by spine (130, 170), bend (150, 210), half-width (6, 9) (design.md decision 1)
- [x] 2.3 Island text measured: at most 13,214 bytes of 65,536; rows 128 of 128
- [x] 2.4 `chain_data.gd`: the land-share comment no longer names 96×64

## 3. Zones
- [x] 3.1 `min_distance_tiles = 16` in the four reef POI files; walk bands in `poi_walk_s`; `poi_count` (5, 6)
- [x] 3.2 `palm_grove` guaranteed; guaranteed order flotsam, grove, cave, empty raft
- [x] 3.3 `balsa_vacia.tres` (*La balsa vacía*): shoreline rock, 3 driftwood and 1 rope, 20–45 s
- [x] 3.4 `uvero.tres` (*El uvero*): interior scrub, 4 sea grapes, rolled at 0.5, 10–40 s
- [x] 3.5 `lobster_traps.tres`: 2 lobsters in the shallows beside rock; the description says so in both languages

## 4. Spread the raft's materials
- [x] 4.1 Driftwood: beach 3 (apart 6), rock shore 2 (apart 30), empty raft 3; total 8
- [x] 4.2 Rope: traps 6, flotsam 2, empty raft 1; `la-travesia`'s delta spec reads 9 where it read 8

## 5. Speed
- [x] 5.1 `IslandGrid` searches and the painter's caps, smoothing, spur and cluster passes on indexes (same results; `test_island_grid.gd` unchanged)
- [x] 5.2 `PoiPlacer`: the far-end band is checked before the raft site and the POIs
- [x] 5.3 `IslandGenerator.attempt_island`: a failed placement is not written, built or validated
- [x] 5.4 Measured: 194 ms per attempt, 1.55 attempts and 301 ms per island (20 seeds × 2 indexes); 1.72 attempts, most 6, no fallback over 200 seeds

## 6. Tests
- [x] 6.1 Re-pinned with a dated reason in each header: `test_reef_traps_data.gd`, `test_island_landmass.gd`, `test_island_validation.gd`, `test_island_pois.gd`, `test_generated_pickups.gd`, `test_island_generator_solo.gd`, `test_island_layout_writer.gd` (hash re-recorded on Linux)
- [x] 6.2 `test_island_zones.gd`: size and far end, zone walks and spacing, materials spread and in reach, the tour (floor 60 s), generation cost, the island text, the early far-end rejection, the fallback island's recorded hash; with exactly 1 player offline: the walk to a mend's materials, the mend, the crossing from reef 3 to reef 4
- [x] 6.3 Run and passing: the eight files above and `test_island_grid.gd`, `test_island_seeds.gd`, `test_island_generator_travel_solo.gd`, `test_island_generator_net.gd`, `test_island_generator_playground.gd`, `test_la_travesia_run_solo.gd`, `test_la_travesia_net.gd`, `test_las_amarras.gd`, `test_island_creatures.gd`, `test_island_layout.gd`, `test_raid_director.gd`, `test_journey.gd`, `test_journey_row.gd`, `test_content_validator.gd`, `test_content_catalog.gd`, `test_data_classes.gd`, `test_first_voices*.gd`, `test_suite_integrity.gd`
- [ ] 6.4 The whole GUT suite, the import and the smoke run (the coordinator runs them after the four changes meet)
- [ ] 6.5 Host and client by hand on a 128×96 reef (`tests/manual/reef_run.gd`)

## 7. Docs
- [x] 7.1 `docs/ISLANDS.md` §4: size, zones, walks, counts, the POI rows for the traps, the grove, the thicket and the empty raft; "Generation" names the template's grid
- [x] 7.2 `TASKS.md`

## 8. Open, for the owner
- [ ] 8.1 The tour is 64–104 s, not 150 s: raise the land band, narrow the island, or count harvest time (design.md decision 4)
- [ ] 8.2 The spine and half-width differ from the numbers asked (design.md decision 1)
- [ ] 8.3 The empty raft on every reef without its morale change, tube and jug; lobsters that do not come back
- [ ] 8.4 `openspec validate island-zones --type change --strict` (the CLI is not installed in this container)
- [ ] 8.5 Art for the two new POIs; creatures re-measured on the bigger grid (`island-threats`)
