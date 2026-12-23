extends GutTest
## lo-que-se-lleva-el-mar (crossing "What the sea takes"), with exactly 1 player, offline, on
## hand-written plans unless a test says two riders: a rider who falls in lets go of the item in
## hand; it floats astern for the tuning's seconds and sinks; a swimmer takes it back by touch with
## the uses it had; the knife and keepsakes never drop; a mate at the stern fishes it out; and the
## floating thing travels in the play state.

var tuning: OverboardTuning


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = OverboardTuning.standard()


func after_each() -> void:
	WeatherManager.stop()


# Puts one `id` in `body`'s hand and returns its slot.
func _in_hand(body: PlayerBody, id: StringName, count: int = 1) -> int:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	assert_eq(body.inventory.add(id, count), count)
	var index: int = 0
	body.held_slot = index
	assert_eq(ToolVerbs.held_item(body).id, id)
	return index


func test_the_numbers_live_in_data() -> void:
	assert_eq(tuning.float_s, 6.0, "about 6 s afloat")
	assert_gt(tuning.astern_tiles * Crossing.TILE_PX, tuning.touch_tiles * Crossing.TILE_PX + Crossing.EDGE_GAP_PX, "a swimmer at the stern's edge must swim for it")
	assert_eq(tuning.dropped.size(), 2)
	for ways: PackedStringArray in [tuning.dropped, tuning.sank]:
		assert_eq(ways.size() % 2, 0, "Spanish, then English")
		for words: String in ways:
			assert_lte(words.length(), 38, "fits the crossing's 320 px line: " + words)
	var knife := GameState.content.get_entry(&"items", &"knife") as ItemData
	assert_true(knife.kept_overboard, "the knife stays in the hand")
	assert_false(CrossingOverboard.drops(knife))
	var keepsake := KeepsakeData.new()
	keepsake.category = ItemData.Category.KEEPSAKE
	assert_false(CrossingOverboard.drops(keepsake), "a keepsake never drops")
	assert_true(CrossingOverboard.drops(GameState.content.get_entry(&"items", &"rope") as ItemData))
	assert_false(CrossingOverboard.drops(null))


func test_solo_falling_in_drops_the_item_in_hand_astern() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_in_hand(body, &"rope")
	CrossingRig.run(crossing, 5.0)
	crossing.throw_in(1)
	assert_eq(body.inventory.count_id(&"rope"), 0, "the rope left the hand")
	assert_eq(crossing.overboard.adrift.size(), 1)
	var thing: Dictionary = crossing.overboard.adrift[0]
	assert_eq(thing["item"], &"rope")
	var at: Vector2 = crossing.overboard.position_of(crossing, thing)
	assert_gt(at.y, crossing.deck_rect().end.y, "astern of the deck")
	assert_almost_eq(at.x, body.global_position.x, 0.01, "in the lane the rider fell in")
	assert_true(crossing.sea_rect().has_point(at))
	assert_eq(crossing.overboard.line_for(crossing, 1, "es"), "%s (Soga)." % tuning.dropped[0].trim_suffix("."), "and says what it was")
	assert_eq(crossing.overboard.line_for(crossing, 1, "en"), "%s (Rope)." % tuning.dropped[1].trim_suffix("."))


