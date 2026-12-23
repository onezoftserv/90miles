extends GutTest
## la-fauna-del-cruce: the five sea creatures of the crossing (BESTIARY #20, 21, 22, 24 and 25) and
## the real distance band of the crossing creature roll. One offline player throughout.
##
## - the band follows the island the crossing leaves; nothing rides off the sandbar or the coast cay
## - the remora takes a fish every interval it clings, and a shoo from the deck knocks it off
## - the bloom stings the rider when its lane meets the raft, and misses a raft steered away
## - the needlefish leaps only at a lit stove by night, and leaves when night does
## - the hammerhead never harms a rider aboard, strikes one who stays in the water, and lets be one
##   who climbs back in time
## - the whale raises Ánimo once and its wake takes integrity once

const STEP_S: float = 0.1
const B := DataEnums.DistanceBand
const F := DataEnums.ChainFamily
const P := DataEnums.DayPhase
const FOGON: StringName = &"raft_fogon"
const FISH: StringName = &"fish_raw"
const FAUNA: Array[StringName] = [&"remora", &"medusas", &"agujon", &"cornuda", &"cachalote"]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)


func after_each() -> void:
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)
	WeatherManager.stop()
	NetManager.leave()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# A shipped creature whose crossing rules all come up (chance 1.0).
func _sure(id: StringName) -> CreatureData:
	var data := _data(id).duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	return data


# A 1-player raft crossing of `length_s` from a far island with `id` riding along for sure.
func _crossing(id: StringName, length_s: float = 180.0, fitted: Array[StringName] = []) -> CrossingCreatures:
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, length_s, [] as Array[RefCounted], fitted)
	var body := crossing.body_of(1)
	body.climate = WeatherManager.sky.climate
	body.meters.morale = 50.0
	body.held_slot = ToolVerbs.NO_SLOT
	return CrossingCreatures.attach(crossing, F.COAST, B.FAR, [_sure(id)] as Array[CreatureData])


func _only(riders: CrossingCreatures) -> Creature:
	if riders == null or riders.creatures().is_empty():
		return null
	return riders.creatures()[0]


# Runs the crossing, its rider and its creatures `seconds`, the rider holding interact if `holding`.
func _run(riders: CrossingCreatures, seconds: float, holding: bool = false) -> void:
	var crossing := riders.crossing
	var creatures := riders.creatures()
	var body := crossing.body_of(1)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true) if holding else MoveIntent.new()
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		body.advance(STEP_S)
		for node: Creature in creatures:
			if is_instance_valid(node) and not node.is_queued_for_deletion():
				node.advance(STEP_S)
	body.intent = MoveIntent.new()


func _ids(placed: Array[CreatureData]) -> Array[String]:
	var ids: Array[String] = []
	for data: CreatureData in placed:
		ids.append(String(data.id))
	return ids


func _roll(band: DataEnums.DistanceBand, phase: DataEnums.DayPhase, weather: StringName) -> Array[String]:
	var pool: Array[CreatureData] = []
	for id: StringName in FAUNA:
		pool.append(_sure(id))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return _ids(CrossingCreatures.roll(pool, F.COAST, band, phase, weather, rng, 2, RunRecord.new()))


# --- data and the roll ----------------------------------------------------------------------------

func test_the_five_load_with_their_brains() -> void:
	var expect: Dictionary = {
		&"remora": CreatureData.Behavior.CLING_THIEF,
		&"medusas": CreatureData.Behavior.DRIFT_FIELD,
		&"agujon": CreatureData.Behavior.LIGHT_LEAP,
		&"cornuda": CreatureData.Behavior.ESCORT_STRIKE,
		&"cachalote": CreatureData.Behavior.SURFACE_DIVE,
	}
	for id: StringName in FAUNA:
		var data := _data(id)
		assert_not_null(data, "%s loads" % id)
		if data == null:
			continue
		assert_eq(data.behavior, expect[id], "%s runs its own machine" % id)
		assert_not_null(CreatureBrain.for_behavior(data.behavior), "%s has a brain" % id)
		assert_false(data.spawn_rules.is_empty(), "%s has a crossing rule" % id)
		for rule: CreatureSpawnRuleData in data.spawn_rules:
			assert_eq(rule.context, DataEnums.SceneContext.CROSSING, "%s rides crossings only" % id)
			assert_false(rule.distance_bands.is_empty() or rule.distance_bands.has(B.COAST), "%s never rides off the coast islands" % id)
	assert_eq(_data(&"cachalote").max_per_run, 1, "the whale comes once a run")


func test_the_band_follows_the_island_the_crossing_leaves() -> void:
	var bands: Array[int] = []
	for index: int in range(1, 7):
		bands.append(CrossingCreatures.band_for_island(index, 6))
	assert_eq(bands, [B.COAST, B.COAST, B.MID, B.MID, B.FAR, B.FINAL] as Array[int])


