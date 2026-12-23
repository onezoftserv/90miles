A name that is not in the code today is new; design.md says what each one is for. Two pull requests. The first ends after group 5: everything the host's and the friend's games do, reached from tests only, with no button. The second is groups 6 to 8.

## 1. The refused list and what the bag needs

- [ ] 1.1 `RefusedList` and its `Entry` (`game/scripts/net/refused_list.gd`; design D6): `add(player_name, player_id, proof, account)`, `find(player_id, proof, account) -> Entry` (null for nobody; an empty value matches nothing), `Entry.knocked`.
- [ ] 1.2 `IdentityRegistry.forget(peer)`: the entry goes, `remembered` or not; never the host's.
- [ ] 1.3 `Inventory.take_in(stack) -> InventorySlot` (design D4): the stack it took the place of, null when a slot was free, the same stack when nothing could make room.
- [ ] 1.4 `test_sacar_del_grupo.gd` (no session): the list by id, by proof, by account, by none; the host's never in; a knock counted once. `take_in` with an empty slot, over the weight limit, with every slot taken, and with nothing but worn things, a keepsake, a knife and pieces of the secret (it changes nothing). `test_identity_registry.gd`: `forget` on a remembered entry, on a guest and on the host's.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Putting out, on the host

- [ ] 2.1 `CoopSession`: `refused`, `_proofs`, `_told_to_go`, `put_out(peer_id)`, `others_aboard() -> Dictionary[int, String]` (the names as `player_name` gives them in a run; in a lobby `GameSettings.called` with the look, as the seats do), `ends_without(peer_id) -> bool`, `close_leaving()`, `PUT_OUT_FLAG`; the messages `receive_put_out()` and `drop_put_out(peer_id, player_name)`; the signals `put_out_due`, `somebody_put_out`, `told_to_go`. In the order of design D1. `drop_put_out` is taken only from the host, and its name goes through `GameSettings.clean_name`.
- [ ] 2.2 `GameShell`, `IslandTravel` and `CaptureScene` listen to `somebody_put_out` as they do to `removal_recorded`. `AnimoPlaces._remember` asks for the flag (design D9).
- [ ] 2.3 `LeaverBag.hand_over(session, peer_id, body)` (design D4) and `CompanionKeeper.let_go(peer_id)` (D5).
- [ ] 2.4 `test_sacar_del_grupo_net.gd` (`NetHarness`, a host and two clients): in the lobby and in a run; standing, down, dead, dropped, on the phone, captive, asleep. After each: no body on any peer, a place free, `removed_names()` empty, one roster on every peer, nothing left of them in the session's dictionaries. One who never hangs up is closed after `REFUSED_LEAVES_S`; one who asks again in between gets nothing and no more time. The host's own peer, a peer that is not there, and a client who calls `put_out`: false. While `capture.playing`: false.
- [ ] 2.5 In the same file, on land: whole stacks, uses, freshness, a sealed bundle, a worn belt with the bag full, the keepsake that goes with them, the pieces of the secret once and not twice; over deep water and aboard the guard's boat, the things at the host's feet and the pieces in the host's bag.
- [ ] 2.6 `test_sacar_del_grupo_mar_net.gd` (`CrossingRig` for the rules, `NetHarness` for one whole case): bags that take it, the rest astern, a bundle opened, the compass to somebody aboard and to a host with a full bag, alone at sea with the host ashore, waiting on the next shore, beside somebody dropped or taken by the guard (who gets nothing), a companion who crossed with them alone, with the same new rider on every peer. The party lands when the one who held it back goes.
- [ ] 2.7 Import, smoke and GUT pass.

## 3. The door

