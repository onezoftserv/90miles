extends GutTest
## al-bate over ENet on localhost: the host pitches, a client bats it with the attack button, both see it.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(96.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func test_a_client_bats_what_the_host_pitches() -> void:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var cid: int = net.peer_id(client)
	host.body(cid).inventory.add(&"driftwood", 1)
	host.body(CoopSession.HOST_ID).inventory.add(&"coco", 1)
	assert_true(await wait_until(func() -> bool: return client.body(cid).inventory.count_id(&"driftwood") == 1, TIMEOUT_S))
	client.body(cid).held_slot = 0
	client.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return AlBate.of(host).would_pitch(&"coco", host.body(cid)), TIMEOUT_S), "the host knows what is in hand")
	var results: Array[AlBate.Result] = []
	AlBate.of(host).settled.connect(func(_batter: int, result: AlBate.Result) -> void: results.append(result))
	assert_true(await wait_until(func() -> bool: return AlBate.of(client).would_pitch(&"coco", client.body(cid)), TIMEOUT_S), "the client knows what is in hand")
	host.toss_item(0, cid)
	var flying := func() -> bool: return client.get_children().any(func(node: Node) -> bool: return node is BallFly)
	assert_true(await wait_until(flying, TIMEOUT_S), "the batter sees it come")
	assert_eq(host.body(CoopSession.HOST_ID).inventory.count_id(&"coco"), 0, "out of the pitcher's hands")
	await wait_seconds(AlBateTuning.standard().pitch_s)
	client.attack()
	assert_true(await wait_until(func() -> bool: return not results.is_empty(), TIMEOUT_S))
	assert_has([AlBate.Result.FOUL, AlBate.Result.HIT, AlBate.Result.HOMER], results[0], "about on time")
	var down := func() -> bool: return client.pickups.get_child_count() == 1 or host.body(CoopSession.HOST_ID).inventory.count_id(&"coco") == 1
	assert_true(await wait_until(down, TIMEOUT_S), "it comes down on every screen")


func test_a_client_reads_who_has_a_stick() -> void:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var yuni := host.body(CoopSession.HOST_ID)
	yuni.inventory.add(&"driftwood", 1)
	yuni.held_slot = 0
	var seen := func() -> bool: return AlBate.of(client).would_pitch(&"coco", client.body(CoopSession.HOST_ID))
	assert_true(await wait_until(seen, TIMEOUT_S), "so their line says what the throw will be")
	var late := await net.join()
	assert_true(await wait_until(func() -> bool: return AlBate.of(late).would_pitch(&"coco", late.body(CoopSession.HOST_ID)), TIMEOUT_S), "a newcomer too")
	yuni.held_slot = -1
	assert_true(await wait_until(func() -> bool: return not seen.call(), TIMEOUT_S), "put away")
