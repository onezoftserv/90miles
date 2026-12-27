extends GutTest
## lo-que-acaba-de-pasar (several capabilities, "A text knows what just happened") with exactly 1 player, offline
## (no hosting, no port, no second peer): what is said on the island is true at the second it is said.

const YOYO: StringName = &"yoyo"


func test_the_boatman_gives_whoever_just_met_him_time_to_look() -> void:
	var data := BoatmanData.of(YOYO)
	var job := BoatmanJob.new()
	var night: float = DayClock.NIGHT_START_S + 5.0
	job.step(data.min_stay_s - 4.0, night, data)
	assert_almost_eq(job.left_s(night, data), 4.0, 0.01, "about to row off")
	job.meet(data)
	assert_almost_eq(job.left_s(night, data), data.talk_stay_s, 0.01, "he told them what he needs")
	assert_eq(job.step(data.talk_stay_s - 1.0, night, data), [BoatmanJob.EVENT_HURRY] as Array[StringName])
	assert_eq(job.step(2.0, night, data), [BoatmanJob.EVENT_LEFT] as Array[StringName])
	var early := BoatmanJob.new()
	early.meet(data)
	assert_almost_eq(early.left_s(night, data), data.min_stay_s, 0.01, "met at once, he stays as long as ever")
	assert_true(RunSnapshot.JOB.has(&"kept_until_s"), "a run kept for later keeps his word")


func test_his_leaving_is_true_at_any_hour() -> void:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", YOYO) as NpcData, GameState.content)
	for locale: String in ["es", "en"]:
		var words: String = talk.form_text(BoatmanKeeper.LEFT_NOTICE, locale)
		for hour: String in ["sol", "sun", "noche", "night"]:
			assert_false(words.to_lower().split(" ").has(hour), words)


func test_the_crabs_are_announced_in_more_than_one_way() -> void:
	var tuning := load("res://resources/threat_tuning.tres") as ThreatTuning
	var ways: PackedStringArray = tuning.warning_ways()
	assert_gte(tuning.warning_way_count(), 4)
	assert_eq(tuning.warning_line("es"), "¡Ahí vienen los cangrejos!", "the plain one first")
	for way: int in tuning.warning_way_count():
		assert_string_contains(tuning.warning_line("es", way), "cangrejos" if way != 2 else "Cangrejos")
		assert_string_contains(tuning.warning_line("en", way).to_lower(), "crabs")


func test_nobody_who_starved_is_named_after_how_much_they_ate() -> void:
	for cause: StringName in [DeathCause.HUNGER, DeathCause.THIRST]:
		var session := CrossingRig.make_session(self, 1)
		Fechorias.of(session.body(1)).counts[Fechorias.Deed.ATE] = 40
		var summary := RunSummary.new()
		summary.entries = [{"peer": 1, "cause": cause, "dead": true}] as Array[Dictionary]
		summary._give_nicknames(session, 3)
		assert_eq(summary.entries[0]["nickname_id"] == &"nick_cuota_adelantada", cause != DeathCause.HUNGER, String(cause))
		assert_eq(Fechorias.of(session.body(1)).counts[Fechorias.Deed.ATE], 40, "the count itself stays")


func test_each_landing_is_greeted_by_the_sea_in_other_words() -> void:
	var tuning := Experiencia.tuning()
	var told: Dictionary[String, bool] = {}
	for landings: int in range(1, 4):
		for locale: String in ["es", "en"]:
			var words: String = tuning.level_line(0, locale, landings)
			assert_false(words.is_empty() or told.has(words), words)
			told[words] = true
	assert_eq(tuning.level_line(0, "es", 1), tuning.landed_line_es)
	assert_eq(tuning.level_line(0, "es", 0), tuning.level_lines_es[0], "and nobody who has not landed")


func test_the_wind_after_the_hurricane_waits_for_the_hurricane() -> void:
	var chain := GameState.content.get_entry(&"chains", &"storm_family") as ChainData
	var held: Array[StringName] = []
	for row: ChainRouteEntryData in chain.routes + chain.variants[0].routes:
		if row.hint_after_storm:
			held.append(row.route_id)
	# la-ultima-lectura: and what has to be gathered all over the cay, which is no time for it.
	held.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(held, [&"almendron", &"tabla", &"tarp_sail", &"wreck_repair"] as Array[StringName])
	var session := CrossingRig.make_session(self, 1)
	var sky := WorldSky.from_catalog(GameState.content)
	var hurricane := HurricaneKeeper.furnish(session, chain, sky)
	assert_true(hurricane.is_warned())
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	routes.chain_id = chain.id
	routes._session = session
	session.add_child(routes)
	var row := (load("res://scenes/ui/hud_notice.tscn") as PackedScene).instantiate() as HudNotice
	add_child_autofree(row)
	var words := RouteWords.new()
	add_child_autofree(words)
	words.bind(session, row)
	words._on_found(&"tarp_sail")
	words.step()
	assert_eq(words.pages_left(), 0, "nothing about the wind while the storm is on its way")
	assert_false(row.shown_text().contains("ciclón"), row.shown_text())
	hurricane.came = true
	sky.weather.call_off(hurricane.weather.id)
	words.step()
	assert_string_contains(row.shown_text(), "Después del ciclón", "and then it is told")


func test_the_libreta_writes_the_raft_that_broke_up_once_a_run() -> void:
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	assert_eq(lines.count(Libreta.WRECKED), 3)
	var book := Libreta.open(7, 0, lines)
	var first: Dictionary = book.write_arrival(2, 1, {"wrecked": true, "worn": true, "night": true})
	assert_true(String(first["id"]).begins_with("libreta_wrecked_"), first["id"])
	assert_false(String(book.write_arrival(3, 2, {"wrecked": true})["id"]).begins_with("libreta_wrecked_"), "once a run")
	var mourning := Libreta.open(7, 0, lines)
	assert_true(String(mourning.write_arrival(2, 1, {"wrecked": true, "deaths": 1})["id"]).begins_with("libreta_mourning_"), "a death comes first")


