extends GutTest
## de-cangrejo over ENet on localhost (NetHarness): a dead client asks to be a crab and walks it, the host
## moves it, every peer and a later joiner draws it, and the thing it carries leaves the ground and comes
## back to it on every peer.

const TIMEOUT_S: float = 6.0
const K := Cangrejos.Ask

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _soon(what: Callable, why: String) -> void:
	assert_true(await wait_until(what, TIMEOUT_S), why)


func test_a_dead_clients_crab_on_every_screen() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	var hosts := Cangrejos.of(host)
	var own := Cangrejos.of(client)
	own.ask(K.COME, CoopSession.HOST_ID)
	await wait_process_frames(10)
	assert_false(hosts.has(id), "the living are refused")
	host.body(id).meters._die(DeathCause.OTHER)
	await _soon(func() -> bool: return net.own_body(client).meters.dead, "dead on its own screen")
	own.ask(K.COME, CoopSession.HOST_ID)
	await _soon(func() -> bool: return own.has(id) and hosts.has(id), "on both screens")
	var from: Vector2 = hosts._crabs[id].at
	for _i: int in 6:
		own.walk(Vector2.RIGHT)
		await wait_seconds(0.1)
	await _soon(func() -> bool: return own.looks[id].target.x > from.x + 16.0, "it walked")
	host.spawn_pickup(&"coco", 1, hosts._crabs[id].at)
	await _soon(func() -> bool: return client.pickups.get_child_count() == 1, "a coconut")
	own.ask(K.CARRY)
	await _soon(func() -> bool: return own.carries(id) and client.pickups.get_child_count() == 0, "on its back, for the client too")
	var late := await net.join()
	assert_not_null(late)
	if late != null:
		await _soon(func() -> bool: return Cangrejos.of(late).carries(id), "a joiner sees it")
	own.ask(K.CARRY)
	await _soon(func() -> bool: return client.pickups.get_child_count() == 1 and not own.carries(id), "and down again")
	own.ask(K.JOKE)
	await _soon(func() -> bool: return own.looks[id].get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) != null, "the joke is heard")
	host.body(id).meters.come_back(30.0, 50.0)
	await _soon(func() -> bool: return not own.has(id) and not hosts.has(id), "a person again: no crab")
