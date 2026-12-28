extends GutTest
## lo-perdido (survival-meters, crafting-inventory) with exactly 1 player, offline: rules of the body and of the bag
## that nothing guarded. Each was broken on purpose first, and no other test noticed.

const S := DataEnums.Status
const M := DataEnums.Meter
const FISH: StringName = &"fish_cooked"
const JABA: StringName = &"jaba_amarrada"

var meters: SurvivalMeters
var bag: Inventory


func before_each() -> void:
	meters = SurvivalMeters.new()
	add_child_autofree(meters)
	bag = Inventory.new()
	add_child_autofree(bag)


func _stack(id: StringName, count: int = 1) -> InventorySlot:
	var loose := Inventory.new()
	loose.add(id, count)
	var stack: InventorySlot = loose.take_stack(0)
	loose.free()
	return stack


## "A day in the family's bed": whoever fell asleep starving and dry is looked after, not worn down.
func test_nobody_starves_in_the_family_bed() -> void:
	meters.hunger = 0.0
	meters.thirst = 0.0
	meters.health = 40.0
	var bed := MeterContext.new()
	bed.cared_for = true
	meters.tick(10.0, bed)
	assert_eq(meters.health, 40.0, "the house looks after them")
	meters.tick(10.0, MeterContext.new())
	assert_lt(meters.health, 40.0, "out of the bed, an empty stomach and a dry mouth do take health")


## What the screen says of a wound comes from what is synced: a copy has no timers of its own.
func test_a_copy_knows_it_is_hurt_by_what_the_host_says() -> void:
	assert_false(meters.wounded(), "well")
	meters.status_flags = 1 << S.POISON
	assert_true(meters.wounded(), "poisoned")
	meters.status_flags = 0
	meters.health_owed = 4.0
	assert_true(meters.wounded(), "something still takes health")


## Health that comes back little by little is no wound: the body mends meanwhile.
func test_health_coming_back_slowly_is_no_wound() -> void:
	meters.health = 50.0
	meters.add_over_time(M.HEALTH, 10.0, 60.0)
	meters.tick(0.1, MeterContext.new())
	assert_false(meters.wounded())
	assert_eq(meters.health_owed, 0.0)
	meters.add_over_time(M.HEALTH, -10.0, 60.0)
	assert_true(meters.wounded(), "a loss over time is one")


## What a card promises to whoever is starving stops at the cap that hunger sets.
func test_there_is_no_room_for_energy_over_the_starving_cap() -> void:
	meters.hunger = 0.0
	meters.energy = 30.0
	assert_almost_eq(meters.room_for(M.ENERGY), meters.tuning.starving_energy_cap - 30.0, 0.001)
	meters.hunger = 50.0
	assert_almost_eq(meters.room_for(M.ENERGY), 70.0, 0.001, "fed, up to the top")


## A status that lasts until it is cured does not get an end because something short started it again.
func test_what_lasts_until_cured_is_not_cut_short() -> void:
	meters.set_status(S.POISON, true)
	assert_eq(meters.status_time_left(S.POISON), 0.0, "no end of its own")
	meters.start_draining_status(S.POISON, 2.0, 1.0)
	meters.tick(5.0, MeterContext.new())
	assert_true(meters.has_status(S.POISON), "still poisoned until cured")
	meters.set_status(S.POISON, false)
	assert_false(meters.has_status(S.POISON))


## Nothing more happens to the dead, whatever is still under way around them.
func test_nothing_more_happens_to_the_dead() -> void:
	meters.energy = 20.0
	meters.dead = true
	var health: float = meters.health
	meters.harm(10.0, DeathCause.HUNGER)
	meters.wear(M.ENERGY, 10.0)
	meters.boost_drain(M.THIRST, 2.0, 60.0)
	meters.start_draining_status(S.POISON, 60.0, 10.0)
	meters.rest(10.0, 1.0, 1.0)
	assert_eq(meters.energy, 20.0, "no manía wears it away and no rest gives any back")
	assert_eq(meters.health, health)
	assert_eq(meters.thirst, 100.0)
	assert_eq(meters.drain_boost(M.THIRST), 1.0)
	assert_false(meters.has_status(S.POISON))


## "Sound food only": the count that is asked for comes out of the good fish and leaves the rotten one.
func test_the_sound_fish_is_the_one_taken() -> void:
	bag.add(FISH, 1)
	bag.slots[1].item_id = FISH
	bag.slots[1].count = 1
	bag.slots[1].spoil_left_s = bag.slots[0].spoil_left_s
	bag.slots[0].spoil_left_s = 0.0
	assert_eq(bag.count_id(FISH, true), 1)
	assert_true(bag.remove_id(FISH, 1, true))
	assert_eq(bag.slots[0].item_id, FISH, "the rotten one stays")
	assert_true(bag.slots[1].is_empty(), "the good one went")


