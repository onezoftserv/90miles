extends GutTest
## detalles-de-la-fauna, one offline player throughout: aloe takes a jellyfish's sting away; a lit torch
## held away from the stove draws the needlefish off, and one held beside it does not; a navigator
## aboard has the bloom called with its side before it comes into sight, and nobody else does.

const STEP_S: float = 0.1
const F := DataEnums.ChainFamily
const B := DataEnums.DistanceBand
const FOGON: StringName = &"raft_fogon"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _riders(id: StringName, length_s: float, fitted: Array[StringName] = []) -> CrossingCreatures:
	var data := (GameState.content.get_entry(&"creatures", id) as CreatureData).duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, length_s, [] as Array[RefCounted], fitted)
	session.climate = WeatherManager.sky.climate
	crossing.body_of(1).climate = WeatherManager.sky.climate
	crossing.body_of(1).background_id = &"pescador"
	return CrossingCreatures.attach(crossing, F.COAST, B.FAR, [data] as Array[CreatureData])


func _run(riders: CrossingCreatures, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		riders.crossing.advance(STEP_S)
		for creature: Creature in riders.creatures():
			creature.advance(STEP_S)


func test_solo_aloe_takes_the_sting_away() -> void:
	var riders := _riders(&"medusas", 120.0)
	var body := riders.crossing.body_of(1)
	body.meters.set_status(DataEnums.Status.STUNG, true)
	body.inventory.add(&"aloe", 1)
	var slot: int = body.inventory.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == &"aloe")
	var words := load("res://resources/hud_text.tres") as HudText
	var aloe := GameState.content.get_entry(&"items", &"aloe") as ItemData
	var said: String = EffectLine.text(aloe.uses[0], body, null, words, "es")
	assert_string_starts_with(said, "Cura quemadura, sangrado y picada", "the row names them all")
	assert_eq(EffectLine.parts(aloe.uses[0], body, null, words, "es", false, true)[0], "Cura picada y más", "a row too short names the one they have")
	assert_lte(HudStyle.text_px(said), EffectLine.MAX_PX)
	assert_eq(ItemUser.check(body, slot, 0, null), ItemUser.Reason.OK, "a sting is worth an aloe")
	assert_true(ItemUser.use(body, slot, 0, null))
	assert_false(body.meters.has_status(DataEnums.Status.STUNG), "the sting is gone")


# The needlefish by a lit stove, the lone rider with a lit torch `tiles` east of the fire, its minute nearly up.
func _leap(tiles: float) -> Array:
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)
	var riders := _riders(&"agujon", 400.0, [FOGON] as Array[StringName])
	var crossing := riders.crossing
	crossing.stove.seed(crossing, {"lit": true, "burn_left_s": 900.0, "mounted": false, "ids": [] as Array[StringName], "spoiled": false, "fresh": [] as Array[float]})
	var body := crossing.body_of(1)
	PeopleRig.empty_hands(body)
	PeopleRig.hold(body, &"torch")
	body.global_position = LightLeap.fire_spot(crossing) + Vector2(tiles * CreatureNav.TILE, 0.0)
	var health: float = body.meters.health
	var fish := riders.creatures()[0]
	# Every roll comes up.
	var sure := fish.data.duplicate() as CreatureData
	sure.attack_chance_per_min = 1.0
	fish.data = sure
	var brain := fish.brain as LightLeap
	brain._lit_s = LightLeap.ROLL_S - 0.5
	for i: int in roundi(2.0 / STEP_S):
		crossing.advance(STEP_S)
		body.global_position = LightLeap.fire_spot(crossing) + Vector2(tiles * CreatureNav.TILE, 0.0)
		fish.advance(STEP_S)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "still aboard")
	return [brain.hits, brain.decoyed, health - body.meters.health]


func test_solo_a_torch_held_away_draws_the_needlefish_off() -> void:
	var away: Array = _leap(2.0)
	assert_eq([away[0], away[1]], [0, 1], "it leapt at the torch and hit nobody")
	assert_almost_eq(float(away[2]), 0.0, 0.5)


func test_solo_a_torch_beside_the_stove_draws_nothing_off() -> void:
	var near: Array = _leap(0.5)
	assert_eq([near[0], near[1]], [1, 0], "beside the fire the rider is hit, torch or not")


func _called(background: StringName, lane: float) -> Array:
	var riders := _riders(&"medusas", 120.0)
	var crossing := riders.crossing
	crossing.body_of(1).background_id = background
	_run(riders, STEP_S)
	var bloom := riders.creatures()[0]
	var brain := bloom.brain as DriftField
	brain.start_s = crossing.elapsed_s + DriftField.call_lead_s(crossing) * 0.5
	brain.lane = crossing.steer.position + lane
	_run(riders, STEP_S * 2.0)
	var seen := DriftField.called_on(crossing)
	return [seen == bloom, DriftField.side_of(bloom, crossing), riders, brain]


func test_solo_a_navigator_has_the_bloom_called() -> void:
	var ahead: Array = _called(&"maestro", 0.0)
	assert_true(ahead[0], "a Maestro alone reads the water")
	assert_eq(ahead[1], 0, "on the raft's own course")
	var brain := ahead[3] as DriftField
	_run(ahead[2], DriftField.call_lead_s((ahead[2] as CrossingCreatures).crossing))
	assert_eq(brain.history, [&"WAIT", &"CALLED", &"DRIFT"] as Array[StringName], "then it comes in as ever")
	var text := load("res://resources/crossing_text.tres") as CrossingText
	for line: PackedStringArray in [text.bloom_ahead, text.bloom_west, text.bloom_east]:
		assert_eq(line.size(), 2)


func test_solo_its_side_is_said() -> void:
	assert_eq(_called(&"maestro", 12.0)[1], 1, "to the east")
	assert_eq(_called(&"maestro", -12.0)[1], -1, "to the west")


func test_solo_without_a_navigator_nobody_calls_it() -> void:
	assert_false(_called(&"pescador", 0.0)[0], "it is seen when it comes in")
