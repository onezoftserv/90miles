extends GutTest
## el-manglar over the network (island-generation "Mangrove ground"; escape-routes "The skiff"):
## real shells for a host and a client over ENet on localhost (ShellHarness), on a journey whose
## second stop is the mangrove key. Both peers build the same roots, so a client predicts its own
## walk there at the speed the host runs and the canopy hides on both; the host hides the client's
## player in the roots; the skiff lies on the same channel cell for both, the client's player bails
## and mends it through the host and every peer follows the work; the client sails it with everyone
## beside it; a client who drops and comes back finds the care where it was. The 1-player cases are
## in test_el_manglar_solo.gd.

const T := DataEnums.Terrain
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"mangrove_maze"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(preload("res://tests/unit/test_el_manglar_solo.gd")._manglar_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _in_the_roots(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) \
		and _skiff(shell) != null


func _skiff(shell: GameShell) -> RouteSighting:
	return shell.session.get_node_or_null(RouteSighting.node_name(&"esquife")) as RouteSighting


func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node("Routes") as IslandRoutes


# Yuni hosting and Papo, both on the mangrove key. [] on a timeout.
func _pair_in_the_roots() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _in_the_roots(host) and _in_the_roots(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the mangrove key")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func test_both_peers_build_the_same_roots() -> void:
	var pair := await _pair_in_the_roots()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var built: IslandLayout = host.island.built
	assert_eq(papo.island.built.size, built.size)
	var differ: int = 0
	var roots: int = 0
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var kind: int = host.session.terrain.terrain_at(cell)
			if papo.session.terrain.terrain_at(cell) != kind or papo.session.terrain.is_shaded(cell) != host.session.terrain.is_shaded(cell):
				differ += 1
			if kind == T.MANGROVE:
				roots += 1
				if MovementModel.ground_factor(papo.session.terrain.terrain_at(cell)) != MovementModel.MANGROVE_SPEED_FACTOR:
					differ += 1
	assert_gt(roots, 0)
	assert_eq(differ, 0, "the same ground and shade on every cell, so Papo predicts the roots' speed the host runs")
	assert_eq(_skiff(papo).position, _skiff(host).position, "the skiff on the same channel cell")


func test_the_host_hides_the_clients_player_in_the_roots() -> void:
	var pair := await _pair_in_the_roots()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var built: IslandLayout = host.island.built
	var roots := Vector2i(-1, -1)
	for y: int in range(1, built.size.y - 1):
		for x: int in range(1, built.size.x - 1):
			# The live ground: the high tide floods the mangrove's rim to shallows (los-mangles).
			if roots.x < 0 and host.session.terrain.terrain_at(Vector2i(x, y)) == T.MANGROVE and host.session.terrain.terrain_at(Vector2i(x + 1, y)) == T.MANGROVE:
				roots = Vector2i(x, y)
	var papo_body := host.session.body(shells.peer_id(papo))
	papo_body.global_position = IslandLayout.cell_center(roots)
	var hidden := func() -> bool: return papo_body.stealth_state == MovementStep.Stealth.HIDDEN
	assert_true(await shells.wait(hidden, SYNC_S), "standing in the roots, the host counts Papo hidden")


func test_a_client_mends_the_skiff_and_sails_it_with_everyone() -> void:
	var pair := await _pair_in_the_roots()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var started: Array = []
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var skiff := _skiff(host)
	papo_body.global_position = skiff.global_position
	host.session.body(1).global_position = skiff.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	_routes(host).discover_check()
	# Papo holds interact at the skiff: the host bails it with Papo's hands, then takes his parts.
	skiff.use(papo_body)
	assert_eq(skiff.stage(), RouteSighting.Stage.FEED, "bailed")
	assert_true(await shells.wait(func() -> bool: return _skiff(papo).freed, SYNC_S), "Papo sees it bailed")
	papo_body.inventory.add(&"nails", 6)
	papo_body.inventory.add(&"resin", 2)
	papo_body.inventory.add(&"shovel_oar", 1)
	for i: int in 8:
		skiff.use(papo_body)
	assert_true(await shells.wait(func() -> bool: return _skiff(papo).fed == 8, SYNC_S), "Papo hears every unit given")
	assert_eq(_skiff(papo).prompt_id, &"oar_esquife", "his prompt asks for the oar")
	skiff.use(papo_body)
	assert_eq(papo_body.inventory.count_id(&"shovel_oar"), 0, "the oar goes in")
	assert_true(await shells.wait(func() -> bool: return _skiff(papo).stage() == RouteSighting.Stage.RIDE, SYNC_S), "ready on Papo's screen")
	papo.session.start_route(&"esquife")
	assert_true(await shells.wait(func() -> bool: return started.size() == 1, SYNC_S), "Papo's press launches it")
	if started.is_empty():
		return
	assert_eq(started[0][0], &"esquife")
	assert_eq((started[0][1] as Array).size(), 2, "everyone beside it")
	assert_true(await shells.wait(func() -> bool: return _skiff(papo).stage() == RouteSighting.Stage.GONE, SYNC_S), "gone on every screen")


func test_a_client_back_from_a_drop_finds_the_skiffs_care() -> void:
	var pair := await _pair_in_the_roots()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var yuni := host.session.body(1)
	var skiff := _skiff(host)
	yuni.global_position = skiff.global_position
	skiff.use(yuni)
	yuni.inventory.add(&"nails", 6)
	for i: int in 6:
		skiff.use(yuni)
	assert_eq(skiff.fed, 6, "Yuni bails it and nails six planks on")
	assert_true(await shells.wait(func() -> bool: return _skiff(papo).fed == 6, SYNC_S), "Papo hears them")
	var old_id: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		return shells.peer_id(papo) != old_id and _in_the_roots(papo) and _skiff(papo).freed and _skiff(papo).fed == 6
	assert_true(await shells.wait(back, LAND_S), "back on the key, Papo finds it bailed with its six planks")
	if not back.call():
		return
	assert_eq(_skiff(papo).prompt_id, &"caulk_esquife", "his prompt asks for the resin next")
	assert_eq(_skiff(papo).position, skiff.position, "on the same water")
