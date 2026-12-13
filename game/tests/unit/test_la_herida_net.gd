extends GutTest
## la-herida over ENet on localhost (NetHarness): a client's bottle cut, swung by the host for that
## client's player, bleeds the creature on the host, and the client sees it drip while the cut runs
## and stop when it ends, from the synced bit alone.

const TIMEOUT_S: float = 6.0
const BOTTLE: StringName = &"broken_bottle"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _first(session: CoopSession, kind: Variant) -> Node:
	for node: Node in session.entities.get_children():
		if is_instance_of(node, kind) and not node.is_queued_for_deletion():
			return node
	return null


func test_a_clients_cut_drips_on_the_client_while_it_runs() -> void:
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
	on_host.inventory.add(BOTTLE, 1)
	assert_true(await wait_until(func() -> bool: return mine.inventory.slots[0].item_id == BOTTLE, TIMEOUT_S), "the bottle reaches the client's bags")
	mine.held_slot = 0
	client.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == 0, TIMEOUT_S), "the host knows it is in the client's hand")
	var data := GameState.content.get_entry(&"creatures", &"morena") as CreatureData
	var moray := host.spawn_creature(data, host.to_local(on_host.global_position) + Vector2(12, 0))
	moray.set_physics_process(false)
	moray.brain.chase_target = on_host
	assert_true(await wait_until(func() -> bool: return _first(client, Creature) != null, TIMEOUT_S))
	var their_moray := _first(client, Creature) as Creature
	var their_drops := their_moray.get_node(NodePath(BleedDrops.NODE_NAME)) as BleedDrops
	assert_false(their_moray.bleeding)
	client.attack()
	assert_true(await wait_until(func() -> bool: return moray.bleeding, TIMEOUT_S), "the host cut it for the client")
	assert_almost_eq(moray.health_left, 12.0, 0.001, "8 from the blow")
	assert_true(await wait_until(func() -> bool: return their_moray.bleeding and their_drops.dripping(), TIMEOUT_S), "the client sees it drip")
	assert_almost_eq(their_moray.bleed_left_s, 0.0, 0.0001, "the client keeps no clock of its own: only the bit")
	moray.bleed(10.0)
	assert_false(moray.bleeding, "the cut ran out on the host")
	assert_almost_eq(moray.health_left, 2.0, 0.001)
	assert_true(await wait_until(func() -> bool: return not their_moray.bleeding and not their_drops.dripping(), TIMEOUT_S), "and the drip stops on the client")
