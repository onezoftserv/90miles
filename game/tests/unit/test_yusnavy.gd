extends GutTest
## yusnavy: the pure rules of the fourth companion. His stones (the nearest creature on to someone
## within 6 tiles, 1 x his THROWN_DAMAGE 3), his rope (a winded or chased swimmer within 10 tiles),
## his arm (a swim crossing longer than 20 tiles: a status that turns his skills off until a night's
## rest), the companion lot with three companions in it, where he stands (the rocks of a reef cay,
## islands 4 to 5), and his lines in *Todos* and on the empty chair.

const YUSNAVY: StringName = &"yusnavy"
const TILE: float = 16.0

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", YUSNAVY) as NpcData
	block = npc.companion


func test_he_is_content() -> void:
	assert_not_null(npc, "yusnavy.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 31)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq(rule.chain_ids, [&"reef_traps"] as Array[StringName], "a reef cay")
	assert_eq([rule.min_island, rule.max_island], [4, 5])
	assert_eq(rule.stand_terrains, [DataEnums.Terrain.ROCK] as Array[DataEnums.Terrain], "on the rocks")
	# marisol (2026-12-12): 0.35 to 0.3 with five in the lot; alfredo (2026-12-12): 0.25 with six.
	assert_almost_eq(rule.chance, 0.25, 0.0001)
	assert_almost_eq(CompanionThrow.stone_damage(block), 3.0, 0.0001, "a stone of 1 times 3")
	assert_true(block.abilities.has(CompanionData.Ability.ROPE_THROW))
	assert_eq(block.ability_range_tiles, 10.0, "the rope reaches 10 tiles")
	assert_eq(block.swim_injury_tiles, 20.0)
	assert_not_null(NpcLookData.frame_of(YUSNAVY), "his figure, composed from the people parts")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("yusnavy") or line.contains("companion") or line.contains("brazo"), line)


func test_his_stones_go_at_a_creature_on_to_someone() -> void:
	var near := _creature(Vector2(3.0 * TILE, 0.0), true)
	var nearer_calm := _creature(Vector2(1.0 * TILE, 0.0), false)
	var far := _creature(Vector2(9.0 * TILE, 0.0), true)
	var all: Array[Node] = [far, nearer_calm, near]
	assert_eq(CompanionThrow.stone_target(block, Vector2.ZERO, all), near, "the nearest one on to someone")
	assert_null(CompanionThrow.stone_target(block, Vector2.ZERO, [nearer_calm, far] as Array[Node]), "a calm one, or one beyond 6 tiles, gets none")
	var papo := GameState.content.get_entry(&"npcs", &"papo") as NpcData
	assert_null(CompanionThrow.stone_target(papo.companion, Vector2.ZERO, all), "Papo throws nothing")


func test_a_swim_crossing_hurts_his_arm() -> void:
	var tuning := CrossingTuning.standard()
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_gt(CompanionThrow.swim_tiles(swim, tuning.scroll_tiles_per_s), 20.0, "every swim crossing is more than 20 tiles")
	assert_true(CompanionThrow.hurts(block, swim, tuning.scroll_tiles_per_s))
	assert_eq(CompanionThrow.swim_tiles(raft, tuning.scroll_tiles_per_s), 0.0, "nobody swims a raft crossing")
	assert_false(CompanionThrow.hurts(block, raft, tuning.scroll_tiles_per_s))
	var dayana := GameState.content.get_entry(&"npcs", &"dayana") as NpcData
	assert_false(CompanionThrow.hurts(dayana.companion, swim, tuning.scroll_tiles_per_s), "only his arm")


func test_the_sore_arm_turns_his_skills_off_until_a_nights_rest() -> void:
	var state := CompanionState.starting(npc)
	var tuning := load("res://resources/companion_badge_tuning.tres") as CompanionBadgeTuning
	assert_true(CompanionVitals.skills_on(state, block))
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.NONE)
	state.statuses.append(block.swim_injury_status_id)
	assert_false(CompanionVitals.skills_on(state, block), "a sore arm throws nothing")
	assert_true(CompanionVitals.resting(state, block))
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.REST)
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Necesita una noche")
	assert_eq(CompanionNeed.line(state, block, tuning, "en"), "Needs a full night")
	assert_true(tuning.problems().is_empty())
	assert_eq(CompanionVitals.walk_factor(state, block), 1.0, "he still walks")
	assert_true(CompanionVitals.can_run(state, block))
	assert_true(CompanionVitals.rest_cures(state, block), "a night's rest")
	assert_true(state.statuses.is_empty())
	assert_false(CompanionVitals.rest_cures(state, block), "nothing left to rest")


