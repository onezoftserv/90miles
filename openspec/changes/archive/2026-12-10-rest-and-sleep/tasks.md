# Tasks

Built on 2026-12-10 in the wave-2 shared checkout without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `RestTuning` and `resources/rest_tuning.tres`. Verified by `test_rest_and_sleep_solo.gd` (the numbers).
- [x] 1.2 `hud_text.tres`: the 18 `rest_*` lines, Spanish and English. Verified by `test_rest_and_sleep_solo.gd` (every line in both languages), `test_hud_text.gd`.
- [x] 1.3 Input action `rest` (R, RS) in `project.godot`; the Controles card's row. Verified by `test_controls_card.gd`, `test_player_input.gd`.

## 2. Meters and body

- [x] 2.1 `SurvivalMeters.rest`; `sleep_night()` called at dawn. Verified by `test_rest_and_sleep_solo.gd`, `test_survival_meters.gd`.
- [x] 2.2 `PlayerBody.rest_state`: a resting body lies still. Verified by `test_rest_and_sleep_solo.gd`.

## 3. The keeper (host)

- [x] 3.1 `RestKeeper`: siesta rules, refusals, waking by press, intent, hit, hour and thirst.
- [x] 3.2 Night sleep: fire or roof, everyone asleep, the rate switch, waking by threat and by a dead fire, dawn.
- [x] 3.3 `SandbarIsland.furnish` adds it on every island, the hut as its roof.

## 4. Every peer

- [x] 4.1 `receive_rest`, `receive_note`, the joiner's state. Verified by `test_rest_and_sleep_net.gd`.
- [x] 4.2 Eyes closed with `ScreenFade`, `RestOverlay`'s lines, the "z z" mark, the hint.

## 5. Tests

- [x] 5.1 `test_rest_and_sleep_solo.gd`: exactly 1 player, offline.
- [x] 5.2 `test_rest_and_sleep_net.gd`: a host and one client.
- [x] 5.3 `test_rest_and_sleep_island.gd`: 1 player, offline, through the shell on the real sandbar (the keeper is furnished, the hut is a roof, the shell's fade, the island's raid stage, the pace restored when the run is left).

## 6. Left open

- [ ] 6.1 Play a night and a siesta on a real screen: the overlay over the fade, the hint's place under the objective row, the feel of 6 times.
- [ ] 6.2 Read how Shattered Pixel Dungeon, Brogue CE and DCSS interrupt resting (`reference/` is not cloned here) and record files and functions in design.md.
- [ ] 6.3 A lying-down pose in the player look; a sound for lying down and for waking.
- [ ] 6.4 A test with a real patrol squad landing waking a sleeper, and a whole slept night through the real `RaidDirector` countdown (today `test_rest_and_sleep_island.gd` sets the island's raid stage by hand; the squad branch of `RestKeeper.island_threat` is exercised only in the game).
- [ ] 6.5 Sleep that heals for hunger (the DST note in `docs/REFERENCE_DST.md`), if the owner wants it.
