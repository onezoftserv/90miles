# Tasks: guardacostas-aprieta

- [x] 1 `patrol_boat.tres`: `soldier_chase_tiles_s` 6.5, `capture_touch_s` 1, `soldier_day_sight_tiles` 8, `soldier_night_sight_tiles` 6, `point_search_tiles` 3 (the lead)
- [x] 2 `SearchCapture._tick_chase`: straight at the target over open ground (`_open_run`), a path around the rest (design.md D4)
- [x] 3 Re-pinned: `test_capture_data.gd`, `test_squad_plan.gd`, `test_squad_search_coverage.gd` (82% and 85% spotted, cover within 16 steps), the touch cases of `test_search_capture.gd`, the cones of `test_soldier_sight.gd`
- [x] 4 Rewritten to the new rule: the footrace of `test_soldier_sight.gd` (the lead shrinks at 0.5 tiles/s), `test_capture_solo.gd` "running straight away in the open is caught", `test_patrol_solo.gd` (b) (moves on to other scrub past the 3-tile reach)
- [x] 5 New cases: `test_capture_solo.gd` "breaking sight in scrub and moving on before the search is not found" (1 player, offline); `test_search_capture.gd` "a lone runner in the open is caught", "breaks sight and moves on is not found", "hides but stays near the lost spot is found"
- [x] 6 The patrol, capture, squad, soldier and search test files, la-chismosa, bengala and el-chivato, each alone; import; smoke
- [ ] 7 Not done: the full GUT suite (the lead runs it); `TASKS.md`; host and client by hand
- [ ] 8 Not done: bring `openspec/specs/guardacostas-stealth` "Soldier sight" in line when archiving (it still says 6 and 5 tiles, 5 tiles/s and "Outrunning a soldier")
