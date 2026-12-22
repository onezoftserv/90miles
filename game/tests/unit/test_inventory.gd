extends GutTest
## crafting-inventory "Inventory": 12 slots, weight limit 30, stacking, per-slot tool uses.

var inventory: Inventory


func before_each() -> void:
	inventory = Inventory.new()
	add_child_autofree(inventory)


func test_pick_up_a_coconut_into_an_empty_slot() -> void:
	assert_eq(inventory.add(&"coco", 1), 1)
	assert_eq(inventory.slots[0].item_id, &"coco")
	assert_eq(inventory.slots[0].count, 1)
	assert_almost_eq(inventory.weight(), 0.5, 0.001)


func test_stack_then_next_slot() -> void:
	assert_eq(inventory.add(&"coco", 6), 6)
	assert_eq(inventory.slots[0].count, 5)
	assert_eq(inventory.slots[1].count, 1)


func test_twelve_slots_full_refuses() -> void:
	for i: int in 12:
		assert_eq(inventory.add(&"knife", 1), 1)
	assert_eq(inventory.add(&"knife", 1), 0)


func test_weight_limit_30() -> void:
	assert_eq(inventory.add(&"driftwood", 15), 15)
	assert_almost_eq(inventory.weight(), 30.0, 0.001)
	assert_eq(inventory.add(&"driftwood", 1), 0, "the 16th would pass 30")


func test_tools_do_not_stack_and_keep_uses() -> void:
	inventory.add(&"knife", 2)
	inventory.spend_use(0)
	assert_eq(inventory.slots[0].uses_left, 39)
	assert_eq(inventory.slots[1].uses_left, 40)


func test_spend_last_use_removes_and_adds_remainder() -> void:
	var conch := ItemData.new()
	conch.id = &"conch_fixture"
	conch.durability = 1
	conch.remainder_item_id = &"knife"
	inventory.register(conch)
	inventory.add(&"conch_fixture", 1)
	inventory.spend_use(0)
	assert_eq(inventory.count_id(&"conch_fixture"), 0)
	assert_eq(inventory.slots[0].item_id, &"knife")


## sin-cuenta (crafting-inventory "Tools that never wear out"): spending a use of an item with no
## use counter changes nothing, so its slot never counts below zero.
func test_spending_a_tool_with_no_counter_leaves_it_whole() -> void:
	var flint := ItemData.new()
	flint.id = &"flint_fixture"
	flint.durability = 0
	inventory.register(flint)
	inventory.add(&"flint_fixture", 1)
	var before: int = inventory.slots[0].uses_left
	inventory.spend_use(0)
	inventory.spend_use(0)
	assert_eq(inventory.count_id(&"flint_fixture"), 1, "still carried")
	assert_eq(inventory.slots[0].uses_left, before, "no use counted off")
	assert_true(inventory.slots[0].uses_left >= 0, "never below zero")


func test_remove_and_net_round_trip() -> void:
	inventory.add(&"driftwood", 4)
	assert_true(inventory.remove_id(&"driftwood", 3))
	assert_false(inventory.remove_id(&"driftwood", 3), "only one left")
	var copy := Inventory.new()
	add_child_autofree(copy)
	copy.from_net(inventory.to_net())
	assert_eq(copy.count_id(&"driftwood"), 1)
	assert_eq(copy.to_net(), inventory.to_net())


# remainder-drop: a remainder with nowhere to go is reported, never lost without a word.
func test_a_remainder_that_does_not_fit_is_reported() -> void:
	inventory.add(&"canned_food", 2)
	for i: int in 11:
		inventory.add(&"knife", 1)
	watch_signals(inventory)
	inventory.spend_use(0)
	assert_eq(inventory.slots[0].count, 1, "one can is left in its slot")
	assert_eq(inventory.count_id(&"caldero"), 0, "no slot for the empty can")
	assert_signal_emitted_with_parameters(inventory, "overflowed", [&"caldero", 1, -1, -1.0])


func test_a_remainder_that_fits_is_not_reported() -> void:
	inventory.add(&"canned_food", 1)
	watch_signals(inventory)
	inventory.spend_use(0)
	assert_eq(inventory.count_id(&"caldero"), 1)
	assert_signal_not_emitted(inventory, "overflowed")
