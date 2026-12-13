# Tasks: la-sequia

## 1. The ramp

- [x] 1.1 Add `thin_floor_share` to `PartyTuning` and stop `DifficultyScaling.thin` at it; verify `test_difficulty_scaling.gd` (the ramp from stage 1, the share holding at stage 3 for four, no floor share no floor) passes
- [x] 1.2 Set `party_tuning.tres` to `thin_after_stage` 0 and `thin_floor_share` 0.2 (`thin_per_stage` stays 0.2 after 0.3 was measured on the merged code); verify `test_generated_pickups.gd` "a solo reef thins with the stage" (4, 3, 2, 1 coconuts and 2, 1, 1, 1 cups on islands 3 to 6) and `test_la_travesia_net.gd` (2 seep cups for two on the first reef) pass
- [x] 1.3 Raise `consumable_per_extra_player` 0.8 → 1.0 (a full share a head) and re-pin the party counts; verify `test_difficulty_scaling.gd` (×2, ×3, ×4; 4 coconuts of a grove of 5 for four on the last reefs), `test_la_travesia_net.gd` (14 coconuts on the sandbar for two), `test_generated_pickups.gd` (40 on the coast cay for four) and `test_structure_sync.gd` (a palm bound of 8) pass

## 2. The careful bot

- [x] 2.1 Spoilage-aware drinking and eating in `run_bot.gd` (no podrido stack, pasado first for the careful player); verify `test_run_bot.gd` passes
- [x] 2.2 The still's cup wait before a launch, the full-bag guard, daylight-only stills and no second still after the launch take-down; verify a careful four run of seed 3 has no take-down loop in `--events`
- [x] 2.3 Still cells kept 3.5 tiles from structures and two reaches from other interact points, planned cells reserved; verify careful four seeds 1-8 log no "its still is gone"
- [x] 2.4 Re-pin `test_run_bot.gd` on the merged main if its seed no longer meets the bands; verify the test passes (seed 39 still meets every band at 0.2 a stage: 6 islands in 3,684 game s, 4 long stays of 430 s or more, 7 mends; at 0.3 it did not, 8 islands in 5,830 s; of the 32 seeds of 1 to 40 run through the test's setup, 3, 4, 7, 14, 32, 37 and 39 meet them)

## 3. Measurement and docs

- [x] 3.1 Measure careful (with and without the still), veteran and novice solo over seeds 1-40 at the chosen ramp (0.2) and the alternatives (0.3, 0.4, 0.6, 0.8, a 210 s still, a one-cup still); record them in design.md with the logs in the project files under `la-sequia/`
- [x] 3.2 Measure careful, veteran and novice four with the capture-loop fix (PR #196) at the chosen numbers; record them in design.md (careful 10/20, veteran 12/20, novice 0/20 at 0.2 and 1.0 a head)
- [x] 3.3 Update `docs/GAME_DESIGN.md` (difficulty per head and ramp) and `TASKS.md`; verify the numbers match `party_tuning.tres`

## 4. Integration

- [x] 4.1 Import twice, smoke run and the related unit tests on the merged main; verify all pass and `openspec validate la-sequia` is valid (42 related test files, 428 tests, on main 51c3d1a; 13 files, 115 tests, after rebasing on 87e83f4)
