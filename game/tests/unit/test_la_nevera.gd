extends GutTest
## la-nevera, with exactly 1 player, offline, unless a test says two (crafting-inventory "The cooler",
## "Food on an open bundle", "Freshness inside a bundle", "A structure names its take-down verb";
## content-data "A bundle's kind"; island-generation "The tour boat's cooler"). The tourists' cooler
## is a second kind of sealed bundle: set down open from the empty cooler, filled with up to 4 stacks,
## closed with a 1 s hold into one slot in which food turns at half pace and nothing steals, opened
## back into the bag leaving the empty cooler; it floats. What lies on an open bundle or cooler turns
## at the carried pace. The open cooler is picked up, not taken apart. The content check holds a kind
## to its item. The tour boat lays the cooler on every maze mangrove key, laid last so nothing moves,
## and the river mouth lays none. The 1-player run through the shell is in test_la_nevera_solo.gd.

const COOLER: StringName = &"nevera"
const CLOSED: StringName = &"nevera_cerrada"
const OPEN: StringName = &"nevera_abierta"
const JABA: StringName = &"jaba_amarrada"
const JABA_OPEN: StringName = &"jaba_abierta"
const FISH: StringName = &"fish_raw"
const KIND_PATH: String = "res://resources/nevera_tuning.tres"
const OPEN_SCENE: String = "res://scenes/structures/nevera_abierta.tscn"
const MANGROVE: StringName = &"mangrove_maze"
const INDEX: int = 3
const SEEDS: int = 40
const RIO: StringName = &"rio"
const BOAT: StringName = &"lancha_turistica"
const BOAT_KEY: String = "pois/lancha_turistica"
## How far (Chebyshev, in cells) from the boat's anchor the cooler lies: its row's reach.
const NEAR_CELLS: int = 3

var kind: JabaTuning = load(KIND_PATH) as JabaTuning
var _islands: Dictionary[int, GeneratedIsland] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	GameState.content._cache[BOAT_KEY] = GameState.content.get_entry(&"pois", BOAT)
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


func _inventory() -> Inventory:
	var inventory := Inventory.new()
	add_child_autofree(inventory)
	return inventory


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _slot_of(inventory: Inventory, id: StringName) -> int:
	for index: int in inventory.slots.size():
		if inventory.slots[index].item_id == id:
			return index
	return -1


# Takes the stacks of `ids` out of `inventory` and closes them in the cooler (or `bundle_id`) there.
func _close(inventory: Inventory, ids: Array[StringName], bundle_id: StringName = CLOSED) -> int:
	var stacks: Array[InventorySlot] = []
	for id: StringName in ids:
		var index: int = _slot_of(inventory, id)
		if index >= 0:
			stacks.append(inventory.take_stack(index))
	assert_true(inventory.add_bundle(bundle_id, stacks))
	return _slot_of(inventory, bundle_id)


# An open cooler (or the jaba's open bundle) standing in a one-player session, beside the body.
func _open_on_ground(session: CoopSession, recipe_id: StringName) -> JabaAbierta:
	var recipe := GameState.content.get_entry(&"recipes", recipe_id) as RecipeData
	var open := SitePlacer.make_structure(recipe, String(recipe_id), session.body(1).position, null, false) as JabaAbierta
	session.entities.add_child(open)
	return open


func _hud() -> HudText:
	return load("res://resources/hud_text.tres") as HudText


# --- data -------------------------------------------------------------------------------------------


