# libreta-page: tasks

## 1. The page
- [x] 1.1 `LibretaPage` (`game/scenes/shell/libreta_page.tscn`, `.gd`): the writing (promise and entries under their headers, scrolling) and the route (track to scale, a mark and miles per stop, act names, land, the party)
- [x] 1.2 `PauseMenu`: the "Libreta" button under "Seguir", `open_libreta`, loaded on first use (a preload cycles through the session back to the run HUD)
- [x] 1.3 `JourneyRow.stop_states` (static), shared by the row and the page
- [x] 1.4 `hud_text.tres`: `libreta_title`, `libreta_route`, `route_mile`, `route_land`, `route_at_sea`, Spanish and English
- [x] 1.5 Tests with exactly 1 player, offline (`test_libreta_page.gd`, 11): lines and headers, the route's marks, miles, acts and land, fit in 640×360, at sea, English, another journey as data, scrolling, closing, through the shell paused in solo, read-only, a bare session
- [x] 1.6 `test_run_menu.gd` re-pinned: five buttons ("Libreta" second), every button inside the window
- [x] 1.7 Host and client (`test_journey_hud_net.gd`): each peer's page reads its own promise and the same route, nothing pauses, an open page follows the run

## 2. The opening card (design D6)
- [x] 2.1 `LibretaCard`: at (200,44) under the objective row ashore; the sign note's place (200,22) while the viewer rides a crossing; under the note label while it shows; in the interact prompt's avoid group
- [x] 2.2 `RunHud.paper_over_rows`: a card hides the rows only when its rect reaches their band (`ROWS_BAND`)
- [x] 2.3 Tests (`test_libreta.gd`, `test_libreta_run.gd`): the tallest card's rect clear of the meters, the teammates and the player; the rows in view under the promise in the shell; at sea; under the note label; a real sign note still hides both rows

## 3. Loose ends closed here
- [x] 3.1 A crossing to or from an off-graph cay sails no miles (`RunHud.journey_progress`, `crossing_off_journey`; `test_journey_row.gd`) (la-travesia 1.7)
- [x] 3.2 Host and client read the same mile, pips and raft chip ashore, mid-crossing and after landing (`test_journey_hud_net.gd`) (la-travesia 1.6, 2.5)
- [x] 3.3 A late joiner's HUD ashore and during a crossing: rows, chip, their own promise, nothing stale (`test_journey_hud_net.gd`)
- [x] 3.4 The Controles card's give row (`controls_card.gd`, `test_controls_card.gd`) (coop-hands 7.1)
- [x] 3.5 `la-travesia/specs/coop-networking/spec.md`: "Difficulty scaling" MODIFIED (design D9)
- [x] 3.6 `openspec validate` (non-strict) on the week's changes; `run-bot` given `skip_specs: true`

## 4. Docs
- [x] 4.1 `docs/CONTROLS.md`, `docs/GAME_DESIGN.md` §12, `docs/CHARACTERS.md` (Ramón, "In the build today")
- [x] 4.2 Capture scene `game/tests/manual/capture_la_travesia_hud.tscn` and PNGs in `docs/la-travesia/hud/`: `paper_card_*` (the new place), `run_menu_x1`, `libreta_page_staged_*`, `libreta_page_sea_staged_x1`

## Not done
- [ ] The full GUT suite and the smoke run (run by the session that merges)
- [ ] `reference/` was not cloned: the SPD journal and the DCSS overview are not read (design "Reference games")
- [ ] The page's fixed words on the menu button and "Volver" are Spanish only, as the rest of the run menu
- [ ] Names for the stops, and island art on the route
- [ ] A host and a client on two machines
