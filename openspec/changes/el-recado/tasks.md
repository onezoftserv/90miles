# Tasks: el-recado

## 1. Tuning

- [x] 1.1 `NorteTuning.seconds_to` and `seconds_to_clouds` (design.md D4).

## 2. Run bot

- [x] 2.1 `RunBot.norte_read` (on), `_clouds_left_s`: careful only, from norte level 1 (D1, D3).
- [x] 2.2 `_set_still` skips a still the grey sky would stop, for the rest of the island (D2); `_cup_worth_waiting` waits only for a cup due before it.
- [x] 2.3 `run_bot_table --norte-read=0|1`.

## 3. Measure (seeds 1-40 solo, 1-20 four, `--policies=attentive --water=1`, main + this branch's queue)

- [x] 3.1 Solo, `--sight=11` (la-medida's careful): el-norte's bot 19/40, el-recado's bot 21/40 (drowning 6 to 3), both in band; no still 20/40 on main (rebalance thread). Without `--sight` (all-seeing, not the band's player): 30/40 and 32/40, no still 32/40.
- [x] 3.2 Four (without `--sight`): el-norte's bot 12/20, el-recado's bot 13/20 (thirst 4 and 4).

## 4. Tests

- [x] 4.1 `test_el_recado_solo.gd` (1 player, offline): seconds for one player and four, INF before the reef and past the last level, the clouds' seconds, the bot reads it only when careful, asked and after level 1.
- [x] 4.2 `test_run_bot.gd` passes unchanged on seed 14.

