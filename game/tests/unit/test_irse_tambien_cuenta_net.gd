extends GutTest
## irse-tambien-cuenta with real shells over ENet (ShellHarness): a guest who leaves a run on their feet is paid for it
## at once, however they leave and however often, and the run is one run; a host who gives it up is paid too, and
## nobody twice. The 1-player cases are in test_irse_tambien_cuenta.gd.

const SYNC_S: float = 10.0
const S := DataEnums.Skill

var shells: ShellHarness
var host: GameShell
var papo: GameShell
# Papo's peer in the run he left last.
var _peer: int = 0


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()
	papo = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)


func after_each() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _perfil(shell: GameShell) -> Perfil:
	return Perfil.load_from(Perfil.path_beside(shell.settings_path))


func _per_island(islands: int) -> int:
	return mini(islands * Puntos.tuning().points_per_island, Puntos.tuning().max_banked)


func _to_island(number: int) -> void:
	while host.travel.history.current_index() < number:
		var next: int = host.travel.history.current_index() + 1
		host.travel.travel(host.travel.next_id())
		assert_true(await shells.wait(func() -> bool: return papo.travel == null or papo.travel.history.current_index() == next, SYNC_S), "on island %d" % next)
	await wait_seconds(0.5)


func _his() -> PlayerBody:
	return host.session.body(shells.peer_id(papo))


func _xp() -> int:
	var body: PlayerBody = papo.session.body(shells.peer_id(papo))
	return Practica.of(body).xp(S.BUILDING) if body != null else -1


func _learn(most: int) -> void:
	var practica := Practica.of(_his())
	practica._xp[S.BUILDING] = most
	practica._tell(false)
	assert_true(await shells.wait(func() -> bool: return _xp() == most, SYNC_S), "he learns to build")


# What the question says to a guest who has something to take.
func _taking(line: String) -> String:
	return "%s %s" % [PauseMenu.TAKE_LINE, line]


# Papo picks "Salir de la partida" and "Salir": what the question said. His connection closes with it, as
# NetManager.leave() does in the game.
func _papo_leaves() -> String:
	var menu: PauseMenu = papo.hud.pause_menu
	menu.open()
	menu.ask_abandon()
	var said: String = (menu.view as ConfirmBox).line.text
	_peer = shells.peer_id(papo)
	(menu.view as ConfirmBox).confirm_button.pressed.emit()
	shells._close.call_deferred(shells.apis[1])
	await wait_process_frames(2)
	return said


# The 90 s his body waits go by.
func _his_time_is_up() -> void:
	var peer: int = _peer
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S), "he drops")
	host.session.shorten_drop(peer, 0.1)
	assert_true(await shells.wait(func() -> bool: return host.session.body(peer) == null, SYNC_S), "and is out of the run")


func _papo_comes_back() -> void:
	(papo.screen as SummaryScreen).home_requested.emit()
	assert_eq(papo.flow, GameShell.Flow.TITLE)
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.RUN and _his() != null, SYNC_S), "he is back")
	await wait_seconds(0.5)


func test_a_guest_who_leaves_on_their_feet_sees_what_they_won() -> void:
	await _to_island(2)
	assert_eq(await _papo_leaves(), _taking(PauseMenu.ABANDON_LINES[PauseMenu.Role.CLIENT]))
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	var summary := papo.screen as SummaryScreen
	assert_eq(summary.heading.text, SummaryScreen.LEFT_HEADING)
	assert_eq(summary.note.text, SummaryScreen.LEFT_NOTE)
	assert_false(summary.restart_button.visible)
	assert_eq(summary.summary.entries.filter(func(entry: Dictionary) -> bool: return entry["left"]).map(func(entry: Dictionary) -> String: return entry["name"]), ["Papo"], "and the others go on")
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq(_perfil(papo).run_log[0]["end"], RecuerdosKeeper.LEFT_CAUSE)
	assert_eq(_perfil(papo).guest_run.get("run"), _perfil(papo).run_log[0].get("run"), "their part of the run waits")
	papo.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_eq(_perfil(papo).runs, 1, "the window closed on the summary pays nothing more")
	assert_eq(host.flow, GameShell.Flow.RUN)
	assert_eq(_perfil(host).runs, 0, "the host's run goes on")


