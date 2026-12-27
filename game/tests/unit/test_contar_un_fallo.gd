extends GutTest
## contar-un-fallo: what the game's log keeps of a launch, the text a player sends from it, and that no
## name and no address leaves with it. Every scene here is 1 player, offline.

const REPORT: PackedScene = preload("res://scenes/shell/report_screen.tscn")
const SETTINGS: PackedScene = preload("res://scenes/shell/settings_screen.tscn")
const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")

const HEAD: String = "Godot Engine v4.7.2.stable - https://godotengine.org\n\n[90] opened 0.1.9 2026-12-22T10:00:00\n[90] computer: Windows 11\n"
const STOOD: String = "[90] run: solo, seed 4242, island 2 reef (REEF), day 1 14:05 calm\n"

var where: String = UserTmp.path("test_contar_un_fallo")
var settings_path: String = where.path_join("settings.cfg")


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(where)


func after_each() -> void:
	RunTrail.enabled = false
	RunSave.enabled = false
	Habla.set_locale("es")
	_empty(where)


func _empty(folder: String) -> void:
	for inner: String in DirAccess.get_directories_at(folder):
		_empty(folder.path_join(inner))
	for file: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)


func _log(file_name: String, text: String) -> String:
	var file := FileAccess.open(where.path_join(file_name), FileAccess.WRITE)
	file.store_string(text)
	file.close()
	return where.path_join(file_name)


func test_the_exported_game_keeps_a_log_and_puts_each_line_on_the_disk() -> void:
	assert_true(ProjectSettings.get_setting("debug/file_logging/enable_file_logging.pc"))
	assert_true(ProjectSettings.get_setting("application/run/flush_stdout_on_print"), "a crash loses no line")
	assert_true(ProjectSettings.get_setting("debug/settings/gdscript/always_track_call_stacks"), "an engine error names our line in a release build")
	assert_eq(ProjectSettings.globalize_path(FaultReport.folder()), OS.get_user_data_dir().path_join("logs"))


## Solo: a run on the first island, as the trail tells it.
func test_the_trail_tells_one_players_run() -> void:
	RunTrail.enabled = true
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 4242
	add_child(shell)
	shell.settings.player_name = "Yunisleidy"
	var lines := PackedStringArray()
	shell.trail.write = func(line: String) -> void: lines.append(line)
	shell.start_solo()
	await wait_process_frames(3)
	var told: String = "\n".join(lines)
	assert_string_contains(told, "screen RUN, language es")
	var stood: String = FaultReport.last_standing(told)
	for words: String in ["run: solo, seed 4242, island 1 ", "(SANDBAR", "day 1 06:0", "tile ", "health 100 water ", "bag"]:
		assert_string_contains(stood, words)
	assert_false(told.contains("Yunisleidy"), "never the player's name")
	var count: int = lines.size()
	await wait_process_frames(5)
	assert_eq(lines.size(), count, "nothing new, nothing said")
	shell.trail._left_s = 0.0
	await wait_process_frames(2)
	assert_eq(lines.size(), count + 1, "once a minute")
	RunTrail.note_now()
	assert_string_contains(lines[-1], "so far: islands sandbar; flags")
	shell.back_to_title()
	await wait_process_frames(2)
	assert_string_contains(lines[-1], "screen TITLE")
	shell.free()
	assert_eq(lines[-1], "[90] closed")


func test_a_shell_that_a_test_holds_leaves_no_trail() -> void:
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = settings_path
	var lines := PackedStringArray()
	add_child(shell)
	shell.trail.write = func(line: String) -> void: lines.append(line)
	await wait_process_frames(2)
	assert_false(shell.trail.tells_of_a_crash())
	shell.free()
	assert_eq(lines.size(), 0)


