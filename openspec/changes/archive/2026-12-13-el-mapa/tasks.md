# Tasks: el-mapa

## 1. Data

- [x] 1.1 `MapTuning` and `map_tuning.tres`: seen radii by phase, the look's period, cell sizes, terrain and mark inks (master palette), the page's words in Spanish and English.
- [x] 1.2 The input action `map` (M) in `project.godot`; "Mapa" in `tools/text/en_menus.json`, `game/locale/en.po` rebuilt.

## 2. The map

- [x] 2.1 `MapKeeper` (session child, made by the run HUD on every peer, kept across crossings by `IslandTravel.SESSION_NODES`): the memory of the island this peer's player stands on, the look round the player, the charts, the landmarks, a new island's blank map.
- [x] 2.2 `MapPage` (`scenes/shell/map_page.tscn`): the chart, the landmarks, the party, the line and the legend; follows the run; "Volver".
- [x] 2.3 The run menu: "Mapa" under "Libreta", the map key; the Controles card's "Mapa" row.

## 3. Tests and checks

- [x] 3.1 `test_el_mapa.gd` (on a real reef, exactly 1 player, offline): the data; the look by day, dusk and night; walking fills in; the charts chart all; charted stays; a new island; landmarks only where known, never a pick-up, hiding spot or route start; the hidden cay is never charted; the secret pieces are no charts.
- [x] 3.2 `test_el_mapa_solo.gd` (exactly 1 player, offline, through the real shell): M opens the menu on the map with the run frozen, the page's line and the player's mark, Esc back to the menu with "Mapa" focused, M closes it all; the charts' line.
- [x] 3.3 `test_el_mapa_net.gd`: a host and a client each keep their own player's map; nothing is sent.
- [x] 3.4 `test_run_menu.gd` (six buttons) and `test_controls_card.gd` (the map row) follow.
- [x] 3.5 `openspec validate el-mapa`; import twice with no ERROR; smoke 0 problems; related suites (run menu, controls card, libreta page, el inglés, HUD). Done 2026-12-13: valid (two inherited length warnings); import 0 ERROR; smoke 0 problems; 16 files, 112 tests pass (el-mapa ×3, run menu ×2, controls card, libreta page, el inglés ×2, run HUD, suite integrity, pause, rematch, journey HUD, fruta-roja ×2).
- [x] 3.6 Docs: ITEMS.md (charts), TASKS.md (REVEAL_LAYOUT read; the charts' secrecy check done).
