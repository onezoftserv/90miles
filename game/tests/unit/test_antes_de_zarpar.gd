extends GutTest
## antes-de-zarpar: a lone player's "Otra vez" passes no lobby, so the run summary says what the next run
## sets out with and opens the oficio and look windows itself; the oficio window marks the oficios that have
## landed. With exactly 1 player, offline.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const OFICIO_SCENE: PackedScene = preload("res://scenes/shell/oficio_screen.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)

var settings_path: String = UserTmp.path("test_antes_de_zarpar.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	_forget()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Habla.set_locale("es")
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _settings() -> GameSettings:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	return saved


func _perfil(prepare: Callable) -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	prepare.call(perfil)
	perfil.save()
	return perfil


# The summary of a lone player's lost run, past its gate.
func _ended(made: RunSummary = RunSummary.new()) -> SummaryScreen:
	made.experiencia_before = 0
	made.experiencia_after = 1
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	var now: Array[float] = [0.0]
	screen.clock = func() -> float: return now[0]
	screen.show_summary(made, "Otra vez", 1)
	screen.perfil = Perfil.load_from(perfil_path)
	screen.settings = _settings()
	now[0] = 100.0
	return screen


func _focused() -> Control:
	return get_viewport().gui_get_focus_owner()


func test_solo_the_summary_says_what_the_next_run_sets_out_with() -> void:
	_perfil(func(perfil: Perfil) -> void:
		perfil.keepsakes = PackedStringArray(["foto_familia", "nudo_pescador"])
		perfil.chosen_keepsakes = perfil.keepsakes)
	var screen := _ended()
	assert_eq(screen.experiencia_lines()[0], "Sales de Pescador. En tu bulto: Foto de la familia, Nudo del pescador.")
	screen.open_recuerdos()
	screen.recuerdos.perfil.toggle_chosen(&"nudo_pescador")
	screen.recuerdos.back_requested.emit()
	assert_eq(screen.experiencia_lines()[0], "Sales de Pescador. En tu bulto: Foto de la familia.", "as it is now")


func test_solo_an_oficio_picked_on_the_summary_is_the_next_runs() -> void:
	var screen := _ended()
	screen.open_oficio()
	assert_false(screen.panel.visible)
	var asked := screen.window as OficioScreen
	asked.pick(&"mecanico")
	assert_null(screen.window)
	assert_true(screen.panel.visible)
	assert_string_contains(screen.experiencia_lines()[0], "Sales de Mecánico.")
	assert_eq(_focused(), screen.restart_button, "ready to go")
	assert_eq(GameSettings.load_from(settings_path).background_id, &"mecanico")
	screen.open_oficio()
	(screen.window as OficioScreen).close()
	assert_eq(_focused(), screen.oficio_button, "nothing picked: back where it was")


func test_solo_the_window_opens_on_the_oficio_just_won() -> void:
	_perfil(func(perfil: Perfil) -> void: perfil.won = true)
	var made := RunSummary.new()
	made.prizes.append(RunPrize.oficio(GameState.content.get_entry(&"backgrounds", &"el_recomendado") as BackgroundData))
	var screen := _ended(made)
	screen.open_oficio()
	var asked := screen.window as OficioScreen
	assert_eq(_focused(), asked.buttons()[asked.ids.find(&"el_recomendado")])


func test_solo_the_look_window_opens_over_the_summary() -> void:
	var screen := _ended()
	screen.open_pinta()
	assert_true(screen.window is PintaScreen)
	assert_null(screen.recuerdos)
	screen.open_recuerdos()
	assert_null(screen.recuerdos, "one window at a time")
	(screen.window as PintaScreen).close()
	assert_eq(_focused(), screen.pinta_button)


## A party picks both in its lobby, so its summary has neither button.
func test_only_a_lone_player_has_the_two_buttons() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(RunSummary.new(), "Otra vez", 1)
	screen.perfil = Perfil.load_from(perfil_path)
	assert_true(screen.recuerdos_button.visible)
	assert_false(screen.oficio_button.visible)
	assert_false(screen.pinta_button.visible)


func test_the_row_of_buttons_fits_in_both_languages() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var screen := _ended()
		await wait_process_frames(2)
		assert_true(VIEW.encloses(screen.panel.get_global_rect()), "%s: %s" % [locale, screen.panel.get_global_rect()])
		assert_almost_eq(screen.panel.size.x, 576.0, 1.0, "%s: the row does not widen the page" % locale)


func test_the_oficio_window_marks_the_ones_that_landed() -> void:
	_perfil(func(perfil: Perfil) -> void:
		perfil.runs = 5
		perfil.landings = 3
		perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador", 2)
		perfil.add_count(Perfil.LANDED_AS_COUNT % "medico", 1))
	var asked := OFICIO_SCENE.instantiate() as OficioScreen
	add_child_autofree(asked)
	asked.ask(_settings())
	assert_not_null(asked.buttons()[asked.ids.find(&"pescador")].get_node_or_null(NodePath(OficioScreen.LANDED_FLAG)))
	assert_null(asked.buttons()[asked.ids.find(&"musico")].get_node_or_null(NodePath(OficioScreen.LANDED_FLAG)))
	assert_eq(asked.landings_line(&"pescador"), "Este ya vio la Yuma 2 veces.")
	assert_eq(asked.landings_line(&"medico"), "Este ya vio la Yuma una vez.")
	assert_eq(asked.landings_line(&"musico"), "Este todavía no ha visto la Yuma.")
	asked.perfil.landings = 0
	assert_eq(asked.landings_line(&"musico"), "", "not before any run has landed")


func test_the_flag_of_a_landed_oficio_covers_no_word_of_it() -> void:
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		var asked := OFICIO_SCENE.instantiate() as OficioScreen
		add_child_autofree(asked)
		for id: StringName in OficioScreen.background_ids(GameState.content):
			_perfil(func(perfil: Perfil) -> void:
				perfil.won = true
				perfil.landings = 1
				perfil.add_count(Perfil.LANDED_AS_COUNT % String(id), 1))
			var chosen := _settings()
			chosen.background_id = id
			asked.ask(chosen)
			await wait_process_frames(2)
			var button: Button = asked.buttons()[asked.ids.find(id)]
			var flag := button.get_node(NodePath(OficioScreen.LANDED_FLAG)) as Control
			var words: float = button.get_theme_font(&"font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size(&"font_size")).x
			var from: float = button.get_theme_stylebox(&"normal").get_margin(SIDE_LEFT) + button.icon.get_width() + button.get_theme_constant(&"h_separation")
			assert_lte(from + words, flag.position.x, "%s, %s" % [id, language])
	Habla.set_locale("es")


## Through the shell: the first landing as each oficio is a prize, the second is not.
func test_solo_the_first_landing_as_an_oficio_is_a_prize() -> void:
	_settings()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	var said: Array[Array] = []
	for i: int in 2:
		(shell.screen as TitleScreen).solo_requested.emit()
		var keeper := LibretaKeeper.of(shell.session)
		keeper.book().write_landing(3)
		var made := RunSummary.new()
		keeper.close_run(made)
		said.append(made.prize_names(RunPrize.Kind.LANDED_AS))
		if i == 0:
			assert_eq(made.prizes[0].kind, RunPrize.Kind.LANDED_AS)
			assert_eq(made.prizes[0].use, "Te quedan 6 oficios por pasar al otro lado.")
		shell.back_to_title()
	assert_eq(said, [["Pescador"], []] as Array[Array])
