extends GutTest
## te-conozco: the people who remember count the runs they met this player in, and greet them so in the
## next; Rodríguez opens the acta so for a party he has caught in another run; this run's own greetings
## come first. The libreta reads a line of a pool again only once the others were read. With exactly 1
## player, offline; every profile is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAMON: StringName = &"ramon"
const RODRIGUEZ: StringName = &"rodriguez"
## otra-vez-tu: everybody who greets by it, with the dialogue that says it, and how many ways they have to
## greet a face they know.
const PEOPLE: Dictionary[StringName, StringName] = {
	&"ramon": &"ramon_talk", &"caridad": &"caridad_talk", &"fefa": &"fefa_talk", &"mirta": &"mirta_talk",
	&"tito": &"tito_talk", &"el_loco": &"el_loco_talk", &"rosita": &"rosita_talk",
	&"rodriguez": &"beat_la_captura", &"yamile": &"yamile_talk", &"suset": &"suset_talk",
	&"turista": &"turista_talk", &"yoyo": &"yoyo_talk", &"garrido": &"garrido_talk", &"eusebio": &"eusebio_talk",
	&"senora_del_cayo": &"senora_del_cayo_talk", &"los_del_motor": &"los_del_motor_talk",
	&"otros_balseros": &"otros_balseros_talk", &"el_chino": &"el_chino_talk", &"dayana": &"dayana_talk",
	&"alfredo": &"alfredo_talk", &"marisol": &"marisol_talk", &"papo": &"papo_talk", &"tania": &"tania_talk",
	&"tomas": &"tomas_talk", &"yunior": &"yunior_talk", &"yusnavy": &"yusnavy_talk",
}
const RUN_SEED: int = 7
## Who speaks in whole words: the teacher, the inspector on duty and Gary, who learned them from a book.
const WHOLE_WORDS: Array[StringName] = [&"caridad", &"garrido", &"turista"]
const TEXTBOOK: Array[String] = [" para ", " nada ", " todo ", " todos ", " está ", " estoy ", " estás "]

var settings_path: String = UserTmp.path("test_te_conozco_settings.cfg")
var perfil_path: String = UserTmp.path("test_te_conozco_perfil.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func _met_before(id: StringName, times: int) -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.add_count(Conocidos.COUNT_KEY % id, times)
	perfil.save()


func _player(known: Dictionary[StringName, int]) -> PlayerBody:
	var body := _shell().session.body(1)
	body.known_by = known
	return body


func _greeting(id: StringName, body: PlayerBody) -> Array[StringName]:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content, RUN_SEED)
	return talk.state_lines(NpcTalk.GREET, 1, body)


# --- the words --------------------------------------------------------------------------------------

func test_everyone_who_remembers_has_a_greeting_for_it_in_both_languages() -> void:
	for id: StringName in GameState.content.list_ids(&"npcs"):
		assert_eq(Conocidos.remembers(id), PEOPLE.has(id), "%s" % id)
	for id: StringName in PEOPLE:
		var dialogue := GameState.content.get_entry(&"dialogue", PEOPLE[id]) as DialogueData
		var asked: int = 0
		for state: DialogueStateData in dialogue.states:
			for condition: ConditionData in state.conditions:
				if condition.kind != ConditionData.Kind.RETURNING:
					continue
				asked += 1
				assert_eq(condition.ref_id, id, "it asks about the one who speaks")
				for line: DialogueLineData in state.lines:
					assert_ne(line.text_es, "", String(line.id))
					assert_ne(line.text_en, "", String(line.id))
					assert_lte(ScenePanel.wrap_count(line.text_es), NpcTalkPanel.MAX_LINES, "%s fits the panel" % line.id)
					assert_lte(ScenePanel.wrap_count(line.text_en), NpcTalkPanel.MAX_LINES, "%s fits the panel in English" % line.id)
					for word: String in TEXTBOOK:
						assert_false(not WHOLE_WORDS.has(id) and (" %s " % line.text_es.to_lower()).contains(word), "%s: '%s'" % [line.id, word])
		assert_gt(asked, 0, "%s greets a face they know" % id)


func test_a_known_face_is_greeted_so_and_an_old_one_differently() -> void:
	var body := _player({})
	var strangers: Array[StringName] = _greeting(RAMON, body)
	assert_eq(strangers[0], &"ramon_greet_1", "a stranger")
	body.known_by = {&"mirta": 9}
	assert_eq(_greeting(RAMON, body), strangers, "Mirta's memory is not his")
	body.known_by = {RAMON: 1}
	assert_eq(_greeting(RAMON, body)[0], &"ramon_greet_otra_vez_1")
	body.known_by = {RAMON: 2}
	assert_eq(_greeting(RAMON, body)[0], &"ramon_greet_otra_vez_1")
	# gente-con-memoria: the fourth meeting, not the fifth.
	body.known_by = {RAMON: 3}
	assert_eq(_greeting(RAMON, body)[0], &"ramon_greet_de_siempre_1")


func test_what_happened_this_run_comes_first() -> void:
	var body := _player({RAMON: 5, &"rosita": 5, &"caridad": 5})
	var session := CoopSession.of(body)
	session.run_record.set_flag(&"rode_with_ramon")
	assert_eq(_greeting(RAMON, body)[0], &"ramon_greet_rode_1", "the trip they shared")
	body.inventory.add(&"foto_del_hijo", 1)
	assert_eq(_greeting(RAMON, body)[0], &"ramon_greet_photo_1", "his son's photo")
	session.run_record.set_flag(&"huracan_paso")
	assert_eq(_greeting(&"rosita", body)[0], &"rosita_after_greet", "the hurricane that passed")
	# hasta-en-balsa: a colleague's greeting introduces her, so it is for the first time only.
	body.background_id = &"maestro"
	assert_true(String(_greeting(&"caridad", body)[0]).begins_with("caridad_greet_de_siempre"), "%s" % [_greeting(&"caridad", body)])
	body.known_by = {}
	assert_eq(_greeting(&"caridad", body)[0], &"caridad_greet_maestro_1", "a colleague")


