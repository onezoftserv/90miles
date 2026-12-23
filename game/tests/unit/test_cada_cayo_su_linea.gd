extends GutTest
## cada-cayo-su-linea (libreta "A line per island", "Lines that answer the run"): what one player offline writes
## the first time on a cay is about that cay, what is left to say of it comes next, and the worn raft and the
## night have more than two ways to be said.

const LINES_PATH: String = "res://resources/dialogue/libreta_lines.tres"
const REEF: String = "isle_reef_traps"
const HOLE: String = "isle_reef_traps.hoyo"
const COAST: StringName = &"coast_cay"
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_cada_cayo_su_linea_settings.cfg")
var _lines: DeathLines


func before_each() -> void:
	_lines = DeathLines.from_dialogue(load(LINES_PATH) as DialogueData)
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _book(read: PackedStringArray = [], slot: int = 0) -> Libreta:
	var made := Libreta.open(7, slot, _lines)
	made.read_before = read
	return made


func _write(read: PackedStringArray, isle: String, more: Dictionary = {}) -> String:
	var facts: Dictionary = {"isle": isle}
	facts.merge(more)
	return String(_book(read).write_arrival(3, 1, facts)["id"])


func test_the_first_time_on_a_cay_is_about_that_cay() -> void:
	assert_eq(_write([], REEF), "libreta_isle_reef_traps_1")
	assert_eq(_write([], HOLE), "libreta_isle_reef_traps_hoyo_1", "the same cay with another face is another cay")
	assert_eq(_write([], REEF, {"worn": true, "night": true}), "libreta_isle_reef_traps_1", "before the raft and the night")
	assert_eq(_write(["libreta_isle_reef_traps_1"], HOLE, {"worn": true}), "libreta_isle_reef_traps_hoyo_1")


func test_a_cay_met_before_leaves_room_for_the_raft_and_the_night() -> void:
	var read: PackedStringArray = ["libreta_isle_reef_traps_1"]
	assert_true(_write(read, REEF, {"worn": true}).begins_with("libreta_worn_"))
	assert_true(_write(read, REEF, {"night": true}).begins_with("libreta_night_"))
	assert_eq(_write(read, REEF), "libreta_isle_reef_traps_2", "what is left to say of the cay")


func test_a_cay_said_to_the_end_reads_the_stops_lines_and_then_starts_over() -> void:
	var read: PackedStringArray = ["libreta_isle_reef_traps_1", "libreta_isle_reef_traps_2", "libreta_isle_reef_traps_3"]
	for time: int in _lines.count(&"stop_3"):
		var id: String = _write(read, REEF)
		assert_true(id.begins_with("libreta_stop_3_"), id)
		assert_false(read.has(id), "%s was not read before" % id)
		read.append(id)
	assert_eq(_write(read, REEF), "libreta_isle_reef_traps_1", "the one read longest ago")


func test_a_place_with_no_lines_of_its_own_reads_the_stops() -> void:
	for isle: String in ["", "isle_nowhere"]:
		assert_true(_write([], isle).begins_with("libreta_stop_3_"), isle)


func test_a_loss_still_comes_first() -> void:
	assert_true(_write([], REEF, {"deaths": 1}).begins_with("libreta_mourning_"))


func test_two_players_on_the_same_cay_write_different_lines() -> void:
	var facts: Dictionary = {"isle": REEF}
	assert_ne(_book([], 0).write_arrival(3, 1, facts)["id"], _book([], 1).write_arrival(3, 1, facts)["id"])


func test_every_cay_a_run_writes_about_has_two_lines() -> void:
	for sight: Sight in LoVisto.isles():
		if Journey.pool(1).has(sight.isle):
			continue
		assert_gte(_lines.count(StringName(sight.keys[0])), 2, sight.name)


func test_the_raft_and_the_night_are_said_in_eight_ways() -> void:
	assert_gte(_lines.count(Libreta.WORN), 8)
	assert_gte(_lines.count(Libreta.NIGHT), 8)


func test_the_profile_remembers_every_line_that_takes_turns() -> void:
	var turning: int = 0
	for state: DialogueStateData in (load(LINES_PATH) as DialogueData).states:
		if not [Libreta.PROMISE, Libreta.PROMISE_KEPT, Libreta.PROMISE_OWED, Libreta.CAPTURED, Libreta.CAPTURED_US, Libreta.LANDED_AGAIN, Libreta.LANDED_OFTEN, Libreta.LEFT_NOTE, Libreta.LEFT_DEFAULT].has(state.state):
			turning += state.lines.size()
	assert_lte(turning, Perfil.MAX_READ, "or a line would come back before its turn")


# The whole shell with exactly 1 player, offline: two runs to the same cay.
func test_two_runs_to_the_coast_cay_write_two_lines_about_it() -> void:
	var written: PackedStringArray = []
	for run: int in 2:
		var shell := _shell()
		var keeper := LibretaKeeper.of(shell.session)
		shell.travel.travel(COAST)
		await wait_process_frames(2)
		var id := String(keeper.book().entries[0]["id"])
		assert_true(_lines.pool(StringName(LoVisto.key_of(shell.island.layout))).any(func(line: DialogueLineData) -> bool: return String(line.id) == id), "%s is about the cay the player is on" % id)
		assert_false(written.has(id), "another one than the run before")
		written.append(id)
		_die(shell.session.body(1))
		await wait_process_frames(2)
		shell.back_to_title()
		shell.free()
	assert_eq(written.size(), 2)


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _die(body: PlayerBody) -> void:
	body.meters.solo = true
	body.meters.thirst = 0.0
	body.meters.health = 2.0
	body.meters.tick(1.0, MeterContext.new())
	body.meters.tick(12.0, MeterContext.new())
