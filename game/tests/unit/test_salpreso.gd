extends GutTest
## salpreso (crafting-inventory "Spoilage", "Salting", "Drying rack"; inventory-hud "Freshness on the
## item line"; island-generation "Salt crusts and the old net"), with exactly 1 player, offline: food
## turns pasado and then podrido per stack while carried (at sea too), gives less and then harms,
## says so on the item line; salt from the reef's crusts and a rack built on the ground with no
## bench turn the catch into food that never spoils.

const T := DataEnums.Terrain
const FISH: StringName = &"fish_raw"
const SALAO: StringName = &"pescado_salao"
const SALT: StringName = &"salt"
const RACK: StringName = &"tendedero"

var settings_path: String = UserTmp.path("test_salpreso_settings.cfg")
var tuning: FoodTuning = FoodTuning.standard()
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	EffectApplier.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _fish() -> ItemData:
	return GameState.content.get_entry(&"items", FISH) as ItemData


func _inventory() -> Inventory:
	var inventory := Inventory.new()
	add_child_autofree(inventory)
	return inventory


func test_every_item_that_spoils_is_food_and_the_preserved_ones_never_do() -> void:
	var spoiling: int = 0
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		assert_gte(item.spoil_s, 0.0, String(id))
		if item.spoil_s > 0.0:
			spoiling += 1
			assert_true(item.tags.has(DataEnums.ItemTag.FOOD), "%s spoils, so it is food" % id)
			# Generous: nothing turns in under a quarter of a day (a day is 720 s).
			assert_gte(item.spoil_s * tuning.pasado_below, 180.0, String(id))
		if not item.dries_into.is_empty():
			assert_gt(item.dry_time_s, 0.0, String(id))
			assert_eq((GameState.content.get_entry(&"items", item.dries_into) as ItemData).spoil_s, 0.0, "what %s dries into keeps" % id)
	assert_gte(spoiling, 8)
	for id: StringName in [SALAO, &"canned_food", &"coco", SALT]:
		assert_eq((GameState.content.get_entry(&"items", id) as ItemData).spoil_s, 0.0, String(id))


func test_a_stack_turns_pasado_then_podrido() -> void:
	var inventory := _inventory()
	var fish := _fish()
	assert_eq(inventory.add(FISH, 1), 1)
	var slot := inventory.slots[0]
	assert_eq(slot.spoil_left_s, fish.spoil_s, "a fresh unit has the item's whole time")
	assert_eq(Spoilage.state(fish, slot), Spoilage.State.FRESH)
	watch_signals(inventory)
	inventory.spoil(fish.spoil_s * (1.0 - tuning.pasado_below) - 1.0)
	assert_eq(Spoilage.state(fish, slot), Spoilage.State.FRESH)
	assert_signal_emit_count(inventory, "changed", 0, "no word while nothing turns")
	inventory.spoil(2.0)
	assert_eq(Spoilage.state(fish, slot), Spoilage.State.PASADO)
	assert_signal_emit_count(inventory, "changed", 1)
	inventory.spoil(fish.spoil_s)
	assert_eq(Spoilage.state(fish, slot), Spoilage.State.PODRIDO)
	assert_eq(slot.spoil_left_s, 0.0)
	assert_eq(inventory.count_id(FISH), 1, "rotten food stays in the slot")


func test_freshness_is_per_stack_and_a_new_unit_averages_in() -> void:
	var inventory := _inventory()
	var fish := _fish()
	inventory.add(FISH, 1)
	inventory.spoil(fish.spoil_s * 0.5)
	inventory.add(FISH, 1)
	assert_eq(inventory.slots[0].count, 2, "one stack")
	assert_almost_eq(inventory.slots[0].spoil_left_s, fish.spoil_s * 0.75, 0.001)
	inventory.add(&"driftwood", 1)
	inventory.spoil(10.0)
	assert_eq(inventory.slots[1].spoil_left_s, 0.0, "wood has no clock")


