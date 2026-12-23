extends GutTest
## ahi-te-va over ENet on localhost: a client throws to the host's player and back, and both see it.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(96.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func test_a_throw_there_and_back() -> void:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	var cid: int = net.peer_id(client)
	var gap: float = host.body(cid).global_position.distance_to(host.body(CoopSession.HOST_ID).global_position)
	assert_between(gap, 25.0, 96.0, "a few tiles apart")
	watch_signals(client)
	watch_signals(host)
	host.body(cid).inventory.add(&"coco", 2)
	client.toss_item(0, CoopSession.HOST_ID)
	var there := func() -> bool: return host.body(CoopSession.HOST_ID).inventory.count_id(&"coco") == 1
	assert_true(await wait_until(there, TIMEOUT_S), "the host catches it")
	var seen := func() -> bool: return get_signal_emit_count(client, "item_tossed") == 1
	assert_true(await wait_until(seen, TIMEOUT_S), "the client is told")
	assert_signal_emitted_with_parameters(client, "item_tossed", [cid, CoopSession.HOST_ID, &"coco", true])
	host.body(cid).rest_state = 1
	host.toss_item(0, cid)
	var lies := func() -> bool: return client.pickups.get_child_count() == 1
	assert_true(await wait_until(lies, TIMEOUT_S), "asleep, it lands beside the client, on the client's screen too")
	assert_eq(host.body(CoopSession.HOST_ID).inventory.count_id(&"coco"), 0)
	assert_eq(host.body(cid).inventory.count_id(&"coco"), 1)
