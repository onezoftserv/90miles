**What can be built and merged before there is an account: groups 1 to 8**, all of it with a pretend Steam. Groups 2 and 3 need no Steam copy either. Group 9 is the real one.

Four pull requests: groups 2 and 3, groups 4 to 6, groups 7 and 8, group 9. After each of the first three every copy plays as before: the Steam copy goes on by address until its row is in the table (7.1), and from then on it is given to nobody until group 9 is done.

New here: `SteamBackend`, `FakeSteamPeer`, `InviteFriendsScreen`, and every member and test a task calls new. `PartyPeer`, `PartyBackend`, `FakePartyBackend`, `WaysScreen`, `NetHarness.two_ways` and `test_mas_de_una_entrada_*` come from `mas-de-una-entrada`; `RefusedList` from `sacar-del-grupo`; `NetLook`, `own_party()` and `Invitations` from `te-invitan-a-otra`; `SteamLink`, `fake_steam.gd`, `steam_names.json` and `steam_names.gd` from `la-copia-de-steam`. The rest exists, with the proof and `CoopSession._let_in` of `la-firma`.

## 1. Read the add-on's source

A person does it, on a computer that may download GodotSteam 4.24. It holds up groups 5 and 6; 2, 3 and 4 need not wait. The answers are written in `names.md`, with file and line.

