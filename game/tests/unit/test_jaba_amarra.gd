extends GutTest
## jaba-amarra (crafting-inventory "Sealed bundle"), with exactly 1 player, offline, unless a test
## says two: up to four stacks tied into one slot with a cloth and a rope, on the ground with no
## bench. Sealed: no gull, crab or thief finds food in it and nothing counts what is inside; it
## weighs what it holds; food inside keeps turning at the same pace; opening it is a short hold on
## the use button and leaves the cloth; a fall overboard never takes it.

const JABA: StringName = &"jaba_amarrada"
const OPEN: StringName = &"jaba_abierta"
const FISH: StringName = &"fish_raw"
const CLOTH: StringName = &"cloth"
const ROPE: StringName = &"rope"

var settings_path: String = UserTmp.path("test_jaba_amarra_settings.cfg")
var tuning: JabaTuning = JabaTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _inventory() -> Inventory:
	var inventory := Inventory.new()
	add_child_autofree(inventory)
	return inventory


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# Takes the stacks of `ids` out of `inventory` and ties them into one bundle in it.
func _bundle(inventory: Inventory, ids: Array[StringName]) -> int:
	var stacks: Array[InventorySlot] = []
	for id: StringName in ids:
		for index: int in inventory.slots.size():
			if inventory.slots[index].item_id == id:
				stacks.append(inventory.take_stack(index))
				break
	assert_true(inventory.add_bundle(JABA, stacks))
	return _slot_of(inventory, JABA)


func _slot_of(inventory: Inventory, id: StringName) -> int:
	for index: int in inventory.slots.size():
		if inventory.slots[index].item_id == id:
			return index
	return -1


func test_the_bundle_is_data() -> void:
	var jaba := _item(JABA)
	assert_not_null(jaba)
	assert_false(jaba.tags.has(DataEnums.ItemTag.FOOD), "nothing that steals food sees it")
	assert_true(jaba.container_sealed)
	assert_true(jaba.kept_overboard, "it floats: a fall never takes it")
	assert_eq(jaba.stack_size, 1)
	assert_eq(jaba.uses.size(), 1)
	assert_eq(jaba.uses[0].action, ItemUseData.UseAction.OPEN)
	assert_gt(jaba.uses[0].time_s, 0.0, "opening is a short hold")
	assert_lte(jaba.uses[0].time_s, 3.0)
	assert_eq(tuning.max_stacks, 4)
	assert_eq(tuning.spoil_factor, 1.0, "decided: sealed keeps thieves out, not time")
	var recipe := GameState.content.get_entry(&"recipes", OPEN) as RecipeData
	assert_true(recipe.ground_craft, "made on the ground: a reef has no bench")
	assert_eq(recipe.inputs, {CLOTH: 1, ROPE: 1} as Dictionary[StringName, int])
	assert_eq(recipe.ground_in_hand_ids, [CLOTH] as Array[StringName])
	assert_eq(recipe.dismantle_returns, {CLOTH: 1, ROPE: 1} as Dictionary[StringName, int])
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("jaba"), line)


func test_a_bundle_is_one_slot_that_weighs_what_it_holds() -> void:
	var inventory := _inventory()
	inventory.add(FISH, 2)
	inventory.add(&"coco", 1)
	inventory.add(&"driftwood", 3)
	var loose: float = inventory.weight()
	var index: int = _bundle(inventory, [FISH, &"coco", &"driftwood"])
	assert_almost_eq(inventory.weight(), loose + _item(JABA).weight, 0.001)
	var used: int = 0
	for slot: InventorySlot in inventory.slots:
		if not slot.is_empty():
			used += 1
	assert_eq(used, 1, "three stacks in one slot")
	assert_eq(inventory.slots[index].bundle.size(), 3)
	assert_eq(inventory.count_id(FISH), 0, "nothing counts what is inside")
	assert_eq(inventory.count_tag(DataEnums.ItemTag.FOOD), 0)
	assert_false(inventory.remove_id(FISH, 1))


