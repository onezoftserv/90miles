extends GutTest
## la-corriente (crossing "The Gulf Stream on mid and far crossings", "Steering and current", "Coast
## drift"), with exactly 1 player, offline: a crossing that leaves an island of the mid or far band
## (the band the session's island keeper answers; a stand-in here, as el-canal-68's tests do) gives a
## vessel with less current of its own the Stream's push, 1 tile a second: a quarter of it with the
## rider aboard, all of it with the rider in the water, none with a Maestro aboard; the coast, the
## final crossing (the Strait instead) and a session with no keeper give none; swimmers' routes and
## routes with as much current of their own or more keep theirs. The HUD opens with the Stream's line
## for its own time and shows the drift gauge. Carried to the line, the rider loses 30 energy and the
## landing reads the overshoot from the route as the content holds it. The route copy and the Strait
## share `CrossingDrift.with_current`.

const BAND := DataEnums.DistanceBand
const LENGTH_S: float = 60.0


## A stand-in for the island keeper: what ConditionCheck and the crossing ask it by method.
class StandInKeeper extends Node:
	var band: int = DataEnums.DistanceBand.COAST
	var final: bool = false

	func distance_band() -> int:
		return band

	func is_final_crossing() -> bool:
		return final


var drift_tuning: DriftTuning = DriftTuning.standard()
var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _content_route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


# A started session with one idle player and, unless `band` is -1, a stand-in keeper answering it.
func _session(band: int, final: bool = false) -> CoopSession:
	var session := CrossingRig.make_session(self, 1)
	if band >= 0:
		var keeper := StandInKeeper.new()
		keeper.name = "StandInKeeper"
		keeper.band = band
		keeper.final = final
		session.add_child(keeper)
	return session


func _launch(band: int, route_id: StringName = &"raft", final: bool = false) -> Crossing:
	return CrossingRig.launch_on(_session(band, final), route_id, [1] as Array[int], 100.0, LENGTH_S)


func _hud(crossing: Crossing) -> CrossingHud:
	return crossing.get_node("Hud") as CrossingHud


func test_the_streams_numbers_are_data() -> void:
	assert_eq(drift_tuning.stream_tiles_per_s, 1.0, "the spec's 1 tile a second")
	assert_eq(drift_tuning.stream_bands, [BAND.MID, BAND.FAR] as Array[DataEnums.DistanceBand], "mid and far")
	assert_eq(drift_tuning.stream_push(BAND.COAST), 0.0, "the coast has none")
	assert_eq(drift_tuning.stream_push(BAND.MID), 1.0)
	assert_eq(drift_tuning.stream_push(BAND.FAR), 1.0)
	assert_eq(drift_tuning.stream_push(BAND.FINAL), 0.0, "the final crossing rides the Strait's")
	assert_eq(drift_tuning.stream_push(-1), 0.0, "no band, no Stream")
	assert_eq(text.stream_line_s, 6.0)
	assert_eq(text.stream_opening.size() % 2, 0, "Spanish, then English")
	assert_gte(LineWays.count(text.stream_opening), 3, "in three ways (con-mas-cuento)")


func test_with_current_copies_a_slower_route_and_keeps_the_rest() -> void:
	var raft := _content_route(&"raft")
	var given := CrossingDrift.with_current(raft, 1.0)
	assert_ne(given, raft, "a copy")
	assert_eq(given.current_tiles_per_s, 1.0)
	assert_eq(given.id, raft.id)
	assert_eq(given.overshoot_tiles, raft.overshoot_tiles, "the route's own line")
	assert_eq(given.drift_multiplier, raft.drift_multiplier)
	assert_eq(raft.current_tiles_per_s, 0.0, "the content's raft is untouched")
	for id: StringName in [&"binoculars_swim", &"dolphins", &"tarp_sail", &"gulf_stream", &"tabla"]:
		var route := _content_route(id)
		assert_eq(CrossingDrift.with_current(route, 1.0), route, "%s keeps its own" % id)
	assert_eq(CrossingDrift.with_current(raft, 0.0), raft, "no push, no copy")
	assert_null(CrossingDrift.with_current(null, 1.0))


