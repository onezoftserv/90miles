extends GutTest
## nadie-miraba (crafting-inventory "Inventory", "Sealed bundle", "Gear that adds slots", "Spoilage"):
## the rules of the bag that no other test asked for: what a stack keeps when it changes hands, what is
## left out of a count, and that every change is told once it is done. With exactly 1 player, offline.

const STACKS: StringName = &"grain_fixture"
const FOOD: StringName = &"food_fixture"
const TOOL: StringName = &"tool_fixture"
const POUCH: StringName = &"pouch_fixture"
const SACK: StringName = &"sack_fixture"

var bag: Inventory


func before_each() -> void:
	bag = _new_bag()


func _new_bag() -> Inventory:
	var made := Inventory.new()
	add_child_autofree(made)
	var grain := _item(STACKS)
	grain.stack_size = 5
	made.register(grain)
	var food := _item(FOOD)
	food.stack_size = 2
	food.spoil_s = 100.0
	food.tags = [DataEnums.ItemTag.FOOD]
	made.register(food)
	var tool := _item(TOOL)
	tool.durability = 10
	made.register(tool)
	var pouch := _item(POUCH)
	pouch.equip_slot = ItemData.EquipSlot.HEAD
	pouch.modifiers = [_modifier(ModifierData.Stat.INVENTORY_SLOTS, 1.0), _modifier(ModifierData.Stat.WALK_SPEED, 1.0)]
	made.register(pouch)
	var sack := _item(SACK)
	sack.durability = 3
	made.register(sack)
	return made


func _item(id: StringName) -> ItemData:
	var item := ItemData.new()
	item.id = id
	item.weight = 0.1
	return item


func _modifier(stat: ModifierData.Stat, value: float) -> ModifierData:
	var modifier := ModifierData.new()
	modifier.stat = stat
	modifier.op = ModifierData.Op.ADD
	modifier.value = value
	return modifier


func _tied(id: StringName, count: int, uses: int = 0) -> Array[InventorySlot]:
	var inner := InventorySlot.new()
	inner.item_id = id
	inner.count = count
	inner.uses_left = uses
	return [inner]


func _slot_of(id: StringName, from: Inventory = bag) -> int:
	for i: int in from.slots.size():
		if from.slots[i].item_id == id:
			return i
	return -1


func test_a_jaba_turns_its_food_at_the_pace_its_data_says() -> void:
	var kind: JabaTuning = JabaTuning.standard()
	var before: float = kind.spoil_factor
	kind.spoil_factor = 0.25
	var made: Inventory = _new_bag()
	kind.spoil_factor = before
	assert_eq(made.bundle_pace(&"jaba_llena"), 0.25)


func test_only_a_pocket_adds_a_slot_and_two_alike_add_it_once() -> void:
	bag.add(POUCH, 2)
	assert_eq(bag.capacity(), 12, "carried, it adds nothing")
	bag.slots[0].worn = true
	bag.slots[1].worn = true
	assert_eq(bag.capacity(), 13, "one for its pocket, none for its other modifier, none for the second")


func test_a_pocket_that_goes_leaves_the_bundle_and_drops_a_loose_stack() -> void:
	bag.add(POUCH, 1)
	bag.wear(0)
	for i: int in 9:
		bag.add(TOOL, 1)
	bag.add(STACKS, 1)
	assert_true(bag.add_bundle(SACK, _tied(STACKS, 1)))
	assert_true(bag.add_bundle(SACK, _tied(STACKS, 3)), "the pocket holds a sealed bundle")
	assert_eq(bag.slots.size(), 13)
	watch_signals(bag)
	# Whatever takes the pouch off without asking (a loss), with no empty slot to move to.
	bag.slots[0].worn = false
	bag.changed.emit()
	assert_eq(bag.slots.size(), 12)
	assert_signal_emit_count(bag, "overflowed", 1)
	assert_eq(get_signal_parameters(bag, "overflowed")[0], STACKS, "the loose stack goes, no bundle")
	assert_eq(bag.slots[10].item_id, SACK)
	assert_eq(bag.slots[10].bundle[0].count, 3, "with what it holds")
	assert_eq(bag.slots[11].bundle[0].count, 1, "and the other bundle stays")
	assert_signal_emit_count(bag, "changed", 2, "told again once the slots are what they are")


