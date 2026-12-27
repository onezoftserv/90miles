extends GutTest
## tomas: the pure rules of the eighth companion. Who he is (an old balsero on his third try who
## knows every way off every cay; half a walk, a drinker's thirst, no raft and no board), his ask to
## stay on the last island (a status that keeps him there, his badge, the STAYED end state that is
## no loss), the routes he takes and refuses, the companion lot with seven companions in it (where
## he stands: the empty raft on a reef cay), and his lines in the endings (ashore, the chair, the wave).

const TOMAS: StringName = &"tomas"
const STAY: StringName = &"quedarse"
const WAVE: String = "Allá atrás, en el último cayo, un viejo levanta la mano y la deja levantada hasta que no se ve. Tomás se quedó donde nadie lo devuelve."
const CAP: String = "En la silla vacía, el sombrero de Tomás, con tres fechas escritas por dentro con bolígrafo: 1994, 2005, y la tercera sin el día, pero ya con la mala palabra."
const ASHORE: String = "Noventa y cuatro, dos mil cinco, y ahora. A la tercera va la vencida, carajo."

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", TOMAS) as NpcData
	block = npc.companion


func test_he_is_content() -> void:
	assert_not_null(npc, "tomas.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 80)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq(rule.chain_ids, [&"reef_traps"] as Array[StringName])
	assert_eq(rule.poi_id, &"balsa_vacia", "at the reef's wreck: the empty raft")
	assert_eq([rule.min_island, rule.max_island], [3, 5], "a reef cay before the last")
	assert_almost_eq(rule.chance, 0.2, 0.0001)
	assert_true(block.abilities.has(CompanionData.Ability.REVEAL_ROUTES_ON_ARRIVAL))
	assert_almost_eq(block.walk_speed_mult, 0.5, 0.0001, "half a walk")
	assert_almost_eq(block.thirst_drain_mult, 1.3, 0.0001)
	assert_eq(block.stay_status_id, STAY)
	assert_almost_eq(block.insist_morale, -20.0, 0.0001, "insisting costs everyone 20 morale")
	var stay: CompanionStatusData = null
	for status: CompanionStatusData in block.statuses:
		if status.id == STAY:
			stay = status
	assert_not_null(stay, "the stay status is his")
	if stay != null:
		assert_true(stay.stays_behind)
		assert_almost_eq(stay.walk_speed_mult, 0.0, 0.0001, "he sits down")
	assert_not_null(NpcLookData.frame_of(TOMAS), "his figure, composed from the people parts")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("tomas") or line.contains("companion") or line.contains("wave"), line)


func test_the_routes_he_takes_and_refuses() -> void:
	for id: StringName in [&"fishing_boat", &"wreck_repair", &"turtle", &"dolphins"]:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_true(CompanionKeeper.may_ride(block, route, 1), "%s takes him" % id)
		assert_false(CompanionKeeper.refuses(block, route), "%s is fine" % id)
	for id: StringName in [&"raft", &"tarp_sail", &"gulf_stream", &"binoculars_swim"]:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_false(CompanionKeeper.may_ride(block, route, 1), "%s does not" % id)
		assert_true(CompanionKeeper.refuses(block, route), "ni muerto: %s" % id)
	assert_false(block.allowed_vessels.has(DataEnums.Vessel.BOARD), "no board either")
	var state := CompanionState.starting(npc)
	state.statuses.append(STAY)
	assert_true(CompanionVitals.stays(state, block))
	assert_false(CompanionKeeper.may_ride(block, GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData, 1, state), "asked to stay: not even the boat")
	assert_almost_eq(CompanionVitals.walk_factor(state, block), 0.0, 0.0001)


# lo-que-se-dice-y-lo-que-hay: nobody leaves on a raft there.
func test_whoever_swims_off_is_not_asked_about_a_raft() -> void:
	var ways := DeathLines.from_catalog(GameState.content, &"tomas_talk").pool(&"refuse_binoculars_swim")
	assert_eq(ways.size(), 2)
	for line: DialogueLineData in ways:
		for word: String in ["alsa", "tabla", "madera", "raft", "wood", "board"]:
			assert_false((line.text_es + line.text_en).to_lower().contains(word), "%s: %s" % [line.id, word])