func test_the_roll_brings_each_creature_at_its_band_phase_and_weather() -> void:
	assert_eq(_roll(B.COAST, P.DAY, &"calm"), [] as Array[String], "nothing off the coast islands")
	assert_eq(_roll(B.MID, P.DAY, &"calm"), ["remora", "medusas"] as Array[String], "mid, by day, calm")
	assert_eq(_roll(B.MID, P.NIGHT, &"calm"), ["remora", "medusas", "agujon"] as Array[String], "the needlefish by night")
	assert_eq(_roll(B.FAR, P.DAY, &"calm"), ["remora", "medusas", "cornuda", "cachalote"] as Array[String], "far adds the hammerhead and the whale")
	assert_eq(_roll(B.FAR, P.DAY, &"squall"), ["remora", "cornuda", "cachalote"] as Array[String], "no bloom out of the calm")


# --- the remora -----------------------------------------------------------------------------------

func test_solo_the_remora_takes_a_fish_then_a_shoo_knocks_it_off() -> void:
	var riders := _crossing(&"remora", 400.0)
	var remora := _only(riders)
	assert_not_null(remora, "a remora rides along")
	if remora == null:
		return
	var crossing := riders.crossing
	var body := crossing.body_of(1)
	body.inventory.add(FISH, 2)
	assert_true(remora.brain is ClingThief)
	_run(riders, 15.0)
	assert_eq(remora.state_name(), &"CLING", "it clings beside the deck")
	assert_false(crossing.deck_rect().has_point(remora.position), "outside the planks")
	_run(riders, remora.data.steal_interval_s)
	assert_eq(body.inventory.count_id(FISH), 1, "one fish gone")
	assert_eq((remora.brain as ClingThief).thefts, 1)
	# The rider leans over its side of the deck and shoos it.
	var side: float = signf(remora.position.x - crossing.deck_center().x)
	body.global_position = crossing.deck_center() + Vector2(side * CreatureNav.TILE, 0.0)
	assert_true(remora.has_own_interaction(), "it offers the shoo")
	assert_true(remora.shoo(body), "knocked off")
	assert_eq(remora.state_name(), &"OFF")
	assert_false(remora.has_own_interaction(), "nothing more to shoo")
	_run(riders, ClingThief.LEAVE_S + 0.5)
	assert_true(not is_instance_valid(remora) or remora.is_queued_for_deletion(), "gone")
	_run(riders, 130.0)
	assert_eq(body.inventory.count_id(FISH), 1, "the last fish stays")


func test_solo_with_no_fish_aboard_the_remora_takes_nothing() -> void:
	var riders := _crossing(&"remora", 300.0)
	var remora := _only(riders)
	if remora == null:
		fail_test("a remora rides along")
		return
	var body := riders.crossing.body_of(1)
	var before: int = body.inventory.count_id(&"fish_cooked")
	_run(riders, 15.0 + remora.data.steal_interval_s)
	assert_true(remora.carried.is_empty(), "it carries nothing")
	assert_eq(body.inventory.count_id(&"fish_cooked"), before)


# --- the bloom ------------------------------------------------------------------------------------

func _bloom(lane_offset_tiles: float) -> CrossingCreatures:
	var riders := _crossing(&"medusas", 120.0)
	var bloom := _only(riders)
	if bloom == null:
		return riders
	_run(riders, STEP_S)
	var brain := bloom.brain as DriftField
	brain.start_s = riders.crossing.elapsed_s
	brain.lane = riders.crossing.steer.position + lane_offset_tiles
	return riders


func test_solo_the_bloom_stings_a_raft_in_its_lane() -> void:
	var riders := _bloom(0.0)
	var bloom := _only(riders)
	if bloom == null:
		fail_test("a bloom rides along")
		return
	var body := riders.crossing.body_of(1)
	var health: float = body.meters.health
	_run(riders, 15.0)
	assert_true(body.meters.has_status(DataEnums.Status.STUNG), "stung as it reaches the raft")
	assert_lt(body.meters.health, health - 1.0, "and burned while inside")
	assert_true(not is_instance_valid(bloom) or bloom.is_queued_for_deletion(), "gone past the south edge")


func test_solo_a_raft_steered_away_misses_the_bloom() -> void:
	var riders := _bloom(8.0)
	var bloom := _only(riders)
	if bloom == null:
		fail_test("a bloom rides along")
		return
	var body := riders.crossing.body_of(1)
	var health: float = body.meters.health
	_run(riders, 15.0)
	assert_false(body.meters.has_status(DataEnums.Status.STUNG), "never stung")
	assert_almost_eq(body.meters.health, health, 0.01, "never burned")


