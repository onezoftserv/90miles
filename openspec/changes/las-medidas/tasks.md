## 1. The file and the machinery

- [ ] 1.1 `MedidaData` and the content type `medidas`; the two counts of `test_data_classes.gd`; `test_content_validator.gd` checks each file: a number that is a power of two and nobody else's, clashes that hold both ways, texts in both languages within the limits of `lines.md`, every path of `values` there and of its type, no value of another medida, none of what the land is made from, and a column of its own in the three sheets.
- [ ] 1.2 `Medidas` (design D2): apply and clear by who holds them, clear_all, on, closes, cut_down, open_for (false while the catalog has none). `Crafter.knows` answers no first when `closes` says so, before it asks the oficio, and every body forgets what it knew (`forget_ground`) when a set goes on. `Inventory.fit_base()`.
- [ ] 1.3 `GameShell`: `next_run["medidas"]`, on and off where design D4 says; `_restart_solo` and `_rematch` keep them, and every door writes the whole of `next_run` (D9). `tests/hooks/pre_run.gd` calls `Medidas.clear_all()` after each test.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The run that has them

- [ ] 2.1 The world state's key, `receive_trip(kind, date, number, went, place, medidas)` wherever `lo-que-toca-al-grupo` sends it and in the lobby of a kept trip after `receive_kept_run` (the reader takes the first 8 names and then cuts down), `RunSave.about` and `FORMAT` 3 with the `forget()` of D6, `RunSummary`, the log's text, `RunTrail.standing()`, the twelve numbers' challenge.
- [ ] 2.2 The notice rows, given out by `_enter_run` on every peer; the libreta's page behind the promise, and `last_entry()` that passes over it; the run menu's button.
- [ ] 2.3 `ShareText` and `Clave.read` with the names and the brackets (design D13); `ClaveScreen` says what the message brings («Trae %s.») and its `chosen` hands on the names beside the number; `test_la_clave.gd`: the words before the four have none of the list, as today, and the whole message with every pair that goes together, in both languages, reads back as the same four words and the same two.
- [ ] 2.4 `run_bot` and its table take `--medidas=`; `--set` reads its value back.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. The window, the stamp and the end

- [ ] 3.1 `MedidasScreen`: list, words, foot, and the way of opening to read only (run menu, lobby rows); `FingerMenus.knows` and `lay_out`; the button and the line in `OficioScreen` (only the one of "Jugar a solas") and in `LobbyScreen` (only the host's); the guests' rows; the title's line of a kept trip.
- [ ] 3.2 The stamp's count, `RunPrize.Kind.STAMP` and `RunPrize.Kind.MEDIDAS_OPEN` (last in `Kind` and last in the list of `title()`, which gives a line without `%s` back as it is), `medidas_told`, the summary's totals, what the next run sets out with, the last list of `LoVistoPage`, under the people.
- [ ] 3.3 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list.
- [ ] 3.4 The drawings (`docs/v2/art/las-medidas.md`, tried in the running game): the four sheets with their rows of `ui_kit.json`, `test_ui.py` and the two `License.txt`; `MedidasArt`; the picture and the mark on a row, the stamp or its empty place beside the words and in `SightPicture`, the small one in `PrizeRow`; no ink in the look of the run's papers.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_las_medidas.gd`: on and off with a made-up medida of every sort of value (whole, decimal, list, dictionary, a step inside a sub-resource), twice each; a value that does not take is an error; every file under `res://resources` that is in memory equals its file after (`CACHE_MODE_IGNORE_DEEP`); two shells that hold the same set, and one lets go; a closed recipe that was everybody's and one that was taught; the cut of a set with three, with two that clash, with a name nobody knows; the names read out of a message in both languages.
- [ ] 4.2 `test_las_medidas_solo.gd` (exactly 1 player, offline, through the shell): the window, the trip, the row, the libreta, the menu, the summary, "Otra vez", the title; left for later and gone on with; given up; the program's window closed; a landing with its stamp the first time and the second; a code with one, and the code dropped; two ticked and then the day's trip; a profile with four runs, one with five and one from v1; no medida in the catalog: no button, no list, no prize. An older copy is a reader that takes formats 1 and 2, a killed program is `clear_all()` and a file still marked open, a closed window is the shell freed.
- [ ] 4.3 `test_las_medidas_net.gd`: a host with two guests ticks two, the lobby is made again once; a guest who joins later and one who joins halfway read them; a message from a guest is ignored; the three get the stamp, the dead one too.
- [ ] 4.4 `tests/manual/coop_full_run.gd` takes `--medidas=` with a made-up one that changes the bag's slots and one weight; both ends print what they read, and the co-op job of CI makes that second, short call. In one process a guest shares the host's numbers and proves nothing.
- [ ] 4.5 `test_las_medidas_hablan.gd`: for every file of `resources/medidas/` and every line of `medidas_text.tres`, each text within its limit in both languages, nobody spoken to as ustedes, and none said to a man only (the marks of `test_mijo_y_mija.gd`, which comes with `mijo-y-mija`, #646).
- [ ] 4.6 `test_menu_windows.gd` (its list), `test_el_mando_entero.gd`, `test_a_la_medida_del_dedo.gd`, `test_run_menu.gd`, `test_run_summary.gd`.
- [ ] 4.7 Import, smoke and GUT pass.

## 5. Documents and checks

- [ ] 5.1 `docs/GAME_DESIGN.md` §3 and §14 (the four old names go), `docs/CONTENT_MANIFEST.md` (a type more), `docs/v2/daily-seeds-challenges.md`, `docs/v2/README.md`, `tasks/las-medidas.md`.
- [ ] 5.2 The window, the lobby with a guest, the run menu, the summary and "Lo visto" looked at in both languages at 640×360 and on the phone's size.
- [ ] 5.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
