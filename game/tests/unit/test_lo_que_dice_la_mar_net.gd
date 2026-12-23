extends GutTest
## lo-que-dice-la-mar over ENet on localhost (NetHarness), a host and one client: a crew rides the Gulf
## Stream when between them they carry the compass and the charts and somebody can read them, whoever
## launches, and both peers sail the same route and hold its course; papers left behind on the beach
## do not count, and a refusal names what nobody aboard has.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const STREAM: StringName = &"gulf_stream"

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
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_lo_que_dice_net"
	copy.route_ids = [&"raft", STREAM] as Array[StringName]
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


# A host and a client with empty hands beside a built raft: [host session, client session, the
# client's peer id], or [] on a timeout.
func _crew_at_the_raft() -> Array:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	if client == null:
		return []
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		var body := host.body(id)
		body.global_position = site.global_position
		body.background_id = &"pescador"
		for slot: InventorySlot in body.inventory.slots:
			slot.clear()
	var builder := host.body(CoopSession.HOST_ID)
	for id: StringName in site.recipe.inputs:
		builder.inventory.add(id, site.recipe.inputs[id])
	site.deposit(builder)
	site.work(1.0)
	await wait_process_frames(2)
	return [host, client, client.multiplayer.get_unique_id()]


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


func test_a_crew_shares_what_the_gulf_stream_asks_for() -> void:
	var crew: Array = await _crew_at_the_raft()
	if crew.is_empty():
		return
	var host := crew[0] as CoopSession
	var client := crew[1] as CoopSession
	# One brought the compass, the other the charts, and it is the other who can read them.
	host.body(1).inventory.add(&"compass", 1)
	host.body(crew[2]).inventory.add(&"charts", 1)
	host.body(crew[2]).background_id = &"maestro"
	(host.get_node("Routes") as IslandRoutes).discover_check()
	assert_true(host.start_route_for(1, &"raft"), "the one with the compass launches")
	assert_eq(started.get(host), STREAM, "the crew has all three: the Stream")
	assert_true(await wait_until(func() -> bool: return started.get(client) == STREAM, TIMEOUT_S), "and the client sails the same")
	var on_host := await _crossing_on(host)
	var on_client := await _crossing_on(client)
	assert_not_null(on_host)
	assert_not_null(on_client)
	if on_host == null or on_client == null:
		return
	assert_eq(on_host.peers().size(), 2, "both aboard")
	assert_eq(on_host.route.id, STREAM)
	assert_eq(on_client.route.id, STREAM)
	assert_eq(on_host.drift.mode_of(on_host), CrossingDrift.Mode.HELD, "whoever can read them holds the course, launcher or not")


func test_papers_left_on_the_beach_do_not_count_and_the_refusal_says_what_nobody_has() -> void:
	var crew: Array = await _crew_at_the_raft()
	if crew.is_empty():
		return
	var host := crew[0] as CoopSession
	var client := crew[1] as CoopSession
	var routes := host.get_node("Routes") as IslandRoutes
	var refused: Array[String] = []
	var words := load("res://resources/hud_text.tres") as HudText
	host.route_refused.connect(func(_id: StringName, key: StringName, ref: StringName, amount: int) -> void:
		refused.append(RouteRefusal.line(key, ref, amount, words, "es")))
	# The mate read the charts, lost them, and has the compass and the sea: nobody has the charts.
	var mate := host.body(crew[2])
	mate.inventory.add(&"charts", 1)
	routes.discover_check()
	mate.inventory.remove_id(&"charts", 1)
	mate.inventory.add(&"compass", 1)
	mate.background_id = &"maestro"
	assert_false(host.start_route_for(1, STREAM), "nobody has the charts")
	var tool: String = words.tool_phrase(DataEnums.Capability.NAVIGATE_STREAM, "es")
	assert_eq(refused.size(), 1)
	if refused.size() == 1:
		assert_string_contains(refused[0], tool, "it names the charts, not the compass the mate holds")
	# The charts turn up; the mate with the compass is down the beach, out of the raft's reach.
	host.body(1).inventory.add(&"charts", 1)
	var stream := GameState.content.get_entry(&"routes", STREAM) as RouteData
	mate.global_position += Vector2(RouteLauncher.board_radius_px(stream, [mate] as Array[PlayerBody]) + 64.0, 0.0)
	assert_eq(routes.launch_route(GameState.content.get_entry(&"routes", &"raft") as RouteData, host.body(1)).id, &"raft", "what stays on the beach is not aboard")
	mate.global_position = host.body(1).global_position
	client.start_route(&"raft")
	assert_true(await wait_until(func() -> bool: return started.get(host) == STREAM and started.get(client) == STREAM, TIMEOUT_S), "beside the raft she is, and she may launch it too")
