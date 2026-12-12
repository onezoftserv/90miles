extends GutTest
## fogon-a-bordo over ENet on localhost (NetHarness), a host and a client (crossing "The fogón at
## sea"): the host lights the raft's stove and sets a stew on the beach and launches; the client's
## crossing has the stove (it comes with the fittings in the plan), lit, with the stew; a client's
## hold at it eats a portion on the host, and both peers show what is left; the squall's douse
## reaches the client.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const FOGON: StringName = &"raft_fogon"
const FISH: StringName = &"fish_raw"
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


# Every peer: the sandbar, and a crossing for each started route, launched as the shell launches it
# (the host's departure fittings and stove; a client's come in the plan and the play state).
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
		var fitted: Array[StringName] = []
		fitted.assign(routes.departure_fittings.get(id, []))
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng, fitted, routes.departure_stove.get(id, {})))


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


func _hold(body: PlayerBody, id: StringName) -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


# The host builds the raft with the fogón, lights it, sets the pot with two fish and launches with
# both; the host's crossing gets a 600 s plan.
func _launch_with_stew(host: CoopSession) -> Crossing:
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var cook := host.body(1)
	cook.inventory.add(&"driftwood", 6)
	cook.inventory.add(&"inner_tube", 2)
	cook.inventory.add(&"rope", 3)
	site.deposit(cook)
	site.work(1.0)
	var raft := host.get_node_or_null("Raft") as Raft
	if raft == null:
		return null
	var fitted: Array[StringName] = [FOGON]
	raft.refit(fitted)
	cook.inventory.add(&"driftwood", 1)
	cook.inventory.add(&"dry_grass", 1)
	cook.global_position = raft.stove.global_position
	assert_true(raft.stove.light_by(cook))
	cook.inventory.add(&"caldero", 1)
	_hold(cook, &"caldero")
	assert_true(raft.stove.pot.mount(cook))
	cook.inventory.add(FISH, 2)
	_hold(cook, FISH)
	assert_true(raft.stove.pot.add_from(cook))
	_hold(cook, FISH)
	assert_true(raft.stove.pot.add_from(cook))
	cook.held_slot = ToolVerbs.NO_SLOT
	for id: int in host.peer_ids():
		host.body(id).global_position = raft.global_position
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var crossing := host.get_node_or_null("Crossing0") as Crossing
	if crossing != null:
		crossing.plan = CrossingPlan.create(600.0)
	return crossing


func test_a_client_sees_the_stove_and_eats_from_it() -> void:
	var pair := await _pair()
	var client_id: int = net.peer_id(pair[1])
	var host_crossing := _launch_with_stew(pair[0])
	var theirs := await _crossing_on(pair[1])
	if host_crossing == null or theirs == null:
		fail_test("no crossing")
		return
	assert_true(host_crossing.stove.lit, "the host's stove burns at sea")
	var seen := func() -> bool: return theirs.stove.aboard and theirs.stove.lit and theirs.stove.ids.size() == 2
	assert_true(await wait_until(seen, TIMEOUT_S), "the client's deck has the stove, lit, with the stew")
	assert_not_null(theirs.stove.point, "and its point")
	var spot: Vector2 = host_crossing.stove.point.global_position
	var on_host := host_crossing.body_of(client_id)
	on_host.global_position = spot
	theirs.body_of(client_id).global_position = spot
	on_host.meters.set_value(DataEnums.Meter.HUNGER, 30.0)
	await wait_physics_frames(10)
	theirs.body_of(client_id).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var eaten := func() -> bool: return host_crossing.stove.eater == client_id
	assert_true(await wait_until(eaten, TIMEOUT_S), "the host feeds the client for its hold")
	theirs.body_of(client_id).intent = MoveIntent.new()
	assert_gt(on_host.meters.value(DataEnums.Meter.HUNGER), 50.0, "the client's player ate")
	var left: int = host_crossing.stove.portions
	var shown := func() -> bool: return theirs.stove.ids.is_empty() and theirs.stove.portions == left and theirs.stove.eater == client_id
	assert_true(await wait_until(shown, TIMEOUT_S), "the client shows what is left in the pot")
	host_crossing.stove.douse(host_crossing)
	assert_true(await wait_until(func() -> bool: return not theirs.stove.lit, TIMEOUT_S), "and the squall's douse")