func test_the_host_form_carries_freshness_in_percent_and_only_for_food_that_spoils() -> void:
	var host := _inventory()
	var fish := _fish()
	host.add(FISH, 2)
	host.add(&"driftwood", 1)
	assert_eq(host.to_net()[0], ["fish_raw", 2, 0, 100])
	assert_eq(host.to_net()[1], ["driftwood", 1, 0], "an item that never spoils is sent as before")
	host.spoil(fish.spoil_s * 0.7)
	assert_eq(host.to_net()[0][3], 30)
	var client := _inventory()
	client.from_net(host.to_net())
	assert_almost_eq(client.slots[0].spoil_left_s, fish.spoil_s * 0.3, 0.001)
	assert_eq(Spoilage.state(fish, client.slots[0]), Spoilage.State.PASADO)
	host.spoil(fish.spoil_s)
	client.from_net(host.to_net())
	assert_eq(Spoilage.state(fish, client.slots[0]), Spoilage.State.PODRIDO)
	client.from_net([["fish_raw", 1, 0]])
	assert_eq(client.slots[0].spoil_left_s, fish.spoil_s, "an old three-number entry is fresh")
	client.from_net([["fish_raw", 1, 0, "x"], ["fish_raw", 1, 0, 100, 1]])
	assert_eq(client.slots[0].spoil_left_s, fish.spoil_s)
	assert_true(client.slots[1].is_empty(), "a malformed entry leaves its slot empty")


func test_a_unit_handed_over_keeps_its_freshness() -> void:
	var mine := _inventory()
	var yours := _inventory()
	var fish := _fish()
	mine.add(FISH, 1)
	mine.spoil(fish.spoil_s * 0.8)
	assert_true(mine.hand_unit(0, yours))
	assert_almost_eq(yours.slots[0].spoil_left_s, fish.spoil_s * 0.2, 0.001)


func test_one_player_eats_it_fresh_pasado_and_podrido() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var fish := _fish()
	EffectApplier.roll = func() -> float: return 0.99  # the raw fish's own poison never lands
	var gains: Array[float] = []
	for left: float in [1.0, tuning.pasado_below * 0.5, 0.0]:
		body.meters.hunger = 10.0
		var slot: int = reef.in_hand(FISH)
		body.inventory.slots[slot].spoil_left_s = fish.spoil_s * left
		assert_true(ItemUser.use(body, slot, 0))
		gains.append(body.meters.hunger - 10.0)
	assert_almost_eq(gains[0], 30.0, 0.001)
	assert_almost_eq(gains[1], 30.0 * tuning.pasado_gain_factor, 0.001)
	assert_almost_eq(gains[2], 30.0 * tuning.podrido_gain_factor, 0.001)
	# Podrido also harms: the tuning's health loss, over its seconds.
	var harm: EffectData = tuning.podrido_effects[0]
	var before: float = body.meters.health
	for i: int in ceili(harm.duration_s) + 1:
		body.call(&"_tick_meters", 1.0)
	assert_almost_eq(before - body.meters.health, -harm.amount, 1.0, "the rotten fish cost health")


func test_the_item_line_names_the_state() -> void:
	var words := HudText.load_default()
	assert_eq(Spoilage.label("Pescado crudo", Spoilage.State.FRESH, words), "Pescado crudo")
	assert_eq(Spoilage.label("Pescado crudo", Spoilage.State.PASADO, words), "Pescado crudo (pasao)")
	assert_eq(Spoilage.label("Raw fish", Spoilage.State.PODRIDO, words, "en"), "Raw fish (rotten)")
	var eat: ItemUseData = _fish().uses[0]
	assert_same(Spoilage.action_for(eat, Spoilage.State.FRESH), eat, "fresh food is used as its data says")
	var turned: ItemUseData = Spoilage.action_for(eat, Spoilage.State.PODRIDO)
	assert_eq(turned.effects.size(), eat.effects.size() + tuning.podrido_effects.size())
	assert_almost_eq(eat.effects[0].amount, 30.0, 0.001, "the item's own data is untouched")


