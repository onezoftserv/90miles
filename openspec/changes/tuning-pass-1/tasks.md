# Tasks: tuning-pass-1

Built 2026-12-10 on `claude/project-thread-3u4dwd` (HEAD 1d5d230), in a checkout shared with `loose-ends`: single test files were run, not the whole suite (the coordinator runs it), and nothing was committed.

## 1. Baseline
- [x] 1.1 Re-run on this checkout, seeds 1–20: careful 1, careful 4, rusher 1 (design.md "Before and after"); it matches `run-bot`'s table

## 2. Bugs
- [x] 2.1 `CreatureWorld.prey()`; `NightThief` and `NightRaid` read it: a captive or a taken player is never pinched, bitten or robbed by a crab
- [x] 2.2 `ThreatTuning.thief_bites` (3) and `threat_tuning.tres`: a land crab pinches 3 times, runs off and leaves players alone
- [x] 2.3 `run_bot_table.gd`: the sea loop is stopped before `quit`; the scene exits with no "resources still in use"
- [x] 2.4 `run_bot.gd`, `run_bot_table.gd`: the `profile` flag and its timers removed
- [x] 2.5 The import run: `test_run_bot.gd.uid` and `test_harvest_holds.gd.uid` exist

## 3. The calls
- [x] 3.1 Mends: `raft_mend.tres` `integrity_delta` 20 → 35 (+40 measured and rejected)
- [x] 3.2 Water: `sandbar.tres` `coconut_total` 10 → 7; the coast cay, the reefs, the seep and the lagoon measured and left
- [x] 3.3 The knife: `coco.tres` third use (6 s, thirst +10, no condition) and both descriptions; `UsePlan.first_open_use`
- [x] 3.4 The rusher: the bot's rusher mends a raft under the warning (`launch_warn_below`), up to it; the game unchanged
- [x] 3.5 Harvest holds: `CraftingTuning.harvest_hold_s` and `harvest_hold()`, `crafting_tuning.tres`, `WorldItem.harvest_hold_s`, `CoopSession.spawn_pickup(…, hold_s)`, `SandbarIsland` lays and refills with it
- [ ] 3.6 Not done: the bot does not light the fogatica (design.md call 7)

## 4. The bot
- [x] 4.1 Cracks a coconut when the knife's holder is more than 8 tiles away; picks a carried source by the use that goes through now
- [x] 4.2 Holds a pick-up for its harvest hold
- [x] 4.3 `run_bot_table.gd`: `--set=<resource>:<property path>=<value>`; the row prints mends per win and thirsty islands of won runs

## 5. Tests
- [x] 5.1 New: `test_harvest_holds.gd` (7 cases: the shipped holds, the lookup, a reef's pick-ups, the first two islands, a lobster's hold on the real body, the spawn bound, the tour band)
- [x] 5.2 Added to: `test_night_thief.gd` (3), `test_night_raid.gd` (2), `test_use_plan.gd` (3)
- [x] 5.3 Re-pinned, each with a dated reason: `test_raft_mend.gd`, `test_vessel_recipes.gd`, `test_las_amarras.gd`, `test_la_travesia_run_solo.gd` (a mend's +35); `test_island_layout.gd`, `test_survival_solo.gd`, `test_la_travesia_net.gd` (the sandbar's 7 coconuts); `test_run_bot.gd` (the rusher's mends, a careful run's mends)
- [x] 5.4 No reef hash re-recorded: `reef_traps.tres` and the POI files are unchanged, and a hold is not part of a layout
- [x] 5.5 Run, single files: see "Tests run" below
- [ ] 5.6 The whole GUT suite, the import and the smoke run (the coordinator's)
- [ ] 5.7 Host and client by hand: a client's hold ring on a lobster, a client cracking a coconut

## 6. Write-up
- [x] 6.1 This change's deltas: `specs/creatures-ai`, `specs/crafting-inventory`, `specs/inventory-hud`, `specs/island-generation`
- [x] 6.2 Other changes' deltas, in place: `island-stop` `specs/escape-routes/spec.md` (+35; 83; 100), `la-travesia` `specs/crossing/spec.md` (+35; one mend to 40)
- [x] 6.3 `docs/GAME_DESIGN.md` (the mend, the sandbar's coconuts and the solo sentence, land crabs), `docs/ISLANDS.md` (coconuts, the tour with holds), `docs/BESTIARY.md` (land crabs), `docs/ITEMS.md` (the coconut's rock)
- [x] 6.4 `TASKS.md` Milestone C
- [ ] 6.5 `openspec validate tuning-pass-1 --type change --strict` (the CLI is not installed in this container)

## 7. Open, for the owner
- [ ] 7.1 The sandbar at 7 coconuts replaces the 2026-11-05 "3 days on 9 of 10" (now 2 days on 4 of 7)
- [ ] 7.2 Two thirsty islands for a careful lone player, the first two; the reefs do not go thirsty without killing
- [ ] 7.3 The launch warning at a fixed 50 is too low for the late reefs' wear (design.md call 1)
- [ ] 7.4 A cracked coconut gives no food: is that the right price?

## Tests run (single files, Linux, Godot 4.7.2)

Run one file at a time with GUT on Godot 4.7.2 (Linux, headless); the full suite was left to the lead.

- Batches, all passing: the 52 files that load the sandbar, 61 other files that reference a changed script or resource, and 32 extras (content, journey, run_*, shell_*, survival_*, palm, raid, `test_suite_integrity`).
- Re-run after the last edit, all passing: `test_harvest_holds` 7/7, `test_run_bot` 5/5, `test_use_plan` 13/13, `test_use_button_solo` 19/19, `test_night_thief` 10/10, `test_night_raid` 15/15, `test_raft_mend` 17/17, `test_vessel_recipes` 6/6, `test_las_amarras` 6/6, `test_la_travesia_run_solo` 2/2, `test_la_travesia_net` 2/2, `test_raft_fittings` 14/14, `test_raft_job_net` 5/5, `test_sandbar_island` 9/9, `test_survival_solo` 5/5, `test_structure_sync_net` 12/12, `test_island_layout` 32/32, `test_island_zones` 10/10, `test_generated_pickups` 8/8, `test_difficulty_scaling` 10/10, `test_crossing_fittings` 17/17, `test_raft_list` 9/9.
- Import clean on the second pass; smoke run "10 frames, 0 problem(s)"; the manual bot table scene exits with no leak warning.
- Not run: the full suite, a host + client session by hand, `openspec validate` (CLI not installed here).
- The "Four players and one knife" scenario is covered only through its parts (the fallback use in `test_use_plan` and `test_use_button_solo`); no 4-player test drives it end to end.
