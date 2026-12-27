## 1. The deck

- [ ] 1.1 `OficioDeck`: `ids(catalog)`, `shuffle(nth, ids)`, `card(date, place, group, catalog) -> StringName`, and `card_for_newcomer(date, taken, catalog)`, typed and static; `BackgroundData.in_the_deck`.
- [ ] 1.2 `GameShell._on_player_spawned` deals on the host (design D3).
- [ ] 1.3 The deck is a part of the series' card (`tools/build/serie_card.gd`).
- [ ] 1.4 Import, smoke and GUT pass.

## 2. Tests

- [ ] 2.1 `test_el_oficio_que_te_toque.gd`: 600 days in a row: each round (the day's number divided by 6) holds the six, never the same two days running alone, four different ones in a group, never El Recomendado; the cards of ten dates written down; the same whatever the order of the files.
- [ ] 2.2 `test_el_oficio_que_te_toque_solo.gd` (exactly 1 player, offline, through the shell): a daily with a saved Médico gives the day's oficio with its kit and skills, the saved one is untouched, the next normal run is a Médico's; a kept daily goes on with its oficio.
- [ ] 2.3 In `test_que_viaje_es_net.gd`: a guest who asks for another gets their place's card; two in seats 0 and 2 get the first two cards; a newcomer gets the first that nobody has; one who comes in after somebody left standing gets the next card and not theirs, and the one who left comes back to their own; with the four taken a newcomer gets that of somebody who is not there.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Measure, documents and checks

- [ ] 3.1 `--oficio=<id>` and `--oficio=deal:<date>` in the bot. The careful bot alone, each of the six by its id, numbers 1 to 40; the table (landings, and how long the runs took; the Médico's and the Maestro's also as a daily, where a release carries nobody on: `soltar-no-es-llevar` asks whether they make the day longer) in the pull request and to the Duet chat; `in_the_deck` off for one that lands less than half as often as the middle.
- [ ] 3.2 `docs/GAME_DESIGN.md` §10, `docs/v2/daily-seeds-challenges.md` (built), `tasks/el-oficio-que-te-toque.md`.
- [ ] 3.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
