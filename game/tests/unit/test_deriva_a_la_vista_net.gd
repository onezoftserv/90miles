extends GutTest
## deriva-a-la-vista over ENet on localhost (NetHarness), host and one client: why the vessel drifts
## (the drift's mode, new play state) is the host's and reaches the client at once when it changes,
## and the client runs the drift forward at that rate between messages, so its sea slides as the
## host's does; with the navigator aboard it stands on both.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_deriva_net"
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


func test_the_drifts_mode_reaches_the_client_and_its_sea_slides() -> void:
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
	(host.get_node("Routes") as IslandRoutes).discover_check()
	assert_true(host.start_route_for(1, &"raft"), "the raft's launch hands over to the Stream")
	var on_host := await _crossing_on(host)
	var on_client := await _crossing_on(client)
	assert_not_null(on_host)
	assert_not_null(on_client)
	if on_host == null or on_client == null:
		return
	on_host.plan = CrossingPlan.create(600.0)
	assert_true(await wait_until(func() -> bool: return on_client.drift.mode == CrossingDrift.Mode.HELD, TIMEOUT_S), "the client hears the navigator holds the course")
	var held: float = on_client.drift.offset_tiles
	await wait_process_frames(10)
	assert_almost_eq(on_client.drift.offset_tiles, held, 0.001, "held: the client's drift stands")
	# The navigator loses what made them one: both riders aboard now only steer.
	navigator.background_id = &""
	navigator.inventory.remove_id(&"compass", 1)
	assert_true(await wait_until(func() -> bool: return on_host.drift.mode == CrossingDrift.Mode.STEERED, TIMEOUT_S), "the host steers")
	assert_true(await wait_until(func() -> bool: return on_client.drift.mode == CrossingDrift.Mode.STEERED, TIMEOUT_S), "and the client hears it")
	var before: float = on_client.drift.offset_tiles
	await wait_process_frames(6)
	assert_gt(on_client.drift.offset_tiles, before, "the client runs the drift forward between messages")
	assert_almost_eq(on_client.drift.offset_tiles, on_host.drift.offset_tiles, 0.5, "and stays with the host's")
	await wait_process_frames(2)
	var sea := on_client.get_node("Sea") as CrossingSea
	assert_almost_eq(sea.position.x, -CrossingArt.drift_shift_px(on_client), 0.01, "the client's sea slides by its drift")
