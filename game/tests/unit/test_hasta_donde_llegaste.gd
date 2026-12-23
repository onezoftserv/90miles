extends GutTest
## hasta-donde-llegaste: the run summary says how far of the 90 miles the run got, against the best run of
## this install before it, in words and on a strip a little raft sails; the profile keeps the furthest mile.
## With exactly 1 player, offline; every profile is a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")

var settings_path: String = UserTmp.path("test_hasta_donde_settings.cfg")
var perfil_path: String = UserTmp.path("test_hasta_donde_perfil.cfg")
var _flashes: bool = false


func before_each() -> void:
	_flashes = HurtCues.reduce_flashes
	_forget()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	HurtCues.reduce_flashes = _flashes
	get_tree().paused = false
	GameState.experiencia_level = 0
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run(mile: int, before: int, stayed: bool = false) -> RunSummary:
	var made := RunSummary.new()
	made.mile = mile
	made.best_mile_before = before
	made.stayed = stayed
	return made


func _words(mile: int, before: int, stayed: bool = false) -> String:
	return JourneyStrip.words_for(_run(mile, before, stayed))


func _shell() -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	await wait_process_frames(1)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	return shell


func test_the_words_weigh_the_run_against_the_best_before_it() -> void:
	assert_eq(_words(20, 0), "Milla 20 de 90. Primera marca: ya hay a quién ganarle.")
	assert_eq(_words(52, 35), "Milla 52 de 90. ¡Más lejos que nunca! Antes: 35.")
	assert_eq(_words(35, 35), "Milla 35 de 90. Igualito que tu mejor viaje.")
	assert_eq(_words(34, 35), "Milla 34 de 90. Te faltó una pa' tu marca.")
	assert_eq(_words(28, 35), "Milla 28 de 90. Te faltaron 7 pa' tu marca.")
	assert_eq(_words(6, 35), "Milla 6 de 90. Tu marca: 35.")
	assert_eq(_words(6, 90), "Milla 6 de 90. Tu marca: la otra orilla.")
	assert_eq(_words(84, 35), "Milla 84 de 90. ¡A 6 millas de la Yuma!")
	assert_eq(_words(89, 90), "Milla 89 de 90. ¡A una milla de la Yuma!")
	assert_eq(_words(90, 35), "Milla 90 de 90. Se acabó el mar.")
	assert_eq(_words(52, 35, true), "Milla 52 de 90. Y aquí se está de lo más bien.")
	assert_eq(_words(-1, 35), "", "a summary made by hand tells no mile")
	var without := _run(90, 35)
	without.landed = true
	assert_eq(JourneyStrip.words_for(without), "Milla 90 de 90. Tu gente llegó. Que te guarden café.", "dead before the landing")
	without.ending = true
	assert_eq(JourneyStrip.words_for(without), "Milla 90 de 90. Se acabó el mar.")


func test_the_words_have_their_english() -> void:
	var before: String = Habla.locale
	Habla.set_locale("en")
	assert_eq(_words(52, 35), "Mile 52 of 90. Farther than ever! Before: 35.")
	assert_eq(_words(84, 35), "Mile 84 of 90. 6 miles from la Yuma!")
	Habla.set_locale(before)


func test_the_raft_sails_to_the_mile_and_takes_the_flag_along() -> void:
	HurtCues.reduce_flashes = false
	var strip := JourneyStrip.new()
	add_child_autofree(strip)
	strip.set_process(false)
	strip.show_run(_run(52, 35))
	assert_eq(strip.shown_mile, 0.0)
	assert_eq(strip.flag_mile(), 35.0, "the flag waits at the best run")
	strip.step(JourneyStrip.SAIL_S * 20.0 / 90.0)
	assert_almost_eq(strip.shown_mile, 20.0, 0.01)
	assert_eq(strip.flag_mile(), 35.0)
	strip.step(JourneyStrip.SAIL_S)
	assert_true(strip.arrived())
	assert_eq(strip.shown_mile, 52.0, "never past the run's mile")
	assert_eq(strip.flag_mile(), 52.0, "the record's flag stands there now")
	strip.show_run(_run(20, 35))
	strip.step(JourneyStrip.SAIL_S)
	assert_eq(strip.flag_mile(), 35.0, "a shorter run leaves it where it was")


