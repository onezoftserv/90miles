extends GutTest
## marisol: the pure rules of the sixth companion. Who she is (thirst x1.5, no swimming, the vessels
## she rides and the ones she refuses), what leaving her costs (morale for every player), how the
## captain softens toward a party with her (the capture scene's first state), the companion lot with
## five companions in it (where she stands: the sandbar, under a palm), and her lines in *Todos* (the
## baby's name, last in the credits) and on the empty chair.

const MARISOL: StringName = &"marisol"
const BABY: String = "Al final de los créditos, en letra chiquita: Esteban, como su papá. Nacido en tierra firme. Polizón de la balsa."

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", MARISOL) as NpcData
	block = npc.companion


func test_she_is_content() -> void:
	assert_not_null(npc, "marisol.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 24)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq([rule.min_island, rule.max_island], [1, 1], "the sandbar, island 1")
	assert_true(rule.stand_by_palm, "under a palm")
	# tomas (2026-12-12): 0.25 to 0.2 with seven in the lot.
	assert_almost_eq(rule.chance, 0.2, 0.0001)
	assert_almost_eq(block.thirst_drain_mult, 1.5, 0.0001, "she drinks for two")
	assert_false(block.can_swim, "she cannot swim at all")
	assert_false(block.can_climb)
	assert_almost_eq(block.left_behind_morale, -15.0, 0.0001)
	assert_eq(block.modifiers.size(), 0, "no skill while pregnant")
	assert_not_null(NpcLookData.frame_of(MARISOL), "her figure, composed from the people parts")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("marisol") or line.contains("companion") or line.contains("baby"), line)


func test_she_rides_a_raft_or_a_boat_and_nothing_she_could_fall_off() -> void:
	for id: StringName in [&"raft", &"tarp_sail", &"gulf_stream", &"fishing_boat", &"wreck_repair"]:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_true(CompanionKeeper.may_ride(block, route, 1), "%s takes her" % id)
		assert_false(CompanionKeeper.refuses(block, route), "%s is no refusal" % id)
	for id: StringName in [&"turtle", &"dolphins", &"binoculars_swim"]:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_false(CompanionKeeper.may_ride(block, route, 1), "%s does not" % id)
		assert_true(CompanionKeeper.refuses(block, route), "she refuses %s" % id)
	assert_true(block.allowed_vessels.has(DataEnums.Vessel.CAR), "the almendrón, when one floats")
	assert_false(block.allowed_vessels.has(DataEnums.Vessel.BOARD), "never the board")
	var papo := GameState.content.get_entry(&"npcs", &"papo") as NpcData
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_false(CompanionKeeper.refuses(papo.companion, raft), "a full raft is no refusal")


func test_the_captain_softens_once() -> void:
	var scene := GameState.content.get_entry(&"dialogue", &"beat_la_captura") as DialogueData
	var found: DialogueStateData = null
	for state: DialogueStateData in scene.states:
		if state.state == &"open" and (found == null or state.priority > found.priority):
			found = state
	assert_not_null(found)
	assert_eq(found.conditions.size(), 2, "with her in the party, and only the first time")
	var aboard: ConditionData = found.conditions[0]
	var spent: ConditionData = found.conditions[1]
	assert_eq([aboard.kind, aboard.ref_id, aboard.negate], [ConditionData.Kind.FLAG_SET, &"companion_marisol_alive", false])
	assert_eq([spent.kind, spent.ref_id, spent.negate], [ConditionData.Kind.FLAG_SET, &"captura_marisol", true])
	assert_true(found.next_state.is_empty(), "it is the outcome: no plea, no check")
	var kinds: Array[int] = []
	var flags: Array[StringName] = []
	for effect: EffectData in found.on_enter_effects:
		kinds.append(effect.kind)
		if effect.kind == EffectData.Kind.SET_FLAG:
			flags.append(effect.ref_id)
	assert_true(kinds.has(EffectData.Kind.TRAVEL_NEXT_ISLAND), "released at the next island")
	assert_false(kinds.has(EffectData.Kind.TAKE_ITEMS_WITH_CAPABILITY), "nothing taken")
	assert_eq(flags, [&"captura_previa", &"captura_marisol"] as Array[StringName], "spent once, and it counts as a capture")
	var speakers: Array[StringName] = []
	for line: DialogueLineData in found.lines:
		speakers.append(line.speaker_id)
		assert_false(line.text_es.is_empty() or line.text_en.is_empty(), String(line.id))
	assert_true(speakers.has(MARISOL), "she speaks for the party")
	assert_true(String(found.lines[-1].id).ends_with("_acta"), "the act closes it, formally")
	assert_false(found.lines[-1].text_es.contains("'"), "formal Spanish in the act")


