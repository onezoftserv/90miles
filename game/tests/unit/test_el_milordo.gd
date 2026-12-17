extends GutTest
## el-milordo (balsero-lore "The milordo"): the galley's sugar and the milordo it makes load,
## validate and carry the numbers of docs/ITEMS.md. The sugar is a material with one use, Batir: with
## a rain cup in the bag it takes the cup and gives a milordo, anywhere, with no bench. The milordo is
## a drink, +20 thirst and +3 Ánimo once a day, that is no meal, carries no water tag and never
## stands a downed teammate up. The freighter's galley lays 1 to 2 sugars by its hull.

const SUGAR: StringName = &"azucar"
const MILORDO: StringName = &"milordo"
const RAIN_CUP: StringName = &"rain_cup"
const SEAWATER_CUP: StringName = &"seawater_cup"
const HULL: StringName = &"casco_carguero"
const UA := ItemUseData.UseAction
const KIND := EffectData.Kind
const CUBAN_SPEECH: PackedStringArray = ["pa'", "na'", "to'", "'tá", "chin", "poquitico"]


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func test_the_sugar_is_a_material_that_stacks_to_five_and_never_spawns_by_tag() -> void:
	var sugar := _item(SUGAR)
	assert_not_null(sugar, "the sugar ships")
	if sugar == null:
		return
	assert_eq(sugar.category, ItemData.Category.MATERIAL)
	assert_eq(sugar.stack_size, 5)
	assert_eq(sugar.spawn_weight, 0.0, "only the galley lays it")
	assert_eq(sugar.short_name_es, "azúcar")
	assert_eq(sugar.short_name_en, "sugar")
	assert_eq(sugar.uses.size(), 1, "one use, and it is no meal")


func test_batir_takes_a_rain_cup_and_gives_a_milordo() -> void:
	var sugar := _item(SUGAR)
	if sugar == null or sugar.uses.is_empty():
		fail_test("no sugar use")
		return
	var use: ItemUseData = sugar.uses[0]
	assert_eq(use.action, UA.MIX, "Batir")
	assert_eq(use.time_s, 5.0, "5 s, as ITEMS.md times the craft")
	assert_true(use.spends_use, "the sugar goes into it")
	assert_eq(use.conditions.size(), 1)
	if use.conditions.size() == 1:
		var has: ConditionData = use.conditions[0]
		assert_eq(has.kind, ConditionData.Kind.HAS_ITEM, "needs a cup in the bag")
		assert_eq(has.ref_id, RAIN_CUP, "a rain cup, never a seawater cup")
	var taken: Array[StringName] = []
	var given: Array[StringName] = []
	for effect: EffectData in use.effects:
		match effect.kind:
			KIND.TAKE_ITEM:
				taken.append(effect.ref_id)
			KIND.GIVE_ITEM:
				given.append(effect.ref_id)
			_:
				fail_test("Batir only takes the cup and gives the milordo, not %s" % effect.kind)
	assert_eq(taken, [RAIN_CUP] as Array[StringName], "the cup goes into it")
	assert_eq(given, [MILORDO] as Array[StringName], "a milordo comes out")
	assert_false(taken.has(SEAWATER_CUP))


func test_the_milordo_is_a_drink_that_cheers_once_a_day() -> void:
	var milordo := _item(MILORDO)
	assert_not_null(milordo, "the milordo ships")
	if milordo == null:
		return
	assert_eq(milordo.category, ItemData.Category.WATER)
	assert_false(milordo.tags.has(DataEnums.ItemTag.WATER), "no water tag: it fills no recipe that wants water")
	assert_false(milordo.tags.has(DataEnums.ItemTag.FOOD), "no meal")
	assert_eq(milordo.stack_size, 4, "stacks like the rain cup")
	assert_eq(milordo.spawn_weight, 0.0, "made, never found")
	assert_eq(milordo.uses.size(), 1, "drunk by the one who holds it; it never stands a teammate up")
	if milordo.uses.is_empty():
		return
	var drink: ItemUseData = milordo.uses[0]
	assert_eq(drink.action, UA.DRINK)
	assert_false(drink.can_target_others)
	assert_false(ItemUser.action_revives(drink), "never revives")
	var gains: Dictionary[int, float] = {}
	var limits: Dictionary[int, EffectData.Limit] = {}
	for effect: EffectData in drink.effects:
		assert_eq(effect.kind, KIND.METER_ADD, "only meter gains")
		gains[effect.meter] = effect.amount
		limits[effect.meter] = effect.limit
	assert_eq(gains.get(DataEnums.Meter.THIRST, 0.0), 20.0, "+20 thirst")
	assert_eq(gains.get(DataEnums.Meter.MORALE, 0.0), 3.0, "+3 Ánimo")
	assert_eq(limits.get(DataEnums.Meter.MORALE, EffectData.Limit.NONE), EffectData.Limit.ONCE_PER_DAY, "once a day")
	assert_eq(limits.get(DataEnums.Meter.THIRST, EffectData.Limit.NONE), EffectData.Limit.NONE, "the thirst every time")
	assert_false(gains.has(DataEnums.Meter.HUNGER), "no hunger")
	assert_false(gains.has(DataEnums.Meter.ENERGY), "no energy")


func test_the_galley_lays_one_or_two_sugars_by_the_hull() -> void:
	var hull := GameState.content.get_entry(&"pois", HULL) as PoiData
	assert_not_null(hull)
	if hull == null:
		return
	var found: SpawnEntryData = null
	for entry: SpawnEntryData in hull.loot:
		if entry.ref_id == SUGAR:
			found = entry
	assert_not_null(found, "the hull's loot holds the sugar")
	if found == null:
		return
	assert_eq(found.count, Vector2i(1, 2), "1 to 2")
	assert_eq(found.group, &"cocina", "from the galley, with the pot and the cans")


func test_the_verb_is_named_in_both_languages() -> void:
	var words := HudText.load_default()
	assert_eq(words.use_verb(UA.MIX, "es"), "Batir")
	assert_eq(words.use_verb(UA.MIX, "en"), "Stir")


func test_descriptions_in_both_languages_and_cuban_speech() -> void:
	for id: StringName in [SUGAR, MILORDO]:
		var item := _item(id)
		if item == null:
			fail_test("%s missing" % id)
			continue
		for text: String in [item.name_es, item.name_en, item.description_es, item.description_en]:
			assert_false(text.strip_edges().is_empty(), "%s has every name and description" % id)
		var spoken := false
		for word: String in CUBAN_SPEECH:
			spoken = spoken or item.description_es.contains(word)
		assert_true(spoken, "%s talks like Cuba" % id)
	assert_true(_item(MILORDO).description_es.contains("una vez al día"), "the card says once a day")


func test_the_validator_reports_nothing_for_them() -> void:
	var problems: PackedStringArray = []
	for line: String in ContentValidator.validate(GameState.content):
		if line.begins_with("items/azucar") or line.begins_with("items/milordo") or line.begins_with("pois/casco_carguero"):
			problems.append(line)
	assert_eq(problems, PackedStringArray())
