extends GutTest
## se-corrio-la-bola (npcs-dialogue "Word gets round"), with exactly 1 player, offline: whoever has something
## to say about what just happened says it once, a companion says it over its head without being asked, a
## stranger is introduced first, and nothing is said while the hurricane blows or right after a loss.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const CHINO: StringName = &"el_chino"
const MIRTA: StringName = &"mirta"
const ACTA: StringName = &"ya_hay_acta"
const RUN_SEED: int = 7
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
## What a companion has something to say about, and what everybody else has.
## en-la-cosa: who is missing, then what is going on now, then what already happened.
const MATE_TOPICS: Array[StringName] = [&"murio", &"companero_murio", &"volvio", &"rota", &"companero_quedo",
	&"huracan", &"cielo", &"turbonada", &"neblina", &"caloron", &"acta", &"asalto", &"ciclon",
	# lo-que-hicimos: what the party did.
	&"tigre", &"cocodrilo", &"chalupa", &"chapuzon", &"robo", &"boda", &"favor", &"concurso", &"avioneta", &"fardo", &"nevera", &"sala",
	&"cola", &"domino", &"multa", &"final", &"manglar", &"faro", &"piedra", &"naufragio"]
## Who says little: Rosita's talk is all about her hurricane, and la señora is met before any trouble.
const FEW: Dictionary[StringName, int] = {&"rosita": 2, &"senora_del_cayo": 3}
const OTHER_TOPICS: int = 5

var settings_path: String = UserTmp.path("test_se_corrio_la_bola_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _open() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	return body


func _keeper() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


func _flag(id: StringName) -> void:
	shell.session.run_record.set_flag(id)


func _news(id: StringName) -> DialogueStateData:
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", StringName("%s_talk" % id)) as DialogueData).states:
		if state.state == NpcTalk.NEWS:
			return state
	return null


# El Chino in the party beside the lone player, on the sandbar.
func _with_chino(body: PlayerBody) -> CompanionBody:
	_keeper().talk_of(CHINO)
	_keeper().companions._join(CHINO, body.global_position + Vector2(16.0, 0.0))
	return _keeper().companions.body_of(CHINO)


# --- the words --------------------------------------------------------------------------------------

func test_everybody_has_something_to_say_in_both_languages() -> void:
	var people: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if not Conocidos.remembers(id) or id == &"rodriguez":
			continue
		people += 1
		var state := _news(id)
		assert_not_null(state, "%s has news to tell" % id)
		if state == null:
			continue
		var topics: Array[StringName] = []
		for line: DialogueLineData in state.lines:
			# no-me-repito: the ways to tell one topic stand together.
			if topics.is_empty() or topics.back() != line.slot:
				topics.append(line.slot)
			assert_false(line.conditions.is_empty(), "%s says when it holds" % line.id)
			for text: String in [line.text_es, line.text_en]:
				assert_ne(text, "", String(line.id))
				assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "%s fits the panel" % line.id)
				if MATES.has(id):
					assert_lte(CallWindows.rows(text).size(), CallWindows.MAX_ROWS, "%s fits over the head: %s" % [line.id, text])
		if MATES.has(id):
			assert_eq(topics, MATE_TOPICS, String(id))
		else:
			assert_eq(topics.size(), FEW.get(id, OTHER_TOPICS), String(id))
	assert_eq(people, 25)


# --- a talk ----------------------------------------------------------------------------------------

func test_a_talk_brings_up_the_capture_once_and_a_stranger_is_introduced_first() -> void:
	var body := _open()
	var key: int = body.get_instance_id()
	var talk := _keeper().talk_of(MIRTA)
	var chat: Array[StringName] = [&"mirta_chat_1"]
	var hello: Array[StringName] = [&"mirta_greet_1", &"mirta_greet_2", &"mirta_greet_3"]
	assert_eq(talk.with_news(chat, key, body), chat, "nothing happened yet")
	_flag(ACTA)
	assert_eq(talk.with_news(hello, key, body), hello, "a stranger says who she is and no more")
	assert_eq(talk.with_news(chat, key, body), [&"mirta_noticias_acta"] as Array[StringName], "in the place of her chat")
	assert_eq(talk.with_news(chat, key, body), chat, "once")
	var other := NpcTalk.create(talk.npc, GameState.content, RUN_SEED)
	body.known_by = {MIRTA: 2}
	var back: Array[StringName] = [&"mirta_greet_otra_vez_1", &"mirta_greet_otra_vez_2"]
	assert_eq(other.with_news(back, key, body), back + ([&"mirta_noticias_acta"] as Array[StringName]), "after the greeting of somebody she knows")


