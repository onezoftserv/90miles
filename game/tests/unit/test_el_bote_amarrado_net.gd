extends GutTest
## el-bote-amarrado over the network (escape-routes "The family's boat", "Tying the family's boat
## down"): real shells for a host and a client over ENet on localhost (ShellHarness), on a line of the
## sandbar, the storm key and the final bar. Both peers float the family's boat on the same water; the
## client's player ties it through the host, and both read the tie's line and see it tied; a client who
## drops and comes back finds it tied and holds the flag; within the last 2 s neither peer offers the
## tie and a hold the host hears then ties nothing; an untied boat is lost on both screens when the
## storm comes in, and both read the loss's line. The 1-player cases are in
## test_el_bote_amarrado_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")
const BOAT: StringName = &"bote_familia"
const TIED_FLAG: StringName = &"bote_familia_amarrado"
const LOST_FLAG: StringName = &"bote_familia_perdido"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws.
	ChainVariants.pin(&"storm_family", &"")
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null and _boat(shell) != null


static func _boat(shell: GameShell) -> RouteSighting:
	return shell.session.get_node_or_null(RouteSighting.node_name(BOAT)) as RouteSighting


static func _line(flag: StringName) -> String:
	return HudText.load_default().flag_line(flag, "es")


# Yuni hosting and Papo, both on the storm key with the sky's clock stopped. [] on a timeout.
func _pair_on_the_key() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return SOLO.RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_key(host) and _on_the_key(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the storm key")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


# The sky `seconds` on; the host sends it and the client's island reads it.
func _turn(host: GameShell, papo: GameShell, seconds: float) -> void:
	SOLO._turn(host, seconds)
	host.session.send_sky()
	var own := TideKeeper.of(papo.session)
	if own != null:
		own.step()


func test_a_client_ties_the_boat_through_the_host_and_both_read_the_line() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var boat := _boat(host)
	assert_eq(_boat(papo).position, boat.position, "the same water on both screens")
	assert_eq(_boat(papo).stage(), RouteSighting.Stage.FREE, "moored loose")
	assert_eq(_boat(papo).prompt_id, &"free_bote_familia", "his prompt offers the tie")
	assert_eq(_boat(papo).hold_time_s, 8.0, "an 8 s hold")
	var papo_body := host.session.body(shells.peer_id(papo))
	papo_body.global_position = boat.global_position
	# Papo's hold ends: the host ties it with Papo's hands.
	boat.use(papo_body)
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE, "tied")
	assert_true(host.session.run_record.has_flag(TIED_FLAG), "the host sets the tie's flag")
	await wait_process_frames(1)
	assert_eq(host.hud.note_label.shown_text(), _line(TIED_FLAG), "Yuni reads the line")
	assert_true(await shells.wait(func() -> bool: return _boat(papo).freed, SYNC_S), "Papo sees it tied")
	assert_eq(_boat(papo).stage(), RouteSighting.Stage.RIDE)
	assert_eq(_boat(papo).prompt_id, &"route_bote_familia", "his prompt is the sailing now")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(TIED_FLAG), SYNC_S), "Papo holds the flag")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == _line(TIED_FLAG), SYNC_S), "and reads the line")
	_turn(host, papo, SOLO.WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(host.session).is_blowing())
	assert_false(boat.gone, "tied, it holds")
	assert_true(await shells.wait(func() -> bool: return HurricaneKeeper.of(papo.session).is_blowing(), SYNC_S), "the storm on Papo's screen")
	assert_false(_boat(papo).gone, "and on his")


func test_a_client_back_from_a_drop_finds_the_boat_tied() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var boat := _boat(host)
	boat.use(host.session.body(1))
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE, "Yuni ties it")
	assert_true(await shells.wait(func() -> bool: return _boat(papo).freed, SYNC_S), "Papo sees it tied")
	var old_id: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		return shells.peer_id(papo) != old_id and _on_the_key(papo) and _boat(papo).freed
	assert_true(await shells.wait(back, LAND_S), "back on the key, Papo finds it tied")
	if not back.call():
		return
	assert_eq(_boat(papo).stage(), RouteSighting.Stage.RIDE)
	assert_eq(_boat(papo).position, boat.position, "on the same water")
	assert_true(papo.session.run_record.has_flag(TIED_FLAG), "he holds the run's flag")


func test_no_tie_in_the_last_seconds_and_the_loss_on_both_screens() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var boat := _boat(host)
	_turn(host, papo, SOLO.WARNING_S - 1.5)
	assert_false(HurricaneKeeper.of(host.session).ties_open(), "the ties close 2 s before it comes")
	assert_true(await shells.wait(func() -> bool: return not _boat(papo).enabled, SYNC_S), "Papo is offered no tie")
	assert_true(await shells.wait(func() -> bool: return not boat.enabled, SYNC_S), "nor Yuni")
	# Papo's hold ended inside the margin: the host hears it and ties nothing.
	var papo_body := host.session.body(shells.peer_id(papo))
	boat.interacted.emit(papo_body)
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "a late hold ties nothing")
	assert_false(host.session.run_record.has_flag(TIED_FLAG))
	_turn(host, papo, 2.0)
	assert_true(HurricaneKeeper.of(host.session).is_blowing(), "the storm comes in")
	assert_true(boat.gone, "the storm takes the loose boat")
	assert_true(host.session.run_record.has_flag(LOST_FLAG), "the host sets the loss's flag")
	await wait_process_frames(1)
	assert_eq(host.hud.note_label.shown_text(), _line(LOST_FLAG), "Yuni reads the line")
	assert_true(await shells.wait(func() -> bool: return _boat(papo).gone, SYNC_S), "gone on Papo's screen")
	assert_eq(_boat(papo).stage(), RouteSighting.Stage.GONE)
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(LOST_FLAG), SYNC_S), "Papo holds the flag")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == _line(LOST_FLAG), SYNC_S), "and reads the line")
