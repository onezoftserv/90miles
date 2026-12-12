# Tasks

Built 2026-12-12 after `marisol`. The calls are recorded in design.md, with no owner answers.

## 1. Alfredo as content

- [x] 1.1 `CompanionData.daily_item_id`, `daily_item_start`, `daily_item_max`, `daily_miss_health` and `Ability.IDENTIFY_PLANTS` (pure content fields). `resources/npcs/alfredo.tres` (rocks of a reef cay, islands 5-6, chance 0.2; HEAL_PER_NIGHT 60, no running, longest swim 20 tiles, his pills), `dialogue/alfredo_talk.tres`, `dialogue/alfredo_libreta.tres`, `scenes/npc/looks/alfredo.tres`. Dayana and El Chino at 0.4, Yusnavy and Tania at 0.25. Verified by `test_alfredo.gd` and `test_alfredo_solo.gd`.
- [x] 1.2 `items/pastillas_vencidas.tres` and its icon (own work, `tools/art/item_icons.json`, `art/items/License.txt`); Mirta and Tito sell it. Verified by `test_alfredo.gd`.

## 2. His skills

- [x] 2.1 `CompanionSkill.identifies_at`; `ItemCardText` shows an unknown plant's notes beside him. Verified by `test_alfredo_solo.gd` and `test_alfredo_net.gd`.
- [x] 2.2 HEAL_PER_NIGHT 60 through the existing night's rest. Verified by `test_alfredo.gd` and `test_alfredo_solo.gd`.

## 3. His need

- [x] 3.1 `CompanionState.doses` and `CompanionBody.doses` (synced); the keeper's `_take_dose` at dawn, the hand-over in `used`, `prompt_dose`; no regeneration while out (`CompanionVitals.step`); `CompanionNeed.DOSE`. Verified by `test_alfredo.gd`, `test_alfredo_solo.gd` and `test_alfredo_net.gd`.
- [x] 3.2 `CompanionKeeper.swims_too_far` in `may_ride` and `refuses`. Verified by `test_alfredo.gd` and `test_alfredo_solo.gd`.

## 4. The ending

- [x] 4.1 The `pier` slot in `ending_todos.tres` and `ending_los_que_llegamos.tres`; his chair lines (died, left behind). Verified by `test_alfredo.gd` and `test_alfredo_solo.gd`.

## 5. Checks

- [x] 5.1 `openspec validate alfredo`; import twice with no ERROR; smoke 0 problems.
- [x] 5.2 The companion, NPC, capture, route, ending, summary, Ánimo, stealth, patrol, fire, heal, item card, trade and run bot files, one file at a time (results in the report). Lot bounds in `test_el_chino.gd`, `test_dayana.gd`, `test_yusnavy.gd`, `test_tania.gd` and `test_marisol.gd` re-pinned (dated).

## 6. Follow-ups (not built)

- [ ] 6.1 The identify game for plants (a run's random looks), which his skill would then settle.
- [ ] 6.2 Expired medicine as a pool of finds on the islands (the pills come only from traders now).
- [ ] 6.3 His pills at sea: a dawn during a crossing is not counted.
