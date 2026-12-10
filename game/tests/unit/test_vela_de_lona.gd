extends GutTest
## vela-de-lona (crossing "Tarp sail"; island-stop "Raft fittings"), with exactly 1 player, offline,
## on hand-written plans unless a test says two riders: a raft fitted with the tarp sail crosses a
## quarter faster; from a squall's warning to the end of its blow the sail gives nothing; a sail
## still set when the blow lands rips, leaves the raft and costs 10 more; a lone rider furls it from
## where they stand with a 4 s hold, a rider at the mast in 2 s; and a furled sail survives and is
## set again after the blow.

const K := CrossingBeat.Kind
const VELA: StringName = &"raft_vela"
const TOLDO: StringName = &"raft_toldo"
const S := CrossingSail.State


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


func _squall_plan() -> Array[RefCounted]:
	return [CrossingRig.beat(10.0, K.SQUALL_WARN), CrossingRig.beat(20.0, K.SQUALL)]


# The lone rider at the east paddle's edge, the mast out of reach; the seat point comes to them.
func _at_the_edge(crossing: Crossing, body: PlayerBody) -> void:
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - 2.0, deck.position.y + 4.0)
	_seat(crossing)


func _seat(crossing: Crossing) -> void:
	crossing.sail.seat._physics_process(CrossingRig.STEP_S)
	crossing.sail.mast._physics_process(CrossingRig.STEP_S)


func _at_the_mast(crossing: Crossing, body: PlayerBody) -> void:
	body.global_position = crossing.sail.mast.global_position
	_seat(crossing)


func test_the_sail_is_a_fitting_made_of_the_tarp() -> void:
	var recipe := GameState.content.get_entry(&"recipes", VELA) as RecipeData
	assert_eq(recipe.output_kind, RecipeData.OutputKind.VESSEL_UPGRADE)
	assert_eq(recipe.inputs.get(&"tarp", 0), 1, "the same tarp the rain catcher or the toldo would take")
	assert_eq(VesselFittings.factor(_fit([VELA]), ModifierData.Stat.VESSEL_CROSSING_PACE), 1.25)
	assert_true(CrossingSail.fitted(_fit([TOLDO, VELA])))
	assert_false(CrossingSail.fitted(_fit([TOLDO])))
	var text := HudText.load_default()
	for id: StringName in [&"furl_sail", &"unfurl_sail"]:
		assert_eq(text.prompt_verbs.get(id, PackedStringArray()).size(), 2, String(id))
		assert_eq(text.prompt_labels.get(id, PackedStringArray()).size(), 2, String(id))


func test_solo_crosses_a_quarter_faster_under_sail() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [], _fit([VELA]))
	assert_eq(crossing.sail.state, S.SET, "a fitted raft leaves with the sail set")
	assert_eq(crossing.sail.pace(crossing), 1.25)
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.elapsed_s, 12.5, 0.001)
	CrossingRig.run(crossing, 37.9)
	assert_false(crossing.finished, "not at 47.9 s")
	CrossingRig.run(crossing, 0.2)
	assert_true(crossing.finished, "60 s of sea in 48")
	assert_eq(crossing.result.fittings, _fit([VELA]), "the sail rides on to the next island")


func test_a_raft_without_a_sail_keeps_its_pace_and_has_no_points() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [], _fit([TOLDO]))
	assert_eq(crossing.sail.state, S.NONE)
	assert_null(crossing.sail.mast)
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.elapsed_s, 10.0, 0.001)
	assert_eq(crossing.play_state().get("sail"), 0)


func test_a_sail_left_set_rips_in_the_blow_and_is_lost() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, _squall_plan(), _fit([TOLDO, VELA]))
	crossing.tie(1)
	CrossingRig.run(crossing, 8.0)
	assert_almost_eq(crossing.elapsed_s, 10.0, 0.001, "under sail until the warning")
	assert_true(crossing.sail.must_furl(crossing))
	assert_eq(crossing.sail.pace(crossing), 1.0, "a warned squall: the sail gives nothing")
	CrossingRig.run(crossing, 9.9)
	assert_eq(crossing.sail.state, S.SET)
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.sail.state, S.RIPPED)
	assert_eq(crossing.fittings, _fit([TOLDO]), "the sail is off the raft; the toldo stays")
	assert_eq(crossing.integrity.value, 60.0, "the squall's 30 and the rip's 10")
	assert_false(crossing.sail.workable(crossing), "nothing left to furl")
	assert_eq(crossing.play_state().get("sail"), int(S.RIPPED))
	CrossingRig.run(crossing, 30.0)
	assert_eq(crossing.sail.pace(crossing), 1.0, "and no sail after the blow")


