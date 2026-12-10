# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `CreatureData.Behavior.STRAY_FOLLOW` (appended); `creatures/stray_dog.tres`; its row in `creature_posts.tres`. `test_creature_content.gd` re-pinned (the last behavior). Verified by `test_perro_flaco.gd`, `test_content_validator.gd`.

## 2. Host

- [x] 2.1 `StrayFollow`: wander, fed, follow on land, hungry, leave, fed again. Verified by `test_perro_flaco.gd`.
- [x] 2.2 The bark: `CreatureWorld.threats`, the early radius, facing, the cooldown, the noise on the bus, no bark at a sleeper or at a shark from the shore. Verified by `test_perro_flaco.gd`.
- [x] 2.3 `CreatureBrain.fed`; `Creature.voice_serial` synced.

## 3. Every peer

- [x] 3.1 `CreatureMood`: the dog's shape, the bark's rings and word, the hungry dots. Verified by `test_perro_flaco.gd`.
- [x] 3.2 The feeding prompt only with food in hand (`CreatureHandle`). Verified by `test_perro_flaco.gd`.

## 4. Not done

- [ ] 4.1 The dog on the raft: it stays on its island (design decision 6).
- [ ] 4.2 A bark cue (drawn and silent now) and the dog's art (a simple shape now).
- [ ] 4.3 A host-and-client test with a real patrol boat answering a bark (the boat's own noise rule is tested against the bark's radius).
- [ ] 4.4 `docs/BESTIARY.md` and `TASKS.md` lines (left to the merging session).