func test_the_lot_with_three_companions() -> void:
	assert_not_null(CompanionLot.lot_rule(npc), "he is in the lot")
	var sizes: Array[int] = [0, 0, 0, 0]
	var met: int = 0
	for run_seed: int in range(1, 401):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		assert_between(plan.size(), 1, CompanionLot.MAX_PER_RUN)
		sizes[plan.size()] += 1
		if plan.has(YUSNAVY):
			met += 1
			assert_between(plan[YUSNAVY], 4, 5, "the fourth or fifth island")
	# Seeds 1 to 400 on 2026-12-12: 194 runs of one, 154 of two, 52 of three; him in 162.
	# tania (2026-12-12), four in the lot: 176 of one, 140 of two, 84 of three; him in 160.
	# marisol (2026-12-12), five in the lot at 0.3: 172 of one, 127 of two, 101 of three; him in 141.
	# alfredo (2026-12-12), six in the lot at 0.25: 174 of one, 126 of two, 100 of three; him in 123
	# (bound re-pinned).
	# tomas (2026-12-12), seven in the lot: 167 of one, 129 of two, 104 of three; him in 123.
	assert_between(met, 90, 200, "about a quarter of runs, and more with the floor")
	assert_between(sizes[1], 140, 220, "most runs meet one or two from the lot, not always three")
	assert_between(sizes[3], 50, 120)


func test_his_lines_in_the_ending() -> void:
	var fates: Dictionary[StringName, int] = {YUSNAVY: EndingRoleData.NpcEndState.ARRIVED}
	var texts := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", fates))
	assert_eq(texts[-2], "Yusnavy coge una piedra de la orilla, la mira como si fuera la última pelota de Cuba, y la tira pa'l mar de zurda, lo más lejos que puede.")
	assert_eq(texts[-1], "Fin del noveno, compadre. Ganamos. Ganamos por una.")
	var all: Dictionary[StringName, int] = {YUSNAVY: EndingRoleData.NpcEndState.ARRIVED, &"el_chino": EndingRoleData.NpcEndState.ARRIVED}
	var both := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", all))
	assert_true(both[-1].ends_with("Fin de la transmisión."), "el Chino still has the last word")
	assert_true(both[-3].begins_with("Fin del noveno"), "Yusnavy's inning before the credits")
	var lost := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {YUSNAVY: EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int]))
	assert_true(lost.has("En la silla vacía hay una pelota de béisbol pelada, cosida con hilo de pescar. Yusnavy decía que era la de la prueba. Eso mismo decía de tres más."))
	# los-finales (2026-12-13): 4 -> 5, the piling line ("Pisamos arena...") is on every landing card.
	assert_eq(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {} as Dictionary[StringName, int]).size(), 5, "no companion: the slots stay empty")


func test_he_speaks_spanish_first_and_english_too() -> void:
	for id: StringName in [&"yusnavy_talk", &"yusnavy_libreta"]:
		var dialogue := GameState.content.get_entry(&"dialogue", id) as DialogueData
		assert_not_null(dialogue, String(id))
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
	var talk := GameState.content.get_entry(&"dialogue", &"yusnavy_talk") as DialogueData
	var states: Array[StringName] = []
	for state: DialogueStateData in talk.states:
		states.append(state.state)
	for wanted: StringName in [&"greet", &"join", &"chat", &"rest_needed", &"stone", &"rope", &"ending_inning", &"ending_chair"]:
		assert_true(states.has(wanted), String(wanted))


# A crab at `at`, winding up on someone (on to them) or calm, standing still (no world).
func _creature(at: Vector2, on_to_someone: bool) -> Creature:
	var creature := (load("res://scenes/creatures/creature.tscn") as PackedScene).instantiate() as Creature
	creature.data = GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	creature.health_left = float(creature.data.health)
	add_child_autofree(creature)
	creature.set_physics_process(false)
	creature.global_position = at
	creature.brain = CreatureBrain.new()
	if on_to_someone:
		creature.windup = 1.0
	return creature


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found
