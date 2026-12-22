extends GutTest
## la-pesquera over ENet on localhost (NetHarness): the host does a client's strike with the spear
## (the hold completes on the host), and the fish reaches the client's own copy of their bag; the
## client's copy of the hand's work does nothing by itself.

const TIMEOUT_S: float = 6.0
const SPEAR: StringName = &"spear"

var net: NetHarness
var tuning: FoodTuning = FoodTuning.standard()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	HandWork.roll = Callable()
	net.teardown()


func test_a_clients_catch_reaches_the_client() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	var on_host := host.body(id)
	var mine := client.body(id)
	for slot: InventorySlot in on_host.inventory.slots:
		slot.clear()
	on_host.inventory.add(SPEAR, 1)
	assert_true(await wait_until(func() -> bool: return mine.inventory.slots[0].item_id == SPEAR, TIMEOUT_S), "the spear reaches the client's bags")
	mine.held_slot = 0
	client.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == 0, TIMEOUT_S), "the host knows it is in the client's hand")
	# The client's player wades in: the harness has no island, so both copies stand on shallows.
	for body: PlayerBody in [on_host, mine]:
		var water := GridTerrain.new()
		water.default_terrain = DataEnums.Terrain.SHALLOWS
		body.terrain = water
	HandWork.roll = func() -> float: return 0.0
	# The client's copy does nothing by itself.
	assert_eq(mine.crafter.hand_work.work(mine), HandWork.Verb.NONE, "a client never fishes by itself")
	assert_eq(mine.inventory.count_id(tuning.cast_item_id), 0)
	assert_eq(on_host.crafter.hand_work.work(on_host), HandWork.Verb.SPEAR, "the host strikes for the client")
	assert_eq(on_host.inventory.count_id(tuning.cast_item_id), 1, "a fish in their bag on the host")
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(tuning.cast_item_id) == 1, TIMEOUT_S), "and in the client's own copy")
	assert_true(await wait_until(func() -> bool: return mine.inventory.slots[0].uses_left == on_host.inventory.slots[0].uses_left, TIMEOUT_S), "the spear's worn use too")
	# lo-que-pico: a strike that misses is said on the client's own screen, not on the host's.
	watch_signals(mine)
	HandWork.roll = func() -> float: return 0.99
	assert_eq(on_host.crafter.hand_work.work(on_host), HandWork.Verb.SPEAR)
	assert_true(await wait_until(func() -> bool: return get_signal_emit_count(mine, "fished") == 1, TIMEOUT_S), "the client hears that it got away")
