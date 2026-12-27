## 1. The date deals it

- [ ] 1.1 `SaturdayDeck.of(date, deck)` (design D1 and D2), which reads `MedidaData.on_saturdays`; a list of dates dealt again (as `DailyDate.AGAIN`).
- [ ] 1.2 The day's trips take it in the one place of `_build_run` that asks the date (`las-medidas` D4), and not in each caller: the lone player's, the party's, repeated and gone on with; the twelve numbers' challenge.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. Where it is told

- [ ] 2.1 The page of the day with its row that opens the window to read, the title's description, the lobby's row, the month's words.
- [ ] 2.2 `ShareText.result`: the first line, in both languages.
- [ ] 2.3 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list.
- [ ] 2.4 The medida's row as `docs/v2/art/lo-que-toca-hoy.md` draws it, on the page and in the lobby, with the picture of `las-medidas`.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_el_sabado_solo.gd` (exactly 1 player, offline): the day of the week of known dates; two rounds of the deck; a Saturday's trip from the page to the stamp, repeated without one, left and gone on with after an update that deals another; a Tuesday with none; the text to share.
- [ ] 3.2 `test_lo_que_toca_al_grupo_net.gd`: a Saturday with three, the row in each lobby, one who joins halfway.
- [ ] 3.3 `test_serie_card.gd`: the ten Saturdays.
- [ ] 3.4 `test_menu_windows.gd`: the page on a Saturday fits in both languages.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. Documents and checks

- [ ] 4.1 `daily_ahead.py` with the medida; its first look at 90 days in the pull request.
- [ ] 4.2 `docs/GAME_DESIGN.md` §14, `docs/v2/daily-seeds-challenges.md`, `docs/v2/README.md`, `tasks/el-sabado-con-medida.md`.
- [ ] 4.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
