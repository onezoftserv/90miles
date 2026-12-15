# Tasks

Built on 2026-12-10 in the shared checkout (wave 3), without waiting for owner answers. The calls are in proposal.md.

## 1. Data

- [x] 1.1 `BottleTuning` and `resources/bottle_tuning.tres` (chance, wreck, every word, es/en).
- [x] 1.2 `crossing_tuning.tres`: `botella` as the last flotsam piece with weight 0. Re-pinned with dated comments: `test_crossing_beat_lanes.gd` (a piece that is no item), `test_crossing_art.gd` (its icon is the tuning's).

## 2. Crossing

- [x] 2.1 The plan's bottle (`CrossingPlan._roll_extras`, `find_piece`, `without_piece`). Verified by `test_botella_al_mar.gd` (200 seeds).
- [x] 2.2 `CrossingBottle`, `Crossing.take_flotsam` / `flotsam_name`, `CrossingHazards._texture`; the play state's `"bottle"`; the crossing line. Verified by `test_botella_al_mar.gd`.

## 3. The run

- [x] 3.1 `BotellaKeeper` attached in `game_shell.gd`; the note in the sign-note card; the libreta's line on closing it. Verified by `test_botella_al_mar.gd` (through the shell, 1 player, offline).
- [x] 3.2 The wreck on the next island: cell, pole, heavy find, pick-ups, the libreta's compass line, once a run, `receive_wreck` checks. Verified by the same file.
- [x] 3.3 A host-and-client test of `receive_wreck` over ENet (the message is checked through `apply_wreck` only). Done: `test_botella_al_mar_net.gd` over ENet (2026-12-15).

## 4. Checks

- [x] 4.1 Every `test_crossing_*.gd` file, `test_el_lanchero.gd`, `test_run_bot.gd`, the import and the smoke run.
- [ ] 4.2 The full suite on the merged branch (the lead).

## 5. After playing (owner)

- [ ] 5.1 Voice pass on the two notes and the libreta lines; is 15 % right; should the wreck sit in the shallows with a winch as the study says?
- [ ] 5.2 A bottle icon of its own and pole art.