func test_the_cooler_is_a_kind_of_bundle_in_data() -> void:
	var empty := _item(COOLER)
	var closed := _item(CLOSED)
	assert_not_null(empty)
	assert_not_null(closed)
	if empty == null or closed == null:
		return
	assert_eq(closed.bundle_kind, kind, "the closed cooler names its kind")
	assert_null(_item(JABA).bundle_kind, "the jaba names none: it is the standard kind")
	assert_eq(Jaba.kind_of(closed), kind)
	assert_eq(Jaba.kind_of(_item(JABA)), Jaba.tuning())
	assert_eq(Jaba.kind_of(null), Jaba.tuning())
	assert_eq(Jaba.kind_for(CLOSED), kind)
	assert_eq(kind.bundle_item_id, CLOSED)
	assert_eq(kind.open_recipe_id, OPEN)
	assert_eq(kind.max_stacks, 4, "as many as the jaba: a lid, not more room")
	assert_almost_eq(kind.tie_hold_s, 1.0, 0.001, "a lid closes quicker than four knots")
	assert_eq(kind.leaves_item_id, COOLER, "opening it leaves the empty cooler")
	assert_almost_eq(kind.spoil_factor, 0.5, 0.001, "food keeps twice as long")
	assert_eq(kind.refused_tags, Jaba.tuning().refused_tags, "no keepsake or secret item goes in")
	assert_eq([kind.put_prompt_id, kind.tie_prompt_id, kind.no_room_refusal_id], [&"nevera_put", &"nevera_close", &"nevera_no_room"])
	assert_eq(JabaTuning.STACKS_MAX, Inventory.BUNDLE_NET_MAX, "a kind holds no more than the wire reads")
	for item: ItemData in [empty, closed]:
		assert_true(item.kept_overboard, "%s floats" % item.id)
		assert_almost_eq(item.weight, 2.0, 0.001)
		assert_eq(item.spawn_weight, 0.0, "only the tour boat lays it")
		assert_true(item.tags.has(DataEnums.ItemTag.CONTAINER))
		assert_false(item.tags.has(DataEnums.ItemTag.FOOD))
		assert_not_null(item.sprite)
		assert_false(item.name_en.is_empty() or item.description_en.is_empty())
	assert_true(closed.container_sealed)
	assert_eq(closed.trade_value, -1, "nobody buys a sealed box")
	assert_eq(closed.uses.size(), 1)
	assert_eq(closed.uses[0].action, ItemUseData.UseAction.OPEN)
	assert_almost_eq(closed.uses[0].time_s, 1.0, 0.001)
	assert_false(closed.uses[0].spends_use)
	assert_eq(empty.uses.size(), 0, "the empty cooler is set down, not used")
	var recipe := GameState.content.get_entry(&"recipes", OPEN) as RecipeData
	assert_true(recipe.ground_craft, "set down on the ground: no bench")
	assert_eq(recipe.inputs, {COOLER: 1} as Dictionary[StringName, int])
	assert_eq(recipe.ground_in_hand_ids, [COOLER] as Array[StringName])
	assert_almost_eq(recipe.time_s, 1.0, 0.001)
	assert_eq(recipe.ground_prompt_id, &"nevera_open")
	assert_eq(recipe.dismantle_returns, {COOLER: 1} as Dictionary[StringName, int])
	assert_eq(recipe.dismantle_prompt_id, &"pick_up")
	assert_eq(recipe.output_kind, RecipeData.OutputKind.STRUCTURE)
	var open := (load(OPEN_SCENE) as PackedScene).instantiate() as JabaAbierta
	assert_not_null(open, "the open cooler is the open bundle's structure")
	if open != null:
		assert_eq(open.tuning, kind)
		assert_true(open.art.has_animation(&"open") and open.art.has_animation(&"load"))
		assert_ne(open.art, JabaAbierta.ART, "its own look")
		open.free()


func test_the_words_are_in_the_hud_text() -> void:
	var text := _hud()
	assert_eq(text.prompt_verbs[&"nevera_open"][0], "Abrir")
	assert_eq(text.prompt_verbs[&"nevera_put"][0], "Meter en la nevera:")
	assert_eq(text.prompt_verbs[&"nevera_close"][0], "Cerrar")
	assert_eq(text.prompt_labels[&"nevera_close"][0], "la nevera")
	assert_eq(text.refusal(&"nevera_no_room", "es"), "No te cabe na' de lo que hay en la nevera.")
	assert_eq(text.refusal(&"nevera_no_room", "en"), "You have no room for what's in the cooler.")
	assert_eq(text.prompt_verbs[&"pick_up"][0], "Recoger")