func test_solo_furls_from_the_seat_with_a_longer_hold() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, _squall_plan(), _fit([VELA]))
	var body := crossing.body_of(1)
	_at_the_edge(crossing, body)
	assert_false(crossing.sail.seat.usable_by(body), "no squall warned: the seat offers nothing")
	CrossingRig.run(crossing, 8.1)
	_seat(crossing)
	assert_true(crossing.sail.seat.usable_by(body), "warned: furl it from where you stand")
	assert_eq(crossing.sail.seat.hold_time_for(body), 4.0)
	assert_eq(crossing.sail.seat.prompt_id_for(body), &"furl_sail")
	CrossingRig.hold(crossing, body, 3.9)
	assert_eq(crossing.sail.state, S.SET, "not at 3.9 s")
	CrossingRig.hold(crossing, body, 0.1)
	assert_eq(crossing.sail.state, S.FURLED, "furled at 4 s, alone, without leaving the paddle's edge")
	CrossingRig.release(crossing, body)
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.sail.state, S.FURLED, "a furled sail rides the blow out")
	assert_eq(crossing.fittings, _fit([VELA]))
	assert_eq(crossing.integrity.value, 70.0, "only the squall's 30")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_the_sail_is_set_again_at_the_mast_after_the_blow() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 120.0, _squall_plan(), _fit([VELA]))
	var body := crossing.body_of(1)
	crossing.sail.toggle(crossing)
	assert_eq(crossing.sail.state, S.FURLED)
	# Tied down, so the squall does not throw the rider in; a tied rider still works the sail.
	crossing.tie(1)
	CrossingRig.run(crossing, 36.0)
	assert_almost_eq(crossing.elapsed_s, 36.0, 0.001, "furled: the plain pace; the blow ended at 35")
	_at_the_mast(crossing, body)
	assert_true(crossing.sail.mast.usable_by(body))
	assert_false(crossing.sail.seat.usable_by(body), "nothing to save: the seat is not offered")
	assert_eq(crossing.sail.mast.prompt_id_for(body), &"unfurl_sail")
	assert_eq(crossing.sail.mast.hold_time_for(body), 2.0)
	CrossingRig.hold(crossing, body, 2.0)
	assert_eq(crossing.sail.state, S.SET)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.sail.pace(crossing), 1.25)


func test_with_a_mate_the_mast_is_the_station() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, _squall_plan(), _fit([VELA]))
	var mate := crossing.body_of(2)
	var deck := crossing.deck_rect()
	mate.global_position = Vector2(deck.end.x - 2.0, deck.position.y + 4.0)
	CrossingRig.run(crossing, 8.1)
	_seat(crossing)
	assert_false(crossing.sail.seat.usable_by(mate), "two aboard: nobody furls from the seat")
	assert_false(crossing.sail.seat.usable_by(crossing.body_of(1)))
	_at_the_mast(crossing, mate)
	CrossingRig.hold(crossing, mate, 2.0)
	assert_eq(crossing.sail.state, S.FURLED, "2 s at the mast")


func test_a_swimmer_cannot_work_the_sail() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, _squall_plan(), _fit([VELA]))
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	assert_false(crossing.sail.mast.usable_by(body))
	assert_false(crossing.sail.seat.usable_by(body))


func test_a_client_takes_the_hosts_sail_and_drops_anything_else() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [], _fit([VELA]))
	var sail := crossing.sail
	for junk: Variant in [null, "furled", 9, -1, 0, 1.0]:
		sail.read(junk, crossing)
		assert_eq(sail.state, S.SET, str(junk))
	sail.read(int(S.FURLED), crossing)
	assert_eq(sail.state, S.FURLED)
	sail.read(int(S.RIPPED), crossing)
	assert_eq(sail.state, S.RIPPED)
	assert_eq(crossing.fittings, _fit([]), "the client's raft loses the fitting too")
	sail.read(int(S.SET), crossing)
	assert_eq(sail.state, S.RIPPED, "a ripped sail never comes back")
	var bare := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	bare.sail.read(int(S.SET), bare)
	assert_eq(bare.sail.state, S.NONE, "no sail where the raft has none")