# In the same body, with all he had learned: every time pays only what is new.
func test_leaving_twice_and_staying_to_the_end_is_one_run() -> void:
	await _to_island(2)
	await _learn(40)
	RecuerdosKeeper.of(papo.session).met(&"ramon")
	await _papo_leaves()
	var carried: int = _perfil(papo).carried_xp.get(int(S.BUILDING), 0)
	assert_eq(carried, int(40 * Experiencia.tuning().carry_share_loss))
	await _his_time_is_up()
	await _papo_comes_back()
	assert_true(await shells.wait(func() -> bool: return _xp() == 40, SYNC_S), "as he left")
	await _papo_leaves()
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2), "nothing new")
	assert_eq(_perfil(papo).carried_xp.get(int(S.BUILDING), 0), carried)
	await _his_time_is_up()
	await _papo_comes_back()
	await _to_island(3)
	await _learn(60)
	RecuerdosKeeper.of(papo.session).met(&"ramon")
	assert_true(await shells.end_run(), "it ends")
	var kept := _perfil(papo)
	assert_eq(kept.runs, 1, "one run")
	assert_eq(kept.run_log.size(), 1)
	assert_false(kept.run_log[0].has(Perfil.LOG_CUT))
	assert_eq(kept.puntos, _per_island(3))
	assert_eq(kept.count_of(Conocidos.COUNT_KEY % "ramon"), 1)
	assert_eq(kept.carried_xp.get(int(S.BUILDING), 0), int(60 * Experiencia.tuning().carry_share_loss), "weighed whole, paid once")


# The guard had him, so his part does not wait: another body, from what the first one left him.
func test_a_captive_who_leaves_comes_back_as_somebody_new() -> void:
	await _to_island(2)
	await _learn(40)
	_his().set_captive(true)
	assert_true(await shells.wait(func() -> bool: return papo.session.body(shells.peer_id(papo)).captive, SYNC_S))
	assert_eq(await _papo_leaves(), _taking(PauseMenu.ABANDON_LINE_HELD))
	var carried: int = _perfil(papo).carried_xp.get(int(S.BUILDING), 0)
	await _his_time_is_up()
	await _papo_comes_back()
	assert_true(await shells.wait(func() -> bool: return _xp() == carried, SYNC_S), "with what he takes from run to run")
	await _learn(carried + 20)
	assert_true(await shells.end_run())
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq(_perfil(papo).carried_xp.get(int(S.BUILDING), 0), carried + int(20 * Experiencia.tuning().carry_share_loss))


# Yuni is dead and Papo is all that is left of the run.
func test_the_last_one_alive_is_told_that_the_run_ends_without_them() -> void:
	await _to_island(2)
	host.session.body(1).meters.dead = true
	assert_true(await shells.wait(func() -> bool: return papo.session.body(1).meters.dead, SYNC_S))
	assert_eq(await _papo_leaves(), _taking(PauseMenu.ABANDON_LINE_LAST))
	assert_eq((papo.screen as SummaryScreen).note.text, SummaryScreen.LEFT_LAST_NOTE)
	await _his_time_is_up()
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.SUMMARY, SYNC_S), "and so it does")


# The same when the friend who is not dead has gone home too, and when he is down himself.
func test_an_empty_body_is_nobody_to_go_on_without_them() -> void:
	var yeny: GameShell = shells.add_client("Yeny")
	assert_true(await shells.wait(func() -> bool: return yeny.flow == GameShell.Flow.RUN and host.session.body(shells.peer_id(yeny)) != null, SYNC_S), "Yeny is in")
	await _to_island(2)
	host.session.body(1).meters.dead = true
	var hers: int = shells.peer_id(yeny)
	var his: int = shells.peer_id(papo)
	assert_true(await shells.wait(func() -> bool: return papo.session.body(1).meters.dead, SYNC_S))
	assert_true(papo.session.others_play_on(his), "Yeny is still playing")
	shells.go_home(yeny)
	assert_true(await shells.wait(func() -> bool: return papo.session.is_dropped(hers), SYNC_S), "she says goodnight")
	assert_false(papo.session.others_play_on(his))
	_his().meters.downed_time_left_s = 60.0
	_his().meters.last_stand = true
	assert_true(await shells.wait(func() -> bool: return papo.session.body(his).meters.last_stand, SYNC_S))
	assert_eq(await _papo_leaves(), _taking(PauseMenu.ABANDON_LINE_END))
	assert_eq((papo.screen as SummaryScreen).note.text, SummaryScreen.LEFT_LAST_NOTE)


