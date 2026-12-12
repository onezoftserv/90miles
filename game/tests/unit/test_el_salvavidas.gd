extends GutTest
## el-salvavidas (crossing "A broken raft's tubes"): when a raft breaks at sea, the first two riders in
## the water who wear no float cling to its inner tubes for the rest of the crossing: keeping up costs
## half the energy, and with none left they drown at half the rate, as on a worn inner tube
## (floats.tres row "raft_wreck"). Host simulation on hand-written plans; the solo cases have exactly
## 1 player, offline.

const K := CrossingBeat.Kind


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()


# A raft at 30 that a rock breaks at 1 s; `floats` riders may cling.
func _broken(players: int, floats: int) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", players, 30.0, 60.0, [CrossingBeat.create(1.0, K.ROCK, 0)])
	var tuning := crossing.tuning.duplicate() as CrossingTuning
	tuning.wreck_floats = floats
	crossing.tuning = tuning
	CrossingRig.run(crossing, 1.5)
	assert_true(crossing.integrity.broken, "the rock broke the raft")
	return crossing


func _energy_spent(crossing: Crossing, seconds: float) -> float:
	var body := crossing.body_of(1)
	body.meters.energy = 80.0
	CrossingRig.run(crossing, seconds)
	return 80.0 - body.meters.energy


func test_solo_clings_to_a_tube_and_the_water_takes_half() -> void:
	var clinging := _broken(1, 2)
	assert_true(clinging.clinging(1), "the lone rider holds on to a tube")
	var plain := _broken(1, 0)
	assert_false(plain.clinging(1))
	var with_tube: float = _energy_spent(clinging, 4.0)
	var without: float = _energy_spent(plain, 4.0)
	var pace: float = clinging.tuning.pace_drain_per_s * clinging.route.swim_drain_multiplier
	assert_almost_eq(without - with_tube, pace * 0.5 * 4.0, 0.3, "half the keeping-up cost")


func test_solo_a_rider_on_the_tube_drowns_at_half_the_rate() -> void:
	var clinging := _broken(1, 2)
	var plain := _broken(1, 0)
	for crossing: Crossing in [clinging, plain]:
		var body := crossing.body_of(1)
		body.meters.energy = 0.0
		body.meters.health = 100.0
		CrossingRig.run(crossing, 2.0)
	var drown: float = plain.tuning.drown_health_per_s * 2.0
	assert_almost_eq(clinging.body_of(1).meters.health, 100.0 - drown * 0.5, 0.5, "the tube keeps the head up half the time")
	assert_almost_eq(plain.body_of(1).meters.health, 100.0 - drown, 0.5, "without it they drown")


func test_four_riders_two_tubes() -> void:
	var crossing := _broken(4, 2)
	var held: int = 0
	for peer: int in crossing.peers():
		if crossing.clinging(peer):
			held += 1
	assert_eq(held, 2, "a raft is lashed on two tubes")
	assert_true(crossing.clinging(1) and crossing.clinging(2), "first in rider order")