func test_gulls_crabs_and_thieves_find_no_food_in_it() -> void:
	var inventory := _inventory()
	inventory.add(FISH, 2)
	assert_eq(inventory.held_food(), FISH, "loose fish is what a gull takes")
	_bundle(inventory, [FISH])
	assert_eq(inventory.held_food(), &"", "tied up, there is nothing to swoop on")
	assert_eq(inventory.take_tag(DataEnums.ItemTag.FOOD, 5), [] as Array[StringName], "nor for a thief to carry off")
	assert_eq(inventory.slots[_slot_of(inventory, JABA)].bundle[0].count, 2)


func test_food_inside_keeps_turning_at_the_same_pace() -> void:
	var inventory := _inventory()
	var fish := _item(FISH)
	inventory.add(FISH, 1)
	var index: int = _bundle(inventory, [FISH])
	var inner: InventorySlot = inventory.slots[index].bundle[0]
	inventory.spoil(100.0)
	assert_almost_eq(inner.spoil_left_s, fish.spoil_s - 100.0 * tuning.spoil_factor, 0.001)
	inventory.spoil(fish.spoil_s)
	assert_eq(Spoilage.state(fish, inner), Spoilage.State.PODRIDO)
	assert_eq(Jaba.open(inventory, index), 1)
	assert_eq(Spoilage.state(fish, inventory.slots[_slot_of(inventory, FISH)]), Spoilage.State.PODRIDO, "it comes out as it is")


func test_opening_brings_everything_back_and_leaves_the_cloth() -> void:
	var inventory := _inventory()
	inventory.add(FISH, 2)
	inventory.add(&"knife", 1)
	var knife: InventorySlot = inventory.slots[_slot_of(inventory, &"knife")]
	knife.uses_left = 7
	inventory.slots[_slot_of(inventory, FISH)].spoil_left_s = 333.0
	var index: int = _bundle(inventory, [FISH, &"knife"])
	assert_eq(inventory.bundle_room(index), 3)
	assert_eq(Jaba.open(inventory, index), 3)
	assert_eq(inventory.count_id(FISH), 2)
	assert_almost_eq(inventory.slots[_slot_of(inventory, FISH)].spoil_left_s, 333.0, 0.001)
	assert_eq(inventory.slots[_slot_of(inventory, &"knife")].uses_left, 7, "a half-used tool comes out half used")
	assert_eq(inventory.count_id(JABA), 0)
	assert_eq(inventory.count_id(tuning.leaves_item_id), 1, "the cloth is left; the rope stays in the knots")
	assert_eq(inventory.count_id(ROPE), 0)


func test_what_does_not_fit_stays_tied_up() -> void:
	var inventory := _inventory()
	inventory.add(FISH, 1)
	inventory.add(&"coco", 1)
	var index: int = _bundle(inventory, [FISH, &"coco"])
	# Every other slot taken by something that stacks with neither.
	var fillers: Array[StringName] = [&"knife", &"machete", &"pliers", &"compass", &"mirror", &"binoculars", &"lighter", &"spear", &"net", &"snare", &"charts"]
	for id: StringName in fillers:
		inventory.tuning = inventory.tuning.duplicate() as CraftingTuning
		inventory.tuning.weight_limit = 1000.0
		assert_eq(inventory.add(id, 1), 1, String(id))
	assert_eq(inventory.bundle_room(index), 0)
	assert_eq(Jaba.open(inventory, index), 0)
	assert_eq(inventory.slots[index].bundle.size(), 2, "still sealed")
	inventory.remove_id(&"charts", 1)
	assert_eq(inventory.bundle_room(index), 1)
	assert_eq(Jaba.open(inventory, index), 1)
	assert_eq(inventory.slots[index].item_id, JABA)
	assert_eq(inventory.slots[index].bundle.size(), 1, "the rest waits for room")


