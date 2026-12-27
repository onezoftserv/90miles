extends GutTest
## las-nasas with a host and a client over ENet on localhost (NetHarness), on a journey of four
## islands (restored after each test): on the first reef the client's player mends Ramón's trap on the
## host and hears the traps' ask; the four traps the host lays lie at the same spots on the client,
## and the morays beside two of them reach it too; the client's player hauls them and pays, and La
## Esperanza II, carried by Ramón, floats at the same cell on both peers (the host's grant, never a
## client's word); a player who joins later finds her there; the client boards her, and Ramón sails
## with his boat on both peers. (The harness turns the island's creatures off, so the host's island is
## given a creature spawner that is never started.)

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const RAMON: StringName = &"ramon"
const TRAP: StringName = &"nasa_de_ramon"
const NASAS: StringName = &"ramon_las_nasas"
const BOAT: StringName = &"esperanza_nasas"
const TIMEOUT_S: float = 6.0
const OFFER: Array[StringName] = [&"ramon_las_nasas_offer_1", &"ramon_las_nasas_offer_2"]
const DONE: Array[StringName] = [&"ramon_las_nasas_done_1", &"ramon_las_nasas_done_2", &"ramon_las_nasas_done_3"]

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	Journey.use(null)
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _on_island(session: CoopSession, index: int) -> bool:
	var travel := _travel(session)
	return travel.island != null and travel.history.current_index() == index


func _traps(session: CoopSession) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == TRAP:
			found.append(item.position)
	found.sort()
	return found


func _morays(session: CoopSession) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for node: Node in session.get_node(^"Entities").get_children():
		var creature := node as Creature
		if creature != null and not creature.is_queued_for_deletion() and creature.data != null and creature.data.id == &"morena":
			found.append(creature.position)
	found.sort()
	return found


func _boat(session: CoopSession) -> RouteSighting:
	return session.get_node_or_null(RouteSighting.node_name(BOAT)) as RouteSighting


# The host's player and the client's on island 3 of the journey, Ramón standing on both peers.
func _on_the_first_reef() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	for index: int in [2, 3]:
		_travel(host).travel(&"coast_cay" if index == 2 else &"reef_traps")
		assert_true(await wait_until(func() -> bool: return _on_island(client, index), TIMEOUT_S), "both on island %d" % index)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(RAMON) != null, TIMEOUT_S), "the client sees Ramón by his traps")
	var spawner := CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	host.add_child(spawner)
	spawner.setup(host, _travel(host).island.layout)
	var pair: Array[CoopSession] = [host, client]
	return pair


