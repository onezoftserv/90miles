extends GutTest
## devuelto-para-todos over ENet on localhost (NetHarness), a host and one client on the journey's last
## island (ShortJourney: the coast cay, so leaving it is the final crossing). The cutter rams the final
## crossing with the whole party aboard: the run ends as devuelto on both peers, and the client, whose
## capture flags come after the crossing's end, never lands it first. A ram that leaves a teammate free
## on the far shore is no whole-party capture, and both peers land.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const COAST: StringName = &"coast_cay"

var net: NetHarness


func before_each() -> void:
	ShortJourney.use()
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	ShortJourney.restore()


# The shell's order (as test_coast_cay_net): the island, the session's ground and spawn points,
# furnish, then the travel keeper. The harness calls this before start().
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


# A host and one client on the coast cay, the journey's last island.
func _on_the_last_island() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	_travel(host).travel(COAST)
	var arrived := func() -> bool:
		for session: CoopSession in pair:
			if _travel(session).island.layout.id != COAST:
				return false
		return true
	assert_true(await wait_until(arrived, TIMEOUT_S), "the coast cay loads on both peers")
	for session: CoopSession in pair:
		assert_true(_travel(session).is_final_crossing(), "leaving the coast cay ends the journey")
	return pair


# The final crossing of `riders` ends on every peer, as the shell hears Crossing.ended. `caught`: the
# cutter rammed it, and every rider is a captive on the host (Crossing.catch_all). The client's flags
# stay as they were: the host's capture state reaches it after the crossing's end.
func _end_final(host: CoopSession, riders: Array[int], caught: bool) -> void:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 40.0
	result.caught = caught
	for peer: int in riders:
		result.riders[peer] = {"health": 80.0, "energy": 60.0, "aboard": true, "dead": false}
		if caught:
			host.body(peer).set_captive(true, null, true)
	for session: CoopSession in net.sessions:
		if is_instance_valid(session):
			_travel(session).crossing_ended(result)


func test_a_rammed_party_is_returned_on_every_peer() -> void:
	var pair := await _on_the_last_island()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var heard: Array[int] = []
	_travel(client).journey_landed.connect(func() -> void: heard.append(1))
	_end_final(host, [1, client_id], true)
	assert_false(client.body(client_id).captive, "the client has not heard its capture yet")
	assert_false(_travel(client).landed, "the client does not land a rammed crossing")
	assert_eq(_travel(client).check(), IslandTravel.Outcome.PLAYING, "it waits for the host's word")
	var returned := func() -> bool: return _travel(host).devuelto and _travel(client).devuelto
	assert_true(await wait_until(returned, TIMEOUT_S), "the run ends as devuelto on both peers")
	await wait_process_frames(3)
	for session: CoopSession in pair:
		assert_false(_travel(session).landed, "no landing")
		assert_eq(_travel(session).check(), IslandTravel.Outcome.OVER, "the run is over")
	assert_eq(heard.size(), 0, "the client never heard a landing")


func test_a_ram_with_a_teammate_free_ashore_lands_the_party() -> void:
	var pair := await _on_the_last_island()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	_end_final(host, [client_id], false)
	await wait_process_frames(3)
	for session: CoopSession in pair:
		assert_false(_travel(session).landed, "the host is still on the island")
	_end_final(host, [1], true)
	var landed := func() -> bool: return _travel(host).landed and _travel(client).landed
	assert_true(await wait_until(landed, TIMEOUT_S), "a teammate free on the far shore: both peers land")
	for session: CoopSession in pair:
		assert_false(_travel(session).devuelto, "no devuelto")
		assert_eq(_travel(session).check(), IslandTravel.Outcome.OVER)