func test_the_book_at_the_end_is_not_a_list_of_walls() -> void:
	var table := ConsignaTable.standard()
	for locale: String in ["es", "en"]:
		var first: String = DeathLines.text(table.libreta_line(1), locale)
		var again: String = DeathLines.text(table.libreta_line(1, true), locale)
		assert_lt(again.length(), first.length(), "in fewer words")
		assert_string_contains(again, DeathLines.text(table.libreta_line(1), locale).get_slice("\"" if locale == "en" else "«", 1).left(10))
	var book := Libreta.open(7, 0, DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID))
	var stop: Dictionary = book.write_arrival(2, 1)
	book.write_note(&"wall", 2, 1, table.libreta_line(1, true), -1.0, true)
	assert_true(book.has_note(&"wall"), "the libreta keeps it")
	assert_eq(book.last_told()["id"], stop["id"], "and the sea sends back what happened to them")


func test_who_was_pulled_out_of_the_sea_says_goodbye_on_the_sand() -> void:
	var castaway := EncounterTuning.of(CrossingTuning.standard(), &"naufrago")
	assert_gte(LineWays.count(castaway.landed_note), 2)
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.helped = [&"naufrago"] as Array[StringName]
	var sent := CrossingResult.from_dict(result.to_dict())
	assert_eq(sent.helped, result.helped, "every peer knows who was aboard")
	var strange: Dictionary = result.to_dict()
	strange["helped"] = ["nobody", 3]
	assert_true(CrossingResult.from_dict(strange).helped.is_empty(), "and nobody the tuning does not know")


func test_what_every_ending_tells_alike_changes_from_one_ending_to_the_next() -> void:
	var perfil := Perfil.new()
	perfil.path = UserTmp.path("test_lqap_perfil.cfg")
	assert_eq(Finales.shared_in(Finales.next_tellings(perfil)), 0)
	perfil.keep_ending("ending_solo", 0)
	var next: int = Finales.next_tellings(perfil)
	assert_eq(Finales.shared_in(next), 1, "one ending read, whichever it was")
	assert_eq(Finales.telling_in(next, DataEnums.Ending.TODOS), 0, "Todos itself was never read")
	var flags: Dictionary[StringName, bool] = {}
	for line: DialogueLineData in EndingScene.own_lines(GameState.content.get_entry(&"dialogue", &"ending_todos") as DialogueData, EndingScene.STATE):
		for condition: ConditionData in line.conditions:
			flags[condition.ref_id] = true
	var first: Array[Dictionary] = EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {}, EndingScene.NO_VESSEL, 0, flags, 0, 0)
	var then: Array[Dictionary] = EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es", {}, EndingScene.NO_VESSEL, 0, flags, 0, 1)
	assert_eq(first.size(), then.size())
	var changed: int = 0
	for at: int in first.size():
		changed += 1 if first[at]["text"] != then[at]["text"] else 0
	assert_gte(changed, 3, "the car, the deal and the gull in other words")
	assert_eq(first[0]["text"], then[0]["text"], "the scene itself in its first telling")
	if FileAccess.file_exists(perfil.path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil.path))


func test_the_smugglers_begin_with_nobody_who_has_no_time() -> void:
	var data := SmugglersData.of(&"lancheros")
	assert_gte(data.landing_s, 5.0, "whoever lands reads where they are first")
	assert_true(data.has_time(DayClock.NIGHT_START_S + 1.0))
	assert_true(data.has_time(DayClock.DAY_S - data.dawn_s - 1.0))
	assert_false(data.has_time(DayClock.DAY_S - data.dawn_s + 1.0), "a hail at dawn, and they are gone")


func test_el_loco_gives_no_shade_away_at_night() -> void:
	var talk := GameState.content.get_entry(&"dialogue", &"el_loco_talk") as DialogueData
	var by_night: int = 0
	for state: DialogueStateData in talk.states:
		if state.state != &"greet" or not state.conditions.any(func(each: ConditionData) -> bool: return each.kind == ConditionData.Kind.DAY_PHASE_IS):
			continue
		by_night += 1
		for line: DialogueLineData in state.lines:
			assert_false(line.text_es.contains("la sombra sigue gratis") or line.text_es.begins_with("La sombra, gratis"), String(line.id))
	assert_gte(by_night, 3, "one for a stranger, two for whoever knows him")


# --- in a run ----------------------------------------------------------------------------------------

func test_yamile_knows_who_has_already_talked_to_her_friend() -> void:
	var rig := PeopleRig.new(self, "test_lo_que_acaba_de_pasar_solo")
	rig.before()
	var body: PlayerBody = rig.shell().session.body(1)
	var key: int = body.get_instance_id()
	var catalog: ContentCatalog = GameState.content
	var hers := catalog.get_entry(&"npcs", &"yamile") as NpcData
	assert_eq(NpcTalk.create(hers, catalog).state_lines(NpcTalk.GREET, key, body)[0], &"yamile_greet_1", "she sees them come, and calls Suset")
	NpcKeeper.of(CoopSession.of(body)).talk_of(&"suset").mark_met(key)
	assert_eq(NpcTalk.create(hers, catalog).state_lines(NpcTalk.GREET, key, body)[0], &"yamile_greet_con_suset_1", "Suset has told her")
	body.known_by[&"yamile"] = 1
	assert_eq(NpcTalk.create(hers, catalog).state_lines(NpcTalk.GREET, key, body)[0], &"yamile_greet_otra_vez_1", "and a friend from another run is that first")
	rig.after()
