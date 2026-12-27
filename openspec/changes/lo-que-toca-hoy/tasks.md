## 1. The day

- [ ] 1.1 `DailyDate`: `now`, `day()`, `date_of(day)`, `left_s()`, `number_of(date, group)`, `AGAIN`, `is_coming(number)`, `clock_is_wrong()`, `words(date)` (weekday, day and month in both languages, from constants: Godot has none).
- [ ] 1.2 The daily reads `Serie.SINCE`. On the series' card, the numbers of ten dates from before there was a daily (2026-01-01 to 2026-01-10), which `AGAIN` can never name, worked out without it, and `AGAIN` as a line of its own.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The try

- [ ] 2.1 `DailyLedger` over `Perfil.days` (section `[diario]`, `SECTIONS`, `FIELDS`, 100 of each list), `PerfilMerge`'s rule.
- [ ] 2.2 `RunSave._init(profile_path, file_name := "")`; `about` gets `sittings`, `apart` and `series`, and `RunScore.of_run` takes the sittings and the series from it when it has them: the series is the one the trip was dealt with and not this copy's; `GameShell.run_save()` gives `viaje-diario.cfg` for a DAILY and for a REPEATED one.
- [ ] 2.3 Import, smoke and GUT pass.

## 3. The trip

- [ ] 3.1 `GameShell.start_daily(date)`, `repeat_daily(date)` and `go_on_daily()`; refused while another window plays it (the file is asked, not the button).
- [ ] 3.2 `_check_run_over`: for a daily the row, the profile, the file, in the way of design D9. `_abandon` on a counted daily (design D10). `DailyLedger.close_lost` when the title shows. `ReportScreen` with the file of the trip under way (design D18).
- [ ] 3.3 Import, smoke and GUT pass.

## 4. What is seen

- [ ] 4.1 `TitleScreen`: the hidden button, `offer_daily(line)`; `Flow.DAILY` at the end of the list and in `_can_take_outside_join`; showing the page also calls `_take_outside_join.call_deferred()`, as `show_title()` does, since after giving up the page comes in place of the title.
- [ ] 4.2 `DailyScreen`: the states of the table in the spec, the hours left and whether another window plays it (once a second, as the title asks), the kept trip's islands made meanwhile (`KeptIsland`), the turn of the day with the page open, "Copiar resultado" (`copy: Callable`).
- [ ] 4.3 Run menu: the day's line, the words kept back, what giving up and leaving say. Summary: the day's line, "Repetir por amor al arte", "Copiar resultado", no "Tu oficio"; `_show_doors` and `_hold_buttons`.
- [ ] 4.4 `ShareText.result(row, name, locale, soft)`.
- [ ] 4.5 `Clave.read` and `ClaveScreen`: the words that are not up yet.
- [ ] 4.6 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list.
- [ ] 4.7 The drawings (`docs/v2/art/lo-que-toca-hoy.md`): the page with its left half alone ("Built one change at a time" there says how wide); the lone player's card and what gives way in it; the slips; `menu_hoy` with its row of `ui_kit.json`, `test_ui.py` and the two `License.txt`.
- [ ] 4.8 Import, smoke and GUT pass.

## 5. Ninety days

- [ ] 5.1 `run_bot_table.gd --daily=<date>`: the kind, the number and the oficio of that date. `daily_ahead.py --from --days`: each island of each fork made and with a way out, the careful bot's run, one line a day, the days to look at first. The time it takes, written in its help.
- [ ] 5.2 `docs/release/README.md`: one more box.
- [ ] 5.3 Import, smoke and GUT pass.

## 6. Tests

- [ ] 6.1 `test_lo_que_toca_hoy.gd`: the turn to the second, a leap day, the end of a year, the numbers in the spec, a clock before the series; the ledger's rules one by one; two windows; 100 rows.
- [ ] 6.2 `test_lo_que_toca_hoy_solo.gd` (exactly 1 player, offline, through the shell): from the title to the summary and to the copied text; two players' runs of one date hold the same islands; killed and gone on with twice is 3 sittings; the file copied back after a death opens nothing; the fallback copy with a sitting less goes on; given up; repeated; the other trip's file untouched; a repetition left halfway and gone on with, and one of yesterday when today's starts; yesterday's gone on with, closed and lost; a full disk at the start and at the end; a trip gone on with in a copy with another series; the day turns with the page open and in the middle of a run.
- [ ] 6.3 The text in both languages, with and without bad words, landed, dead, stayed, given up, one sitting and three.
- [ ] 6.4 `test_title_screen.gd` (a new install's list does not change; with runs and a kept trip everything fits), `test_menu_windows.gd`, `test_el_mando_entero.gd`, `test_shell_join_rules.gd`, `test_run_menu.gd`, `test_run_summary.gd`, `test_summary_gate.gd`, `test_guardado_entero.gd`, `test_dos_ventanas.gd`, `test_la_clave.gd`.
- [ ] 6.5 Import, smoke and GUT pass.

## 7. Documents and checks

- [ ] 7.1 `docs/GAME_DESIGN.md` §3 (the daily, its hour) and §14; `docs/v2/daily-seeds-challenges.md` (built; D2 and D10 differ from the plan); `docs/PLAYTEST.md` (how long a person takes, which nobody has measured); `tasks/lo-que-toca-hoy.md`.
- [ ] 7.2 The page in each of its states, the title with everything on, the menu and the summary looked at in both languages at 640×360 and on the phone's size.
- [ ] 7.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
