extends GutTest
## crossing "The raft's ropes" (jalen-parejo) over ENet on localhost (NetHarness): the host and a client
## pull one rope together, both see it come tight and go slack with a hit, and a joiner sees the ropes as
## they are.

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


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


# Both players build the raft and the host launches it; the host's crossing gets a 600 s plan.
func _raft_for_both(host: CoopSession) -> Crossing:
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(1)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var crossing := host.get_node_or_null("Crossing0") as Crossing
	if crossing != null:
		crossing.plan = CrossingPlan.create(600.0)
	return crossing


func test_two_players_pull_one_rope_and_a_joiner_sees_it() -> void:
	var pair := await _pair()
	var client_id: int = net.peer_id(pair[1])
	var host_crossing := _raft_for_both(pair[0])
	var theirs := await _crossing_on(pair[1])
	if host_crossing == null or theirs == null:
		fail_test("no crossing")
		return
	var spot: Vector2 = host_crossing.ropes.spot_of(host_crossing, 1)
	for id: int in [1, client_id]:
		host_crossing.body_of(id).global_position = spot
		theirs.body_of(id).global_position = spot
	await wait_physics_frames(10)
	host_crossing.body_of(1).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	theirs.body_of(client_id).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var both := func() -> bool: return host_crossing.ropes.hands_on(1) == 2 and theirs.ropes.hands_on(1) == 2
	assert_true(await wait_until(both, TIMEOUT_S), "both have hold of it, on both screens")
	var tight := func() -> bool: return host_crossing.ropes.is_tight(1) and theirs.ropes.is_tight(1)
	assert_true(await wait_until(tight, host_crossing.ropes.tuning.together_s + 1.5), "it comes tight in the time two take")
	var late := await net.join(_setup)
	var joined: Crossing = await _crossing_on(late) if late != null else null
	assert_not_null(joined)
	if joined == null:
		return
	var seen := func() -> bool: return joined.ropes.is_tight(1)
	assert_true(await wait_until(seen, TIMEOUT_S), "the joiner sees it tight, with the host's next word")
	assert_false(joined.ropes.is_tight(0))
	var before: float = host_crossing.integrity.value
	host_crossing.hit_vessel(20.0)
	assert_almost_eq(host_crossing.integrity.value, before - 18.0, 0.01)
	var slack := func() -> bool: return theirs.ropes.tight_count() == 0 and joined.ropes.tight_count() == 0 and theirs.ropes.held == 1
	assert_true(await wait_until(slack, TIMEOUT_S), "and slack again everywhere after the hit")