func test_carried_food_spoils_on_the_island_and_at_sea() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var slot: int = reef.in_hand(FISH)
	var fish := _fish()
	body.call(&"_tick_meters", 10.0)
	assert_almost_eq(body.inventory.slots[slot].spoil_left_s, fish.spoil_s - 10.0, 0.001)
	body.left_island = true
	body.call(&"_tick_meters", 10.0)
	assert_almost_eq(body.inventory.slots[slot].spoil_left_s, fish.spoil_s - 20.0, 0.001, "the clock runs at sea")
	body.left_island = false
	# The stack is the body's: landing on the next island moves the body and keeps its freshness.
	var island: GeneratedIsland = ReefSamples.dressed(1)
	reef.session.travel_to(String(FoodReef.REEF), 3, island.island_hash, {1: FoodReef.ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_almost_eq(reef.session.body(1).inventory.slots[slot].spoil_left_s, fish.spoil_s - 20.0, 1.0, "freshness survives the landing")


func test_the_reef_has_salt_and_salting_keeps_the_catch() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var crusts: Array[WorldItem] = reef.pickups(SALT)
	assert_between(crusts.size(), 1, tuning.salt_spots, "salt crusts on the reef")
	assert_almost_eq(crusts[0].harvest_hold_s, tuning.salt_hold_s, 0.001, "scraped with a hold")
	body.global_position = crusts[0].global_position
	crusts[0].interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(SALT), tuning.salt_units)
	# No fish: the use is refused and names what is missing.
	var salt_slot: int = reef.in_hand(SALT, 0)
	var plan := UsePlan.choose(body, salt_slot, reef.session)
	assert_eq(ItemUser.check(body, salt_slot, plan.use_index), ItemUser.Reason.CONDITION)
	body.inventory.add(&"lobster", 1)
	plan = UsePlan.choose(body, salt_slot, reef.session)
	assert_eq(ItemUser.check(body, salt_slot, plan.use_index), ItemUser.Reason.OK, "the use that fits what is carried")
	assert_true(ItemUser.use(body, salt_slot, plan.use_index))
	assert_eq(body.inventory.count_id(&"lobster"), 0)
	assert_eq(body.inventory.count_id(SALAO), 1)
	assert_eq(body.inventory.count_id(SALT), tuning.salt_units - 1, "one handful per piece")
	body.call(&"_tick_meters", 5000.0)
	for held: InventorySlot in body.inventory.slots:
		if held.item_id == SALAO:
			assert_eq(Spoilage.state(body.inventory.item_for(SALAO), held), Spoilage.State.FRESH)


# la-sal: salt keeps a sound catch, never a podrido one, and takes the sound stack when both are carried.
func test_salt_and_the_fishermans_craft_refuse_a_rotten_catch() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var salt_slot: int = reef.in_hand(SALT, 3)
	body.inventory.add(FISH, 1, -1, 0.0)
	assert_eq(body.inventory.count_id(FISH), 1)
	assert_eq(body.inventory.count_id(FISH, true), 0, "rotten")
	var plan := UsePlan.choose(body, salt_slot, reef.session)
	assert_eq(ItemUser.check(body, salt_slot, plan.use_index), ItemUser.Reason.CONDITION)
	assert_false(ItemUser.use(body, salt_slot, plan.use_index))
	var craft := GameState.content.get_entry(&"recipes", SALAO) as RecipeData
	assert_false(body.crafter.can_craft(craft), "nor does the Pescador's craft take it")
	# A sound lobster beside it is the one salted.
	body.inventory.add(&"lobster", 1)
	assert_true(body.crafter.can_craft(craft))
	plan = UsePlan.choose(body, salt_slot, reef.session)
	assert_true(ItemUser.use(body, salt_slot, plan.use_index))
	assert_eq(body.inventory.count_id(&"lobster"), 0)
	assert_eq(body.inventory.count_id(FISH), 1, "the rotten fish is still there")
	assert_eq(body.inventory.count_id(SALAO), 1)


func test_the_fishermans_craft_takes_only_a_raw_catch() -> void:
	var inventory := _inventory()
	var craft := GameState.content.get_entry(&"recipes", SALAO) as RecipeData
	var catch_ids: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"items"):
		if (GameState.content.get_entry(&"items", id) as ItemData).tags.has(DataEnums.ItemTag.CATCH):
			catch_ids.append(id)
	catch_ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(catch_ids, [&"crab_raw", &"fish_raw", &"lobster"] as Array[StringName], "what the salt and the rack take")
	assert_eq(craft.input_tags, {DataEnums.ItemTag.CATCH: 1} as Dictionary[DataEnums.ItemTag, int])
	inventory.add(&"sancocho", 1)
	inventory.add(&"hutia_raw", 1)
	inventory.add(FISH, 1)
	assert_eq(inventory.take_tag(DataEnums.ItemTag.CATCH, 1, true), [FISH] as Array[StringName], "never the finished pot")


