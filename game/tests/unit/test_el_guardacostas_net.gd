extends GutTest
## el-guardacostas "The cutter on every peer", over ENet on localhost (NetHarness), host and one
## client on the raft: the host's cutter spots the raft, the client's crossing holds the same chase
## from the play state and draws the same beam, and the ram's capture and caught result reach it.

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


const K := CrossingBeat.Kind


func _crossings(pair: Array[CoopSession]) -> Array[Crossing]:
	var host_crossing := _raft_for_both(pair[0])
	var theirs := await _crossing_on(pair[1])
	var both: Array[Crossing] = []
	if host_crossing != null and theirs != null:
		both = [host_crossing, theirs]
	return both



func test_the_chase_and_the_ram_reach_the_client() -> void:
	var pair := await _pair()
	var client_id: int = net.peer_id(pair[1])
	var both := await _crossings(pair)
	if both.is_empty():
		fail_test("no crossing")
		return
	var host_crossing: Crossing = both[0]
	var theirs: Crossing = both[1]
	var sweep_at: float = host_crossing.elapsed_s + 1.0
	for crossing: Crossing in both:
		var beats: Array[RefCounted] = [CrossingBeat.create(sweep_at, K.CUTTER, 0, CrossingBeat.Side.EAST)]
		crossing.plan = CrossingPlan.create(600.0, beats)
	var ended: Array[CrossingResult] = []
	theirs.ended.connect(func(result: CrossingResult) -> void: ended.append(result))
	var chased := func() -> bool: return theirs.cutter.phase(theirs) == CrossingCutter.Phase.CHASE
	assert_true(await wait_until(chased, TIMEOUT_S * 2.0), "the client sees the chase")
	assert_gte(host_crossing.cutter.spotted_at_s, 0.0, "two riders standing: spotted on the host")
	assert_eq(theirs.cutter.spotted_at_s, host_crossing.cutter.spotted_at_s, "at the same time")
	assert_false(is_nan(theirs.cutter.beam_lane(theirs)), "and draws the beam on the raft")
	var rammed := func() -> bool: return not ended.is_empty()
	assert_true(await wait_until(rammed, TIMEOUT_S * 2.0), "the ram ends the client's crossing too")
	if ended.is_empty():
		return
	assert_true(ended[0].caught, "caught, as the host has it")
	assert_true(host_crossing.body_of(client_id).captive, "the client's rider is taken on the host")
	var taken := func() -> bool: return pair[1].body(client_id).captive
	assert_true(await wait_until(taken, TIMEOUT_S), "and the client sees itself taken")


func test_solo_sends_nothing() -> void:
	NetManager.start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(10.0, K.CUTTER, 0, 0)])
	CrossingRig.run(crossing, 30.0)
	assert_true(crossing.finished and crossing.result.caught)
	assert_eq(crossing.recipients(), [] as Array[int], "nobody to tell")
	NetManager.leave()
