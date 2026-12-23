extends GutTest
## papo: the pure rules of the first companion. His meters (thirst x1.5, the flask's swig, health
## at 0 thirst, death), what fills the flask, the aura of a full and a dry flask, the work factor of
## his skill, who may board a vessel and with how many seats, the walk on the dry grid, the flask in
## the companion state contract, and the ending's order with companions.

const PAPO: StringName = &"papo"

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", PAPO) as NpcData
	block = npc.companion


func test_his_thirst_drains_half_again_as_fast() -> void:
	var state := CompanionState.starting(npc)
	var flask: float = CompanionVitals.step(state, block.flask_max, block, 10.0)
	var base: float = CompanionVitals.SURVIVAL.thirst_per_s
	assert_almost_eq(state.thirst, CompanionState.FULL - base * 1.5 * 10.0, 0.0001)
	assert_eq(flask, block.flask_max, "no swig above the line")


func test_a_swig_from_the_flask_under_the_line() -> void:
	var state := CompanionState.starting(npc)
	state.thirst = block.flask_sip_below
	var flask: float = CompanionVitals.step(state, block.flask_max, block, 0.001)
	assert_almost_eq(flask, block.flask_max - block.flask_sip, 0.001)
	assert_gt(state.thirst, block.flask_sip_below)
	assert_almost_eq(state.flask, flask / block.flask_max, 0.0001, "the state shows the share left")


func test_parched_he_loses_health_and_dies() -> void:
	var state := CompanionState.starting(npc)
	state.thirst = 0.0
	state.health = 1.0
	var flask: float = CompanionVitals.step(state, 0.0, block, 1.0)
	assert_eq(flask, 0.0)
	assert_almost_eq(state.health, 1.0 - block.parched_health_per_s, 0.0001)
	assert_true(state.flask_empty())
	CompanionVitals.step(state, 0.0, block, 10.0)
	assert_false(state.alive, "dead at 0 health")
	var after: float = state.health
	CompanionVitals.step(state, 0.0, block, 10.0)
	assert_eq(state.health, after, "the dead are left alone")


func test_what_fills_the_flask() -> void:
	assert_eq(CompanionVitals.fill_of(block, &"rain_cup"), 50.0)
	assert_eq(CompanionVitals.fill_of(block, &"rum"), 100.0, "he takes rum gladly")
	assert_eq(CompanionVitals.fill_of(block, &"seawater_cup"), 0.0, "never seawater")
	# Re-pinned 2026-12-13 (la-foto): Ramón now has a flask (he joins for the last crossing); Mirta has none.
	var mirta := GameState.content.get_entry(&"npcs", &"mirta") as NpcData
	assert_null(mirta.companion)
	assert_eq(CompanionVitals.fill_of(mirta.companion, &"rain_cup"), 0.0, "no block, no flask")


func test_a_full_flask_is_company_and_a_dry_one_sinks_animo() -> void:
	var state := CompanionState.starting(npc)
	assert_eq(CompanionVitals.aura_of(state, block), &"company")
	state.flask = 0.0
	assert_eq(CompanionVitals.aura_of(state, block), &"pomo_vacio")
	var table := AnimoAuraTable.standard()
	assert_lt(table.aura(&"pomo_vacio").morale_per_s, 0.0)
	assert_false(table.aura(&"pomo_vacio").keeps_company)
	state.alive = false
	assert_eq(CompanionVitals.aura_of(state, block), &"", "the dead carry none")


func test_his_skill_is_for_rafts_built_fitted_and_mended() -> void:
	for id: StringName in [&"raft", &"raft_mend", &"raft_calafateo"]:
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		assert_eq(CompanionVitals.work_factor(block, recipe), 2.0, String(id))
	var bench := GameState.content.get_entry(&"recipes", &"workbench") as RecipeData
	if bench != null:
		assert_eq(CompanionVitals.work_factor(block, bench), 1.0, "not a bench")
	assert_eq(CompanionVitals.stat_factor(block, ModifierData.Stat.REPAIR_SPEED), 2.0)
	assert_eq(CompanionVitals.work_factor(null, GameState.content.get_entry(&"recipes", &"raft") as RecipeData), 1.0)


func test_who_rides_with_how_many_seats() -> void:
	var turtle := GameState.content.get_entry(&"routes", &"turtle") as RouteData
	assert_true(CompanionKeeper.may_ride(block, turtle, 1), "a lone rider leaves room on Vieja")
	assert_false(CompanionKeeper.may_ride(block, turtle, 2), "two riders fill her: his seat counts")
	for id: StringName in [&"raft", &"wreck_repair", &"fishing_boat"]:
		assert_true(CompanionKeeper.may_ride(block, GameState.content.get_entry(&"routes", id) as RouteData, 4), "%s takes everyone" % id)
	assert_true(CompanionKeeper.may_ride(block, GameState.content.get_entry(&"routes", &"dolphins") as RouteData, 1), "he swims")
	var walker := block.duplicate() as CompanionData
	walker.can_swim = false
	assert_false(CompanionKeeper.may_ride(walker, GameState.content.get_entry(&"routes", &"dolphins") as RouteData, 1))
	walker.allowed_vessels = [DataEnums.Vessel.BOAT] as Array[DataEnums.Vessel]
	assert_false(CompanionKeeper.may_ride(walker, GameState.content.get_entry(&"routes", &"raft") as RouteData, 1))