# The host's own way home, as the game does it: the run comes apart some frames before the socket closes.
func test_a_host_who_goes_home_leaves_nobody_unpaid() -> void:
	await _to_island(2)
	host.back_to_title()
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "Papo sees the host go")
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))


func test_a_host_who_closes_the_window_leaves_nobody_unpaid() -> void:
	await _to_island(2)
	host.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	await wait_process_frames(1)
	host._end_run()
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "Papo sees the host go")
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))


# While Papo is reading the question, Yuni closes the game for everybody. se-acabo-pa-todos: he is told that it is over.
func test_a_host_who_gives_the_run_up_is_paid_and_nobody_twice() -> void:
	await _to_island(2)
	papo.hud.pause_menu.open()
	papo.hud.pause_menu.ask_abandon()
	var menu: PauseMenu = host.hud.pause_menu
	menu.open()
	menu.ask_abandon()
	assert_string_starts_with((menu.view as ConfirmBox).line.text, PauseMenu.COUNTED_LINES[PauseMenu.Role.HOST])
	(menu.view as ConfirmBox).confirm_button.pressed.emit()
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.SUMMARY, SYNC_S), "once Papo has heard")
	shells._close(shells.apis[0])
	var summary := host.screen as SummaryScreen
	assert_eq(summary.heading.text, SummaryScreen.GIVEN_UP_HEADING)
	assert_false(summary.restart_button.visible, "the party is gone: only the way home")
	assert_true(summary.home_button.visible)
	assert_eq(_perfil(host).runs, 1)
	assert_eq(_perfil(host).puntos, _per_island(2))
	assert_false(_perfil(host).run_log[0].has(Perfil.LOG_CUT))
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "Papo sees the host go")
	assert_eq(papo.host_lost_screen.title.text, HostLostScreen.CALLED_OFF_TITLE)
	assert_eq(papo.host_lost_screen.message.text, HostLostScreen.CALLED_OFF)
	assert_false(papo.host_lost_screen.return_button.visible, "there is nowhere to go back to")
	papo._leave_host_lost()
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	var his := papo.screen as SummaryScreen
	assert_eq(his.heading.text, SummaryScreen.CALLED_OFF_HEADING)
	assert_eq(his.note.text, SummaryScreen.CALLED_OFF_NOTE)
	assert_eq(his.rows(), ["Papo: Llegó hasta aquí", "Yuni: Llegó hasta aquí"] as Array[String], "nobody is still on the way")
	assert_eq(_perfil(papo).run_log[0]["end"], RecuerdosKeeper.CALLED_OFF_CAUSE)
	assert_false(_perfil(papo).run_log[0].has(Perfil.LOG_CUT), "and no later end takes its place")
	assert_true(_perfil(papo).guest_run.is_empty(), "his title does not speak of it")
	assert_false(host.go_on_group(), "and nobody opens it again")


# On the first island there is nothing to count, and still nothing to wait for.
func test_a_run_called_off_on_the_first_island_leaves_nothing_behind() -> void:
	assert_eq(_perfil(papo).guest_run.get("run"), RunKind.run_id(host.session), "his part of it was kept as he went in")
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	host._abandon()
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.TITLE, SYNC_S))
	shells._close(shells.apis[0])
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "Papo sees the host go")
	assert_eq(papo.host_lost_screen.title.text, HostLostScreen.CALLED_OFF_TITLE)
	assert_false(papo.host_lost_screen.return_button.visible)
	papo._leave_host_lost()
	await wait_physics_frames(2)
	assert_eq(papo.flow, GameShell.Flow.TITLE)
	assert_eq(_perfil(papo).runs, 0)
	assert_true(_perfil(papo).guest_run.is_empty())


