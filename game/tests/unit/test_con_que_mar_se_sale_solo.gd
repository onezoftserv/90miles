extends GutTest
## crossing "Entering a crossing", offline with exactly 1 player: what the host puts together as the raft leaves.
## The run's own seed deals the sea; the norte the party waited into makes it longer; a tow somebody earned cuts it,
## once; the GPS's one reading steers it, once; the bale is met by the island being left; and an American patrol's
## report brings its cutter, never on the last crossing.

const SEED: int = 4113


## A stand-in for the island keeper: what Crossing.launch asks it by method.
class StandInKeeper extends Node:
	var final: bool = false
	var left: int = 2

	func distance_band() -> int:
		return DataEnums.DistanceBand.COAST

	func ramp_stage() -> int:
		return 1

	func is_final_crossing() -> bool:
		return final

	func closes_act() -> int:
		return -1

	func journey_index() -> int:
		return left


var session: CoopSession
var keeper: StandInKeeper


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = CrossingRig.make_session(self, 1)
	keeper = StandInKeeper.new()
	session.add_child(keeper)


func after_each() -> void:
	SetPieceSites.hold_off()
	WeatherManager.stop()
	NetManager.leave()


func _launch(route_id: StringName = &"raft", dice: int = SEED) -> Crossing:
	var rng := RandomNumberGenerator.new()
	rng.seed = dice
	var route := GameState.content.get_entry(&"routes", route_id) as RouteData
	return Crossing.launch(session, route, [1] as Array[int], 90.0, DataEnums.DistanceBand.COAST, rng)


func test_the_sea_keeps_the_seed_it_was_dealt_from() -> void:
	assert_eq(_launch().sea_seed, SEED, "its creatures are dealt from it too")


func test_a_norte_makes_the_crossing_out_longer() -> void:
	session.sky = WeatherManager.sky
	session.sky.norte = 0
	var fair: Crossing = _launch()
	session.sky.norte = 1
	var rough: Crossing = _launch()
	var stages: int = NorteTuning.standard().stages_at(1)
	assert_gt(stages, 0)
	assert_almost_eq(rough.plan.length_s - fair.plan.length_s, stages * fair.tuning.stage_length_s, 0.01)


func test_a_tow_is_worth_one_crossing() -> void:
	var usual: float = _launch().plan.length_s
	var flag: StringName = &""
	for id: StringName in GameState.content.list_ids(LancheroTow.NPCS):
		var boatman := BoatmanData.of(id)
		if boatman != null and not boatman.tow_flag.is_empty():
			flag = boatman.tow_flag
	assert_ne(flag, &"")
	session.run_record.set_flag(flag)
	assert_lt(_launch().plan.length_s, usual, "he tows the raft over the first stretch")
	assert_false(session.run_record.has_flag(flag))
	assert_eq(_launch().plan.length_s, usual, "and no further")


func test_the_reading_of_the_gps_is_for_one_crossing() -> void:
	session.run_record.set_flag(CrossingDrift.FIX_FLAG)
	assert_false(_launch(&"raft").drift.fixed, "nothing to steer against near the coast")
	assert_true(session.run_record.has_flag(CrossingDrift.FIX_FLAG), "so it is kept")
	assert_true(_launch(&"gulf_stream").drift.fixed)
	assert_false(session.run_record.has_flag(CrossingDrift.FIX_FLAG), "and spent where the sea pushes")
	assert_false(_launch(&"gulf_stream").drift.fixed)


func test_the_bale_is_met_by_the_island_being_left() -> void:
	var own := FardoTuning.standard()
	var data: SetPieceData = CrossingFardo.set_piece_of(own)
	SetPieceSites.unpin_all()
	var run_seed: int = 1
	while run_seed < 5000 and (SetPieceSites.rolled(data, run_seed, 1) or not SetPieceSites.rolled(data, run_seed, 3)):
		run_seed += 1
	assert_lt(run_seed, 5000)
	session.world_state["run_seed"] = run_seed
	var index: int = CrossingFardo.piece(CrossingTuning.standard(), own)
	keeper.left = 1
	assert_eq(_launch().plan.find_piece(index), -1, "not leaving the first island")
	keeper.left = 3
	assert_gte(_launch().plan.find_piece(index), 0, "leaving the third")
	assert_true(session.run_record.has_flag(own.adrift_flag))


func test_the_american_cutter_comes_once_and_never_on_the_last_crossing() -> void:
	var americans := CutterTuning.of_americans()
	var flag: StringName = americans.radio_flags[0]
	session.run_record.set_flag(flag)
	assert_true(_launch().cutter.tuning.american, "the plane told on them")
	assert_false(session.run_record.has_flag(flag))
	assert_false(_launch().cutter.tuning.american, "once")
	keeper.final = true
	session.run_record.set_flag(flag)
	assert_false(_launch().cutter.tuning.american, "the Strait has its own last cutter")
