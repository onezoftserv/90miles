# Tasks

Built on 2026-12-08 on `claude/project-thread-3u4dwd` without waiting for owner answers (owner, 2026-12-08). The calls are in design.md "Decisions".

## 1. Data

- [x] 1.1 `ThreatTuning` and `game/resources/threat_tuning.tres` with every number, both lines and the cue id. Verified by `test_raid_director.gd` (warning by stage, wave by stage and party, growth).
- [x] 1.2 Append `NIGHT_RAID` and `NEST` to `CreatureData.Behavior`; add `interact_hold_s` and `interact_prompt_id`. Add `raid_crab.tres` and `crab_nest.tres`. Verified by `test_data_classes.gd`, `test_content_validator.gd` and `test_creature_content.gd`.
- [x] 1.3 The nest's sheet and frames (`crab_nest.png`, hand-drawn, master palette, black outline), art entries for both creatures and the licence line. Verified by `test_art_tracked.gd`, `test_creature_art.gd` and `test_art_credits.gd`.

## 2. The raider and the nest

- [x] 2.1 `NightRaid` brain: gather, march, windup and bite, steal from the bag or the ground and carry home, hold at water, light and raft, retreat. `CreatureNav.dry()`, `CreatureWorld.is_sheltered`. Verified by `test_night_raid.gd` (13 tests, 1 player each).
- [x] 2.2 `Nest` brain: states, nights grown, the kick. `Creature` reads the hold and the verb from data and offers the interaction only while the brain allows, on every peer. Verified by `test_raid_director.gd`.

## 3. The raid

- [x] 3.1 `RaidDirector` owned by `CreatureSpawner`: nest placement, the night's delay, warning, release, call home, growth, seeded stream. `SandbarIsland` passes the island's index. Verified by `test_raid_director.gd` (19 tests: no raid on island 1, the token raid, the lead, stage 4, the party, do-nothing and shallows survival, dawn, growth and kick).
- [x] 3.2 `RaidWarning` under the run HUD; the verb "Desbaratar" in `hud_text.tres`. Verified by `test_raid_net.gd` (a client sees the nest, the warning and the crabs; a solo player's own HUD).

## 4. Documents

- [x] 4.1 `docs/BESTIARY.md` "La cangrejera" and `docs/GAME_DESIGN.md` §9.
- [ ] 4.2 `TASKS.md` entry and the full suite: left to the session that merges the four parallel slices.

## 5. After playing (owner)

- [ ] 5.1 Play two nights on a reef solo and with two players; retune `threat_tuning.tres`.
- [ ] 5.2 Decide: a fire without a bench (its own crafting change), a raid sound, a red raid crab, a mark on the horizon band.
