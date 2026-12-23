extends GutTest
## lo-ganado: the endings read are kept in the profile and listed with how the others are reached; the run
## summary says what the run won before the libreta, what is closest, and opens the Recuerdos page. With
## exactly 1 player, offline; every profile is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")

var settings_path: String = UserTmp.path("test_lo_ganado_settings.cfg")
var perfil_path: String = UserTmp.path("test_lo_ganado_perfil.cfg")


func before_each() -> void:
	_forget()
	GameState.experiencia_level = 0
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _landed(ending: int) -> RunSummary:
	var made := RunSummary.new()
	made.ending = true
	made.ending_id = ending
	return made


func test_every_ending_has_a_name_and_a_hint_in_both_languages() -> void:
	assert_eq(Finales.ids().size(), EndingScene.IDS.size())
	var spanish: PackedStringArray = []
	for id: StringName in Finales.ids():
		assert_ne(Finales.title(id), "", "%s has a name" % id)
		assert_ne(Finales.hint(id), "", "%s says how it is reached" % id)
		spanish.append(Finales.hint(id))
	var before: String = Habla.locale
	Habla.set_locale("en")
	for i: int in Finales.ids().size():
		assert_ne(Finales.hint(Finales.ids()[i]), spanish[i], "%s has an English hint" % Finales.ids()[i])
	Habla.set_locale(before)


func test_an_ending_read_is_kept_once_and_names_the_run() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keep_run(true, 6)
	perfil.log_run(6, 4, true, "")
	var made := _landed(DataEnums.Ending.SOLO)
	Finales.close_run(perfil, made)
	assert_eq(made.ending_name, "Solo")
	assert_true(made.ending_new)
	assert_eq([made.endings_seen, made.endings_total], [1, 6])
	var again := _landed(DataEnums.Ending.SOLO)
	Finales.close_run(perfil, again)
	assert_false(again.ending_new, "the second time is not new")
	var read := Perfil.load_from(perfil_path)
	assert_eq(read.endings, PackedStringArray(["ending_solo"]))
	assert_string_contains(RecuerdosScreen.log_text(read), "1 · Solo, día 4")


func test_a_lost_run_and_a_dead_player_read_no_ending() -> void:
	var perfil := Perfil.load_from(perfil_path)
	Finales.close_run(perfil, RunSummary.new())
	var dead := RunSummary.new()
	dead.ending_id = DataEnums.Ending.TODOS
	Finales.close_run(perfil, dead)
	assert_true(perfil.endings.is_empty(), "the party landed without this player: no scene, nothing kept")
	assert_eq(dead.ending_name, "")


func test_the_page_turns_to_the_endings_and_never_names_one_unread() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keep_ending("ending_solo")
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	assert_false(page.showing_endings)
	page.turn_button.pressed.emit()
	assert_true(page.showing_endings)
	for i: int in page.ending_ids.size():
		var read: bool = page.ending_ids[i] == &"ending_solo"
		assert_eq(page.ending_buttons()[i].text, "Solo" if read else RecuerdosScreen.UNREAD_NAME)
	page.describe_ending(&"ending_devuelto")
	assert_eq(page.effect.text, Finales.hint(&"ending_devuelto"))
	assert_eq(page.note.text, "Has leído 1 de 6. Los que faltan dicen cómo se llega.")
	page.turn_button.pressed.emit()
	assert_false(page.showing_endings)
	assert_eq(get_viewport().gui_get_focus_owner(), page.buttons()[0], "back on the keepsakes")


func test_the_closest_keepsake_is_the_one_begun() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keepsakes = PackedStringArray(["foto_familia"])
	perfil.counts = {"route_raft": 2} as Dictionary[String, int]
	assert_string_contains(Recuerdos.closest_text(perfil), "Nudo del pescador")
	assert_string_contains(Recuerdos.closest_text(perfil), "(2 de 3)")


