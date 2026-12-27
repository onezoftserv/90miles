extends GutTest
## dayana: the pure rules of the second companion. Her broken ankle (a status cured by aloe and a
## rag, which halves her walk, rules out the run and keeps her off a swimmers' route), her heal
## while the party rests, her company, the companion lot that stands her on one reef island of a
## run (seeded with sha256), and her lines in the endings.

const DAYANA: StringName = &"dayana"
const ANKLE: StringName = &"tobillo"

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", DAYANA) as NpcData
	block = npc.companion


func test_she_is_content() -> void:
	assert_not_null(npc, "dayana.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 29)
	assert_eq(block.initial_status_ids, [ANKLE] as Array[StringName], "met with the broken ankle")
	var ankle: CompanionStatusData = block.statuses[0]
	assert_eq(ankle.cure_item_ids, [&"aloe", &"cloth"] as Array[StringName], "aloe and a rag")
	for id: StringName in ankle.cure_item_ids:
		assert_not_null(GameState.content.get_entry(&"items", id), "%s exists" % id)
	assert_true(ankle.carried_on_crossings)
	assert_false(ankle.disables_skills, "a nurse still nurses on one foot")
	assert_eq(block.flask_max, 60.0, "a flask the party fills (agua-pa-todos)")
	assert_eq(CompanionVitals.stat_add(block, ModifierData.Stat.HEAL_PER_NIGHT), 30.0)
	assert_not_null(NpcLookData.frame_of(DAYANA), "her figure, composed from the people parts")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("dayana") or line.contains("companion"), line)


func test_the_ankle_slows_her_until_it_is_cured() -> void:
	var state := CompanionState.starting(npc)
	assert_eq(state.statuses, [ANKLE] as Array[StringName])
	assert_almost_eq(CompanionVitals.walk_factor(state, block), 0.5, 0.0001, "half speed")
	assert_false(CompanionVitals.can_run(state, block), "no running on a broken ankle")
	assert_true(CompanionVitals.carried(state, block))
	assert_eq(CompanionVitals.status_cured_by(state, block, &"aloe").id, ANKLE)
	assert_eq(CompanionVitals.status_cured_by(state, block, &"cloth").id, ANKLE)
	assert_null(CompanionVitals.status_cured_by(state, block, &"rain_cup"))
	state.statuses.clear()
	assert_almost_eq(CompanionVitals.walk_factor(state, block), 1.0, 0.0001)
	assert_true(CompanionVitals.can_run(state, block))
	assert_false(CompanionVitals.carried(state, block))
	assert_null(CompanionVitals.status_cured_by(state, block, &"aloe"), "nothing left to cure")


## hasta-en-balsa: she walks at half her pace, so "she can't walk" was untrue, and it hid what mends her.
func test_the_badge_asks_for_what_mends_her_ankle() -> void:
	var tuning := load("res://resources/companion_badge_tuning.tres") as CompanionBadgeTuning
	var state := CompanionState.starting(npc)
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.CURE)
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Pide %s, %s" % [HudText.item_name(&"aloe", "es").to_lower(), HudText.item_name(&"cloth", "es").to_lower()])
	state.statuses.clear()
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.NONE)


func test_she_needs_a_seat_while_hurt() -> void:
	var state := CompanionState.starting(npc)
	var dolphins := GameState.content.get_entry(&"routes", &"dolphins") as RouteData
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var turtle := GameState.content.get_entry(&"routes", &"turtle") as RouteData
	assert_false(CompanionKeeper.may_ride(block, dolphins, 1, state), "nobody carries her through the water")
	assert_false(CompanionKeeper.may_ride(block, swim, 1, state))
	assert_true(CompanionKeeper.may_ride(block, raft, 4, state), "a raft has room for her")
	assert_true(CompanionKeeper.may_ride(block, turtle, 1, state), "a seat on Vieja")
	assert_false(CompanionKeeper.may_ride(block, turtle, 2, state), "her seat counts")
	state.statuses.clear()
	assert_true(CompanionKeeper.may_ride(block, dolphins, 1, state), "healed, she swims")


