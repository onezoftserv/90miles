extends GutTest
## dolphins, fishing-boat over ENet on localhost (NetHarness): every peer places the pod and the boat
## at the same path and cell; a client's start request for the dolphins is the host's to check, and
## only riders in reach with the energy to swim go. No new message: the existing start request.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 5.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var started: Array = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(10.0)
	started.clear()


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_sightings"
	copy.route_ids = [&"raft", &"dolphins", &"fishing_boat"] as Array[StringName]
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = copy
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	(host.get_node("Routes") as IslandRoutes).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	return pair


func test_every_peer_places_the_same_sightings() -> void:
	var pair := await _pair()
	for id: StringName in [&"dolphins", &"fishing_boat"]:
		var node_path: String = RouteSighting.node_name(id)
		var on_host := pair[0].get_node_or_null(node_path) as RouteSighting
		var on_client := pair[1].get_node_or_null(node_path) as RouteSighting
		assert_not_null(on_host, "%s on the host" % id)
		assert_not_null(on_client, "%s on the client" % id)
		if on_host != null and on_client != null:
			assert_eq(on_client.position, on_host.position, "%s at the same cell" % id)
	var pod := pair[0].get_node(RouteSighting.node_name(&"dolphins")) as Node2D
	var boat := pair[0].get_node(RouteSighting.node_name(&"fishing_boat")) as Node2D
	var step: Vector2i = CreatureNav.cell_of(pod.position) - CreatureNav.cell_of(boat.position)
	assert_gte(absi(step.x) + absi(step.y), IslandRoutes.SIGHTING_APART_TILES, "apart, in cell steps")


func test_a_clients_request_follows_the_pod_and_a_tired_host_stays() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var pod := host.get_node(RouteSighting.node_name(&"dolphins")) as Node2D
	for id: int in host.peer_ids():
		host.body(id).global_position = pod.global_position
	host.body(client_id).meters.energy = 100.0
	host.body(1).meters.energy = 60.0
	(host.get_node("Routes") as IslandRoutes).discover_check()
	client.start_route(&"dolphins")  # the first press only warns who stays (uno-se-apura)
	client.start_route(&"dolphins")
	assert_true(await wait_until(func() -> bool: return started.size() == 1, TIMEOUT_S))
	assert_eq(started[0][0], &"dolphins")
	assert_eq(started[0][1], [client_id], "only the rested swimmer goes")
	var client_routes := client.get_node("Routes") as IslandRoutes
	assert_true(await wait_until(func() -> bool: return client_routes.has_left(client_id), TIMEOUT_S), "the client sees itself leave")
	assert_false((host.get_node("Routes") as IslandRoutes).has_left(1), "the host stays, the other routes still offered")


func test_a_client_cannot_follow_the_pod_by_day() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client_id: int = net.peer_id(pair[1])
	var pod := host.get_node(RouteSighting.node_name(&"dolphins")) as Node2D
	host.body(client_id).global_position = pod.global_position
	host.body(client_id).meters.energy = 100.0
	(host.get_node("Routes") as IslandRoutes).discover_check()
	WeatherManager.sky.clock.set_time(200.0, 1)
	WeatherManager.sky.advance(0.001)
	assert_false(host.start_route_for(client_id, &"dolphins"))
	assert_eq(started.size(), 0)
