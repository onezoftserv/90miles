extends GutTest
## el-cofre-del-capitan over the network (island-generation "The captain's chest"; coop-networking "Set
## pieces on every peer"): real shells for a host and clients over ENet on localhost (ShellHarness), landed
## on the shipwreck reef. The chest stands shut in the same cell on both. Papo asks for one
## drawer from his own screen and Yuni for another after him: the host takes the first it hears, only Papo
## gets a thing, and both screens show that drawer out. Tito, joining after, finds it so. The 1-player cases are in
## test_el_cofre_del_capitan_solo.gd.

const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"wreck_freighter"
const PIECE: StringName = &"cofre_del_capitan"
const SITE: NodePath = ^"SetPiece_cofre_del_capitan"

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


static func _aboard_bags(host: GameShell, id: StringName) -> int:
	var units: int = 0
	for peer: int in host.session.peer_ids():
		units += host.session.body(peer).inventory.count_id(id)
	return units


func test_two_hands_two_drawers_and_one_chest() -> void:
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
	var peer: int = shells.peer_id(papo)
	assert_eq(_site(papo).cell, _site(host).cell, "the same cabin on both")
	assert_eq(_frame_shown(papo), 0, "shut on his screen")
	var front: Vector2 = _site(host).global_position + Vector2(0.0, IslandLayout.TILE)
	for shell: GameShell in [host, papo]:
		shell.session.body(peer).global_position = front
	host.session.body(CoopSession.HOST_ID).global_position = front
	_site(papo).send_ask(&"cargador")
	assert_true(await shells.wait(func() -> bool: return not _site(host).is_open(), SYNC_S), "the host hears Papo")
	assert_false(_site(host).decide(CoopSession.HOST_ID, &"prismaticos"), "Yuni comes second")
	assert_eq(host.session.body(peer).inventory.count_id(&"cargador_solar"), 1, "the charger is Papo's")
	assert_eq(_aboard_bags(host, &"binoculars") + _aboard_bags(host, &"net"), 0, "and nobody has a second thing")
	assert_true(await shells.wait(func() -> bool: return not _site(papo).is_open(), SYNC_S), "closed on his screen")
	assert_eq(_frame_shown(papo), 3, "the third drawer out")
	assert_eq(_frame_shown(host), 3, "on both")
	assert_true(await shells.wait(func() -> bool: return papo.session.body(peer).inventory.count_id(&"cargador_solar") == 1, SYNC_S), "his own bag has it")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the reef")
	if not joined.call():
		return
	assert_true(await shells.wait(func() -> bool: return not _site(tito).is_open(), SYNC_S), "Tito finds it taken")
	assert_eq(_frame_shown(tito), 3, "with that drawer out")
