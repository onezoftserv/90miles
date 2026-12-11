# Tasks: islas-grandes

## Part A: sandbar and coast cay

- [x] A1 `sandbar.tres`: grid 80×72 to 112×92 (right and down only); an east arm up the lagoon's east side from the south horn and a hooked south-east lobe; 1,750 land cells (1,747 plus the 3 tide pools)
- [x] A2 `coast_cay.tres`: grid 88×64 to 112×76 (right and down only); a hook from the north-east corner down the east side of the rock and a spit back toward it; 1,834 land cells (1,792 plus the 42 brackish)
- [x] A3 Seven brush patches (sandbar) and six (coast cay) of 8-13 cells on the new land; no pick-up, palm, sign, spawn, workbench, raft site, decor or POI moved or added
- [x] A4 Kept the sandbar to one beach group (crabs per group), the patrol loop's start within reach of shallows, the coast cay's raft site in the searchlight's sweep, and the seeded old net off the sandbar (same pick-up counts)
- [x] A5 Re-pinned with "Re-pinned 2026-12-11 (islas-grandes)": `test_island_layout.gd`, `test_coast_cay_layout.gd`, `test_coast_cay_bench.gd`, `test_shoreline.gd`, `test_terrain_art.gd`, `test_patrol_loop.gd`, `test_patrol_coverage.gd`, `test_patrol_triggers.gd`, `test_squad_search_coverage.gd`, `test_sandbar_island.gd` (camera limits)
- [x] A6 Import, smoke, every test file that loads the sandbar or the coast cay run alone; images from `capture_journey` (seed 1) looked at
- [x] A7 1-player check: from the solo spawn every new land cell is reachable on foot or wading, and every walk to an existing feature is unchanged (the solo tests of both islands pass)
- [ ] A8 Not done: the full GUT suite (the lead runs it); `TASKS.md`; host and client by hand; a played look by the owner
- [ ] A9 Not done: MODIFIED delta for `island-generation` "Handmade sandbar" and "Handmade coast cay" (land bands, arc and axis lengths) and `docs/ISLANDS.md` §1-§2 at archive time

## Part B: the reefs

- [x] B1 `island_growth.tres`: stage 1 is 112×84 with 1,900–2,300 land cells, and its spine, half width, far end and zone walk bands grow with it; stages 2–4 have about 20% more land (2,400–3,100, 3,250–3,950 and 4,100–4,900) on grids 128×104, 128×120 and 128×128
- [x] B2 `island_shapes.tres`: barra span 0.8 → 1.05 and bend 40–80° → 100–140° (at +20% land on a 128 grid it failed the inland and zone-spread checks)
- [x] B3 Probe, seeds 1–40, islands 3–6: no fallback; attempts 1.25, 1.40, 2.73 and 2.50 per island; land medians 2,124 < 2,735 < 3,493 < 4,402
- [x] B4 Re-pinned with "Re-pinned 2026-12-11 (islas-grandes)": `test_reef_growth.gd`, `test_island_zones.gd`, `test_island_generator_solo.gd`, `test_island_layout_writer.gd`, `test_island_landmass.gd`, `test_harvest_holds.gd`, `test_run_bot.gd` (seed 1 → 7: seed 1 now wins too narrowly)
- [x] B5 Import (no ERROR), smoke (0 problems), and alone every test file named in the brief plus every one that names `reef_traps` or uses `ReefSamples`; `capture_journey` seed 1 images of islands 3–6 looked at
- [ ] B6 Not done: island 6's tour is 198 s, under the 220–280 target. It needs more or farther pick-ups on the late reefs, or an island text over 128 cells (design B5)
- [ ] B7 Not done: the full GUT suite (the lead runs it); `TASKS.md`; the 20-seed run-bot table (`tests/manual/run_bot_table.tscn`); host and client by hand; a MODIFIED delta for `island-generation` (its scenario at spec.md line 766 still says island 3 is 96×72, island 4 128×96, island 5 128×112) and `docs/ISLANDS.md` (the reef "Size" paragraph) at archive time

## Part C: a landing grace for the squad

- [x] C1 `landing_squad_grace_s` on `PatrolData` (60 in `patrol_boat.tres`), `CreatureWorld.island_age_s` (INF unless a spawner runs it; 0 at the start of an island reached by a crossing), checked in `PatrolRoute._lands_squad` for every cause but smoke
- [x] C2 Test `test_landing_squad_grace.gd` (1 player, offline; fails with the grace at 0)
- [x] C3 The squad, capture, patrol and launch test files (85) re-run alone; three that failed alone on main 975df2e (a load cycle) pass after #153
- [ ] C4 A played look by the owner: does the minute feel fair or too soft
