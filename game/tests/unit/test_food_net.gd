extends GutTest
## salpreso, la-nasa and enredado over ENet on localhost (NetHarness): the host's freshness of each
## stack reaches the client that carries it (crafting-inventory "Spoilage"), a trap's and a rack's
## state reach every client (crafting-inventory "Trap", "Drying rack"), and so does a tangled
## creature (creatures-ai "Tangled").

const TIMEOUT_S: float = 6.0
const FISH: StringName = &"fish_raw"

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


func test_the_hosts_freshness_reaches_the_client_who_carries_it() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	var fish := GameState.content.get_entry(&"items", FISH) as ItemData
	var on_host: Inventory = host.body(id).inventory
	var on_client: Inventory = client.body(id).inventory
	for slot: InventorySlot in on_host.slots:
		slot.clear()
	on_host.add(FISH, 2)
	assert_true(await wait_until(func() -> bool: return on_client.count_id(FISH) == 2, TIMEOUT_S))
	var mine: InventorySlot = null
	for slot: InventorySlot in on_client.slots:
		if slot.item_id == FISH:
			mine = slot
	assert_eq(Spoilage.state(fish, mine), Spoilage.State.FRESH)
	on_host.spoil(fish.spoil_s * 0.8)
	assert_true(await wait_until(func() -> bool:
		for slot: InventorySlot in on_client.slots:
			if slot.item_id == FISH and Spoilage.state(fish, slot) == Spoilage.State.PASADO:
				return true
		return false, TIMEOUT_S), "pasado on the client")
	on_host.spoil(fish.spoil_s)
	assert_true(await wait_until(func() -> bool:
		for slot: InventorySlot in on_client.slots:
			if slot.item_id == FISH and Spoilage.state(fish, slot) == Spoilage.State.PODRIDO:
				return true
		return false, TIMEOUT_S), "podrido on the client")


func test_a_trap_a_rack_and_a_tangled_crab_show_on_the_client() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var trap := host.spawn_structure(GameState.content.get_entry(&"recipes", &"nasa") as RecipeData, Vector2(40, 40)) as Nasa
	var rack := host.spawn_structure(GameState.content.get_entry(&"recipes", &"tendedero") as RecipeData, Vector2(80, 40)) as Tendedero
	assert_not_null(trap)
	assert_not_null(rack)
	assert_true(await wait_until(func() -> bool: return _first(client, Nasa) != null and _first(client, Tendedero) != null, TIMEOUT_S), "both stand on the client")
	var their_trap := _first(client, Nasa) as Nasa
	var their_rack := _first(client, Tendedero) as Tendedero
	trap.catch_id = &"lobster"
	trap.catch_count = 2
	trap.state = Nasa.State.FULL
	rack.item_id = FISH
	rack.count = 3
	rack.dried = true
	assert_true(await wait_until(func() -> bool: return their_trap.state == Nasa.State.FULL and their_trap.catch_count == 2 and their_trap.catch_id == &"lobster", TIMEOUT_S), "the catch shows")
	assert_true(await wait_until(func() -> bool: return their_rack.count == 3 and their_rack.dried and their_rack.item_id == FISH, TIMEOUT_S), "the dried fish shows")
	assert_eq(their_trap.point_prompt(client.body(net.peer_id(client))), Nasa.PROMPT_TAKE, "the client's prompt follows the host's state")
	var crab := host.spawn_creature(GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData, Vector2(120, 40))
	assert_true(await wait_until(func() -> bool: return _first(client, Creature) != null, TIMEOUT_S))
	var their_crab := _first(client, Creature) as Creature
	assert_false(their_crab.tangled)
	crab.tangled_s = 8.0
	assert_true(await wait_until(func() -> bool: return their_crab.tangled, TIMEOUT_S), "the net shows over it on the client")