func test_the_content_check_holds_a_kind_to_its_item() -> void:
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("nevera") or line.contains("jaba"), line)
	var where := "items/test"
	var wrong := _item(CLOSED).duplicate() as ItemData
	wrong.id = &"nevera_de_otro"
	var errors: PackedStringArray = ContentValidator._check_bundle_kind(GameState.content, where, wrong)
	assert_eq(errors.size(), 1)
	assert_string_contains("\n".join(errors), "bundle item is nevera_cerrada, not this item")
	var bad := kind.duplicate() as JabaTuning
	bad.no_room_refusal_id = &"no_such_line"
	bad.max_stacks = 9
	bad.spoil_factor = -0.5
	bad.open_recipe_id = &"no_such_recipe"
	bad.leaves_item_id = &"no_such_item"
	var odd := _item(CLOSED).duplicate() as ItemData
	odd.bundle_kind = bad
	errors = ContentValidator._check_bundle_kind(GameState.content, where, odd)
	var all := "\n".join(errors)
	assert_string_contains(all, "no_such_line")
	assert_string_contains(all, "holds 9 stacks")
	assert_string_contains(all, "below 0")
	assert_string_contains(all, "no_such_recipe")
	assert_string_contains(all, "no_such_item")
	assert_eq(ContentValidator._check_bundle_kind(GameState.content, where, _item(JABA)).size(), 0, "a jaba names no kind")
	var recipe := (GameState.content.get_entry(&"recipes", OPEN) as RecipeData).duplicate() as RecipeData
	assert_eq(ContentValidator._check_take_down_word(where, recipe).size(), 0)
	recipe.dismantle_prompt_id = &"no_such_verb"
	assert_string_contains("\n".join(ContentValidator._check_take_down_word(where, recipe)), "no_such_verb")
	# Own dice only on a row laid last.
	var boat := (GameState.content.get_entry(&"pois", BOAT) as PoiData).duplicate() as PoiData
	assert_eq(ContentValidator._check_own_dice(where, boat).size(), 0, "the shipped boat checks clean")
	var loose := SpawnEntryData.new()
	loose.ref_id = COOLER
	loose.own_dice = true
	boat.loot = boat.loot.duplicate()
	boat.loot.append(loose)
	assert_string_contains("\n".join(ContentValidator._check_own_dice(where, boat)), "dice of its own but is not laid last")


# --- the cooler in the bag --------------------------------------------------------------------------


func test_a_closed_cooler_is_one_sealed_slot_that_weighs_what_it_holds() -> void:
	var inventory := _inventory()
	inventory.add(FISH, 2)
	inventory.add(&"coco", 1)
	var loose: float = inventory.weight()
	var index: int = _close(inventory, [FISH, &"coco"])
	assert_almost_eq(inventory.weight(), loose + 2.0, 0.001)
	assert_eq(inventory.slots[index].bundle.size(), 2)
	assert_eq(inventory.count_id(FISH), 0, "nothing counts what is inside")
	assert_eq(inventory.held_food(), &"", "nothing for a gull")
	assert_eq(inventory.take_tag(DataEnums.ItemTag.FOOD, 5), [] as Array[StringName], "nor for a thief")
	assert_eq(inventory.slots[index].bundle[0].count, 2)
	assert_eq(Jaba.contents_line(inventory, inventory.slots[index], "es"), "2 %s, 1 %s" % [_item(FISH).name_es, _item(&"coco").name_es])
	assert_null(inventory.take_stack(index), "never taken apart as a stack")
	assert_false(CrossingOverboard.drops(_item(CLOSED)), "a fall overboard never takes it")
	assert_false(CrossingOverboard.drops(_item(COOLER)), "empty, it floats too")