func test_one_player_builds_a_rack_on_the_reef_and_dries_the_catch() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var recipe := GameState.content.get_entry(&"recipes", RACK) as RecipeData
	assert_eq(reef.built().workbench.x, -1, "the reef has no bench")
	body.inventory.add(&"driftwood", 2)
	reef.stand_on(reef.built().landing_cells()[0])
	assert_null(body.crafter.ground_recipe(body.position), "wood alone, nothing in hand: no rack")
	reef.in_hand(FISH, 2)
	reef.let_go()
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "with the catch in hand")
	reef.hold(recipe.time_s)
	reef.let_go()
	var racks: Array[Node2D] = reef.structures(RACK)
	assert_eq(racks.size(), 1)
	if racks.is_empty():
		return
	var rack := racks[0] as Tendedero
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
	rack.set_physics_process(false)
	rack.climate = ClimateState.new()
	assert_eq(rack.point_prompt(body), Tendedero.PROMPT_HANG)
	rack.interactable.interacted.emit(body)
	assert_eq(rack.count, 2)
	assert_eq(body.inventory.count_id(FISH), 0)
	assert_eq(rack.point_prompt(body), Tendedero.PROMPT_TAKE)
	var dry_s: float = _fish().dry_time_s
	# Night and rain do not dry.
	rack.climate.phase = DataEnums.DayPhase.NIGHT
	rack.advance(dry_s)
	rack.climate.phase = DataEnums.DayPhase.DAY
	rack.climate.weather_id = &"squall"
	rack.advance(dry_s)
	assert_false(rack.dried)
	rack.climate.weather_id = &"calm"
	rack.advance(dry_s - 1.0)
	assert_false(rack.dried)
	rack.advance(1.5)
	assert_true(rack.dried)
	rack.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(SALAO), 2)
	assert_eq(rack.count, 0)
	assert_eq(rack.point_prompt(body), &"", "an empty rack offers nothing to empty hands")


func test_fish_hung_too_late_rots_on_the_line() -> void:
	var rack := Tendedero.new()
	add_child_autofree(rack)
	rack.set_physics_process(false)
	rack.climate = ClimateState.new()
	rack.climate.phase = DataEnums.DayPhase.NIGHT
	rack.item_id = FISH
	rack.count = 1
	rack.dry_left_s = _fish().dry_time_s
	rack.spoil_left_s = 30.0
	rack.advance(40.0)
	rack.climate.phase = DataEnums.DayPhase.DAY
	rack.advance(_fish().dry_time_s * 2.0)
	assert_false(rack.dried, "rotten fish never dries")
	var inventory := _inventory()
	assert_eq(inventory.add(FISH, 1, -1, rack.spoil_left_s), 1)
	assert_eq(Spoilage.state(_fish(), inventory.slots[0]), Spoilage.State.PODRIDO)
