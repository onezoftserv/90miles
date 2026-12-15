# Tasks

Third DST pass, built 2026-12-11 without owner answers (calls in proposal.md).

## 1. Rules and data

- [x] 1.1 `PeleaTuning`, `pelea_tuning.tres`; crab, hutía and shark health and loot; Ex-militar `MELEE_DAMAGE`. Verified by `test_la_pelea.gd`, `test_content_validator.gd`.
- [x] 1.2 `Pelea` rules and the host's swing. Verified by `test_la_pelea.gd` (1 player, offline).

## 2. Creatures

- [x] 2.1 `Creature.struck`, `_die`, `hit_serial`; `CreatureBrain.on_struck`, `SwoopSteal.on_struck`; `RunRecord.kills`. Verified by `test_la_pelea.gd`, `test_night_thief.gd`, `test_night_raid.gd`.
- [x] 2.2 `HitFlash`, `DeathPuff`. Verified by `test_la_pelea_net.gd` (the client sees the hit and the death).

## 3. Input and session

- [x] 3.1 `attack` action, `PlayerInput`, controls card row, `docs/CONTROLS.md`. Verified by `test_input_map_hud.gd`, `test_controls_card.gd`, `test_la_pelea_solo.gd`.
- [x] 3.2 `CoopSession.attack`, `request_attack`, `attack_for`, `show_swing`, `show_kill`. Verified by `test_la_pelea_solo.gd` (1 player through the session), `test_la_pelea_net.gd` (host and client over ENet).
- [x] 3.3 The full suite on the branch. (ticked at the archive, 2026-12-15: the change is on main, merged through its pull request's CI)

## 4. After playing

- [x] 4.1 Swing and hit sounds (no cue yet): `swing`, `hit_flesh`, `hit_shell`, `hit_fish` by `la-bulla` (#166).
- [x] 4.2 A swing pose in the player frames (an arc is drawn today): decided in `el-golpe` (2026-12-13) to draw the swung item sweeping with the arc instead of new body frames (its design.md D1).
