extends GutTest
## el-cinto (crafting-inventory "Gear that adds slots"): the worn military belt adds two inventory
## slots (its INVENTORY_SLOTS +2), carried it adds none; taking it off is refused while its pockets
## hold what fits nowhere else, and otherwise moves those stacks into the bag; a belt that leaves the
## bag while worn lays what does not fit at the player's feet; a client's inventory follows the
## host's slot count; two belts add two slots, not four. With exactly 1 player, offline.

const BELT: StringName = &"military_belt"


func _inventory() -> Inventory:
	var inventory := Inventory.new()
	autofree(inventory)
	return inventory


func _slot_of(inventory: Inventory, id: StringName) -> int:
	for i: int in inventory.slots.size():
		if inventory.slots[i].item_id == id:
			return i
	return -1


# Fills every empty slot with one distinct light stack (a rock each, by id, as far as items allow).
func _fill(inventory: Inventory) -> void:
	for i: int in inventory.slots.size():
		if inventory.slots[i].is_empty():
			inventory.slots[i].item_id = &"rope"
			inventory.slots[i].count = 1
	inventory.changed.emit()


func test_the_base_strip_is_the_tunings() -> void:
	var inventory := _inventory()
	assert_eq(inventory.slots.size(), inventory.tuning.slot_count)
	assert_eq(inventory.capacity(), 12)


func test_worn_the_belt_adds_two_slots_and_carried_none() -> void:
	var inventory := _inventory()
	inventory.add(BELT, 1)
	assert_eq(inventory.slots.size(), 12, "in the bag it adds nothing")
	assert_true(inventory.wear(_slot_of(inventory, BELT)), "Ponerse")
	assert_eq(inventory.capacity(), 14)
	assert_eq(inventory.slots.size(), 14, "two more pockets")
	assert_true(inventory.slots[12].is_empty() and inventory.slots[13].is_empty())
	assert_true(inventory.wear(_slot_of(inventory, BELT)), "Quitarse with empty pockets")
	assert_eq(inventory.slots.size(), 12)


func test_full_pockets_keep_the_belt_on() -> void:
	var inventory := _inventory()
	inventory.add(BELT, 1)
	var belt: int = _slot_of(inventory, BELT)
	inventory.wear(belt)
	_fill(inventory)
	assert_true(inventory.pockets_full(belt), "fourteen stacks fit in twelve no more")
	assert_false(inventory.wear(belt), "it stays on")
	assert_eq(inventory.slots.size(), 14)
	assert_true(inventory.slots[belt].worn)
	# Two stacks out of the bag: what the pockets hold moves into their places.
	inventory.take_stack(2)
	inventory.take_stack(3)
	assert_false(inventory.pockets_full(belt))
	var pocket_ids: Array[StringName] = [inventory.slots[12].item_id, inventory.slots[13].item_id]
	assert_true(inventory.wear(belt), "now it comes off")
	assert_eq(inventory.slots.size(), 12)
	assert_eq(inventory.count_id(&"rope"), 11, "nothing was lost")
	assert_eq(pocket_ids, [&"rope", &"rope"] as Array[StringName])


func test_a_worn_belt_that_leaves_lays_what_does_not_fit() -> void:
	var inventory := _inventory()
	inventory.add(BELT, 1)
	inventory.wear(_slot_of(inventory, BELT))
	_fill(inventory)
	watch_signals(inventory)
	inventory.take_stack(_slot_of(inventory, BELT))
	assert_eq(inventory.slots.size(), 12)
	assert_signal_emit_count(inventory, "overflowed", 1, "one pocket's stack moved to the belt's own place, the other overflowed")
	assert_eq(inventory.count_id(&"rope"), 12)


func test_two_belts_add_two_slots() -> void:
	var inventory := _inventory()
	inventory.add(BELT, 2)
	inventory.wear(_slot_of(inventory, BELT))
	assert_eq(inventory.capacity(), 14, "one belt at a time round the waist, and each id counts once")


func test_a_client_follows_the_hosts_slot_count() -> void:
	var host := _inventory()
	host.add(BELT, 1)
	host.wear(_slot_of(host, BELT))
	host.slots[13].item_id = &"rope"
	host.slots[13].count = 2
	var client := _inventory()
	client.from_net(host.to_net())
	assert_eq(client.slots.size(), 14)
	assert_eq(client.slots[13].item_id, &"rope")
	assert_true(client.slots[_slot_of(client, BELT)].worn)
	host.slots[13].clear()
	host.wear(_slot_of(host, BELT))
	client.from_net(host.to_net())
	assert_eq(client.slots.size(), 12, "and shrinks with it")
	var huge: Array = []
	for i: int in 40:
		huge.append(["", 0, 0])
	client.from_net(huge)
	assert_eq(client.slots.size(), 12, "a long message grows nothing that is not worn")


func test_the_refusal_says_why() -> void:
	var text := HudText.load_default()
	assert_eq(text.refusal(&"pockets_full", "es"), "Lo que llevas en el cinto no cabe en otro lao.")
	assert_false(text.refusal(&"pockets_full", "en").is_empty())