func test_food_in_the_closed_cooler_turns_at_half_pace() -> void:
	var fish := _item(FISH)
	var inventory := _inventory()
	inventory.add(FISH, 1)
	var index: int = _close(inventory, [FISH])
	inventory.add(FISH, 1)
	var jaba: int = _close(inventory, [FISH], JABA)
	var in_cooler: InventorySlot = inventory.slots[index].bundle[0]
	var in_jaba: InventorySlot = inventory.slots[jaba].bundle[0]
	assert_almost_eq(inventory.bundle_pace(CLOSED), 0.5, 0.001)
	assert_almost_eq(inventory.bundle_pace(JABA), 1.0, 0.001)
	inventory.spoil(100.0)
	assert_almost_eq(in_cooler.spoil_left_s, fish.spoil_s - 50.0, 0.001, "half the pace in the cooler")
	assert_almost_eq(in_jaba.spoil_left_s, fish.spoil_s - 100.0, 0.001, "the jaba's pace is the carried one")
	inventory.spoil(fish.spoil_s * 2.0 - 100.0 - 1.0)
	assert_ne(Spoilage.state(fish, in_cooler), Spoilage.State.PODRIDO, "a second short of twice its keep")
	inventory.spoil(1.0)
	assert_eq(Spoilage.state(fish, in_cooler), Spoilage.State.PODRIDO, "podrío after twice its keep")


func test_opening_the_cooler_leaves_the_empty_cooler() -> void:
	var inventory := _inventory()
	inventory.add(FISH, 2)
	inventory.add(&"knife", 1)
	inventory.slots[_slot_of(inventory, FISH)].spoil_left_s = 333.0
	inventory.slots[_slot_of(inventory, &"knife")].uses_left = 7
	var index: int = _close(inventory, [FISH, &"knife"])
	assert_eq(Jaba.kind_at(inventory, index), kind)
	assert_eq(Jaba.open(inventory, index), 3)
	assert_eq(inventory.count_id(FISH), 2)
	assert_almost_eq(inventory.slots[_slot_of(inventory, FISH)].spoil_left_s, 333.0, 0.001, "as fresh as it went in")
	assert_eq(inventory.slots[_slot_of(inventory, &"knife")].uses_left, 7)
	assert_eq(inventory.slots[index].item_id, COOLER, "the empty cooler is left in the slot")
	assert_eq(inventory.count_id(CLOSED), 0)
	assert_eq(inventory.count_id(&"cloth"), 0, "no cloth comes out of a cooler")


func test_a_cooler_with_no_room_to_open_is_refused_in_its_own_words() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(FISH, 1)
	body.inventory.add(&"coco", 1)
	var index: int = _close(body.inventory, [FISH, &"coco"])
	body.inventory.tuning = body.inventory.tuning.duplicate() as CraftingTuning
	body.inventory.tuning.weight_limit = 1000.0
	for id: StringName in [&"knife", &"machete", &"pliers", &"compass", &"mirror", &"binoculars", &"lighter", &"spear", &"net", &"snare", &"charts"]:
		body.inventory.add(id, 1)
	assert_eq(body.inventory.bundle_room(index), 0)
	assert_eq(ItemUser.check(body, index, 0), ItemUser.Reason.NOTHING_TO_DO)
	var item := ItemUser.item_at(body, index)
	assert_eq(Jaba.kind_of(item).no_room_refusal_id, &"nevera_no_room", "the strip says the cooler's line")
	body.inventory.remove_id(&"charts", 1)
	assert_eq(ItemUser.check(body, index, 0), ItemUser.Reason.OK)
	assert_true(session.use_for(1, index, 0, 0))
	assert_eq(body.inventory.slots[index].item_id, CLOSED, "what does not fit stays closed in")
	assert_eq(body.inventory.slots[index].bundle.size(), 1)


func test_a_capture_searches_the_cooler() -> void:
	var inventory := _inventory()
	inventory.add(&"lighter", 1)
	inventory.add(FISH, 1)
	var index: int = _close(inventory, [&"lighter", FISH])
	var taken: Array[StringName] = inventory.take_capability(DataEnums.Capability.LIGHT_FIRE, DataEnums.ItemTag.KEEPSAKE)
	assert_eq(taken, [&"lighter"] as Array[StringName])
	assert_eq(inventory.slots[index].bundle.size(), 1)
	assert_eq(inventory.slots[index].bundle[0].item_id, FISH)


