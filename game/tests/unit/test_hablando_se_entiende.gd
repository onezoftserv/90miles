extends GutTest
## hablando-se-entiende (npcs-dialogue "Two companions talk"), with exactly 1 player, offline: every pair of
## companions has an exchange; two who stand together near the player say it once a run, one after the
## other and each over their own head, when there is no news to tell.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
const PAPO: StringName = &"papo"
const CHINO: StringName = &"el_chino"
const ACTA: StringName = &"ya_hay_acta"
const RUN_SEED: int = 7

var settings_path: String = UserTmp.path("test_hablando_se_entiende_settings.cfg")
var shell: GameShell
# "speaker: words" of every call shown, in order.
var said: Array[String] = []


func before_each() -> void:
	said.clear()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A lone player on the sandbar with Papo and El Chino beside them.
func _open() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	_keeper().talk_of(PAPO)
	_keeper().talk_of(CHINO)
	_keeper().companions._join(PAPO, body.global_position + Vector2(-16.0, 0.0))
	_keeper().companions._join(CHINO, body.global_position + Vector2(16.0, 0.0))
	shell.session.call_shown.connect(func(speaker: Node2D, words: String) -> void:
		said.append("%s: %s" % [(speaker as CompanionBody).npc_id, words]))
	_keeper().news.island_ready()
	return body


func _keeper() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


func _exchange(opener: StringName, other: StringName) -> Array[DialogueLineData]:
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", StringName("%s_talk" % opener)) as DialogueData).states:
		if state.state == StringName(NpcTalk.EXCHANGE % other):
			return state.lines
	return [] as Array[DialogueLineData]


func test_every_pair_has_something_to_say_to_each_other() -> void:
	for one: int in MATES.size():
		for two: int in range(one + 1, MATES.size()):
			var lines := _exchange(MATES[one], MATES[two])
			var back := _exchange(MATES[two], MATES[one])
			assert_eq(lines.size() + back.size(), 2, "%s and %s: one opens and the other answers" % [MATES[one], MATES[two]])
			if lines.is_empty():
				lines = back
			if lines.size() < 2:
				continue
			assert_ne(lines[0].speaker_id, lines[1].speaker_id, String(lines[0].id))
			for line: DialogueLineData in lines:
				assert_true(line.speaker_id in [MATES[one], MATES[two]], String(line.id))
				for text: String in [line.text_es, line.text_en]:
					assert_ne(text, "", String(line.id))
					assert_lte(CallWindows.rows(text).size(), CallWindows.MAX_ROWS, "%s: %s" % [line.id, text])


func test_two_companions_talk_beside_a_lone_player_once_a_run() -> void:
	_open()
	var news := _keeper().news
	news._physics_process(NewsKeeper.FIRST_S)
	assert_eq(said, ["el_chino: Papo, ¿tú me puedes arreglar el teléfono?"] as Array[String], "the opener first")
	news._physics_process(NewsKeeper.ANSWER_MIN_S * 0.5)
	assert_eq(said.size(), 1, "time to read it")
	news._physics_process(5.0)
	assert_eq(said.size(), 2)
	assert_eq(said[-1], "papo: Depende, mijo. ¿Es de carburador o de inyección?", "over the head of the one who answers")
	news._physics_process(NewsKeeper.GAP_S)
	news._physics_process(NewsKeeper.GAP_S)
	assert_eq(said.size(), 2, "once a run")
	assert_true(RecuerdosKeeper.of(shell.session)._heard.has("el_chino_con_papo_2"), "the profile keeps both lines")


func test_what_just_happened_comes_first_and_the_hurricane_keeps_them_quiet() -> void:
	_open()
	var news := _keeper().news
	shell.session.climate.weather_id = NewsKeeper.QUIET_WEATHER
	assert_false(news.talk_together(), "not while it blows")
	shell.session.climate.weather_id = &"calm"
	shell.session.run_record.set_flag(ACTA)
	news._physics_process(NewsKeeper.FIRST_S)
	assert_eq(_keeper().companions.last_call, &"papo_noticias_acta", "the capture, not small talk")


func test_they_need_each_other_and_somebody_to_hear() -> void:
	var body := _open()
	var companions := _keeper().companions
	var news := _keeper().news
	var chino := companions.body_of(CHINO)
	var there: Vector2 = chino.global_position
	chino.global_position += Vector2((NewsKeeper.TOGETHER_TILES + 4.0) * PlayerBody.TILE_SIZE, 0.0)
	assert_false(news.talk_together(), "too far from each other")
	chino.global_position = there
	body.global_position += Vector2(0.0, (NewsKeeper.EARSHOT_TILES + 4.0) * PlayerBody.TILE_SIZE)
	assert_false(news.talk_together(), "nobody near to hear it")
	assert_eq(said.size(), 0)


func test_an_exchange_from_an_earlier_run_is_not_told_again() -> void:
	var body := _open()
	body.heard_before = YaDicho.places(PackedInt32Array([YaDicho.key_of(&"el_chino_con_papo_1")]))
	assert_false(_keeper().news.talk_together(), "this player knows it")
	body.heard_before = {}
	assert_true(_keeper().news.talk_together(), "new to them")


func test_nobody_jokes_where_the_party_lost_somebody() -> void:
	_open()
	var news := _keeper().news
	var companions := _keeper().companions
	companions._join(&"dayana", companions.body_of(PAPO).global_position)
	companions._lost_at_sea(companions.members[&"dayana"])
	companions.members[&"dayana"].fate = EndingRoleData.NpcEndState.DIED
	# lo-que-acaba-de-pasar: whoever has just joined is left to their hello.
	news._physics_process(NewsKeeper.TALKED_S)
	assert_true(news.mourning)
	assert_false(news.talk_together(), "not on this island")
	news.island_ready()
	assert_true(news.talk_together(), "on the next one they go on")


func test_no_answer_from_somebody_who_is_gone() -> void:
	_open()
	var companions := _keeper().companions
	var news := _keeper().news
	assert_true(news.talk_together())
	companions._lost_at_sea(companions.members[PAPO])
	news._physics_process(5.0)
	assert_eq(said.size(), 1)