func test_he_walks_after_the_leader_and_stops_short() -> void:
	var built := IslandLayout.build(GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData)
	var follow := CompanionFollow.for_island(built)
	var cells: Array[Vector2i] = NpcPlacement.free_cells(built)
	var start: Vector2 = IslandLayout.cell_center(cells[0])
	var goal: Vector2 = IslandLayout.cell_center(cells[-1])
	var at: Vector2 = start
	# The path across the sandbar is some 130 tiles: 40 s at a run is plenty.
	for i: int in 2400:
		at = follow.step(at, goal, 4.0, 6.0, 1.0 / 60.0)
		assert_true(CreatureNav.is_open(follow.grid, CreatureNav.cell_of(at)), "never in deep water")
	assert_lte(at.distance_to(goal), (CompanionFollow.GAP_TILES + 1.0) * CreatureNav.TILE, "beside the leader")
	assert_eq(follow.step(at, goal, 4.0, 6.0, 1.0), at, "within the gap he stands")
	assert_lt(follow.plans, 100, "the path is not planned every frame")


func test_the_leader_is_the_nearest_living_player() -> void:
	assert_null(CompanionFollow.leader(Vector2.ZERO, [] as Array[PlayerBody]))


func test_the_flask_in_the_state_contract() -> void:
	var state := CompanionState.starting(npc)
	assert_eq(state.flask, 1.0)
	# Re-pinned 2026-12-13 (la-foto): Ramón joins now (by his favour); Mirta never does.
	assert_eq(CompanionState.starting(GameState.content.get_entry(&"npcs", &"mirta") as NpcData), null, "Mirta does not join")
	var copy := CompanionState.from_variant(state.to_dict())
	assert_eq(copy.flask, 1.0)
	var raw := state.to_dict()
	raw.erase("flask")
	assert_eq(CompanionState.from_variant(raw).flask, CompanionState.NO_FLASK, "an older answer has no flask")
	raw["flask"] = 7.0
	assert_eq(CompanionState.from_variant(raw).flask, 1.0, "clamped")
	raw["flask"] = NAN
	assert_null(CompanionState.from_variant(raw), "not finite: no companion")


func test_the_ending_counts_companions() -> void:
	assert_eq(EndingScene.pick(true, false, 2, 1, 0), DataEnums.Ending.TODOS, "one player and Papo ashore")
	assert_eq(EndingScene.pick(true, false, 2, 1, 1), DataEnums.Ending.LOS_QUE_LLEGAMOS, "Papo lost")
	assert_eq(EndingScene.pick(true, false, 2, 0, 0), DataEnums.Ending.LOS_QUE_LLEGAMOS, "nobody met")
	assert_eq(EndingScene.pick(true, false, 1, 1, 1), DataEnums.Ending.SOLO, "alone, whatever was lost")
	assert_eq(EndingScene.pick(false, true, 2, 1, 0), DataEnums.Ending.DEVUELTO, "devuelto first")
	assert_true(EndingScene.fills(EndingRoleData.NpcEndState.LOST, EndingRoleData.NpcEndState.LEFT_BEHIND))
	assert_true(EndingScene.fills(EndingRoleData.NpcEndState.LOST, EndingRoleData.NpcEndState.DIED))
	assert_false(EndingScene.fills(EndingRoleData.NpcEndState.LOST, EndingRoleData.NpcEndState.ARRIVED))
	var todos := EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "en", {PAPO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	assert_eq(todos[2]["text"], "Papo climbs down last and gives whatever brought us two pats, like his old Chevy: \"Nothing to it, mijo. Ten minutes and she's good as new.\"", "his beach line, in English too")
	var left := EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {PAPO: EndingRoleData.NpcEndState.LEFT_BEHIND} as Dictionary[StringName, int])
	# los-finales (2026-12-13): 5 -> 6, the piling line ("Pisamos arena...") is on every landing card.
	assert_eq(left.size(), 6, "left behind, his chair is empty too")


func test_he_speaks_spanish_first_and_english_too() -> void:
	for id: StringName in [&"papo_talk", &"papo_libreta", &"ending_todos"]:
		var dialogue := GameState.content.get_entry(&"dialogue", id) as DialogueData
		assert_not_null(dialogue, String(id))
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				if line.slot.is_empty():
					assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
