extends GutTest
## lo-que-dice-la-mar over ENet on localhost (NetHarness), a host and one client: a crew rides the Gulf
## Stream when between them they carry the compass and the charts and somebody can read them, whoever
## launches, and both peers sail the same route and hold its course; papers left behind on the beach
## do not count, and a refusal names what nobody aboard has. And the raft's lamp burns by night on both
## screens, with the rock it shows sooner marked on both.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const STREAM: StringName = &"gulf_stream"

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var started: Dictionary = {}


func before_each() -> void:
	net = NetHarness.new(self)
	# One sea, the same each time: in one of forty the first rock is there as they launch, or the raft goes down before it.
	rng.seed = 7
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
	# Nor when the Stream is asked for by its own name, as a client's request may.
	refused.clear()
	assert_false(host.start_route_for(1, STREAM), "nobody aboard steers")
	assert_eq(refused.size(), 1)
	if refused.size() == 1:
		assert_string_contains(refused[0], words.tool_phrase(DataEnums.Capability.STEER, "es"), "it names what stayed on the beach")
	mate.global_position = host.body(1).global_position
	client.start_route(&"raft")
	assert_true(await wait_until(func() -> bool: return started.get(host) == STREAM and started.get(client) == STREAM, TIMEOUT_S), "beside the raft she is, and she may launch it too")


func test_the_raft_lamp_burns_and_calls_the_rock_on_both_screens() -> void:
	var crew: Array = await _crew_at_the_raft()
	if crew.is_empty():
		return
	var host := crew[0] as CoopSession
	var client := crew[1] as CoopSession
	for session: CoopSession in [host, client]:
		session.climate = WeatherManager.sky.climate
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var lamp: Array[StringName] = [&"raft_farol"]
	var on_client := Crossing.launch(client, route, host.peer_ids(), 100.0, DataEnums.DistanceBand.COAST, rng, lamp)
	var on_host := Crossing.launch(host, route, host.peer_ids(), 100.0, DataEnums.DistanceBand.COAST, rng, lamp)
	assert_true(await wait_until(func() -> bool: return on_client.plan != null, TIMEOUT_S), "the client has the host's plan")
	if on_client.plan == null:
		return
	assert_true(on_host.farol_lit())
	assert_true(on_client.farol_lit(), "the client reads its own sky")
	var lamp_of := func(session: CoopSession) -> Vector2:
		for spot: LightSpot in LightSpot.all(session):
			return spot.global_position
		return Vector2.INF
	assert_true(await wait_until(func() -> bool: return lamp_of.call(host) == on_host.deck_center() and lamp_of.call(client) == on_client.deck_center(), TIMEOUT_S), "a light on the deck on both peers")
	var first: int = -1
	for index: int in on_host.plan.events.size():
		var beat := on_host.plan.beat_at(index)
		if first < 0 and beat.kind == CrossingBeat.Kind.ROCK:
			first = index
	var rock := on_host.plan.beat_at(first)
	while on_host.elapsed_s < rock.time_s - on_host.tuning.hazard_lead_s - on_host.tuning.lamp_lead_s + 0.2:
		on_host.advance(0.1)
	assert_true(on_host.warned_early(first), "the lamp shows it sooner")
	assert_eq(on_host.lookout, 0, "with nobody on watch")
	assert_true(await wait_until(func() -> bool: return on_client.warned_early(first), TIMEOUT_S), "and the client has the same mark")
