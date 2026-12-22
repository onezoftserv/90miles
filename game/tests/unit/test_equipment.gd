extends GutTest
## equipment (crafting-inventory "Worn items"), solo and offline: an item with an equip slot works
## only while worn, one per slot, put on and taken off with its own use; an item with no slot works
## while carried. What it changes is read where the rule lives: speed, heat, swim thirst, building,
## the stern line's bites and the life vest's float. A squall takes a worn yarey hat.

const HAT: StringName = &"straw_hat"
const RED_HAT: StringName = &"sombrero_cinta_roja"
const FINS: StringName = &"fins"
const SANDALS: StringName = &"sandals"
const VEST: StringName = &"life_vest"
const WETSUIT: StringName = &"wetsuit_top"
const PLIERS: StringName = &"pliers"
const LURE: StringName = &"lure"
const KEY: StringName = &"llave_almendron"
const SQUALL: StringName = &"squall"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _slot_of(inventory: Inventory, id: StringName) -> int:
	for index: int in inventory.slots.size():
		if inventory.slots[index].item_id == id:
			return index
	return -1


func _bag() -> Inventory:
	var inventory := Inventory.new()
	autofree(inventory)
	return inventory


# A body in a 1-player session, its bag emptied.
func _body() -> PlayerBody:
	var body := CrossingRig.make_session(self, 1).body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func test_every_wearable_has_a_wear_use_and_only_wearables_do() -> void:
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		if item == null:
			continue
		var wears: int = 0
		for use: ItemUseData in item.uses:
			if Equipo.wears(use):
				wears += 1
				assert_false(use.spends_use, "%s: putting it on spends nothing" % id)
				assert_true(use.effects.is_empty(), "%s: the wear use has no effects of its own" % id)
		if item.equip_slot == ItemData.EquipSlot.NONE:
			assert_eq(wears, 0, "%s has no equip slot, so nothing to put on" % id)
		else:
			assert_eq(wears, 1, "%s is worn with one use" % id)
	assert_false(HudText.load_default().use_verb(ItemUseData.UseAction.WEAR).is_empty(), "the verb is named")


func test_one_item_per_slot_and_the_feet_are_shared() -> void:
	var bag := _bag()
	bag.add(FINS, 1)
	bag.add(SANDALS, 1)
	bag.add(HAT, 1)
	var fins: int = _slot_of(bag, FINS)
	var sandals: int = _slot_of(bag, SANDALS)
	var hat: int = _slot_of(bag, HAT)
	assert_false(bag.in_effect(fins), "carried, fins do nothing")
	assert_true(bag.wear(fins))
	assert_true(bag.slots[fins].worn)
	assert_true(bag.in_effect(fins))
	assert_eq(bag.worn_slot(ItemData.EquipSlot.FEET), fins)
	assert_true(bag.wear(sandals), "the sandals go on the same feet")
	assert_false(bag.slots[fins].worn, "so the fins come off")
	assert_eq(bag.worn_slot(ItemData.EquipSlot.FEET), sandals)
	assert_true(bag.wear(hat))
	assert_true(bag.slots[sandals].worn, "a hat is on another slot")
	assert_true(bag.wear(hat), "the same use takes it off")
	assert_false(bag.slots[hat].worn)
	bag.add(&"rope", 1)
	assert_false(bag.wear(_slot_of(bag, &"rope")), "a rope is not worn")
	assert_false(bag.wear(-1))


func test_leaving_the_slot_takes_it_off() -> void:
	var bag := _bag()
	bag.add(HAT, 1)
	var hat: int = _slot_of(bag, HAT)
	bag.wear(hat)
	var stack: InventorySlot = bag.take_stack(hat)
	assert_false(stack.worn, "a stack that moves is off the body")
	assert_false(bag.slots[hat].worn)
	bag.add(HAT, 1)
	hat = _slot_of(bag, HAT)
	assert_false(bag.slots[hat].worn, "picked back up, it is in the bag")
	bag.wear(hat)
	var other := _bag()
	assert_true(bag.hand_unit(hat, other))
	assert_false(other.slots[_slot_of(other, HAT)].worn, "handed over, it arrives in the bag")