func test_a_log_with_no_last_line_is_of_a_game_that_died() -> void:
	assert_true(FaultReport.crashed(_log("godot2026-12-22T10.00.00.log", HEAD + STOOD)))
	assert_false(FaultReport.crashed(_log("godot2026-12-22T11.00.00.log", HEAD + STOOD + "[90] closed\n")))
	assert_false(FaultReport.crashed(_log("godot2026-12-21T09.00.00.log", "Godot Engine v4.7.2\n")), "a build from before the trail says nothing")
	assert_false(FaultReport.crashed(""), "nor does a first launch")
	_log("godot.log", HEAD)
	assert_eq(FaultReport.log_before(where).get_file(), "godot2026-12-22T11.00.00.log", "the newest that is not this session's")


func test_after_a_crash_the_text_has_both_sessions_and_the_run_on_top() -> void:
	_log("godot2026-12-22T10.00.00.log", HEAD + STOOD)
	_log("godot.log", HEAD + "[90] screen TITLE, language es\n")
	var text: String = FaultReport.compose(PackedStringArray(), where)
	var lines: PackedStringArray = text.split("\n")
	assert_eq(lines[0], "90 MILLAS %s, FALLO" % ProjectSettings.get_setting("application/config/version"))
	assert_eq(lines[1], STOOD.trim_prefix("[90] ").strip_edges(), "a photo of the top is enough")
	assert_string_contains(text, FaultReport.ASKS)
	assert_lt(text.find(FaultReport.BEFORE), text.find(FaultReport.NOW), "the session that died goes first")
	assert_eq(text.count("[90] opened"), 2)


func test_with_no_crash_only_this_session_is_told() -> void:
	_log("godot2026-12-22T10.00.00.log", HEAD + STOOD + "[90] closed\n")
	_log("godot.log", HEAD + STOOD.replace("4242", "777"))
	var text: String = FaultReport.compose(PackedStringArray(), where)
	assert_false(text.contains(FaultReport.BEFORE))
	assert_false(text.contains(FaultReport.PLAYED))
	assert_false(text.contains("4242"))
	assert_string_contains(FaultReport.compose(PackedStringArray(), where.path_join("nada")), FaultReport.NO_LOG)


func test_a_crash_is_told_though_the_game_was_opened_again_since() -> void:
	_log("godot2026-12-22T10.00.00.log", HEAD + STOOD)
	_log("godot2026-12-22T11.00.00.log", HEAD + STOOD.replace("4242", "777") + "[90] closed\n")
	_log("godot.log", HEAD)
	var text: String = FaultReport.compose(PackedStringArray(), where)
	assert_string_contains(text, FaultReport.BEFORE)
	assert_string_contains(text, "4242")
	assert_false(FaultReport.crashed(FaultReport.log_before(where)), "the title only speaks of the session before")
	assert_lt(text.find("== " + FaultReport.BEFORE), text.find("== " + FaultReport.PLAYED), "and the one after it that had a run, in the order they came")
	assert_eq(text.split("\n")[1], STOOD.replace("4242", "777").trim_prefix("[90] ").strip_edges(), "whose run is the newest, so it is on top")


## lo-que-quedaba-suelto, solo: played, left with the menus, and read afterwards where to tell what broke.
func test_the_last_run_is_told_though_the_game_was_closed_as_it_should() -> void:
	_log("godot2026-12-22T10.00.00.log", HEAD + STOOD + "[90] closed\n")
	_log("godot2026-12-22T11.00.00.log", HEAD + "[90] screen TITLE, language es\n[90] closed\n")
	_log("godot.log", HEAD + "[90] screen TITLE, language es\n")
	var text: String = FaultReport.compose(PackedStringArray(), where)
	assert_eq(text.split("\n")[1], STOOD.trim_prefix("[90] ").strip_edges(), "its run on top")
	assert_lt(text.find(FaultReport.PLAYED), text.find("== " + FaultReport.NOW))
	assert_false(text.contains(FaultReport.BEFORE), "nothing crashed")
	assert_eq(text.count("[90] opened"), 2, "the session with no run in between is left out")


## A clock that was wrong once leaves a log that would sort after every other for years.
func test_a_log_of_an_hour_to_come_is_not_the_one_before() -> void:
	_log("godot2099-01-01T10.00.00.log", HEAD + STOOD.replace("4242", "777"))
	_log("godot2026-12-22T10.00.00.log", HEAD + STOOD + "[90] closed\n")
	_log("godot.log", HEAD)
	assert_eq(FaultReport.log_before(where).get_file(), "godot2026-12-22T10.00.00.log")
	assert_false(FaultReport.compose(PackedStringArray(), where).contains("777"))


