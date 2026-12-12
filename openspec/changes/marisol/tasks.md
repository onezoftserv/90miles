# Tasks

Built 2026-12-12 after `tania`. The calls are recorded in design.md, with no owner answers.

## 1. Marisol as content

- [x] 1.1 `NpcSpawnRuleData.stand_by_palm` and `CompanionData.left_behind_morale` (pure content fields); `NpcKeeper` anchors a `stand_by_palm` rule on the last palm. `resources/npcs/marisol.tres` (island 1 under a palm, chance 0.25; thirst x1.5, no swimming or climbing, RAFT/BOAT/CAR), `dialogue/marisol_talk.tres`, `dialogue/marisol_libreta.tres`, `scenes/npc/looks/marisol.tres`. Dayana and El Chino at 0.45, Yusnavy and Tania at 0.3. Verified by `test_marisol.gd` and `test_marisol_solo.gd`.

## 2. The captain softens

- [x] 2.1 The first `open` entry of `beat_la_captura.tres` for a party with her, once (`captura_marisol`), releasing the party at the next island. Verified by `test_marisol.gd`, `test_marisol_solo.gd` and `test_marisol_net.gd`.
- [x] 2.2 `IslandTravel.party_moving`; `CompanionKeeper._carry_all` takes every living companion on the island along with a release or a restart. Verified by `test_marisol_solo.gd` and `test_marisol_net.gd`.

## 3. Her need

- [x] 3.1 `CompanionKeeper.refuses` and the `refuse_vessel` call. Verified by `test_marisol.gd`, `test_marisol_solo.gd` and `test_marisol_net.gd`.
- [x] 3.2 `CrossingResult.tubes_left` and `floats_worn` (host only), `IslandTravel.landed_results`, `CompanionKeeper._held_up`: a broken vessel drowns a non-swimmer with nothing to hold it up. Verified by `test_marisol_solo.gd`.
- [x] 3.3 `left_behind_morale` read in `_leave_behind`. Verified by `test_marisol_solo.gd` and `test_marisol_net.gd`.

## 4. The ending

- [x] 4.1 The `baby` slot after the credits in `ending_todos.tres`; her `empty_chair` role. Verified by `test_marisol.gd` and `test_marisol_solo.gd`.

## 5. Checks

- [x] 5.1 `openspec validate marisol`; import twice with no ERROR; smoke 0 problems.
- [x] 5.2 The companion, NPC, capture, route, ending, summary, Ánimo, stealth, patrol, fire, heal and run bot files, one file at a time (results in the report).

## 6. Follow-ups (not built)

- [ ] 6.1 Other NPCs softening toward her (traders, the comité) once they read the party.
- [ ] 6.2 The almendrón as a route she may ride.
- [ ] 6.3 A rider holding her up in the water by hand (a hold, as the rescue pull), in place of the tube count.