- [ ] 3.1 `NetFailure.Reason.PUT_OUT`, the last one, its pair of lines in `game/resources/net_backends.tres` under its number, and `NetFailure.KNOCK_PUT_OUT` in `turned_away_line`.
- [ ] 3.2 `request_join`, `answer_question` and `_take_over` ask the list (design D6): `receive_join_refused(PUT_OUT)`, `_awaiting`, `_told_to_go`, and `NetManager.turned_away` only at the first knock, with the name they had.
- [ ] 3.3 `GameShell`: the list is made with the shell and in `back_to_title`, handed over in `_on_hosting`. `_rematch` calls `close_leaving()` first. `_on_turned_away` in a run: `PUT_OUT` alone goes to the notice row (`HudNotice.Priority.NEWS`).
- [ ] 3.4 `test_sacar_del_grupo_net.gd`: refused with the same id and another key, with another id and the same key, with the party full, with their body still in its 90 s, between the question and the answer, and in a takeover. Somebody put out in Papo's name does not shut Papo out. A second copy from the host's install comes in again.
- [ ] 3.5 `test_net_backend_table.gd` (the new reason has its two lines), `test_la_direccion_buena.gd` (the stamp names the two messages).
- [ ] 3.6 Import, smoke and GUT pass.

## 4. The friend's side

