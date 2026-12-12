extends GutTest
## el-acta (guardacostas-stealth "A second capture on one visit", "Capture on every peer") over ENet
## on localhost (NetHarness): a host and a client caught together on the visit a capture began are set
## down on that island's landing cells on both peers, the island as it was on both, the scene over on
## both, and a crossing's landing closes the acta for both.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const COAST: StringName = &"coast_cay"
const SANDBAR: StringName = &"sandbar"

var net: NetHarness
var patrol: PatrolData


func before_each() -> void:
	net = NetHarness.new(self)
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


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
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]


# Both players caught: the whole party; the scene plays to its end on the host.
func _catch_all(host: CoopSession, client: CoopSession) -> void:
	var keeper := CaptureScene.of(host)
	for peer_id: int in host.peer_ids():
		CaptureRules.capture(host.body(peer_id), host.body(peer_id), patrol)
	keeper.on_captured(host.body(CoopSession.HOST_ID), null)
	assert_true(await wait_until(func() -> bool: return keeper.playing and CaptureScene.of(client).playing, TIMEOUT_S), "the scene plays on both")
	while keeper.playing:
		keeper.skip()
		await wait_process_frames(1)
	assert_true(await wait_until(func() -> bool: return not CaptureScene.of(client).playing, TIMEOUT_S), "and ends on both")


func test_a_second_capture_on_the_visit_sets_both_players_down_on_both_peers() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var id: int = net.peer_id(client)
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _travel(client).island.layout.id == COAST, TIMEOUT_S))
	await _catch_all(host, client)
	assert_true(await wait_until(func() -> bool: return _travel(client).island.layout.id == SANDBAR, TIMEOUT_S), "sent back to the sandbar")
	assert_true(host.run_record.has_flag(CaptureScene.ACTA_FLAG), "the host keeps the visit's acta")
	var host_island: SandbarIsland = _travel(host).island
	var client_island: SandbarIsland = _travel(client).island
	# Both walk off the landing before the squad comes back for them.
	for session: CoopSession in [host, client]:
		session.body(CoopSession.HOST_ID).global_position += Vector2(48.0, 16.0)
		session.body(id).global_position += Vector2(48.0, 16.0)
	var lines: Array[StringName] = []
	CaptureScene.of(client).line_changed.connect(func() -> void: lines.append(CaptureScene.of(client).current_line_id))
	await _catch_all(host, client)
	assert_true(lines.has(&"captura_aqui_plural"), "two players: the plural, on the client too")
	assert_true(lines.has(&"captura_aqui_acta"))
	await wait_process_frames(3)
	assert_same(_travel(host).island, host_island, "no new island on the host")
	assert_same(_travel(client).island, client_island, "nor on the client")
	var cells: Array[Vector2i] = host_island.built.landing_cells()
	var spots: Dictionary[int, Vector2] = IslandArrival.landing_positions(host_island.built, host.peer_ids())
	# A client hears the freed flags with the players' next state (PlayerNet's capture code), which can
	# come a sync after the scene's end, so wait for it rather than count frames.
	assert_true(await wait_until(func() -> bool:
		for session: CoopSession in [host, client]:
			for peer_id: int in [CoopSession.HOST_ID, id]:
				if session.body(peer_id).left_island or session.body(peer_id).captive:
					return false
		return true, TIMEOUT_S), "both players in play and free on both peers")
	assert_true(cells.size() >= 1)
	assert_true(await wait_until(func() -> bool:
		return host.body(id).global_position.distance_to(spots[id]) < 1.0 and client.body(id).global_position.distance_to(spots[id]) < 1.0, TIMEOUT_S), "the client's player stands on its landing cell on both peers")
	assert_true(await wait_until(func() -> bool:
		return client.body(CoopSession.HOST_ID).global_position.distance_to(spots[CoopSession.HOST_ID]) < 1.0, TIMEOUT_S), "and the host's player on its own, seen from the client")
	assert_eq(_travel(host).check(), IslandTravel.Outcome.PLAYING)
	# A crossing's landing closes the acta.
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _travel(client).island.layout.id == COAST, TIMEOUT_S))
	assert_false(host.run_record.has_flag(CaptureScene.ACTA_FLAG))