func test_the_stay_badge_and_the_end_state() -> void:
	var tuning := load("res://resources/companion_badge_tuning.tres") as CompanionBadgeTuning
	assert_true(tuning.problems().is_empty())
	var state := CompanionState.starting(npc)
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.NONE)
	state.statuses.append(STAY)
	state.thirst = 10.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.STAY, "his ask comes first")
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Se quiere quedar")
	assert_eq(CompanionNeed.line(state, block, tuning, "en"), "Wants to stay")
	assert_eq(CompanionState.from_variant(state.to_dict()).statuses, [STAY] as Array[StringName], "the status rides the contract")
	var summary := RunSummary.new()
	summary.set_companions({TOMAS: EndingRoleData.NpcEndState.STAYED, &"papo": EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	assert_eq([summary.companions_saved, summary.companions_lost], [1, 0], "staying is no loss")
	assert_false(EndingScene.fills(EndingRoleData.NpcEndState.LOST, EndingRoleData.NpcEndState.STAYED), "no empty chair for him")
	assert_eq(EndingScene.pick(true, false, 3, 2, 0), DataEnums.Ending.TODOS)


func test_the_lot_with_seven_companions() -> void:
	assert_not_null(CompanionLot.lot_rule(npc), "he is in the lot")
	var sizes: Array[int] = [0, 0, 0, 0]
	var met: int = 0
	for run_seed: int in range(1, 401):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		assert_between(plan.size(), 1, CompanionLot.MAX_PER_RUN)
		sizes[plan.size()] += 1
		if plan.has(TOMAS):
			met += 1
			assert_between(plan[TOMAS], 3, 5, "a reef cay before the last")
	# Seeds 1 to 400 on 2026-12-12, seven in the lot (Dayana and El Chino 0.35, Yusnavy and Tania
	# 0.25, Marisol, Alfredo and Tomás 0.2): 167 runs of one, 129 of two, 104 of three; him in 74.
	assert_between(met, 45, 110, "about a fifth of runs")
	assert_between(sizes[1], 130, 210, "most runs meet one or two from the lot")
	assert_between(sizes[3], 60, 130, "three in about a quarter")


func test_his_lines_in_the_endings() -> void:
	var arrived: Dictionary[StringName, int] = {TOMAS: EndingRoleData.NpcEndState.ARRIVED}
	assert_true(_texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", arrived)).has(ASHORE), "ashore in Todos")
	var with_lost: Dictionary[StringName, int] = {TOMAS: EndingRoleData.NpcEndState.ARRIVED, &"papo": EndingRoleData.NpcEndState.DIED}
	assert_true(_texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", with_lost)).has(ASHORE), "and at the pier")
	for fate: int in [EndingRoleData.NpcEndState.DIED, EndingRoleData.NpcEndState.LEFT_BEHIND]:
		var lost := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {TOMAS: fate} as Dictionary[StringName, int]))
		assert_true(lost.has(CAP), "lost (%d), his cap on the chair" % fate)
		assert_false(lost.has(WAVE))
	var stayed: Dictionary[StringName, int] = {TOMAS: EndingRoleData.NpcEndState.STAYED}
	for ending: int in [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.DEVUELTO]:
		var texts := _texts(EndingScene.pages(ending, GameState.content, "es", stayed))
		assert_eq(texts.find(WAVE), 1, "he waves in ending %d, right after the title" % ending)
		assert_false(texts.has(CAP), "no chair for one who stayed")
	# palabra-de-balsero: and nobody writes his name among the missing.
	assert_eq(EndingScene.lost_count(stayed), 0)
	for ending: int in [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.EL_NINO]:
		var scene := GameState.content.get_entry(EndingScene.CONTENT_TYPE, EndingScene.IDS[ending]) as DialogueData
		var missing: Array[DialogueLineData] = EndingScene.own_lines(scene, EndingScene.LOSS_STATE)
		for telling: int in EndingScene.tellings(scene):
			var said := _texts(EndingScene.pages(ending, GameState.content, "es", stayed, EndingScene.NO_VESSEL, 0, {}, telling))
			for line: DialogueLineData in missing:
				assert_false(said.has(line.text_es), "ending %d, telling %d: %s" % [ending, telling, line.text_es])
			for claim: String in ["Vinimos to's", "Llegamos to's", "no falta ni uno", "'tán to's"]:
				assert_false(said.any(func(text: String) -> bool: return text.contains(claim)), "ending %d, telling %d says %s" % [ending, telling, claim])
	for telling: int in 2:
		var said := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", stayed, EndingScene.NO_VESSEL, 0, {&"caridad_lamp": true}, telling))
		assert_true(said.any(func(text: String) -> bool: return text.contains("Caridad")), "her page is there")
		assert_false(said.any(func(text: String) -> bool: return text.contains("sin que faltara nadie")), "telling %d" % telling)
	# los-finales (2026-12-13): 4 -> 5, the piling line ("Pisamos arena...") is on every landing card.
	assert_eq(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {} as Dictionary[StringName, int]).size(), 5, "no companion: the slots stay empty")


func test_he_swears_like_a_sailor_and_starts_with_a_year() -> void:
	var talk := GameState.content.get_entry(&"dialogue", &"tomas_talk") as DialogueData
	assert_not_null(talk)
	if talk == null:
		return
	var states: Array[StringName] = []
	var swears: int = 0
	for state: DialogueStateData in talk.states:
		states.append(state.state)
		for line: DialogueLineData in state.lines:
			assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
			for word: String in ["coño", "carajo", "cojones", "Me cago", "cabrón"]:
				if line.text_es.contains(word):
					swears += 1
					assert_false(line.text_es_soft.is_empty(), "%s has a soft variant" % line.id)
					break
			if state.state in [&"chat", &"reveal", &"greet", &"ask_stay"] and line.speaker_id == TOMAS and not [&"tomas_greet_2", &"tomas_chat_companion_3"].has(line.id):
				assert_true(line.text_es.begins_with("En el "), "%s starts with a year" % line.id)
			if not String(state.state).begins_with("ending_"):
				for text: String in [line.text_es, line.text_en]:
					var shown: String = text % "La lancha, La tortuga, Los delfines" if text.contains("%s") else text
					assert_lte(ScenePanel.wrap_count(shown), NpcTalkPanel.MAX_LINES, "%s fits the panel" % line.id)
	assert_gte(swears, 5, "he swears like a sailor")
	for wanted: StringName in [&"greet", &"join", &"prompt", &"chat", &"reveal", &"refuse_vessel", &"ask_stay", &"stay_wave", &"insisted", &"ending_beach", &"ending_chair", &"ending_wave", &"chat_marisol"]:
		assert_true(states.has(wanted), String(wanted))
	var refuse: DialogueStateData = null
	for state: DialogueStateData in talk.states:
		if state.state == &"refuse_vessel":
			refuse = state
	assert_eq(refuse.lines[0].text_es, "¿Balsa? Yo a la madera na' más le tengo confianza en el dominó. Dale tú.")


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found
