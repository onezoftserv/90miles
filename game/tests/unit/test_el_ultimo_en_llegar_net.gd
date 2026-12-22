extends GutTest
## el-ultimo-en-llegar over ENet on localhost with real shells (ShellHarness): who joins once the
## host's summary is up waits in the lobby with no body until the rematch (coop-networking "Joining a
## run that is over"), and who comes back to a run that ended as devuelto sees it as devuelto, never
## as a landing (endings-progression "Devuelto").

const COAST: StringName = &"coast_cay"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ShortJourney.restore()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _pair_in_run() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return 101)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	assert_true(await shells.begin_run())
	return [host, papo]


func test_a_new_player_at_the_summary_waits_for_the_rematch() -> void:
	var pair := await _pair_in_run()
	var host := pair[0]
	assert_true(await shells.end_run())
	var late := await shells.join_lobby("Dayana")
	assert_not_null(late, "Dayana waits in the lobby")
	if late == null:
		return
	await wait_physics_frames(10)
	var late_id: int = shells.peer_id(late)
	assert_eq(late.flow, GameShell.Flow.LOBBY)
	assert_null(host.session.body(late_id), "no body on the dead run's island")
	assert_eq(host.flow, GameShell.Flow.SUMMARY, "the host's summary stays")
	(host.screen as SummaryScreen).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	(host.screen as SummaryScreen).restart_button.pressed.emit()
	var together := func() -> bool:
		return host.session.roster.size() == 3 and late.flow == GameShell.Flow.LOBBY and late.session.roster.size() == 3
	assert_true(await shells.wait(together), "the rematch lobby lists all three")
	assert_true(await shells.begin_run(), "and all three play")
	assert_not_null(host.session.body(late_id))


func test_four_at_the_summary_leave_no_place() -> void:
	var pair := await _pair_in_run()
	var host := pair[0]
	assert_true(await shells.end_run())
	assert_false(host.session.party_full())
	for player: String in ["Dayana", "Yoel"]:
		assert_not_null(await shells.join_lobby(player))
	assert_true(host.session.party_full(), "those waiting for the rematch hold their places")


func test_back_after_a_devuelto_is_no_landing() -> void:
	ShortJourney.use()
	var pair := await _pair_in_run()
	var host := pair[0]
	var papo := pair[1]
	var papo_id: int = shells.peer_id(papo)
	host.travel.travel(COAST)
	assert_true(await shells.wait(func() -> bool: return papo.travel.island.layout.id == COAST))
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(papo_id)))
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 40.0
	result.caught = true
	for peer: int in [1, papo_id]:
		result.riders[peer] = {"health": 80.0, "energy": 60.0, "aboard": true, "dead": false}
		host.session.body(peer).set_captive(true, null, true)
	host.travel.crossing_ended(result)
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.SUMMARY), "the host's run ends")
	assert_true(host.travel.devuelto)
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.SUMMARY), "Papo gets his summary")
	assert_true(papo.travel.devuelto, "it is devuelto")
	assert_false(papo.travel.landed, "and no landing")
	assert_eq((papo.screen as SummaryScreen).heading.text, (host.screen as SummaryScreen).heading.text)
