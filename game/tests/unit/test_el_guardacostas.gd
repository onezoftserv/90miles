extends GutTest
## el-guardacostas (crossing "The cutter closes the coast", "The cutter's sweep", "The cutter's chase
## and ram", "The cutter on every peer"), with exactly 1 player, offline, unless a case says so: where
## the cutter goes in a plan, its beam, the three ways one rider slips it, the ram, the lines, and the
## play state.

const K := CrossingBeat.Kind
const WEST: int = CrossingBeat.Side.WEST
const EAST: int = CrossingBeat.Side.EAST
const AT_S: float = 20.0

var tuning: CutterTuning = CutterTuning.standard()


# Whatever ran before may have left a fog, which hides the raft from every beam.
func before_each() -> void:
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


func _cutter(at_s: float, side: int) -> Array[RefCounted]:
	var beats: Array[RefCounted] = [CrossingBeat.create(at_s, K.CUTTER, 0, side)]
	return beats


# `body` stands at the `side` edge of the shared deck, on its paddle, holding it.
func _paddle_toward(crossing: Crossing, body: PlayerBody, side: int) -> void:
	var deck := crossing.deck_rect()
	var x: float = deck.end.x - 4.0 if side == CrossingSteer.EAST else deck.position.x + 4.0
	body.global_position = Vector2(x, deck.get_center().y)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)


func _look_of(crossing: Crossing) -> CrossingCutterLook:
	for child: Node in crossing.get_children():
		if child is CrossingCutterLook:
			return child
	return null


# --- the plan --------------------------------------------------------------------------------------

func test_the_data_reads() -> void:
	assert_eq(tuning.acts, PackedInt32Array([0]), "the cutter closes act 1, the coast")
	assert_gt(tuning.lead_s, 0.0)
	assert_gt(tuning.sweep_s, tuning.sweep_period_s, "the beam swings more than once")
	assert_lt(tuning.beam_far_lane - tuning.beam_half_tiles - CrossingTuning.standard().vessel_width_tiles * 0.5, -0.0, "the dark side starts off the line")
	assert_gt(CrossingTuning.standard().max_offset_tiles, -(tuning.beam_far_lane - tuning.beam_half_tiles - CrossingTuning.standard().vessel_width_tiles * 0.5) + 1.0, "and one paddler can reach it with a tile to spare")
	for words: PackedStringArray in [tuning.called_west, tuning.called_east, tuning.spotted]:
		assert_eq(words.size(), 2, "Spanish then English")
	for ways: PackedStringArray in [tuning.warn_start, tuning.loudhailer, tuning.chase_hail, tuning.passed, tuning.lost, tuning.caught, tuning.in_port]:
		assert_eq(ways.size() % 2, 0, "each way in Spanish then English")
		assert_gte(ways.size(), 2)
	assert_gte(tuning.loudhailer.size(), 4)
	assert_eq(LineWays.way(tuning.loudhailer, 0, "es"), tuning.loudhailer[0])
	assert_eq(LineWays.way(tuning.loudhailer, 1, "en"), tuning.loudhailer[3])


func test_a_crossing_that_closes_act_1_gets_one_cutter_in_a_clear_window() -> void:
	var crossing_tuning := CrossingTuning.standard()
	var beats: Array[RefCounted] = []
	for at: float in [8.0, 15.0, 22.0, 29.0, 36.0, 43.0, 50.0]:
		beats.append(CrossingBeat.create(at, K.DEBRIS, 1))
	beats.append(CrossingBeat.create(56.0, K.ROCK, -5))
	beats.append(CrossingBeat.create(56.0, K.ROCK, 5))
	var plan := CrossingPlan.create(60.0, beats)
	assert_same(CutterPass.applied(plan, -1, crossing_tuning), plan, "no act closed: untouched")
	assert_same(CutterPass.applied(plan, 1, crossing_tuning), plan, "act 2 is not the cutter's")
	var cut := CutterPass.applied(plan, 0, crossing_tuning)
	var cutter := CutterPass.beat_of(cut)
	assert_not_null(cutter, "the crossing out of the coast meets the cutter")
	if cutter == null:
		return
	assert_true(cutter.extra == WEST or cutter.extra == EAST)
	assert_almost_eq(cutter.time_s, clampf(60.0 * tuning.at_share, crossing_tuning.calm_start_s + tuning.lead_s, 60.0), CutterPass.STEP_S)
	var from: float = cutter.time_s - tuning.lead_s
	var to: float = cutter.time_s + tuning.sweep_s + tuning.chase_s + tuning.after_s
	var others: int = 0
	for item: RefCounted in cut.events:
		var beat := item as CrossingBeat
		if beat == cutter:
			continue
		others += 1
		assert_false(beat.time_s >= from and beat.time_s < to, "nothing else in its window (%s at %.1f)" % [beat.kind, beat.time_s])
	assert_lt(others, beats.size(), "beats in the window went")
	assert_eq(CrossingPlan.from_array(cut.to_array()).to_array(), cut.to_array(), "it travels with the plan")
	assert_eq(CutterPass.applied(plan, 0, crossing_tuning).to_array(), cut.to_array(), "the same plan gets the same cutter")


