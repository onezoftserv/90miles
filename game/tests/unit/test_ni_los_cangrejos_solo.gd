extends GutTest
## ni-los-cangrejos (creatures-ai "No raid in the hurricane"): while the hurricane blows the nest sends nobody
## out, a wave that stands at it goes in, one that is out goes home, and the night's raid comes after the storm.
## 1 player offline. The test steps the director and the raiders by hand in 0.1 s steps.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const STEP_S: float = 0.1

var session: CoopSession
var spawner: CreatureSpawner
var raid: RaidDirector
var body: PlayerBody
var tuning: ThreatTuning = load(ThreatTuning.STANDARD_PATH) as ThreatTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	NetManager.leave()


func test_solo_the_hurricane_holds_the_raid_and_the_wait_goes_on_after_it() -> void:
	_island()
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	var wait_s: float = raid.left_s
	assert_gt(wait_s, 0.0)
	_sky(&"huracan")
	_run(wait_s + 60.0)
	assert_eq(raid.state, RaidDirector.Stage.WAITING, "nobody comes out")
	assert_eq(_raid_crabs().size(), 0)
	assert_almost_eq(raid.left_s, wait_s, 0.001, "the storm is not counted")
	_sky(&"calm")
	_run(wait_s + 0.2)
	assert_eq(raid.state, RaidDirector.Stage.WARNING, "the night's raid comes after the storm")
	assert_eq(_raid_crabs().size(), tuning.wave_for_one(3))


func test_solo_a_wave_standing_at_the_nest_goes_in_and_comes_back_after_the_storm() -> void:
	_island()
	_to_warning()
	_run(1.0)
	_sky(&"huracan")
	_run(0.1)
	assert_eq(raid.state, RaidDirector.Stage.WAITING)
	assert_eq(_raid_crabs().size(), 0, "the wave went in")
	_run(120.0)
	assert_eq(raid.state, RaidDirector.Stage.WAITING)
	assert_eq(body.meters.health, body.meters.health_max, "nobody bitten")
	_sky(&"calm")
	_run(tuning.night_delay_s.x + 0.2)
	assert_eq(raid.state, RaidDirector.Stage.WARNING, "warned again, with its whole warning")
	assert_almost_eq(raid.left_s, tuning.warning_for(3), 0.3)


func test_solo_a_wave_that_is_out_goes_home() -> void:
	_island()
	_to_warning()
	_run(tuning.warning_for(3) + 1.0)
	assert_eq(raid.state, RaidDirector.Stage.RAID)
	_sky(&"huracan")
	_run(0.2)
	for raider: Creature in raid.raiders():
		assert_eq(raider.state_id, NightRaid.State.RETREAT, "on its way home")
	_run(60.0)
	assert_eq(raid.state, RaidDirector.Stage.IDLE)
	assert_eq(_raid_crabs().size(), 0)


func test_solo_any_other_weather_holds_nothing() -> void:
	_island()
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	_sky(&"squall")
	_run(raid.left_s + 0.2)
	assert_eq(raid.state, RaidDirector.Stage.WARNING)


func _sky(id: StringName) -> void:
	spawner.world.weather_override = GameState.content.get_entry(&"weather", id) as WeatherData
	assert_not_null(spawner.world.weather_override, String(id))


# Island 5 of a run at ramp stage 3, its one player on the landing with no food.
func _island() -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state = {"run_seed": 7}
	spawner = CreatureSpawner.new()
	spawner.party_size = 1
	spawner.stage = 3
	spawner.journey_index = 5
	session.add_child(spawner)
	spawner.setup(session, COAST_CAY)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	raid = spawner.raid
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = IslandLayout.cell_center(spawner.built.solo_spawn)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		raid.step(STEP_S)
		for raider: Creature in raid.raiders():
			raider.set_physics_process(false)
			raider.advance(STEP_S)


func _to_warning() -> void:
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	_run(raid.left_s + 0.1)
	assert_eq(raid.state, RaidDirector.Stage.WARNING)


func _raid_crabs() -> Array[Creature]:
	return spawner.creatures(tuning.raid_creature_id)