func test_a_client_pulls_the_traps_and_rides_la_esperanza_with_every_peer_knowing() -> void:
	var pair := await _on_the_first_reef()
	var host := pair[0]
	var client := pair[1]
	var standing := NpcKeeper.of(host).body_of(RAMON)
	assert_not_null(standing)
	if standing == null:
		return
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	var client_keeper := NpcKeeper.of(client)
	# The client's player meets him, then mends the trap on the host: the traps' ask follows.
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return not client_keeper.last_heard.is_empty(), TIMEOUT_S), "the client's player hears him")
	assert_eq(_traps(host), [] as Array[Vector2], "nothing laid before the traps are asked")
	client_keeper.last_heard = []
	on_host.inventory.add(&"driftwood", 2)
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard.size() >= 2, TIMEOUT_S), "the trap's thanks reach the client")
	assert_eq(client_keeper.last_heard.slice(-2), OFFER, "and the traps' ask after them")
	assert_true(NpcKeeper.of(host).last_heard.is_empty(), "not to the host's player")
	# lo-que-me-pidieron: kept in the libreta of whoever was asked.
	assert_eq(client_keeper.errand_lines().size(), 1, "the client's libreta keeps the ask")
	assert_true(NpcKeeper.of(host).errand_lines().is_empty(), "the host's player was asked nothing")
	# The host's four traps and two morays lie at the same spots on the client.
	var traps := _traps(host)
	assert_eq(traps.size(), 4, "four traps on the host")
	assert_true(await wait_until(func() -> bool: return _traps(client) == traps, TIMEOUT_S), "at the same spots on the client")
	var morays := _morays(host)
	assert_eq(morays.size(), 2, "two morays on the host")
	assert_true(await wait_until(func() -> bool: return _morays(client) == morays, TIMEOUT_S), "and on the client")
	# The client's player hauls them (the host keeps every inventory) and pays.
	for node: Node in host.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == TRAP:
			on_host.global_position = item.global_position
			item.interactable.use(on_host)
	assert_eq(on_host.inventory.count_id(TRAP), 4)
	assert_true(await wait_until(func() -> bool: return _traps(client).is_empty(), TIMEOUT_S), "gone from the client's reef")
	client_keeper.last_heard = []
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard == DONE, TIMEOUT_S), "the client's player hears the thanks")
	assert_eq(on_host.inventory.count_id(TRAP), 0, "the host took the traps")
	assert_true(await wait_until(func() -> bool: return client_keeper.talk_of(RAMON) != null and client_keeper.talk_of(RAMON).is_done(NASAS), TIMEOUT_S), "the client knows the favour is done")
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(&"ramon_las_nasas_done"), TIMEOUT_S))
	# La Esperanza II floats at the same cell on both peers, carried by Ramón.
	var host_boat := _boat(host)
	assert_not_null(host_boat, "the host's boat")
	assert_true(await wait_until(func() -> bool: return _boat(client) != null, TIMEOUT_S), "the client's boat")
	if host_boat == null or _boat(client) == null:
		return
	assert_eq(_boat(client).position, host_boat.position, "at the same cell")
	var client_routes := client.get_node("Routes") as IslandRoutes
	assert_eq(client_routes.carriers.get(BOAT, &""), RAMON, "carried by Ramón on the client")
	assert_true(client_routes.is_discovered(BOAT))
	# A word that is not the host's grants nothing.
	client_routes.receive_grant("esperanza_ii", "ramon", Vector2i(2, 2))
	assert_false(client_routes.offered.any(func(route: RouteData) -> bool: return route.id == &"esperanza_ii"), "only the host's word counts")
	assert_false(client_routes.grant(&"esperanza_ii", RAMON, Vector2i(2, 2)), "a client never grants")
	# A player who joins later finds her there.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return _boat(late) != null, TIMEOUT_S), "the joiner's boat")
	if _boat(late) != null:
		assert_eq(_boat(late).position, host_boat.position, "at the same cell")
		assert_eq((late.get_node("Routes") as IslandRoutes).carriers.get(BOAT, &""), RAMON)
	net.silence_input()
	# The client boards her; the host's player stands off and stays. Ramón sails with his boat.
	var host_routes := host.get_node("Routes") as IslandRoutes
	on_host.global_position = host_boat.global_position
	host.body(1).global_position = host_boat.global_position + Vector2(12.0 * PlayerBody.TILE_SIZE, 0.0)
	host.body(net.peer_id(late)).global_position = host_boat.global_position + Vector2(12.0 * PlayerBody.TILE_SIZE, 0.0)
	client.start_route(BOAT)  # the first press only warns who stays (uno-se-apura)
	client.start_route(BOAT)
	assert_true(await wait_until(func() -> bool: return host_routes.has_left(client_id), TIMEOUT_S), "the client boards")
	assert_false(host_routes.has_left(1), "the host's player stays")
	assert_true(host.run_record.has_flag(&"rode_with_ramon"))
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(host).body_of(RAMON) == null and client_keeper.body_of(RAMON) == null, TIMEOUT_S), "Ramón sailed with her, on both peers")
	assert_true(await wait_until(func() -> bool: return _boat(client) != null and _boat(client).gone, TIMEOUT_S), "gone from the client's shore")
