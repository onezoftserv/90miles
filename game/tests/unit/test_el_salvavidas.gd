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


# --- el-que-se-agarra: the look -------------------------------------------------------------------

func test_solo_the_one_who_clings_is_drawn_in_the_tube() -> void:
	var crossing := _broken(1, 2)
	var look := crossing.body_of(1).get_node(^"Look") as PlayerLook
	look.step(0.0)
	assert_true(PlayerPose.shows_swim_ring(look.pose), "in the water")
	assert_true(look.tube_back.visible and look.tube_front.visible)
	assert_false(look.swim_ring.visible, "the tube stands for the ring")
	assert_lt(look.tube_back.get_index(), look.sprite.get_index(), "its far side behind the body")
	assert_gt(look.tube_front.get_index(), look.sprite.get_index(), "its near side over the chest")
	var plain := _broken(1, 0)
	var bare := plain.body_of(1).get_node(^"Look") as PlayerLook
	bare.step(0.0)
	assert_false(bare.tube_back.visible or bare.tube_front.visible, "a plain swimmer has none")
	assert_true(bare.swim_ring.visible)


func test_solo_an_inner_tube_in_hand_is_drawn_in_the_water_and_not_on_deck() -> void:
	var crossing := _broken(1, 0)
	var body := crossing.body_of(1)
	PeopleRig.empty_hands(body)
	PeopleRig.hold(body, &"inner_tube")
	var look := body.get_node(^"Look") as PlayerLook
	look.step(0.0)
	assert_true(look.tube_front.visible)
	var dry := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [])
	PeopleRig.empty_hands(dry.body_of(1))
	PeopleRig.hold(dry.body_of(1), &"inner_tube")
	var aboard := dry.body_of(1).get_node(^"Look") as PlayerLook
	aboard.step(0.0)
	assert_false(aboard.tube_front.visible)


func test_the_play_state_tells_every_peer_who_clings() -> void:
	var host := _broken(2, 1)
	var play := host.play_state()
	assert_eq(play["cling"], [1])
	var other := CrossingRig.make(self, &"raft", 2, 30.0, 60.0, [])
	other.apply_play({"cling": [1, 99, "x"]})
	assert_true(other.clinging(1))
	assert_false(other.clinging(2) or other.clinging(99), "only riders")
	other.apply_play({"cling": "nonsense"})
	assert_true(other.clinging(1), "a malformed list changes nothing")
	other.apply_play({"cling": []})
	assert_false(other.clinging(1), "a raft floated again takes its tubes back")
