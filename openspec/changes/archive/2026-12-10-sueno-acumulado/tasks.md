# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `items/carnada_dormida.tres`, `recipes/carnada_dormida.tres`. Verified by `test_sueno_acumulado.gd`, `test_content_validator.gd`.
- [x] 1.2 `CreatureData.sleep_repeat_factor`, `sleep_min_s`; `StirData.only_asleep`; `ITEM_FED` to `SLEEP` counters on `crab_nest.tres`, `reef_shark.tres`, `fisherman_dog.tres`. Verified by `test_sueno_acumulado.gd`.
- [x] 1.3 Prompt verbs `feed_bait`, `feed_creature` in `hud_text.tres`. Verified by `test_hud_text.gd`.

## 2. Host

- [x] 2.1 `Feeding`: the counter for the item in hand, the hand-over, the reach of a creature that moves. Verified by `test_sueno_acumulado.gd`.
- [x] 2.2 `Creature`: `asleep` synced, `sleep_for`, `sleep_length`, `wake`; the brain does not run asleep; `shoo` tries the feeding first. Existing `test_patrol_circle_strike.gd`, `test_creature_tells.gd` green.
- [x] 2.3 `Stir` wakes a sleeper at the alert step and never swarms one. Verified by `test_sueno_acumulado.gd`.
- [x] 2.4 `RaidDirector` holds the night's wait while its nest sleeps. Verified by `test_sueno_acumulado.gd`; existing `test_raid_director.gd` green.

## 3. Every peer

- [x] 3.1 `CreatureHandle` (the prompt and hold follow the hand); `CreatureMood` draws the sleep. Verified by `test_sueno_acumulado.gd`.

## 4. Not done

- [ ] 4.1 The crocodile: not in the game yet.
- [ ] 4.2 The bait's own icon (the raw fish's now).
- [ ] 4.3 Making the bait on a reef (it is a bench recipe).
- [ ] 4.4 A host-and-client test of `asleep` (same synchronizer as `windup`).
- [ ] 4.5 `docs/BESTIARY.md`, `docs/ITEMS.md` and `TASKS.md` lines (left to the merging session).
