extends GutTest
## lo-perdido (coop-networking "What a player did before a drop is still theirs"): what a rider was doing on a crossing
## is theirs when they come back under a new number: the lookout's watch, the paddle, the dry bail after a plug, and the
## leak of their own board. Riders in process, on the fixture routes. Alone nobody can come back: the crossing ends.

const OLD: int = 2
const BACK: int = 7


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	FixtureRoutes.put_in()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	FixtureRoutes.take_out()


func test_the_watch_the_paddle_and_the_bail_are_still_theirs() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 0.0, 90.0)
	crossing.lookout = OLD
	crossing.steer.paddlers[OLD] = CrossingSteer.EAST
	crossing.bailers[OLD] = crossing.elapsed_s + 5.0
	assert_true(crossing.is_bailing(OLD))
	crossing.session()._rebind_body(OLD, BACK)
	assert_eq(crossing.lookout, BACK)
	assert_eq(crossing.steer.paddlers, {BACK: CrossingSteer.EAST} as Dictionary[int, int])
	assert_true(crossing.is_bailing(BACK), "dry for as long as was left")
	assert_eq(crossing.bailers.size(), 1, "and nobody by the old number")


func test_the_leak_of_their_own_board_is_theirs_to_plug() -> void:
	var crossing := CrossingRig.make(self, &"test_board", 2, 0.0, 90.0)
	var id: int = crossing.leaks.open(OLD, false, crossing.tuning.max_leaks)
	crossing._sync_plug_points()
	assert_eq(crossing._plug_points[id].swimmer, OLD)
	crossing.session()._rebind_body(OLD, BACK)
	assert_eq(crossing.leaks.get_leak(id)["vessel"], BACK)
	assert_eq(crossing._plug_points[id].swimmer, BACK)
	assert_true(crossing._plug_points[id].usable_by(crossing.body_of(BACK)), "they can plug it")
	assert_false(crossing._plug_points[id].usable_by(crossing.body_of(1)), "a friend on another board cannot")


## Whoever lands with a tube on their body holds up a companion who cannot swim.
func test_solo_a_tube_worn_on_landing_counts() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 0.0, 1.0)
	var body := crossing.body_of(1)
	assert_eq(body.inventory.add(&"inner_tube", 1), 1)
	body.held_slot = 0
	var results: Array[CrossingResult] = []
	crossing.ended.connect(func(result: CrossingResult) -> void: results.append(result))
	CrossingRig.run(crossing, 2.0)
	assert_eq(results.size(), 1)
	assert_eq(results[0].floats_worn, 1)