func test_a_closed_cooler_crosses_the_wire_and_changes_hands_whole() -> void:
	var host := _inventory()
	host.add(FISH, 2)
	var index: int = _close(host, [FISH])
	var client := _inventory()
	client.from_net(host.to_net())
	assert_eq(client.slots[index].item_id, CLOSED)
	assert_eq(client.slots[index].bundle.size(), 1)
	assert_eq(client.slots[index].bundle[0].count, 2)
	assert_eq(client.to_net(), host.to_net())
	var taker := _inventory()
	assert_true(host.hand_unit(index, taker))
	assert_eq(host.count_id(CLOSED), 0)
	assert_eq(taker.slots[_slot_of(taker, CLOSED)].bundle[0].count, 2)
	assert_almost_eq(taker.bundle_pace(CLOSED), 0.5, 0.001, "its pace goes with it")


# --- the open cooler on the ground ------------------------------------------------------------------


func test_the_open_cooler_fills_to_four_closes_with_a_short_hold_and_is_picked_up_empty() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var open := _open_on_ground(session, OPEN)
	assert_not_null(open)
	if open == null:
		return
	assert_eq(open.tuning, kind)
	var dismantle := open.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	body.held_slot = -1
	assert_true(dismantle.usable_by(body), "empty: picked up again")
	assert_eq(dismantle.prompt_id_for(body), &"pick_up", "picked up, not taken apart")
	assert_eq(dismantle.prompt_target(body, "es"), "Nevera")
	assert_eq(open.point_prompt(body), &"", "nothing to put in, nothing to close")
	for id: StringName in [FISH, &"coco", &"driftwood", &"mango", &"salt"]:
		body.inventory.add(id, 1)
	var put: int = 0
	for id: StringName in [FISH, &"coco", &"driftwood", &"mango", &"salt"]:
		body.held_slot = _slot_of(body.inventory, id)
		if put < kind.max_stacks:
			assert_eq(open.point_prompt(body), &"nevera_put")
			assert_eq(open.point_hold(body), 0.0, "a press puts a stack in")
		if open.put(body):
			put += 1
	assert_eq(put, kind.max_stacks)
	assert_eq(body.inventory.count_id(&"salt"), 1, "the fifth stays in the pocket")
	assert_eq(open.point_prompt(body), &"nevera_close", "full: the only thing left is to close it")
	assert_almost_eq(open.point_hold(body), 1.0, 0.001)
	assert_false(dismantle.usable_by(body), "not picked up with things in it")
	assert_true(open.tie(body))
	var index: int = _slot_of(body.inventory, CLOSED)
	assert_gte(index, 0, "the closed cooler is in the bag")
	if index >= 0:
		assert_eq(body.inventory.slots[index].bundle.size(), kind.max_stacks)
	assert_true(open.is_queued_for_deletion(), "the open cooler left the ground")
	# The take-down of an empty open cooler gives the cooler back.
	var again := _open_on_ground(session, OPEN)
	body.held_slot = -1
	var before: int = body.inventory.count_id(COOLER)
	assert_true((again.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle).take_down(body))
	assert_eq(body.inventory.count_id(COOLER), before + 1)
	assert_true(again.is_queued_for_deletion())


func test_the_open_bundle_keeps_its_take_down_word() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	body.held_slot = -1
	var open := _open_on_ground(session, JABA_OPEN)
	var dismantle := open.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_eq(dismantle.prompt_id_for(body), Dismantle.PROMPT_ID, "still Desarmar")
	assert_eq(open.point_prompt(body), &"")
	body.inventory.add(FISH, 1)
	body.held_slot = _slot_of(body.inventory, FISH)
	assert_eq(open.point_prompt(body), JabaAbierta.PROMPT_PUT, "the jaba's own words")
	assert_true(open.put(body))
	body.held_slot = -1
	assert_eq(open.point_prompt(body), JabaAbierta.PROMPT_TIE)
	assert_eq(open.point_hold(body), Jaba.tuning().tie_hold_s)


