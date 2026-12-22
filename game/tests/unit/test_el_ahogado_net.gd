extends GutTest
## el-ahogado over the network (island-generation "The drowned man"; coop-networking "Set pieces on every
## peer"): real shells for a host and clients over ENet on localhost (ShellHarness), landed on the
## shipwreck reef with Yunior's errand open. The drowned man lies in the same shore cell on both. Papo
## starts covering him from his own screen; when the stones are done both screens show the grave, Papo has
## the letters and the watch, and Yuni, standing by, has the same peace. Tito, joining after, finds the
## grave. The 1-player cases are in test_el_ahogado_solo.gd.

const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"wreck_freighter"
const PIECE: StringName = &"el_ahogado"
const SITE: NodePath = ^"SetPiece_el_ahogado"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	shells.teardown()
	SetPieceSites.hold_off()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _site(shell: GameShell) -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite if is_instance_valid(shell.session) else null


static func _on(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) and _site(shell) != null


static func _frame_shown(shell: GameShell) -> int:
	return (_site(shell).look as SetPieceProp).frame


func test_one_grave_on_every_screen() -> void:
	Journey.use(CARGUERO_SOLO._carguero_journey())
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on(host) and _on(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the reef")
	if not landed.call():
		return
	shells.silence_input()
	host.session.run_record.set_flag(&"companion_yunior_alive")
	var peer: int = shells.peer_id(papo)
	assert_eq(_site(papo).cell, _site(host).cell, "the same shore on both")
	assert_eq(_frame_shown(papo), 0, "as the sea left him")
	var beside: Vector2 = _site(host).global_position
	for shell: GameShell in [host, papo]:
		shell.session.body(peer).global_position = beside
	var yuni := host.session.body(CoopSession.HOST_ID)
	yuni.global_position = beside
	yuni.meters.morale = 50.0
	host.session.body(peer).meters.energy = 90.0
	_site(papo).send_ask(&"enterrar")
	assert_true(await shells.wait(func() -> bool: return _site(host).wait_left_s() > 0.0 and _site(papo).wait_left_s() > 0.0, SYNC_S), "both see the stones begun")
	assert_true(_site(host).is_open())
	WeatherManager.sky.advance(46.0)
	assert_true(await shells.wait(func() -> bool: return not _site(host).is_open() and not _site(papo).is_open(), SYNC_S), "done on both")
	assert_eq(_frame_shown(host), 1, "the grave")
	assert_eq(_frame_shown(papo), 1, "on both")
	var letters: int = 0
	for each: int in host.session.peer_ids():
		letters += host.session.body(each).inventory.count_id(&"cartas_de_la_yuma")
	assert_eq(letters, 1, "one packet")
	assert_gt(yuni.meters.morale, 55.0, "and peace for whoever stood there")
	assert_true(host.session.run_record.has_flag(&"found_page:reloj_del_tio"), "the watch is out for this run")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the reef")
	if not joined.call():
		return
	assert_true(await shells.wait(func() -> bool: return not _site(tito).is_open(), SYNC_S), "Tito finds it done")
	assert_eq(_frame_shown(tito), 1, "a grave")
