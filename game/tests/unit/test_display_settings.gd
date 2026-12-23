extends GutTest
## ui-shell "Display scaling" and "Settings": the whole-number window fit, the fullscreen
## toggle and the settings each install keeps.

var settings_path: String = UserTmp.path("test_ui_shell_settings.cfg")


func after_each() -> void:
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_a_1080p_desktop_fits_2x_windowed() -> void:
	assert_eq(DisplayFit.best_scale(Vector2i(1920, 1040)), 2)
	assert_eq(DisplayFit.window_size(2), Vector2i(1280, 720))


func test_a_1080p_screen_fits_3x_fullscreen() -> void:
	assert_eq(DisplayFit.best_scale(Vector2i(1920, 1080)), 3)


func test_other_screens() -> void:
	assert_eq(DisplayFit.best_scale(Vector2i(2560, 1440)), 4)
	assert_eq(DisplayFit.best_scale(Vector2i(1366, 768)), 2)
	assert_eq(DisplayFit.best_scale(Vector2i(320, 200)), 1, "never below 1")


func test_a_fixed_scale_wins_but_never_outgrows_the_screen() -> void:
	assert_eq(DisplayFit.window_scale(0, Vector2i(1920, 1040)), 2, "automatic")
	assert_eq(DisplayFit.window_scale(1, Vector2i(1920, 1040)), 1)
	assert_eq(DisplayFit.window_size(DisplayFit.window_scale(1, Vector2i(1920, 1040))), Vector2i(640, 360))
	assert_eq(DisplayFit.window_scale(4, Vector2i(1920, 1040)), 2, "4x does not fit a 1080p desktop")


## como-un-extrano: a taskbar that hides itself, or a second monitor, leaves the whole screen free.
func test_a_window_never_grows_past_its_own_bar() -> void:
	assert_eq(DisplayFit.window_scale(0, Vector2i(1920, 1080), 31), 2, "three times would push the bar off the screen")
	assert_eq(DisplayFit.window_scale(3, Vector2i(1920, 1080), 31), 2, "asked for or not")
	assert_eq(DisplayFit.window_scale(0, Vector2i(2560, 1440), 31), 3)
	assert_eq(DisplayFit.window_scale(0, Vector2i(1920, 1120), 31), 3, "with room for both")
	assert_eq(DisplayFit.window_scale(0, Vector2i(1366, 720), 31), 2, "a small laptop keeps its letters")


## como-un-extrano: 1 player's first launch. The bar of a window is 31 px on Windows, the taskbar 40 or 48.
func test_a_small_laptop_opens_on_the_whole_screen() -> void:
	assert_true(DisplayFit.wants_whole_screen(Vector2i(1366, 768), Vector2i(1366, 720), 31), "Windows 11")
	assert_true(DisplayFit.wants_whole_screen(Vector2i(1366, 768), Vector2i(1366, 728), 31), "Windows 10")
	assert_true(DisplayFit.wants_whole_screen(Vector2i(1280, 720), Vector2i(1280, 672), 31))
	for roomy: Vector2i in [Vector2i(1280, 800), Vector2i(1440, 900), Vector2i(1920, 1080), Vector2i(3840, 2160)]:
		assert_false(DisplayFit.wants_whole_screen(roomy, roomy - Vector2i(0, 48), 31), "%s opens in a window" % roomy)
	assert_false(DisplayFit.wants_whole_screen(Vector2i(1024, 768), Vector2i(1024, 720), 31), "no larger on the whole screen")


func test_the_windows_bar_can_be_seen() -> void:
	var size := Vector2i(1280, 720)
	assert_eq(DisplayFit.window_corner(Rect2i(0, 0, 1280, 752), size, 31), Vector2i(0, 31), "it just fits")
	assert_eq(DisplayFit.window_corner(Rect2i(0, 0, 1920, 1032), size, 32), Vector2i(320, 172), "centred, bar and all")
	assert_eq(DisplayFit.window_corner(Rect2i(0, 40, 1920, 1040), size, 30).y, 215, "with the taskbar on top")
	assert_eq(DisplayFit.window_corner(Rect2i(0, 0, 1366, 720), size, 31), Vector2i(43, 0), "no room: the picture whole")