func test_food_on_an_open_bundle_or_cooler_turns_at_the_carried_pace() -> void:
	var fish := _item(FISH)
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var cooler := _open_on_ground(session, OPEN)
	var jaba := _open_on_ground(session, JABA_OPEN)
	for open: JabaAbierta in [cooler, jaba]:
		body.inventory.add(FISH, 1)
		body.held_slot = _slot_of(body.inventory, FISH)
		assert_true(open.put(body))
	assert_almost_eq(cooler.contents[0].spoil_left_s, fish.spoil_s, 0.001)
	cooler.advance(100.0)
	jaba.advance(100.0)
	assert_almost_eq(cooler.contents[0].spoil_left_s, fish.spoil_s - 100.0, 0.001, "open, the cooler keeps nothing cool")
	assert_almost_eq(jaba.contents[0].spoil_left_s, fish.spoil_s - 100.0, 0.001, "a spread rag is no larder")
	# The host's own clock runs it each frame.
	var left: float = cooler.contents[0].spoil_left_s
	cooler._physics_process(2.0)
	assert_almost_eq(cooler.contents[0].spoil_left_s, left - 2.0, 0.001)
	# Closed, the cooler's half pace takes over.
	body.held_slot = -1
	assert_true(cooler.tie(body))
	var index: int = _slot_of(body.inventory, CLOSED)
	var inside: InventorySlot = body.inventory.slots[index].bundle[0]
	left = inside.spoil_left_s
	body.inventory.spoil(100.0)
	assert_almost_eq(inside.spoil_left_s, left - 50.0, 0.001)


func test_the_cooler_keeps_its_pace_in_the_cajon() -> void:
	var locker := RaftLocker.new()
	add_child_autofree(locker)
	locker.set_slots(6)
	var inside := InventorySlot.new()
	inside.item_id = FISH
	inside.count = 1
	inside.spoil_left_s = _item(FISH).spoil_s
	assert_true(locker.contents.add_bundle(CLOSED, [inside] as Array[InventorySlot]))
	var index: int = _slot_of(locker.contents, CLOSED)
	assert_gte(index, 0, "the closed cooler is stowed whole")
	if index < 0:
		return
	var held: InventorySlot = locker.contents.slots[index]
	locker.advance(100.0)
	assert_almost_eq(held.bundle[0].spoil_left_s, _item(FISH).spoil_s - 50.0, 0.01, "half the pace in the cajón too")


# --- the tour boat's cooler -------------------------------------------------------------------------


# The mangrove key in its standard look at island 3 for `seed_value`, kept for the file's cases.
func _island(seed_value: int) -> GeneratedIsland:
	if not _islands.has(seed_value):
		var chain := GameState.content.get_entry(&"chains", MANGROVE) as ChainData
		_islands[seed_value] = IslandGenerator.generate(seed_value, INDEX, chain)
	return _islands[seed_value]


# The same island with the tour boat's loot less its cooler row (the shipped boat is put back).
func _island_without_cooler(seed_value: int) -> GeneratedIsland:
	var shipped := GameState.content.get_entry(&"pois", BOAT) as PoiData
	var copy := shipped.duplicate() as PoiData
	copy.loot = shipped.loot.filter(func(row: SpawnEntryData) -> bool: return row.ref_id != COOLER)
	GameState.content._cache[BOAT_KEY] = copy
	var chain := GameState.content.get_entry(&"chains", MANGROVE) as ChainData
	var island: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, chain)
	GameState.content._cache[BOAT_KEY] = shipped
	return island


static func _of(island: GeneratedIsland, id: StringName) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for spec: Dictionary in island.built.pickups:
		if spec["item_id"] == id:
			found.append(spec)
	return found


static func _others(island: GeneratedIsland, id: StringName) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for spec: Dictionary in island.built.pickups:
		if spec["item_id"] != id:
			found.append({"cell": spec["cell"], "item_id": spec["item_id"], "count": spec["count"], "group": spec["group"]})
	return found


static func _anchor(island: GeneratedIsland, poi_id: StringName) -> Vector2i:
	for poi: Dictionary in island.pois:
		if poi["id"] == poi_id:
			return poi["anchor"]
	return Vector2i(-1, -1)