## itch.io refuses a comment over 20480 letters.
func test_the_text_of_two_long_evenings_can_be_pasted_whole() -> void:
	var long: String = HEAD
	for i: int in 400:
		long += "[90] run: solo, seed 4242, minute %d, bag: %s\n" % [i, "coco 2 ".repeat(30)]
	_log("godot2026-12-22T10.00.00.log", long)
	_log("godot.log", long.replace("4242", "777") + "x".repeat(5000) + "\n")
	var text: String = FaultReport.compose(PackedStringArray(), where)
	assert_lte(text.length(), FaultReport.LONGEST)
	assert_eq(text.count("[90] opened"), 2)
	assert_string_contains(text, "seed 4242, minute 399")
	assert_string_contains(text, "seed 777, minute 399")


func test_an_error_that_repeats_is_told_once() -> void:
	var text: String = HEAD
	for i: int in 500:
		text += "ERROR: Node not found: \"Pickup%d\".\n   at: get_node (scene/main/node.cpp:1975)\n" % i
		if i == 250:
			text += STOOD
	var told: String = FaultReport.tidy(text)
	assert_eq(told.count("Node not found"), 1)
	assert_string_contains(told, "(x500)")
	assert_string_contains(told, "seed 4242", "and what came between is there")
	assert_string_contains(told, "node.cpp:1975", "with the lines under it")


func test_a_long_log_keeps_its_two_ends() -> void:
	var text: String = HEAD
	for i: int in 9000:
		text += "[90] run: solo, seed 4242, minute %d of a long afternoon\n" % i
	var path: String = _log("godot.log", text)
	assert_gt(text.length(), FaultReport.READ_HEAD + FaultReport.READ_TAIL)
	var told: String = FaultReport.compose(PackedStringArray(), where)
	assert_string_contains(told, "[90] opened 0.1.9")
	assert_string_contains(told, "minute 8999 ")
	assert_string_contains(told, "líneas más)")
	assert_lt(told.split("\n").size(), FaultReport.FIRST + FaultReport.LAST + 15)
	assert_false(FaultReport.read(path).contains("\ufffd"), "no letter is cut in half")


func test_no_name_and_no_address_leaves_with_it() -> void:
	var settings := GameSettings.new(settings_path)
	settings.player_name = "Yunisleidy"
	settings.public_address = "203.0.113.5"
	var names: PackedStringArray = FaultReport.names_of(settings)
	names.append_array(PackedStringArray(["El Pipo", "Ma", "Balsero"]))
	_log("godot.log", HEAD + "\n".join([
		"ERROR: Cannot open file 'C:/Users/maria/AppData/Roaming/x.cfg'.",
		"ERROR: Cannot open file 'C:\\Users\\Maria José\\AppData\\x.cfg'.",
		"ERROR: Cannot open /home/pedro/.local/x.cfg",
		"ERROR: no answer from 192.168.1.20:7777 nor 203.0.113.5 nor fe80::1c2a:9ff:fe00:12 (yunisleidy).",
		"WARNING: El Pipo's body; El Pipón's; Mapa; Balsero; %s" % settings.identity.id,
	]) + "\n")
	var text: String = FaultReport.compose(names, where)
	for gone: String in ["maria", "Maria", "José", "pedro", "192.168", "203.0", "fe80", "unisleidy", "El Pipo'", settings.identity.id]:
		assert_false(text.contains(gone), "\"%s\" is not in it" % gone)
	for kept: String in ["AppData/Roaming/x.cfg", "7777", "El Pipón", "Mapa", "Balsero", "v4.7.2", "10:00:00", "0.1.9"]:
		assert_string_contains(text, kept)