func test_the_shortest_route_still_fits_it_before_the_reef_line() -> void:
	var crossing_tuning := CrossingTuning.standard()
	var plan := CrossingPlan.create(40.0, [CrossingBeat.create(36.0, K.ROCK, -5), CrossingBeat.create(36.0, K.ROCK, 5)] as Array[RefCounted])
	var cutter := CutterPass.beat_of(CutterPass.placed(plan, crossing_tuning, tuning))
	assert_not_null(cutter)
	if cutter != null:
		assert_lte(cutter.time_s + tuning.sweep_s + tuning.chase_s + tuning.after_s, 40.0 - crossing_tuning.reef_before_end_s + 0.001, "done before the reef line")
		assert_gte(cutter.time_s - tuning.lead_s, crossing_tuning.calm_start_s - 0.001, "warned after the calm start")
	assert_eq(CutterPass.placed(plan, crossing_tuning, tuning).events.size(), 3, "the reef line stays")


func test_a_squall_keeps_it_clear_or_in_port() -> void:
	var crossing_tuning := CrossingTuning.standard()
	# A squall early in a long crossing: the cutter goes after its blow.
	var early := CrossingPlan.create(90.0, [CrossingBeat.create(14.0, K.SQUALL)] as Array[RefCounted])
	var cutter := CutterPass.beat_of(CutterPass.placed(early, crossing_tuning, tuning))
	assert_not_null(cutter)
	if cutter != null and cutter.extra != CrossingBeat.CUTTER_IN_PORT:
		assert_gte(cutter.time_s - tuning.lead_s, 14.0 + crossing_tuning.squall_blow_s + crossing_tuning.min_gap_s - 0.001, "after the blow")
	# A squall in the middle of a short one: no window, so it stays in port and says so.
	var blocked := CrossingPlan.create(40.0, [CrossingBeat.create(22.0, K.SQUALL)] as Array[RefCounted])
	var port := CutterPass.beat_of(CutterPass.placed(blocked, crossing_tuning, tuning))
	assert_not_null(port)
	if port != null:
		assert_eq(port.extra, CrossingBeat.CUTTER_IN_PORT)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 40.0, CutterPass.placed(blocked, crossing_tuning, tuning).events)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	CrossingRig.run(crossing, crossing_tuning.calm_start_s + 0.5)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.IN_PORT)
	assert_eq(hud.current_line("es"), tuning.in_port[0], "the riders hear why")
	CrossingRig.run(crossing, 20.0)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.NONE, "and nothing sweeps")
	# A tow that leaves no room: no cutter at all.
	assert_null(CutterPass.beat_of(CutterPass.placed(CrossingPlan.create(20.0), crossing_tuning, tuning)))


func test_a_beat_of_the_cutter_reads_only_with_its_sides() -> void:
	assert_not_null(CrossingBeat.from_array([20.0, K.CUTTER, 0, EAST]))
	assert_not_null(CrossingBeat.from_array([20.0, K.CUTTER, 0, CrossingBeat.CUTTER_IN_PORT]))
	assert_null(CrossingBeat.from_array([20.0, K.CUTTER, 0, 3]))
	assert_null(CrossingBeat.from_array([20.0, K.CUTTER, 2, WEST]), "it has no lane")
	assert_false(CrossingBeat.create(20.0, K.CUTTER).is_lane_beat())


# --- the sweep -------------------------------------------------------------------------------------

