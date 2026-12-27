## 1. The day in the profile, for a party

- [ ] 1.1 `DailyLedger`: the `g…` rows; `gone() -> PackedInt64Array` (30 pairs of date and `run_id`, whatever became of them; a `run_id` goes up to 4,294,967,295 and does not fit a `PackedInt32Array`), `has_been(date, id)`, `apart` 2 and 4, a row closed with no count and opened again by its own name (design D10); in `PerfilMerge` such a row gives way to one of the same name that is under way or has a count.
- [ ] 1.2 `PartySave` with the name `viaje-diario-grupo.cfg`; `group_save()` gives it for a daily, counted or repeated.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The lobby

- [ ] 2.1 `request_join` with the days gone, a `PackedInt64Array` (checked: at most 30 pairs, each a real date); the refusal of design D5 with its line.
- [ ] 2.2 `LobbyScreen`: the host's button, the line for everybody, each one's oficio, «Tu pinta» with the focus in a client's, two at least and everybody back (design D8), the two clocks, the button that is off or not there (design D13 and the spec). `receive_trip(kind, date, number, went, place)`, to each guest with the place of their own card, sent again when somebody comes or goes: in a new trip or a repetition their place in the order of the seats; in a trip gone on with, for a newcomer that of the first card that nobody in its file nor a newcomer before them has, and -1 for whoever is in the file (design D11).
- [ ] 2.3 `GameShell`: from the page and from the lobby (`_rematch()` with `next_run`), the day that turned while the lobby waited (design D2, a new trip only), `next_run` emptied when no run comes of it (design D1), yesterday's asked about first and closed when today's starts (design D13), the kind settled in `begin_run()`.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. The trip and its end

- [ ] 3.1 The rows: on a guest in one place, `_on_world_state`, by `began`; on the host in `before_the_rest`, before the first `_admit` (design D6). `receive_score`, with the host's mark, into the row of the name in the message, written as soon as it arrives, whatever this copy is showing: its run (the host gave up and no summary comes), its summary, or the lobby (back after the 90 seconds). If this copy's summary shows, it adds the cause and `nth`. With no row of that name, or one with `apart` 4, nothing is written.
- [ ] 3.2 The host gives up (design D9): count, wait, close; `HostLostScreen` with the line.
- [ ] 3.3 Going on: the page's half and `go_on_group` with the day's file; the sittings from the host's count.
- [ ] 3.4 After the summary, the host's "Repetir por amor al arte" makes the lobby again with the same date.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. What is seen

- [ ] 4.1 The party's half of `DailyScreen` by the table in the spec.
- [ ] 4.2 `ShareText.result` with the size.
- [ ] 4.3 The run menu's questions for a host and for a guest.
- [ ] 4.4 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list.
- [ ] 4.5 The drawings (`docs/v2/art/lo-que-toca-hoy.md`): the party's card and its slip, the lobby's line and «Quitar lo de hoy».
- [ ] 4.6 Import, smoke and GUT pass.

## 5. Tests

- [ ] 5.1 `test_lo_que_toca_al_grupo_net.gd` (a host and two guests): from the lobby; one result on three profiles, with a dead one; four oficios; one who had been; one who comes in halfway; one who drops and comes back; one who had been and is refused, with no body left on the sand; one who started with another party, left by the menu and joins this one (the trip starts as a repeated one, and under way they are refused); a new friend in the lobby of a trip gone on with is marked as joined halfway; a repeated trip spends the day of whoever had not been; the day that turns while the lobby waits (a new trip, a repetition and one gone on with); one of the trips has a `run_id` above 2,147,483,647; the host presses "Empezar viaje" before everybody is back; the host gives up; a guest who was dead or aboard, dropped when the party landed and comes back has the result, and after 07:00 UTC with the host's mark and not their own; the host's program dies, and the day turns; the host goes on two days later; a full disk at the host's start (nobody's day is spent); a second window at its title closes the day after 07:00 UTC and the trip then lands: the result stays; a trip gone on with, by the host alone and with a newcomer (whose oficio nobody in the file has).
- [ ] 5.2 `test_lo_que_toca_al_grupo_solo.gd` (exactly 1 player): hosting alone can't start it; the lone trip of the same date has other islands and its row does not move; the page's party half offline; the port is taken, or the opening is cancelled: the next lone run is a normal one; yesterday's and today's party trips left halfway, from the page and from the lobby.
- [ ] 5.3 `test_la_clave_net.gd`, `test_lobby_screen.gd`, `test_seguir_juntos_net.gd`, `test_shell_join_rules.gd`, `test_menu_windows.gd`.
- [ ] 5.4 The co-op check with real processes (`tools/net`): a host and three guests play a daily to its end and the four profiles are compared.
- [ ] 5.5 Import, smoke and GUT pass.

## 6. Documents and checks

- [ ] 6.1 `docs/GAME_DESIGN.md` §3; `docs/v2/daily-seeds-challenges.md` (built; D2, D8 and D12 differ from the plan); `docs/PLAYTEST.md` (an evening of three friends); `tasks/lo-que-toca-al-grupo.md`.
- [ ] 6.2 The lobby and the page looked at in both languages at 640×360 and on the phone's size, with four names.
- [ ] 6.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