func test_the_tour_boat_lays_its_cooler_last() -> void:
	var boat := GameState.content.get_entry(&"pois", BOAT) as PoiData
	var rows: Array[SpawnEntryData] = []
	for row: SpawnEntryData in boat.loot:
		if row.ref_id == COOLER:
			rows.append(row)
	assert_eq(rows.size(), 1, "one cooler row on the tour boat")
	if rows.is_empty():
		return
	assert_true(rows[0].laid_last, "laid after the starters: nothing moves")
	assert_true(rows[0].own_dice, "on its own dice: the hideout's stash keeps its place")
	assert_eq(rows[0].count, Vector2i(1, 1))
	assert_eq(rows[0].respawn, DataEnums.RespawnTrigger.NEVER, "there once: taken, it does not come back")
	assert_eq(rows[0].within_tiles, NEAR_CELLS)
	var launch := GameState.content.get_entry(&"pois", &"lancha_de_pasaje") as PoiData
	for row: SpawnEntryData in launch.loot:
		assert_ne(row.ref_id, COOLER, "the river mouth's launch carries no cooler")


func test_the_cooler_rolls_dice_of_its_own_from_sha256() -> void:
	# The SHA-256 of "1|lancha_turistica|6" (pick-up seed 1, the boat, its seventh row), first 15 hex
	# digits: the same on every platform, as every generation seed (never the engine's hash).
	assert_eq(IslandSeeds.row_seed(1, BOAT, 6), 723092813853891182)
	assert_eq(PoiPlacer.own_dice(1, BOAT, 6).seed, 723092813853891182)
	assert_ne(IslandSeeds.row_seed(1, BOAT, 5), IslandSeeds.row_seed(1, BOAT, 6), "another row, other dice")
	assert_ne(IslandSeeds.row_seed(2, BOAT, 6), IslandSeeds.row_seed(1, BOAT, 6), "another island, other dice")
	var boat := GameState.content.get_entry(&"pois", BOAT) as PoiData
	assert_eq(boat.loot[6].ref_id, COOLER, "the cooler is the boat's seventh row")


func test_every_maze_key_holds_the_cooler_by_the_tour_boat() -> void:
	for seed_value: int in range(1, SEEDS + 1):
		var island := _island(seed_value)
		var anchor := _anchor(island, BOAT)
		assert_ne(anchor, Vector2i(-1, -1), "seed %d: the tour boat stands" % seed_value)
		var coolers := _of(island, COOLER)
		assert_eq(coolers.size(), 1, "seed %d: one cooler" % seed_value)
		if coolers.size() != 1:
			continue
		var cell: Vector2i = coolers[0]["cell"]
		assert_eq(int(coolers[0]["count"]), 1)
		assert_lte(maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)), NEAR_CELLS, "seed %d: %s beside the boat at %s" % [seed_value, cell, anchor])
		assert_true(IslandLayout.LAND.has(island.built.terrain.terrain_at(cell)), "seed %d: on land" % seed_value)


func test_the_cooler_moves_nothing_on_the_key() -> void:
	for seed_value: int in range(1, SEEDS + 1):
		var with_cooler := _island(seed_value)
		var without := _island_without_cooler(seed_value)
		assert_eq(_of(without, COOLER).size(), 0, "seed %d: the bare boat lays none" % seed_value)
		assert_eq(with_cooler.attempts, without.attempts, "seed %d: the same attempt" % seed_value)
		assert_eq(with_cooler.pois, without.pois, "seed %d: every POI and the skiff where they were" % seed_value)
		assert_eq(with_cooler.layout.route_ids, without.layout.route_ids, "seed %d: the same routes" % seed_value)
		# la-caseta-caida: the boat's board is the row after the cooler, so without it that row has other dice.
		var no_board := func(pickup: Dictionary) -> bool: return pickup["item_id"] != &"tabla_surf" or pickup["group"] != &"lancha"
		assert_eq(_others(with_cooler, COOLER).filter(no_board), _others(without, COOLER).filter(no_board), "seed %d: every other pick-up where it was" % seed_value)


func test_the_river_mouth_lays_no_cooler() -> void:
	var chain := GameState.content.get_entry(&"chains", MANGROVE) as ChainData
	ChainVariants.pin(MANGROVE, RIO)
	for seed_value: int in range(1, 11):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, GameState.content)
		assert_eq(ChainVariants.variant_id(island.layout), RIO, "seed %d: the river mouth" % seed_value)
		assert_eq(_of(island, COOLER).size(), 0, "seed %d: no cooler" % seed_value)
	ChainVariants.unpin_all()