- [ ] 1.1 Every row of `names.md`: the name, the full number of arguments, the type of the answer. The marks (?) go.
- [ ] 1.2 The questions about the peer. If the answer is the bad one, the right column is what gets built.

  | Question | If not |
  | --- | --- |
  | When a guest's host closes or is lost, does the status turn to disconnected? Does `peer_disconnected(1)` come? What does `get_peer(1)` give then? | The second and third signs of design D9 already cover it; the one that never happens is left out |
  | Does a call nobody answers end by itself, and by the limit 24? | The game's 15 s end it. Nothing more |
  | Is `refuse_new_connections` obeyed by a guest, and by a host? | Guest: number by number, as D8 does anyway. Host: each caller is hung up on after arriving |
  | Does a second line from an account that has one open? | It is what `PartyPeer.drop()` before the answer is for. If the second is accepted, `_own_admits` refuses it |
  | Does `disconnect_peer(id, true)` close at once, and may it be called right after the arrival was heard? Does a call without force let the last message out? | Only the hanging up on somebody who has just arrived waits for the next poll. One asked by `CoopSession.hang_up()` still goes out in the same call, since the peer is closed right after |
  | Does `get_steam_id_for_peer_id` already answer when `peer_connected` comes? | The arrival is held back until it does, one second at most, then hung up on |
  | After `close()`, does it stop listening and let go of its callbacks, and does `create_host(0)` work again at once? | A new try each second, 5 s at most, before `PLATFORM_STUCK` |
  | Can it deliver an empty packet, or one from somebody already gone? | `PartyPeer` drops both. On a guest, with no `PartyPeer`, one empty packet ends that frame's reading |
  | May `create_host` and `create_client` be called from `poll()`, while Steam's callbacks are not running? | They are called at the end of the frame (`call_deferred`) |
  | Does `lobby` in `getFriendGamePlayed` come as an int or a text? | `is int` is asked in any case |
  | What does `setLobbyData` do past the longest value, and which is it? | A hello longer than that is not written. A lobby with no hello lets the friend call, and the hellos meet on the line |
  | Two callers who claim one number at the same moment (the open end of the add-on's #923)? | Nothing more: our `PartyPeer` turns the second away |

- [ ] 1.3 If the peer cannot be one way among several, `SteamBackend` hosts with it bare and `open_way(&"address")` first shuts Steam's: the host picks. Written in `design.md` before going on.

## 2. The peer let go, and the doorman

- [ ] 2.1 `NetManager._on_answered`: takes `request.peer`, sets it to null, installs it (design D3). `NetRequest.succeed()` compares with the instance number of what was offered. `EnetBackend` and `PartyBackend` keep nothing but weak references, in the closures of their signals too.
- [ ] 2.2 `FakeNetBackend._answer_host` asks whether the peer it offered is still open, and not `request.peer == peer`. What reads `request.peer` after READY reads `NetManager.multiplayer.multiplayer_peer` or keeps the peer it was given: `test_net_requests.gd`, `test_net_request_edges.gd`. The `Machine` of `test_net_backend_contract.gd`, which stands for `NetManager`, lets go of it too.
- [ ] 2.3 `test_net_requests.gd`: with a `weakref`, the old peer is gone after leaving, after losing the host and after hosting twice, on ENet and on `FakePartyBackend`; the same peer offered twice stays open. `test_vuelve_a_entrar_solo.gd` still passes.
- [ ] 2.4 `PartyPeer.add_way(way, peer, admits: Callable = Callable())` and `drop(peer_id: int) -> void`; `PartyBackend._own_admits(peer_id: int) -> bool`, true by default, handed over in `_own_opened` (design D6). Somebody who gets a no is never told, nor their packets.
- [ ] 2.5 `test_party_peer.gd`: a no, a no with packets behind it, `drop` from inside a signal, a number dropped and back in the same frame; exactly 1 player hosting, called twenty times by somebody who gets a no.
- [ ] 2.6 `NetManager._on_peer_met` (design D8). `test_net_requests.gd`: a guest met by number 7 before and after the host: no hello, and the wait does not start again.
- [ ] 2.7 Import, smoke and GUT pass.

## 3. The account

- [ ] 3.1 `IdentityRegistry` (design D11): `Entry.account`, `claim(player_id, proof, peer, is_dropped, account = "")`, `remember(player_id, proof, account = "")`, `account_of(player_id) -> String`. An account that is noted wins over the id, an empty proof included; an id with another account is a guest; the account is noted when the proof was enough.
- [ ] 3.2 `CoopSession`: `_let_in` hands over `lines.account_of(sender)`, and `request_join`, `answer_question` and `_take_over` give it to `refused.find()`; it is kept by peer, as `_proofs` is, so that a guest without an id and a body that waits have theirs too; `remember_player(id, proof, account = "")`, `player_account_of(id)`; `put_out` gives `refused.add()` the account, a body that waits included. `PartySaveKeeper` writes `account` beside `proof`, only when there is one, in `_row()` and in `_on_player_spawned()`, and gives it to `remember_player()`; `GameShell._on_hosting()` hands it back.
- [ ] 3.3 `NetBackend.entry_rule: Callable` and `CoopSession.entry_rule(account: String, shown_name: String) -> NetFailure.Reason` (design D7), set on `lines` in `start()` on the host. A name Steam does not have is "Alguien".
- [ ] 3.4 `FakePartyBackend`: an account for each token that comes by the pretend way, `account_of()`, and `_own_admits` that a test can write.
- [ ] 3.5 `test_identity_registry.gd`: every line of "The account of whoever comes by Steam". `test_la_cuenta_net.gd` (new, `NetHarness` with `two_ways`): its scenarios, "From the other computer", also into a full party whose host still holds the PC's line, and a kept part taken back by account, also by a copy that keeps no key; put out by account in the lobby and in a run; the rule with a full party, with a body that waits, with an old line by address still held, and between two lobbies. `test_seguir_juntos.gd` (exactly 1 player hosting: no `account` in the file; a file with `account` in one row and not in another opens) and `test_seguir_juntos_net.gd`. `test_la_firma_net.gd` and `test_la_firma_solo.gd` still pass.
- [ ] 3.6 Import, smoke and GUT pass. **First pull request.**

## 4. The names, and a Steam to pretend with

- [ ] 4.1 `names.md` goes into `tools/build/steam_names.json`: each call and signal with its number of arguments, and beside `Steam` the two classes it has not needed until now, `SteamMultiplayerPeer` and `SteamPacketPeer`.
- [ ] 4.2 `tools/build/steam_names.gd` asks `ClassDB` for those two as well (`class_get_method_list`, `class_get_signal`), and the Python test that looks for every name the game calls reads `steam_backend.gd`, whose calls go through `_ask` (design D1).
- [ ] 4.3 `fake_steam.gd` gets the calls and signals of `names.md`, on a shared world of accounts, friends and lobbies (design D15): one ordinary lobby for each account, an owner who changes when the host leaves, data only from inside or after `requestLobbyData`, answers now, later, never or bad. It says which calls it was asked, in order.
- [ ] 4.4 `FakeSteamPeer` (`game/tests/helpers/fake_steam_peer.gd`): `create_host`, `create_client`, `get_peer`, `get_steam_id_for_peer_id`; accepts everybody; tells a departure at once, outside the poll; can keep saying that it is connected after its host is gone; can fail to listen.
- [ ] 4.5 The test that compares the pretend Steam with the list reads the pretend peer too, and a list with one number changed complains. See too that `SteamLink` hears Steam with the tree stopped: a lone run stands still while an invitation is looked at. If it does not, it is mended there.
- [ ] 4.6 `steam_names.gd` against the real add-on: `steam.yml` runs it in any pull request that touches `tools/build/steam_*`, with no account. What it complains about is mended here.
- [ ] 4.7 Import, smoke and GUT pass.

## 5. Hosting

- [ ] 5.1 `NetFailure.Reason`: `PLATFORM_CLOSED`, `PLATFORM_NOT_OURS`, `PLATFORM_OLD`, `PLATFORM_STUCK`, `HOST_NOT_LISTED`, `TOO_MANY_TRIES`, after `WAY_LOST`, and their lines in `net_backends.tres`.
- [ ] 5.2 `SteamBackend` (design D1, D2): the two functions, `_ask`, the notes, `start()` with the table of "The Steam copy's backend", the two limits and the relay.
- [ ] 5.3 `_open_own()` and `_close_own()` (design D4): the order, `LOBBY_WAIT_S`, `LOBBY_AGAIN_S`, late lobbies, the lobby lost and made again. The table of the lobby, written at the opening and at each `party_changed`, only what differs; `run_id` joins what `GameShell` tells (0 until `que-viaje-es` is built). With `steam_shutdown` the way is lost and nothing more is asked.
- [ ] 5.4 `_own_admits` and `account_of` (design D6), `_own_lag_s` from the ping, half a second at most between questions. `_stretch_own` and `_flush_own` stay empty: a phone never hosts by Steam.
- [ ] 5.5 `test_steam_backend.gd` (new): every scenario of "The Steam copy's backend", "A lobby for the party" and "Who may call the host"; each number of `lobby_created`; no Steam id comes out of the backend as a number. `test_net_backend_contract.gd`: a fourth backend. `test_mas_de_una_entrada_net.gd`: what the shell tells, with `run_id`.
- [ ] 5.6 Import, smoke and GUT pass.

## 6. Coming in, and coming back

- [ ] 6.1 `_join_own(request)`: the six steps of "Coming in by the lobby", one state at a time, and its table. A `leave()` at any step leaves the lobby and forgets the rest.
- [ ] 6.2 The host's side of the number (design D5): new numbers read at each note, `entry_rule`, `drop()` first and the answer at the next poll; what somebody had is cleaned when they leave the lobby.
- [ ] 6.3 The host lost and the way back (design D9, D10); `NOT_FOUND` in `JoinScreen.SILENCES`, with `test_shell_join_rules.gd`: a party lost and not open again reads `NOT_OPEN_YET`, and one never joined, «Esa partida ya no existe.»
- [ ] 6.4 `NetHarness.by_steam` (new): the host has a `SteamBackend` on the pretend world and each client one of its own. `test_steam_backend.gd`: each number of `lobby_joined`, each step cut by `leave()`. `test_por_steam_net.gd` (new): every scenario of the two requirements with friends, a friend by address and one by Steam in one run, and a kept trip gone on with by Steam.
- [ ] 6.5 `test_por_steam_solo.gd` (new, exactly 1 player, through the shell with `ShellHarness`): alone, offline, with Steam open, closed, old, without the game and without the add-on: play, leave for later, go on; hosting alone in each of those cases.
- [ ] 6.6 Import, smoke and GUT pass. **Second pull request.**

## 7. Invitations and words

- [ ] 7.1 The row `steam` in `net_backends.tres`: `feature_tag` `steam`, the script, `join_timeout_s` 15, and its three texts. The shipped row does not move.
- [ ] 7.2 `launch_target(args)`: `+connect_lobby` in `args` and in `getLaunchCommandLine()`, else what `PartyBackend` does. `join_requested` and `new_launch_url_parameters` make the same target: `token` the lobby, `host` the account that hosts when this copy is in that lobby, was in it or has looked at it (`look()` writes it in the target), else "", `label` the name, "" when Steam does not have it. `look()` and `own_party()`.
- [ ] 7.3 `NetBackend.invite() -> bool`, `friends_to_invite()` and `invite_friend(id: String) -> bool` (design D12). `NetBackend.played_with(peer_id: int)`, called by the host's shell on `player_spawned`, and by nobody else.
- [ ] 7.4 `InviteFriendsScreen` (`game/scenes/shell/invite_friends_screen.gd/.tscn`), a paper window with a bar when the names do not fit, over `LobbyScreen` and `WaysScreen`. `WaysScreen.line()` gets its new row. `JoinScreen` shows "Alguien" for a target with no label.
- [ ] 7.5 Texts: the tables of the specs in `tools/text/en_menus.json`, `build_po.py`, the constants in the list of `test_el_ingles.gd`; `test_el_ingles_parejo.gd`.
- [ ] 7.6 `test_por_steam_solo.gd` grows: every 1-player scenario of the ui-shell requirements and of "Invitations from Steam", with keyboard and with gamepad. `test_steam_backend.gd`: the look, both ways of being opened, a damaged word. `test_shell_platform.gd`, `test_lobby_screen.gd`, `test_title_screen.gd`, `test_menu_windows.gd`, `test_el_mando_entero.gd`, `test_cuatro_en_la_balsa.gd` (the longest line of the lobby, in both languages), `test_net_backend_table.gd` (the row is picked by `steam` and by nothing else).
- [ ] 7.7 Import, smoke and GUT pass.

## 8. Documents and checks

- [ ] 8.1 `docs/v2/steam.md`: built, and what came out different (the number and the answer in place of "keeps trying"; six reasons). `docs/v2/README.md`, its row. `docs/GAME_DESIGN.md` §17. `docs/REFERENCE_DST.md`, "Client-hosted and dedicated servers". `tools/build/LEAME-STEAM.txt` (of `la-copia-de-steam`), in both languages: how to play with friends begins with "Invitar amigos", and the pasted invitation comes after "Abrir también por dirección". One sentence that says the same in `docs/release/guide.es.md` and `guide.en.md`, for whoever has the game from Steam. `docs/release/steam.md`, for the owner: "Use launch command line" ticked on Valve's site (`names.md`). `tasks/por-steam.md`.
- [ ] 8.2 By hand, without Steam: the exported program started with the two words `+connect_lobby 1` shows the title as always (read in Godot 4.7.2 that it passes over such words; not tried). `tools/net/coop_full_run.sh` once, whole, with the plain copy. After hosting, `game/tests/manual/coop_full_run.gd` calls `open_way(&"address")`, which does nothing in the plain copy: with Steam open (`check.py --steam-app`) the Steam copy opens no address by itself, and the part of the check that joins by address would call in vain.
- [ ] 8.3 Looked at in both languages at 640×360: the lobby with Steam's way open, opening and failed; the game's own list with none, three and forty friends, one of them called "Volver" and one with letters the game cannot draw; the title's two hints.
- [ ] 8.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`. **Third pull request.**

## 9. With an account and two houses

- [ ] 9.1 Two accounts, two computers, in this order: a lobby alone; an invitation; an island played together, with the log clean on both sides; leaving, and hosting again without closing the game.
- [ ] 9.2 The cases of `docs/v2/steam.md`, "By hand, in two houses", by its numbers: 1 to 7 and 9 to 14 (8 is `tu-gente-en-steam`'s). In 12, "Unirse" waits for that change too. Besides: the internet of the host's Steam cut for a minute in the middle of a trip, and whether the host's game notices that its lobby is gone (design D4); the same account back from another computer, in a run and in a kept trip, and what each computer's libreta says of that run afterwards (design, Risks); a friend who presses while the host's game loads; a refusal read as what it is, and never as "se cortó".
- [ ] 9.3 Measured and written down: the time from pressing to standing on the sand; what the number and its answer add; the delay with and without a relay, and whether `lag_s` agrees with what is seen at bat.
- [ ] 9.4 What the evening finds, mended. Import, smoke and GUT pass. **Fourth pull request.** `tasks/por-steam.md` gets whatever stays open.
