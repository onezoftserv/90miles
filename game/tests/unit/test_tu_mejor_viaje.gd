extends GutTest
## tu-mejor-viaje: a landing after the first has something to be measured against: the first with people picked up
## on the cays, the shortest trip so far, or the one to beat; and a group's lobby counts how often it has made it.
## With exactly 1 player, offline, but for the group's line.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_tu_mejor_viaje.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _landing(seconds: float, before: int) -> RunSummary:
	var made := RunSummary.new()
	made.mile = Journey.total_miles()
	made.best_mile_before = Journey.total_miles()
	made.landed = true
	made.ending = true
	made.length_s = seconds
	made.best_trip_before_s = before
	return made


# One more run in `perfil`'s log.
func _log(perfil: Perfil, landed: bool, seconds: int, cause: String = "", more: Dictionary = {}) -> void:
	perfil.keep_run(landed, 6)
	perfil.log_run(6, 4, landed, cause, {"seconds": seconds}.merged(more))


func test_the_words_of_a_landing() -> void:
	assert_eq(JourneyStrip.words_for(_landing(2554.0, 0)), "Milla 90 de 90. Se acabó el mar.", "the first is only that")
	assert_eq(JourneyStrip.words_for(_landing(1808.0, 1960)), "Milla 90 de 90. ¡Tu viaje más rápido! Antes: 32:40.")
	assert_eq(JourneyStrip.words_for(_landing(2155.0, 1631)), "Milla 90 de 90. Tu viaje más rápido sigue siendo el de 27:11.")
	assert_eq(JourneyStrip.words_for(_landing(1631.0, 1631)), "Milla 90 de 90. Tu viaje más rápido sigue siendo el de 27:11.", "the same is no record")
	# "Duración" shows whole seconds gone by, and so does everything it is compared with.
	assert_eq(JourneyStrip.words_for(_landing(1630.7, 1631)), "Milla 90 de 90. ¡Tu viaje más rápido! Antes: 27:11.")
	assert_eq(JourneyStrip.words_for(_landing(1631.7, 1631)), "Milla 90 de 90. Tu viaje más rápido sigue siendo el de 27:11.")
	var with_people := _landing(1808.0, 1960)
	with_people.first_with_people = true
	assert_eq(JourneyStrip.words_for(with_people), "Milla 90 de 90. ¡Primera vez con gente de los cayos!", "people before the clock")
	var dead := _landing(1808.0, 1960)
	dead.ending = false
	assert_eq(JourneyStrip.words_for(dead), "Milla 90 de 90. Tu gente llegó. Que te guarden café.")
	assert_false(JourneyStrip.is_shortest(dead))
	Habla.set_locale("en")
	assert_eq(JourneyStrip.words_for(_landing(1808.0, 1960)), "Mile 90 of 90. Your fastest run to la Yuma! Before: 32:40.")


func test_solo_the_shortest_trip_is_one_the_player_lived_to_the_end() -> void:
	var perfil := Perfil.load_from(perfil_path)
	assert_eq(perfil.best_trip_s(), 0)
	_log(perfil, false, 300, "sed")
	_log(perfil, true, 900, "sed")
	_log(perfil, true, 1000, "", {Perfil.LOG_CUT: true})
	_log(perfil, true, 0)
	assert_eq(perfil.best_trip_s(), 0, "lost, dead on the way, cut short, or no time kept")
	_log(perfil, true, 2554)
	_log(perfil, true, 1960)
	_log(perfil, true, 2121)
	assert_eq(perfil.best_trip_s(), 1960)
	perfil.save()
	assert_eq(Perfil.load_from(perfil_path).best_trip_s(), 1960)


func test_solo_people_landed_with_are_known_from_the_counts() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.add_count("landed_as_pescador")
	assert_false(perfil.has_landed_with_people())
	perfil.add_count(Perfil.NPC_LANDED_COUNT % "papo")
	assert_true(perfil.has_landed_with_people())


## The longest words stay in one row over the strip, in both languages and with the longest raft's name.
func test_the_words_fit_over_the_strip() -> void:
	var longest: String = ""
	for ware: RaftWare in LaBalsa.wares().names:
		longest = ware.name_es if ware.name_es.length() > longest.length() else longest
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var made := _landing(3605.0, 5999)
		made.raft_name = longest + " II"
		made.entries = [{"name": "Yuni", "dead": false, "line": "Ya.", "line_id": &"", "peer": 1, "route_id": &"raft"}] as Array[Dictionary]
		var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
		add_child_autofree(screen)
		screen.show_summary(made, "Otra vez", 1)
		await wait_process_frames(2)
		assert_eq(screen.strip.words.get_line_count(), 1, screen.strip.words.text)
		assert_true(screen.strip.shortest)
		screen.queue_free()


## A run of the game itself, landed twice: the second is measured against the first.
func test_solo_the_second_landing_of_a_run_of_the_game() -> void:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var perfil := Perfil.load_from(perfil_path)
	_log(perfil, true, 2554)
	perfil.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	await wait_process_frames(1)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	shell.travel.landed = true
	var made := RunSummary.new()
	made.mile = Journey.total_miles()
	made.length_s = 1960.7
	made.companions_saved = 1
	made.companion_fates = {&"papo": EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int]
	LibretaKeeper.of(shell.session).close_run(made)
	assert_eq(made.best_trip_before_s, 2554)
	assert_true(made.first_with_people)
	assert_string_ends_with(JourneyStrip.words_for(made), "¡Primera vez con gente de los cayos!")
	perfil = Perfil.load_from(perfil_path)
	assert_eq(perfil.best_trip_s(), 1960, "and the next one is measured against this")
	assert_true(perfil.has_landed_with_people())


func test_the_groups_lobby_counts_its_landings() -> void:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.rematch = true
	lobby.show_party(5, Journey.total_miles(), 1)
	assert_eq(lobby.rematch_line.text, "Viaje 5 de este grupo, que ya sabe llegar.")
	lobby.show_party(6, Journey.total_miles(), 2)
	assert_eq(lobby.rematch_line.text, "Viaje 6 de este grupo. Ya llegaron 2 veces.")
	Habla.set_locale("en")
	lobby.show_party(6, Journey.total_miles(), 2)
	assert_eq(lobby.rematch_line.text, "Run 6 for this party. They've made it 2 times.")
