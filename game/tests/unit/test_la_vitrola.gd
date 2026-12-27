extends GutTest
## la-vitrola (specs/audio "A tune at a time, with quiet between", "Whose turn it is"): the tuning file, and the
## turns in AudioManager, with no session. The run itself is test_la_vitrola_solo.gd.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")

var tuning: VitrolaTuning
var out: Node


func before_each() -> void:
	tuning = load(VitrolaTuning.STANDARD_PATH) as VitrolaTuning
	out = MANAGER_SCRIPT.new()
	add_child_autofree(out)


func _settle(seconds: float = 8.0) -> void:
	for i: int in roundi(seconds * 4.0):
		out.step_loops(0.25)


func _heard() -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in [&"tune_reef", &"radio_faena", &"song_son", &"music_patrol", &"music_danger", &"music_boss", &"sea"]:
		if out.loop_playing(id) and out._loop_level.get(id, 0.0) > 0.0:
			found.append(id)
	return found


func test_the_standard_file_is_sound() -> void:
	assert_eq(tuning.problems(out.bank), PackedStringArray())


func test_every_kind_of_island_has_a_tune_no_other_has() -> void:
	var seen: Dictionary[StringName, int] = {}
	for family: int in DataEnums.ChainFamily.values():
		var pool: Array[StringName] = tuning.island_pool(family)
		var own: StringName = pool[0]
		assert_false(tuning.anywhere.has(own), "%s starts with its own" % DataEnums.ChainFamily.find_key(family))
		assert_false(seen.has(own), "%s is one kind's own" % own)
		seen[own] = family
		assert_gt(pool.size(), 2, "and it has others to go on with")


func test_a_bad_table_is_named() -> void:
	var bad := VitrolaTuning.new()
	bad.anywhere = [&"no_such_tune", &"sea"]
	bad.day_rest_s = Vector2(10.0, 5.0)
	bad.first_rest_s = -1.0
	var problems: String = "\n".join(bad.problems(out.bank))
	assert_string_contains(problems, "no_such_tune is not a loop")
	assert_string_contains(problems, "sea has no turn")
	assert_string_contains(problems, "a rest must be above 0")
	assert_string_contains(problems, "first_rest_s")


func test_every_music_of_a_run_has_a_turn_and_no_other_sound_does() -> void:
	var shell_music: Array[StringName] = [&"music_title", &"landing_tune", &"lost_tune", out.bank.lost_music]
	shell_music.append(&"sample_music")  # los-menus-contestan: the note a volume slider answers with, not a tune
	shell_music.append(out.bank.lobby_music)  # 2026-12-27, change con-otra-melodia: the lobby has a loop of its own, and it is no run's
	for ending: int in DataEnums.Ending.size():
		shell_music.append(out.bank.ending_theme(ending))
	for entry: SoundData in out.bank.entries:
		var plays_in_a_run: bool = entry.bus == SoundData.Bus.MUSIC and not shell_music.has(entry.id)
		assert_eq(entry.turn > 0, plays_in_a_run, "%s's turn" % entry.id)


func test_only_the_highest_turn_is_heard() -> void:
	var order: Array[StringName] = [&"radio_faena", &"tune_reef", &"song_son", &"music_patrol", &"music_danger", &"music_boss"]
	out.set_loop_level(&"sea", 0.5)
	for id: StringName in order:
		out.set_loop_level(id, 1.0)
		_settle()
		var expected: Array[StringName] = [id, &"sea"]
		assert_eq(_heard(), expected, "%s takes the turn, and the sea takes no part" % id)
	order.reverse()
	for i: int in order.size() - 1:
		out.set_loop_level(order[i], 0.0)
		_settle()
		var expected: Array[StringName] = [order[i + 1], &"sea"]
		assert_eq(_heard(), expected, "%s gives it back" % order[i])


func test_a_score_that_waits_stops_where_it_was() -> void:
	out.set_loop_level(&"radio_faena", 1.0)
	_settle()
	out.set_loop_level(&"music_danger", 1.0)
	assert_true(out.turn_taken(&"radio_faena"))
	assert_false(out.turn_taken(&"music_danger"))
	assert_false(out.turn_taken(&"sea"), "a bed takes no part")
	_settle()
	assert_true(out._loops[&"radio_faena"].stream_paused)
	assert_eq(out.loop_target(&"radio_faena"), 1.0, "what was asked for stands")
	out.set_loop_level(&"music_danger", 0.0)
	_settle()
	assert_false(out._loops[&"radio_faena"].stream_paused)
	assert_true(out.loop_playing(&"radio_faena"))


func test_a_radio_heard_from_far_off_silences_nobody() -> void:
	out.set_loop_level(&"tune_reef", 1.0)
	out.set_loop_level(&"fiesta", out.bank.turn_level * 0.5)
	assert_false(out.turn_taken(&"tune_reef"))
	out.set_loop_level(&"fiesta", out.bank.turn_level)
	assert_true(out.turn_taken(&"tune_reef"))
	out.stop_run_loops()
	assert_false(out.turn_taken(&"tune_reef"), "a run that ended leaves nobody's turn behind")


# --- el-sueno-no-corre-la-musica: the ear's clock ---


func test_the_ears_clock_does_not_run_with_the_world() -> void:
	assert_almost_eq(EarClock.at_rate(0.6, 6.0), 0.1, 0.0001, "a sixth of the world's frame, at rest")
	assert_almost_eq(EarClock.at_rate(0.1, 1.0), 0.1, 0.0001)
	assert_almost_eq(EarClock.at_rate(0.1, 0.0), 0.1, 0.0001, "a stopped world divides nothing by nothing")


func test_whoever_times_a_sound_asks_the_ears_clock() -> void:
	const FOLDER := "res://scripts/audio"
	var asked: int = 0
	var paths: Array[String] = ["res://scripts/autoload/audio_manager.gd"]
	for file: String in DirAccess.get_files_at(FOLDER):
		if file.ends_with(".gd"):
			paths.append(FOLDER.path_join(file))
	for path: String in paths:
		var code: String = FileAccess.get_file_as_string(path)
		if code.contains("func _process(delta"):
			asked += 1
			assert_true(code.contains("EarClock.s(delta)"), "%s times what is heard by the world's clock" % path)
	assert_gt(asked, 7)