func test_with_none_begun_each_run_names_another_and_in_the_end_nothing() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keepsakes = PackedStringArray(["foto_familia", "llave_almendron"])
	# una-meta-a-tu-alcance: a player who has landed may be told to try anything.
	perfil.landings = 1
	var said: Dictionary[String, bool] = {}
	for i: int in 4:
		perfil.runs = i
		Recuerdos.turn_goal(perfil)
		said[Recuerdos.closest_text(perfil)] = true
	assert_eq(said.size(), 4, "four runs, four things to try")
	perfil.keepsakes.clear()
	for keepsake: KeepsakeData in Recuerdos.all():
		perfil.keepsakes.append(String(keepsake.id))
	perfil.endings.append("ending_solo")
	assert_string_contains(Recuerdos.closest_text(perfil), "otro final", "then the endings left")
	for id: StringName in Finales.ids():
		perfil.endings.append(String(id))
	assert_eq(Recuerdos.closest_text(perfil), "")


func test_the_points_speak_only_while_they_buy_something() -> void:
	var made := RunSummary.new()
	made.experiencia_before = 0
	made.experiencia_after = 1
	made.points_earned = 3
	made.points_banked = 5
	assert_true(SummaryScreen.won_lines(made).has("Puntos: +3 (tienes 5). Gástalos en Recuerdos."))
	made.points_full = true
	made.points_earned = 0
	made.points_banked = 12
	assert_true(SummaryScreen.won_lines(made).has("Puntos: tienes 12 y no caben más. Gástalos en Recuerdos."))
	made.points_earned = 2
	assert_true(SummaryScreen.won_lines(made).has("Puntos: +2 (tienes 12 y no caben más). Gástalos en Recuerdos."), "what came in is said too")
	made.points_earned = 0
	made.points_useful = false
	assert_false("Puntos" in "\n".join(SummaryScreen.won_lines(made)), "every boost bought: nothing to say")
	var perfil := Perfil.load_from(perfil_path)
	assert_true(Puntos.left_to_buy(perfil))
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	assert_false(Puntos.left_to_buy(perfil))


func test_what_was_won_stands_above_the_libreta() -> void:
	var made := RunSummary.new()
	made.entries = [{"name": "Balsero", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "", "line_id": &"", "peer": 1}] as Array[Dictionary]
	made.libreta = [{"header": "Día 1 · Milla 6", "text": "Una línea."}] as Array[Dictionary]
	made.experiencia_before = 0
	made.experiencia_after = 1
	made.closest = "Pa' la próxima: algo."
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(made, "Otra vez", 1)
	var won: Node = screen._rows.get_node(NodePath(SummaryScreen.EXPERIENCIA_BOX))
	var book: Node = screen._rows.get_node(NodePath(SummaryScreen.LIBRETA_BOX))
	assert_lt(won.get_index(), book.get_index())
	assert_eq(screen.goal.text, "Pa' la próxima: algo.")
	assert_gt(screen.goal_plate.get_index(), screen.scroll.get_index(), "under the list, whatever it holds")
	assert_false(screen.recuerdos_button.visible, "no profile, no page")


## Through the shell: a lone player loses a run, spends the points from the summary and starts again
## with what they bought.
func test_solo_the_points_are_spent_before_otra_vez() -> void:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	await wait_process_frames(1)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	shell.travel.islands_reached = 3
	shell.session.body(1).meters._die(&"thirst")
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 5.0)
	var now: Array[float] = [100.0]
	var summary := shell.screen as SummaryScreen
	summary.clock = func() -> float: return now[0]
	summary.shown_at_s = 0.0
	assert_true(summary.recuerdos_button.visible)
	summary.recuerdos_button.pressed.emit()
	assert_not_null(summary.recuerdos, "the page opens over the summary")
	assert_false(summary.panel.visible)
	assert_true(summary.recuerdos.buy_boost(&"soga"), "3 islands pay a rope")
	summary.recuerdos.back_requested.emit()
	assert_null(summary.recuerdos)
	assert_true(summary.panel.visible)
	assert_eq(get_viewport().gui_get_focus_owner(), summary.recuerdos_button)
	summary.restart_button.pressed.emit()
	await wait_process_frames(4)
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_eq(shell.session.body(1).inventory.count_id(&"rope"), 1, "the new run sets out with it")
