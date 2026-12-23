extends GutTest
## la-caleta over ENet on localhost: the run's own coast cay rolls the cove the same way on every peer
## with nothing sent (NetHarness), so La Esperanza II lies at the same cell and is Ramón's on both. A
## client who pays three nails at night boards her; the host's player, standing off, stays. She takes
## one boatload: gone from the client's bay and the host's, she starts nothing for the one left behind,
## and a client who joins after the sailing finds no boat. With real shells (ShellHarness), Ramón
## stands by the boat on both peers, his talk at the boat is picked on the host, he leaves both coves
## when the boat sails, and a late joiner is never told he stands.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const ROUTE: StringName = &"esperanza_ii"
const RAMON: StringName = &"ramon"
const TIMEOUT_S: float = 5.0
## Seconds since dawn: 20:15, the first hour of the night (no patrol sees a launch out of its light).
const AFTER_DUSK_S: float = 427.0
## Run seeds searched for one whose coast cay rolls the cove.
const SEARCH: int = 40

var net: NetHarness
var shells: ShellHarness = null
var islands: Array[SandbarIsland] = []
var layout: IslandLayoutData = null


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(AFTER_DUSK_S)
	layout = _rolling_copy()


func after_each() -> void:
	if shells != null:
		shells.teardown()
		shells = null
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.sky.start_at(0.0)


# A coast cay standing in for a run's own, with an island hash whose roll gives the cove.
func _rolling_copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"coast_cay") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_coast_caleta"
	for i: int in 100:
		copy.set_meta(IslandSource.ART_KEY_META, StringName(("la-caleta net %d" % i).sha256_text()))
		if IslandRoutes.offered_ids(copy).has(ROUTE):
			return copy
	return copy


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	return pair


func test_every_peer_rolls_the_cove_the_same_way() -> void:
	assert_true(IslandRoutes.offered_ids(layout).has(ROUTE), "the stand-in hash rolls the cove")
	var pair := await _pair()
	var on_host := pair[0].get_node_or_null(RouteSighting.node_name(ROUTE)) as RouteSighting
	var on_client := pair[1].get_node_or_null(RouteSighting.node_name(ROUTE)) as RouteSighting
	assert_not_null(on_host, "the boat on the host")
	assert_not_null(on_client, "the boat on the client, with nothing sent for it")
	if on_host != null and on_client != null:
		assert_eq(on_client.position, on_host.position, "at the same cell")
		var built := IslandLayout.build(layout)
		assert_lte(on_host.position.distance_to(IslandLayout.cell_center(built.route_starts[ROUTE])), 2.0 * PlayerBody.TILE_SIZE, "by the mooring")
	for session: CoopSession in pair:
		var routes := session.get_node("Routes") as IslandRoutes
		assert_eq(routes.carriers.get(ROUTE, &""), RAMON, "Ramón's boat on every peer")


