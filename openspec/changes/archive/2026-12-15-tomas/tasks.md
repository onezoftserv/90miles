# Tasks

Built 2026-12-12 after `alfredo`. The calls are recorded in design.md, with no owner answers.

## 1. Tomás as content

- [x] 1.1 `CompanionData.stay_status_id`, `insist_morale`, `CompanionStatusData.stays_behind`, `EndingRoleData.NpcEndState.STAYED` (pure content fields). `resources/npcs/tomas.tres` (the reef's empty raft, islands 3-5, chance 0.2; walk 0.5, thirst 1.3, boat/turtle/dolphins/car, REVEAL_ROUTES_ON_ARRIVAL, `quedarse`, insist -20), `dialogue/tomas_talk.tres`, `dialogue/tomas_libreta.tres`, `scenes/npc/looks/tomas.tres`. Dayana and El Chino at 0.35, Marisol at 0.2. Verified by `test_tomas.gd` and `test_tomas_solo.gd`.

## 2. His skill

- [x] 2.1 `IslandRoutes.reveal_all`; the keeper's `_arrived` on join and landing; `call_routes` names the routes in each peer's locale. Verified by `test_tomas_solo.gd` and `test_tomas_net.gd`.

## 3. His need and his ask

- [x] 3.1 Raft and board refused through the vessel list (`refuse_vessel`). Verified by `test_tomas.gd` and `test_tomas_solo.gd`.
- [x] 3.2 The stay status on the last island (`ask_stay`, `CompanionVitals.stays`, `may_ride`, need STAY), insisting in `used` (`insisted`, morale), staying in `_leave_behind` (STAYED, flag, `stay_wave`), `RunSummary.set_companions`. Verified by `test_tomas.gd`, `test_tomas_solo.gd` and `test_tomas_net.gd`.
- [x] 3.3 `chat_<id>`: his apology to Marisol's belly, once. Verified by `test_tomas_solo.gd`.

## 4. The ending

- [x] 4.1 The `wave` slot in all four ending scenes; his roles (beach, pier, empty chair, wave). Verified by `test_tomas.gd` and `test_tomas_solo.gd`.

## 5. Checks

- [x] 5.1 `openspec validate tomas`; import twice with no ERROR; smoke 0 problems.
- [x] 5.2 The companion, NPC, capture, route, ending, summary, Ánimo, stealth, patrol, fire, heal, item card, trade, badge and run bot files, one file at a time (results in the report). Lot comments in `test_el_chino.gd`, `test_dayana.gd`, `test_yusnavy.gd`, `test_tania.gd`, `test_marisol.gd` and `test_alfredo.gd` (dated); Marisol's chance assert 0.2.

## 6. Follow-ups (not built)

- [ ] 6.1 *El pilote* (the piling off the final sandbar) and his lines there.
- [ ] 6.2 The almendrón (car) route and his line for it; a board route.
- [ ] 6.3 Dialogue for his other companions (`chat_<id>` exists for Marisol only).
