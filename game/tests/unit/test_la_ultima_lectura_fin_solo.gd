extends GutTest
## la-ultima-lectura: the last pages of a run, and what is found on the beaches, as seven readers of 24 whole runs
## asked for them. Exactly one player, offline.

var perfil_path: String = UserTmp.path("test_la_ultima_lectura_fin.cfg")


func after_each() -> void:
	Habla.set_locale("es")
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func test_solo_another_face_of_a_cay_is_the_other_one() -> void:
	var keeper: RecuerdosKeeper = autofree(RecuerdosKeeper.new())
	keeper.perfil = Perfil.load_from(perfil_path)
	var all: Array[Sight] = LoVisto.isles()
	var plain: Sight = null
	var face: Sight = null
	for sight: Sight in all:
		if not sight.variant.is_empty() and face == null:
			face = sight
	for sight: Sight in all:
		if sight.isle == face.isle and sight.variant.is_empty():
			plain = sight
	var named: String = plain.name
	keeper.run_counts[plain.keys[0]] = 1
	assert_eq(keeper._new_sights(LoVisto.isles())[0].name, named, "the first time at all")
	keeper.perfil.counts[face.keys[0]] = 1
	var now: Array[Sight] = keeper._new_sights(LoVisto.isles())
	assert_eq(now.size(), 1)
	assert_eq(now[0].name, "%s (el otro)" % named, "the arrow sent them to that name before")
	Habla.set_locale("en")
	assert_string_ends_with(keeper._new_sights(LoVisto.isles())[0].name, " (the other one)")
	# And a new face goes by its own name.
	keeper.run_counts.clear()
	keeper.perfil.counts.clear()
	keeper.perfil.counts[plain.keys[0]] = 1
	keeper.run_counts[face.keys[0]] = 1
	Habla.set_locale("es")
	assert_eq(keeper._new_sights(LoVisto.isles())[0].name, face.name)


func test_solo_the_last_level_is_said_in_another_way_the_next_run() -> void:
	var tuning := PracticaTuning.standard()
	assert_eq(tuning.problems(), PackedStringArray())
	assert_gte(LineWays.count(tuning.top_line), 2)
	for locale: String in ["es", "en"]:
		var first: String = tuning.gained_line(DataEnums.Skill.BUILDING, 3, true, locale, 0)
		var then: String = tuning.gained_line(DataEnums.Skill.BUILDING, 3, true, locale, 1)
		assert_ne(first, then)
		for said: String in [first, then]:
			assert_string_contains(said, tuning.skill_name(DataEnums.Skill.BUILDING, locale))
			assert_string_contains(said, "3")


func test_solo_what_stays_does_not_say_that_all_of_it_does() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var said: String = Habla.t(SummaryScreen.CARRIED) % "Pesca 1"
		assert_string_contains(said, "Pesca 1")
		assert_false(said.contains("Ya sales con") or said.contains("What you learned stays"), said)


# One skill rose and another was carried already: both start the next run, so both are named.
func test_solo_what_the_next_run_starts_with_is_named_whole() -> void:
	var rig := PeopleRig.new(self, "test_la_ultima_lectura_fin_solo")
	rig.before()
	var shell := rig.shell()
	var keeper := LibretaKeeper.of(shell.session)
	var tuning := PracticaTuning.standard()
	var cap: int = Experiencia.tuning().carry_cap_level
	var fishing: int = tuning.xp_for(1)
	keeper.perfil.carried_xp[int(DataEnums.Skill.FISHING)] = fishing
	var practica: Practica = Oficio.of(shell.session.body(1)).practica
	practica._xp[DataEnums.Skill.BUILDING] = tuning.xp_for(cap) * 4
	var made := RunSummary.new()
	keeper.close_run(made)
	assert_string_contains(made.carried, tuning.skill_name(DataEnums.Skill.BUILDING, "es"))
	assert_string_contains(made.carried, tuning.skill_name(DataEnums.Skill.FISHING, "es"), "not lost: %s" % made.carried)
	rig.after()


