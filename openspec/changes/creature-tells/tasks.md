# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `CreatureData` "Tells" group: `leash_tiles`, `give_up_s`, `give_up_rest_s`, `give_up_sound_id`, `give_up_sound_db`, `pack_call_tiles`, `pack_call_max`, `windup_s`, `scare_radius_tiles`. Verified by `test_data_classes.gd`, `test_creature_content.gd`, `test_content_validator.gd`.
- [x] 1.2 Values in `land_crab.tres`, `raid_crab.tres`, `reef_shark.tres`, `patrol_boat.tres`, `shore_soldier.tres`; the codex lines of the two crabs say how a chase ends. Verified by `test_creature_tells.gd`.
- [x] 1.3 `WildlifeKind`, `WildlifeTuning`, `resources/wildlife_tuning.tres` (shore gull, sand crab). Verified by `test_wildlife.gd`.

## 2. Se cansan y se van

- [x] 2.1 `CreatureBrain`: chase, leash, out of reach, give-up steps, pack call; `CreatureWorld.pack_of`; `Creature.GROUP`. Verified by `test_creature_tells.gd`.
- [x] 2.2 `NightThief`: CHASE, GIVE_UP, HOME after a pinch lands; the pack joins. Existing `test_night_thief.gd` unchanged and green.
- [x] 2.3 `NightRaid`: the chase in sight, GIVE_UP at the water or the leash, home, rest, out again; the pack turns on the caller's player. Existing `test_night_raid.gd`, `test_raid_director.gd`, `test_raid_net.gd` unchanged and green.
- [x] 2.4 `PatrolCircleStrike`: GIVE_UP at the shore margin or the leash. Existing `test_patrol_circle_strike.gd` unchanged and green.

## 3. Drawn windups

- [x] 3.1 `Creature.windup`, synced; written by `NightRaid`, `NightThief`, `PatrolCircleStrike` and `CreatureThreats` (the crossing's shark). Verified by `test_creature_tells.gd`, `test_creature_tells_net.gd`, `test_creature_tell_look.gd`.
- [x] 3.2 `CreatureTell` (`Tell` in creature.tscn): claws, fin, the give-up dots, the tint, the give-up sound. Verified by `test_creature_tell_look.gd`.

## 4. La desbandada

- [x] 4.1 `WildlifeCritter`: stand, startle, flee (fly or burrow), away, return, sidestep, phases. Verified by `test_wildlife.gd`.
- [x] 4.2 `WildlifeView` (`Wildlife` in sandbar_island.tscn and crossing.tscn): the island's spots, the flyers beside the vessel, the threats read from the session. Verified by `test_wildlife.gd` (solo island, solo crossing) and `test_art_sim_invariance.gd`, `test_draw_order.gd`, `test_crossing_art.gd` unchanged and green.

## 5. Not done

- [ ] 5.1 The gull's freeze before a swoop (proposal, call 4).
- [ ] 5.2 A sound for the scatter: `WildlifeKind.scatter_sound_id` is empty; the bank has no wing or scuttle cue.
- [ ] 5.3 The cutter: not in the game yet (proposal, call 5).
- [ ] 5.4 `docs/BESTIARY.md` and `TASKS.md` lines (left to the session that merges the parallel slices).
- [ ] 5.5 The full suite on the merged branch (run by the lead).

## 6. After playing (owner)

- [ ] 6.1 A raid with the water close by: do raiders that go home and come back feel right, or too easy?
- [ ] 6.2 Are the half-size sand crabs told apart from the thieves at a glance? Is five gulls and seven crabs an island too many?