## Whoever takes the lighters opens the tied bag too, and leaves what is a keepsake in it.
func test_a_search_of_a_tied_bag_leaves_the_keepsakes() -> void:
	var heirloom := ItemData.new()
	heirloom.id = &"mechero_de_abuelo"
	heirloom.capabilities = [DataEnums.Capability.LIGHT_FIRE]
	heirloom.tags = [DataEnums.ItemTag.KEEPSAKE]
	bag.register(heirloom)
	var inside: Array[InventorySlot] = [_stack(&"lighter"), InventorySlot.new()]
	inside[1].item_id = heirloom.id
	inside[1].count = 1
	assert_true(bag.add_bundle(JABA, inside))
	var taken: Array[StringName] = bag.take_capability(DataEnums.Capability.LIGHT_FIRE, DataEnums.ItemTag.KEEPSAKE)
	assert_eq(taken, [&"lighter"] as Array[StringName])
	assert_eq(bag.slots[0].bundle.size(), 1)
	assert_eq(bag.slots[0].bundle[0].item_id, heirloom.id, "the keepsake is still tied up in it")


func test_a_tied_bag_left_empty_by_a_search_goes_too() -> void:
	var inside: Array[InventorySlot] = [_stack(&"lighter")]
	assert_true(bag.add_bundle(JABA, inside))
	bag.take_capability(DataEnums.Capability.LIGHT_FIRE, DataEnums.ItemTag.KEEPSAKE)
	assert_true(bag.slots[0].is_empty(), "no bundle with nothing in it")


## The belt goes with a tied bag in its pocket and no slot free: a loose stack is laid down, never what is worn.
func test_what_is_worn_is_not_laid_down_for_a_tied_bag() -> void:
	bag.add(&"military_belt", 1)
	assert_true(bag.wear(0))
	var base: int = bag.base_slots()
	for i: int in range(1, base - 1):
		bag.add(&"knife", 1)
	bag.add(&"sandals", 1)
	assert_true(bag.wear(base - 1))
	var inside: Array[InventorySlot] = [_stack(&"coco")]
	bag.tuning = bag.tuning.duplicate()
	bag.tuning.weight_limit = 1000.0
	bag.add(&"knife", 1)
	assert_true(bag.add_bundle(JABA, inside), "tied, in the last pocket")
	watch_signals(bag)
	# The belt gone, one slot is free: the knife of the first pocket takes it, and the tied bag needs another.
	assert_not_null(bag.take_whole(0))
	assert_signal_emit_count(bag, "overflowed", 1)
	assert_eq(get_signal_parameters(bag, "overflowed", 0)[0], &"knife")
	assert_eq(bag.worn_slot(ItemData.EquipSlot.FEET), base - 1, "the sandals are still on")
	assert_eq(bag.count_id(JABA), 1, "the tied bag is still carried")


## A state that came broken leaves its slot empty and the others as they were sent.
func test_a_broken_state_leaves_only_its_slot_empty() -> void:
	bag.from_net([["coco", 2], ["coco", "2", 0], ["coco", 2, "0"], ["coco", 1, 0, 50, 1], ["coco", 1, 0, "x", true], 7, ["coco", 3, 0]])
	for i: int in 6:
		assert_true(bag.slots[i].is_empty(), "entry %d" % i)
	assert_eq(bag.slots[6].count, 3)


## A press that names no slot, or an empty one, gives nothing and takes nothing.
func test_a_press_on_no_slot_changes_nothing() -> void:
	# Something in the last slot, and in it a tied bag: -1 would be that one.
	bag.add(&"coco", 2)
	var inside: Array[InventorySlot] = [_stack(&"coco")]
	bag.add_bundle(JABA, inside)
	var last: int = bag.slots.size() - 1
	bag.slots[last] = bag.take_whole(1)
	var other := Inventory.new()
	add_child_autofree(other)
	var before: Array = bag.to_net()
	watch_signals(bag)
	for index: int in [-1, bag.slots.size(), 5]:
		assert_false(bag.hand_unit(index, other))
		assert_eq(bag.open_bundle(index), 0)
		assert_eq(bag.bundle_room(index), 0)
		assert_null(bag.take_stack(index))
		assert_null(bag.take_whole(index))
		assert_null(bag.take_one(index))
		assert_eq(bag.take_from_slot(index, 1), 0)
		assert_false(bag.take_from_hand(index, 1))
		assert_false(bag.in_effect(index))
		assert_false(bag.wear(index))
		assert_false(bag.pockets_full(index))
	assert_signal_not_emitted(bag, "changed")
	assert_false(bag.hand_unit(0, bag), "nor to oneself")
	assert_false(bag.hand_unit(0, null))
	assert_eq(bag.take_from_slot(0, 0), 0)
	assert_eq(bag.to_net(), before)