func test_solo_it_sinks_after_its_time_if_the_swimmer_climbs_back() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_in_hand(body, &"rope")
	crossing.throw_in(1)
	CrossingRig.run(crossing, tuning.float_s - 0.2)
	assert_eq(crossing.overboard.adrift.size(), 1, "still afloat just before its time")
	CrossingRig.run(crossing, 0.3)
	assert_eq(crossing.overboard.adrift.size(), 0, "sunk")
	assert_eq(body.inventory.count_id(&"rope"), 0, "and gone for good")
	assert_eq(crossing.overboard.line_for(crossing, 1, "es"), "%s (Soga)." % tuning.sank[0].trim_suffix("."), "and says what it was")
	crossing.bring_aboard(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	assert_eq(body.inventory.count_id(&"rope"), 0)


func test_solo_a_swimmer_who_chases_it_takes_it_back_with_its_uses() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	var slot: int = _in_hand(body, &"machete")
	body.inventory.slots[slot].uses_left = 7
	crossing.throw_in(1)
	assert_eq(body.inventory.count_id(&"machete"), 0)
	CrossingRig.run(crossing, 1.0)
	assert_eq(crossing.overboard.adrift.size(), 1, "the swimmer at the deck's edge does not have it yet")
	body.global_position = crossing.overboard.position_of(crossing, crossing.overboard.adrift[0])
	CrossingRig.run(crossing, 0.1)
	assert_eq(crossing.overboard.adrift.size(), 0)
	assert_eq(body.inventory.count_id(&"machete"), 1, "taken back by touch")
	assert_eq(body.inventory.slots[body.inventory.capability_slot(DataEnums.Capability.CUT_PATH)].uses_left, 7, "as worn as it was")


func test_solo_the_knife_and_an_empty_hand_drop_nothing() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_in_hand(body, &"knife")
	crossing.throw_in(1)
	assert_eq(body.inventory.count_id(&"knife"), 1, "the knife never drops")
	assert_true(crossing.overboard.adrift.is_empty())
	crossing.bring_aboard(1)
	body.held_slot = ToolVerbs.NO_SLOT
	crossing.throw_in(1)
	assert_true(crossing.overboard.adrift.is_empty(), "nothing in hand, nothing lost")
	assert_eq(crossing.overboard.line_for(crossing, 1, "es"), "")


func test_solo_a_worn_life_vest_stays_on_with_its_slot_selected() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	var vest: StringName = &""
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item != null and item.equip_slot != ItemData.EquipSlot.NONE and CrossingOverboard.drops(item):
			vest = id
			var slot: int = _in_hand(body, id)
			assert_true(Equipo.toggle(body.inventory, slot), "%s goes on" % id)
			crossing.throw_in(1)
			assert_eq(body.inventory.count_id(id), 1, "%s stays on the body" % id)
			assert_true(body.inventory.slots[slot].worn, "%s is still worn" % id)
			assert_true(crossing.overboard.adrift.is_empty())
			crossing.bring_aboard(1)
	assert_ne(vest, &"", "some gear is worn")
	# The same thing carried in the hand, not worn, still goes.
	_in_hand(body, vest)
	crossing.throw_in(1)
	assert_eq(crossing.overboard.adrift.size(), 1, "in the hand it slips like anything")


func test_solo_a_whole_stack_goes_and_comes_back() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_in_hand(body, &"nails", 3)
	crossing.throw_in(1)
	assert_eq(body.inventory.count_id(&"nails"), 0)
	assert_eq(crossing.overboard.adrift[0]["count"], 3)
	body.global_position = crossing.overboard.position_of(crossing, crossing.overboard.adrift[0])
	CrossingRig.run(crossing, 0.1)
	assert_eq(body.inventory.count_id(&"nails"), 3)


func test_a_mate_at_the_stern_fishes_it_out_in_the_first_moment() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	var faller := crossing.body_of(1)
	var mate := crossing.body_of(2)
	for slot: InventorySlot in mate.inventory.slots:
		slot.clear()
	_in_hand(faller, &"rope")
	var deck := crossing.deck_rect()
	faller.global_position = Vector2(deck.get_center().x, deck.end.y - 2.0)
	mate.global_position = Vector2(deck.get_center().x, deck.end.y - 1.0)
	crossing.throw_in(1)
	CrossingRig.run(crossing, 0.1)
	assert_eq(crossing.overboard.adrift.size(), 1, "the swimmer pushed to the stern's edge is not on it")
	CrossingRig.hold(crossing, mate, tuning.grab_hold_s + 0.2)
	CrossingRig.release(crossing, mate)
	assert_eq(mate.inventory.count_id(&"rope"), 1, "the mate aboard fished it out")
	assert_true(crossing.overboard.adrift.is_empty())


func test_what_floats_travels_in_the_play_state() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_in_hand(body, &"rope")
	crossing.throw_in(1)
	var play: Dictionary = crossing.play_state()
	var other := CrossingOverboard.new()
	other.read(play["adrift"], crossing)
	assert_eq(other.adrift.size(), 1)
	assert_eq(other.adrift[0]["item"], &"rope")
	assert_almost_eq(other.position_of(crossing, other.adrift[0]).y, crossing.overboard.position_of(crossing, crossing.overboard.adrift[0]).y, 0.001)
	assert_false(other.adrift[0].has("uses"), "what only the host needs stays on the host")
	other.read([[["x"]], {}, {}, {}, {}], crossing)
	assert_eq(other.adrift.size(), 1, "malformed data changes nothing")
	other.read([[[1, &"no_such_item", 1, 0.0, 0.0, 9.0, 1, 0.0, false]], {}, {}, {}, {}], crossing)
	assert_eq(other.adrift[0]["item"], &"rope")
	other.read([[[1, &"nails", 1, 0.0, 0.0, 9.0, 1, 0.0, 1]], {}, {}, {}, {}], crossing)
	assert_eq(other.adrift[0]["item"], &"rope", "nor whether it was thrown over, unless it is a yes or a no")
	other.read([[[1, &"nails", 1, 0.0, 0.0, 9.0, 1, 0.0, true]], {}, {}, {}, {}], crossing)
	assert_eq(other.adrift[0]["item"], &"nails", "a good row is taken")


func test_a_rider_who_starts_in_the_water_drops_nothing() -> void:
	var crossing := CrossingRig.make(self, &"binoculars_swim", 1, 0.0, 60.0)
	assert_true(crossing.route.riders_swim)
	var body := crossing.body_of(1)
	_in_hand(body, &"rope")
	CrossingRig.run(crossing, 2.0)
	assert_eq(body.inventory.count_id(&"rope"), 1)
	assert_true(crossing.overboard.adrift.is_empty())
