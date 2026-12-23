extends GutTest
## la-tromba (docs/BESTIARY.md weather events, "Waterspout"), with exactly 1 player, offline, on
## hand-written plans unless a test rolls: a waterspout is a rock beat marked WATERSPOUT, three tiles
## wide; it is called 20 s ahead with the side it bears down on; it takes 60 of the raft where its
## column meets it and nothing when the raft is out of its lane; only a crossing with a squall rolls
## one, and the roll leaves every other draw as it was.

const K := CrossingBeat.Kind

var tuning: CrossingTuning


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = CrossingTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()


func _spout(at_s: float, lane: int) -> Array[RefCounted]:
	return [CrossingBeat.create(at_s, K.ROCK, lane, CrossingBeat.WATERSPOUT)]


func test_the_numbers_live_in_data_and_the_beat_travels() -> void:
	assert_almost_eq(tuning.waterspout_hit, 60.0, 0.001)
	assert_almost_eq(tuning.waterspout_warn_s, 20.0, 0.001)
	assert_gt(tuning.waterspout_width_tiles, tuning.rock_width_tiles, "wider than a rock")
	var beat := CrossingBeat.from_array([30.0, int(K.ROCK), 2, CrossingBeat.WATERSPOUT])
	assert_not_null(beat)
	assert_true(beat.is_waterspout())
	assert_false(CrossingBeat.create(30.0, K.ROCK, 2).is_waterspout(), "a plain rock")
	assert_null(CrossingBeat.from_array([30.0, int(K.ROCK), 2, 2]), "no other mark on a rock")
	assert_false(CrossingBeat.from_array([30.0, int(K.DEBRIS), 2, CrossingBeat.WATERSPOUT]).is_waterspout(), "only a rock can be one")


func test_solo_it_is_called_twenty_seconds_ahead_with_its_side() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _spout(30.0, 3))
	CrossingRig.run(crossing, 5.0)
	assert_null(crossing.waterspout_coming(), "not yet")
	CrossingRig.run(crossing, 6.0)
	assert_not_null(crossing.waterspout_coming(), "called 20 s before")
	var hud := crossing.get_node(^"Hud") as CrossingHud
	assert_string_contains(hud.current_line("es"), "tromba por la derecha")
	assert_string_contains(hud.current_line("en"), "Go to the left side and paddle")


func test_solo_it_takes_sixty_where_it_meets_the_raft() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _spout(20.0, 0))
	CrossingRig.run(crossing, 20.2)
	assert_almost_eq(crossing.integrity.value, 100.0 - tuning.waterspout_hit * crossing.hazard_factor(), 0.01)


func test_solo_out_of_its_lane_it_passes_by() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, _spout(20.0, 9))
	CrossingRig.run(crossing, 20.2)
	assert_almost_eq(crossing.integrity.value, 100.0, 0.01, "the column missed")


func test_only_a_squall_brings_one_and_the_other_draws_stay() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var spouty := tuning.duplicate() as CrossingTuning
	spouty.sargassum_chance = 0.0
	var calm := spouty.duplicate() as CrossingTuning
	calm.waterspout_chance = 0.0
	calm.waterspout_stage_chance = 0.0
	var spouts: int = 0
	var squalls: int = 0
	for seed_value: int in 120:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var twin := RandomNumberGenerator.new()
		twin.seed = seed_value
		var plan := CrossingPlan.roll(route, DataEnums.DistanceBand.MID, WeatherManager.sky, rng, spouty, 1)
		var without := CrossingPlan.roll(route, DataEnums.DistanceBand.MID, WeatherManager.sky, twin, calm, 1)
		var squall: bool = false
		var spout: bool = false
		var rest: Array = []
		for item: RefCounted in plan.events:
			var beat := item as CrossingBeat
			squall = squall or beat.kind == K.SQUALL
			if beat.is_waterspout():
				spout = true
			else:
				rest.append(beat.to_array())
		var plain: Array = []
		for item: RefCounted in without.events:
			plain.append((item as CrossingBeat).to_array())
		assert_eq(rest, plain, "seed %d: the waterspout touches no other draw" % seed_value)
		if spout:
			spouts += 1
			assert_true(squall, "seed %d: a waterspout only with a squall" % seed_value)
		if squall:
			squalls += 1
	assert_gt(squalls, 0, "some crossings have a squall")
	assert_gt(spouts, 0, "and some of those a waterspout")