func test_a_client_pays_and_rides_and_the_boat_takes_one_boatload() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var host_routes := host.get_node("Routes") as IslandRoutes
	var client_routes := client.get_node("Routes") as IslandRoutes
	var boat := host.get_node(RouteSighting.node_name(ROUTE)) as RouteSighting
	var client_boat := client.get_node(RouteSighting.node_name(ROUTE)) as RouteSighting
	var payer: PlayerBody = host.body(client_id)
	var stays: PlayerBody = host.body(1)
	payer.global_position = boat.global_position
	stays.global_position = boat.global_position + Vector2(12.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_eq(payer.inventory.add(&"nails", 3), 3)
	assert_eq(stays.inventory.add(&"nails", 3), 3)
	client.start_route(ROUTE)  # the first press only warns who stays (uno-se-apura)
	client.start_route(ROUTE)
	assert_true(await wait_until(func() -> bool: return host_routes.has_left(client_id), TIMEOUT_S), "the client boards")
	assert_false(host_routes.has_left(1), "the host's player stood off and stays")
	assert_eq(payer.inventory.count_id(&"nails"), 0, "the payer's three nails")
	assert_eq(stays.inventory.count_id(&"nails"), 3, "nobody else pays")
	assert_true(host.run_record.has_flag(&"rode_with_ramon"))
	assert_true(boat.gone, "gone from the host's bay")
	assert_true(await wait_until(func() -> bool: return client_boat.gone, TIMEOUT_S), "and from the client's")
	assert_true(client_routes.has_left(client_id))
	# The one left behind cannot follow: the boat is not there and nothing starts.
	stays.global_position = boat.global_position
	assert_false(host_routes.start_for(1, ROUTE), "one boatload")
	assert_false(host_routes.has_left(1))
	assert_eq(stays.inventory.count_id(&"nails"), 3, "and keeps the nails")
	# A client who joins after the sailing finds no boat in the bay.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	var late_boat := late.get_node_or_null(RouteSighting.node_name(ROUTE)) as RouteSighting
	assert_not_null(late_boat, "the same island")
	if late_boat != null:
		assert_true(await wait_until(func() -> bool: return late_boat.gone, TIMEOUT_S), "the joiner is told she sailed")
		assert_false(late_boat.shown())


func test_ramon_stands_by_his_boat_on_every_peer_and_sails_with_it() -> void:
	var run_seed: int = 0
	for candidate: int in range(1, SEARCH + 1):
		if IslandRoutes.offered_ids(IslandSource.resolve(&"coast_cay", 2, candidate)["layout"]).has(ROUTE):
			run_seed = candidate
			break
	assert_gt(run_seed, 0, "one of the first %d runs rolls the cove" % SEARCH)
	if run_seed == 0:
		return
	NetManager.start_solo()
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return run_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	WeatherManager.sky.weather.rolls_enabled = false
	host.travel.travel(&"coast_cay")
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 2) and _ramon(papo.session) != null), "both on the coast cay, Ramón standing")
	shells.silence_input()
	var on_host := _ramon(host.session)
	var on_papo := _ramon(papo.session)
	assert_not_null(on_host)
	if on_host == null or on_papo == null:
		return
	assert_eq(on_papo.position, on_host.position, "at the same cell")
	var host_boat := host.session.get_node(RouteSighting.node_name(ROUTE)) as RouteSighting
	assert_lte(on_host.global_position.distance_to(host_boat.global_position), 3.0 * PlayerBody.TILE_SIZE, "by his boat")
	# Papo talks to him at the boat: the lines are picked on the host and heard by Papo alone.
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var papo_keeper := NpcKeeper.of(papo.session)
	papo_on_host.global_position = on_host.global_position + Vector2(8.0, 0.0)
	on_host.interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return not papo_keeper.last_heard.is_empty()), "Papo hears him")
	assert_eq(papo_keeper.last_heard[0] if not papo_keeper.last_heard.is_empty() else &"", &"ramon_esperanza_ii_greet_1", "his talk at the boat")
	assert_true(NpcKeeper.of(host.session).last_heard.is_empty(), "the host's player heard nothing")
	papo_keeper.panel.close()
	# At night, out of any light, Papo pays and boards; Ramón leaves both coves with the boat.
	WeatherManager.sky.clock.set_time(AFTER_DUSK_S, 1)
	WeatherManager.sky.advance(0.001)
	_clear_patrols(host.session)
	host.session.body(1).global_position = host_boat.global_position + Vector2(12.0 * PlayerBody.TILE_SIZE, 0.0)
	papo_on_host.global_position = host_boat.global_position
	assert_eq(papo_on_host.inventory.add(&"nails", 3), 3)
	papo.session.start_route(ROUTE)  # the first press only warns who stays (uno-se-apura)
	papo.session.start_route(ROUTE)
	var host_routes := host.session.get_node("Routes") as IslandRoutes
	assert_true(await shells.wait(func() -> bool: return host_routes.has_left(papo_id)), "Papo boards La Esperanza II")
	assert_true(await shells.wait(func() -> bool: return _ramon(host.session) == null and _ramon(papo.session) == null), "Ramón sailed with her, on both peers")
	# A player who joins now is never told he stands in the cove, and sees no boat.
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return tito.flow == GameShell.Flow.RUN and tito.session != null and tito.session.body(shells.peer_id(tito)) != null and _on_island(tito, 2)
	assert_true(await shells.wait(joined), "Tito is in the run on the coast cay")
	var tito_boat := tito.session.get_node_or_null(RouteSighting.node_name(ROUTE)) as RouteSighting
	if tito_boat != null:
		assert_true(await shells.wait(func() -> bool: return tito_boat.gone), "the boat sailed")
	await wait_process_frames(10)
	assert_null(_ramon(tito.session), "no Ramón in Tito's cove")


func _on_island(shell: GameShell, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == index


func _ramon(session: CoopSession) -> NpcBody:
	var keeper := NpcKeeper.of(session) if session != null else null
	return keeper.body_of(RAMON) if keeper != null else null


# The patrol boats far off with their lights out, so no searchlight sees the launch.
func _clear_patrols(session: CoopSession) -> void:
	var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if spawner == null:
		return
	for patrol: Creature in spawner.creatures(&"patrol_boat"):
		patrol.position = Vector2(-4096.0, -4096.0)
		patrol.light_on = false
