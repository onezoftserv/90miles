extends GutTest
## la-que-no-salio over the network (island-generation "Something left far inland"; ui-shell "A red rag
## inland"): real shells for a host and clients over ENet on localhost (ShellHarness), landed on a rocky key
## as the third island. The capsule stands in the same cell on both with nothing sent. Papo chooses the
## letters from his own screen with Yuni beside him: both gain the Ánimo, both see it open, both rags go,
## and Tito, joining after, finds it so. The 1-player cases are in test_la_que_no_salio_solo.gd.

const SOLO: GDScript = preload("res://tests/unit/test_la_que_no_salio_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const PIECE: StringName = &"la_capsula"
const SITE: NodePath = ^"SetPiece_la_capsula"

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


static func _on(shell: GameShell, index: int) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_index() == index \
		and is_instance_valid(shell.island) and shell.island.journey_index == index


func test_one_chooses_and_everybody_sees_it() -> void:
	Journey.use(SOLO.key_journey())
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	for index: int in [2, 3]:
		host.island.with_creatures = false
		host.travel.travel(host.travel.next_id())
		var landed := func() -> bool: return _on(host, index) and _on(papo, index) and papo.session.body(shells.peer_id(papo)) != null
		assert_true(await shells.wait(landed, LAND_S), "both on island %d" % index)
		if not landed.call():
			return
	shells.silence_input()
	var peer: int = shells.peer_id(papo)
	assert_not_null(_site(host), "it stands")
	assert_not_null(_site(papo), "on his screen too")
	if _site(host) == null or _site(papo) == null:
		return
	assert_eq(_site(papo).cell, _site(host).cell, "in the same cell")
	var front: Vector2 = _site(host).global_position + Vector2(0.0, IslandLayout.TILE)
	for shell: GameShell in [host, papo]:
		shell.session.body(peer).global_position = front
	host.session.body(CoopSession.HOST_ID).global_position = front
	for id: int in [CoopSession.HOST_ID, peer]:
		host.session.body(id).meters.set_value(DataEnums.Meter.MORALE, 40.0)
	_site(papo).send_ask(&"cartas")
	assert_true(await shells.wait(func() -> bool: return not _site(host).is_open() and not _site(papo).is_open(), SYNC_S), "open on both")
	for id: int in [CoopSession.HOST_ID, peer]:
		assert_gt(host.session.body(id).meters.value(DataEnums.Meter.MORALE), 50.0, "both heard the letters")
	for shell: GameShell in [host, papo]:
		assert_eq((_site(shell).look as SetPieceProp).frame, 3)
		assert_null(shell.hud.rag.site(), "no rag")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on(tito, 3) and tito.session.body(shells.peer_id(tito)) != null and _site(tito) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the key")
	if not joined.call():
		return
	assert_true(await shells.wait(func() -> bool: return not _site(tito).is_open(), SYNC_S), "and finds it taken")
	assert_eq((_site(tito).look as SetPieceProp).frame, 3)