func test_the_news_is_not_put_where_it_hides_something() -> void:
	var body := _open()
	var key: int = body.get_instance_id()
	_flag(ACTA)
	var yoyo := _keeper().talk_of(&"yoyo")
	var waits: Array[StringName] = yoyo.state_lines(&"waiting", key, body)
	var told: Array[StringName] = yoyo.with_news(waits, key, body)
	assert_eq(told, ([&"yoyo_noticias_acta"] as Array[StringName]) + waits, "what he waits for is still said")
	var ramon := _keeper().talk_of(&"ramon")
	var done: Array[StringName] = ramon.state_lines(&"ramon_la_nasa_done", key, body)
	assert_gt(done.size(), 0)
	assert_eq(ramon.with_news(done, key, body), done, "a favour paid is about the favour")


func test_what_is_true_now_is_said_now() -> void:
	var body := _open()
	var talk := _keeper().talk_of(MIRTA)
	assert_null(talk.fresh_news(1, body), "a clear sky and no trouble")
	body.climate.weather_id = &"neblina"
	var line := talk.fresh_news(1, body)
	assert_not_null(line)
	if line != null:
		assert_eq(line.id, &"mirta_noticias_neblina")
	body.climate.weather_id = &"calm"
	assert_null(talk.fresh_news(1, body), "and no more once it lifts")


# --- over the head ---------------------------------------------------------------------------------