func test_it_is_warned_at_the_start_and_called_before_the_sweep() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, EAST))
	var hud := crossing.get_node(^"Hud") as CrossingHud
	CrossingRig.run(crossing, 1.0)
	assert_eq(hud.current_line("es"), tuning.warn_start[0], "warned when the crossing starts")
	assert_eq(hud.current_line("en"), tuning.warn_start[1])
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.AWAY)
	assert_true(is_nan(_look_of(crossing).hull_share()), "not drawn yet")
	crossing.tie(1)
	CrossingRig.run(crossing, AT_S - tuning.lead_s - 1.0 + 0.1)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.CALLED)
	assert_eq(hud.current_line("es"), tuning.called_east[0], "the light shows on its side")
	assert_false(is_nan(_look_of(crossing).hull_share()), "the hull comes in")
	assert_true(is_nan(crossing.cutter.beam_lane(crossing)), "no beam before the sweep")
	CrossingRig.run(crossing, tuning.line_s)
	assert_eq(hud.current_line("es"), "«%s»" % tuning.loudhailer[0], "then the loudhailer, in formal Spanish")


func test_the_beam_swings_from_its_side_to_just_past_the_line() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, WEST))
	crossing.tie(1)
	CrossingRig.run(crossing, AT_S + 0.05)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.SWEEP)
	assert_almost_eq(crossing.cutter.beam_lane(crossing), -tuning.beam_near_lane, 0.4, "it starts at the cutter's side (west)")
	var lowest: float = 0.0
	var highest: float = -INF
	for step: int in roundi(tuning.sweep_period_s / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		var lane: float = crossing.cutter.beam_lane(crossing)
		lowest = minf(lowest, lane)
		highest = maxf(highest, lane)
	assert_almost_eq(highest, -tuning.beam_far_lane, 0.2, "it reaches just past the line")
	assert_lt(lowest, -tuning.beam_near_lane + 0.5)


func test_solo_tied_down_the_beam_passes_over() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, EAST))
	var hud := crossing.get_node(^"Hud") as CrossingHud
	CrossingRig.run(crossing, AT_S - 2.0)
	crossing.tie(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.TIED)
	var lit: bool = false
	for step: int in roundi(tuning.sweep_s / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		lit = lit or crossing.cutter.is_lit(crossing)
	assert_true(lit, "the beam was on the raft")
	assert_false(CrossingCutter.shows(crossing), "but a rider tied down lies flat")
	CrossingRig.run(crossing, AT_S + tuning.sweep_s + 0.3 - crossing.elapsed_s)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED, "nobody seen")
	assert_lt(crossing.cutter.spotted_at_s, 0.0)
	assert_eq(hud.current_line("es"), tuning.passed[0])
	CrossingRig.run(crossing, 60.0 - crossing.elapsed_s)
	assert_true(crossing.finished)
	assert_false(crossing.result.caught, "the crossing goes on to its end")
	assert_false(crossing.body_of(1).captive)


func test_solo_paddling_to_the_dark_side_never_lit() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, EAST))
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, AT_S - tuning.lead_s)
	# One paddler alone, from the call: the cutter is east, so west is the dark side.
	_paddle_toward(crossing, body, CrossingSteer.WEST)
	var lit: bool = false
	var dark_at_sweep: bool = false
	for step: int in roundi((tuning.lead_s + tuning.sweep_s + 0.2) / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		if crossing.cutter.phase(crossing) == CrossingCutter.Phase.SWEEP:
			lit = lit or crossing.cutter.is_lit(crossing)
			dark_at_sweep = dark_at_sweep or crossing.cutter.in_dark(crossing)
	body.intent = MoveIntent.new()
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "standing the whole time")
	assert_true(dark_at_sweep, "on the dark side")
	assert_false(lit, "the beam never reached the raft")
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED)


func test_solo_standing_on_the_line_is_spotted_chased_and_caught() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, WEST))
	var body := crossing.body_of(1)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	var ended: Array[CrossingResult] = []
	crossing.ended.connect(func(result: CrossingResult) -> void: ended.append(result))
	CrossingRig.run(crossing, AT_S)
	for step: int in roundi(tuning.sweep_s / CrossingRig.STEP_S):
		if crossing.cutter.spotted_at_s >= 0.0:
			break
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_gte(crossing.cutter.spotted_at_s, AT_S, "spotted in the sweep")
	assert_lt(crossing.cutter.spotted_at_s, AT_S + tuning.sweep_period_s, "on the first swing")
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.CHASE)
	var chase_from: float = crossing.cutter.spotted_at_s
	assert_true(crossing.cutter.is_lit(crossing), "the beam holds the raft in the chase")
	assert_false(crossing.finished)
	CrossingRig.run(crossing, chase_from + tuning.chase_s + 0.2 - crossing.elapsed_s)
	assert_true(crossing.finished, "the ram ends the crossing")
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT)
	assert_true(body.captive, "taken aboard the cutter")
	assert_true(body.captive_aboard)
	assert_eq(ended.size(), 1)
	if ended.size() == 1:
		assert_true(ended[0].caught, "the result says so")
		assert_true(CrossingResult.from_dict(ended[0].to_dict()).caught, "and it travels")
	assert_almost_eq(crossing.elapsed_s, chase_from + tuning.chase_s, 0.001, "at the end of the chase, not the crossing")
	assert_eq(hud.current_line("es"), "«%s»" % tuning.caught[0], "the loudhailer's last word")


