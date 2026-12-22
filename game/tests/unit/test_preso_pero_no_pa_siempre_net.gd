extends GutTest
## preso-pero-no-pa-siempre over ENet on localhost (NetHarness), a host and one client on the sandbar:
## the cutter rams the client's raft while the host is still ashore, so the client is taken on both
## peers, and lands free on both once the host has crossed.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const SANDBAR: StringName = &"sandbar"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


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


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func test_a_rammed_client_is_taken_on_both_peers_and_lands_free() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	var id: int = net.peer_id(client)
	var first: StringName = _travel(host).island.layout.id
	host.body(id).inventory.add(&"rope", 2)
	var rammed: Array[Crossing] = []
	for session: CoopSession in pair:
		var crossing := CrossingRig.launch_on(session, &"raft", [id] as Array[int], 100.0, 60.0)
		crossing.ended.connect(_travel(session).crossing_ended)
		rammed.append(crossing)
	rammed[0].catch_all()
	var taken := func() -> bool: return client.body(id).taken and client.body(id).left_island
	assert_true(await wait_until(taken, TIMEOUT_S), "taken on the client too")
	assert_false(CaptureScene.of(client).playing, "no scene")
	# The client's island keeper hears the ram end its crossing.
	_travel(client).crossing_ended(rammed[0].result)
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 70.0
	result.riders[CoopSession.HOST_ID] = {"health": 90.0, "energy": 50.0, "aboard": true, "dead": false}
	for session: CoopSession in pair:
		_travel(session).crossing_ended(result)
	var landed := func() -> bool:
		for session: CoopSession in pair:
			var body := session.body(id)
			if _travel(session).island.layout.id == first or body.left_island or body.captive or body.taken:
				return false
		return true
	assert_true(await wait_until(landed, TIMEOUT_S), "both peers land, the client free")
	assert_eq(host.body(id).inventory.count_id(&"rope"), 0, "the items are gone")
