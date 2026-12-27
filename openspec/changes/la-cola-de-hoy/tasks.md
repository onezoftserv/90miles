## 1. The month

- [ ] 1.1 `MonthGrid`: squares from `DailyLedger`, the island of one under way from the kept file, stamps drawn in code, focus with arrows, pad, mouse and finger, a signal with the date looked at; months back and forward.
- [ ] 1.2 `DailyScreen`: the second column, the switch of design D10, the line of words.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The table

- [ ] 2.1 `ScoreRow` and `ScoreTable` (design D1 to D3); `FakeScoreTable` in the tests' helpers: answers late, never, wrong, twice, that it could not say, and has two accounts.
- [ ] 2.2 `GameShell.score_table`, picked by feature tag and polled; `DailyDate.now` from it.
- [ ] 2.3 `sent` and `who` in the ledger, the 0 at the start, the result at the end, what waits (design D5), the try on another computer (design D6, the lone player's).
- [ ] 2.4 Import, smoke and GUT pass.

## 3. The line

- [ ] 3.1 `LineList`: friends, who set out, my place, around me, one's own; the texts of the spec.
- [ ] 3.2 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list. `la_cola.tres`: "La cola del pozo".
- [ ] 3.3 The drawings (`docs/v2/art/lo-que-toca-hoy.md`): the tabs with their variation of the theme, the four stamps and today's ring at both sizes, the places of the line and the month, `ui_kit.json`, `test_ui.py`, `test_theme.gd` and the two `License.txt`.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_la_cola_de_hoy_solo.gd` (exactly 1 player, offline, no table): the month of 28, 29, 30 and 31 days; a month with nothing; every stamp and its words, a guest's trip under way among them; back and forward; one's own line with none, three and a hundred trips; both lists.
- [ ] 4.2 `test_score_table.gd` with the pretend one: 0 and then the result; offline at the end and sent the next day; my result already there, and not asked about again; no answer at all; an answer that says it could not say; a store that says wait, and never; one whose open account is not this profile's, and the trip that starts all the same; nothing there after our 0 went; twelve waiting, today's first and six of the rest in ten minutes; one that fails and those behind it; a trip begun with one account and another one in, and with none; the page opened and closed makes no table; an `apart` trip; two answers; rows that do not add up, a name of 300 letters with markup in it; the names of the tables.
- [ ] 4.3 `test_lo_que_toca_al_grupo_net.gd`: each member sends their own and the one who came in halfway sends nothing; one whose table already holds a result from another computer sends nothing; the start waits for no table.
- [ ] 4.4 `test_menu_windows.gd` (fits, contrast 4.5 at least, fonts), `test_el_mando_entero.gd`, `test_con_los_dedos.gd`.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Documents and checks

- [ ] 5.1 `docs/v2/daily-seeds-challenges.md` (built), `docs/v2/steam.md` (change 7: what the subclass has to answer), `docs/GAME_DESIGN.md` §14, `tasks/la-cola-de-hoy.md`.
- [ ] 5.2 The page looked at in both languages at 640×360 and on the phone's size: a full month, an empty one, six friends.
- [ ] 5.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
