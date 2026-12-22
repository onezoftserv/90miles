extends GutTest
## dicho-a-tiempo with a host and a client over ENet on localhost: a bird robs the client's player on
## the host, and only that client is told what was taken and by whom.

var net: NetHarness


func before_each() -> void:
	WeatherManager.stop()


func after_each() -> void:
	if net != null:
		net.teardown()
	NetManager.leave()


func test_the_client_robbed_is_told_and_nobody_else() -> void:
	net = NetHarness.new(self)
	var host := net.add_host()
	var papo := await net.join()
	assert_not_null(papo)
	if papo == null:
		return
	var peer: int = papo.multiplayer.get_unique_id()
	assert_true(await net.settle())
	var told: Array = []
	papo.body(peer).robbed.connect(func(item: StringName, thief: StringName) -> void: told.append([item, thief]))
	var others: Array = []
	host.body(1).robbed.connect(func(item: StringName, thief: StringName) -> void: others.append([item, thief]))
	papo.body(1).robbed.connect(func(item: StringName, thief: StringName) -> void: others.append([item, thief]))
	host.body(peer).inventory.add(&"coco", 1)
	assert_eq(CreatureWorld.new().take_held(host.body(peer), &"seagull"), &"coco")
	assert_true(await wait_until(func() -> bool: return not told.is_empty(), 5.0), "the client hears it")
	assert_eq(told, [[&"coco", &"seagull"]])
	assert_eq(others, [], "nobody else does")