func test_every_change_is_told() -> void:
	var other: Inventory = _new_bag()
	watch_signals(bag)
	var told: Array[int] = [0]
	var next: Callable = func(what: String) -> void:
		var now: int = get_signal_emit_count(bag, "changed")
		assert_gt(now, told[0], what)
		told[0] = now
	bag.add_bundle(SACK, _tied(STACKS, 1))
	next.call("a bundle picked up")
	bag.hand_unit(0, other)
	next.call("a bundle handed over")
	bag.add_bundle(SACK, _tied(STACKS, 1))
	next.call("a second bundle")
	bag.take_whole(0)
	next.call("a bundle laid down")
	bag.add(FOOD, 1)
	next.call("food")
	bag.take_tag(DataEnums.ItemTag.FOOD, 1)
	next.call("food taken")
	bag.add(TOOL, 1)
	next.call("a tool")
	bag.spend_use(0)
	next.call("one use")
	bag.slots[0].uses_left = 1
	bag.spend_use(0)
	next.call("the last use")
	bag.add(POUCH, 1)
	next.call("a pouch")
	bag.wear(_slot_of(POUCH))
	next.call("the pouch worn")


func test_opening_a_bundle_where_nothing_fits_or_all_does_is_told() -> void:
	bag.add_bundle(SACK, _tied(STACKS, 2))
	var last: Array[bool] = [false]
	bag.changed.connect(func() -> void: last[0] = bag.slots[0].item_id == SACK)
	bag.open_bundle(0)
	assert_eq(bag.count_id(STACKS), 2)
	assert_false(last[0], "the last word is said with the empty sack already gone")


func test_a_bundle_arrives_with_the_uses_of_its_sack() -> void:
	bag.add_bundle(SACK, _tied(STACKS, 1))
	assert_eq(bag.slots[0].uses_left, 3)


func test_what_would_come_out_of_a_bundle_is_asked_with_the_bag_s_own_numbers() -> void:
	var small: CraftingTuning = bag.tuning.duplicate() as CraftingTuning
	small.weight_limit = 1.0
	# 0.1 for the sack and 0.6 inside: with 0.3 loose the bag is at its limit, and opening it moves nothing over.
	bag.tuning = small
	bag.add(STACKS, 3)
	assert_true(bag.add_bundle(SACK, _tied(STACKS, 6)))
	small.weight_limit = 0.6
	var nodes: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var orphans: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var would: int = bag.bundle_room(_slot_of(SACK))
	assert_eq(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), nodes)
	assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), orphans, "asking leaves nothing behind")
	assert_eq(would, 2)
	assert_eq(bag.open_bundle(_slot_of(SACK)), would, "and opening it gives just that")


func test_what_would_come_out_is_asked_of_the_bag_s_own_catalog() -> void:
	var own := ContentCatalog.new()
	var fruit := _item(&"only_here")
	own._cache["items/only_here"] = fruit
	bag.catalog = own
	bag.add_bundle(SACK, _tied(&"only_here", 2))
	assert_eq(bag.bundle_room(0), 2)


func test_a_bundle_laid_down_keeps_what_is_tied_up_in_it() -> void:
	bag.add_bundle(SACK, _tied(STACKS, 4))
	var laid: InventorySlot = bag.take_whole(0)
	assert_eq(laid.bundle.size(), 1)
	assert_eq(laid.bundle[0].count, 4)
	assert_true(bag.slots[0].is_empty())


func test_rotten_food_is_no_food_for_whoever_asks_for_good_food() -> void:
	bag.add(FOOD, 2, -1, 0.0)
	bag.add(FOOD, 1, -1, 90.0)
	assert_eq(bag.count_id(FOOD), 3)
	assert_eq(bag.count_id(FOOD, true), 1)
	assert_eq(bag.count_tag(DataEnums.ItemTag.FOOD), 3)
	assert_eq(bag.count_tag(DataEnums.ItemTag.FOOD, true), 1)
	assert_eq(bag.take_tag(DataEnums.ItemTag.FOOD, 3, true).size(), 1, "the rotten stack stays")
	assert_eq(bag.count_id(FOOD), 2)
	assert_eq(bag.take_tag(DataEnums.ItemTag.FOOD, 1).size(), 1, "and goes when anything will do")