func test_solo_spotted_then_paddled_into_the_dark_is_lost() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, EAST))
	var body := crossing.body_of(1)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	var spotted: bool = false
	for step: int in roundi((AT_S + tuning.sweep_s) / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		if crossing.cutter.spotted_at_s >= 0.0:
			spotted = true
			break
	assert_true(spotted)
	assert_eq(hud.current_line("es"), tuning.spotted[0], "the riders shout it")
	_paddle_toward(crossing, body, CrossingSteer.WEST)
	CrossingRig.run(crossing, tuning.chase_s + 0.2)
	body.intent = MoveIntent.new()
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.LOST, "it lost the raft in the dark")
	assert_false(crossing.finished)
	assert_false(body.captive)
	assert_eq(hud.current_line("es"), tuning.lost[0])


func test_solo_tying_down_once_spotted_does_not_help() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, EAST))
	CrossingRig.run(crossing, AT_S + tuning.sweep_period_s)
	assert_gte(crossing.cutter.spotted_at_s, 0.0)
	crossing.tie(1)
	CrossingRig.run(crossing, tuning.chase_s)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT, "they have seen you")


func test_solo_a_swimmer_is_never_spotted() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, WEST))
	CrossingRig.run(crossing, AT_S - 1.0)
	crossing.throw_in(1)
	CrossingRig.put_beside_deck(crossing, crossing.body_of(1), 2.0)
	CrossingRig.run(crossing, tuning.sweep_s + 1.5)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED, "only a head in the dark water")


func test_two_riders_one_standing_shows_the_raft() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0, _cutter(AT_S, WEST))
	CrossingRig.run(crossing, AT_S - 2.0)
	crossing.tie(1)
	CrossingRig.run(crossing, tuning.sweep_s)
	assert_gte(crossing.cutter.spotted_at_s, 0.0, "one rider on their feet is enough to be seen")
	CrossingRig.run(crossing, tuning.chase_s + 2.0)
	assert_true(crossing.body_of(1).captive and crossing.body_of(2).captive, "and the ram takes both")


func test_a_dead_rider_is_not_taken() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0, _cutter(AT_S, WEST))
	crossing.body_of(2).meters.dead = true
	CrossingRig.run(crossing, AT_S + tuning.sweep_s + tuning.chase_s + 0.5)
	assert_true(crossing.body_of(2).meters.dead, "dead")
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT)
	assert_true(crossing.result != null and crossing.result.caught)
	assert_true(crossing.body_of(1).captive)
	assert_false(crossing.body_of(2).captive)


# --- the play state --------------------------------------------------------------------------------

func test_the_state_reads_back_and_malformed_changes_nothing() -> void:
	var cutter := CrossingCutter.new()
	cutter.lit_s = 0.7
	cutter.spotted_at_s = 21.5
	cutter.outcome = CrossingCutter.Outcome.LOST
	cutter.outcome_at_s = 26.5
	var copy := CrossingCutter.new()
	copy.read(cutter.to_array())
	assert_eq(copy.to_array(), cutter.to_array())
	for bad: Variant in [null, [], [0.0, 1.0, 1], [0.0, 1.0, 9, 2.0], [0.0, NAN, 1, 2.0], ["a", 1.0, 1, 2.0]]:
		var kept := CrossingCutter.new()
		kept.read(bad)
		assert_eq(kept.to_array(), CrossingCutter.new().to_array(), "ignored: %s" % [bad])


func test_a_client_crossing_applies_the_hosts_chase() -> void:
	var host := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, EAST))
	CrossingRig.run(host, AT_S + tuning.sweep_period_s)
	assert_gte(host.cutter.spotted_at_s, 0.0)
	var other := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _cutter(AT_S, EAST))
	other.apply_play(host.play_state())
	other.elapsed_s = host.elapsed_s
	assert_eq(other.cutter.phase(other), CrossingCutter.Phase.CHASE)
	assert_eq(other.cutter.spotted_at_s, host.cutter.spotted_at_s)
	assert_almost_eq(other.cutter.beam_lane(other), host.cutter.beam_lane(host), 0.001, "the same beam")