func test_a_companion_speaks_up_by_itself_once_and_the_talk_does_not_repeat_it() -> void:
	var body := _open()
	var chino := _with_chino(body)
	assert_not_null(chino)
	var news := _keeper().news
	news.island_ready()
	assert_false(news.speak_up(), "nothing to say")
	_flag(ACTA)
	news._physics_process(NewsKeeper.FIRST_S * 0.5)
	assert_eq(_keeper().companions.last_call, &"", "they look round first")
	news._physics_process(NewsKeeper.FIRST_S)
	assert_eq(_keeper().companions.last_call, &"el_chino_noticias_acta", "over his head, unasked")
	assert_eq(news.spoken.get(CHINO, 0), 1)
	assert_true(RecuerdosKeeper.of(shell.session)._heard.has("el_chino_noticias_acta"), "the profile keeps that it was heard")
	assert_null(_keeper().talk_of(CHINO).fresh_news(body.get_instance_id(), body), "and he does not say it twice")
	_flag(&"huracan_paso")
	body.global_position += Vector2(NewsKeeper.EARSHOT_TILES * 2.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_false(news.speak_up(), "nobody near to hear it")


# la-tropa-entera: told to one in a talk, called out to the rest on the next island: in other words where there are any.
func test_what_one_was_told_is_called_out_to_the_others_in_another_way() -> void:
	var body := _open()
	_with_chino(body)
	var talk := _keeper().talk_of(CHINO)
	_flag(ACTA)
	var first := talk.fresh_news(1, body)
	assert_not_null(first)
	var ways: Array = talk.news_lines().filter(func(line: DialogueLineData) -> bool: return line.slot == first.slot)
	talk.mark_told(first, 1)
	var other := talk.fresh_news(2, body)
	assert_eq(other.slot, first.slot, "a friend has not heard it")
	assert_eq(other.id == first.id, ways.size() < 2, "of %d ways" % ways.size())
	var kept: Dictionary = RunSnapshot.fields_out(talk, RunSnapshot.TALK)
	assert_true((kept[&"_told"] as Dictionary).has("%s|%d" % [first.id, NpcTalk.NOBODY]), "a run left for later knows it")


func test_talking_to_a_companion_brings_it_up_too() -> void:
	var body := _open()
	var chino := _with_chino(body)
	_flag(ACTA)
	body.held_slot = -1
	body.global_position = chino.global_position + Vector2(8.0, 0.0)
	chino.interactable.use(body)
	assert_eq(_keeper().last_heard, [&"el_chino_noticias_acta"] as Array[StringName])
	chino.interactable.use(body)
	assert_true(String(_keeper().last_heard[0]).begins_with("el_chino_chat"), "then the small talk")


func test_nobody_chats_in_the_hurricane_nor_right_after_a_loss() -> void:
	var body := _open()
	_with_chino(body)
	var companions := _keeper().companions
	companions._join(&"papo", body.global_position + Vector2(-16.0, 0.0))
	var news := _keeper().news
	_flag(ACTA)
	shell.session.climate.weather_id = NewsKeeper.QUIET_WEATHER
	assert_false(news.speak_up(), "not while it blows")
	shell.session.climate.weather_id = &"calm"
	companions._lost_at_sea(companions.members[&"papo"])
	# lo-que-acaba-de-pasar: whoever joined a moment ago is still being read.
	news._physics_process(NewsKeeper.TALKED_S)
	assert_true(shell.session.run_record.has_flag(NewsKeeper.MATE_DIED_FLAG))
	assert_eq(companions.last_call, &"", "a while in peace first")
	news._physics_process(NewsKeeper.MOURN_S)
	assert_eq(companions.last_call, &"el_chino_noticias_companero_murio", "then a word for who is missing")


func test_who_drowned_on_the_way_gets_their_minute_on_the_beach() -> void:
	var body := _open()
	_with_chino(body)
	var companions := _keeper().companions
	companions._join(&"papo", body.global_position + Vector2(-16.0, 0.0))
	var news := _keeper().news
	_flag(ACTA)
	# At sea the host looks round too; what it sees there is still news to the beach.
	body.left_island = true
	companions._lost_at_sea(companions.members[&"papo"])
	news._physics_process(NewsKeeper.FIRST_S)
	body.left_island = false
	news.island_ready()
	assert_true(news.mourning, "nobody jokes on this island")
	news._physics_process(NewsKeeper.FIRST_S)
	assert_eq(companions.last_call, &"", "nor chats as soon as they land")
	news._physics_process(NewsKeeper.MOURN_S)
	assert_eq(companions.last_call, &"el_chino_noticias_companero_murio")
	news.island_ready()
	assert_false(news.mourning, "the next island is another day")
	news._physics_process(NewsKeeper.FIRST_S)
	assert_eq(companions.last_call, &"el_chino_noticias_acta")


func test_a_second_loss_is_as_quiet_as_the_first() -> void:
	var body := _open()
	_with_chino(body)
	var companions := _keeper().companions
	companions._join(&"papo", body.global_position + Vector2(-16.0, 0.0))
	companions._join(&"dayana", body.global_position + Vector2(0.0, 16.0))
	var news := _keeper().news
	companions._lost_at_sea(companions.members[&"papo"])
	news.island_ready()
	news.island_ready()
	assert_false(news.mourning)
	_flag(ACTA)
	companions._lost_at_sea(companions.members[&"dayana"])
	news._physics_process(NewsKeeper.FIRST_S)
	assert_true(news.mourning)
	assert_eq(companions.last_call, &"", "not a word in the first minute")
	news._physics_process(NewsKeeper.MOURN_S)
	assert_ne(companions.last_call, &"")


func test_the_run_knows_what_the_crossing_did() -> void:
	_open()
	var record := shell.session.run_record
	var broken := CrossingResult.new()
	broken.broken = true
	shell.travel.landed_results = [broken] as Array[CrossingResult]
	_keeper().news.island_ready()
	assert_true(record.has_flag(NewsKeeper.BROKE_FLAG))
	shell.travel.landed_results = [CrossingResult.new()] as Array[CrossingResult]
	_keeper().news.island_ready()
	assert_false(record.has_flag(NewsKeeper.BROKE_FLAG), "the next crossing went well")
