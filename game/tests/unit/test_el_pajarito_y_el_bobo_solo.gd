extends GutTest
## el-pajarito-y-el-bobo: the crossing's two harmless birds (BESTIARY #37 and #38), one offline
## player throughout.
##
## - both load as ambient visitors with their own art and a crossing rule that leaves the coast out
## - the songbird rides mid and far crossings at dawn; the booby any crossing past the coast
## - each one seen lifts Ánimo 5, once that day
## - a noise that reaches the songbird sends it off; one that falls short does not; the booby stays
## - the squall sends the booby off and leaves the rider, the cargo and the raft untouched

const STEP_S: float = 0.1
const B := DataEnums.DistanceBand
const F := DataEnums.ChainFamily
const P := DataEnums.DayPhase
const BIRDS: Array[StringName] = [&"pajarito", &"pajaro_bobo"]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	# The sky's clock starts at dawn.
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)


func after_each() -> void:
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)
	WeatherManager.stop()
	NetManager.leave()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# A shipped bird whose crossing rules all come up (chance 1.0).
func _sure(id: StringName) -> CreatureData:
	var data := _data(id).duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	return data


func _ids(placed: Array[CreatureData]) -> Array[String]:
	var ids: Array[String] = []
	for data: CreatureData in placed:
		ids.append(String(data.id))
	return ids


func _roll(band: DataEnums.DistanceBand, phase: DataEnums.DayPhase, weather: StringName = &"calm") -> Array[String]:
	var pool: Array[CreatureData] = []
	for id: StringName in BIRDS:
		pool.append(_sure(id))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return _ids(CrossingCreatures.roll(pool, F.COAST, band, phase, weather, rng, 2, RunRecord.new()))


# A 1-player mid raft crossing at dawn with both birds riding along for sure; the rider at Ánimo 50.
func _crossing(length_s: float = 90.0) -> CrossingCreatures:
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, length_s)
	var body := crossing.body_of(1)
	body.climate = WeatherManager.sky.climate
	body.meters.morale = 50.0
	return CrossingCreatures.attach(crossing, F.COAST, B.MID, [_sure(&"pajarito"), _sure(&"pajaro_bobo")] as Array[CreatureData])


func _run(riders: CrossingCreatures, seconds: float) -> void:
	var crossing := riders.crossing
	var creatures := riders.creatures()
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		for node: Creature in creatures:
			if is_instance_valid(node) and not node.is_queued_for_deletion():
				node.advance(STEP_S)


func _by_id(riders: CrossingCreatures, id: StringName) -> Creature:
	for creature: Creature in riders.creatures():
		if creature.data.id == id:
			return creature
	return null


# --- data and the roll ----------------------------------------------------------------------------

func test_both_load_as_ambient_visitors_with_art_and_a_crossing_rule() -> void:
	for id: StringName in BIRDS:
		var data := _data(id)
		assert_not_null(data, "%s loads" % id)
		if data == null:
			continue
		assert_eq(data.behavior, CreatureData.Behavior.AMBIENT, "%s runs the ambient machine" % id)
		assert_eq(data.disposition, CreatureData.Disposition.PASSIVE)
		assert_true(data.follows_vessel)
		assert_eq(data.damage, 0.0)
		assert_eq(data.domains, [CreatureData.Domain.AIR] as Array[CreatureData.Domain])
		assert_not_null(data.sprite_frames, "%s has frames" % id)
		assert_eq(CreatureArt.frames_problems(data), PackedStringArray())
		assert_false(data.sight_line_es.is_empty(), "%s has a sight line" % id)
		assert_eq(data.sighting_effects.size(), 1)
		var cheer: EffectData = data.sighting_effects[0]
		assert_eq(cheer.amount, 5.0, "%s lifts Ánimo 5" % id)
		assert_eq(cheer.limit, EffectData.Limit.ONCE_PER_DAY, "once a day")
		assert_eq(data.spawn_rules.size(), 1)
		for rule: CreatureSpawnRuleData in data.spawn_rules:
			assert_eq(rule.context, DataEnums.SceneContext.CROSSING, "%s rides crossings only" % id)
			assert_false(rule.distance_bands.has(B.COAST), "%s never rides off the coast islands" % id)
	assert_almost_eq(_data(&"pajarito").spawn_rules[0].chance, 0.1, 0.0001)
	assert_almost_eq(_data(&"pajaro_bobo").spawn_rules[0].chance, 0.15, 0.0001)
	assert_not_null(Ambient.noise_counter(_data(&"pajarito")), "the songbird flies off at a noise")
	assert_null(Ambient.noise_counter(_data(&"pajaro_bobo")), "the booby does not")


