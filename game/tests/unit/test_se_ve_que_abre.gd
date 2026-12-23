extends GutTest
## se-ve-que-abre: a phone's first picture comes before the game is made ready, and something moves in it until then.

const DOOR: PackedScene = preload("res://scenes/phone/phone_door.tscn")
const SMALL_SCENE: String = "res://scenes/art/shadow.tscn"
## What the services that are always there may bring with them, in scripts: 84 of about 1050 when this was written.
const MOST_SCRIPTS: int = 160

var kept: String = UserTmp.path("test_se_ve_que_abre_puerta.cfg")
var settings: String = UserTmp.path("test_se_ve_que_abre.cfg")
var opened: Array[PackedScene] = []


func after_each() -> void:
	opened.clear()
	for path: String in [kept, settings]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _door() -> PhoneDoor:
	var door := DOOR.instantiate() as PhoneDoor
	door.game = SMALL_SCENE
	door.kept = kept
	door.settings = settings
	door.go = func(scene: PackedScene) -> void: opened.append(scene)
	return door


func test_a_phone_starts_at_the_door_and_a_computer_does_not() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene.mobile"), DOOR.resource_path)
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://scenes/shell/game_shell.tscn")
	assert_true(ResourceLoader.exists(PhoneDoor.GAME), PhoneDoor.GAME)
	assert_eq(PhoneDoor.SETTINGS, GameSettings.DEFAULT_PATH)


# --- what comes before the first picture ----------------------------------------------------------------

# The scripts that `path` names by their class, by an autoload's name or by their file.
func _names(path: String, classes: Dictionary[String, String], word: RegEx, quoted: RegEx) -> Array[String]:
	var found: Array[String] = []
	var code := PackedStringArray()
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		for preloaded: RegExMatch in quoted.search_all(line):
			if line.contains("preload(") and preloaded.get_string(1).ends_with(".gd"):
				found.append(preloaded.get_string(1))
		code.append(quoted.sub(line, "", true).get_slice("#", 0))
	for name_: RegExMatch in word.search_all("\n".join(code)):
		if classes.has(name_.get_string()):
			found.append(classes[name_.get_string()])
	return found


