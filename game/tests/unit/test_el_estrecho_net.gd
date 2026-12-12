extends GutTest
## el-estrecho "Devuelto" over ENet on localhost (NetHarness), host and one client: the host's capture
## router says `devuelto` for a whole party caught on the final crossing, and the run's end reaches
## the client through the session's CaptureScene (the node every peer has): no La captura plays there,
## nothing is held for it, and the client hears `devuelto_reached` once.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	return pair



func test_devuelto_reaches_the_client_once() -> void:
	var pair := await _pair()
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var client_id: int = net.peer_id(client)
	var on_host := CaptureScene.of(host)
	var on_client := CaptureScene.of(client)
	assert_not_null(on_host)
	assert_not_null(on_client)
	var heard: Array[int] = []
	on_client.devuelto_reached.connect(func() -> void: heard.append(1))
	var routed: Array[int] = []
	# What IslandTravel does: the seam says "final crossing", and `run_devuelto` ends the run.
	on_host.in_final_crossing = func() -> bool: return true
	on_host.run_devuelto.connect(func() -> void:
		routed.append(1)
		if not on_host.returned:
			on_host.end_devuelto.rpc())
	for peer: int in [1, client_id]:
		host.body(peer).set_captive(true, null, true)
	on_host.queue_check()
	var reached := func() -> bool: return on_client.returned and heard.size() == 1
	assert_true(await wait_until(reached, TIMEOUT_S), "the client hears the run end as devuelto")
	assert_true(on_host.returned)
	assert_eq(routed.size(), 1, "routed once")
	assert_false(on_host.playing, "no La captura on the host")
	assert_false(on_client.playing, "nor on the client")
	assert_false(on_host.holds_travel(), "nothing held for a scene")
	on_host.queue_check()
	await wait_process_frames(3)
	assert_eq(routed.size(), 1, "and never again")
	assert_eq(heard.size(), 1)
	var captive := func() -> bool: return client.body(client_id).captive
	assert_true(await wait_until(captive, TIMEOUT_S), "the client sees itself taken")
