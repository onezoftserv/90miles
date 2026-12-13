extends GutTest
## las-malas-palabras with exactly 1 player, offline, through the real shell: the stored setting
## softens the run's lines from the first frame, and the run menu's Ajustes switches it mid-run.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_las_malas_palabras_solo.cfg")
var shell: GameShell
var soft_was: bool = false


func before_each() -> void:
	soft_was = Habla.soft
	Habla.soft = false
	var stored := GameSettings.new(settings_path)
	stored.soft_speech = true
	stored.name_asked = true
	stored.save()
	NetManager.start_solo()
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)


func after_each() -> void:
	# The run menu paused the solo game; a test after this one in the same process must not start
	# paused (a net test then waits forever on frames that never come).
	get_tree().paused = false
	Habla.soft = soft_was
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_a_solo_run_speaks_clean_and_the_run_menu_turns_the_swearing_back_on() -> void:
	assert_true(Habla.soft, "the stored setting is applied at launch")
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(2)
	assert_not_null(shell.session, "the solo run started")
	var lines := DeathLines.from_catalog(GameState.content)
	var shark: DialogueLineData = null
	for nth: int in lines.count(&"reef_shark"):
		var line := lines.line_for(&"reef_shark", nth, 0)
		if not line.text_es_soft.is_empty():
			shark = line
	assert_not_null(shark, "a shark line with a clean variant")
	var locale: String = CoopSession.locale_of(shell.session)
	assert_eq(DeathLines.text(shark, locale), shark.text_es_soft)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_settings()
	var screen := menu.view as SettingsScreen
	assert_not_null(screen, "Ajustes opened inside the run")
	screen.soft_speech_box.button_pressed = false
	assert_false(Habla.soft, "the run menu switched it")
	assert_eq(DeathLines.text(shark, locale), shark.text_es)
	assert_false(GameSettings.load_from(settings_path).soft_speech, "and saved it")
