extends GutTest
## las-prendas: the cloth gloves are made of a rag at the bench (they shield the hand from the
## oyster cut only worn, cae-mal), and the sunglasses are what lets the binoculars see in the
## scorching calm's midday glare (WeatherData.binoculars GLARE, read by BINOCULARS_SEE); Fefa sells
## a pair. The rule's pure parts are checked here; test_las_prendas_solo.gd plays them through the shell.

const SWIM: StringName = &"binoculars_swim"


func _body() -> PlayerBody:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)
	return body


func _climate(weather_id: StringName, midday: bool) -> ClimateState:
	var climate := ClimateState.new()
	climate.weather_id = weather_id
	climate.midday = midday
	return climate


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# Re-pinned 2026-12-13 (el-caloron): the heat dome glares like the calm; 2026-12-22 (la-neblina): the
# fog blocks them.
func test_only_the_calm_and_the_heat_dome_glare() -> void:
	for weather_id: StringName in GameState.content.list_ids(&"weather"):
		var weather := GameState.content.get_entry(&"weather", weather_id) as WeatherData
		var expected: WeatherData.Optics = WeatherData.Optics.GLARE if weather_id in [&"calm", &"caloron"] else WeatherData.Optics.CLEAR
		if weather_id == &"neblina":
			expected = WeatherData.Optics.BLOCKED
		assert_eq(weather.binoculars, expected, "%s's binoculars" % weather_id)


func test_the_glare_blinds_bare_eyes_at_midday_only() -> void:
	var body := _body()
	assert_false(ConditionCheck.binoculars_see(_climate(&"calm", true), body.inventory), "calm, 10 to 4: the glare")
	assert_true(ConditionCheck.binoculars_see(_climate(&"calm", false), body.inventory), "calm, the morning or the afternoon")
	assert_true(ConditionCheck.binoculars_see(_climate(&"brisa", true), body.inventory), "a breeze has no glare")
	assert_false(ConditionCheck.binoculars_see(_climate(&"neblina", false), body.inventory), "nothing to see in the fog")
	assert_true(ConditionCheck.binoculars_see(_climate(&"", true), body.inventory), "an unknown sky reads clear")
	assert_true(ConditionCheck.binoculars_see(null, body.inventory))


func test_sunglasses_see_through_the_glare_only_worn() -> void:
	var body := _body()
	body.inventory.add(&"sunglasses", 1)
	assert_false(ConditionCheck.binoculars_see(_climate(&"calm", true), body.inventory), "in the bag they shade nothing")
	assert_true(Equipo.toggle(body.inventory, _slot_of(body, &"sunglasses")), "on the face")
	assert_true(ConditionCheck.binoculars_see(_climate(&"calm", true), body.inventory), "worn, the glare is no matter")


func test_the_swim_is_found_and_started_only_through_the_glare() -> void:
	var swim := GameState.content.get_entry(&"routes", SWIM) as RouteData
	var kinds: Array[int] = []
	for condition: ConditionData in swim.requirements:
		kinds.append(condition.kind)
	assert_eq(kinds, [ConditionData.Kind.WEATHER_IS_CLEAR, ConditionData.Kind.HAS_ITEM, ConditionData.Kind.BINOCULARS_SEE], "clear, the binoculars in hand, then the glare: a missing pair is named first")
	kinds.clear()
	for condition: ConditionData in swim.discover_conditions:
		kinds.append(condition.kind)
	assert_true(kinds.has(ConditionData.Kind.BINOCULARS_SEE), "nobody finds the cay through the glare")
	assert_string_contains(swim.description_es, "espejuelos")
	assert_string_contains(swim.description_en, "sunglasses")


func test_the_glare_refusal_reads_in_both_languages() -> void:
	var condition := ConditionData.new()
	condition.kind = ConditionData.Kind.BINOCULARS_SEE
	var why := RouteRefusal.of_condition(condition)
	assert_eq(why["key"], RouteRefusal.GLARE)
	var text := HudText.load_default()
	var row: PackedStringArray = text.refusals.get(RouteRefusal.GLARE, PackedStringArray())
	assert_eq(row.size(), 2, "Spanish and English")
	if row.size() == 2:
		assert_string_contains(row[0], "espejuelos")
		assert_string_contains(row[0], "na'", "Cuban speech")
		assert_string_contains(row[1], "sunglasses")
	condition.negate = true
	assert_eq(RouteRefusal.of_condition(condition)["key"], RouteRefusal.NOT_NOW)


func test_gloves_are_cut_from_a_rag_with_a_blade() -> void:
	var recipe := GameState.content.get_entry(&"recipes", &"guantes") as RecipeData
	assert_not_null(recipe)
	if recipe == null:
		return
	assert_eq(recipe.output_item_id, &"gloves")
	assert_eq(recipe.inputs, {&"cloth": 1} as Dictionary[StringName, int])
	assert_eq(recipe.tools, [DataEnums.Capability.CRAFT_BLADE] as Array[DataEnums.Capability])
	assert_false(recipe.taught_only, "anyone can sew them")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_fefa_sells_one_pair_of_sunglasses() -> void:
	var trader := load("res://resources/npc_trader_fefa.tres") as TraderData
	var found: TradeOfferData = null
	for offer: TradeOfferData in trader.offers:
		if offer.item_id == &"sunglasses":
			found = offer
	assert_not_null(found, "on her stall")
	if found != null:
		assert_eq(found.count, 1)
		assert_eq(found.stock, 1, "one pair a run")
