extends GutTest
## el-sargazo (docs/BESTIARY.md weather events, "Sargassum raft"), with exactly 1 player, offline, on
## hand-written plans unless a test rolls: a sargassum mat is a debris beat marked SARGASSUM, five
## tiles wide; where it meets the raft it opens no leak, halves paddling for 12 s and a rider aboard
## pulls two raw fish from it; out of its lane it passes; it cuts no swimmer; the riders name it while
## it floats ahead; the roll adds one now and then and leaves every other draw as it was.

const K := CrossingBeat.Kind

var tuning: CrossingTuning


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = CrossingTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()


func _mat(at_s: float, lane: int) -> Array[RefCounted]:
	return [CrossingBeat.create(at_s, K.DEBRIS, lane, CrossingBeat.SARGASSUM)]


func _hold_paddle(crossing: Crossing) -> void:
	var deck := crossing.deck_rect()
	crossing.body_of(1).global_position = Vector2(deck.end.x - 4.0, deck.get_center().y)
	crossing.body_of(1).intent = MoveIntent.create(Vector2.ZERO, false, false, true)


func test_the_numbers_live_in_data_and_the_beat_travels() -> void:
	assert_gt(tuning.sargassum_width_tiles, tuning.debris_width_tiles, "wider than debris")
	assert_gt(tuning.sargassum_hold_s, 0.0)
	assert_gt(tuning.sargassum_fish, 0)
	var beat := CrossingBeat.from_array([30.0, int(K.DEBRIS), -2, CrossingBeat.SARGASSUM])
	assert_not_null(beat)
	assert_true(beat.is_sargassum())
	assert_false(CrossingBeat.create(30.0, K.DEBRIS, 2).is_sargassum(), "plain debris")
	assert_null(CrossingBeat.from_array([30.0, int(K.DEBRIS), 2, 2]), "no other mark on debris")


func test_solo_it_catches_the_raft_halves_paddling_and_gives_fish() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _mat(20.0, 0))
	var body := crossing.body_of(1)
	var fish: int = body.inventory.count_id(&"fish_raw")
	CrossingRig.run(crossing, 20.2)
	assert_almost_eq(crossing.integrity.value, 100.0, 0.01, "no hit")
	assert_eq(crossing.leaks.count_on(0), 0, "and no leak")
	assert_true(crossing.is_tangled(), "it clings")
	assert_eq(body.inventory.count_id(&"fish_raw"), fish + tuning.sargassum_fish, "fish pulled from it")
	assert_eq(crossing.fished, 1)
	CrossingRig.run(crossing, tuning.sargassum_hold_s)
	assert_false(crossing.is_tangled(), "it lets go")


func test_solo_tangled_paddling_is_half_as_fast() -> void:
	var free := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [])
	var caught := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _mat(5.0, 0))
	CrossingRig.run(free, 5.2)
	CrossingRig.run(caught, 5.2)
	assert_true(caught.is_tangled())
	for crossing: Crossing in [free, caught]:
		_hold_paddle(crossing)
		crossing.steer.start(1, CrossingSteer.EAST)
	var free_from: float = free.steer.position
	var caught_from: float = caught.steer.position
	CrossingRig.run(free, 1.0)
	CrossingRig.run(caught, 1.0)
	var free_moved: float = free.steer.position - free_from
	var caught_moved: float = caught.steer.position - caught_from
	assert_gt(free_moved, 0.0)
	assert_almost_eq(caught_moved, free_moved * tuning.blow_paddle_factor, 0.05, "half the speed")


func test_solo_out_of_its_lane_it_passes_by() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _mat(20.0, 10))
	CrossingRig.run(crossing, 20.2)
	assert_false(crossing.is_tangled())
	assert_eq(crossing.fished, 0)


func test_solo_the_riders_name_it_while_it_floats_ahead() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _mat(30.0, 10))
	CrossingRig.run(crossing, 30.0 - tuning.hazard_lead_s + 0.5)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	assert_string_contains(hud.current_line("es"), "Sargazo")


func test_the_roll_adds_mats_and_leaves_the_other_draws() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var bare := tuning.duplicate() as CrossingTuning
	bare.sargassum_chance = 0.0
	var mats: int = 0
	for seed_value: int in 80:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var twin := RandomNumberGenerator.new()
		twin.seed = seed_value
		var plan := CrossingPlan.roll(route, DataEnums.DistanceBand.MID, WeatherManager.sky, rng, tuning, 1)
		var without := CrossingPlan.roll(route, DataEnums.DistanceBand.MID, WeatherManager.sky, twin, bare, 1)
		var rest: Array = []
		for item: RefCounted in plan.events:
			var beat := item as CrossingBeat
			if beat.is_sargassum():
				mats += 1
			else:
				rest.append(beat.to_array())
		var plain: Array = []
		for item: RefCounted in without.events:
			plain.append((item as CrossingBeat).to_array())
		assert_eq(rest, plain, "seed %d: the mat touches no other draw" % seed_value)
	assert_gt(mats, 0, "some crossings carry a mat")