func test_rosita_still_says_what_to_do_about_the_hurricane() -> void:
	var body := _player({&"rosita": 1})
	assert_eq(_greeting(&"rosita", body), [&"rosita_greet_otra_vez_1", &"rosita_greet_otra_vez_2", &"rosita_greet_bote"] as Array[StringName])


# --- the count --------------------------------------------------------------------------------------

func test_a_solo_run_counts_who_it_met_and_the_next_run_is_greeted_so() -> void:
	var shell := _shell()
	assert_true(shell.session.body(1).known_by.is_empty(), "a first run knows nobody")
	for id: StringName in [&"coast_cay", &"reef_traps"] as Array[StringName]:
		shell.travel.travel(id)
		await wait_process_frames(2)
	var npcs := NpcKeeper.of(shell.session)
	var ramon := npcs.body_of(RAMON)
	assert_not_null(ramon, "on the first reef")
	if ramon == null:
		return
	shell.session.body(1).global_position = ramon.global_position + Vector2(0.0, 8.0)
	ramon.interactable.use(shell.session.body(1))
	assert_eq(npcs.last_heard[0], &"ramon_greet_1", "a stranger")
	npcs.panel.close()
	ramon.interactable.use(shell.session.body(1))
	npcs.panel.close()
	LibretaKeeper.close(shell.session, RunSummary.new())
	var kept := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(Conocidos.of_profile(kept), {RAMON: 1} as Dictionary[StringName, int], "once a run, however many talks")
	shell.free()
	NetManager.leave()
	NetManager.start_solo()
	var next := _shell()
	assert_eq(next.session.body(1).known_by, {RAMON: 1} as Dictionary[StringName, int])
	assert_eq(_greeting(RAMON, next.session.body(1))[0], &"ramon_greet_otra_vez_1", "the next run")


func test_rodriguez_counts_the_runs_he_caught_and_opens_so() -> void:
	_met_before(RODRIGUEZ, 1)
	FixtureIslands.put_in()
	var shell := _shell()
	var body := shell.session.body(1)
	var scene := CaptureScene.of(shell.session)
	var said: Array[StringName] = []
	scene.line_changed.connect(func() -> void: said.append(scene.current_line_id))
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	scene.on_captured(body, null)
	await wait_process_frames(2)
	assert_eq(said, [&"captura_open_otra_vez_singular"] as Array[StringName], "one player, in the singular")
	var kept: Dictionary[String, int] = RecuerdosKeeper.of(shell.session).run_counts
	assert_eq(kept.get("met_rodriguez", 0), 1, "and this run counts too")
	FixtureIslands.take_out()


func test_a_claim_is_checked() -> void:
	var ids := PackedStringArray(["ramon", "nobody", "lancheros", "tito", "mirta"])
	var known := Conocidos.checked(ids, PackedInt32Array([100000, 3, 3, -2]))
	assert_eq(known, {RAMON: Conocidos.MAX_TIMES} as Dictionary[StringName, int])


# --- the libreta ------------------------------------------------------------------------------------

func test_a_line_is_read_again_only_once_the_others_were() -> void:
	var perfil := Perfil.load_from(perfil_path)
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	# The two pools differ in size, so that they do not come round together (cuarenta-viajes).
	var sizes: Array[int] = [lines.count(&"stop_2"), lines.count(Libreta.LANDING)]
	var order: Array[StringName] = []
	for run: int in sizes.max() * 2:
		var book := Libreta.open(run * 31 + 5, 0, lines)
		book.read_before = perfil.read_lines.duplicate()
		order.append(book.write_arrival(2, 1)["id"])
		order.append(book.write_landing(3)["id"])
		perfil.keep_read(book.read_ids())
		perfil.save()
		perfil = Perfil.load_from(perfil_path)
	for at: int in 2:
		var pool: int = sizes[at]
		var first: Array[StringName] = []
		var second: Array[StringName] = []
		for run: int in pool:
			first.append(order[run * 2 + at])
			second.append(order[(pool + run) * 2 + at])
		assert_eq(first.size(), pool)
		for id: StringName in first:
			assert_eq(first.count(id), 1, "%s once in %d runs" % [id, pool])
		assert_eq(second, first, "then the one read longest ago")


func test_a_first_run_reads_what_it_always_read_and_the_list_is_bounded() -> void:
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	var book := Libreta.open(RUN_SEED, 0, lines)
	assert_eq(book.write_arrival(3, 2)["id"], Libreta.open(RUN_SEED, 0, lines).write_arrival(3, 2)["id"])
	var perfil := Perfil.new(perfil_path)
	var many := PackedStringArray()
	for i: int in Perfil.MAX_READ + 10:
		many.append("line_%d" % i)
	perfil.keep_read(many)
	perfil.keep_read(PackedStringArray(["line_50", ""]))
	assert_eq(perfil.read_lines.size(), Perfil.MAX_READ)
	assert_eq(perfil.read_lines[-1], "line_50", "read last")
	assert_eq(perfil.read_lines.count("line_50"), 1)
