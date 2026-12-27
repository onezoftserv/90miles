extends GutTest
## nido-bajo-agua (creatures-ai "A nest under water"): the night raid of an island whose nest the sea has
## covered, with exactly 1 player, offline. The director is stepped by hand, and the sea comes in on the
## creatures' ground cell by cell, as the island's tide does it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const STEP_S: float = 0.1
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT

var session: CoopSession
var spawner: CreatureSpawner
var raid: RaidDirector
var tuning: ThreatTuning = load(ThreatTuning.STANDARD_PATH) as ThreatTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state = {"run_seed": 7}
	spawner = CreatureSpawner.new()
	spawner.party_size = 1
	spawner.stage = 1
	spawner.journey_index = 3
	session.add_child(spawner)
	spawner.setup(session, COAST_CAY)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	raid = spawner.raid
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = IslandLayout.cell_center(spawner.built.solo_spawn)


func after_each() -> void:
	NetManager.leave()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		raid.step(STEP_S)
		for raider: Creature in raid.raiders():
			raider.set_physics_process(false)
			raider.advance(STEP_S)


# The sea over the whole cay (`over`), or gone from it again.
func _sea(over: bool) -> void:
	for cell: Vector2i in spawner.built.terrain.cells:
		var kind: DataEnums.Terrain = spawner.built.terrain.terrain_at(cell)
		if not TerrainQuery.is_water(kind):
			spawner.nav.set_tide_cell(cell, DataEnums.Terrain.SHALLOWS if over else kind)


func _to_warning() -> void:
	spawner.apply_phase(NIGHT)
	for i: int in 3000:
		if raid.state != RaidDirector.Stage.WAITING:
			break
		_run(STEP_S)
	assert_eq(raid.state, RaidDirector.Stage.WARNING)


func test_solo_nothing_comes_out_of_a_nest_under_water_until_it_is_dry() -> void:
	_sea(true)
	assert_true(raid.is_drowned())
	spawner.apply_phase(NIGHT)
	_run(tuning.landing_grace_s + tuning.night_delay_s.y + 30.0)
	assert_eq(raid.state, RaidDirector.Stage.WAITING, "it waits")
	assert_eq(raid.raiders().size(), 0, "and nobody hears of crabs over open water")
	_sea(false)
	_run(tuning.landing_grace_s + tuning.night_delay_s.y + 1.0)
	assert_gt(raid.raiders().size(), 0, "the sand is back, and so are they")


func test_solo_a_warning_the_sea_covers_is_called_off() -> void:
	_to_warning()
	assert_gt(raid.raiders().size(), 0)
	_sea(true)
	_run(STEP_S)
	assert_eq(raid.raiders().size(), 0, "none stands gathered, so no HUD says they come")
	assert_eq(raid.state, RaidDirector.Stage.WAITING)
	assert_eq(raid.nest.state_name(), &"QUIET")


func test_solo_a_wave_whose_nest_goes_under_is_over() -> void:
	_to_warning()
	_run(tuning.warning_for(1) + 2.0)
	assert_eq(raid.state, RaidDirector.Stage.RAID)
	assert_gt(raid.raiders().size(), 0)
	_sea(true)
	_run(NightRaid.DIG_IN_S + 1.0)
	assert_eq(raid.raiders().size(), 0, "they dig in where they stand")
	assert_eq(raid.state, RaidDirector.Stage.IDLE)


func test_solo_a_dry_nest_raids_as_ever() -> void:
	assert_false(raid.is_drowned())
	_to_warning()
	assert_eq(raid.raiders().size(), tuning.wave_for_one(1))
