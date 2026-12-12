extends GutTest
## la-esperanza over ENet on localhost (NetHarness): the run's own sandbar rolls Ramón's boat the same
## way on every peer, with nothing sent (the roll reads the island hash both hold), so the boat stands
## at the same path and cell and is Ramón's on both. When a client hails it and it goes past, only that
## client hears it, by his name (rutas-claras' refusal, sent to the hailer alone); the host hears nothing.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const BOAT: StringName = &"fishing_boat"
const TIMEOUT_S: float = 5.0
## Seconds since dawn: 20:15, the boat's first hour.
const AFTER_DUSK_S: float = 427.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var layout: IslandLayoutData = null


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(AFTER_DUSK_S)
	layout = _rolling_copy()


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.sky.start_at(0.0)


# A sandbar standing in for a run's own, with an island hash whose roll gives Ramón's boat.
func _rolling_copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_esperanza"
	for i: int in 100:
		copy.set_meta(IslandSource.ART_KEY_META, StringName(("la-esperanza net %d" % i).sha256_text()))
		if IslandRoutes.offered_ids(copy).has(BOAT):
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


func test_every_peer_rolls_ramons_boat_the_same_way() -> void:
	assert_true(IslandRoutes.offered_ids(layout).has(BOAT), "the stand-in hash rolls the boat")
	var pair := await _pair()
	var on_host := pair[0].get_node_or_null(RouteSighting.node_name(BOAT)) as RouteSighting
	var on_client := pair[1].get_node_or_null(RouteSighting.node_name(BOAT)) as RouteSighting
	assert_not_null(on_host, "the boat on the host")
	assert_not_null(on_client, "the boat on the client, with nothing sent for it")
	if on_host != null and on_client != null:
		assert_eq(on_client.position, on_host.position, "at the same cell")
	for session: CoopSession in pair:
		var routes := session.get_node("Routes") as IslandRoutes
		assert_eq(routes.carriers.get(BOAT, &""), &"ramon", "Ramón's boat on every peer")


func test_only_the_client_who_hailed_hears_ramon_go_past() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var host_routes := host.get_node("Routes") as IslandRoutes
	var client_routes := client.get_node("Routes") as IslandRoutes
	var boat := host.get_node(RouteSighting.node_name(BOAT)) as Node2D
	host.body(client_id).global_position = boat.global_position
	host_routes.discover_check()
	assert_true(host_routes.is_discovered(BOAT), "seen in its hour")
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = boat.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	host.add_child(fire)
	fire.call(&"light")
	# The host's copy of the route never stops (the roll itself is fishing-boat's).
	for i: int in host_routes.offered.size():
		if host_routes.offered[i].id == BOAT:
			var never := host_routes.offered[i].duplicate() as RouteData
			never.success_chance = 0.0
			host_routes.offered[i] = never
	var passed: Array = []
	host_routes.carrier_passed.connect(func(id: StringName, peer: int) -> void: passed.append([id, peer]))
	var heard: Array = []
	client.route_refused.connect(func(id: StringName, key: StringName, ref: StringName, _amount: int) -> void: heard.append([id, key, ref]))
	var host_heard: Array = []
	host.route_refused.connect(func(id: StringName, key: StringName, ref: StringName, _amount: int) -> void: host_heard.append([id, key, ref]))
	client.start_route(BOAT)
	assert_true(await wait_until(func() -> bool: return not heard.is_empty(), TIMEOUT_S), "the client hears it")
	assert_eq(passed, [[BOAT, client_id]], "the host's answer: it went past the client")
	assert_eq(heard, [[BOAT, RouteRefusal.PASSED, &"ramon"]], "by his name")
	assert_eq(RouteRefusal.line(RouteRefusal.PASSED, &"ramon", 0, HudText.load_default(), "es"), "Ramón siguió de largo. ¿No te vio, o no quiso?")
	assert_eq(host_heard, [], "the host's own HUD hears nothing")
	assert_false(host_routes.has_left(client_id), "nobody left")
