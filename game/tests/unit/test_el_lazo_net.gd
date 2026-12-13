extends GutTest
## el-lazo over ENet on localhost (NetHarness): the host sets a client's snare (the hold completes
## on the host), the trap lies on the client's copy too, the dawn's catch reaches the client, and the
## trap taken back returns to the client's bag with the use the catch wore off. The client's copy of
## the hand's work does nothing by itself, and only the host keeps the traps.

const TIMEOUT_S: float = 6.0
const SNARE: StringName = &"snare"
const CRAB: StringName = &"land_crab"
const CRAB_RAW: StringName = &"crab_raw"
const TILE: float = 16.0

var net: NetHarness
var tuning: FoodTuning = FoodTuning.standard()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	TrapKeeper.roll = Callable()
	net.teardown()


func _lying(session: CoopSession, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion() and item.count > 0:
			found.append(item)
	return found


func test_a_clients_snare_and_its_catch_reach_the_client() -> void:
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
	on_host.inventory.add(SNARE, 1, 7)
	assert_true(await wait_until(func() -> bool: return mine.inventory.slots[0].item_id == SNARE, TIMEOUT_S), "the snare reaches the client's bag")
	mine.held_slot = 0
	client.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == 0, TIMEOUT_S), "the host knows it is in the client's hand")
	# The harness has no island, so both copies stand on the beach.
	for body: PlayerBody in [on_host, mine]:
		var sand := GridTerrain.new()
		sand.default_terrain = DataEnums.Terrain.BEACH
		body.terrain = sand
	assert_eq(mine.crafter.hand_work.work(mine), HandWork.Verb.NONE, "a client never sets a trap by itself")
	assert_eq(mine.inventory.count_id(SNARE), 1)
	assert_eq(on_host.crafter.hand_work.work(on_host), HandWork.Verb.SET, "the host sets it for the client")
	assert_eq(on_host.inventory.count_id(SNARE), 0, "out of their bag on the host")
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(SNARE) == 0, TIMEOUT_S), "and on the client")
	var traps: Array[WorldItem] = _lying(host, SNARE)
	assert_eq(traps.size(), 1, "the snare lies on the host")
	var trap: WorldItem = traps[0]
	assert_eq(trap.uses_left, 7)
	assert_true(await wait_until(func() -> bool: return client.pickups.get_node_or_null(NodePath(String(trap.name))) != null, TIMEOUT_S), "and on the client")
	assert_null(client.get_node_or_null(NodePath(TrapKeeper.NODE_NAME)), "only the host keeps the traps")
	var keeper := host.get_node_or_null(NodePath(TrapKeeper.NODE_NAME)) as TrapKeeper
	assert_not_null(keeper)
	keeper.set_physics_process(false)
	var sky := ClimateState.new()
	keeper.climate = sky
	var crab := host.spawn_creature(GameState.content.get_entry(&"creatures", CRAB) as CreatureData, trap.position + Vector2(2.0 * TILE, 0.0))
	crab.set_physics_process(false)
	TrapKeeper.roll = func() -> float: return 0.0
	sky.phase = DataEnums.DayPhase.NIGHT
	for i: int in 122:
		keeper.step(0.5)
	sky.phase = DataEnums.DayPhase.DAWN
	keeper.step(0.5)
	assert_eq(_lying(host, CRAB_RAW).size(), 1, "the dawn's catch on the host")
	assert_true(await wait_until(func() -> bool: return _lying(client, CRAB_RAW).size() == 1, TIMEOUT_S), "and on the client")
	assert_eq(trap.uses_left, 6)
	# The client's player takes the trap back (the host does the take): the worn use comes with it.
	trap.interactable.interacted.emit(on_host)
	assert_eq(on_host.inventory.count_id(SNARE), 1)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(SNARE) == 1 and mine.inventory.slots[0].uses_left == 6, TIMEOUT_S), "back in the client's bag with 6 uses")
	assert_true(await wait_until(func() -> bool: return _lying(client, SNARE).is_empty(), TIMEOUT_S), "gone from the client's ground")
