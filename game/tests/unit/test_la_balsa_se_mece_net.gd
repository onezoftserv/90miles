extends GutTest
## la-balsa-se-mece over ENet on localhost (NetHarness), a host, a client and one who comes late: both show the
## same step of the ride for the same clock, each sees a rock strike once and goes round the same side, with
## nothing sent for it; whoever joins after the raft broke sees what floats of it and nothing that is over.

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


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


func _launch(host: CoopSession) -> Crossing:
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(1)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with everybody")
	var crossing := host.get_node_or_null("Crossing0") as Crossing
	if crossing != null:
		crossing.plan = CrossingPlan.create(600.0)
	return crossing


func test_host_and_client_ride_the_same_sea_and_see_the_same_blow() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var on_host := _launch(host)
	var on_client := await _crossing_on(client)
	assert_not_null(on_client)
	if on_host == null or on_client == null:
		return
	var at_s: float = on_host.elapsed_s + 1.5
	var told: Array[Array] = [[], []]
	var pair: Array[Crossing] = [on_host, on_client]
	for index: int in 2:
		pair[index].plan = CrossingPlan.create(600.0, [CrossingBeat.create(at_s, CrossingBeat.Kind.ROCK, 1)] as Array[RefCounted])
		var heard: Array = told[index]
		CrossingHits.of(pair[index]).struck.connect(func(kind: StringName, _at: Vector2) -> void: heard.append(kind))
	assert_true(await wait_until(func() -> bool: return on_client.integrity.value < 90.0 and told[1].size() > 0, TIMEOUT_S), "the client hears of the blow")
	await wait_seconds(1.6)
	assert_eq(told, [[CrossingHits.ROCK], [CrossingHits.ROCK]], "one rock, once on each screen")
	var shifts: Array[Vector2] = []
	var steps: Array[Vector2] = []
	var rolls: Array[int] = []
	for crossing: Crossing in pair:
		crossing.elapsed_s = at_s + 3.21
		CrossingRide.of(crossing).step(0.0)
		steps.append(CrossingRide.of(crossing).moved(0))
		rolls.append(CrossingRide.of(crossing).roll(0))
		shifts.append(CrossingHits.of(crossing).shift_of(crossing, crossing.plan.events[0] as CrossingBeat))
	assert_eq(steps[0], steps[1], "the same step for the same clock")
	assert_eq(rolls[0], rolls[1])
	assert_eq(shifts[0].sign(), shifts[1].sign(), "the rock went round the same side")


func test_whoever_joins_after_the_raft_broke_sees_what_floats() -> void:
	var host := net.add_host(_setup)
	await wait_process_frames(2)
	net.silence_input()
	var on_host := _launch(host)
	assert_not_null(on_host)
	if on_host == null:
		return
	await wait_process_frames(4)
	on_host.hit_vessel(200.0)
	await wait_seconds(2.5)
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	var theirs := await _crossing_on(late)
	assert_not_null(theirs)
	if theirs == null:
		return
	assert_true(await wait_until(func() -> bool: return theirs.integrity.broken, TIMEOUT_S))
	await wait_process_frames(4)
	var wreck := theirs.get_node("Wreck") as CrossingWreck
	assert_eq(wreck.losses.size(), 0, "nothing goes down again")
	assert_eq(wreck.afloat.size(), 3, "what can float it is there")
	assert_true(CrossingHits.of(theirs).throws.is_empty(), "no old water in the air")
