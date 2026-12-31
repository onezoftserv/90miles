## 1. The words

- [x] 1.1 `ClaveWords` (the list as a resource, from `palabras.md`) and `Clave`: `words_of(number) -> String`, `read(text, daily: Callable = Callable()) -> Dictionary`, `clean(text) -> String`, typed and static.
- [x] 1.2 `ShareText.clave(number, locale) -> String`.
- [x] 1.3 The list of words is a line of the series' card (`tools/build/serie_card.gd`; `la-serie` design D4), and `serie.py write` refuses a card in which it moved.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The window and where it opens

- [x] 2.1 `ClaveScreen`: field with the pad's letters (`Kind.NAME`, up to 200 letters), "Pegar" (`clipboard: Callable`, as the join screen), the line that changes, "Usar", "Volver"; signals `chosen(number)` and `closed`. Enter is "Usar".
- [x] 2.2 `OficioScreen` on the title: the button, the words at the top, "Quitar la clave"; `TitleScreen` keeps the number and the shell puts it in `next_run` when the trip starts. The windows of the lobby, Ajustes and the summary have no such button.
- [x] 2.3 `LobbyScreen`: the host's button; `GameShell` makes the lobby again (design D7: the seats kept in the lobby, `RunRematch.begin(again)`); `CoopSession.receive_trip` and the line for everybody, in a label of its own.
- [x] 2.4 `_restart_solo` and `_rematch` keep a clave (design D8).
- [ ] 2.5 Import, smoke and GUT pass.

## 3. The words to give

- [x] 3.1 Run menu: the line and "Copiar la clave" (`copy: Callable`), alone and with friends.
- [x] 3.2 Summary: the line under the totals and the button in the row, also in `_show_doors` and `_hold_buttons`.
- [x] 3.3 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list. `test_el_ingles_parejo.gd`: `_english()` passes over the file of the 256 words, which are names and not pairs of Spanish and English (`lancha` and `planilla` would break its rules); the list itself is not touched.
- [x] 3.4 The drawings (`docs/v2/art/la-clave.md`): the cells of the four words, the key on its three buttons, the window's one height, the run menu's width; `ui_kit.json`, `test_ui.py` and the two `License.txt`.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. The secret

- [x] 4.1 No piece in a clave (`SandbarIsland.furnish`), and a test over 300 numbers that hold it.
- [ ] 4.2 Import, smoke and GUT pass.

## 5. Tests

- [x] 5.1 `test_la_clave.gd`: the list (256, the hash, 4 to 10 letters, `a-z`, no two one letter apart); a round trip over 5,000 numbers and the ends (1, 2^32 - 1); every row of the table in the spec; `El niño` typed with ñ, with n and with a loose accent; the message in both languages read back.
- [x] 5.2 `test_la_clave_solo.gd` (exactly 1 player, offline, through the shell): typed, pasted whole, with a slip, as a phrase; the oficio still chosen; the same islands as the run that gave the words; it does not count; "Otra vez" the same, "Jugar a solas" another; copied from the menu and from the summary.
- [x] 5.3 `test_la_clave_net.gd`: a host with two clients in the lobby puts a clave and takes it off; the clients read it; the three play the same islands; the client's button does not exist; seats and looks stay when a clave is put in and taken out after an "Otra vez" and when the join requests arrive in the other order; a party that has not played never reads «Otro viaje con el mismo grupo.»
- [x] 5.4 `test_el_mando_entero.gd` (the window with a gamepad alone), `test_menu_windows.gd` (its list), `test_run_menu.gd`, `test_run_summary.gd`, `test_summary_gate.gd`.
- [ ] 5.5 Import, smoke and GUT pass.

## 6. Documents and checks

- [x] 6.1 `docs/GAME_DESIGN.md` §3 and §14 (what a clave gives and what it does not), `docs/v2/daily-seeds-challenges.md` (built), `tasks/la-clave.md`.
- [ ] 6.2 The window, the lobby, the menu and the summary looked at in both languages at 640×360 and on the phone's size.
- [ ] 6.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
