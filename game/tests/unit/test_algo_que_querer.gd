extends GutTest
## algo-que-querer: what the game names to try next is something worth wanting: nothing skipped, nothing that asks
## for a loss while there is anything else, somebody met comes first, a way off that may not be there says so, and
## another oficio. With exactly 1 player, offline.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"

var perfil_path: String = UserTmp.path("test_algo_que_querer.cfg")
var settings_path: String = UserTmp.path("test_algo_que_querer_settings.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	for path: String in [perfil_path, settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A player who has been everywhere and landed once.
func _landed() -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 9
	perfil.landings = 1
	perfil.best_island = 6
	perfil.keepsakes = PackedStringArray(["foto_familia", "llave_almendron"])
	perfil.endings = PackedStringArray(["ending_solo"])
	return perfil


func _next_run(perfil: Perfil) -> String:
	perfil.runs += 1
	perfil.run_key = perfil.runs
	Recuerdos.turn_goal(perfil)
	return Recuerdos.closest_text(perfil)


func _ending(id: StringName) -> String:
	return Habla.t(Recuerdos.UNREAD_ENDING) % Finales.hint(id)


func _names(said: Array[String], words: String) -> int:
	return said.filter(func(line: String) -> bool: return words in line).size()


# --- turns ---------------------------------------------------------------------------------------------

## A player who wins things on the way is still told of all the rest, once each, before any comes back.
func test_solo_nothing_is_skipped_when_something_is_won_on_the_way() -> void:
	var perfil := _landed()
	var won: Array[StringName] = [&"nudo_pescador", &"ending_todos", &"cuchillo_abuelo"]
	var said: Array[String] = []
	for i: int in 4:
		said.append(_next_run(perfil))
		if i < won.size():
			if String(won[i]).begins_with("ending_"):
				perfil.endings.append(won[i])
			else:
				perfil.keepsakes.append(won[i])
	for i: int in 4:
		said.append(_next_run(perfil))
	var left: Array[String] = [_ending(&"ending_el_nino"), _ending(&"ending_se_quedaron")]
	for id: StringName in [&"casete_son", &"pelota_firmada", &"pedazo_mapa"]:
		left.append(Recuerdos.data(id).name_es)
	for words: String in left:
		assert_gt(_names(said, words), 0, "%s\n%s" % [words, "\n".join(said)])
		assert_lte(_names(said, words), 2, words)
	for i: int in range(1, said.size()):
		assert_ne(said[i], said[i - 1], "another each run")


func test_solo_what_is_in_turn_waits_while_something_begun_is_named() -> void:
	var perfil := _landed()
	var before: String = _next_run(perfil)
	perfil.add_count("route_raft")
	for i: int in 3:
		assert_string_contains(_next_run(perfil), "Nudo del pescador", "one crossing of three: begun")
	perfil.keepsakes.append("nudo_pescador")
	assert_eq(Recuerdos.closest_text(perfil), before, "and it comes back where it was")
	assert_ne(_next_run(perfil), before)


func test_solo_whose_turn_it_is_is_saved_with_the_profile() -> void:
	var perfil := _landed()
	var said: String = _next_run(perfil)
	assert_ne(perfil.goal, "")
	perfil.save()
	assert_eq(Recuerdos.closest_text(Perfil.load_from(perfil_path)), said)


## The turn moves once the run has won all it won: it never stops on the ending that same landing reads, which would
## name the one after it twice running.
func test_solo_the_turn_passes_over_what_the_same_run_won() -> void:
	var perfil := _landed()
	perfil.path = Perfil.path_beside(settings_path)
	perfil.endings = PackedStringArray(["ending_todos"])
	perfil.goal = "ending_todos"
	perfil.save()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ShortJourney.use()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.travel.landed = true
	shell.travel.end_off_the_chain()
	for frame: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			break
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	var after := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_true(after.endings.has("ending_solo"), "this landing read it")
	assert_eq(after.goal, "ending_el_nino", "and the turn is on the next one left")
	assert_eq((shell.screen as SummaryScreen).summary.closest, _ending(&"ending_el_nino"))
	assert_ne(_next_run(after), _ending(&"ending_el_nino"), "the next run names another")
	shell.free()
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()


# A profile from another version may name something this one does not know.
func test_solo_a_goal_nobody_knows_starts_over() -> void:
	var perfil := _landed()
	perfil.goal = "ending_que_no_existe"
	assert_ne(Recuerdos.closest_text(perfil), "")
	assert_ne(_next_run(perfil), "")
	assert_true(Finales.ids().has(StringName(perfil.goal)), perfil.goal)


# --- worth wanting -------------------------------------------------------------------------------------

func test_solo_nobody_who_has_landed_is_sent_to_be_caught_or_to_fall() -> void:
	var perfil := _landed()
	var said: Array[String] = []
	for i: int in 30:
		said.append(_next_run(perfil))
	var never: Array[String] = [_ending(&"ending_devuelto"), _ending(&"ending_los_que_llegamos")]
	for keepsake: KeepsakeData in Recuerdos.all():
		if keepsake.comes_unasked:
			never.append(keepsake.name_es)
	assert_eq(never.size(), 4)
	for words: String in never:
		assert_eq(_names(said, words), 0, words)
	# With everything else won, they are what is left.
	for keepsake: KeepsakeData in Recuerdos.all():
		if not keepsake.comes_unasked and not perfil.has_keepsake(keepsake.id):
			perfil.keepsakes.append(String(keepsake.id))
	for id: StringName in Finales.ids():
		if not Finales.LAST_RESORT.has(id) and not perfil.endings.has(String(id)):
			perfil.endings.append(String(id))
	said.clear()
	for i: int in 8:
		said.append(_next_run(perfil))
	for words: String in never:
		assert_gt(_names(said, words), 0, words)


## Before a landing the medal is still something to look forward to after a fall.
func test_the_lone_landing_is_a_run_of_ones_own_and_never_friends_lost() -> void:
	var scene := GameState.content.get_entry(EndingScene.CONTENT_TYPE, &"ending_solo") as DialogueData
	var hint: DialogueLineData = EndingScene.own_lines(scene, Finales.HINT_STATE)[0]
	assert_string_contains(hint.text_es, "por tu cuenta", "three friends who landed together read it too")
	assert_string_contains(hint.text_en, "on your own")


func test_solo_a_beginner_hears_of_the_medal() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keepsakes = PackedStringArray(["foto_familia"])
	perfil.best_island = 2
	var said: Array[String] = []
	for i: int in 6:
		said.append(_next_run(perfil))
	assert_gt(_names(said, Recuerdos.data(&"medalla_caridad").name_es), 0)


func test_solo_somebody_met_comes_first_while_it_is_fresh() -> void:
	for met: Array in [["yusnavy", Recuerdos.data(&"pelota_firmada").name_es], ["yunior", Finales.hint(&"ending_el_nino")]]:
		var perfil := _landed()
		var key: String = Conocidos.COUNT_KEY % met[0]
		assert_string_contains("\n".join(Recuerdos.goal_lines(perfil, {key: 1})), met[1], "on the run that meets them")
		perfil.add_count(key)
		perfil.counts[Recuerdos.MET_IN % met[0]] = perfil.runs + 1
		for i: int in Recuerdos.MET_RUNS:
			assert_string_contains(_next_run(perfil), met[1], "%d runs after" % i)
		# Whether they are met again or never more.
		if met[0] == "yunior":
			perfil.add_count(key)
		var said: Array[String] = []
		for i: int in 4:
			said.append(_next_run(perfil))
		assert_lt(_names(said, met[1]), 2, "then it takes its turn like the rest\n%s" % "\n".join(said))


# --- ways off ------------------------------------------------------------------------------------------

func test_a_way_off_that_may_not_be_there_says_so() -> void:
	var sure: int = 0
	var unsure: int = 0
	for way: Sight in LoVisto.ways():
		for isle: Sight in way.always_from:
			assert_true(way.from.has(isle), way.name)
		sure += way.always_from.size()
		unsure += way.from.size() - way.always_from.size()
	assert_gt(sure, 0)
	assert_gt(unsure, 0)
	var perfil := _landed()
	perfil.keepsakes = PackedStringArray(Recuerdos.all().map(func(keepsake: KeepsakeData) -> String: return String(keepsake.id)))
	perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
	# A cay whose only ways off left to try are the ones that come and go.
	for isle: Sight in LoVisto.isles():
		perfil.add_count(isle.keys[0])
	for way: Sight in LoVisto.ways():
		if not way.always_from.is_empty():
			perfil.add_count(way.keys[0])
	for i: int in 5:
		var said: String = _next_run(perfil)
		assert_string_contains(said, "hay veces que aparece otra manera de salir")
		assert_eq(Recuerdos.goal_lines(perfil)[-1].trim_prefix("En ").left(12), said.trim_prefix("Pa' la próxima: en ").left(12), "the libreta names the same cay")
	Habla.set_locale("en")
	assert_string_contains(Recuerdos.closest_text(perfil), "sometimes another way off")


# --- another oficio ------------------------------------------------------------------------------------

func _page(perfil: Perfil, background: String) -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.perfil = perfil
	if not background.is_empty():
		screen.settings = GameSettings.new(settings_path)
		screen.settings.background_id = background
	var made := RunSummary.new()
	made.experiencia_before = 0
	made.experiencia_after = 0
	made.entries = [{"name": "Yuni", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "Una sed más larga que el Período Especial.", "line_id": &"", "peer": 1}] as Array[Dictionary]
	screen.show_summary(made, "Otra vez", 1)
	return screen


func _oficios() -> Array[BackgroundData]:
	var found: Array[BackgroundData] = []
	for id: StringName in OficioScreen.background_ids(GameState.content):
		found.append(GameState.content.get_entry(&"backgrounds", id) as BackgroundData)
	return found


func test_every_oficio_has_its_line_in_both_languages() -> void:
	for oficio: BackgroundData in _oficios():
		for her: bool in [false, true]:
			assert_string_contains(Habla.said(oficio.dare_es, her), Habla.said(oficio.name_es, her), oficio.id)
		assert_string_contains(oficio.dare_en, "la Yuma", oficio.id)
		assert_ne(oficio.dare_en, oficio.dare_es, oficio.id)


func test_solo_after_a_landing_the_page_names_an_oficio_that_has_never_landed() -> void:
	var perfil := _landed()
	perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador")
	var named: Dictionary[StringName, bool] = {}
	for i: int in _oficios().size() - 1:
		perfil.runs += 1
		var screen := _page(perfil, "pescador")
		var other: BackgroundData = screen.other_oficio()
		assert_ne(other.id, &"pescador")
		assert_eq(screen.experiencia_lines()[0], "Sales de Pescador.")
		assert_eq(screen.experiencia_lines()[1], Habla.said(other.dare_es))
		named[other.id] = true
		screen.free()
	assert_eq(named.size(), _oficios().size() - 1, "another each run")


func test_solo_the_oficio_window_opens_on_the_one_named() -> void:
	var perfil := _landed()
	perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador")
	var screen := _page(perfil, "pescador")
	screen.clock = func() -> float: return 1000000.0
	screen.open_oficio()
	assert_eq((screen.window as OficioScreen).open_on, screen.other_oficio().id)
	assert_eq(screen.settings.background_id, "pescador", "nothing is picked for the player")


func test_solo_the_one_set_out_with_may_be_the_one_to_try() -> void:
	var perfil := _landed()
	perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador")
	var screen := _page(perfil, "mecanico")
	assert_null(screen.other_oficio())
	assert_eq(screen.experiencia_lines()[0], "Sales de Mecánico. Ese todavía no ha visto la Yuma.")


func test_solo_nothing_of_it_before_a_landing_or_with_all_landed() -> void:
	var perfil := _landed()
	perfil.landings = 0
	var screen := _page(perfil, "pescador")
	assert_null(screen.other_oficio())
	assert_eq(screen.experiencia_lines(), ["Sales de Pescador."] as Array[String])
	perfil.landings = 7
	for oficio: BackgroundData in _oficios():
		perfil.add_count(Perfil.LANDED_AS_COUNT % String(oficio.id))
	screen = _page(perfil, "pescador")
	assert_null(screen.other_oficio())
	assert_eq(screen.experiencia_lines(), ["Sales de Pescador."] as Array[String])


## A party picks in the lobby: each player's own page names one that player has not landed with.
func test_a_partys_page_names_one_too() -> void:
	var perfil := _landed()
	perfil.add_count(Perfil.LANDED_AS_COUNT % "musico")
	perfil.log_run(6, 4, true, "", {"oficio": "musico"})
	var screen := _page(perfil, "")
	assert_not_null(screen.other_oficio())
	assert_ne(screen.other_oficio().id, &"musico")
	assert_eq(screen.experiencia_lines()[0], Habla.said(screen.other_oficio().dare_es))