# --- the needlefish -------------------------------------------------------------------------------

func _night_needlefish(lit: bool) -> CrossingCreatures:
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)
	var riders := _crossing(&"agujon", 400.0, [FOGON] as Array[StringName])
	var crossing := riders.crossing
	crossing.stove.seed(crossing, {"lit": lit, "burn_left_s": 900.0 if lit else 0.0, "mounted": false, "ids": [] as Array[StringName], "spoiled": false, "fresh": [] as Array[float]})
	var body := crossing.body_of(1)
	if crossing.stove.point != null:
		body.global_position = crossing.stove.point.global_position
	var fish := _only(riders)
	if fish != null:
		# Every roll comes up, so one minute by the fire is one leap.
		var sure := fish.data.duplicate() as CreatureData
		sure.attack_chance_per_min = 1.0
		fish.data = sure
	return riders


func test_solo_no_fire_at_night_means_no_leap() -> void:
	var riders := _night_needlefish(false)
	var fish := _only(riders)
	if fish == null:
		fail_test("a needlefish rides along at night")
		return
	var body := riders.crossing.body_of(1)
	var health: float = body.meters.health
	_run(riders, 180.0)
	assert_eq((fish.brain as LightLeap).rolls, 0, "a cold stove gives it nothing to roll for")
	assert_false(fish.brain.history.has(&"LEAP"), "it never leaps")
	assert_almost_eq(body.meters.health, health, 0.01)


func test_solo_a_lit_stove_at_night_draws_a_leap_at_whoever_sits_by_it() -> void:
	var riders := _night_needlefish(true)
	var fish := _only(riders)
	if fish == null:
		fail_test("a needlefish rides along at night")
		return
	assert_true(riders.crossing.stove.lit, "the stove burns aboard")
	var body := riders.crossing.body_of(1)
	var health: float = body.meters.health
	_run(riders, LightLeap.ROLL_S + fish.data.windup_s + 0.5)
	assert_true(fish.brain.history.has(&"LEAP"), "it leapt at the fire")
	assert_eq((fish.brain as LightLeap).hits, 1, "and hit the rider beside it")
	assert_almost_eq(body.meters.health, health - fish.data.damage, 0.5)


# lo-esquivaste: the one rider is given a friend's line, 0.2 s there and back and a step of theirs.
func _far(riders: CrossingCreatures) -> float:
	var line: ReactionLine = riders.crossing.body_of(1).net.line
	for i: int in 200:
		line.take(6000 + i - 12, 6000 + i)
	return line.wait_s()


func test_whoever_leaves_the_fire_as_the_fish_arrives_is_not_hit() -> void:
	for leaves: bool in [true, false]:
		var riders := _night_needlefish(true)
		var fish := _only(riders)
		if fish == null:
			fail_test("a needlefish rides along at night")
			return
		assert_gt(_far(riders), STEP_S)
		var body := riders.crossing.body_of(1)
		var health: float = body.meters.health
		for i: int in 900:
			if fish.windup >= 1.0:
				break
			_run(riders, STEP_S)
		assert_eq(fish.windup, 1.0, "at the fire, at the pace it always had")
		assert_eq((fish.brain as LightLeap).hits, 0, "and nobody hit yet")
		if leaves:
			body.global_position += Vector2(LightLeap.FIRE_REACH_TILES + 1.0, 0.0) * CreatureNav.TILE
		_run(riders, 0.4)
		assert_eq((fish.brain as LightLeap).hits, 0 if leaves else 1)
		assert_eq(body.meters.health < health - 1.0, not leaves)


func test_solo_the_needlefish_leaves_with_the_night() -> void:
	var riders := _night_needlefish(true)
	var fish := _only(riders)
	if fish == null:
		fail_test("a needlefish rides along at night")
		return
	_run(riders, 1.0)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	_run(riders, LightLeap.LEAVE_S + 0.5)
	assert_true(fish.brain.history.has(&"GONE"))
	assert_true(not is_instance_valid(fish) or fish.is_queued_for_deletion(), "gone by day")


# --- the hammerhead -------------------------------------------------------------------------------

func test_solo_the_hammerhead_never_harms_a_rider_aboard() -> void:
	var riders := _crossing(&"cornuda", 120.0)
	var shark := _only(riders)
	if shark == null:
		fail_test("a hammerhead rides along")
		return
	var body := riders.crossing.body_of(1)
	var health: float = body.meters.health
	_run(riders, 60.0)
	assert_eq((shark.brain as EscortStrike).strikes, 0)
	assert_false(shark.brain.history.has(&"STALK"), "it only escorts")
	assert_almost_eq(body.meters.health, health, 0.01)


