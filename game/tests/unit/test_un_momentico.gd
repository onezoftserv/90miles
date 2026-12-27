extends GutTest
## un-momentico with exactly 1 player, offline: on a phone a line covers the picture while a run loads and no
## finger does anything under it; a shell that is not the running game waits for nothing (test_a_oscuras_se_carga).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2 = Vector2(2400.0, 1080.0)
## Drawn by the title or by a run's first picture, with every picture (even_dots), or never on a phone (scale2x:
## the game's own picture is not enlarged there).
const DRAWN_ANYWAY: Array[String] = [
	"res://scenes/shell/scale2x.gdshader", "res://scenes/shell/sea.gdshader", "res://scenes/art/ground.gdshader",
	"res://scenes/art/growth.gdshader", "res://scenes/art/player_look.gdshader", "res://scenes/art/sea/world_sea.gdshader",
	"res://scenes/art/sea/shore.gdshader", "res://scenes/phone/even_dots.gdshader",
]

var settings_path: String = UserTmp.path("test_un_momentico.cfg")
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	NetManager.start_solo()


func after_each() -> void:
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	WeatherManager.stop()
	IslandSource.clear_cache()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frame() -> PhoneFrame:
	get_window().size = Vector2i(WIDE_PHONE)
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	return frame


func test_a_shell_of_a_test_waits_for_nothing() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.flow, GameShell.Flow.RUN, "in the same call, as ever")


func test_alone_a_line_covers_the_picture_until_the_run_is_there() -> void:
	var frame := _frame()
	var line: LoadWait = frame.shell.load_wait
	# The line and its raft.
	var own: int = line.shade.get_child_count()
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(frame.shell.flow, GameShell.Flow.TITLE, "first the line")
	assert_true(line.visible)
	assert_true(line.is_up())
	assert_eq(line.shade.get_child_count(), own + PhoneWait.SHADERS.size(), "the later shaders are drawn under it")
	frame._land(0, WIDE_PHONE * 0.5)
	assert_eq(frame._picture_finger, -1, "no finger presses what is under it")
	frame.go_back()
	assert_eq(frame.controls.button(&"back").finger, -1)
	await FingerChecks.loaded(frame)
	assert_eq(frame.shell.flow, GameShell.Flow.RUN)
	assert_false(line.is_up())
	frame._land(0, WIDE_PHONE * 0.5)
	assert_eq(frame._picture_finger, 0, "and it takes fingers at once")
	assert_true(line.visible, "though the line is still clearing")
	assert_ne(frame.view.gui_get_hovered_control(), line.shade as Control, "which is no longer in their way")
	frame._lift(0, WIDE_PHONE * 0.5)
	await wait_seconds(LoadWait.CLEAR_S + 0.1)
	assert_false(line.visible)
	assert_eq(line.shade.get_child_count(), own, "once is enough")


func test_alone_a_phone_turns_its_pages_too() -> void:
	var frame := _frame()
	var shell := frame.shell
	var fade: ScreenFade = shell.fade
	fade.set_process(false)
	assert_true(shell.turns_pages())
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_false(fade.is_busy(), "first the line")
	await FingerChecks.loaded(frame)
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_true(fade.opening, "and the island comes up out of the dark behind it")
	frame.controls._process(0.0)
	assert_eq(frame.controls.self_modulate.a, 0.0, "the buttons are not there before it")
	fade.set_process(true)
	assert_true(await wait_until(func() -> bool: return not fade.is_busy(), 6.0), "by itself")
	frame.controls._process(0.0)
	assert_eq(frame.controls.self_modulate.a, 1.0, "and come up with it")
	shell.back_to_title()
	assert_true(fade.is_busy(), "leaving is a page too")


# With `covers_loads` off an island that is made already needs no line (test_en_un_dos_por_tres).
func test_alone_the_run_that_was_left_goes_on_behind_one_line() -> void:
	RunSave.enabled = true
	var frame := _frame()
	frame.shell.seed_source = func() -> int: return 7
	frame.shell.start_solo()
	await get_tree().process_frame
	frame.shell._leave_for_later()
	IslandSource.settle()
	assert_eq(frame.shell.flow, GameShell.Flow.TITLE)
	var lines: Array[int] = [0]
	frame.shell.load_wait.covered.connect(func() -> void: lines[0] += 1)
	(frame.shell.screen as TitleScreen).go_on_requested.emit()
	assert_eq(frame.shell.flow, GameShell.Flow.TITLE)
	assert_true(frame.shell.load_wait.is_up())
	await FingerChecks.loaded(frame)
	assert_eq(frame.shell.flow, GameShell.Flow.RUN)
	assert_eq(lines[0], 1)
	RunSave.enabled = false


func test_every_shader_that_a_run_draws_later_is_drawn_ahead() -> void:
	var found: Array[String] = []
	for folder: String in ["res://scenes", "res://scripts"]:
		_shaders_in(folder, found)
	assert_gt(found.size(), 10)
	for path: String in found:
		assert_true(PhoneWait.SHADERS.has(path) != DRAWN_ANYWAY.has(path), "%s: either PhoneWait draws it ahead or something else does" % path)
	for path: String in PhoneWait.SHADERS:
		assert_true(found.has(path), path)


func _shaders_in(folder: String, found: Array[String]) -> void:
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension() == "gdshader":
			found.append(folder.path_join(file))
	for inside: String in DirAccess.get_directories_at(folder):
		_shaders_in(folder.path_join(inside), found)
