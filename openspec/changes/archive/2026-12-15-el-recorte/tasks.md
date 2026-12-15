# Tasks: el-recorte

## 1. The ramp

- [x] 1.1 Set `party_tuning.tres` `thin_per_stage` 0.2 → 0.3 and name the step in `DifficultyScaling.thin`'s doc comment; verify `test_difficulty_scaling.gd` (5, 4, 2, 1, 1 coconuts and 2, 1, 1, 1, 1 cups for a lone grove of 5 and seep of 2 at stages 0 to 4; four players' 8 coconuts at stage 2 and the fifth's 4 from stage 3; `thin` 1, 0.7, 0.4, 0.2, 0.2) passes
- [x] 1.2 Re-pin a solo reef's stock by stage; verify `test_generated_pickups.gd` "a solo reef thins with the stage" (4, 2, 1, 1 coconuts and 1, 1, 1, 1 cups on islands 3 to 6, driftwood 8 and rope 9 on each) passes with exactly 1 player, offline
- [x] 1.3 Re-pin island 3's trap lobsters (2 × 0.7 rounds to 1); verify `test_harvest_holds.gd` passes
- [x] 1.4 Play `test_run_bot.gd`'s seed on the new stock and record the check in its pin comment (re-pin only if it misses a band); verify the test passes

## 2. Measurement and docs

- [x] 2.1 Measure every la-medida row at 0.3 against 0.2 on the shipped norte clock (careful with and without the still, veteran and novice solo over seeds 1-40 or 1-20, careful and veteran four over seeds 1-20); record the table and the seeds that changed in design.md with the logs in the project files under `el-norte/combined/`
- [x] 2.2 Update `docs/GAME_DESIGN.md` §10 "Co-op rules" (30% a stage, a lone player's 4, 2, 1, 1 coconuts and 1 cup a reef, four players' 4 coconuts on the last two reefs) and §5 "El norte" (the numbers with the thinner reefs), and `TASKS.md`; verify the numbers match `party_tuning.tres` and design.md

## 3. Integration

- [x] 3.1 Import twice, smoke run and the related unit tests (the reef, stock, water, norte and run-bot test files) on main with this change; verify all pass and `openspec validate el-recorte` is valid (24 related files, 211 tests, on main 50fd318 + `el-norte`; after rebasing on main 21a1b3b with #210 and #212, the 7 changed or nearest files, 46 tests, `test_run_bot`'s seed 14 playing the same run)
