extends GutTest
## caldero and jaba-amarra over ENet on localhost (NetHarness): the pot on a fire and what is in it
## reach every client (crafting-inventory "The pot"), so the client's prompt says what the host
## will do; an open bundle's count reaches every client, and a tied bundle reaches the client who
## carries it with what is inside (crafting-inventory "Sealed bundle").

const TIMEOUT_S: float = 6.0
const FISH: StringName = &"fish_raw"
const JABA: StringName = &"jaba_amarrada"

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


func test_the_pot_on_a_fire_shows_on_the_client() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var fire := host.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, Vector2(40, 40)) as Fire
	assert_not_null(fire)
	assert_true(await wait_until(func() -> bool: return _first(client, Fire) != null, TIMEOUT_S), "the fire stands on the client")
	var theirs := _first(client, Fire) as Fire
	assert_true(await wait_until(func() -> bool: return theirs.lit and theirs.pot != null, TIMEOUT_S))
	assert_false(theirs.pot.mounted)
	fire.pot.mounted = true
	fire.pot.stew = "fish_raw,salt"
	assert_true(await wait_until(func() -> bool: return theirs.pot.mounted and theirs.pot.ids().size() == 2, TIMEOUT_S), "the pot and what is in it show")
	var id: int = net.peer_id(client)
	var their_body: PlayerBody = client.body(id)
	their_body.held_slot = -1
	assert_eq(theirs.pot.point_prompt(their_body), Caldero.PROMPT_COOK, "the client's prompt follows the host's pot")
	assert_eq(theirs.pot.dish_id(), &"sancocho_salao")
	fire.pot.spoiled = true
	assert_true(await wait_until(func() -> bool: return theirs.pot.spoiled, TIMEOUT_S))
	assert_eq(theirs.pot.dish_id(), CalderoTable.standard().bad_dish_id, "and names the same dish")
	# A late joiner gets the pot with the fire.
	var late := await net.join()
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool:
		var seen := _first(late, Fire) as Fire
		return seen != null and seen.pot != null and seen.pot.mounted and seen.pot.ids().size() == 2, TIMEOUT_S), "a late joiner sees the pot")


func test_an_open_bundle_and_a_tied_one_reach_the_client() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var open := host.spawn_structure(GameState.content.get_entry(&"recipes", &"jaba_abierta") as RecipeData, Vector2(40, 40)) as JabaAbierta
	assert_not_null(open)
	assert_true(await wait_until(func() -> bool: return _first(client, JabaAbierta) != null, TIMEOUT_S), "it lies on the client's ground too")
	var theirs := _first(client, JabaAbierta) as JabaAbierta
	var id: int = net.peer_id(client)
	var on_host: Inventory = host.body(id).inventory
	var on_client: Inventory = client.body(id).inventory
	for slot: InventorySlot in on_host.slots:
		slot.clear()
	# The host puts the client's fish on it and ties it for them.
	on_host.add(FISH, 2)
	host.body(id).held_slot = 0
	host.body(id).global_position = open.global_position
	assert_true(open.put(host.body(id)))
	assert_true(await wait_until(func() -> bool: return theirs.count == 1, TIMEOUT_S), "the count shows")
	assert_true(open.tie(host.body(id)))
	assert_true(await wait_until(func() -> bool: return on_client.count_id(JABA) == 1, TIMEOUT_S), "the tied bundle reaches its carrier")
	var mine: InventorySlot = null
	for slot: InventorySlot in on_client.slots:
		if slot.item_id == JABA:
			mine = slot
	assert_eq(mine.bundle.size(), 1)
	assert_eq(mine.bundle[0].item_id, FISH)
	assert_eq(mine.bundle[0].count, 2)
	assert_eq(on_client.held_food(), &"")
	assert_true(await wait_until(func() -> bool: return _first(client, JabaAbierta) == null, TIMEOUT_S), "the open bundle left the client's ground")
	# The client asks to open it; the host does.
	var index: int = on_client.slots.find(mine)
	client.use_item(index, 0)
	assert_true(await wait_until(func() -> bool: return on_client.count_id(FISH) == 2 and on_client.count_id(JABA) == 0, TIMEOUT_S), "opened by the host on the client's ask")
