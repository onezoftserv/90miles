# Tasks: ramon-manglar

## 1. Data

- [x] 1.1 `npcs/ramon.tres`: `Rule_first_mangrove` (island 3, chain `mangrove_maze`, POI `hamaca_dura`, lays for `ramon_las_nasas`) appended after his three rules, with its trap row `Lay_traps_roots` (SHALLOWS beside MANGROVE, 4, within 14, 4 apart, group `nasas_ramon`) and the reef's moray row
- [x] 1.2 `dialogue/ramon_talk.tres`: `ramon_las_nasas_offer_1`, `ramon_las_nasas_active_1` and `ramon_watched_ramon_las_nasas_offer_1` name the shallows close by instead of the reef, in Spanish and English

## 2. Tests

- [x] 2.1 `test_ramon_manglar.gd`: the rule and its place among his rules; its lays; the lines name no reef; every sampled mangrove places him beside the hammock and fits four traps by the roots and two morays
- [x] 2.2 `test_ramon_manglar.gd`: one offline player through the shell on a journey of four whose island 3 is the mangrove mends the trap, hears the ask, finds four traps and two morays, hauls them and is paid La Esperanza II beside Ramón
- [x] 2.3 Re-pins: `test_trade.gd` (Ramón's four rules), `test_las_nasas.gd` (only his island-3 rules lay)

## 3. Docs and checks

- [x] 3.1 `docs/CHARACTERS.md` and `TASKS.md`: Ramón's traps on the mangrove too
- [x] 3.2 Import twice, smoke, the headless game run, the related unit tests (Ramón's, el-manglar's, the NPC placement ones) and `test_run_bot` (22 scripts, 140 tests; `test_run_bot` 6 of 6)
