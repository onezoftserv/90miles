extends GutTest
## fe-en-la-orilla (crossing "False lights"): on the run's last crossing, for a stretch of it, the
## true shore's lights stand dead ahead and burn steady, and false ones stand off to one side and
## flicker for a player whose Ánimo is high or who is seeing things. A vessel paddled off the line
## toward the false ones runs its crossing slower until it is steered back. Every peer works it
## out alone. With exactly 1 player the choice is the same: hold the course and lose nothing.

const RAFT: StringName = &"raft"
const LENGTH_S: float = 100.0
const STEP_S: float = 0.1

var tuning: FeTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = FeTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _crossing(players: int, final: bool, length_s: float = LENGTH_S) -> Crossing:
	var crossing := CrossingRig.make(self, RAFT, players, 100.0, length_s)
	crossing.fe.set_final(final)
	return crossing


# Runs the crossing `seconds` with the vessel held `tiles` off the line (nobody paddles in these
# tests, so the current would bring it back).
func _run_at(crossing: Crossing, tiles: float, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		crossing.steer.position = tiles
		crossing.advance(STEP_S)
	crossing.steer.position = tiles


func _view(crossing: Crossing) -> FalseShoreView:
	return crossing.get_node(NodePath(FalseShoreView.NODE_NAME)) as FalseShoreView


# --- the data -------------------------------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	assert_gt(tuning.from_share, 0.0)
	assert_gt(tuning.until_share, tuning.from_share)
	assert_lt(tuning.until_share, 1.0, "the false lights are gone before the landing")
	assert_gt(tuning.off_course_pace, 0.0)
	assert_lt(tuning.off_course_pace, 1.0)
	var steering := CrossingTuning.standard()
	assert_lte(tuning.off_course_tiles, steering.max_offset_tiles, "the vessel can get that far off")
	assert_lte(tuning.false_lane_tiles, steering.max_offset_tiles)
	assert_gt(tuning.lights, 0)
	assert_gt(tuning.flicker_hz, 0.0)
	assert_false(tuning.notice("es").is_empty())
	assert_false(tuning.notice("en").is_empty())
	# The most a crossing can lose is bounded by the window itself.
	var window_s: float = (tuning.until_share - tuning.from_share) * steering.max_length_s
	assert_lt(window_s * (1.0 / tuning.off_course_pace - 1.0), 45.0, "following them all the way costs under 45 s")


# --- when and for whom ----------------------------------------------------------------------------

func test_only_the_last_crossing_has_lights() -> void:
	var crossing := _crossing(1, false)
	_run_at(crossing, 0.0, LENGTH_S * tuning.from_share + 5.0)
	assert_false(crossing.fe.true_shown(crossing))
	assert_false(crossing.fe.false_shown(crossing))
	crossing.steer.position = float(crossing.fe.side(crossing)) * tuning.off_course_tiles
	assert_eq(crossing.fe.pace(crossing), 1.0, "and nothing to lose")
	assert_false(_view(crossing).shows_true())


func test_a_session_with_no_island_keeper_has_no_last_crossing() -> void:
	var crossing := CrossingRig.make(self, RAFT, 1, 100.0, LENGTH_S)
	assert_false(crossing.fe.is_final(crossing))


func test_the_lights_show_in_their_window_of_the_last_crossing() -> void:
	var crossing := _crossing(1, true)
	var window: Vector2 = crossing.fe.window(crossing)
	assert_almost_eq(window.x, LENGTH_S * tuning.from_share, 0.001)
	assert_almost_eq(window.y, LENGTH_S * tuning.until_share, 0.001)
	_run_at(crossing, 0.0, window.x - 1.0)
	assert_false(crossing.fe.true_shown(crossing), "not yet")
	_run_at(crossing, 0.0, 2.0)
	assert_true(crossing.fe.true_shown(crossing))
	assert_true(crossing.fe.false_shown(crossing))
	_run_at(crossing, 0.0, window.y - window.x)
	assert_true(crossing.fe.true_shown(crossing), "the true shore stays to the end")
	assert_false(crossing.fe.false_shown(crossing), "the false one is gone")


func test_every_peer_puts_the_false_lights_on_the_same_side() -> void:
	var seen: Dictionary[int, bool] = {}
	for length_s: float in [80.0, 80.1, 93.7, 120.0]:
		var a := FalseShore.new()
		var b := FalseShore.new()
		var crossing := _crossing(1, true, length_s)
		assert_eq(a.side(crossing), b.side(crossing))
		assert_true(a.side(crossing) == FalseShore.EAST or a.side(crossing) == FalseShore.WEST)
		seen[a.side(crossing)] = true
	assert_eq(seen.size(), 2, "east on some crossings, west on others")


func test_hope_and_visions_see_the_false_lights_and_the_rest_do_not() -> void:
	var fe := FalseShore.new()
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	meters.morale = tuning.hope_at
	assert_true(fe.believes(meters), "high Ánimo: hope")
	meters.morale = tuning.hope_at - 5.0
	assert_false(fe.believes(meters), "a tired, sober balsero sees only the true shore")
	meters.force_vision()
	assert_true(fe.believes(meters), "seeing things")
	meters._die(DeathCause.OTHER)
	assert_false(fe.believes(meters))
	assert_false(fe.believes(null))


# --- the cost -------------------------------------------------------------------------------------

func test_following_the_false_lights_costs_time_until_the_vessel_steers_back() -> void:
	var crossing := _crossing(2, true)
	var window: Vector2 = crossing.fe.window(crossing)
	var side: float = float(crossing.fe.side(crossing))
	_run_at(crossing, 0.0, window.x + 1.0)
	var before: float = crossing.elapsed_s
	_run_at(crossing, side * tuning.off_course_tiles, 10.0)
	assert_true(crossing.fe.off_course(crossing))
	assert_almost_eq(crossing.elapsed_s - before, 10.0 * tuning.off_course_pace, 0.05, "the clock ran slower")
	assert_almost_eq(crossing.fe.lost_s, 10.0 * (1.0 - tuning.off_course_pace), 0.05)
	assert_true(crossing.fe.noticed(), "long enough off course: the riders are told")
	assert_eq(_view(crossing).line_text(), tuning.notice("es"))
	# Somebody notices and they steer back: it costs nothing more.
	before = crossing.elapsed_s
	_run_at(crossing, side * (tuning.off_course_tiles - 0.5), 5.0)
	assert_false(crossing.fe.off_course(crossing))
	assert_almost_eq(crossing.elapsed_s - before, 5.0, 0.05)
	assert_false(crossing.fe.noticed())
	assert_eq(_view(crossing).line_text(), "")


func test_the_other_side_and_the_time_outside_the_window_cost_nothing() -> void:
	var crossing := _crossing(1, true)
	var window: Vector2 = crossing.fe.window(crossing)
	var side: float = float(crossing.fe.side(crossing))
	_run_at(crossing, side * tuning.off_course_tiles, window.x - 1.0)
	assert_almost_eq(crossing.elapsed_s, window.x - 1.0, 0.05, "before the lights: nothing")
	_run_at(crossing, 0.0, 2.0)
	var before: float = crossing.elapsed_s
	_run_at(crossing, -side * tuning.off_course_tiles, 5.0)
	assert_almost_eq(crossing.elapsed_s - before, 5.0, 0.05, "dodging to the other side: nothing")
	assert_eq(crossing.fe.lost_s, 0.0)


func test_one_player_who_holds_the_course_loses_nothing() -> void:
	# Exactly 1 player, offline, full of hope: they see the false lights and hold the line.
	var crossing := _crossing(1, true)
	crossing.body_of(1).meters.morale = 100.0
	_run_at(crossing, 0.0, LENGTH_S * tuning.from_share + 2.0)
	assert_true(_view(crossing).shows_false())
	_run_at(crossing, 0.0, LENGTH_S - crossing.elapsed_s - 1.0)
	assert_almost_eq(crossing.elapsed_s, LENGTH_S - 1.0, 0.1)
	assert_eq(crossing.fe.lost_s, 0.0)
	assert_false(crossing.finished)
	_run_at(crossing, 0.0, 2.0)
	assert_true(crossing.finished, "the crossing ends on time")


func test_swimmers_have_no_course_to_lose() -> void:
	var crossing := CrossingRig.make(self, &"binoculars_swim", 1, 0.0, LENGTH_S)
	crossing.fe.set_final(true)
	_run_at(crossing, float(crossing.fe.side(crossing)) * tuning.off_course_tiles, LENGTH_S * tuning.from_share + 5.0)
	assert_false(crossing.fe.off_course(crossing))
	assert_eq(crossing.fe.lost_s, 0.0)


# --- the view -------------------------------------------------------------------------------------

func test_each_rider_sees_their_own_horizon() -> void:
	var crossing := _crossing(2, true)
	crossing.body_of(1).meters.morale = 100.0
	crossing.body_of(2).meters.morale = tuning.hope_at - 20.0
	_run_at(crossing, 0.0, LENGTH_S * tuning.from_share + 2.0)
	var view := _view(crossing)
	var side: int = crossing.fe.side(crossing)
	view.local_peer = 1
	assert_true(view.shows_true())
	assert_true(view.shows_false(), "the hopeful one sees the false lights")
	assert_eq(view.lean(), side, "and the course mark leans toward them")
	view.local_peer = 2
	assert_true(view.shows_true())
	assert_false(view.shows_false(), "the teammate without the effect sees only the true shore")
	assert_eq(view.lean(), 0)
	view.local_peer = 7
	assert_false(view.shows_true(), "not a rider: nothing")
	# The true shore is on the line; the false one off it, on its side.
	assert_eq(view.true_center(crossing).x, crossing.deck_center().x)
	assert_eq(signf(view.false_center(crossing).x - view.true_center(crossing).x), float(side))
	# Paddling toward the false lights slides both the other way, like every lane.
	crossing.steer.position = float(side) * 2.0
	assert_eq(signf(view.true_center(crossing).x - crossing.deck_center().x), -float(side))


func test_the_false_lights_flicker_and_the_true_ones_never_do() -> void:
	var crossing := _crossing(1, true)
	var view := _view(crossing)
	var patterns: Dictionary[String, bool] = {}
	for tick: int in 40:
		view.clock_s = float(tick) / tuning.flicker_hz + 0.01
		var lit: Array[bool] = view.false_lit(tuning)
		assert_eq(lit.size(), tuning.lights)
		patterns[str(lit)] = true
	assert_gt(patterns.size(), 3, "the false lights keep changing")
	view.clock_s = 1.0
	assert_eq(view.false_lit(tuning), view.false_lit(tuning), "steady within one flicker step")


func test_with_reduced_flashes_one_false_light_is_out_and_moves_once_a_second() -> void:
	var was: bool = HurtCues.reduce_flashes
	HurtCues.reduce_flashes = true
	var view := _view(_crossing(1, true))
	var before: Array[bool] = []
	for second: int in 6:
		for part: float in [0.0, 0.4, 0.9]:
			view.clock_s = float(second) + part
			var lit: Array[bool] = view.false_lit(tuning)
			assert_eq(lit.count(false), 1, "told apart from the true ones, which are all lit")
			if part == 0.0:
				assert_ne(lit, before, "another one each second")
				before = lit
			assert_eq(lit, before, "and nothing between")
	HurtCues.reduce_flashes = was
