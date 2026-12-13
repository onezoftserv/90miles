# Tasks: quemao

## 1. The rules

- [x] 1.1 `SurvivalTuning`: `sunburn_s` (720) and `sunburn_heat_rise_factor` (1.5) in the Statuses group; `survival_tuning.tres` sets them.
- [x] 1.2 `SurvivalMeters`: `status_duration_s(SUNBURN)` is `sunburn_s`; the sun's burn in `tick` (Calor at the mark in direct sun holds the burn at full); the burnt heat factor after the soaked one; a drain that runs for its own seconds (`_status_drain_left_s`); a restart that keeps the longer time; the synced `burn_left_s` written with the status's time.
- [x] 1.3 `player.tscn`: sync `SurvivalMeters:burn_left_s` (spawn, on change).

## 2. What the player sees and hears

- [x] 2.1 `MetersHud`: the "Quemao" bar is `burn_left_s / sunburn_s`.
- [x] 2.2 `MeterVoices`: the `burnt` line once per burn on every peer; `meter_voices.tres` gains the set (two lines, Spanish and English, Cuban speech).

## 3. Tests

- [x] 3.1 `test_quemao.gd`: the numbers are data; Calor 100 in direct sun burns and holds the time; shade, water and night do not; the burn ends after a day; the rise ×1.5 and the fall unchanged; with soak both factors; the next noon's sunstroke at 90 s; a guao touch keeps a sun burn's time and drains only its 10; the sun on a guao burn holds a day and stops the drain at 20 s; sábila cures it; the HUD bar; `burn_left_s` synced; the line said once.
- [x] 3.2 `test_quemao_solo.gd`: exactly 1 player, offline, through the real shell on the sandbar at noon: sunstroke burns, the "Quemao" row with a full bar, one line over the player; out of the sun the bar empties; sábila ends it.
- [x] 3.3 `test_quemao_net.gd`: a client's HUD shows the host's burn with its time, and loses it with the cure.

## 4. Checks

- [x] 4.1 `openspec validate quemao`; import twice with no ERROR; smoke 0 problems.
- [x] 4.2 The meters, statuses, HUD, voice and item-use test files (94 files, 936 tests): 935 passed on the first run; the one failure was `test_player_state_sync`'s list of synced fields, which now names `burn_left_s`, re-run green.
- [x] 4.3 Run bot against la-medida's bands (careful solo, careful four, veteran, novice), before and after. On main 10e0342 without and with quemao: careful solo 20/40 and 22/40, veteran 21/40 and 21/40, novice 0/20 and 0/20 (careful four 9/20 before).
