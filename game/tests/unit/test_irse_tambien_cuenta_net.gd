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
	assert_eq(await _papo_leaves(), PauseMenu.COUNTED_LINES[PauseMenu.Role.CLIENT])
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	var summary := papo.screen as SummaryScreen
	assert_eq(summary.heading.text, SummaryScreen.LEFT_HEADING)
	assert_eq(summary.note.text, SummaryScreen.LEFT_NOTE)
	assert_false(summary.restart_button.visible)
	assert_eq(summary.summary.entries.filter(func(entry: Dictionary) -> bool: return entry["left"]).map(func(entry: Dictionary) -> String: return entry["name"]), ["Papo"], "and the others go on")
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq(_perfil(papo).run_log[0]["end"], RecuerdosKeeper.LEFT_CAUSE)
	assert_eq(_perfil(papo).guest_run.get("run"), 7, "their part of the run waits")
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
	await _papo_leaves()
	var carried: int = _perfil(papo).carried_xp.get(int(S.BUILDING), 0)
	await _his_time_is_up()
	await _papo_comes_back()
	assert_true(await shells.wait(func() -> bool: return _xp() == carried, SYNC_S), "with what he takes from run to run")
	await _learn(carried + 20)
	assert_true(await shells.end_run())
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq(_perfil(papo).carried_xp.get(int(S.BUILDING), 0), carried + int(20 * Experiencia.tuning().carry_share_loss))


# While Papo is reading the question, Yuni closes the game for everybody.
func test_a_host_who_gives_the_run_up_is_paid_and_nobody_twice() -> void:
	await _to_island(2)
	papo.hud.pause_menu.open()
	papo.hud.pause_menu.ask_abandon()
	var menu: PauseMenu = host.hud.pause_menu
	menu.open()
	menu.ask_abandon()
	assert_eq((menu.view as ConfirmBox).line.text, PauseMenu.COUNTED_LINES[PauseMenu.Role.HOST])
	(menu.view as ConfirmBox).confirm_button.pressed.emit()
	shells._close.call_deferred(shells.apis[0])
	await wait_process_frames(2)
	assert_eq(host.flow, GameShell.Flow.SUMMARY)
	var summary := host.screen as SummaryScreen
	assert_eq(summary.heading.text, SummaryScreen.GIVEN_UP_HEADING)
	assert_false(summary.restart_button.visible, "the party is gone: only the way home")
	assert_true(summary.home_button.visible)
	assert_eq(_perfil(host).runs, 1)
	assert_eq(_perfil(host).puntos, _per_island(2))
	assert_false(_perfil(host).run_log[0].has(Perfil.LOG_CUT))
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "Papo sees the host go")
	papo._leave_host_lost()
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq((papo.screen as SummaryScreen).heading.text, SummaryScreen.CUT_HEADING)
	assert_false(host.go_on_group(), "and nobody opens it again")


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
	assert_eq(summary.note.text, SummaryScreen.CUT_NOTE)
	assert_false(summary.summary.entries.any(func(entry: Dictionary) -> bool: return entry["left"]), "everybody is still on the way")
	assert_eq(_perfil(host).runs, 0)
	assert_eq(_perfil(papo).runs, 1)
	assert_eq(_perfil(papo).puntos, _per_island(2))
	assert_eq(_perfil(papo).run_log[0]["end"], RecuerdosKeeper.SAVED_CAUSE)
	# Another evening.
	summary.home_requested.emit()
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run())
	await wait_seconds(0.5)
	await _to_island(3)
	assert_true(await shells.end_run())
	for shell: GameShell in [host, papo]:
		assert_eq(_perfil(shell).runs, 1, "one run")
		assert_eq(_perfil(shell).puntos, _per_island(3), "each island once")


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
