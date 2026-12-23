# Tasks: el-sueno-cunde

## 1. What a rest gives

- [x] 1.1 `RestKeeper`: energy each step asleep, in the bed and waiting; `sleep_night` and `sleep_energy` removed; the numbers in `rest_tuning.tres`.
- [x] 1.2 The hint, the full and hungry lines and dawn's line (`SleepLines`, `hud_text.tres`), both languages.
- [x] 1.3 `RestOverlay`: the energy bar over closed eyes.

- [x] 1.4 `RunSave`: energy as it was when the game closed.

## 2. The pace

- [x] 2.1 `sleep_rate` 20, `table_rate` 6, no step longer than `longest_step_s`.
- [x] 2.2 Real seconds for the line, the door, the crab, the fade, the "z" and the short lines.

## 3. Checks

- [x] 3.1 `test_el_sueno_cunde.gd` (1 player, offline), a client's bar in `test_rest_and_sleep_net.gd`, and the tests that held the old rule.
- [ ] 3.2 Played in real windows, alone and with two.
- [ ] 3.3 The run bot before and after.
