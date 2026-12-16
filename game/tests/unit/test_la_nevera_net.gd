extends GutTest
## la-nevera over ENet on localhost (NetHarness): the open cooler stands on every client with the
## cooler's kind and look, its count reaches them, so the client's prompt says what the host will do
## ("Meter en la nevera", "Cerrar la nevera", and "Recoger" once it is empty); the closed cooler
## reaches the client who carries it with what is inside, its food turning at half pace in what the
## client is shown; the client's use opens it on the host and leaves the empty cooler (crafting-
## inventory "The cooler", "Freshness inside a bundle", "A structure names its take-down verb").

const TIMEOUT_S: float = 6.0
const FISH: StringName = &"fish_raw"
const COOLER: StringName = &"nevera"
const CLOSED: StringName = &"nevera_cerrada"
const OPEN: StringName = &"nevera_abierta"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _first_open(session: CoopSession) -> JabaAbierta:
	for node: Node in session.entities.get_children():
		if node is JabaAbierta and not node.is_queued_for_deletion():
			return node as JabaAbierta
	return null


func _slot_of(inventory: Inventory, id: StringName) -> int:
	for index: int in inventory.slots.size():
		if inventory.slots[index].item_id == id:
			return index
	return -1


func test_an_open_cooler_and_a_closed_one_reach_the_client() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var recipe := GameState.content.get_entry(&"recipes", OPEN) as RecipeData
	var open := host.spawn_structure(recipe, Vector2(40, 40)) as JabaAbierta
	assert_not_null(open)
	if open == null:
		return
	assert_true(await wait_until(func() -> bool: return _first_open(client) != null, TIMEOUT_S), "it stands on the client's ground too")
	var theirs := _first_open(client)
	assert_eq(theirs.tuning.bundle_item_id, CLOSED, "as the cooler, not the jaba")
	assert_eq(theirs.tuning.max_stacks, 4)
	assert_ne(theirs.art, JabaAbierta.ART, "with the cooler's look")
	var id: int = net.peer_id(client)
	var their_body: PlayerBody = client.body(id)
	var on_host: Inventory = host.body(id).inventory
	var on_client: Inventory = their_body.inventory
	for slot: InventorySlot in on_host.slots:
		slot.clear()
	on_host.add(FISH, 2)
	assert_true(await wait_until(func() -> bool: return on_client.count_id(FISH) == 2, TIMEOUT_S))
	# Empty and empty-handed: the client is offered to pick it up, in the cooler's own word.
	their_body.held_slot = -1
	var take_down := theirs.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_true(take_down.usable_by(their_body))
	assert_eq(take_down.prompt_id_for(their_body), &"pick_up")
	# The fish in hand: put it in.
	their_body.held_slot = _slot_of(on_client, FISH)
	assert_eq(theirs.point_prompt(their_body), &"nevera_put", "the client's prompt says what the host will do")
	host.body(id).held_slot = _slot_of(on_host, FISH)
	host.body(id).global_position = open.global_position
	assert_true(open.put(host.body(id)))
	assert_true(await wait_until(func() -> bool: return theirs.count == 1, TIMEOUT_S), "the count shows")
	their_body.held_slot = -1
	assert_eq(theirs.point_prompt(their_body), &"nevera_close")
	assert_almost_eq(theirs.point_hold(their_body), 1.0, 0.001, "a 1 s hold")
	assert_false(take_down.usable_by(their_body), "not picked up with fish in it")
	# The host closes it for them: it reaches its carrier whole.
	assert_true(open.tie(host.body(id)))
	assert_true(await wait_until(func() -> bool: return on_client.count_id(CLOSED) == 1, TIMEOUT_S), "the closed cooler reaches its carrier")
	var mine: InventorySlot = on_client.slots[_slot_of(on_client, CLOSED)]
	assert_eq(mine.bundle.size(), 1)
	assert_eq(mine.bundle[0].item_id, FISH)
	assert_eq(mine.bundle[0].count, 2)
	assert_eq(on_client.held_food(), &"", "nothing for the gulls")
	assert_true(await wait_until(func() -> bool: return _first_open(client) == null, TIMEOUT_S), "the open cooler left the client's ground")
	# 180 s on the host: the fish inside lose 10% of 900 s, what the client is shown says 90.
	var fish := GameState.content.get_entry(&"items", FISH) as ItemData
	assert_eq(fish.spoil_s, 900.0)
	on_host.spoil(180.0)
	assert_true(await wait_until(func() -> bool:
		var held: int = _slot_of(on_client, CLOSED)
		return held >= 0 and not on_client.slots[held].bundle.is_empty() and on_client.slots[held].bundle[0].spoil_left_s < fish.spoil_s, TIMEOUT_S), "the freshness reaches the client")
	var shown: InventorySlot = on_client.slots[_slot_of(on_client, CLOSED)].bundle[0]
	assert_almost_eq(shown.spoil_left_s, 0.9 * fish.spoil_s, 0.01, "half the pace: 90% left")
	# The client asks to open it; the host does, and the empty cooler is left.
	client.use_item(_slot_of(on_client, CLOSED), 0)
	assert_true(await wait_until(func() -> bool: return on_client.count_id(FISH) == 2 and on_client.count_id(CLOSED) == 0, TIMEOUT_S), "opened by the host on the client's ask")
	assert_eq(on_client.count_id(COOLER), 1, "the empty cooler left")
	assert_eq(on_host.count_id(COOLER), 1)
