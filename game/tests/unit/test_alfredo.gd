extends GutTest
## alfredo: the pure rules of the seventh companion. Who he is (a full médico who heals at twice
## Dayana's rate and identifies plants; a heart that cannot run or swim far), his daily pill (the
## state contract's `doses`, his badge, the expired pills as an item the traders sell), the routes he
## refuses, the companion lot with six companions in it (where he stands: the rocks of a late reef
## cay), and his lines in the endings (the speech at the pier, the bag of pills on the chair).

const ALFREDO: StringName = &"alfredo"
const PILLS: StringName = &"pastillas_vencidas"

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", ALFREDO) as NpcData
	block = npc.companion


func test_he_is_content() -> void:
	assert_not_null(npc, "alfredo.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 67)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq([rule.min_island, rule.max_island], [5, 5], "the last reef cay (las-noventa-millas: island 6 is the final bar)")
	assert_eq(rule.stand_terrains, [DataEnums.Terrain.ROCK] as Array[DataEnums.Terrain], "on the rocks, where a lighthouse would be")
	assert_almost_eq(rule.chance, 0.2, 0.0001)
	var dayana := GameState.content.get_entry(&"npcs", &"dayana") as NpcData
	var his: float = CompanionVitals.stat_add(block, ModifierData.Stat.HEAL_PER_NIGHT)
	assert_almost_eq(his, 2.0 * CompanionVitals.stat_add(dayana.companion, ModifierData.Stat.HEAL_PER_NIGHT), 0.0001, "twice Dayana's rate")
	assert_true(block.abilities.has(CompanionData.Ability.IDENTIFY_PLANTS))
	assert_false(block.can_run, "his heart: no running")
	assert_eq(block.max_swim_tiles, 20, "nor a long swim")
	assert_eq(block.daily_item_id, PILLS)
	assert_eq([block.daily_item_start, block.daily_item_max], [3, 7], "three in his bag, room for a week")
	assert_almost_eq(block.daily_miss_health, 20.0, 0.0001, "health -20 a day without one")
	assert_not_null(NpcLookData.frame_of(ALFREDO), "his figure, composed from the people parts")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("alfredo") or line.contains("companion") or line.contains("pastillas") or line.contains("pier"), line)


func test_the_expired_pills_are_an_item_the_traders_sell() -> void:
	var pills := GameState.content.get_entry(&"items", PILLS) as ItemData
	assert_not_null(pills, "pastillas_vencidas.tres loads")
	assert_true(pills.tags.has(DataEnums.ItemTag.MEDICINE))
	assert_eq(pills.uses.size(), 1, "anyone may swallow one (cada-cosa-sirve); Alfredo is handed his")
	assert_not_null(pills.sprite, "its icon")
	for id: String in ["res://resources/npc_trader_mirta.tres", "res://resources/npc_trader_tito.tres"]:
		var trader := load(id) as TraderData
		var sells: bool = false
		for offer: TradeOfferData in trader.offers:
			sells = sells or offer.item_id == PILLS
		assert_true(sells, "%s sells them" % id)


func test_the_routes_his_heart_allows() -> void:
	for id: StringName in [&"raft", &"tarp_sail", &"fishing_boat", &"wreck_repair", &"turtle"]:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_true(CompanionKeeper.may_ride(block, route, 1), "%s takes him" % id)
	for id: StringName in [&"binoculars_swim", &"dolphins"]:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_true(CompanionKeeper.swims_too_far(block, route), "%s is a long swim" % id)
		assert_false(CompanionKeeper.may_ride(block, route, 1), "%s does not" % id)
		assert_true(CompanionKeeper.refuses(block, route), "he refuses %s" % id)
	var dayana := GameState.content.get_entry(&"npcs", &"dayana") as NpcData
	assert_false(CompanionKeeper.swims_too_far(dayana.companion, GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData), "no line, no limit")


func test_doses_in_the_contract_and_the_badge() -> void:
	var state := CompanionState.starting(npc)
	assert_eq(state.doses, 3, "he joins with three")
	var tuning := load("res://resources/companion_badge_tuning.tres") as CompanionBadgeTuning
	assert_true(tuning.problems().is_empty())
	assert_eq(CompanionState.from_variant(state.to_dict()).doses, 3)
	var raw := state.to_dict()
	raw.erase("doses")
	assert_eq(CompanionState.from_variant(raw).doses, CompanionState.NO_DOSES, "an older answer takes none")
	raw["doses"] = "two"
	assert_null(CompanionState.from_variant(raw), "not a number: no companion")
	assert_eq(CompanionState.starting(GameState.content.get_entry(&"npcs", &"papo") as NpcData).doses, CompanionState.NO_DOSES, "Papo takes no pills")
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.NONE)
	state.doses = 0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.DOSE)
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Sin pastillas")
	assert_eq(CompanionNeed.line(state, block, tuning, "en"), "Out of pills")
	state.health = 30.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.HURT, "a wound before the pills")
	state.health = 100.0
	state.thirst = 10.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.WATER, "thirst before the pills")


