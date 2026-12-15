# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `StirData` (a data part) and `CreatureData` "Stir, sleep and shape": `stir`, `drawn_shape`. Verified by `test_data_classes.gd`, `test_content_validator.gd`.
- [x] 1.2 `crab_nest.tres` stir rules; new `gull_colony.tres`, `fisherman_dog.tres`. Verified by `test_noisy_nests.gd`.
- [x] 1.3 `CreaturePostRule`, `CreaturePostTable`, `resources/creature_posts.tres`. Verified by `test_perro_flaco.gd` (the posts test).

## 2. Host

- [x] 2.1 `Stir`: the meter, the steps, the swarm (call out, noise), calling home and collecting. Verified by `test_noisy_nests.gd`.
- [x] 2.2 `Creature`: `stir_level` synced, the meter ticked in `advance`, the world's noises heard; `CreatureBrain.can_stir`, `Nest.can_stir`. Existing `test_night_raid.gd`, `test_raid_director.gd`, `test_raid_net.gd`, `test_creature_net.gd` green.
- [x] 2.3 `CreaturePosts`, called by `CreatureSpawner.spawn_permanent`. Existing `test_creature_spawner.gd`, `test_island_creatures.gd` green.

## 3. Every peer

- [x] 3.1 `CreatureMood` (`Mood` in creature.tscn): rustle, alert, swarm; the shapes of the colony and the dogs; the rustle cue. Verified by `test_noisy_nests.gd`.

## 4. Not done

- [ ] 4.1 A bark and a gull scream cue: the bank has none, so they are drawn and silent.
- [ ] 4.2 Art for the colony and the tied dog (simple shapes now).
- [x] 4.3 A host-and-client test of `stir_level` (it rides the same synchronizer `windup` does, which `test_creature_tells_net.gd` covers). Done: `test_noisy_nests_net.gd` over ENet (2026-12-15).
- [ ] 4.4 `docs/BESTIARY.md` and `TASKS.md` lines (left to the session that merges the parallel slices).