func test_a_worn_capability_counts_only_while_worn() -> void:
	var bag := _bag()
	bag.add(VEST, 1)
	assert_eq(bag.capability_slot(DataEnums.Capability.FLOAT_AT_ZERO_ENERGY), -1, "a vest in the bag floats nobody")
	bag.wear(_slot_of(bag, VEST))
	assert_eq(bag.capability_slot(DataEnums.Capability.FLOAT_AT_ZERO_ENERGY), _slot_of(bag, VEST))
	bag.add(&"knife", 1)
	assert_ne(bag.capability_slot(DataEnums.Capability.OPEN_COCONUT), -1, "a tool with no slot works carried")


func test_the_worn_flag_crosses_the_wire() -> void:
	var bag := _bag()
	bag.add(FINS, 1)
	bag.add(&"fish_raw", 1)
	bag.wear(_slot_of(bag, FINS))
	var state: Array = bag.to_net()
	var copy := _bag()
	copy.from_net(state)
	assert_true(copy.slots[_slot_of(copy, FINS)].worn, "the client sees the fins on")
	assert_false(copy.slots[_slot_of(copy, &"fish_raw")].worn)
	assert_eq(copy.to_net(), state, "the round trip is exact")
	# A worn mark on something with no equip slot is malformed and read as not worn.
	var forged: Array = [["rope", 1, 0, true]]
	copy.from_net(forged)
	assert_eq(copy.slots[0].item_id, &"rope")
	assert_false(copy.slots[0].worn)
	copy.from_net([["fins", 1, 0, 5, true, 7]])
	assert_true(copy.slots[0].is_empty(), "an entry too long is dropped")


func test_factors_read_what_is_worn_and_carried() -> void:
	var body := _body()
	var bag := body.inventory
	var water := ModifierData.Context.IN_WATER
	var land := ModifierData.Context.ON_LAND
	bag.add(FINS, 1)
	assert_eq(Equipo.speed_factor(body, true), 1.0, "fins in the bag change nothing")
	bag.wear(_slot_of(bag, FINS))
	assert_almost_eq(Equipo.speed_factor(body, true), 1.3, 0.0001, "worn fins: faster in the water")
	assert_almost_eq(Equipo.speed_factor(body, false), 0.7, 0.0001, "and slower on land")
	bag.add(HAT, 1)
	assert_eq(Equipo.factor(body, ModifierData.Stat.HEAT_GAIN, land), 1.0)
	bag.wear(_slot_of(bag, HAT))
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.HEAT_GAIN, land), 0.7, 0.0001)
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.HEAT_GAIN, ModifierData.Context.ABOARD_VESSEL), 0.7, 0.0001, "a hat works aboard too")
	assert_eq(Equipo.set_value(body, ModifierData.Stat.SWIM_THIRST_FACTOR, water, -1.0), -1.0)
	bag.add(WETSUIT, 1)
	bag.wear(_slot_of(bag, WETSUIT))
	assert_eq(Equipo.set_value(body, ModifierData.Stat.SWIM_THIRST_FACTOR, water, -1.0), 2.0, "the wetsuit sets swim thirst to 2")
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.HEAT_GAIN, land), 0.7 * 1.2, 0.0001, "and adds heat on land")
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.HEAT_GAIN, water), 0.7, 0.0001, "not in the water")
	# A tool works carried, each item once; a keepsake with no slot works carried too.
	bag.add(PLIERS, 1)
	bag.add(PLIERS, 1)
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.BUILD_SPEED, land), 1.5, 0.0001, "two pliers build no faster than one")
	bag.add(KEY, 1)
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.BUILD_SPEED, land), 1.5 * 1.2, 0.0001)
	bag.add(LURE, 1)
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.LINE_FISH_RATE, ModifierData.Context.ABOARD_VESSEL), 2.0, 0.0001)


func test_the_red_band_hat_works_only_on_the_head_and_never_blows_off() -> void:
	var body := _body()
	var bag := body.inventory
	bag.add(RED_HAT, 1)
	var land := ModifierData.Context.ON_LAND
	assert_eq(Equipo.factor(body, ModifierData.Stat.HEAT_GAIN, land), 1.0, "a keepsake with a slot works only worn")
	bag.wear(_slot_of(bag, RED_HAT))
	assert_almost_eq(Equipo.factor(body, ModifierData.Stat.HEAT_GAIN, land), 0.7, 0.0001)
	assert_true(Equipo.blow_off(bag, SQUALL).is_empty(), "its chin cord holds in a squall")
	assert_eq(bag.count_id(RED_HAT), 1)