func test_settings_defaults() -> void:
	var settings := GameSettings.new(settings_path)
	assert_eq(settings.player_name, "Balsero")
	assert_false(settings.fullscreen)
	assert_eq(settings.ui_scale, 0)


func test_saved_settings_load_again() -> void:
	var settings := GameSettings.new(settings_path)
	settings.player_name = "Dayana"
	settings.fullscreen = true
	settings.ui_scale = 3
	assert_eq(settings.save(), OK)
	var again := GameSettings.load_from(settings_path)
	assert_eq(again.player_name, "Dayana")
	assert_true(again.fullscreen)
	assert_eq(again.ui_scale, 3)


func test_a_missing_file_gives_the_defaults() -> void:
	var settings := GameSettings.load_from(UserTmp.path("does_not_exist_ui_shell.cfg"))
	assert_eq(settings.player_name, "Balsero")


func test_bad_values_in_the_file_fall_back() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "name", 5)
	config.set_value("display", "fullscreen", "yes")
	config.set_value("display", "ui_scale", 9)
	config.save(settings_path)
	var settings := GameSettings.load_from(settings_path)
	assert_eq(settings.player_name, "Balsero")
	assert_false(settings.fullscreen)
	assert_eq(settings.ui_scale, 0)


func test_names_are_cleaned() -> void:
	assert_eq(GameSettings.clean_name("  Yuni  "), "Yuni")
	assert_eq(GameSettings.clean_name("Pa\u0001po\n"), "Papo")
	assert_eq(GameSettings.clean_name("abcdefghijklmnopqrstuvwxyz1234"), "abcdefghijklmnop")
	assert_eq(GameSettings.clean_name(""), "Balsero")
	assert_eq(GameSettings.clean_name("\u0002\u0003"), "Balsero")
	assert_eq(GameSettings.clean_name("", "Balsero 3"), "Balsero 3")


func test_setting_a_name_cleans_it() -> void:
	var settings := GameSettings.new(settings_path)
	settings.player_name = "\tEl Chino\u0007 de la Habana Vieja"
	assert_eq(settings.player_name, "El Chino de la H")


func test_scale_setting_is_clamped() -> void:
	var settings := GameSettings.new(settings_path)
	settings.ui_scale = 7
	assert_eq(settings.ui_scale, GameSettings.MAX_SCALE)
	settings.ui_scale = -2
	assert_eq(settings.ui_scale, 0)


func test_fullscreen_is_f11_and_alt_enter() -> void:
	assert_true(InputMap.has_action(&"toggle_fullscreen"))
	var keys: Array[String] = []
	for event: InputEvent in InputMap.action_get_events(&"toggle_fullscreen"):
		var key := event as InputEventKey
		if key != null:
			keys.append("%s%d" % ["alt+" if key.alt_pressed else "", key.physical_keycode])
	keys.sort()
	assert_eq(keys, ["%d" % KEY_F11, "alt+%d" % KEY_ENTER] as Array[String])


func test_names_lose_direction_and_invisible_marks() -> void:
	var rlo := String.chr(0x202e)
	var pdf := String.chr(0x202c)
	var zero_width := String.chr(0x200b)
	var isolate := String.chr(0x2066)
	var bom := String.chr(0xfeff)
	assert_eq(GameSettings.clean_name(rlo + "Yuni" + pdf), "Yuni", "no right-to-left override")
	assert_eq(GameSettings.clean_name("Pa" + zero_width + "po" + isolate + bom), "Papo", "no zero-width or isolate marks")
	assert_eq(GameSettings.clean_name(String.chr(0x200f) + String.chr(0x200e)), "Balsero")
	assert_eq(GameSettings.clean_name("Yusim" + String.chr(0xed) + " " + String.chr(0xd1) + "ico"), "Yusim" + String.chr(0xed) + " " + String.chr(0xd1) + "ico", "accents stay")


