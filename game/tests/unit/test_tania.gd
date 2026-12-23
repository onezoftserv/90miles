extends GutTest
## tania: the pure rules of the fifth companion. Her patrol forecast (when the next boat comes round,
## from a boat's synced clock and state), her found texts (a page laid on twice its islands), her
## flight from a squad (the state contract's `fled`, her badge, no boarding), the companion lot with
## four companions in it, where she stands (beside the coast cay's observation post), and her lines
## in *Todos* (the credits with El Chino) and as the last screen when she is lost.

const TANIA: StringName = &"tania"

var npc: NpcData
var block: CompanionData


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", TANIA) as NpcData
	block = npc.companion


func test_she_is_content() -> void:
	assert_not_null(npc, "tania.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 27)
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	assert_eq([rule.min_island, rule.max_island], [2, 2], "the coast cay, island 2")
	assert_true(rule.stand_by_hut, "beside the observation post")
	# marisol (2026-12-12): 0.35 to 0.3 with five in the lot; alfredo (2026-12-12): 0.25 with six.
	assert_almost_eq(rule.chance, 0.25, 0.0001)
	assert_almost_eq(CompanionVitals.stat_factor(block, ModifierData.Stat.TEXT_FIND_RATE), 2.0, 0.0001, "found texts at 2x")
	assert_true(block.abilities.has(CompanionData.Ability.PREDICT_PATROL_LOOP))
	assert_true(block.flees_squads)
	assert_gt(block.water_health_per_s, 0.0, "the sea is no place to wait")
	assert_not_null(NpcLookData.frame_of(TANIA), "her figure, composed from the people parts")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("tania") or line.contains("companion") or line.contains("last_wall"), line)


func test_the_forecast_reads_the_boats_clock() -> void:
	var boat := _boat(150.0, 0)
	assert_almost_eq(PatrolForecast.seconds_to_pass(boat), 30.0, 0.001, "away at 150 s of a 180 s period: back in 30")
	boat.route_t = 125.0
	assert_almost_eq(PatrolForecast.seconds_to_pass(boat), 55.0, 0.001)
	boat.route_t = 60.0
	boat.state_id = 2
	assert_eq(PatrolForecast.seconds_to_pass(boat), 0.0, "on its lap: here now")
	boat.state_id = 6
	assert_eq(PatrolForecast.seconds_to_pass(boat), 0.0, "docked: here now")
	var crab := (load("res://scenes/creatures/creature.tscn") as PackedScene).instantiate() as Creature
	crab.data = GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	add_child_autofree(crab)
	crab.set_physics_process(false)
	assert_eq(PatrolForecast.seconds_to_pass(crab), PatrolForecast.NONE, "a crab patrols nothing")
	assert_eq(PatrolForecast.next_pass_s([crab] as Array[Node]), PatrolForecast.NONE)
	var other := _boat(170.0, 0)
	boat.state_id = 0
	boat.route_t = 125.0
	assert_almost_eq(PatrolForecast.next_pass_s([boat, other, crab] as Array[Node]), 10.0, 0.001, "the soonest boat")
	assert_eq(PatrolForecast.clock_text(80.0), "1:20")
	assert_eq(PatrolForecast.clock_text(9.2), "0:10", "rounded up")


# palabra-de-balsero: in a squall the boats are in port and the clock of the one that was coming stands still.
func test_solo_in_a_squall_no_boat_is_coming_but_one_docked_is_here() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var boat := _boat(60.0, 0)
	boat.add_to_group(&"creatures")
	assert_eq(PatrolForecast.next_pass_s(PatrolForecast.boats_of(self)), 0.0, "on its lap: here now")
	WeatherManager.sky.weather.start_weather(&"squall")
	assert_eq(PatrolForecast.next_pass_s(PatrolForecast.boats_of(self)), PatrolForecast.NONE, "it went to port")
	boat.state_id = 6
	assert_eq(PatrolForecast.next_pass_s(PatrolForecast.boats_of(self)), 0.0, "its squad is ashore: still here")
	WeatherManager.sky.weather.start_weather(&"neblina")
	boat.state_id = 0
	assert_eq(PatrolForecast.next_pass_s(PatrolForecast.boats_of(self)), 0.0, "fog keeps nobody in port")
	WeatherManager.sky.start_at(0.0)


func test_found_texts_at_twice_the_rate() -> void:
	var page := FoundPage.new()
	page.islands_per_run = 1
	assert_eq(FoundPages.islands_for(page, 1.0), 1)
	assert_eq(FoundPages.islands_for(page, 2.0), 2, "a page of one island goes on two")
	page.islands_per_run = 3
	assert_eq(FoundPages.islands_for(page, 2.0), 6)
	assert_eq(FoundPages.islands_for(page, 0.5), 3, "never fewer than its own")


