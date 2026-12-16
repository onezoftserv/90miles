# Tasks

Built 2026-12-16 without waiting for owner answers (the owner's standing word: build, merge once checks pass).

## 1. The scoop

- [x] 1.1 `FoodTuning` "Seawater" group and its values in `food_tuning.tres`.
- [x] 1.2 `HandWork` SCOOP: `can_scoop`, its hold, its prompt (`sea_scoop` in `hud_text.tres`), the cup on the host.

## 2. Tests

- [x] 2.1 `test_agua_de_mar.gd`: the numbers are data; 1 player, offline, in the shallows with a jug fills one cup with a full hold, nothing with a short one, keeps the jug, and gets no offer on dry sand or with an empty hand.
- [x] 2.2 `test_item_sources.gd`: the sea cup's source is read from `food_tuning`; `WAITS_ON` is empty.
- [x] 2.3 Import, smoke run and GUT (CI).