func test_a_bundle_never_holds_a_keepsake_a_secret_or_another_bundle() -> void:
	var inventory := _inventory()
	inventory.add(FISH, 1)
	inventory.add(&"brujula_rota", 1)
	assert_true(Jaba.packable(inventory, _slot_of(inventory, FISH)))
	assert_false(Jaba.packable(inventory, _slot_of(inventory, &"brujula_rota")), "a secret item is not hidden in it")
	var keepsake := KeepsakeData.new()
	keepsake.id = &"test_keepsake"
	keepsake.tags = [DataEnums.ItemTag.KEEPSAKE]
	keepsake.category = ItemData.Category.KEEPSAKE
	inventory.register(keepsake)
	inventory.add(keepsake.id, 1)
	assert_false(Jaba.packable(inventory, _slot_of(inventory, keepsake.id)))
	var index: int = _bundle(inventory, [FISH])
	assert_false(Jaba.packable(inventory, index))
	assert_false(Jaba.packable(inventory, -1))
	assert_null(inventory.take_stack(index), "a sealed bundle is never taken apart as a stack")


func test_the_bundle_crosses_the_wire_with_what_is_inside() -> void:
	var host := _inventory()
	host.add(FISH, 2)
	host.add(&"knife", 1)
	host.spoil(_item(FISH).spoil_s * 0.8)
	var index: int = _bundle(host, [FISH, &"knife"])
	var client := _inventory()
	client.from_net(host.to_net())
	var theirs: InventorySlot = client.slots[index]
	assert_eq(theirs.item_id, JABA)
	assert_eq(theirs.bundle.size(), 2)
	assert_eq(theirs.bundle[0].item_id, FISH)
	assert_eq(theirs.bundle[0].count, 2)
	assert_eq(Spoilage.state(_item(FISH), theirs.bundle[0]), Spoilage.State.PASADO)
	assert_eq(theirs.bundle[1].uses_left, _item(&"knife").durability)
	assert_eq(client.to_net(), host.to_net())
	assert_eq(Jaba.contents_line(client, theirs, "es"), "2 %s, 1 %s" % [_item(FISH).name_es, _item(&"knife").name_es])
	# A forged message: junk inside is dropped, never a bundle in a bundle, never more than the cap.
	var forged: Array = [[String(JABA), 1, 0, [["fish_raw", 1, 0], "junk", [1, 2, 3], [String(JABA), 1, 0, [["coco", 1, 0]]]]]]
	client.from_net(forged)
	assert_eq(client.slots[0].bundle.size(), 2)
	assert_eq(client.slots[0].bundle[1].bundle.size(), 0)
	var many: Array = []
	for i: int in 40:
		many.append(["coco", 1, 2])
	client.from_net([[String(JABA), 1, 0, many]])
	assert_eq(client.slots[0].bundle.size(), Inventory.BUNDLE_NET_MAX)


func test_whoever_searches_you_opens_it() -> void:
	var inventory := _inventory()
	inventory.add(&"lighter", 1)
	inventory.add(FISH, 1)
	var index: int = _bundle(inventory, [&"lighter", FISH])
	var taken: Array[StringName] = inventory.take_capability(DataEnums.Capability.LIGHT_FIRE, DataEnums.ItemTag.KEEPSAKE)
	assert_eq(taken, [&"lighter"] as Array[StringName], "a capture takes the fire source out of the bundle")
	assert_eq(inventory.slots[index].bundle.size(), 1)
	assert_eq(inventory.slots[index].bundle[0].item_id, FISH)


func test_two_players_hand_a_bundle_over_whole() -> void:
	var giver := _inventory()
	var taker := _inventory()
	giver.add(FISH, 2)
	var index: int = _bundle(giver, [FISH])
	assert_true(giver.hand_unit(index, taker))
	assert_eq(giver.count_id(JABA), 0)
	var theirs: InventorySlot = taker.slots[_slot_of(taker, JABA)]
	assert_eq(theirs.bundle.size(), 1)
	assert_eq(theirs.bundle[0].count, 2)


