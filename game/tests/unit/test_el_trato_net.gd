extends GutTest
## el-trato with a host and a client over ENet on localhost (NetHarness): both players caught together on
## the sandbar, neither with a plea, the client's player carrying Caridad's letter. The host plays the
## favour; both peers show the same lines in the plural, the carrier's line is said by the client's
## player on both peers, the party lands on island 2 with the letter still the client's, and
## `captura_trato` reaches the client.

const LETTER: StringName = &"carta_de_caridad"
const FLAG: StringName = &"captura_trato"
const TIMEOUT_S: float = 8.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()
	NetManager.leave()


func _setup(session: CoopSession) -> void:
	var island := (load("res://scenes/levels/sandbar_island.tscn") as PackedScene).instantiate() as SandbarIsland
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


func test_the_clients_carrier_answers_and_every_peer_sees_the_favour() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var client_id: int = net.peer_id(client)
	var host_player: PlayerBody = host.body(CoopSession.HOST_ID)
	var carrier: PlayerBody = host.body(client_id)
	carrier.inventory.add(LETTER, 1)
	var capture := CaptureScene.of(host)
	var on_client := CaptureScene.of(client)
	var host_lines: Array[StringName] = []
	var client_lines: Array[StringName] = []
	capture.line_changed.connect(func() -> void: host_lines.append(capture.current_line_id))
	on_client.line_changed.connect(func() -> void: client_lines.append(on_client.current_line_id))
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	CaptureRules.capture(host_player, host_player, patrol)
	CaptureRules.capture(carrier, carrier, patrol)
	capture.on_captured(carrier, null)
	assert_true(await wait_until(func() -> bool: return capture.playing, TIMEOUT_S), "the scene plays")
	# The host walks the scene to the carrier's line.
	var guard: int = 0
	while capture.playing and capture.current_line_id != &"captura_trato_carta_plural" and guard < 40:
		capture.skip()
		guard += 1
	assert_eq(capture.current_line_id, &"captura_trato_carta_plural", "the carrier's line, in the plural")
	assert_eq(capture.current_speaker_peer, client_id, "said by the client's player")
	assert_true(await wait_until(func() -> bool: return on_client.current_line_id == &"captura_trato_carta_plural", TIMEOUT_S), "the client shows it")
	assert_eq(on_client.current_speaker_peer, client_id, "by its own player")
	guard = 0
	while capture.playing and guard < 40:
		capture.skip()
		guard += 1
	assert_true(await wait_until(func() -> bool: return _travel(client).history.current_index() == 2, TIMEOUT_S), "let go to island 2, on the client too")
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(FLAG), TIMEOUT_S), "the client knows the favour is spent")
	assert_true(host.run_record.has_flag(FLAG))
	assert_true(await wait_until(func() -> bool: return client_lines.size() == host_lines.size(), TIMEOUT_S), "every line reached the client")
	assert_eq(client_lines, host_lines, "the same lines on both peers")
	assert_true(host_lines.has(&"captura_trato_plural"), "he answers the party")
	assert_true(host_lines.has(&"captura_trato_acta"))
	assert_false(host_lines.has(&"captura_trato_singular"), "never the singular for two")
	assert_eq(host.body(client_id).inventory.count_id(LETTER), 1, "the letter is still the carrier's")
	var own: PlayerBody = client.body(client_id)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(LETTER) == 1, TIMEOUT_S), "and the client sees it in its own pack")