func test_with_less_flashing_the_raft_is_there_at_once() -> void:
	HurtCues.reduce_flashes = true
	var strip := JourneyStrip.new()
	add_child_autofree(strip)
	strip.set_process(false)
	strip.show_run(_run(52, 0))
	strip.step(0.016)
	assert_true(strip.arrived())


func test_a_summary_that_tells_no_mile_shows_no_strip() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(RunSummary.new())
	assert_false(screen.strip.visible)
	screen.show_summary(_run(20, 0))
	assert_true(screen.strip.visible)
	assert_eq(screen.strip.get_index(), screen.heading.get_index() + 2, "right under the heading and its line")


func test_the_profile_keeps_the_furthest_mile() -> void:
	var perfil := Perfil.load_from(perfil_path)
	assert_eq(perfil.best_mile, 0)
	assert_eq(perfil.keep_mile(28), 0)
	perfil.keep_run(false, 3)
	assert_eq(perfil.keep_mile(20), 28, "the best before it")
	assert_eq(perfil.keep_mile(-1), 28, "a run that tells none changes nothing")
	assert_eq(Perfil.load_from(perfil_path).best_mile, 28)


func test_a_profile_from_before_the_miles_reads_them_from_its_islands() -> void:
	Perfil.load_from(perfil_path).keep_run(false, 4)
	_forget_miles()
	assert_eq(Perfil.load_from(perfil_path).best_mile, Journey.mile_at(4))
	Perfil.load_from(perfil_path).keep_run(true, 6)
	_forget_miles()
	assert_eq(Perfil.load_from(perfil_path).best_mile, Journey.total_miles(), "it has landed")


# The profile as an older build wrote it.
func _forget_miles() -> void:
	var file := ConfigFile.new()
	assert_eq(file.load(perfil_path), OK)
	file.erase_section_key(Perfil.EXPERIENCIA_SECTION, "best_mile")
	file.save(perfil_path)


func test_two_windows_keep_the_further_mile() -> void:
	var mine := Perfil.load_from(perfil_path)
	mine.keep_run(false, 1)
	var other := Perfil.load_from(perfil_path)
	other.keep_mile(52)
	other.keep_run(false, 4)
	mine.keep_mile(35)
	mine.keep_run(false, 3)
	assert_eq(Perfil.load_from(perfil_path).best_mile, 52)


## Through the shell: a lone player dies on the first island, then again further out.
func test_solo_the_summary_shows_the_mile_and_the_next_run_beats_it() -> void:
	var shell: GameShell = await _shell()
	shell.session.body(1).meters._die(&"thirst")
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 5.0)
	var summary := shell.screen as SummaryScreen
	assert_eq(summary.summary.mile, Journey.mile_at(1))
	assert_eq(summary.summary.best_mile_before, 0)
	summary.shown_at_s = -100.0
	summary.restart_button.pressed.emit()
	await wait_process_frames(4)
	assert_eq(shell.flow, GameShell.Flow.RUN)
	shell.travel.islands_reached = 3
	shell.session.body(1).meters._die(&"thirst")
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 5.0)
	summary = shell.screen as SummaryScreen
	assert_eq(summary.summary.mile, Journey.mile_at(3))
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).best_mile, Journey.mile_at(3))


## Through the shell: a lone player drowns halfway through the first crossing, and the miles sailed count.
func test_solo_a_death_at_sea_counts_the_miles_sailed() -> void:
	var shell: GameShell = await _shell()
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	var riders: Array[int] = [1]
	routes.route_started.emit(&"raft", riders)
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	crossing.set_physics_process(false)
	crossing.elapsed_s = crossing.plan.length_s * 0.5
	shell.session.body(1).meters._die(&"drowning")
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 5.0)
	var made: RunSummary = (shell.screen as SummaryScreen).summary
	assert_eq(made.islands_reached, 1)
	assert_eq(made.mile, Journey.mile_between(1, 0.5), "past the first island, short of the second")
	assert_gt(made.mile, Journey.mile_at(1))