func test_the_strait_still_gives_its_own_through_it() -> void:
	var estrecho := EstrechoTuning.standard()
	var raft := _content_route(&"raft")
	assert_eq(EstrechoPass.strait_route(raft, estrecho, false).current_tiles_per_s, estrecho.current_tiles_per_s)
	assert_almost_eq(EstrechoPass.strait_route(raft, estrecho, true).current_tiles_per_s, estrecho.current_tiles_per_s * estrecho.beam_current_factor, 0.0001, "eased under the beam")
	assert_eq(EstrechoPass.strait_route(_content_route(&"gulf_stream"), estrecho, false).current_tiles_per_s, 2.0, "as much or more: its own")


func test_the_landing_reads_the_overshoot_from_the_line() -> void:
	var raft := _content_route(&"raft")
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.drift_offset_tiles = 40.0
	assert_true(CrossingDrift.result_overshot(result, raft), "a raft the Stream carried to the line, read from the content's raft")
	result.drift_offset_tiles = 39.5
	assert_false(CrossingDrift.result_overshot(result, raft))
	result.drift_offset_tiles = 0.0
	assert_false(CrossingDrift.result_overshot(result, raft), "a crossing that never drifted")
	var no_line := raft.duplicate() as RouteData
	no_line.overshoot_tiles = 0
	result.drift_offset_tiles = 40.0
	assert_false(CrossingDrift.result_overshot(result, no_line), "a route with no line is never carried past")
	assert_false(CrossingDrift.result_overshot(null, raft))
	assert_false(CrossingDrift.result_overshot(result, null))


func test_solo_a_raft_leaving_a_mid_island_rides_the_stream() -> void:
	var crossing := _launch(BAND.MID)
	assert_true(crossing.in_stream, "a mid crossing enters the Stream")
	assert_false(crossing.in_strait)
	assert_eq(crossing.route.current_tiles_per_s, 1.0, "the raft is given the push")
	assert_eq(_content_route(&"raft").current_tiles_per_s, 0.0, "on a copy")
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.STEERED, "the lone rider aboard steers")
	assert_almost_eq(crossing.drift.offset_tiles, 2.5, 0.05, "a quarter of the push: 2.5 tiles in 10 s")
	assert_almost_eq(crossing.elapsed_s, 10.0, 0.01, "the crossing is no longer for it")


func test_solo_nobody_aboard_is_carried_at_the_whole_push() -> void:
	var crossing := _launch(BAND.FAR)
	assert_true(crossing.in_stream, "a far crossing enters the Stream")
	crossing.throw_in(1)
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.PUSHED)
	assert_almost_eq(crossing.drift.offset_tiles, 10.0, 0.1, "nobody aboard: 10 tiles in 10 s")


func test_solo_a_maestro_aboard_holds_the_course() -> void:
	var session := _session(BAND.MID)
	session.body(1).background_id = &"maestro"
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, LENGTH_S)
	assert_true(crossing.in_stream)
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.HELD)
	assert_eq(crossing.drift.offset_tiles, 0.0, "a navigator cancels it")


func test_solo_a_drift_factor_scales_the_stream() -> void:
	var crossing := _launch(BAND.MID)
	crossing.route.drift_multiplier = 0.5
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.drift.offset_tiles, 1.25, 0.05, "half the steered share")


func test_solo_the_coast_the_final_crossing_and_no_keeper_give_no_stream() -> void:
	var coast := _launch(BAND.COAST)
	assert_false(coast.in_stream, "the coast")
	assert_eq(coast.route.current_tiles_per_s, 0.0)
	CrossingRig.run(coast, 10.0)
	assert_eq(coast.drift.offset_tiles, 0.0, "a coast raft never drifts")
	assert_ne(_hud(coast).current_line("es"), CrossingText.pick(text.stream_opening, "es"))
	var final := _launch(BAND.FINAL, &"raft", true)
	assert_true(final.in_strait, "the final crossing rides the Strait")
	assert_false(final.in_stream, "not the Stream as well")
	assert_eq(final.route.current_tiles_per_s, EstrechoTuning.standard().current_tiles_per_s)
	var no_keeper := _launch(-1)
	assert_false(no_keeper.in_stream, "a session with no island keeper has no band")
	assert_false(no_keeper.in_strait)
	assert_eq(no_keeper.route.current_tiles_per_s, 0.0)