# A guest who does not answer: the host waits as long as for a run left for later, and goes.
func test_a_host_does_not_wait_for_ever_to_be_heard() -> void:
	await _to_island(2)
	var now: Array[float] = [100.0]
	host.clock = func() -> float: return now[0]
	host.session._unaware[shells.peer_id(papo)] = 5
	host._abandon()
	await wait_seconds(0.3)
	assert_eq(host.flow, GameShell.Flow.RUN)
	now[0] += GameShell.PUT_AWAY_S + 0.1
	await wait_process_frames(3)
	assert_eq(host.flow, GameShell.Flow.SUMMARY)
	shells._close(shells.apis[0])


# Two words on their way at once: the last one is what happens, on both screens.
func test_saving_it_after_all_is_what_counts() -> void:
	await _to_island(2)
	host._abandon()
	assert_eq(host.flow, GameShell.Flow.RUN, "waiting to be heard")
	host._leave_for_later()
	assert_true(await shells.wait(func() -> bool: return host.flow != GameShell.Flow.RUN, SYNC_S))
	assert_eq(host.flow, GameShell.Flow.TITLE)
	await wait_process_frames(4)
	assert_eq(host.flow, GameShell.Flow.TITLE, "and it stays")
	assert_eq(_perfil(host).runs, 0)
	assert_false(host.group_save().read().is_empty(), "the run is kept")
	shells._close(shells.apis[0])
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	assert_eq(papo.host_lost_screen.message.text, HostLostScreen.PUT_AWAY)


# "Guardar y salir": the host, who is in it whenever it goes on, waits for its end. A guest may miss that evening.
func test_a_guest_of_a_run_left_for_later_goes_home_paid() -> void:
	await _to_island(2)
	host._leave_for_later()
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.TITLE, SYNC_S))
	shells._close(shells.apis[0])
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	assert_eq(papo.host_lost_screen.message.text, HostLostScreen.PUT_AWAY)
	papo._leave_host_lost()
	var summary := papo.screen as SummaryScreen
	assert_eq(summary.heading.text, SummaryScreen.LEFT_HEADING)
	assert_eq(summary.note.text, SummaryScreen.SAVED_NOTE)
	assert_false(summary.summary.entries.any(func(entry: Dictionary) -> bool: return entry["left"]), "everybody is still on the way")
	assert_eq(_perfil(host).runs, 0)
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq(_perfil(papo).run_log[0]["end"], RecuerdosKeeper.SAVED_CAUSE)
	# Another evening. a-las-claras: the way back in is under his hand.
	summary.home_requested.emit()
	var join := (papo.screen as TitleScreen)._menu.get_node(^"Join") as Button
	assert_true(join.has_focus())
	assert_eq((papo.screen as TitleScreen)._guest_waits, Habla.t(TitleScreen.GUEST_WAITS) % ["Yuni", 2])
	shells.go_on_group()
	assert_string_contains((host.screen as LobbyScreen).rematch_line.text, Habla.t(LobbyScreen.MISSING_ONE) % "Papo")
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run())
	await wait_seconds(0.5)
	await _to_island(3)
	assert_true(await shells.end_run())
	for shell: GameShell in [host, papo]:
		assert_eq(_perfil(shell).runs, 1, "one run")
		assert_eq(_perfil(shell).puntos, _per_island(3), "each island once")


# The bank had room for one of the two islands; the other is still owed when they have spent it all.
func test_what_a_full_bank_had_no_room_for_is_paid_at_the_end() -> void:
	await _to_island(2)
	var bank: Perfil = LibretaKeeper.of(papo.session).perfil
	bank.puntos = Puntos.tuning().max_banked - 1
	bank.save()
	await _papo_leaves()
	assert_eq((papo.screen as SummaryScreen).summary.points_earned, 1)
	var spent := _perfil(papo)
	assert_eq(spent.puntos, Puntos.tuning().max_banked)
	spent.puntos = 0
	spent.save()
	await _his_time_is_up()
	await _papo_comes_back()
	await _to_island(3)
	assert_true(await shells.end_run())
	assert_eq(_perfil(papo).puntos, _per_island(3) - 1)