# The first landing of all and then another ending with the same friend: nobody and no page says the same words.
func test_solo_another_ending_with_the_same_friend_is_told_in_other_words() -> void:
	var perfil := Perfil.load_from(perfil_path)
	var read: Array[PackedStringArray] = []
	for lost: bool in [false, true]:
		var made := RunSummary.new()
		made.landed = true
		made.entries.append({"name": "Yuni", "dead": false, "route_id": &"raft"})
		made.companion_fates = {&"el_chino": EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int]
		made.companions_saved = 1
		if lost:
			made.companion_fates[&"papo"] = EndingRoleData.NpcEndState.LEFT_BEHIND
			made.companions_lost = 1
		EndingScene.fill(made, false, GameState.content, "es", Finales.next_tellings(perfil), Finales.landed_before(Finales.landings(perfil)))
		assert_eq(made.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS if lost else DataEnums.Ending.TODOS)
		perfil.keep_ending(String(EndingScene.IDS[made.ending_id]), made.ending_telling)
		perfil.add_count(Perfil.NPC_LANDED_COUNT % "el_chino")
		var pages := PackedStringArray()
		for page: Dictionary in made.ending_pages:
			pages.append(page["text"])
		read.append(pages)
	assert_gt(read[0].size(), 4)
	var again: Array = Array(read[1]).filter(func(page: String) -> bool: return read[0].has(page))
	assert_eq(again, [], "read two runs ago, word for word")


func test_the_landings_go_to_the_run_and_nothing_else_is_taken_for_them() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.add_count(Perfil.NPC_LANDED_COUNT % "papo", 3)
	var rows: PackedStringArray = Finales.landings(perfil)
	assert_lte(rows.size(), CoopSession.MAX_LANDED)
	var state: Dictionary = CoopSession.checked_world_state({CoopSession.LANDED_KEY: rows})
	assert_eq(Finales.landed_before(state[CoopSession.LANDED_KEY])[&"papo"], 3)
	assert_eq(Finales.landed_before(null).size(), 0)
	assert_eq(Finales.landed_before(PackedStringArray(["papo", "papo|x", "a|b|c"])).size(), 0)
	assert_eq(Finales.landed_before(PackedStringArray(["papo|-4"]))[&"papo"], 0)


# A mend finishes with the pages of the way off up: the page, "Listo" and the level come together, and the level was the
# one that nobody read.
func test_solo_a_level_the_row_had_no_room_for_is_read_afterwards() -> void:
	var rig := PeopleRig.new(self, "test_la_ultima_lectura_fin_solo")
	rig.before()
	var shell := rig.shell()
	var hud: RunHud = shell.hud
	hud.set_process(false)
	for node: Node in [hud.notice, hud.notice.pages, hud.route_words, hud.rumbo_words, hud.variant_watch, hud.smoke]:
		node.set_process(false)
	hud.notice.covered = func() -> bool: return false
	hud.notice.pages.clear()
	hud.notice.clear()
	CoopSession.fall_silent(shell.session.body(1))
	hud.notice.show_line("Una página.", 6.0, HudNotice.Priority.ALERT)
	hud.notice.show_line("Listo.", HudNotice.AUTO_S, HudNotice.Priority.REFUSAL)
	hud._on_practica_leveled(DataEnums.Skill.BUILDING, 1)
	var level: String = hud._levels_due.keys()[0]
	assert_false(hud.notice.has_line(level), "no room for it")
	var up_s: float = 0.0
	for _turn: int in 300:
		hud.notice._process(0.1)
		hud._say_levels(0.1)
		up_s += 0.1 if hud.notice.shown_text() == level else 0.0
	assert_almost_eq(up_s, PracticaTuning.standard().line_s, 0.25, "once, whole")
	rig.after()


func test_solo_the_paper_found_most_has_a_way_for_two_runs() -> void:
	var camp := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, &"campamento") as ParajeData
	assert_eq(camp.more_signs_es.size(), 4, "it stands twice a run")
	assert_eq(camp.more_signs_en.size(), camp.more_signs_es.size())
	var wreck := GameState.content.get_entry(&"set_pieces", &"balsa_rota") as SetPieceData
	assert_eq(LineWays.count(wreck.more_descriptions), 2)
