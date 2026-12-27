extends GutTest
## la-ultima-mirada, the last look at whole runs with every group of motion in: with exactly 1 player, offline, the fish
## that leaves the hull goes down into the sea and is not there one frame and gone the next; and a swell that runs along
## a row of boards lifts the first as it lands and each of the others as it gets there.

const STEP_S: float = 0.1
const WEST: int = CrossingBeat.Side.WEST


func before_each() -> void:
	NetManager.start_solo()
	FixtureRoutes.put_in()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)


func after_each() -> void:
	FixtureRoutes.take_out()
	WeatherManager.stop()
	NetManager.leave()


# A 1-player raft crossing with `id` riding along for sure.
func _with(id: StringName, fitted: Array[StringName] = []) -> CrossingCreatures:
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 180.0, [] as Array[RefCounted], fitted)
	crossing.body_of(1).climate = WeatherManager.sky.climate
	var data := (GameState.content.get_entry(&"creatures", id) as CreatureData).duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	return CrossingCreatures.attach(crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [data] as Array[CreatureData])


# How much of `fish` is seen as it leaves, a number a step: 1 as it swims, 0 when nothing shows. It ends as the host
# takes it away.
func _seen_leaving(fish: Creature, riders: CrossingCreatures) -> PackedFloat32Array:
	var look := fish.get_node(^"Look") as CreatureLook
	look.set_process(false)
	var seen := PackedFloat32Array()
	for _step: int in 60:
		look.step(STEP_S)
		var water := look.sprite.material as ShaderMaterial
		seen.append(float(water.get_shader_parameter(&"under_water")) / look.art.entry(fish.data.id).under_water if look.sprite.visible else 0.0)
		riders.crossing.advance(STEP_S)
		fish.advance(STEP_S)
		if fish.is_queued_for_deletion():
			break
	return seen


func _goes_down(seen: PackedFloat32Array, who: String) -> void:
	assert_eq(seen[0], 1.0, "%s, whole as it turns away" % who)
	for index: int in range(1, seen.size()):
		assert_between(seen[index - 1] - seen[index], 0.0, 0.2, "%s goes a step at a time" % who)
	assert_eq(seen[-1], 0.0, "%s is not seen when the host takes it away" % who)


func test_the_shooed_remora_goes_down_into_the_sea() -> void:
	var riders := _with(&"remora")
	var remora: Creature = riders.creatures()[0]
	for _step: int in 200:
		riders.crossing.advance(STEP_S)
		remora.advance(STEP_S)
		if remora.state_name() == &"CLING":
			break
	assert_eq(remora.state_name(), &"CLING")
	var look := remora.get_node(^"Look") as CreatureLook
	look.step(STEP_S)
	assert_true(remora.shoo(riders.crossing.body_of(1)))
	_goes_down(_seen_leaving(remora, riders), "the remora")


func test_the_needlefish_goes_down_as_the_day_comes() -> void:
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	var riders := _with(&"agujon")
	var fish: Creature = riders.creatures()[0]
	fish.advance(STEP_S)
	var look := fish.get_node(^"Look") as CreatureLook
	look.step(STEP_S)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	fish.advance(STEP_S)
	assert_eq(fish.state_name(), &"GONE")
	_goes_down(_seen_leaving(fish, riders), "the needlefish")


# When each board of a row of `riders` is first lifted by a swell that lands at 20 s, from the west to the east.
func _lifted(riders: int) -> PackedFloat32Array:
	var crossing := CrossingRig.make(self, &"test_board", riders, 100.0, 60.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, WEST)])
	var ride := CrossingRide.of(crossing)
	ride.set_process(false)
	var when := PackedFloat32Array()
	when.resize(riders)
	when.fill(-1.0)
	while crossing.elapsed_s < 27.0:
		ride.step(STEP_S)
		for index: int in riders:
			if when[index] < 0.0 and ride.water_px(index) != 0:
				when[index] = crossing.elapsed_s
		crossing.advance(STEP_S)
	return when


func test_a_row_of_boards_rises_as_the_crest_gets_to_each() -> void:
	var alone: PackedFloat32Array = _lifted(1)
	assert_almost_eq(alone[0], 20.0, 1.0, "a lone board as the crest lands")
	var row: PackedFloat32Array = _lifted(4)
	assert_almost_eq(row[0], alone[0], STEP_S * 1.5, "so does the first of four")
	var crossing := CrossingRig.make(self, &"test_board", 4, 100.0, 60.0, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, WEST)])
	var beat := crossing.plan.events[0] as CrossingBeat
	for index: int in range(1, 4):
		var apart: float = CrossingRide.hull_rect(crossing, index).get_center().x - CrossingRide.hull_rect(crossing, 0).get_center().x
		assert_almost_eq(row[index] - row[0], apart / CrossingSwellLook.speed_px(crossing, beat), STEP_S * 1.5, "board %d as the crest gets there" % index)
