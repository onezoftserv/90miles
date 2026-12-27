extends GutTest
## un-fallo-en-el-telefono with exactly 1 player, offline: a phone keeps the game's log, being ended out of sight is
## no crash, and "Contar un fallo" is read under a finger and sent by whatever the phone writes with.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REPORT_SCENE: PackedScene = preload("res://scenes/shell/report_screen.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)
const PICTURE: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const BEGAN: String = "Godot Engine v4.7.2\n[90] opened 0.1.9 2026-12-22T10:00:00\n[90] run: solo, seed 4242, island 2 reef (REEF)\n"
const LEFT: String = "[90] closed\n"
const BACK: String = "[90] opened again\n"

var where: String = UserTmp.path("test_un_fallo_en_el_telefono")
var settings_path: String = where.path_join("settings.cfg")
var window_size: Vector2i = Vector2i.ZERO
var _hand_over: Callable = PhoneNet.hand_over


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	DirAccess.make_dir_recursive_absolute(where)
	NetManager.start_solo()


func after_each() -> void:
	# The run's menu held the world still: whatever waited for a frame in the next script would wait for good.
	get_tree().paused = false
	PhoneNet.hand_over = _hand_over
	RunTrail.enabled = false
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Input.emulate_touch_from_mouse = false
	get_window().size = window_size
	NetManager.leave()
	Habla.set_locale("es")
	for file: String in DirAccess.get_files_at(where):
		DirAccess.remove_absolute(where.path_join(file))
	DirAccess.remove_absolute(where)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _frame(screen: Vector2i = WIDE_PHONE) -> PhoneFrame:
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	# A headless screen counts as one a finger drags only with this.
	Input.emulate_touch_from_mouse = true
	return frame


func _touch(frame: PhoneFrame, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	get_window().push_input(event, true)


func _log(text: String) -> String:
	var file := FileAccess.open(where.path_join("godot2026-12-22T10.00.00.log"), FileAccess.WRITE)
	file.store_string(text)
	file.close()
	return where.path_join("godot2026-12-22T10.00.00.log")


# "Contar un fallo" from the title's Ajustes, over a long log.
func _report(frame: PhoneFrame) -> ReportScreen:
	frame.shell.show_settings()
	await _frames(2)
	var settings := frame.shell.screen as SettingsScreen
	settings.open_report()
	settings.report_screen.text.text = BEGAN.repeat(60)
	await _frames(4)
	return settings.report_screen


# --- the log ------------------------------------------------------------------------------------------

func test_a_phone_keeps_the_log_and_a_computer_as_before() -> void:
	assert_true(ProjectSettings.get_setting("debug/file_logging/enable_file_logging.mobile"))
	assert_true(ProjectSettings.get_setting("debug/file_logging/enable_file_logging.pc"))


## Solo: a run left for a call, and gone on with.
func test_out_of_sight_the_trail_closes_and_back_it_opens() -> void:
	RunTrail.enabled = true
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	var lines := PackedStringArray()
	shell.trail.write = func(line: String) -> void: lines.append(line)
	shell.start_solo()
	await _frames(3)
	lines.clear()
	shell.trail.notification(NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(lines.size(), 2)
	assert_string_contains(lines[0], "[90] run: solo, seed ")
	assert_eq(lines[1], "[90] closed")
	shell.trail.notification(NOTIFICATION_APPLICATION_RESUMED)
	assert_eq(lines[-1], "[90] opened again")


func test_the_last_time_it_opened_or_closed_is_the_one_that_counts() -> void:
	assert_false(FaultReport.crashed(_log(BEGAN + LEFT)), "ended by the phone, out of sight")
	assert_false(FaultReport.crashed(_log(BEGAN + LEFT + BACK + LEFT)))
	assert_true(FaultReport.crashed(_log(BEGAN + LEFT + BACK)), "it died after a call")
	assert_true(FaultReport.crashed(_log(BEGAN)))


## Nobody's trail but the game's own: a frame that a test holds writes none.
func test_a_frame_in_a_test_leaves_no_trail() -> void:
	var frame := _frame()
	assert_false(RunTrail.enabled)
	assert_false(frame.shell.trail.tells_of_a_crash())


func test_a_phone_says_which_one_it_is() -> void:
	assert_false(RunTrail.machine().contains(OS.get_model_name()), "a computer's board says nothing")
	TouchNames.on = true
	assert_string_contains(RunTrail.machine(), OS.get_model_name())


# --- the window ---------------------------------------------------------------------------------------

func test_the_window_fits_a_finger() -> void:
	for glass: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for language: String in ["es", "en"]:
			var frame := _frame(glass)
			Habla.set_locale(language)
			var screen: ReportScreen = await _report(frame)
			assert_eq(FingerChecks.slips(screen), PackedStringArray(), "%s %s" % [glass, language])
			assert_false(screen.save_button.visible, "nobody opens a phone's folder")
			assert_eq(tr(screen.copy_button.text), "Send" if language == "en" else "Mandar")
			assert_gt(screen.scroll.size.y, 150.0, "the text has the room there is")
			for button: Button in [screen.copy_button, screen.back_button]:
				assert_true(PICTURE.encloses(button.get_global_rect()))
			frame.free()


func test_a_finger_reads_it_and_sends_it() -> void:
	var sent: Array[String] = []
	PhoneNet.hand_over = func(text: String) -> bool:
		sent.append(text)
		return true
	var frame := _frame()
	var screen: ReportScreen = await _report(frame)
	var from: Vector2 = screen.scroll.get_global_rect().get_center()
	_touch(frame, from, true)
	for step: int in 10:
		var drag := InputEventScreenDrag.new()
		drag.position = frame.picture.position + (from - Vector2(0.0, 8.0 * (step + 1))) * frame.fit.scale
		get_window().push_input(drag, true)
		await _frames(1)
	_touch(frame, from - Vector2(0.0, 80.0), false)
	await _frames(2)
	assert_gt(screen.scroll.scroll_vertical, 60)
	for down: bool in [true, false]:
		_touch(frame, screen.copy_button.get_global_rect().get_center(), down)
		await _frames(1)
	assert_eq(sent, [screen.text.text] as Array[String], "the whole text, to the phone's menu")
	assert_eq(screen.status.text, ReportScreen.COPIED, "and it is copied too")
	await _frames(2)
	assert_eq(FingerChecks.slips(screen), PackedStringArray(), "with that line under it")
	assert_true(PICTURE.encloses(screen.back_button.get_global_rect()))
	for down: bool in [true, false]:
		_touch(frame, screen.back_button.get_global_rect().get_center(), down)
		await _frames(1)
	assert_null((frame.shell.screen as SettingsScreen).report_screen)


## Solo, in a run that will not go on: the same window, dark.
func test_from_the_run_menu() -> void:
	var frame := _frame()
	frame.shell.start_solo()
	await _frames(5)
	frame.go_back()
	await _frames(3)
	var menu: PauseMenu = frame.shell.hud.pause_menu
	menu.open_settings()
	await _frames(2)
	var settings := menu.view as SettingsScreen
	settings.open_report()
	await _frames(4)
	assert_eq(FingerChecks.slips(settings.report_screen), PackedStringArray())
	assert_string_contains(settings.report_screen.text.text, "90 MILLAS")


func test_a_computer_keeps_its_window() -> void:
	var screen := REPORT_SCENE.instantiate() as ReportScreen
	add_child_autofree(screen)
	await _frames(2)
	assert_eq(screen.copy_button.text, "Copiar")
	assert_true(screen.save_button.visible)
	assert_eq((screen.get_node(^"Panel") as Control).size, Vector2(496.0, 328.0))