func test_solo_the_hammerhead_strikes_a_rider_who_stays_in_the_water() -> void:
	var riders := _crossing(&"cornuda", 120.0)
	var shark := _only(riders)
	if shark == null:
		fail_test("a hammerhead rides along")
		return
	var crossing := riders.crossing
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	CrossingRig.put_beside_deck(crossing, body, 6.0)
	var health: float = body.meters.health
	_run(riders, shark.data.circle_time_s.x - 1.0)
	assert_eq(shark.state_name(), &"STALK", "it circles the swimmer")
	assert_gt(shark.windup, 0.0, "its tell is up")
	assert_almost_eq(body.meters.health, health, 0.01, "no bite yet")
	_run(riders, 1.5)
	assert_eq((shark.brain as EscortStrike).strikes, 1, "one strike")
	assert_lt(body.meters.health, health - 30.0, "a heavy bite")
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING))
	_run(riders, 3.0)
	assert_eq((shark.brain as EscortStrike).strikes, 1, "then it backs off")


func test_the_hammerhead_is_seen_to_strike_before_it_harms_a_friend_from_another_house() -> void:
	var riders := _crossing(&"cornuda", 120.0)
	var shark := _only(riders)
	if shark == null:
		fail_test("a hammerhead rides along")
		return
	var crossing := riders.crossing
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	CrossingRig.put_beside_deck(crossing, body, 6.0)
	assert_gt(_far(riders), STEP_S)
	var health: float = body.meters.health
	for i: int in 300:
		if shark.state_name() == &"STRIKE":
			break
		_run(riders, STEP_S)
	assert_eq(shark.state_name(), &"STRIKE")
	assert_eq((shark.brain as EscortStrike).strikes, 0, "their line first")
	shark.advance(1.0 / 60.0)
	assert_eq(shark.windup, 1.0, "its tell at its full meanwhile")
	_run(riders, 0.4)
	assert_eq((shark.brain as EscortStrike).strikes, 1)
	assert_lt(body.meters.health, health - 30.0)


func test_the_hammerhead_lets_go_of_a_friend_whose_place_was_given_up() -> void:
	for state: StringName in [&"STALK", &"STRIKE"]:
		var riders := _crossing(&"cornuda", 120.0)
		var shark := _only(riders)
		if shark == null:
			fail_test("a hammerhead rides along")
			return
		var body := riders.crossing.body_of(1)
		riders.crossing.throw_in(1)
		CrossingRig.put_beside_deck(riders.crossing, body, 6.0)
		_far(riders)
		for i: int in 300:
			if shark.state_name() == state:
				break
			_run(riders, STEP_S)
		assert_eq(shark.state_name(), state)
		body.free()
		for i: int in 60:
			shark.advance(1.0 / 60.0)
		assert_ne(shark.state_name(), state)
		assert_eq((shark.brain as EscortStrike).strikes, 0)


func test_solo_a_rider_who_climbs_back_in_time_is_let_be() -> void:
	var riders := _crossing(&"cornuda", 120.0)
	var shark := _only(riders)
	if shark == null:
		fail_test("a hammerhead rides along")
		return
	var crossing := riders.crossing
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	CrossingRig.put_beside_deck(crossing, body, 4.0)
	_run(riders, crossing.tuning.climb_hold_s + 0.3, true)
	_run(riders, STEP_S)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "back aboard before its circle ends")
	_run(riders, shark.data.circle_time_s.x + 2.0)
	assert_eq((shark.brain as EscortStrike).strikes, 0, "nobody struck")
	assert_eq(shark.state_name(), &"ESCORT")


# --- the whale ------------------------------------------------------------------------------------

func test_solo_the_whale_lifts_spirits_once_and_its_wake_rocks_the_raft() -> void:
	var riders := _crossing(&"cachalote", 180.0)
	var whale := _only(riders)
	if whale == null:
		fail_test("a whale rides along")
		return
	var crossing := riders.crossing
	var body := crossing.body_of(1)
	var integrity: float = crossing.integrity.value
	_run(riders, 20.0)
	assert_eq(whale.state_name(), &"BREATHE", "it breathes beside the raft")
	assert_almost_eq(body.meters.morale, 70.0, 0.01, "+20 Ánimo for seeing it")
	assert_almost_eq(crossing.integrity.value, integrity, 0.01, "no harm while it breathes")
	_run(riders, whale.data.circle_time_s.x + SurfaceDive.DIVE_S + 1.0)
	assert_true((whale.brain as SurfaceDive).waked, "it dived")
	assert_almost_eq(crossing.integrity.value, integrity - whale.data.vessel_damage, 0.01, "the wake takes integrity once")
	assert_almost_eq(body.meters.morale, 70.0, 0.01, "the Ánimo came once")
	assert_true(not is_instance_valid(whale) or whale.is_queued_for_deletion(), "gone under")