# The word that the run is kept is still on its way when Yuni gives it up after all.
func test_giving_up_a_run_while_it_is_put_away_shows_its_summary() -> void:
	await _to_island(2)
	host._leave_for_later()
	assert_eq(host.flow, GameShell.Flow.RUN, "waiting to be heard")
	host._abandon()
	assert_true(await shells.wait(func() -> bool: return host.flow != GameShell.Flow.RUN, SYNC_S))
	assert_eq(host.flow, GameShell.Flow.SUMMARY)
	shells._close(shells.apis[0])
	await wait_process_frames(4)
	assert_eq(host.flow, GameShell.Flow.SUMMARY, "and it stays")
	assert_eq(_perfil(host).runs, 1)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	assert_eq(papo.host_lost_screen.message.text, HostLostScreen.CALLED_OFF)


# The same on the first island, where nothing is counted: nobody is offered a run that is over.
func test_giving_up_what_was_just_put_away_leaves_no_run() -> void:
	host._leave_for_later()
	assert_false(host.group_save().read().is_empty())
	host._abandon()
	assert_true(await shells.wait(func() -> bool: return host.flow != GameShell.Flow.RUN, SYNC_S))
	assert_eq(host.flow, GameShell.Flow.TITLE)
	assert_true(host.group_save().read().is_empty())
	shells._close(shells.apis[0])
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	assert_eq(papo.host_lost_screen.message.text, HostLostScreen.CALLED_OFF)


# Papo may have read that it is over, and Yuni does not wait for the rest to hear it: it is over.
func test_closing_the_window_while_it_is_told_gives_the_run_up() -> void:
	await _to_island(2)
	host._abandon()
	assert_eq(host.flow, GameShell.Flow.RUN, "waiting to be heard")
	host.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_eq(_perfil(host).runs, 1)
	assert_eq(_perfil(host).run_log[0]["end"], RecuerdosKeeper.LEFT_CAUSE)
	host._end_run()
	assert_true(host.group_save().read().is_empty() or host.group_save().has_ended(host.group_save().read(), _perfil(host).run_log), "and nobody is offered it")


# a-las-claras: nothing starts over for whoever had died. They are told what they go back to.
func test_the_dead_are_not_promised_a_shore() -> void:
	await _to_island(2)
	_his().meters.dead = true
	assert_true(await shells.wait(func() -> bool: return papo.session.body(shells.peer_id(papo)).meters.dead, SYNC_S))
	host._leave_for_later()
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.TITLE, SYNC_S))
	shells._close(shells.apis[0])
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	assert_eq(papo.host_lost_screen.next_step.text, "%s %s" % [Habla.t(HostLostScreen.PUT_AWAY_NEXT_DEAD), Habla.t(HostLostScreen.RETURNS_NEXT)])
	papo._leave_host_lost()
	var summary := papo.screen as SummaryScreen
	assert_eq(summary.note.text, "%s %s" % [Habla.t(SummaryScreen.SAVED_NOTE_DEAD), Habla.t(HostLostScreen.RETURNS_NEXT)])
	summary.home_requested.emit()
	assert_true(((papo.screen as TitleScreen)._menu.get_node(^"Join") as Button).has_focus(), "he is back on the next island")


# And if the line falls, whoever has come back once already is promised no more.
func test_the_dead_who_came_back_once_only_watch() -> void:
	await _to_island(2)
	for body: PlayerBody in [_his(), papo.session.body(shells.peer_id(papo))]:
		body.meters.came_back = true
	_his().meters.dead = true
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	assert_true(await shells.wait(func() -> bool: return papo.session.body(shells.peer_id(papo)).meters.dead, SYNC_S))
	host.back_to_title()
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	assert_eq(papo.host_lost_screen.next_step.text, HostLostScreen.DEAD_NEXT)
	assert_true(papo.host_lost_screen.return_button.visible, "he may still go and watch")
	papo._leave_host_lost()
	assert_eq((papo.screen as SummaryScreen).note.text, SummaryScreen.CUT_NOTE_DEAD)
	assert_eq((papo.screen as SummaryScreen).heading.text, SummaryScreen.CUT_HEADING, "the run is not over")