func test_fled_in_the_contract_the_badge_and_the_boarding() -> void:
	var state := CompanionState.starting(npc)
	var tuning := load("res://resources/companion_badge_tuning.tres") as CompanionBadgeTuning
	assert_true(tuning.problems().is_empty())
	state.fled = true
	assert_true(CompanionState.from_variant(state.to_dict()).fled)
	var raw := state.to_dict()
	raw.erase("fled")
	assert_false(CompanionState.from_variant(raw).fled, "an older answer has not fled")
	raw["fled"] = "yes"
	assert_null(CompanionState.from_variant(raw), "not a bool: no companion")
	state.thirst = 5.0
	assert_eq(CompanionNeed.of(state, block, tuning), CompanionNeed.Kind.FLED, "in the water first, thirst after")
	assert_eq(CompanionNeed.line(state, block, tuning, "es"), "Se tiró al agua")
	assert_eq(CompanionNeed.line(state, block, tuning, "en"), "Jumped in the sea")
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_false(CompanionKeeper.may_ride(block, raft, 1, state), "in the water she boards nothing")
	state.fled = false
	assert_true(CompanionKeeper.may_ride(block, raft, 1, state))


func test_the_lot_with_four_companions() -> void:
	assert_not_null(CompanionLot.lot_rule(npc), "she is in the lot")
	var sizes: Array[int] = [0, 0, 0, 0]
	var met: int = 0
	for run_seed: int in range(1, 401):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		assert_between(plan.size(), 1, CompanionLot.MAX_PER_RUN)
		sizes[plan.size()] += 1
		if plan.has(TANIA):
			met += 1
			assert_eq(plan[TANIA], 2, "always the coast cay")
	# Seeds 1 to 400 on 2026-12-12: 176 runs of one, 140 of two, 84 of three; her in 151.
	# marisol (2026-12-12), five in the lot at 0.3: 172 of one, 127 of two, 101 of three; her in 128.
	# alfredo (2026-12-12), six in the lot at 0.25: 174 of one, 126 of two, 100 of three; her in 104
	# (bound re-pinned).
	# tomas (2026-12-12), seven in the lot: 167 of one, 129 of two, 104 of three; her in 102.
	assert_between(met, 80, 190, "about a quarter of runs, and more with the floor")
	assert_between(sizes[1], 140, 220, "most runs meet one or two from the lot")
	assert_between(sizes[3], 50, 120, "three in about a fifth")


func test_her_lines_in_the_endings() -> void:
	var with_chino: Dictionary[StringName, int] = {TANIA: EndingRoleData.NpcEndState.ARRIVED, &"el_chino": EndingRoleData.NpcEndState.ARRIVED}
	var texts := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", with_chino))
	assert_true(texts[-3].ends_with("Fin de la transmisión."), "el Chino narrates the credits")
	assert_eq(texts[-1], "Hashtag FinDeLaTransmisión. Hashtag Llegamos. Hashtag... ya, ya, me callo.", "and Tania with him, last")
	var alone := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {TANIA: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int]))
	assert_true(alone[-2].begins_with("Tania escribe en la arena mojada"))
	var wall: String = "En una pared de la garita del cayo, con letra apretada, quedó lo último que escribió Tania: «Aquí estuvo una que no se calló. Si alguien lee esto, ya llegó. Hashtag NoMeCallé»."
	var lost: Dictionary[StringName, int] = {TANIA: EndingRoleData.NpcEndState.DIED}
	assert_eq(_texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", lost))[-1], wall, "her wall is the last screen")
	assert_eq(_texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", lost))[-1], wall, "for a lone balsero too")
	var none: Dictionary[StringName, int] = {}
	# los-finales (2026-12-13): 5 -> 6, the piling line ("Pisamos arena...") is on every landing card.
	assert_eq(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", none).size(), 6, "nobody lost: Solo as before")


func test_she_speaks_spanish_first_and_english_too() -> void:
	for id: StringName in [&"tania_talk", &"tania_libreta"]:
		var dialogue := GameState.content.get_entry(&"dialogue", id) as DialogueData
		assert_not_null(dialogue, String(id))
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
	var talk := GameState.content.get_entry(&"dialogue", &"tania_talk") as DialogueData
	var states: Array[StringName] = []
	for state: DialogueStateData in talk.states:
		states.append(state.state)
	for wanted: StringName in [&"greet", &"join", &"chat", &"forecast_soon", &"forecast_later", &"talked_back", &"flee", &"ending_credits", &"ending_last_wall"]:
		assert_true(states.has(wanted), String(wanted))


# A patrol boat standing still (no world) with its clock at `route_t` and state `state_id`.
func _boat(route_t: float, state_id: int) -> Creature:
	var boat := (load("res://scenes/creatures/creature.tscn") as PackedScene).instantiate() as Creature
	boat.data = GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	add_child_autofree(boat)
	boat.set_physics_process(false)
	boat.route_t = route_t
	boat.state_id = state_id
	return boat


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found