func test_solo_routes_with_their_own_current_and_swimmers_keep_theirs() -> void:
	var stream_route := _launch(BAND.MID, &"gulf_stream")
	assert_false(stream_route.in_stream, "the Gulf Stream route rides its own")
	assert_eq(stream_route.route.current_tiles_per_s, 2.0)
	assert_eq(_hud(stream_route).current_line("es"), "", "and opens with no Stream line")
	var sail := _launch(BAND.FAR, &"tarp_sail")
	assert_false(sail.in_stream, "as much of its own")
	assert_eq(sail.route.current_tiles_per_s, 1.0)
	var swim := _launch(BAND.MID, &"binoculars_swim")
	assert_false(swim.in_stream, "a swimmers' route keeps its own")
	assert_eq(swim.route.current_tiles_per_s, 0.0)


# al-caido-lo-suyo: alone in a last stand from the first seconds, nothing tells them to hold the course.
func test_solo_the_opening_asks_nothing_of_whoever_is_down() -> void:
	var crossing := _launch(BAND.MID)
	var hud := _hud(crossing)
	var asked: PackedStringArray = []
	for second: int in 14:
		crossing.body_of(1).meters.last_stand = false
		asked.append(hud._opening_line(crossing, "es"))
		crossing.body_of(1).meters.last_stand = true
		assert_eq(hud._opening_line(crossing, "es"), "", "second %d" % second)
		crossing.body_of(1).meters.last_stand = false
		CrossingRig.run(crossing, 1.0)
	assert_true(text.stream_opening.has(asked[0]), asked[0])
	crossing.drift.mode = CrossingDrift.Mode.HELD
	crossing.body_of(1).meters.last_stand = true
	hud._opening_held_s = crossing.elapsed_s
	assert_true(text.stream_opening_crew.has(hud._opening_line(crossing, "es")), "with the course held they read that, which asks nothing")


func test_solo_the_hud_opens_with_the_streams_line_and_the_gauge() -> void:
	var crossing := _launch(BAND.MID)
	var hud := _hud(crossing)
	assert_true(hud.shows_drift(), "the drift gauge shows")
	assert_eq(hud.current_line("es"), "¡La corriente del Golfo tira pa'l este! Quédate arriba y aguanta el rumbo.")
	assert_eq(hud.current_line("en"), "The Gulf Stream pulls east! Stay aboard and hold the course.")
	CrossingRig.run(crossing, 5.9)
	assert_eq(hud.current_line("es"), CrossingText.pick(text.stream_opening, "es"), "still up")
	CrossingRig.run(crossing, 0.2)
	assert_ne(hud.current_line("es"), CrossingText.pick(text.stream_opening, "es"), "gone after its time")


func test_solo_carried_to_the_line_costs_energy_and_the_raft() -> void:
	# The spec's "Offset reaches the cap": in the water from 20 s to 40 s of a 120 s crossing.
	var crossing := CrossingRig.launch_on(_session(BAND.FAR), &"raft", [1] as Array[int], 100.0, 120.0)
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 20.0)
	crossing.throw_in(1)
	CrossingRig.run(crossing, 20.0)
	assert_almost_eq(crossing.drift.offset_tiles, 25.0, 0.1, "5 steered, then 20 pushed")
	crossing.bring_aboard(1)
	CrossingRig.run(crossing, 60.0)
	assert_almost_eq(crossing.drift.offset_tiles, 40.0, 0.01, "at the line by 100 s")
	CrossingRig.run(crossing, 19.9)
	assert_false(crossing.finished)
	assert_eq(crossing.drift.offset_tiles, 40.0, "never past it")
	body.meters.set_value(DataEnums.Meter.ENERGY, 100.0)
	CrossingRig.run(crossing, 0.2)
	assert_true(crossing.finished, "the crossing still ends at 120 s")
	assert_eq(crossing.result.drift_offset_tiles, 40.0)
	assert_almost_eq(body.meters.energy, 100.0 - drift_tuning.overshoot_energy, 1.0, "ashore spent")
	assert_true(CrossingDrift.result_overshot(crossing.result, _content_route(&"raft")), "the landing sees it from the content's raft")