func test_the_services_that_are_always_there_do_not_bring_the_whole_game() -> void:
	var classes: Dictionary[String, String] = {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		classes[str(entry["class"])] = entry["path"]
	var starts: Array[String] = [(DOOR.instantiate() as PhoneDoor).get_script().resource_path]
	for setting: Dictionary in ProjectSettings.get_property_list():
		var name_: String = setting["name"]
		if name_.begins_with("autoload/"):
			classes[name_.get_slice("/", 1)] = str(ProjectSettings.get_setting(name_)).trim_prefix("*")
			starts.append(classes[name_.get_slice("/", 1)])
	assert_gt(starts.size(), 5)
	var word := RegEx.create_from_string("\\b[A-Z]\\w+\\b")
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var why: Dictionary[String, String] = {}
	for start: String in starts:
		why[start] = ""
	var next: Array[String] = starts.duplicate()
	while not next.is_empty():
		var path: String = next.pop_front()
		for named: String in _names(path, classes, word, quoted):
			if not why.has(named):
				why[named] = path
				next.append(named)
	for heavy: String in ["CoopSession", "PlayerBody", "GameShell", "RunHud", "HudText"]:
		var at: String = classes[heavy]
		var chain := PackedStringArray()
		while why.has(at) and not at.is_empty():
			chain.append(at.get_file())
			at = why[at]
		assert_eq(" < ".join(chain), "", "%s is made ready before a phone draws anything" % heavy)
	assert_lt(why.size(), MOST_SCRIPTS)


func test_the_weathers_wait_until_somebody_asks_for_the_sky() -> void:
	var service := (load("res://scripts/autoload/weather_manager.gd") as GDScript).new() as Node
	add_child_autofree(service)
	assert_false(service.has_method(&"_ready"), "a weather names what is drawn over an island, and that names the rest")
	watch_signals(service)
	var sky: WorldSky = service.get(&"sky")
	assert_not_null(sky)
	assert_same(service.get(&"sky"), sky, "and there is one")
	sky.clock.day_started.emit(2)
	assert_signal_emitted_with_parameters(service, "day_started", [2])


# --- the ring of scripts and scenes ---------------------------------------------------------------------

func test_every_scene_a_script_holds_is_whole_on_a_computer() -> void:
	assert_gt(WholeScenes.held().size(), 40)
	assert_eq(WholeScenes.empty(), PackedStringArray())


# The order is the program's own, so another one is started, as a phone starts.
func test_and_so_it_is_on_a_phone_that_reads_the_game_behind_its_first_picture() -> void:
	var said: Array = []
	var args: PackedStringArray = ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/manual/as_phone.gd", "--", "--as-phone"]
	assert_eq(OS.execute(OS.get_executable_path(), args, said, true), 0)
	var text: String = str(said[0])
	assert_string_contains(text, "the island read false", "nothing brings it before the first picture")
	assert_string_contains(text, "the frame is whole: true")
	assert_string_contains(text, "empty: []")
	assert_false(text.contains("ERROR"), text)


# --- the door -------------------------------------------------------------------------------------------

func test_alone_the_door_opens_on_the_game_and_puts_everything_back() -> void:
	var before: Array = [get_window().content_scale_mode, Engine.max_fps, get_tree().quit_on_go_back]
	var door := _door()
	add_child(door)
	assert_eq(Engine.max_fps, PhoneDoor.PICTURES_A_SECOND, "the processor is for the game")
	assert_false(get_tree().quit_on_go_back)
	assert_true(await wait_until(func() -> bool: return not opened.is_empty(), 10.0))
	assert_eq(opened[0].resource_path, SMALL_SCENE)
	await wait_process_frames(3)
	assert_eq(opened.size(), 1, "once")
	door.free()
	assert_eq([get_window().content_scale_mode, Engine.max_fps, get_tree().quit_on_go_back], before)
	var next := _door()
	add_child(next)
	assert_almost_eq(next.expected_s, 0.5, 0.5, "the next time it knows how long the way is")
	assert_true(await wait_until(func() -> bool: return opened.size() == 2, 10.0))
	next.free()


func test_a_start_left_for_another_program_says_nothing_of_how_long_the_way_is() -> void:
	for left: bool in [false, true]:
		var door := _door()
		add_child(door)
		assert_almost_eq(door.expected_s, 0.5 if left else PhoneDoor.GUESS_S, 0.6)
		if left:
			door.notification(NOTIFICATION_APPLICATION_PAUSED)
			door._began_ms -= 180000
		var so_far: int = opened.size()
		assert_true(await wait_until(func() -> bool: return opened.size() > so_far, 10.0))
		door.free()
	var next := _door()
	add_child(next)
	assert_almost_eq(next.expected_s, 0.5, 0.6, "and not three minutes")
	assert_true(await wait_until(func() -> bool: return opened.size() == 3, 10.0))
	next.free()


func test_the_small_raft_never_stops_nor_goes_back_nor_arrives_early() -> void:
	var was: float = -1.0
	for i: int in 400:
		var now: float = PhoneDoor.way(i * 0.1, 12.0)
		assert_gt(now, was)
		assert_lt(now, 1.0)
		was = now
	assert_eq(PhoneDoor.way(0.0, 12.0), 0.0)
	assert_almost_eq(PhoneDoor.way(12.0, 12.0), 0.9, 0.001)


func test_the_raft_of_the_start_stays_where_the_phone_had_it() -> void:
	# 288 units for the whole picture, whose middle half is the icon (tools/art/phone_icon.py: 64 x 9 of 1152).
	assert_eq(PhoneDoor.ICON_DP, 288.0 * 64.0 * 9.0 / 1152.0)
	assert_eq(PhoneDoor.icon_on(Vector2(2400.0, 1080.0), 440), Rect2(1002.0, 342.0, 396.0, 396.0))
	assert_eq(PhoneDoor.icon_on(Vector2(1600.0, 720.0), 320), Rect2(656.0, 216.0, 288.0, 288.0))


func test_it_speaks_the_player_s_language_and_every_line_fits() -> void:
	for language: String in ["es", "en"]:
		var config := ConfigFile.new()
		config.set_value("text", "language", language)
		config.save(settings)
		var door := _door()
		add_child(door)
		assert_eq(door.line(), PhoneDoor.LINES[0][Habla.LOCALES.find(language)])
		assert_true(await wait_until(func() -> bool: return not opened.is_empty(), 10.0))
		opened.clear()
		door.free()
	for pair: Array in PhoneDoor.LINES:
		assert_eq(pair.size(), 2)
		for text: String in pair:
			assert_lt(Letra.MENU_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Letra.LARGE_FONT_PX).x, PhoneFit.BASE.x - 40.0, text)
