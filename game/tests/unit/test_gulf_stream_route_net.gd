extends GutTest
## gulf-stream and tarp-sail over ENet on localhost (NetHarness), host and one client: a launch from
## the raft that hands over to the Gulf Stream starts that route on both peers with both riders, and
## the crossing's drift (new play state) is the host's and reaches the client.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var started: Dictionary = {}


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	started.clear()


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_gulf_stream_net"
	copy.route_ids = [&"raft", &"gulf_stream"] as Array[StringName]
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
		started[session] = id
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


func test_the_stream_launch_and_its_drift_reach_the_client() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var navigator := host.body(1)
	navigator.inventory.add(&"driftwood", 6)
	navigator.inventory.add(&"inner_tube", 2)
	navigator.inventory.add(&"rope", 3)
	site.deposit(navigator)
	site.work(1.0)
	await wait_process_frames(2)
	navigator.background_id = &"maestro"
	navigator.inventory.add(&"compass", 1)
	navigator.inventory.add(&"charts", 1)
	var routes := host.get_node("Routes") as IslandRoutes
	routes.discover_check()
	assert_true(host.start_route_for(1, &"raft"), "the raft's launch")
	assert_eq(started.get(host), &"gulf_stream", "handed over to the Stream on the host")
	assert_true(await wait_until(func() -> bool: return started.get(client) == &"gulf_stream", TIMEOUT_S), "and on the client")
	var on_host := await _crossing_on(host)
	var on_client := await _crossing_on(client)
	assert_not_null(on_host)
	assert_not_null(on_client)
	if on_host == null or on_client == null:
		return
	assert_eq(on_host.peers().size(), 2, "both riders")
	on_host.plan = CrossingPlan.create(600.0)
	on_host.drift.offset_tiles = 12.0
	on_host.touch()
	assert_true(await wait_until(func() -> bool: return absf(on_client.drift.offset_tiles - on_host.drift.offset_tiles) < 0.5 and on_client.drift.offset_tiles > 11.0, TIMEOUT_S), "the client holds the host's drift")
