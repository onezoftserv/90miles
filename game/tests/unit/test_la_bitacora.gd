extends GutTest
## la-bitacora: the profile keeps the last 100 runs (number, islands, days, landed, what ended this
## peer's player; la-bitacora-larga: and when, the version, the oficio, the party, the level, how long and
## the mile), newest first, and the Recuerdos page lists the last 7. la-bitacora-en-tu-idioma: what ended a
## run is kept by its id and named when the page opens. Through the shell with exactly 1 player, offline. Every profile here is a scratch file, wiped.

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
	Habla.set_locale("es")
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_the_log_keeps_the_last_100_newest_first() -> void:
	var perfil := Perfil.load_from(perfil_path)
	for i: int in 102:
		perfil.runs = i + 1
		perfil.log_run(i + 1, 2, false, "Sed")
	perfil.save()
	var read := Perfil.load_from(perfil_path)
	assert_eq(read.run_log.size(), 100)
	assert_eq(read.run_log[0]["number"], 102, "newest first")
	assert_eq(read.run_log[0]["islands"], 102)
	assert_eq(read.run_log[99]["number"], 3)


func test_an_entry_keeps_what_later_versions_will_ask() -> void:
	var perfil := Perfil.load_from(perfil_path)
	var details: Dictionary = {"at": 1797966000, "version": "0.1.863", "oficio": "pescador", "party": 3, "level": 4, "seconds": 5400, "mile": 52}
	perfil.keep_run(false, 5)
	perfil.log_run(5, 6, false, "Sed", details)
	perfil.save()
	var entry: Dictionary = Perfil.load_from(perfil_path).run_log[0]
	for key: String in details:
		assert_eq(entry.get(key), details[key], key)


func test_a_malformed_detail_is_left_out_and_the_run_kept() -> void:
	var config := ConfigFile.new()
	config.set_value(Perfil.META, "version", 1)
	config.set_value(Perfil.BITACORA_SECTION, "runs", [{"number": 1, "islands": 2, "days": 1, "landed": false, "end": "Sed",
			"at": "yesterday", "party": -1, "level": 2.5, "mile": 6, "oficio": 7, "version": "", "more": true}])
	config.save(perfil_path)
	assert_eq(Perfil.load_from(perfil_path).run_log, [{"number": 1, "islands": 2, "days": 1, "landed": false, "end": "Sed", "mile": 6}] as Array[Dictionary])


func test_a_broken_entry_is_dropped() -> void:
	var config := ConfigFile.new()
	config.set_value(Perfil.META, "version", 1)
	config.set_value(Perfil.BITACORA_SECTION, "runs", [{"number": 1, "islands": 2, "days": 1, "landed": false, "end": "Sed"}, {"number": "x"}, 7])
	config.save(perfil_path)
	assert_eq(Perfil.load_from(perfil_path).run_log.size(), 1)


func test_the_page_lists_the_last_seven() -> void:
	var perfil := Perfil.load_from(perfil_path)
	for i: int in 8:
		perfil.keep_run(i == 7, 3)
		perfil.log_run(3, 2, i == 7, "" if i == 7 else "Tiburón")
	var text: String = RecuerdosScreen.log_text(perfil)
	var lines: PackedStringArray = text.split("\n")
	assert_eq(lines[0], "Bitácora")
	assert_eq(lines.size(), 8, "the heading and 7 runs")
	assert_eq(lines[1], "8 · Llegaste en 2 días")
	assert_eq(lines[2], "7 · Isla 3, día 2 · Tiburón")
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
	summary.mile = 13
	summary.length_s = 755.6
	GameState.experiencia_level = 2
	summary.entries.append({"name": "Yo", "dead": true, "cause": &"reef_shark", "cause_label": "Tiburón de arrecife", "peer": 1})
	LibretaKeeper.of(shell.session).close_run(summary)
	var read := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(read.run_log.size(), 1)
	var entry: Dictionary = read.run_log[0]
	assert_almost_eq(float(entry["at"]), Time.get_unix_time_from_system(), 60.0, "la-bitacora-larga: when it ended")
	entry.erase("at")
	assert_eq(entry, {"number": 1, "islands": 2, "days": 3, "landed": false, "end": "Tiburón de arrecife", "died_of": "reef_shark", "run": read.run_key,
			"version": NetVersion.version(), "seed": RunDice.number_of(shell.session), "oficio": String(shell.session.body(1).background_id), "party": 1, "level": 2, "seconds": 755, "mile": 13})
	# la-bitacora-en-tu-idioma: played in Spanish, read in each language, and back.
	var shark := GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData
	assert_string_ends_with(RecuerdosScreen.log_text(read), " · " + shark.name_es)
	Habla.set_locale("en")
	assert_string_ends_with(RecuerdosScreen.log_text(read), " · " + shark.name_en)
	Habla.set_locale("es")
	assert_string_ends_with(RecuerdosScreen.log_text(read), " · " + shark.name_es)


func test_a_cause_that_is_no_creature_is_named_in_the_language_of_now() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keep_run(false, 1)
	# Played in English: the word it was written with is English.
	perfil.log_run(1, 1, false, "thirst", {"died_of": "thirst"})
	assert_string_ends_with(RecuerdosScreen.log_text(perfil), " · sed")
	Habla.set_locale("en")
	assert_string_ends_with(RecuerdosScreen.log_text(perfil), " · thirst")


func test_an_older_entry_and_a_creature_that_is_gone_keep_the_word_they_were_written_with() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.keep_run(false, 1)
	perfil.log_run(1, 1, false, "Reef shark")
	assert_string_ends_with(RecuerdosScreen.log_text(perfil), " · Reef shark", "written before the id was kept")
	perfil.keep_run(false, 1)
	perfil.log_run(1, 1, false, "Manatí", {"died_of": "manati_bravo"})
	assert_string_ends_with(RecuerdosScreen.log_text(perfil).split("\n")[1], " · Manatí", "no such creature any more")


func test_the_kept_run_says_which_game_wrote_it() -> void:
	var save := RunSave.new(perfil_path)
	assert_true(save.write({"state": {}}, {}, false))
	assert_eq(save.read().get("version"), NetVersion.version())
	save.forget()


# que-viaje-es: the run's number is kept beside its name.
func test_the_log_keeps_the_runs_number() -> void:
	var perfil := Perfil.new(UserTmp.path("test_la_bitacora_seed_perfil.cfg"))
	perfil.run_key = 11
	perfil.log_run(2, 3, false, "", {"seed": 4294967295})
	assert_true(perfil.save())
	var kept := Perfil.load_from(perfil.path)
	assert_eq(kept.run_log[0]["run"], 11)
	assert_eq(kept.run_log[0]["seed"], 4294967295)
	for end: String in SafeConfig.ALL_ENDS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil.path + end))
