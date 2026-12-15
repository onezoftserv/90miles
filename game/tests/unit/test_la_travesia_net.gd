extends GutTest
## la-travesia over ENet on localhost (NetHarness), a host and one client: the per-head rules reach
## both peers (the raft site's cost, the palms, the pick-ups a joiner brings), the journey travels on
## both, and the landing is known on both. The 1-player cases of the same rules are in
## test_la_travesia_run_solo.gd, test_las_amarras.gd and test_generated_pickups.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const REEF: StringName = &"reef_traps"
## The run seed of the two-player journey (its island 3 reef draws the cave: see that test).
const RUN_SEED: int = 20

var net: NetHarness
var landings: Dictionary[int, int] = {}


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	landings.clear()


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	_travel(host).island.place_pickups(host)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]


func _units(session: CoopSession, item_id: StringName) -> int:
	var units: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			units += item.count
	return units


func _coconuts(session: CoopSession) -> int:
	var nuts: int = 0
	for palm: Palm in _travel(session).island.palms:
		nuts += palm.coconuts
	return nuts


func _end_crossing(host: CoopSession, peer: int, integrity: float) -> void:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = integrity
	result.riders[peer] = {"health": 90.0, "energy": 50.0, "aboard": true, "dead": false}
	for session: CoopSession in net.sessions:
		if is_instance_valid(session) and session.body(peer) != null:
			_travel(session).crossing_ended(result)


func test_a_second_player_brings_their_share_to_both_peers() -> void:
	var host := net.add_host(_setup)
	var sandbar: SandbarIsland = _travel(host).island
	sandbar.place_pickups(host)
	var solo_wood: int = _units(host, &"driftwood")
	var solo_rope: int = _units(host, &"rope")
	# Re-pinned 2026-12-10 (tuning-pass-1): the sandbar holds 7 coconuts, it was 10.
	assert_eq(_coconuts(host), 7, "one player has the sandbar's 7 coconuts")
	assert_eq((host.get_node("RaftSite") as BuildSite).recipe.inputs[&"driftwood"], 6)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	sandbar._on_party_check()
	assert_eq(_units(host, &"driftwood"), solo_wood + 2, "2 more driftwood for the second rider")
	assert_eq(_units(host, &"rope"), solo_rope + 1, "1 more rope")
	# 2026-12-12, la-sequia: a full share per extra player (it was 13, 7 × 1.8, and 11, 7 × 1.6, before
	# tuning-pass-2).
	assert_eq(_coconuts(host), 14, "7 × 2 coconuts")
	var both := func() -> bool:
		var site := client.get_node_or_null("RaftSite") as BuildSite
		return site != null and site.recipe.inputs[&"driftwood"] == 8 and _coconuts(client) == 14 and _units(client, &"driftwood") == solo_wood + 2
	assert_true(await wait_until(both, TIMEOUT_S), "the client's site asks for 8 driftwood, its palms hold 13 and it sees the driftwood")
	for session: CoopSession in [host, client] as Array[CoopSession]:
		var site := session.get_node("RaftSite") as BuildSite
		assert_eq(site.recipe.inputs, {&"driftwood": 8, &"inner_tube": 2, &"rope": 4} as Dictionary[StringName, int])
		assert_eq(site.recipe.stages[2].inputs, {&"driftwood": 4, &"rope": 2} as Dictionary[StringName, int], "the rail carries the extra")


func test_two_players_follow_the_journey_and_land_together() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	# Re-pinned 2026-12-10 (reef-growth): run seed 10, not 1. Island 3 is now the journey's first,
	# smallest reef and has the cave (the seep) only when it draws it; run seed 10's does.
	# Re-pinned 2026-12-10 (reef-shapes): run seed 20 is the first whose island 3 draws the cave.
	host.world_state["run_seed"] = RUN_SEED
	client.world_state["run_seed"] = RUN_SEED
	for session: CoopSession in pair:
		var id: int = session.multiplayer.get_unique_id()
		_travel(session).journey_landed.connect(func() -> void: landings[id] = landings.get(id, 0) + 1)
	# The sandbar leads to the coast cay, the coast cay to the first reef.
	_end_crossing(host, 1, 100.0)
	_end_crossing(host, client_id, 80.0)
	var on := func(index: int) -> Callable:
		return func() -> bool: return _travel(host).history.current_index() == index and _travel(client).history.current_index() == index
	assert_true(await wait_until(on.call(2), TIMEOUT_S), "both on island 2")
	for session: CoopSession in pair:
		assert_eq(_travel(session).island.layout.id, &"coast_cay")
		var raft := session.get_node_or_null("Raft") as Raft
		assert_not_null(raft)
		if raft != null:
			assert_eq(raft.integrity, 70.0, "the sturdier raft's 100 less 30, on both peers")
	# 2026-12-15 (el-reparto): island 3 now deals two of the reef, the mangrove and the rocky key, and
	# run seed 20 deals the mangrove first. The host turns the post to the reef, as a party would, and
	# the client hears the new heading before the crossing.
	assert_true(Journey.offers(3, RUN_SEED).has(REEF), "the fork offers the reef")
	for _turn: int in Journey.offers(3, RUN_SEED).size():
		if _travel(host).heading_for(3) != REEF:
			assert_true(_travel(host).turn_heading(1), "the host turns the post")
	assert_true(await wait_until(func() -> bool: return _travel(client).heading_for(3) == REEF, TIMEOUT_S), "both head for the reef")
	_end_crossing(host, 1, 70.0)
	_end_crossing(host, client_id, 70.0)
	assert_true(await wait_until(on.call(3), TIMEOUT_S), "both on island 3")
	var reef_hash: String = IslandSource.resolve(REEF, 3, RUN_SEED)["island_hash"]
	for session: CoopSession in pair:
		assert_eq(IslandSource.hash_of(_travel(session).island.layout), reef_hash, "the same generated reef")
		# 2026-12-12, la-sequia: the reefs thin from the first one, so island 3 (stage 1) keeps 0.8 of
		# the seep's 3 cups for two: 2.4, 2 (it was 3).
		assert_eq(_units(session, &"rain_cup"), 2, "the seep gives 2 cups for two on the first reef")
	# Straight to the last island, as a later crossing would bring them. Re-pinned 2026-12-14
	# (las-noventa-millas): island 6 is the final bar, no longer a reef.
	var last: StringName = Journey.island_id(6)
	host.travel_to.rpc(String(last), 6, IslandSource.resolve(last, 6, RUN_SEED)["island_hash"], {1: {"health": 90.0, "energy": 50.0}, client_id: {"health": 90.0, "energy": 50.0}}, 0.0)
	assert_true(await wait_until(on.call(6), TIMEOUT_S), "both on island 6")
	_end_crossing(host, 1, 60.0)
	await wait_frames(5)
	for session: CoopSession in pair:
		assert_false(_travel(session).landed, "the other player is still on the island")
	_end_crossing(host, client_id, 60.0)
	assert_true(await wait_until(func() -> bool: return _travel(host).landed and _travel(client).landed, TIMEOUT_S), "landed on both peers")
	for session: CoopSession in pair:
		assert_eq(_travel(session).check(), IslandTravel.Outcome.OVER)
		assert_eq(_travel(session).islands_reached, 6)
	assert_eq(landings, {1: 1, client_id: 1} as Dictionary[int, int], "journey_landed once on each peer")
