extends GutTest
## suelta-algo over ENet on localhost: a client sets its stack down through the host, every peer sees it lie,
## knows the weight of a tied bundle, and the host's player takes it.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func test_a_client_sets_a_bundle_down_and_the_host_takes_it() -> void:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join(flat)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var cid: int = net.peer_id(client)
	var rope := InventorySlot.new()
	rope.item_id = &"rope"
	rope.count = 2
	host.body(cid).inventory.add_bundle(JabaTuning.standard().bundle_item_id, [rope] as Array[InventorySlot])
	assert_true(await wait_until(func() -> bool: return not net.own_body(client).inventory.slots[0].is_empty(), TIMEOUT_S))
	client.set_down_item(5)
	client.set_down_item(0)
	assert_true(await wait_until(func() -> bool: return client.pickups.get_child_count() == 1, TIMEOUT_S), "the client sees it lie; an empty slot lays nothing")
	var seen := client.pickups.get_child(0) as WorldItem
	assert_true(seen.set_down)
	assert_gt(seen.heft, 0.0, "a client knows what the bundle weighs")
	assert_true(await wait_until(func() -> bool: return net.own_body(client).inventory.weight() == 0.0, TIMEOUT_S))
	(host.pickups.get_child(0) as WorldItem).interactable.interacted.emit(host.body(CoopSession.HOST_ID))
	assert_eq(host.body(CoopSession.HOST_ID).inventory.slots[0].bundle.size(), 1)
	assert_true(await wait_until(func() -> bool: return client.pickups.get_child_count() == 0, TIMEOUT_S))