func test_the_songbird_rides_mid_and_far_at_dawn_and_the_booby_any_crossing_past_the_coast() -> void:
	assert_eq(_roll(B.COAST, P.DAWN), [] as Array[String], "nothing off the coast islands")
	assert_eq(_roll(B.MID, P.DAWN), ["pajarito", "pajaro_bobo"] as Array[String])
	assert_eq(_roll(B.FAR, P.DAWN), ["pajarito", "pajaro_bobo"] as Array[String])
	assert_eq(_roll(B.MID, P.DAY), ["pajaro_bobo"] as Array[String], "the songbird comes only at dawn")
	assert_eq(_roll(B.FAR, P.NIGHT), ["pajaro_bobo"] as Array[String])
	assert_eq(_roll(B.FINAL, P.DAWN), ["pajaro_bobo"] as Array[String], "the final crossing has no songbird")


# --- on the crossing ------------------------------------------------------------------------------

func test_solo_both_reach_the_deck_and_each_lifts_animo_once_that_day() -> void:
	var riders := _crossing()
	var body := riders.crossing.body_of(1)
	var health: float = body.meters.health
	assert_eq(riders.creatures().size(), 2, "a mid crossing at dawn places both")
	_run(riders, 6.0)
	for creature: Creature in riders.creatures():
		assert_true(creature.brain is Ambient, "%s runs the ambient machine" % creature.data.id)
		assert_eq(creature.state_name(), &"STAY", "%s is at its station" % creature.data.id)
	assert_eq(body.meters.morale, 60.0, "+5 for each, once that day")
	_run(riders, 20.0)
	assert_eq(body.meters.morale, 60.0, "and no more")
	assert_eq(body.meters.health, health)
	assert_eq(riders.crossing.integrity.value, 100.0)


func test_solo_a_noise_on_the_raft_sends_the_songbird_off_and_the_booby_stays() -> void:
	var riders := _crossing()
	var session := riders.crossing.session()
	var songbird := _by_id(riders, &"pajarito")
	var booby := _by_id(riders, &"pajaro_bobo")
	_run(riders, 6.0)
	assert_eq(songbird.state_name(), &"STAY")
	session.events.make_noise(riders.crossing.deck_center(), 4.0, &"test")
	_run(riders, 0.2)
	assert_eq(songbird.state_name(), &"LEAVE", "a noise on the raft sends it off")
	_run(riders, 5.0)
	assert_true(songbird.is_queued_for_deletion(), "gone within 5 s")
	assert_eq(booby.state_name(), &"STAY", "the booby has no noise rule")


func test_solo_a_noise_that_falls_short_leaves_the_songbird_asleep() -> void:
	var riders := _crossing()
	var session := riders.crossing.session()
	var songbird := _by_id(riders, &"pajarito")
	_run(riders, 6.0)
	var far := songbird.position + Vector2(20.0 * CreatureNav.TILE, 0.0)
	session.events.make_noise(far, 3.0, &"test")
	_run(riders, 1.0)
	assert_eq(songbird.state_name(), &"STAY", "a noise 20 tiles off with a 3-tile reach is not heard")
	assert_false((songbird.brain as Ambient).heard)


func test_solo_the_squall_sends_the_booby_off_and_touches_nothing() -> void:
	var riders := _crossing(60.0)
	var body := riders.crossing.body_of(1)
	body.inventory.add(&"coco", 2)
	var held: int = body.inventory.count_tag(DataEnums.ItemTag.FOOD)
	var health: float = body.meters.health
	var booby := _by_id(riders, &"pajaro_bobo")
	_run(riders, 6.0)
	assert_eq(booby.state_name(), &"STAY")
	WeatherManager.sky.weather.apply(&"squall", 100.0, &"", -1.0)
	_run(riders, 0.2)
	assert_eq(booby.state_name(), &"LEAVE", "the squall sends the booby off")
	_run(riders, 5.0)
	assert_true(booby.is_queued_for_deletion(), "gone within 5 s")
	assert_eq(body.inventory.count_tag(DataEnums.ItemTag.FOOD), held, "nothing taken")
	assert_eq(body.meters.health, health)
	assert_eq(riders.crossing.integrity.value, 100.0, "the raft untouched")
