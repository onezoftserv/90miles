extends GutTest
## el-que-vuelve (survival-meters "Back once"; coop-networking "A dead friend comes back once"): the
## rules without a network, and a run of exactly one player, offline, where nobody comes back.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")


func _meters() -> SurvivalMeters:
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	return meters


func test_back_once_with_nothing_left_of_the_death() -> void:
	var meters := _meters()
	assert_false(meters.come_back(30.0, 50.0), "the living do not come back")
	meters.set_status(DataEnums.Status.BLEEDING, true)
	meters.heat = 100.0
	meters.luto_marks = PackedInt32Array([1])
	meters.morale_ceiling = 85.0
	meters.health = 0.0
	meters._die(&"reef_shark")
	assert_true(meters.come_back(30.0, 50.0))
	assert_false(meters.dead)
	assert_false(meters.downed)
	assert_eq(meters.death_cause, &"")
	assert_eq(meters.status_flags, 0)
	assert_eq(meters.heat, 0.0)
	assert_eq([meters.health, meters.thirst, meters.hunger, meters.energy, meters.morale], [30.0, 50.0, 50.0, 50.0, 50.0])
	assert_eq(meters.morale_ceiling, 100.0)
	watch_signals(meters)
	meters._die(&"thirst")
	assert_signal_emitted(meters, "died", "the second death is a death like any")
	assert_false(meters.come_back(30.0, 50.0), "and the last")
	assert_true(meters.dead)


func test_only_the_deaths_of_this_island_are_put_down() -> void:
	var meters := _meters()
	var tuning := DueloTuning.new()
	tuning.ceiling_drop = 15.0
	tuning.max_drop = 45.0
	meters.luto_marks = PackedInt32Array([1, 3, 3])
	assert_true(Luto.put_down(meters, 1, 3, tuning))
	assert_eq(meters.luto_marks, PackedInt32Array([1, 3]))
	assert_true(Luto.put_down(meters, 5, 3, tuning))
	assert_eq(meters.luto_marks, PackedInt32Array([1]))
	assert_false(Luto.put_down(meters, 1, 3, tuning))


func test_a_second_death_is_mourned_again() -> void:
	var lines := DeathLines.from_dialogue(load("res://resources/dialogue/libreta_lines.tres") as DialogueData)
	var libreta := Libreta.open(0, 0, lines)
	var mourning: Array[String] = []
	for line: DialogueLineData in lines.pool(Libreta.MOURNING):
		mourning.append(line.text_es)
	var read: Array[bool] = []
	for deaths: int in [1, 0, 1]:
		read.append(mourning.has(libreta.write_arrival(read.size() + 2, 1, {"deaths": deaths})["es"]))
	assert_eq(read, [true, false, true] as Array[bool])


func test_a_lone_player_stays_dead() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	add_child_autofree(shell)
	shell.start_solo()
	await wait_process_frames(3)
	var body := shell.session.body(1)
	body.meters.solo = true
	body.meters._die(&"thirst")
	assert_eq(shell.travel.check(), IslandTravel.Outcome.OVER, "the run is over")
	await wait_process_frames(2)
	assert_true(body.meters.dead)
	assert_eq(body.meters.came_back, false)
