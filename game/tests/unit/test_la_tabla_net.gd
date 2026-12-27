extends GutTest
## la-tabla over ENet on localhost (NetHarness), host and one client: each rider needs a rigged board
## of their own. With one board only its owner leaves and the teammate stays (the item line names who
## stays before the launch); with two, both leave on their own boards, on both peers.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var started: Dictionary = {}


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(100.0)
	started.clear()


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.sky.weather.start_weather(&"calm")


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_tabla_net"
	copy.route_ids = [&"raft", &"tabla"] as Array[StringName]
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = copy
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		started[session] = peers.duplicate()
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


func _slot_of(body: PlayerBody, item_id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _other(host: CoopSession) -> int:
	for id: int in host.peer_ids():
		if id != 1:
			return id
	return 0


# Host and client on the beach side by side, in the trade wind; returns [host, client].
func _beach() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	var pair: Array[CoopSession] = [host, client]
	if client == null:
		return pair
	await net.settle()
	net.silence_input()
	var spot: Vector2 = host.body(1).global_position
	host.body(_other(host)).global_position = spot + Vector2(8.0, 0.0)
	WeatherManager.sky.weather.start_weather(&"brisa")
	return pair


func test_one_board_one_rider_and_the_teammate_stays() -> void:
	var pair := await _beach()
	var host := pair[0]
	var client := pair[1]
	assert_not_null(client)
	if client == null:
		return
	var other: int = _other(host)
	var rider := host.body(1)
	rider.inventory.add(&"tabla_vela", 1)
	var routes := host.get_node("Routes") as IslandRoutes
	routes.discover_check()
	assert_true(routes.is_discovered(&"tabla"))
	var names := RouteStay.names(GameState.content.get_entry(&"routes", &"tabla") as RouteData, rider, host, "es")
	assert_eq(names, PackedStringArray([host.player_name(other)]), "the launch warning names the teammate with no board")
	assert_eq(InteractPrompt.stay_line(names, HudText.load_default(), "es"), HudText.load_default().line(&"companion_stays", "es") % host.player_name(other))
	host.use_for(1, _slot_of(rider, &"tabla_vela"), 0, 0)  # the first press only warns who stays (uno-se-apura)
	assert_true(rider.inventory.count_id(&"tabla_vela") == 1, "and the board is still in hand")
	assert_true(host.use_for(1, _slot_of(rider, &"tabla_vela"), 0, 0), "off on the one board")
	assert_eq(started.get(host), [1] as Array[int], "only its owner rides")
	assert_true(await wait_until(func() -> bool: return started.get(client) == ([1] as Array[int]), TIMEOUT_S), "the client sees the same departure")
	var on_client_routes := client.get_node("Routes") as IslandRoutes
	assert_true(on_client_routes.has_left(1))
	assert_false(on_client_routes.has_left(other), "the teammate with no board is still ashore")
	var on_client := await _crossing_on(client)
	assert_not_null(on_client)
	if on_client != null:
		assert_eq(on_client.boards.size(), 1, "one board at sea")


func test_two_boards_two_riders_on_both_peers() -> void:
	var pair := await _beach()
	var host := pair[0]
	var client := pair[1]
	assert_not_null(client)
	if client == null:
		return
	var other: int = _other(host)
	host.body(1).inventory.add(&"tabla_vela", 1)
	host.body(other).inventory.add(&"tabla_vela", 1)
	(host.get_node("Routes") as IslandRoutes).discover_check()
	assert_eq(RouteStay.names(GameState.content.get_entry(&"routes", &"tabla") as RouteData, host.body(1), host, "es"), PackedStringArray(), "nobody stays")
	assert_true(host.use_for(1, _slot_of(host.body(1), &"tabla_vela"), 0, 0))
	assert_eq((started.get(host, []) as Array).size(), 2, "both ride")
	assert_eq(host.body(other).inventory.count_id(&"tabla_vela"), 0, "each rider's own board is spent")
	var on_host := await _crossing_on(host)
	var on_client := await _crossing_on(client)
	assert_not_null(on_host)
	assert_not_null(on_client)
	if on_host == null or on_client == null:
		return
	assert_eq(on_host.boards.size(), 2)
	assert_true(await wait_until(func() -> bool: return on_client.boards.size() == 2, TIMEOUT_S), "two boards on the client too")
