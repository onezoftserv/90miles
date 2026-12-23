extends GutTest
## los-viajes-del-grupo with real shells over ENet (ShellHarness): the lobby of the next trip counts the trips the
## group has made, the same for whoever comes late or back. The 1-player cases are in
## test_los_viajes_del_grupo.gd.

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _summary_of(shell: GameShell) -> SummaryScreen:
	return shell.screen as SummaryScreen


func test_the_next_lobby_counts_the_trips_of_the_group() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_false((host.screen as LobbyScreen).rematch_line.visible, "a first trip has nothing behind it")
	assert_true(await shells.begin_run(), "in the run")
	assert_true(await shells.end_run())
	assert_eq(papo._party_runs, 0, "the host counts, and only the host")
	_summary_of(host).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(host).restart_button.pressed.emit()
	var line: String = "Viaje 2 de este grupo. Lo más lejos: todavía se ve Cuba."
	assert_eq((host.screen as LobbyScreen).rematch_line.text, line)
	assert_true(await shells.wait(func() -> bool: return _summary_of(papo) != null and _summary_of(papo).restart_button.visible), "Papo can go to the boat")
	_summary_of(papo).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(papo).restart_button.pressed.emit()
	assert_true(papo.screen is LobbyScreen)
	assert_true(await shells.wait(func() -> bool: return (papo.screen as LobbyScreen).rematch_line.text == line), "and reads the same, which is the host's")


func test_whoever_comes_back_after_the_call_reads_it_too() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	assert_true(await shells.end_run())
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.multiplayer.get_peers().is_empty()), "Papo is gone")
	_summary_of(host).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(host).restart_button.pressed.emit()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.screen is LobbyScreen), "Papo is back")
	assert_eq((papo.screen as LobbyScreen).rematch_line.text, "Viaje 2 de este grupo. Lo más lejos: todavía se ve Cuba.")
	assert_true((papo.screen as LobbyScreen).rematch_line.visible)
	assert_eq((papo.screen as LobbyScreen).rematch_line.text, (host.screen as LobbyScreen).rematch_line.text, "the same as the host")


func test_a_group_that_landed_knows_the_way() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	host._party_runs = 2
	host._party_mile = Journey.total_miles()
	assert_true(await shells.end_run())
	_summary_of(host).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(host).restart_button.pressed.emit()
	assert_true(await shells.wait(func() -> bool: return _summary_of(papo) != null and _summary_of(papo).restart_button.visible), "Papo can go to the boat")
	_summary_of(papo).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(papo).restart_button.pressed.emit()
	for shell: GameShell in [host, papo] as Array[GameShell]:
		assert_true(await shells.wait(func() -> bool: return (shell.screen as LobbyScreen).rematch_line.text == "Viaje 4 de este grupo, que ya sabe llegar."), "one lost run later they still do")


## tu-mejor-viaje: the group's landings are counted as the run ends, and every screen says them.
func test_a_group_that_keeps_making_it_reads_how_often() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	host._party_runs = 2
	host._party_mile = Journey.total_miles()
	host._party_landings = 1
	host.travel.landed = true
	assert_true(await shells.end_run())
	assert_eq(host._party_landings, 2, "this one too")
	assert_eq(papo._party_landings, 0, "the host counts, and only the host")
	_summary_of(host).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(host).show_all_prizes()
	_summary_of(host).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(host).restart_button.pressed.emit()
	assert_true(await shells.wait(func() -> bool: return _summary_of(papo) != null and _summary_of(papo).restart_button.visible), "Papo can go to the boat")
	_summary_of(papo).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	_summary_of(papo).restart_button.pressed.emit()
	for shell: GameShell in [host, papo] as Array[GameShell]:
		assert_true(await shells.wait(func() -> bool: return (shell.screen as LobbyScreen).rematch_line.text == "Viaje 4 de este grupo. Ya llegaron 2 veces."), "both read it")