func test_the_lot_with_five_companions() -> void:
	assert_not_null(CompanionLot.lot_rule(npc), "she is in the lot")
	var sizes: Array[int] = [0, 0, 0, 0]
	var met: int = 0
	for run_seed: int in range(1, 401):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		assert_between(plan.size(), 1, CompanionLot.MAX_PER_RUN)
		sizes[plan.size()] += 1
		if plan.has(MARISOL):
			met += 1
			assert_eq(plan[MARISOL], 1, "always the sandbar")
	# Seeds 1 to 400 on 2026-12-12, five in the lot: 172 runs of one, 127 of two, 101 of three; her
	# in 103.
	# alfredo (2026-12-12), six in the lot: 174 of one, 126 of two, 100 of three; her in 104.
	# tomas (2026-12-12), seven in the lot at 0.2: 167 of one, 129 of two, 104 of three; her in 80.
	assert_between(met, 55, 140, "about a quarter of runs, and more with the floor")
	assert_between(sizes[1], 130, 210, "most runs meet one or two from the lot")
	assert_between(sizes[3], 60, 130, "three in about a quarter")
	assert_false(CompanionLot.plan_for(0, GameState.content).has(MARISOL), "seed 0 (the test fixtures') keeps the sandbar to itself")


func test_her_lines_in_the_endings() -> void:
	var alone: Dictionary[StringName, int] = {MARISOL: EndingRoleData.NpcEndState.ARRIVED}
	var texts := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", alone))
	assert_eq(texts[-1], BABY, "the credits end with the baby's name")
	var crowd: Dictionary[StringName, int] = {MARISOL: EndingRoleData.NpcEndState.ARRIVED, &"tania": EndingRoleData.NpcEndState.ARRIVED, &"el_chino": EndingRoleData.NpcEndState.ARRIVED}
	var full := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", crowd))
	assert_eq(full[-1], BABY, "after el Chino and Tania")
	assert_eq(full[-3], "Hashtag FinDeLaTransmisión. Hashtag Llegamos. Hashtag... ya, ya, me callo.")
	var lost := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {MARISOL: EndingRoleData.NpcEndState.LEFT_BEHIND} as Dictionary[StringName, int]))
	assert_true(lost.has("En la silla de Marisol alguien dejó un coco sin abrir, con un buchito marcado con la uña. Con eso, según ella, hay pa' una semana."), "her coconut on the chair")
	assert_false(_texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {} as Dictionary[StringName, int])).has(BABY), "no baby without her")


func test_she_speaks_spanish_first_and_english_too_and_fits_the_panel() -> void:
	for id: StringName in [&"marisol_talk", &"marisol_libreta"]:
		var dialogue := GameState.content.get_entry(&"dialogue", id) as DialogueData
		assert_not_null(dialogue, String(id))
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
				if id == &"marisol_talk" and not String(state.state).begins_with("ending_"):
					for text: String in [line.text_es, line.text_en]:
						assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "%s fits the panel" % line.id)
	var talk := GameState.content.get_entry(&"dialogue", &"marisol_talk") as DialogueData
	var states: Array[StringName] = []
	for state: DialogueStateData in talk.states:
		states.append(state.state)
	for wanted: StringName in [&"greet", &"join", &"prompt", &"chat", &"refuse_vessel", &"ending_baby", &"ending_chair"]:
		assert_true(states.has(wanted), String(wanted))
	var polizon: bool = false
	for state: DialogueStateData in talk.states:
		for line: DialogueLineData in state.lines:
			polizon = polizon or line.text_es.contains("polizón")
	assert_true(polizon, "she calls the baby el polizón")


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found
