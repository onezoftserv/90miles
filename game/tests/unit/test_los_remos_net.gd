extends GutTest
## los-remos over the network (escape-routes "Mending the rowboat", "The rowboat's crossing"): real
## shells for a host and a client over ENet on localhost (ShellHarness), on a journey whose second
## stop is the lighthouse key. The rowboat floats on the same water cell beside the dock for both; the
## client's player bails it and shapes both oars through the host, and every peer follows the work and
## reads the 12 s oar hold; the client rows away with everyone beside it on a boat of integrity 120,
## and the rowboat is gone on every screen; a client who drops and comes back finds it bailed with both
## oars in. The 1-player cases are in test_los_remos_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"lighthouse_caridad"
const ROUTE: StringName = &"bote_remos"
const DOCK: StringName = &"lighthouse_dock"

var shells: ShellHarness


# Run seed 3 draws the dark lighthouse on island 2; the rowboat is the same on both, so the standard
# is pinned only to keep the island these cases land on fixed.
func before_all() -> void:
	ChainVariants.pin(CHAIN, &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(preload("res://tests/unit/test_el_faro_solo.gd")._faro_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_lighthouse(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) \
		and _boat(shell) != null


func _boat(shell: GameShell) -> RouteSighting:
	return shell.session.get_node_or_null(RouteSighting.node_name(ROUTE)) as RouteSighting


func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node("Routes") as IslandRoutes


# Yuni hosting and Papo, both on the lighthouse key. [] on a timeout.
func _pair_on_the_lighthouse() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_lighthouse(host) and _on_the_lighthouse(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the lighthouse key")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func test_both_peers_see_the_rowboat_at_the_dock() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var dock: Vector2i = host.island.built.poi_cells[DOCK]
	assert_eq(papo.island.built.route_starts[ROUTE], dock, "Papo's island starts it at the same dock")
	assert_eq(_boat(papo).position, _boat(host).position, "on the same water cell")
	var cell := CreatureNav.cell_of(_boat(host).position)
	assert_lte(maxi(absi(cell.x - dock.x), absi(cell.y - dock.y)), 2, "beside the dock")
	assert_eq(_boat(papo).stage(), RouteSighting.Stage.FREE, "full of rainwater on both")


func test_a_client_mends_the_rowboat_and_rows_it_with_everyone() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var started: Array = []
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var boat := _boat(host)
	papo_body.global_position = boat.global_position
	host.session.body(1).global_position = boat.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	_routes(host).discover_check()
	# Papo holds interact at the rowboat: the host bails it with Papo's hands, then takes his wood.
	boat.use(papo_body)
	assert_eq(boat.stage(), RouteSighting.Stage.FEED, "bailed")
	assert_true(await shells.wait(func() -> bool: return _boat(papo).freed, SYNC_S), "Papo sees it bailed")
	assert_eq(_boat(papo).prompt_id, &"oar_bote_remos", "his prompt asks for an oar")
	assert_eq(_boat(papo).hold_time_s, 12.0, "and his hold is the oar's 12 s")
	papo_body.inventory.add(&"hardwood", 2)
	boat.use(papo_body)
	assert_true(await shells.wait(func() -> bool: return _boat(papo).fed == 1, SYNC_S), "Papo hears the first oar")
	boat.use(papo_body)
	assert_eq(papo_body.inventory.count_id(&"hardwood"), 0, "both pieces go in")
	assert_true(await shells.wait(func() -> bool: return _boat(papo).stage() == RouteSighting.Stage.RIDE, SYNC_S), "ready on Papo's screen")
	papo.session.start_route(ROUTE)
	assert_true(await shells.wait(func() -> bool: return started.size() == 1, SYNC_S), "Papo's press launches it")
	if started.is_empty():
		return
	assert_eq(started[0][0], ROUTE)
	assert_eq((started[0][1] as Array).size(), 2, "everyone beside it")
	assert_true(await shells.wait(func() -> bool: return _boat(papo).stage() == RouteSighting.Stage.GONE, SYNC_S), "gone on every screen")
	assert_true(await shells.wait(func() -> bool: return host.crossings.size() == 1, SYNC_S), "the host rows")
	if host.crossings.is_empty():
		return
	var crossing := host.crossings[0] as Crossing
	assert_eq(crossing.route.id, ROUTE)
	assert_eq(crossing.integrity.value, 120.0, "a boat of integrity 120")


func test_a_client_back_from_a_drop_finds_the_rowboat_mended() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var yuni := host.session.body(1)
	var boat := _boat(host)
	yuni.global_position = boat.global_position
	boat.use(yuni)
	yuni.inventory.add(&"hardwood", 2)
	for i: int in 2:
		boat.use(yuni)
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE, "Yuni bails it and shapes both oars")
	assert_true(await shells.wait(func() -> bool: return _boat(papo).fed == 2, SYNC_S), "Papo hears them")
	var old_id: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		return shells.peer_id(papo) != old_id and _on_the_lighthouse(papo) and _boat(papo).freed and _boat(papo).fed == 2
	assert_true(await shells.wait(back, LAND_S), "back on the key, Papo finds it bailed with both oars in")
	if not back.call():
		return
	assert_eq(_boat(papo).stage(), RouteSighting.Stage.RIDE, "ready to row")
	assert_eq(_boat(papo).prompt_id, &"route_bote_remos")
	assert_eq(_boat(papo).position, boat.position, "on the same water")
