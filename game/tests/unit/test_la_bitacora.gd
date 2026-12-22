extends GutTest
## la-bitacora: the profile keeps the last 8 runs (number, islands, days, landed, what ended this
## peer's player), newest first, and the Recuerdos page lists the last 4. Through the shell with
## exactly 1 player, offline. Every profile here is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")

var settings_path: String = UserTmp.path("test_la_bitacora_settings.cfg")
var perfil_path: String = UserTmp.path("test_la_bitacora_perfil.cfg")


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


func test_the_log_keeps_the_last_8_newest_first() -> void:
	var perfil := Perfil.load_from(perfil_path)
	for i: int in 10:
		perfil.keep_run(false, i + 1)
		perfil.log_run(i + 1, 2, false, "Sed")
	perfil.save()
	var read := Perfil.load_from(perfil_path)
	assert_eq(read.run_log.size(), 8)
	assert_eq(read.run_log[0]["number"], 10, "newest first")
	assert_eq(read.run_log[0]["islands"], 10)
	assert_eq(read.run_log[7]["number"], 3)


func test_a_broken_entry_is_dropped() -> void:
	var config := ConfigFile.new()
	config.set_value(Perfil.META, "version", 1)
	config.set_value(Perfil.BITACORA_SECTION, "runs", [{"number": 1, "islands": 2, "days": 1, "landed": false, "end": "Sed"}, {"number": "x"}, 7])
	config.save(perfil_path)
	assert_eq(Perfil.load_from(perfil_path).run_log.size(), 1)


func test_the_page_lists_the_last_four() -> void:
	var perfil := Perfil.load_from(perfil_path)
	for i: int in 5:
		perfil.keep_run(i == 4, 3)
		perfil.log_run(3, 2, i == 4, "" if i == 4 else "Tiburón")
	var text: String = RecuerdosScreen.log_text(perfil)
	var lines: PackedStringArray = text.split("\n")
	assert_eq(lines[0], "Bitácora")
	assert_eq(lines.size(), 5, "the heading and 4 runs")
	assert_eq(lines[1], "5 · Llegaste en 2 días")
	assert_eq(lines[2], "4 · Isla 3, día 2 · Tiburón")
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	assert_eq(page.log_label.text, text)
	assert_false(page.record.text.contains("Álbum"), "no album count before a kind is seen")
	perfil.album_seen = PackedStringArray(["seagull"])
	page.show_profile(perfil)
	assert_string_contains(page.record.text, "Álbum: 1 de %d" % AlbumKeeper.total_kinds())
	assert_eq(RecuerdosScreen.log_text(Perfil.load_from(UserTmp.path("test_la_bitacora_none.cfg"))), "", "nothing before a run")


func test_solo_a_finished_run_is_logged_with_its_cause() -> void:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var summary := RunSummary.new()
	summary.islands_reached = 2
	summary.days = 3
	summary.entries.append({"name": "Yo", "dead": true, "cause": &"thirst", "cause_label": "Sed", "peer": 1})
	LibretaKeeper.of(shell.session).close_run(summary)
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(read.run_log.size(), 1)
	assert_eq(read.run_log[0], {"number": 1, "islands": 2, "days": 3, "landed": false, "end": "Sed", "run": read.run_key})