func test_a_price_paid_from_several_stacks_takes_no_more_than_the_price() -> void:
	bag.add(STACKS, 15)
	assert_true(bag.remove_id(STACKS, 7))
	assert_eq(bag.count_id(STACKS), 8)


func test_taking_by_kind_takes_no_more_than_asked_and_leaves_clean_slots() -> void:
	bag.add(FOOD, 6)
	assert_eq(bag.take_tag(DataEnums.ItemTag.FOOD, 3), [FOOD, FOOD, FOOD] as Array[StringName])
	assert_eq(bag.count_id(FOOD), 3)
	assert_true(bag.slots[0].is_empty(), "a stack that ends leaves its slot free")
	assert_false(bag.slots[1].is_empty())


func test_the_guard_takes_the_fire_and_leaves_the_keepsake() -> void:
	var lighter := _item(&"lighter_fixture")
	lighter.capabilities = [DataEnums.Capability.LIGHT_FIRE]
	bag.register(lighter)
	var keepsake := _item(&"keepsake_fixture")
	keepsake.capabilities = [DataEnums.Capability.LIGHT_FIRE]
	keepsake.tags = [DataEnums.ItemTag.KEEPSAKE]
	bag.register(keepsake)
	bag.add(&"lighter_fixture", 1)
	bag.add(&"keepsake_fixture", 1)
	bag.add_bundle(SACK, _tied(&"lighter_fixture", 2))
	bag.add_bundle(SACK, _tied(&"keepsake_fixture", 1))
	var taken: Array[StringName] = bag.take_capability(DataEnums.Capability.LIGHT_FIRE, DataEnums.ItemTag.KEEPSAKE)
	assert_eq(taken.size(), 3)
	assert_eq(bag.count_id(&"keepsake_fixture"), 1)
	assert_eq(bag.count_id(SACK), 1, "a sack emptied goes with what it held, and the other stays")
	assert_eq(bag.slots[_slot_of(SACK)].bundle[0].item_id, &"keepsake_fixture")


func test_only_gear_that_is_worn_is_held_on_by_full_pockets() -> void:
	bag.add(POUCH, 2)
	bag.wear(0)
	for i: int in 11:
		bag.add(TOOL, 1)
	assert_true(bag.pockets_full(0))
	assert_false(bag.pockets_full(1), "the one in the bag has nothing in its pockets")


func test_the_next_of_a_stack_starts_with_all_its_uses() -> void:
	var can := _item(&"can_fixture")
	can.durability = 1
	can.stack_size = 3
	bag.register(can)
	bag.add(&"can_fixture", 2)
	bag.spend_use(0)
	assert_eq(bag.slots[0].count, 1)
	assert_eq(bag.slots[0].uses_left, 1)


func test_a_friend_s_screen_follows_the_slots_of_the_host() -> void:
	bag.add(POUCH, 1)
	bag.wear(0)
	var screen: Inventory = _new_bag()
	screen.from_net(bag.to_net())
	assert_eq(screen.slots.size(), 13)
	bag.wear(0)
	screen.from_net(bag.to_net())
	assert_eq(screen.slots.size(), 12, "and gives the pocket back")


func test_an_entry_of_none_is_an_empty_slot() -> void:
	bag.from_net([[String(TOOL), 0, 5], [String(FOOD), 1, 0, 40], [String(STACKS), 2, 0]])
	assert_true(bag.slots[0].is_empty())
	assert_almost_eq(bag.slots[1].spoil_left_s, 40.0, 0.001)
	assert_eq(bag.slots[2].spoil_left_s, 0.0)


func test_the_gull_sees_the_first_food_past_an_empty_slot() -> void:
	bag.add(TOOL, 1)
	bag.add(FOOD, 1)
	bag.take_from_slot(0, 1)
	assert_eq(bag.held_food(), FOOD)