func test_the_lot_with_six_companions() -> void:
	assert_not_null(CompanionLot.lot_rule(npc), "he is in the lot")
	var sizes: Array[int] = [0, 0, 0, 0]
	var met: int = 0
	for run_seed: int in range(1, 401):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		assert_between(plan.size(), 1, CompanionLot.MAX_PER_RUN)
		sizes[plan.size()] += 1
		if plan.has(ALFREDO):
			met += 1
			assert_between(plan[ALFREDO], 5, 6, "a late reef cay")
	# Seeds 1 to 400 on 2026-12-12, six in the lot: 174 runs of one, 126 of two, 100 of three; him
	# in 80.
	# tomas (2026-12-12), seven in the lot: 167 of one, 129 of two, 104 of three; him in 81.
	assert_between(met, 50, 110, "about a fifth of runs")
	assert_between(sizes[1], 130, 210, "most runs meet one or two from the lot")
	assert_between(sizes[3], 60, 130, "three in about a quarter")


func test_his_lines_in_the_endings() -> void:
	var speech: String = "Señores, yo esto ya lo hice una vez, en el noventa y cuatro. La segunda vez duele igual. Bienvenidos a Hialeah... bueno, casi. Gracias a Dios."
	var arrived: Dictionary[StringName, int] = {ALFREDO: EndingRoleData.NpcEndState.ARRIVED, &"papo": EndingRoleData.NpcEndState.DIED}
	var pier := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", arrived))
	var at: int = pier.find(speech)
	assert_gt(at, 0, "he speaks at the pier")
	assert_true(pier[at - 2].begins_with("En el muelle alguien trae café"), "right after the coffee")
	var todos := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {ALFREDO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int]))
	assert_true(todos.has(speech), "and in Todos")
	var pills: String = "En la silla vacía, el maletín del doctor, abierto: un pomo de pastillas vencidas, una estampita de la Caridad y un mazo de tarjetas de su consulta. En Hialeah, claro."
	var died := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {ALFREDO: EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int]))
	assert_true(died.has(pills), "dead, his bag of pills on the chair")
	var left := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {ALFREDO: EndingRoleData.NpcEndState.LEFT_BEHIND} as Dictionary[StringName, int]))
	assert_false(left.has(pills), "left behind, he has his bag with him")
	# los-finales (2026-12-13): [-1] -> [-2], the piling line follows the empty chair.
	assert_true(left[-2].begins_with("Alguien dice «en Hialeah»"))
	# los-finales (2026-12-13): 4 -> 5, the piling line ("Pisamos arena...") is on every landing card.
	assert_eq(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {} as Dictionary[StringName, int]).size(), 5, "no companion: the slots stay empty")


func test_he_speaks_spanglish_and_fits_the_panel() -> void:
	var hialeah: int = 0
	var english: int = 0
	for id: StringName in [&"alfredo_talk", &"alfredo_libreta"]:
		var dialogue := GameState.content.get_entry(&"dialogue", id) as DialogueData
		assert_not_null(dialogue, String(id))
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
				if line.text_es.contains("Hialeah"):
					hialeah += 1
				for word: String in ["So here", "Thank God", "shit", "Fuck", "Damn"]:
					if line.text_es.contains(word):
						english += 1
						break
				if line.text_es.contains("shit") or line.text_es.contains("Fuck") or line.text_es.contains("Damn"):
					assert_false(line.text_es_soft.is_empty(), "%s has a soft variant" % line.id)
				if id == &"alfredo_talk" and not String(state.state).begins_with("ending_"):
					for text: String in [line.text_es, line.text_en]:
						assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "%s fits the panel" % line.id)
	assert_gte(hialeah, 6, "en Hialeah, every third sentence")
	assert_gte(english, 4, "he swears in English")
	var talk := GameState.content.get_entry(&"dialogue", &"alfredo_talk") as DialogueData
	var states: Array[StringName] = []
	for state: DialogueStateData in talk.states:
		states.append(state.state)
	for wanted: StringName in [&"greet", &"join", &"prompt", &"prompt_dose", &"chat", &"dose_given", &"dose_full", &"pill", &"no_pill", &"no_pills_talk", &"refuse_vessel", &"ending_pier", &"ending_chair", &"ending_stayed_behind"]:
		assert_true(states.has(wanted), String(wanted))


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found
