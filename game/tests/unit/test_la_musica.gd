extends GutTest
## la-musica: the music as data (specs/la-musica "Music is data in the sound bank", "The shell's
## music outlives a run", "Each ending has its theme"). The checks read what AudioManager was asked
## for, never an audio device. The solo run through the shell is in test_la_musica_solo.gd.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const MUSIC_IDS: Array[StringName] = [&"song_son", &"song_guaguanco", &"song_bolero", &"ending_todos", &"ending_llegada", &"ending_solo", &"ending_devuelto", &"ending_nino", &"ending_quedaron", &"ending_lost", &"music_title"]

var bank: SoundBank


func before_each() -> void:
	bank = load(SoundBank.STANDARD_PATH) as SoundBank
	AudioManager.stop_loops()


func after_each() -> void:
	AudioManager.stop_loops()


func test_every_piece_is_a_looping_bank_entry() -> void:
	for id: StringName in MUSIC_IDS:
		var entry: SoundData = bank.entry(id)
		assert_not_null(entry, "%s is in the bank" % id)
		if entry != null:
			assert_true(entry.loop, "%s loops" % id)
			assert_eq(entry.bus, SoundData.Bus.MUSIC, "%s is on the music bus" % id)


func test_each_song_names_its_own_loop() -> void:
	var tuning := SaborTuning.standard()
	var loops: Array[StringName] = SaborMusic.song_loops(tuning)
	assert_eq(loops, [&"song_son", &"song_guaguanco", &"song_bolero"] as Array[StringName], "son, guaguancó, bolero")
	for id: StringName in loops:
		assert_not_null(bank.entry(id), "%s is in the bank" % id)
	assert_eq(SaborMusic.song_loops(null), [] as Array[StringName])


func test_each_ending_has_a_theme_and_a_lost_run_has_one_too() -> void:
	assert_eq(bank.ending_theme(DataEnums.Ending.TODOS), &"ending_todos")
	assert_eq(bank.ending_theme(DataEnums.Ending.LOS_QUE_LLEGAMOS), &"ending_llegada")
	assert_eq(bank.ending_theme(DataEnums.Ending.SOLO), &"ending_solo")
	assert_eq(bank.ending_theme(DataEnums.Ending.DEVUELTO), &"ending_devuelto")
	assert_eq(bank.ending_theme(DataEnums.Ending.EL_NINO), &"ending_nino")
	assert_eq(bank.ending_theme(DataEnums.Ending.SE_QUEDARON), &"ending_quedaron")
	assert_eq(bank.lost_music, &"ending_lost")
	assert_eq(bank.ending_theme(-1), bank.lost_music, "no ending: the lost theme")
	assert_eq(bank.ending_theme(99), bank.lost_music)
	for ending: int in DataEnums.Ending.size():
		assert_not_null(bank.entry(bank.ending_theme(ending)), "ending %d's theme is in the bank" % ending)


func test_the_shell_music_is_the_title_and_the_themes_once_each() -> void:
	var shell: Array[StringName] = bank.shell_music()
	assert_true(shell.has(bank.title_music))
	for id: StringName in [&"ending_llegada", &"ending_solo", &"ending_devuelto"]:
		assert_true(shell.has(id), "%s belongs to the shell" % id)
	assert_false(shell.has(&"song_son"), "a song is a run's")
	var seen: Dictionary = {}
	for id: StringName in shell:
		assert_false(seen.has(id), "%s once" % id)
		seen[id] = true


func test_a_runs_end_stops_its_loops_and_keeps_the_shells() -> void:
	AudioManager.set_loop_level(&"night", 1.0)
	AudioManager.set_loop_level(&"song_son", 1.0)
	AudioManager.set_loop_level(&"ending_solo", 1.0)
	AudioManager.stop_run_loops()
	assert_false(AudioManager.loop_playing(&"night"), "the run's bed stops")
	assert_false(AudioManager.loop_playing(&"song_son"), "the Músico's song stops")
	assert_true(AudioManager.loop_playing(&"ending_solo"), "the ending's theme goes on")
	assert_eq(AudioManager.loop_target(&"ending_solo"), 1.0)


func test_the_summary_starts_its_endings_theme() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	var made := RunSummary.new()
	made.ending = true
	made.ending_id = DataEnums.Ending.SOLO
	screen.show_summary(made)
	assert_eq(AudioManager.loop_target(&"ending_solo"), 1.0, "the lone landing's theme")


# 2026-12-23, change a-tono: the lost theme comes after the falling tune. Before, it was asked for with the summary, and two
# bands played over each other for nearly seven seconds.
func test_a_lost_runs_summary_plays_the_lost_theme_after_its_tune() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(RunSummary.new())
	assert_eq(AudioManager.loop_target(bank.lost_music), 0.0)
	screen.tune_fell()
	screen._process(bank.entry(SummaryScreen.LOST_TUNE).stream.get_length() + 0.1)
	assert_eq(AudioManager.loop_target(bank.lost_music), 1.0)