## The lines the trail writes hold ids, never a name: a player called like one of them leaves them whole.
func test_a_name_that_is_one_of_our_words_breaks_nothing_of_the_run() -> void:
	var stood: String = "[90] run: solo, seed 4242, island 5 lighthouse_caridad_5 (LIGHTHOUSE), bag: coco 2\n"
	_log("godot.log", HEAD + stood + "ERROR: coco said Caridad to a\\Eb.\n   at: caridad (x.cpp:1)\n")
	var text: String = FaultReport.compose(PackedStringArray(["Caridad", "Coco", "Solo", "a\\Eb"]), where)
	assert_eq(text.count(stood.trim_prefix("[90] ").strip_edges()), 2, "on top and in the log")
	assert_string_contains(text, "ERROR: (nombre) said (nombre) to (nombre).")
	assert_string_contains(text, "at: (nombre) (x.cpp:1)")


## Solo: the run in the file is the run itself, whoever plays it, and it holds nobody's name.
func test_the_run_in_the_file_opens_again() -> void:
	RunSave.enabled = true
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	shell.settings.player_name = "Player"
	shell.start_solo()
	await wait_process_frames(3)
	assert_true(RunSaveKeeper.of(shell.session).save())
	var run_path: String = shell.run_save().path
	var run: String = FileAccess.get_file_as_string(run_path)
	assert_string_contains(run, "[viaje]")
	assert_false(run.contains(shell.settings.identity.id))
	assert_false(run.contains(shell.settings.identity.secret))
	var saved: String = FaultReport.save("the report", run_path, where.path_join("fallos"))
	assert_true(FileAccess.get_file_as_string(saved).ends_with(run))
	shell._end_run()
	NetManager.leave()


## Solo: from Ajustes, copy it and save it.
func test_one_player_copies_it_and_saves_it_from_ajustes() -> void:
	_log("godot.log", HEAD + STOOD)
	_log("viaje.cfg", "run={\"seed\": 4242}\n")
	var settings := GameSettings.new(settings_path)
	var ajustes := SETTINGS.instantiate() as SettingsScreen
	add_child_autofree(ajustes)
	ajustes.bind(settings)
	ajustes.report_button.pressed.emit()
	var window := ajustes.report_screen
	assert_not_null(window)
	window.logs = where
	window.files = where.path_join("fallos")
	window.ask(settings)
	assert_true(window.copy_button.has_focus())
	var clipboard: Array[String] = [""]
	window.copy = func(text: String) -> void: clipboard[0] = text
	var shown: Array[String] = [""]
	window.show_file = func(path: String) -> void: shown[0] = path
	window.copy_button.pressed.emit()
	assert_eq(clipboard[0], window.text.text, "what is read is what is sent")
	assert_string_contains(clipboard[0], "seed 4242")
	assert_eq(window.status.text, ReportScreen.COPIED)
	window.save_button.pressed.emit()
	assert_string_contains(window.status.text, shown[0].get_file())
	var kept: String = FileAccess.get_file_as_string(shown[0])
	assert_true(kept.begins_with(clipboard[0]), "the same text")
	assert_string_contains(kept, "run={\"seed\": 4242}", "and the run left halfway")
	window.back_button.pressed.emit()
	assert_null(ajustes.report_screen)
	assert_true(ajustes.report_button.has_focus())


func test_a_disk_that_refuses_is_told() -> void:
	var window := REPORT.instantiate() as ReportScreen
	add_child_autofree(window)
	window.logs = where
	window.files = _log("a_file", "x").path_join("fallos")
	window.ask(GameSettings.new(settings_path))
	assert_false(window.keep())
	assert_eq(window.status.text, ReportScreen.NOT_SAVED)
	assert_engine_error("Method/function failed")


func test_in_english() -> void:
	Habla.set_locale("en")
	_log("godot2026-12-22T10.00.00.log", HEAD + STOOD)
	_log("godot.log", HEAD)
	var text: String = FaultReport.compose(PackedStringArray(), where)
	for words: String in ["PROBLEM", "What were you doing", "LAST TIME", "THIS TIME"]:
		assert_string_contains(text, words)
	for spanish: String in [TitleScreen.CRASHED, ReportScreen.COPIED, ReportScreen.SAVED, ReportScreen.NOT_SAVED]:
		assert_ne(Habla.t(spanish), spanish)