- [ ] 4.1 `receive_put_out`, `put_out_by_host`, `told_to_go`, and the hang-up (design D3).
- [ ] 4.2 `GameShell`: all of design D8. `HostLostScreen.tell_put_out()`, `RunSummary.CutBy.PUT_OUT` (read by `SummaryScreen.heading_for`, `_show_cut` and `RecuerdosKeeper.close_run`), the mark `put_out` of the reader's own row in `cut_short` (read by `SummaryRow`), `RunSummary.now_put_out(own_peer)`, `SummaryScreen.PUT_OUT_NOTE`, `RecuerdosKeeper.PUT_OUT_CAUSE`, `GuestBook.forget_whose(kept)`, `LibretaKeeper.put_aside()`. `_on_rematch_called` returns when told to go. Each text goes in with its English, as in 6.7.
- [ ] 4.3 `test_sacar_del_grupo_casa_net.gd` (`ShellHarness`): out on the second island (what it was worth counted once with the body still there, the window with "Volver" alone, the summary with their own row and the others', the title), out on the first, out dead, out of the lobby with a window open, out while still on the summary of the run before; `join_again()` says no. Their line dropped first: "Volver a entrar" leads to the line of `PUT_OUT`, and the summary's note, heading and own row are the new ones, with the companions lost as they were. Out of a run, its log says "fuera del grupo". A `guest_run` of another friend's run is left alone in both cases, and so are it and the summary's note when the door that refuses is not the one lost last. "Otra vez" inside the 2 s, and refused in the third lobby.
- [ ] 4.4 Import, smoke and GUT pass.

## 5. The kept trip

- [ ] 5.1 `PartySaveKeeper` on `put_out_due`; `PartySave.leave_out(run, id)`; `go_on` with `left_over` (design D7). The shell calls `leave_out` in the lobby, and "Faltan: ..." follows by itself, because `_show_kept_run` reads the same run.
- [ ] 5.2 `test_sacar_del_grupo_viaje_net.gd` (`ShellHarness`): put out on an island and left for later on that same one, and on the next; put out in their first second, with no row yet; out of the lobby and started; out of the lobby and not started (the file byte for byte as it was); a dead friend's part; put out, and `viaje-grupo.cfg` read back with nothing of theirs in `players`, `removed` or `causes`. `test_seguir_juntos.gd`: `leave_out` alone.
- [ ] 5.3 Import, smoke and GUT pass. **First pull request.**

## 6. The window and the buttons

- [ ] 6.1 `PutOutScreen` (design D10). Names with `auto_translate_mode` off. Whoever opens it gives the line under the question as a `Callable`, asked again at each `show_people`.
- [ ] 6.2 `LobbyScreen`: `%PutOut` in `Buttons`, `put_out_screen`, the signal `put_out_requested(peer_id)`, `show_gone(player_name)` on `%Knock` for host and clients. `_window_open()` counts the window. When the button goes with the focus on it, the focus goes to `%Start`. In `GameShell`, `_refresh_lobby` gives it `others_aboard()`, `put_out_requested` calls `session.put_out`, and `somebody_put_out` calls `show_gone`.
- [ ] 6.3 `PauseMenu`: the row with `%Invite` and `%PutOut`; `open_put_out()`; the line while a capture plays, with `MenuSoundTuning.Said.REFUSED`, as `ask_leave` does, also when `put_out` answers false; `roster_updated`, `player_rebound` and `somebody_put_out` followed while it is open. The view closes before `put_out` is called, and nothing of the menu is touched after it: the run may have ended and taken the menu along.
- [ ] 6.4 `FriendWatch` says `friend_put_out` (new, `game/resources/hud_text.tres`); the lobby reads the same entry, so the line is written once.
- [ ] 6.5 `menu_sacar` in `tools/art/ui_kit.json` and in the list of `tools/art/test_ui.py`, painted by `tools/art/ui.py`.
- [ ] 6.6 Phones: `PutOutScreen` in `FingerMenus.knows` and `lay_out`, and named in `PhoneFrame._watch_network`, so a change of address does not take its focus. In `FingerMenus._pause`, `%PutOut` goes beside "Ajustes" and "Controles", and the empty row goes. In `_lobby`, the new button is among those given to `_foot`, and `%NoteRow`, where `%Knock` stands there, shows in a guest's lobby too while `show_gone` has a line in it.
- [ ] 6.7 Every text of the specs' tables that is not in yet: `tools/text/en_menus.json`, `python3 -I tools/text/build_po.py`, and the constants in `_script_texts()` of `test_el_ingles.gd`.
- [ ] 6.8 Import, smoke and GUT pass.

## 7. Tests of the window

- [ ] 7.1 `test_sacar_del_grupo_ventana.gd`: one other, two and three; the question follows a body taken back, closes when they go, and its line changes when the host dies meanwhile; "Cancelar", Esc and the gamepad's back button at each step; a friend named "Volver" or "Libre" is shown as written, in English too; the lobby's line survives the seats changing and goes when somebody boards.
- [ ] 7.2 `test_sacar_del_grupo_solo.gd` (exactly 1 player, through the shell): offline, `put_out` does nothing and the run menu has neither button; hosting alone, neither screen has the button and "Invitar" has the whole row; a host left alone goes on, and a death on the next island leaves no cross in `Perfil`; the friend's title afterwards starts "Jugar a solas".
- [ ] 7.3 `test_a_la_entrada.gd`: `test_every_button_of_the_run_menu_has_its_picture_in_one_window` looks for buttons only right under `%Box`; it has to look inside the row too, with both shown. `test_cuatro_en_la_balsa.gd` (`test_the_fullest_lobby_fits`, with the third button), `test_lobby_screen.gd`, `test_run_menu.gd`, `test_menu_windows.gd` (its list), `test_el_mando_entero.gd`, `test_con_los_dedos.gd`, `test_a_la_medida_del_dedo.gd`, `test_la_entrada_al_dedo.gd` (the lobby and the pause menu on a phone), `test_hud_text.gd`.
- [ ] 7.4 Import, smoke and GUT pass.

## 8. Documents and checks

- [ ] 8.1 `docs/GAME_DESIGN.md` ("Co-op rules"), `docs/v2/steam.md` ("Sacar del grupo": built, by address), `docs/v2/README.md`, `docs/REFERENCE_DST.md` ("Server settings, admin and votes": what we took), `tasks/sacar-del-grupo.md`.
- [ ] 8.2 The lobby with four, the run menu with both halves, the names, the three questions and the friend's window looked at in both languages at 640×360 and on the phone's size.
- [ ] 8.3 Two copies of the game on one machine: put one out in the lobby and in a run, and try to come back with it. (The second copy needs settings of its own, or it is the host's second window, which is never refused.)
- [ ] 8.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`. **Second pull request.**