func test_a_squall_takes_only_a_worn_yarey_hat() -> void:
	var bag := _bag()
	bag.add(HAT, 1)
	assert_true(Equipo.blow_off(bag, SQUALL).is_empty(), "in the bag it stays")
	assert_true(Equipo.at_risk(bag, SQUALL).is_empty())
	bag.wear(_slot_of(bag, HAT))
	assert_eq(Equipo.at_risk(bag, SQUALL), [_item(HAT)] as Array[ItemData])
	assert_true(Equipo.blow_off(bag, &"calm").is_empty(), "calm weather takes nothing")
	assert_eq(Equipo.blow_off(bag, SQUALL), [HAT] as Array[StringName])
	assert_eq(bag.count_id(HAT), 0, "worn in a squall, it goes into the sea")


func test_the_use_puts_it_on_and_takes_it_off() -> void:
	var body := _body()
	body.inventory.add(VEST, 1)
	var slot: int = _slot_of(body.inventory, VEST)
	var plan := UsePlan.choose(body, slot)
	assert_eq(plan.reason, ItemUser.Reason.OK)
	assert_true(Equipo.wears(_item(VEST).uses[plan.use_index]))
	assert_eq(ItemUser.check(body, slot, plan.use_index), ItemUser.Reason.OK)
	assert_true(ItemUser.use(body, slot, plan.use_index))
	assert_true(body.inventory.slots[slot].worn)
	assert_eq(body.inventory.count_id(VEST), 1, "putting it on spends nothing")
	var words := HudText.load_default()
	assert_eq(words.slot_use_verb(_item(VEST).uses[0], body.inventory.slots[slot]), "Quitarse")
	assert_true(ItemUser.use(body, slot, plan.use_index))
	assert_false(body.inventory.slots[slot].worn)
	assert_eq(words.slot_use_verb(_item(VEST).uses[0], body.inventory.slots[slot]), "Ponerse")


func test_the_card_says_what_it_does_worn() -> void:
	var tuning := load("res://resources/item_card_tuning.tres") as ItemCardTuning
	var survival := load("res://resources/survival_tuning.tres") as SurvivalTuning
	var hat: PackedStringArray = ItemCardText.gear_parts(_item(HAT), tuning)
	assert_eq(hat, PackedStringArray(["calor -30%", "la turbonada se lo lleva"]))
	var fins: PackedStringArray = ItemCardText.gear_parts(_item(FINS), tuning, "en")
	assert_eq(fins, PackedStringArray(["swimming +30%", "walking -30%"]), "swimming is in the water anyway")
	var wetsuit: PackedStringArray = ItemCardText.gear_parts(_item(WETSUIT), tuning, "es", ItemCardText.normal_values(survival))
	assert_eq(wetsuit[0], "sed al nadar -33%", "2 against the usual 3")
	assert_true(wetsuit.has("calor +20% en tierra"), str(wetsuit))
	assert_eq(ItemCardText.gear_parts(_item(WETSUIT), tuning)[0], "sed al nadar x2", "with no usual value, the plain factor")
	assert_eq(ItemCardText.gear_parts(_item(PLIERS), tuning), PackedStringArray(["construir +50%"]))
	var body := _body()
	body.inventory.add(HAT, 1)
	var slot: int = _slot_of(body.inventory, HAT)
	var words := HudText.load_default()
	var card := ItemCardText.build(_item(HAT), body.inventory.slots[slot], body, tuning, words)
	var row: int = _row_with(card, "Puesto: calor -30%")
	assert_gt(row, -1, card.text())
	if row > -1:
		assert_eq(card.tone(row), ItemCardText.Tone.DIM, "in the bag it only says what it would do")
	body.inventory.wear(slot)
	card = ItemCardText.build(_item(HAT), body.inventory.slots[slot], body, tuning, words)
	row = _row_with(card, "Puesto: calor -30%")
	assert_gt(row, -1, card.text())
	if row > -1:
		assert_eq(card.tone(row), ItemCardText.Tone.PLAIN, "worn, it is doing it")
	for id: StringName in [HAT, RED_HAT, FINS, SANDALS, WETSUIT, VEST, PLIERS, LURE, KEY]:
		var item := _item(id)
		for locale: String in ["es", "en"]:
			var parts := ItemCardText.gear_parts(item, tuning, locale, ItemCardText.normal_values(survival))
			if parts.is_empty():
				continue
			var lead: String = tuning.word(&"carried_gives" if item.equip_slot == ItemData.EquipSlot.NONE else &"worn", locale)
			parts[0] = lead % parts[0]
			for line: String in ItemCardText.wrap_parts(parts, ItemCardText.LIST, tuning.row_width()):
				assert_false(line.ends_with(ItemCardText.ELLIPSIS), "%s: '%s' is not cut" % [id, line])