func test_her_company_and_her_heal() -> void:
	var state := CompanionState.starting(npc)
	assert_eq(CompanionVitals.aura_of(state, block), &"company", "she keeps you company")
	assert_true(CompanionVitals.skills_on(state, block), "even on one foot")
	state.alive = false
	assert_eq(CompanionVitals.aura_of(state, block), &"")
	var papo := GameState.content.get_entry(&"npcs", &"papo") as NpcData
	assert_eq(CompanionVitals.aura_of(CompanionState.starting(papo), papo.companion), &"company", "Papo's flask aura is unchanged")
	assert_eq(CompanionVitals.stat_add(papo.companion, ModifierData.Stat.HEAL_PER_NIGHT), 0.0, "Papo does not heal")


func test_the_lot_is_seeded_and_stands_her_on_one_reef_island() -> void:
	var rule := CompanionLot.lot_rule(npc)
	assert_not_null(rule, "she is in the lot")
	assert_null(CompanionLot.lot_rule(GameState.content.get_entry(&"npcs", &"papo") as NpcData), "Papo's wreck is his own roll")
	# la-foto: Ramón joins by his favour (his son's photo), never by the lot.
	assert_null(CompanionLot.lot_rule(GameState.content.get_entry(&"npcs", &"ramon") as NpcData), "Ramón is in no lot")
	assert_eq(CompanionLot.plan_for(42, GameState.content), CompanionLot.plan_for(42, GameState.content), "the same seed, the same plan")
	var met: int = 0
	var islands: Dictionary[int, bool] = {}
	for run_seed: int in range(1, 301):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		assert_between(plan.size(), 1, CompanionLot.MAX_PER_RUN, "1 to 3 companions from the lot")
		if plan.has(DAYANA):
			met += 1
			assert_between(plan[DAYANA], 3, 5, "a reef cay, before the last island")
			islands[plan[DAYANA]] = true
	# tania (2026-12-12): her chance went from 0.6 to 0.5 with four in the lot; seeds 1 to 300 give 143.
	# marisol (2026-12-12): 0.45 with five in the lot; seeds 1 to 300 give 131.
	# alfredo (2026-12-12): 0.4 with six in the lot; seeds 1 to 300 give 115 (bound re-pinned).
	# tomas (2026-12-12): 0.35 with seven in the lot; seeds 1 to 300 give 101.
	assert_gte(met, 90, "she stands in more than a third of runs (chance 0.35, or the lot's one)")
	assert_eq(islands.size(), 3, "on any of islands 3 to 5")
	var forced := npc.duplicate(true) as NpcData
	forced.spawn_rules[0].chance = 0.0
	assert_eq(CompanionLot.plan(1, [forced] as Array[NpcData]), {} as Dictionary[StringName, int], "chance 0 never stands")


func test_her_lines_in_the_endings() -> void:
	var fates: Dictionary[StringName, int] = {DAYANA: EndingRoleData.NpcEndState.ARRIVED}
	var todos := EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", fates)
	var texts: Array[String] = []
	for page: Dictionary in todos:
		texts.append(page["text"])
	assert_eq(texts[0], "Todos.")
	var phone: int = texts.find(texts.filter(func(text: String) -> bool: return text.begins_with("En el muelle, Dayana"))[0])
	assert_eq(texts[phone - 1], "Suben la playa en fila, contando cabezas. Esta vez la cuenta da.", "she calls the families after the count")
	# los-finales (2026-12-13): 4 -> 5, the piling line ("Pisamos arena...") is on every landing card.
	assert_eq(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {} as Dictionary[StringName, int]).size(), 5, "no companion: the slots stay empty")
	var lost := EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "en", {DAYANA: EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int])
	assert_eq(lost[4]["text"], "On the empty chair lie a rolled-up rag and an aloe leaf. Dayana would have said that's not a bandage, that's a disgrace.")


func test_she_speaks_spanish_first_and_english_too() -> void:
	for id: StringName in [&"dayana_talk", &"dayana_libreta"]:
		var dialogue := GameState.content.get_entry(&"dialogue", id) as DialogueData
		assert_not_null(dialogue, String(id))
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
