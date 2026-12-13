extends GutTest
## a-flote (crossing "A broken raft floats once more") over ENet on localhost (NetHarness): a client
## in the water with 2 driftwood floats the broken raft with its own hold and both peers show the
## deck back at 20; a peer that joins after the raft broke a second time knows it was floated once
## already; a solo crossing sends nothing.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 8.0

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


func _deck_terrain(crossing: Crossing) -> int:
	return crossing.sea.terrain_at(Vector2i((crossing.deck_center() / Crossing.TILE_PX).floor()))


func test_a_client_floats_the_raft_and_both_show_it() -> void:
	var pair := await _pair()
	var client_id: int = net.peer_id(pair[1])
	var host_crossing := _raft_for_both(pair[0])
	var theirs := await _crossing_on(pair[1])
	if host_crossing == null or theirs == null:
		fail_test("no crossing")
		return
	host_crossing.integrity.hit(host_crossing.integrity.value)
	var sunk := func() -> bool: return theirs.integrity.broken and _deck_terrain(theirs) == DataEnums.Terrain.DEEP
	assert_true(await wait_until(sunk, TIMEOUT_S), "the client shows the raft broken and its deck sunk")
	host_crossing.body_of(client_id).inventory.add(&"driftwood", 2)
	var carried := func() -> bool: return theirs.body_of(client_id).inventory.count_id(&"driftwood") == 2
	assert_true(await wait_until(carried, TIMEOUT_S), "the client sees the wood it carries")
	var spot: Vector2 = host_crossing.deck_center()
	host_crossing.body_of(client_id).global_position = spot
	theirs.body_of(client_id).global_position = spot
	await wait_physics_frames(10)
	theirs.body_of(client_id).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var floated := func() -> bool: return host_crossing.integrity.intact()
	assert_true(await wait_until(floated, TIMEOUT_S), "the host floats it for the client's 4 s hold")
	theirs.body_of(client_id).intent = MoveIntent.new()
	assert_eq(host_crossing.integrity.value, 20.0)
	assert_eq(host_crossing.body_of(client_id).inventory.count_id(&"driftwood"), 0, "the host took the client's wood")
	var shown := func() -> bool:
		return theirs.integrity.intact() and theirs.integrity.refloated and _deck_terrain(theirs) == DataEnums.Terrain.BEACH
	assert_true(await wait_until(shown, TIMEOUT_S), "and the client shows the deck back, floated once")
	assert_eq(theirs.integrity.value, 20.0)


func test_a_joiner_after_a_second_break_knows_it_was_floated() -> void:
	var pair := await _pair()
	var host_crossing := _raft_for_both(pair[0])
	if host_crossing == null:
		fail_test("no crossing")
		return
	host_crossing.integrity.hit(host_crossing.integrity.value)
	host_crossing.body_of(1).inventory.add(&"driftwood", 2)
	assert_true(host_crossing.refloat_by(1), "the host's rider floats it")
	host_crossing.integrity.hit(host_crossing.integrity.value)
	assert_true(host_crossing.integrity.broken, "it breaks again")
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	var theirs := await _crossing_on(late)
	assert_not_null(theirs, "the joiner builds the crossing")
	if theirs == null:
		return
	assert_true(theirs.integrity.broken, "broken, as on the host")
	assert_true(theirs.integrity.refloated, "and floated once already")
	assert_false(theirs.can_refloat(), "so it offers no second float")


func test_solo_floating_sends_nothing() -> void:
	NetManager.start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 30.0, 60.0, [CrossingBeat.create(1.0, CrossingBeat.Kind.ROCK, 0)])
	CrossingRig.run(crossing, 1.5)
	var body := crossing.body_of(1)
	body.inventory.add(&"driftwood", 2)
	body.global_position = crossing.deck_center()
	CrossingRig.hold(crossing, body, crossing.tuning.refloat_hold_s + 0.2)
	CrossingRig.release(crossing, body)
	assert_true(crossing.integrity.intact(), "the solo rider floated it")
	assert_eq(crossing.recipients(), [] as Array[int], "nobody to tell")
	NetManager.leave()
