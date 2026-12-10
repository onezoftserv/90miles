# Tasks

Built on 2026-12-10 in the shared checkout (wave 3), without waiting for owner answers. The calls are in proposal.md.

## 1. Data

- [x] 1.1 `ItemData.kept_overboard`; `knife.tres` sets it. Verified by `test_data_classes.gd`, `test_lo_que_se_lleva_el_mar.gd`.
- [x] 1.2 `OverboardTuning` and `resources/overboard_tuning.tres` (numbers and the two lines, es/en).

## 2. Crossing

- [x] 2.1 `CrossingOverboard`: drop on `throw_in`, float astern in the rider's lane, sink, swimmer's touch, uses and freshness kept. Verified by `test_lo_que_se_lleva_el_mar.gd` (1 player, offline).
- [x] 2.2 `AdriftPoint`: the mate's fish-out and the drawn item. Verified by the two-rider test in the same file.
- [x] 2.3 Play state `"adrift"`, validated on clients; rejoin rebind. Verified by `test_lo_que_se_lleva_el_mar.gd` and `test_crossing_sea_changes_net.gd` (host and client).
- [x] 2.4 HUD lines through `CrossingHud.current_line`.

## 3. Checks

- [x] 3.1 Every `test_crossing_*.gd` file, `test_run_bot.gd`, the import and the smoke run.
- [ ] 3.2 The full suite on the merged branch (the lead).

## 4. After playing (owner)

- [ ] 4.1 Is 6 s right; should only one unit of a stack drop; should a deliberate jump keep the item?
- [ ] 4.2 A splash sound and a hand-drawn float ring.
