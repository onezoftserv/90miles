extends GutTest
## crossing "What lies on the course is called" (piedra-al-frente), with exactly 1 player, offline: a rock
## the raft runs into is called as it shows, with the way to paddle, until letting go of the paddle is
## safe; one that passes wide is not; the reef line's two rocks send the raft through the gap; a rock
## that hit says so; and the paddle is the first job a pair of free hands hears of.

const K := CrossingBeat.Kind
const EAST: int = CrossingSteer.EAST
const WEST: int = CrossingSteer.WEST

var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	CrossingJobs.learned.clear()


func after_each() -> void:
	WeatherManager.stop()
	CrossingJobs.learned.clear()


func _sea(beats: Array[RefCounted], route: StringName = &"raft") -> Crossing:
	var crossing := CrossingRig.make(self, route, 1, 100.0, 90.0, beats)
	(crossing.get_node(^"Hud") as CrossingHud).local_peer = 1
	return crossing


# Runs `seconds` with the HUD drawn every tenth, and returns its line.
func _line_after(crossing: Crossing, seconds: float) -> String:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	for i: int in roundi(seconds * 10.0):
		CrossingRig.run(crossing, 0.1)
		hud._process(0.0)
	return hud.current_line("es")


func test_solo_a_rock_on_the_course_is_called_until_the_raft_is_clear() -> void:
	var crossing := _sea([CrossingBeat.create(20.0, K.ROCK, -1)])
	assert_ne(_line_after(crossing, 14.8), text.rock_go_east[0], "not on the sea yet")
	assert_eq(_line_after(crossing, 0.4), text.rock_go_east[0], "as it shows: a tile west, so round it by the right")
	assert_eq(_line_after(crossing, 1.0), text.rock_go_east[0], "for as long as it is on the course")
	crossing.steer.position = 2.5
	assert_eq(_line_after(crossing, 0.1), text.rock_go_east[0], "clear now, but the current would bring them back")
	crossing.steer.position = 4.5
	assert_ne(_line_after(crossing, 0.1), text.rock_go_east[0], "safe to let go")


func test_solo_what_passes_wide_is_not_called() -> void:
	var crossing := _sea([CrossingBeat.create(20.0, K.ROCK, 4), CrossingBeat.create(30.0, K.DEBRIS, 1)])
	for i: int in 50:
		assert_false(_line_after(crossing, 0.4).begins_with("¡Piedra"), "it goes by")
	assert_eq(_line_after(crossing, 6.0), text.debris_go_west[0], "the debris is on the course")


func test_the_way_round_counts_what_comes_with_it() -> void:
	var line := _sea([CrossingBeat.create(20.0, K.ROCK, 1), CrossingBeat.create(20.0, K.ROCK, -3)])
	var first := line.plan.events[0] as CrossingBeat
	assert_eq(CrossingCourse.way_round(line, first), EAST, "west there is the other rock")
	var edge := _sea([CrossingBeat.create(20.0, K.ROCK, 4)])
	edge.steer.position = 5.0
	assert_eq(CrossingCourse.way_round(edge, edge.plan.events[0] as CrossingBeat), WEST, "east the raft goes no farther")


func test_solo_a_rock_that_hit_says_so() -> void:
	var crossing := _sea([CrossingBeat.create(6.0, K.ROCK, 0)])
	assert_eq(_line_after(crossing, 6.3), text.rock_struck[0])
	assert_ne(_line_after(crossing, text.line_s), text.rock_struck[0], "for as long as a line")


func test_solo_dodged_it_says_nothing() -> void:
	var crossing := _sea([CrossingBeat.create(6.0, K.ROCK, 0)])
	_line_after(crossing, 5.5)
	crossing.steer.position = 5.0
	assert_ne(_line_after(crossing, 0.8), text.rock_struck[0])


func test_solo_a_swimmer_is_told_nothing_of_paddles() -> void:
	var crossing := _sea([CrossingBeat.create(12.0, K.ROCK, 0)], &"dolphins")
	for i: int in 13:
		var line: String = _line_after(crossing, 1.0)
		assert_false([text.rock_go_east[0], text.rock_go_west[0], text.rock_struck[0], text.job_paddle[0]].has(line), "no paddle to take: %s" % line)


func test_solo_the_paddle_is_the_first_job() -> void:
	var crossing := _sea([])
	assert_eq(_line_after(crossing, text.job_quiet_s + 1.0), text.job_paddle[0])


func test_solo_whoever_has_paddled_is_not_told() -> void:
	var crossing := _sea([])
	var body := crossing.body_of(1)
	body.global_position = crossing.deck_center() + Vector2(Crossing.DECK_TILES.x * Crossing.TILE_PX * 0.5 - Crossing.PADDLE_INSET_PX, 0.0)
	body.intent.interact_held = true
	assert_true(crossing.is_at_paddle(1))
	(crossing.get_node(^"Hud") as CrossingHud).jobs.step(crossing, 1, true, 0.1)
	assert_true(CrossingJobs.learned.has(CrossingJobs.Job.PADDLE))