# Nothing can be written to Papo's profile, or it can again (the folder in the way has another in it, or the first
# save that failed would take it away).
func _fill_his_disk(full: bool) -> void:
	var scratch: String = ProjectSettings.globalize_path(Perfil.path_beside(papo.settings_path) + SafeConfig.TMP)
	if full:
		assert_eq(DirAccess.make_dir_recursive_absolute(scratch.path_join("lleno")), OK)
		return
	assert_eq(DirAccess.remove_absolute(scratch.path_join("lleno")), OK)
	assert_eq(DirAccess.remove_absolute(scratch), OK)


# The host's game falls with Papo's disk full: what he won is written nowhere.
func _lose_the_host_with_a_full_disk() -> void:
	LibretaKeeper.of(papo.session).put_aside()
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	_fill_his_disk(true)
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "Papo sees the host go")
	await wait_physics_frames(2)
	assert_eq(_perfil(papo).runs, 0)


# "Volver a entrar": NetManager would open a new connection; the branch's own is opened by hand.
func _papo_goes_back_in() -> void:
	shells.apis[1].multiplayer_peer = NetPeers.create_client("127.0.0.1", 1)
	papo.host_lost_screen.return_requested.emit()


func test_he_made_room_before_going_back_in() -> void:
	await _to_island(2)
	await _lose_the_host_with_a_full_disk()
	_fill_his_disk(false)
	_papo_goes_back_in()
	assert_eq(_perfil(papo).runs, 1, "the run he goes into reads it from the disk")
	assert_eq(_perfil(papo).puntos, _per_island(2))


func test_a_count_that_was_never_written_is_not_told_as_paid() -> void:
	await _to_island(2)
	await _lose_the_host_with_a_full_disk()
	_papo_goes_back_in()
	_fill_his_disk(false)
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run())
	await wait_seconds(0.5)
	assert_true(await shells.end_run())
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq((papo.screen as SummaryScreen).summary.points_earned, _per_island(2), "told as they were banked")


# The host took a call and it is long: "Salir" on that window is leaving like any other.
func test_a_guest_who_does_not_wait_for_the_hosts_call_is_paid() -> void:
	await _to_island(2)
	papo.session.host_away = true
	papo.session.host_away_changed.emit()
	assert_not_null(papo.away_screen)
	papo.away_screen.back_requested.emit()
	shells._close(shells.apis[1])
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	assert_null(papo.away_screen)
	assert_eq((papo.screen as SummaryScreen).note.text, SummaryScreen.LEFT_NOTE)
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))


# Papo's own phone rang for minutes and the host is not there any more when he hangs up.
func test_a_guest_back_from_a_call_to_nobody_is_paid() -> void:
	await _to_island(2)
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	shells.apis[1].multiplayer_peer = NetPeers.create_client("127.0.0.1", 1)
	assert_true(papo.join_again())
	papo._on_join_failed()
	(papo.screen as JoinScreen).back_requested.emit()
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	assert_eq((papo.screen as SummaryScreen).note.text, SummaryScreen.CUT_NOTE)
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))


# The host saved and went in the very frame he pressed "Salir": the window over the run has the way out.
func test_leaving_a_run_whose_host_has_just_gone_counts_it_once() -> void:
	await _to_island(2)
	papo.session.put_away = true
	papo._on_host_lost()
	papo._abandon()
	assert_eq(papo.flow, GameShell.Flow.HOST_LOST)
	shells._close.call_deferred(shells.apis[1])
	await wait_process_frames(2)
	papo._leave_host_lost()
	assert_eq(_perfil(papo).runs, 1)
	assert_true(_perfil(papo).run_log[0].has(Perfil.LOG_CUT), "and it may go on")


func test_on_the_first_island_there_is_nothing_to_count() -> void:
	assert_eq(await _papo_leaves(), PauseMenu.ABANDON_LINES[PauseMenu.Role.CLIENT])
	assert_eq(papo.flow, GameShell.Flow.TITLE)
	assert_eq(_perfil(papo).runs, 0)