func test_one_player_ties_a_bundle_on_the_reef_and_opens_it() -> void:
	var reef := FoodReef.new()
	await reef.land(self, settings_path)
	var body := reef.body
	var recipe := GameState.content.get_entry(&"recipes", OPEN) as RecipeData
	assert_eq(reef.built().workbench.x, -1, "the reef has no bench")
	body.inventory.add(ROPE, 1)
	body.inventory.add(FISH, 2)
	body.inventory.add(&"coco", 1)
	reef.stand_on(reef.built().landing_cells()[0])
	assert_null(body.crafter.ground_recipe(body.position), "no cloth in hand: no bundle")
	reef.in_hand(CLOTH, 1)
	reef.let_go()
	assert_eq(body.crafter.ground_recipe(body.position), recipe)
	reef.hold(recipe.time_s)
	reef.let_go()
	var opened: Array[Node2D] = reef.structures(OPEN)
	assert_eq(opened.size(), 1)
	if opened.is_empty():
		return
	var open := opened[0] as JabaAbierta
	assert_eq(body.inventory.count_id(CLOTH), 0)
	assert_eq(body.inventory.count_id(ROPE), 0)
	# Empty-handed at an empty one: only picking it up again is offered.
	body.held_slot = -1
	assert_eq(open.point_prompt(body), &"")
	assert_true(open.can_dismantle())
	# The stack in hand goes in whole, one press each.
	body.held_slot = _slot_of(body.inventory, FISH)
	assert_eq(open.point_prompt(body), JabaAbierta.PROMPT_PUT)
	assert_eq(open.point_hold(body), 0.0)
	assert_eq(reef.pick(), open.interactable, "the bundle answers the press")
	reef.hold(0.2)
	reef.let_go()
	assert_eq(open.count, 1)
	assert_eq(body.inventory.count_id(FISH), 0)
	assert_false(open.can_dismantle(), "not picked up with things on it")
	body.held_slot = _slot_of(body.inventory, &"coco")
	reef.hold(0.2)
	reef.let_go()
	assert_eq(open.count, 2)
	# Nothing in hand: tie it, a hold.
	body.held_slot = -1
	assert_eq(open.point_prompt(body), JabaAbierta.PROMPT_TIE)
	assert_eq(open.point_hold(body), tuning.tie_hold_s)
	reef.hold(tuning.tie_hold_s - 0.3)
	assert_eq(body.inventory.count_id(JABA), 0, "letting go early ties nothing")
	reef.let_go()
	reef.hold(tuning.tie_hold_s + 0.1)
	reef.let_go()
	assert_eq(body.inventory.count_id(JABA), 1)
	assert_true(open.is_queued_for_deletion(), "the open bundle left the ground")
	var index: int = _slot_of(body.inventory, JABA)
	assert_eq(body.inventory.slots[index].bundle.size(), 2)
	assert_eq(body.inventory.held_food(), &"", "nothing for the gulls")
	# The use button opens it (the host's use, as the strip sends it).
	assert_eq(ItemUser.check(body, index, 0), ItemUser.Reason.OK)
	assert_true(reef.session.use_for(1, index, 0, 0))
	assert_eq(body.inventory.count_id(FISH), 2)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_eq(body.inventory.count_id(JABA), 0)
	assert_eq(body.inventory.count_id(CLOTH), 1)


func test_an_open_bundle_fills_at_four_and_an_empty_one_is_picked_up() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	var open := JabaAbierta.new()
	session.add_child(open)
	open.set_meta(SitePlacer.RECIPE_META, OPEN)
	open.global_position = body.global_position
	var dismantle := open.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_true(dismantle.usable_by(body), "empty: its cloth and rope can be picked up")
	for id: StringName in [FISH, &"coco", &"driftwood", &"mango", &"salt"]:
		body.inventory.add(id, 1)
	var put: int = 0
	for id: StringName in [FISH, &"coco", &"driftwood", &"mango", &"salt"]:
		body.held_slot = _slot_of(body.inventory, id)
		if open.put(body):
			put += 1
	assert_eq(put, tuning.max_stacks)
	assert_eq(open.count, tuning.max_stacks)
	assert_eq(body.inventory.count_id(&"salt"), 1, "the fifth stays in the pocket")
	assert_eq(open.point_prompt(body), JabaAbierta.PROMPT_TIE, "full: the only thing left is to tie it")
	assert_false(dismantle.usable_by(body))
	assert_true(open.tie(body))
	assert_eq(body.inventory.slots[_slot_of(body.inventory, JABA)].bundle.size(), tuning.max_stacks)
