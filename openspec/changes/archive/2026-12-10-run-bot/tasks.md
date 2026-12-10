# Tasks: run-bot

Built 2026-12-08 on `claude/project-thread-3u4dwd`, in a checkout shared with `fire-anywhere` (mid-edit while this was measured): single test files were run, not the whole suite (the coordinator runs it), and nothing was committed.

## 1. The bot
- [x] 1.1 `game/tests/helpers/run_bot.gd` (`RunBot`): the real shell from the solo start, hand-stepped; agents, tasks, A* paths over the island's walkable cells
- [x] 1.2 Policies `attentive`, `rusher`, `idle`; party sizes 1 and 4 (four bodies on the offline host)
- [x] 1.3 Ashore: drink and eat by thresholds, the knife, palms, the seep, build and mend with the real holds, the launch rule (waits for the night), the raid (stands in the shallows), cover from the searchlight, stepping away from land crabs, reviving
- [x] 1.4 At sea: the attentive rider of `test_crossing_balance.gd` with an 85% answer rate per event
- [x] 1.5 `game/tests/helpers/run_bot_table.gd` (`RunBotTable`): the lines and the figures
- [x] 1.6 `game/tests/manual/run_bot_table.tscn`: the table over N seeds
- [x] 1.7 `game/tests/unit/test_run_bot.gd`: 5 cases, bands, 4 of them 1 player offline, one 4-body case (about 40 s)

## 2. Baseline
- [x] 2.1 20 seeds × 3 policies × parties of 1 and 4 on the numbers of 2026-12-08 (design.md "Measured")

## 3. Tuning
- [x] 3.1 Reef size: two larger variants measured, rejected (design.md decision 1); `reef_traps.tres` unchanged, so no reef hash was re-recorded
- [x] 3.2 `thin_per_stage` 0.1 → 0.2; re-measured on seeds 1–20 (all rows but idle) and 21–40 (attentive)
- [x] 3.3 Re-pinned: `test_difficulty_scaling.gd` (the ramp), `test_generated_pickups.gd` (a solo reef thins)
- [ ] 3.4 Not done: pick-up counts and harvest holds, wear per arrival, flotsam, raid numbers and the per-head factor were read and left; each is a 10-minute measurement (design.md "Not done")

## 4. Write-up
- [x] 4.1 `la-travesia` delta `specs/island-generation/spec.md` "The ramp on land": 10% → 20%, both scenarios' numbers, edited in place
- [x] 4.2 `docs/GAME_DESIGN.md`: the per-head scaling line (20% per stage)
- [x] 4.3 `TASKS.md` Milestone C

## 5. Tests run (single files, Linux, Godot 4.7.2)
- [x] `test_run_bot.gd` 5/5, `test_suite_integrity.gd` 4/4, `test_difficulty_scaling.gd` 10/10, `test_generated_pickups.gd` 8/8, `test_island_generator_net.gd` 7/7, `test_island_pois.gd` 8/8, `test_la_travesia_net.gd` 2/2, `test_island_zones.gd` 10/10 (on the unchanged reef)
- [ ] The whole suite (the coordinator's)