func _row_with(card: ItemCardText, text: String) -> int:
	for i: int in card.size():
		if card.lines[i].contains(text):
			return i
	return -1


func test_heat_and_swim_thirst_read_the_context() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	var context := MeterContext.new()
	context.phase = DataEnums.DayPhase.DAY
	context.swimming = true
	var bare: float = SurvivalRules.thirst_drain(context, tuning)
	context.swim_thirst_factor = 2.0
	assert_almost_eq(SurvivalRules.thirst_drain(context, tuning), bare * 2.0 / tuning.thirst_swim_factor, 0.0001)
	var body := _body()
	body.climate.phase = DataEnums.DayPhase.DAY
	body.climate.midday = true
	body.climate.heat_factor = 2.0
	var before: float = body._meter_context().heat_factor
	body.inventory.add(HAT, 1)
	body.inventory.wear(_slot_of(body.inventory, HAT))
	assert_almost_eq(body._meter_context().heat_factor, before * 0.7, 0.0001, "the hat takes 30% off the sun's heat")
	body.inventory.add(WETSUIT, 1)
	body.inventory.wear(_slot_of(body.inventory, WETSUIT))
	assert_eq(body._meter_context().swim_thirst_factor, 2.0)


func test_pliers_carried_make_a_build_faster() -> void:
	var body := _body()
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var bare: float = body.crafter.oficio.work_factor(recipe) if body.crafter.oficio != null else 1.0
	body.inventory.add(PLIERS, 1)
	var with_pliers: float = body.crafter.oficio.work_factor(recipe) if body.crafter.oficio != null else 1.0
	assert_almost_eq(with_pliers, bare * 1.5, 0.0001)


func test_a_solo_rider_in_a_life_vest_floats_with_no_energy() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 60.0, 90.0)
	var body := crossing.body_of(1)
	body.inventory.add(VEST, 1)
	body.meters.energy = 0.0
	crossing.throw_in(1)
	CrossingRig.run(crossing, 3.0)
	assert_lt(body.meters.health, 100.0, "carried in the bag it saves nobody")
	var hurt: float = body.meters.health
	body.inventory.wear(_slot_of(body.inventory, VEST))
	body.meters.energy = 0.0
	CrossingRig.run(crossing, 5.0)
	assert_eq(body.meters.health, hurt, "worn, it keeps the rider afloat")


func test_a_lure_aboard_doubles_the_stern_lines_bites() -> void:
	var plain := CrossingRig.make(self, &"raft", 1, 60.0, 150.0)
	var bites: int = plain.troll.bites.size()
	assert_gt(bites, 0, "a long raft crossing rolls its bites")
	var lured := CrossingRig.make(self, &"raft", 1, 60.0, 150.0)
	lured.body_of(1).inventory.add(LURE, 1)
	assert_eq(CrossingTroll.rate_factor(lured), 2.0)
	lured.troll.roll_bites(lured)
	assert_gt(lured.troll.bites.size(), bites, "a lure aboard brings more bites")
	assert_lte(lured.troll.bites.size(), bites * 2)


func test_the_spool_and_a_stick_rig_a_hand_line() -> void:
	var body := _body()
	body.inventory.add(&"line_spool", 2)
	var slot: int = _slot_of(body.inventory, &"line_spool")
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "no stick, no line")
	body.inventory.add(&"driftwood", 1)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK)
	assert_true(ItemUser.use(body, slot, 0))
	assert_eq(body.inventory.count_id(&"fishing_line"), 1, "a fresh hand line")
	assert_eq(body.inventory.count_id(&"line_spool"), 1, "one spool spent")
	assert_eq(body.inventory.count_id(&"driftwood"), 0, "and the stick")
	var words := HudText.load_default()
	assert_eq(words.use_verb(ItemUseData.UseAction.RIG), "Armar")