func test_the_pixel_filter_is_sharp_by_default() -> void:
	assert_eq(GameSettings.new(settings_path).pixel_filter, PixelFilter.Mode.SHARP)
	assert_eq(GameSettings.load_from(UserTmp.path("does_not_exist_ui_shell.cfg")).pixel_filter, PixelFilter.Mode.SHARP)


func test_the_pixel_filter_is_kept() -> void:
	var settings := GameSettings.new(settings_path)
	settings.pixel_filter = PixelFilter.Mode.SMOOTH
	assert_eq(settings.save(), OK)
	assert_eq(GameSettings.load_from(settings_path).pixel_filter, PixelFilter.Mode.SMOOTH)
	var config := ConfigFile.new()
	config.load(settings_path)
	assert_eq(config.get_value("display", "pixel_filter"), 1, "stored with the display settings")


func test_a_bad_pixel_filter_falls_back_to_sharp() -> void:
	var config := ConfigFile.new()
	config.set_value("display", "pixel_filter", "suave")
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).pixel_filter, PixelFilter.Mode.SHARP)
	config.set_value("display", "pixel_filter", 7)
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).pixel_filter, PixelFilter.Mode.SHARP)


func test_each_pixel_filter_mode_picks_its_presentation() -> void:
	assert_eq(PixelFilter.LABELS, ["Nítido", "Suave"] as Array[String])
	assert_eq(PixelFilter.stretch_mode(PixelFilter.Mode.SHARP), Window.CONTENT_SCALE_MODE_VIEWPORT, "the window enlarges the base picture")
	assert_eq(PixelFilter.stretch_mode(PixelFilter.Mode.SMOOTH), Window.CONTENT_SCALE_MODE_CANVAS_ITEMS, "drawn at the window's resolution")
	assert_null(PixelFilter.material_for(PixelFilter.Mode.SHARP), "nearest, no shader")
	assert_true(PixelFilter.font_oversampling(PixelFilter.Mode.SHARP))
	assert_false(PixelFilter.font_oversampling(PixelFilter.Mode.SMOOTH), "HUD fonts enlarged like the rest of the HUD")
	var smooth := PixelFilter.material_for(PixelFilter.Mode.SMOOTH) as ShaderMaterial
	assert_not_null(smooth)
	if smooth != null:
		assert_eq(smooth.shader.resource_path, "res://scenes/shell/scale2x.gdshader")


# --- damage-feedback: "Reducir destellos" (ui-shell "Settings") ----------------------------------

func test_reduce_flashes_is_off_by_default() -> void:
	assert_false(GameSettings.new(settings_path).reduce_flashes)
	assert_false(GameSettings.load_from(UserTmp.path("does_not_exist_ui_shell.cfg")).reduce_flashes)


func test_reduce_flashes_is_kept() -> void:
	var settings := GameSettings.new(settings_path)
	settings.reduce_flashes = true
	assert_eq(settings.save(), OK)
	assert_true(GameSettings.load_from(settings_path).reduce_flashes)
	var config := ConfigFile.new()
	config.load(settings_path)
	assert_eq(config.get_value("display", "reduce_flashes"), true, "stored with the display settings")


func test_an_old_file_or_a_bad_value_reads_off() -> void:
	var config := ConfigFile.new()
	config.set_value("display", "fullscreen", true)
	config.save(settings_path)
	assert_false(GameSettings.load_from(settings_path).reduce_flashes, "a file from before the setting")
	config.set_value("display", "reduce_flashes", "sí")
	config.save(settings_path)
	assert_false(GameSettings.load_from(settings_path).reduce_flashes)
