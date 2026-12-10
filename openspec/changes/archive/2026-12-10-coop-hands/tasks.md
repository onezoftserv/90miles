# Tasks: coop-hands

## 1. Hand-over
- [x] 1.1 `Inventory.room_for` and `Inventory.hand_unit` (one unit, with its uses left, all or nothing)
- [x] 1.2 `HandOver` (`game/scripts/interaction/hand_over.gd`): `receiver`, `check`, `give`, `refusal_line`
- [x] 1.3 `CoopSession.give_item`, `request_give`, `give_for`, `show_handed`, `receive_give_refused`; signals `item_handed`, `give_refused`
- [x] 1.4 Input action `give_item` (G, gamepad Y) in `project.godot`
- [x] 1.5 `InventoryStrip`: the give button's hold and ring, the give key on the item line, the refusal lines
- [x] 1.6 `ChangeFloats`: "-1 <item>" over the giver and "+1 <item>" over the receiver
- [x] 1.7 `hud_text.tres`: `give`, `give_float`, `gave_float`, `give_full`, `give_heavy`, `give_keepsake`

## 2. Revive pays, the downed cost
- [x] 2.1 `party_tuning.tres` "Hands": `revive_morale`, `downed_teammate_morale_per_s`
- [x] 2.2 `CoopSession.use_for` pays the reviver
- [x] 2.3 `MeterContext.downed_morale_drain_per_s`, `SurvivalRules.morale_rate`, `PlayerBody._downed_teammates`

## 3. Raft stations
- [x] 3.1 `crossing_tuning.tres` "Stations": `vigia_stand_s`, `vigia_lead_s`, `vigia_reach_tiles`, `achique_window_s`, `achique_hold_factor`
- [x] 3.2 `Crossing`: `bow_spot`, the watch (`_watch_bow`), `lookout`, `early`, the earlier fin, `bailers`, `plug_hold_s_for`, the "crew" part of the play state
- [x] 3.3 `Interactable.hold_time_for`, used by `InteractionHold`, `PressTimer.lock` and `RescuePoint`
- [x] 3.4 `CrossingHud`: the earlier squall lines, the early fin, the early rock and debris lines, the lookout's line; `crossing_text.tres`
- [x] 3.5 `CrossingHazards`: the early mark at the north edge and the bow spot's mark

## 4. Who needs it more
- [x] 4.1 `HandOver.needier`, thresholds in `party_tuning.tres`, line `needs_more` in `hud_text.tres`, shown by `InventoryStrip`

## 5. Tests
- [x] 5.1 `test_coop_hands_solo.gd`: every rule with exactly 1 player, offline
- [x] 5.2 `test_coop_hands.gd`: the host's side of every rule with a teammate
- [x] 5.3 `test_coop_hands_net.gd`: host and client: hand-over both ways, a refused hand-over, the reviver's morale, the downed drain, the vigía's earlier warning on both peers
- [x] 5.4 The existing test files that reference the changed code still pass

## 6. Docs
- [x] 6.1 `docs/GAME_DESIGN.md` §10 "Co-op rules", `docs/CONTROLS.md`
- [ ] 6.2 `TASKS.md` (left to the session that merges the parallel slices)

## 7. Not in this change
- [x] 7.1 A row for the give button on the controls card (`controls_card.gd`): "Dar objeto", G and Y, marked "(en grupo)" on the title and left out of a solo run (2026-12-10, with `libreta-page`)
- [ ] 7.2 The snapshot for a joiner carries the "crew" state (today it arrives with the next resync, within 1 s). Checked 2026-12-10 (`test_journey_hud_net.gd`): a player who joins during a crossing is not aboard, stands on the island left and reads its mile with no raft chip, so no stale crew state reaches their HUD
- [ ] 7.3 The owner's voice pass on the new lines
- [ ] 7.4 Run host + client on two machines
