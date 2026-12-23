extends GutTest
## el-ingles with exactly 1 player, offline, through the real shell: an install set to English shows
## its title in English and plays its run's HUD in English, and the run menu switches it back.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_el_ingles_solo.cfg")
var shell: GameShell


func before_each() -> void:
	var stored := GameSettings.new(settings_path)
	stored.language = "en"
	stored.name_asked = true
	stored.save()
	NetManager.start_solo()
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)


func after_each() -> void:
	# fruta-roja (2026-12-13): the run menu froze the solo run (CoopSession.set_paused) and the test
	# ends with it open; freeing the shell does not thaw the tree, and the next script's waits (a
	# co-op test's join) then never ended.
	get_tree().paused = false
	Habla.set_locale("es")
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_a_solo_run_in_english_and_back_to_spanish_from_the_run_menu() -> void:
	assert_eq(Habla.locale, "en", "the stored language is applied at launch")
	var title := shell.screen as TitleScreen
	var solo_button: Button = null
	for button: Button in title.buttons():
		if button.text == "Jugar a solas":
			solo_button = button
	assert_not_null(solo_button)
	assert_eq(solo_button.atr(solo_button.text), "Play solo", "the title draws in English")
	title.solo_requested.emit()
	await wait_physics_frames(2)
	assert_eq(shell.session.locale, "en", "the run's HUD language")
	var hud_text := HudText.load_default()
	var phase: String = RunHud.phase_name(shell.session.climate, CoopSession.locale_of(shell.session))
	assert_eq(phase, RunHud.phase_name(shell.session.climate, "en"))
	assert_ne(phase, RunHud.phase_name(shell.session.climate, "es"), "an English phase word")
	assert_not_null(hud_text)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_settings()
	var screen := menu.view as SettingsScreen
	screen.language_picker.select(0)
	screen.language_picker.item_selected.emit(0)
	assert_eq(Habla.locale, "es")
	assert_eq(shell.session.locale, "es", "the HUD follows at once")
	assert_eq(GameSettings.load_from(settings_path).language, "es", "and it is saved")
