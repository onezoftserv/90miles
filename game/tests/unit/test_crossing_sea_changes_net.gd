extends GutTest
## The four crossing changes of 2026-12-10 over ENet on localhost (NetHarness), host and one client:
## lo-que-se-lleva-el-mar (what a client dropped floats on both peers and comes back on the host's
## say), golpe-de-mar (a client's hold at the lashings counts on the host; the swell's result
## reaches the client) and pesca-de-arrastre (the shark that blood draws is added to both plans at
## the same index, with its fin).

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


func test_what_a_client_drops_floats_on_both_peers_and_comes_back() -> void:
	var pair := await _pair()
	var client_id: int = net.peer_id(pair[1])
	var both := await _crossings(pair)
	if both.is_empty():
		fail_test("no crossing")
		return
	var host_crossing: Crossing = both[0]
	var theirs: Crossing = both[1]
	var on_host := pair[0].body(client_id)
	for slot: InventorySlot in on_host.inventory.slots:
		slot.clear()
	on_host.inventory.add(&"rope", 1)
	on_host.held_slot = 0
	host_crossing.throw_in(client_id)
	assert_eq(on_host.inventory.count_id(&"rope"), 0, "the host took it out of the client's hand")
	assert_eq(host_crossing.overboard.adrift.size(), 1)
	var seen := func() -> bool: return theirs.overboard.adrift.size() == 1
	assert_true(await wait_until(seen, TIMEOUT_S), "the client sees it float")
	assert_eq(theirs.overboard.adrift[0]["item"], &"rope")
	assert_eq(theirs.overboard.adrift[0]["owner"], client_id)
	assert_ne(theirs.overboard.line_for(theirs, client_id, "es"), "", "and reads that it went")
	var at: Vector2 = host_crossing.overboard.position_of(host_crossing, host_crossing.overboard.adrift[0])
	on_host.global_position = at
	theirs.body_of(client_id).global_position = at
	var back := func() -> bool: return host_crossing.overboard.adrift.is_empty()
	assert_true(await wait_until(back, TIMEOUT_S), "the swimmer touched it")
	assert_eq(on_host.inventory.count_id(&"rope"), 1)
	var gone := func() -> bool: return theirs.overboard.adrift.is_empty()
	assert_true(await wait_until(gone, TIMEOUT_S), "the client stops drawing it")


func test_a_clients_hold_at_the_lashings_counts_on_the_host() -> void:
	var pair := await _pair()
	var client_id: int = net.peer_id(pair[1])
	var both := await _crossings(pair)
	if both.is_empty():
		fail_test("no crossing")
		return
	var host_crossing: Crossing = both[0]
	var theirs: Crossing = both[1]
	var lands_s: float = host_crossing.elapsed_s + 3.0
	for crossing: Crossing in both:
		var beats: Array[RefCounted] = [CrossingBeat.create(lands_s, K.SWELL, 0, CrossingBeat.Side.WEST)]
		crossing.plan = CrossingPlan.create(600.0, beats)
	var spot: Vector2 = host_crossing.swell.spot_of(host_crossing, client_id)
	host_crossing.body_of(client_id).global_position = spot
	theirs.body_of(client_id).global_position = spot
	var deck := host_crossing.deck_rect()
	host_crossing.body_of(1).global_position = Vector2(deck.end.x - 4.0, deck.get_center().y)
	var called := func() -> bool: return theirs.swell.coming(theirs) != null and host_crossing.elapsed_s >= lands_s - 2.0
	assert_true(await wait_until(called, TIMEOUT_S), "the client sees it coming")
	theirs.body_of(client_id).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var holding := func() -> bool: return host_crossing.swell.is_holding(client_id)
	assert_true(await wait_until(holding, TIMEOUT_S), "the host has the client holding on")
	var landed := func() -> bool: return host_crossing.swell.landed.has(0)
	assert_true(await wait_until(landed, TIMEOUT_S))
	theirs.body_of(client_id).intent = MoveIntent.new()
	assert_eq(host_crossing.rider_state(client_id), Crossing.Rider.ABOARD, "the client kept their feet")
	assert_eq(host_crossing.rider_state(1), Crossing.Rider.IN_WATER, "the host's rider, who did not hold on, is swept")
	assert_eq(host_crossing.integrity.value, host_crossing.integrity.maximum, "one hand saved the raft")
	var told := func() -> bool: return theirs.swell.landed.has(0) and theirs.rider_state(1) == Crossing.Rider.IN_WATER
	assert_true(await wait_until(told, TIMEOUT_S), "the client hears how it went")
	assert_eq(theirs.swell.landed[0], [1])


func test_the_shark_blood_draws_joins_both_plans_at_the_same_index() -> void:
	var pair := await _pair()
	var both := await _crossings(pair)
	if both.is_empty():
		fail_test("no crossing")
		return
	var host_crossing: Crossing = both[0]
	var theirs: Crossing = both[1]
	for crossing: Crossing in both:
		var beats: Array[RefCounted] = [CrossingBeat.create(500.0, K.SHARK_PASS, 0, 0), CrossingBeat.create(550.0, K.ROCK, 8, 0)]
		crossing.plan = CrossingPlan.create(600.0, beats)
	var index: int = host_crossing.troll.draw_shark(host_crossing)
	assert_eq(index, 2)
	var joined := func() -> bool: return theirs.plan.appended == 1 and theirs.shooed.has(0)
	assert_true(await wait_until(joined, TIMEOUT_S), "the client's plan holds the new pass and calls the old one off")
	assert_eq(theirs.plan.beat_at(2).kind, K.SHARK_PASS)
	assert_almost_eq(theirs.plan.beat_at(2).time_s, host_crossing.plan.beat_at(2).time_s, 0.0001)
	var fin := func() -> bool: return theirs.fins.has(2)
	assert_true(await wait_until(fin, TIMEOUT_S + host_crossing.troll.tuning.blood_delay_s), "and its fin is warned on the client")


func test_solo_sends_nothing_for_any_of_it() -> void:
	NetManager.start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(10.0, K.SWELL, 0, 0)])
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"rope", 1)
	body.held_slot = 0
	CrossingRig.run(crossing, 10.2)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	assert_eq(crossing.overboard.adrift.size(), 1)
	assert_eq(crossing.recipients(), [] as Array[int], "nobody to tell")
	NetManager.leave()
