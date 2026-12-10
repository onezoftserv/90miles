# Tasks: reef-growth

Built 2026-12-10 in a checkout shared with seven other changes: single test files were run, not the whole suite (the lead runs it).

## 1. Measure first
- [x] 1.1 Baseline: the tour with holds is 131–164 s at every reef index; `test_run_bot.gd` 5/5 before any edit

## 2. The growth table
- [x] 2.1 `IslandGrowthRow`, `IslandGrowthData`, `IslandGrowth` (`scripts/levels/generation/`): rows by chain and first stage, `at_stage`, `at_index`
- [x] 2.2 `resources/island_growth.tres`: four `reef_traps` rows (stages 1–4)
- [x] 2.3 `IslandGenerator.generate` reads the row once; `spare_island` is the stage's fallback; `IslandSource`'s cache key holds the stage

## 3. Template rules the rows use
- [x] 3.1 `ChainData.rolled_poi_count` and `PoiPlacer._drawn` (a drawn number of rolled zones, by weight)
- [x] 3.2 `ChainData.shape_even_turns` and `shape_min_spine_tiles` (`ReefRingPainter`: one arc; a spine cut too short fails before painting; `attempt_island` places nothing on it)
- [x] 3.3 `ChainData.poi_spread_walk_s` (`PoiPlacer.zone_spread`, checked by the placer and by `IslandValidator`)
- [x] 3.4 All four default to the old behaviour: the template's islands and its fallback hash do not move

## 4. Tune and measure
- [x] 4.1 Rows tuned on run seeds 1–10 and 1–20: tours 120, 150, 173 and 196 s (medians), 1.0–2.7 attempts, no fallback
- [x] 4.2 A 3-zone first reef tried and dropped (proposal.md "Calls" 1)

## 5. Tests
- [x] 5.1 New `test_reef_growth.gd` (14 tests): the table, growth per island, the tour bands, zones by stage, relaxed attempts, the short spine, zone spread, a fallback per stage, the same reef on every peer and its recorded hash, another table gives another island, the stage follows the journey, and exactly 1 player offline on four growing reefs
- [x] 5.2 Re-pinned with a dated reason: `test_island_landmass.gd`, `test_island_validation.gd`, `test_island_pois.gd`, `test_generated_pickups.gd`, `test_island_generator_solo.gd`, `test_island_zones.gd`, `test_island_layout_writer.gd` (hash re-recorded); `ReefSamples.staged`
- [x] 5.3 `test_run_bot.gd` on a clean export of HEAD with only this change laid over it: 5/5, no re-pin; attentive solo bot over run seeds 1–10: 9 wins (8 without the table). In the shared checkout it failed with and without the table (other changes' scripts); rerun on the merged tree
- [ ] 5.4 The whole GUT suite, the import and the smoke run on the merged tree (the lead)
- [ ] 5.5 Host and client by hand on islands 3 and 6 (`tests/manual/reef_run.gd`)

## 6. Docs
- [x] 6.1 `docs/ISLANDS.md` §4 "Size": one sentence on growth by stage
- [ ] 6.2 `TASKS.md` (lines handed to the lead)

## 7. Open, for the owner
- [ ] 7.1 First reefs hold 4–5 zones, not 3–5 (proposal.md "Calls" 1)
- [ ] 7.2 The first reef's tour is about 120 s, not 110 s
- [ ] 7.3 Should ambient pick-ups and creatures grow with the island?
- [ ] 7.4 `openspec validate reef-growth --type change --strict` (the CLI is not installed in this container)
