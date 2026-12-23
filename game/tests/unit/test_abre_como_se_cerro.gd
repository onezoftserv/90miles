extends GutTest
## abre-como-se-cerro (ui-shell "The game opens as its window was"): the lines the game leaves for the engine to
## open its window by, the boot picture at the title's own size, and what happens to them. Exactly 1 player, offline.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LAPTOP: Vector2i = Vector2i(1366, 768)
const DESK: Vector2i = Vector2i(1920, 1080)

var file: String = UserTmp.path("test_abre_como_se_cerro.cfg")
var picture: String = UserTmp.path("test_abre_como_se_cerro.png")
var settings_path: String = UserTmp.path("test_abre_como_se_cerro_settings.cfg")


func after_each() -> void:
	for path: String in [file, picture, settings_path] as Array[String]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# `lines` as the engine reads them: setting -> value.
func _read(lines: String) -> Dictionary[String, Variant]:
	var parsed := ConfigFile.new()
	assert_eq(parsed.parse(lines), OK)
	var found: Dictionary[String, Variant] = {}
	for section: String in ["application", "display"] as Array[String]:
		for key: String in parsed.get_section_keys(section) if parsed.has_section(section) else PackedStringArray():
			found["%s/%s" % [section, key]] = parsed.get_value(section, key)
	return found


func test_the_project_reads_the_file_the_game_writes() -> void:
	assert_eq(str(ProjectFile.value("application/config/project_settings_override")), BootWindow.FILE)


func test_every_line_is_a_setting_the_engine_has() -> void:
	for lines: String in [BootWindow.window_lines(DESK, Vector2i.ZERO), BootWindow.whole_lines(LAPTOP)] as Array[String]:
		var read: Dictionary[String, Variant] = _read(lines)
		assert_gt(read.size(), 2)
		for setting: String in read:
			assert_true(ProjectSettings.has_setting(setting), setting)


func test_a_window_opens_at_its_size_and_place() -> void:
	var read: Dictionary[String, Variant] = _read(BootWindow.window_lines(DESK, Vector2i(320, 190)))
	assert_eq(read["display/window/size/mode"], DisplayServer.WINDOW_MODE_WINDOWED)
	assert_eq(read["display/window/size/window_width_override"], DESK.x)
	assert_eq(read["display/window/size/window_height_override"], DESK.y)
	assert_eq(read["display/window/size/initial_position_type"], 0, "at a place, not in the middle")
	assert_eq(read["display/window/size/initial_position"], Vector2i(320, 190))
	assert_false(read.has("application/boot_splash/image"), "the game's own picture fits a window of whole multiples")


func test_the_whole_screen_opens_as_the_whole_screen() -> void:
	var read: Dictionary[String, Variant] = _read(BootWindow.whole_lines(DESK))
	assert_eq(read["display/window/size/mode"], DisplayServer.WINDOW_MODE_FULLSCREEN)
	assert_false(read.has("application/boot_splash/image"), "1920x1080 is three times the view: the engine stretches it just so")
	read = _read(BootWindow.whole_lines(LAPTOP))
	assert_eq(read["application/boot_splash/image"], BootWindow.PICTURE, "1366x768 is not: the picture comes at the title's size")
	assert_eq(read["application/boot_splash/stretch_mode"], 0, "and nobody stretches it")
	assert_eq(read["application/boot_splash/bg_color"], Color.BLACK, "black around it, as around the title")


func test_the_picture_is_as_large_as_the_title() -> void:
	assert_eq(BootWindow.own_scale(LAPTOP), DisplayFit.best_scale(LAPTOP))
	# The engine fits it to the height alone: 3.33 times on 1920x1200, with both sides cut.
	for screen: Array in [[Vector2i(1920, 1200), 3], [Vector2i(1280, 800), 2], [Vector2i(2560, 1600), 4], [Vector2i(1280, 1024), 2]]:
		assert_eq(BootWindow.own_scale(screen[0]), screen[1], str(screen[0]))
	assert_eq(BootWindow.own_scale(Vector2i(1920, 1080)), 0)
	assert_eq(BootWindow.own_scale(Vector2i(3440, 1440)), 0, "black at both sides, as in the game")
	assert_eq(BootWindow.own_scale(Vector2i(2560, 1440)), 0)
	assert_eq(BootWindow.own_scale(Vector2i(1600, 900)), 2)
	var small: Image = BootWindow.SPLASH.get_image()
	var large: Image = BootWindow.picture(2)
	assert_eq(large.get_size(), DisplayFit.BASE_SIZE * 2)
	assert_eq(small.get_size(), DisplayFit.BASE_SIZE, "the game's own stays as it was")
	var wrong: int = 0
	for y: int in range(0, large.get_height(), 7):
		for x: int in range(0, large.get_width(), 3):
			wrong += int(large.get_pixel(x, y).to_rgba32() != small.get_pixel(x >> 1, y >> 1).to_rgba32())
	assert_eq(wrong, 0, "by whole pixels")


func test_the_lines_are_kept_changed_and_forgotten() -> void:
	BootWindow.keep(BootWindow.whole_lines(LAPTOP), BootWindow.own_scale(LAPTOP), file, picture)
	assert_eq(_read(FileAccess.get_file_as_string(file)), _read(BootWindow.whole_lines(LAPTOP)))
	assert_eq(Image.load_from_file(picture).get_size(), DisplayFit.BASE_SIZE * 2)
	assert_false(FileAccess.file_exists(file + BootWindow.TMP), "nothing half written stays")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(picture))
	BootWindow.keep(BootWindow.whole_lines(LAPTOP), BootWindow.own_scale(LAPTOP), file, picture)
	assert_true(FileAccess.file_exists(picture), "a picture somebody deleted comes back")
	BootWindow.keep(BootWindow.window_lines(DESK, Vector2i.ZERO), 0, file, picture)
	assert_eq(FileAccess.get_file_as_string(file), BootWindow.window_lines(DESK, Vector2i.ZERO))
	BootWindow.forget(file)
	assert_false(FileAccess.file_exists(file))
	BootWindow.forget(file)
	assert_false(FileAccess.file_exists(file), "nothing to forget is no fault")


# A test's shell, a tool's or a second copy with settings of its own must not move the player's window.
func test_solo_only_the_players_own_settings_leave_it() -> void:
	var before: String = FileAccess.get_file_as_string(BootWindow.FILE)
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	await wait_process_frames(2)
	shell._leave_window(BootWindow.window_lines(Vector2i(640, 360), Vector2i(7, 7)))
	assert_eq(FileAccess.get_file_as_string(BootWindow.FILE), before)
	shell.queue_free()
	await wait_process_frames(2)
