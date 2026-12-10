extends GutTest
## island-threats "La cangrejera": the night raid run by the host's RaidDirector on real islands,
## offline, with exactly 1 player unless a test says otherwise. The test steps the director and the
## raiders by hand in 0.1 s steps, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const STEP_S: float = 0.1
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT
const DAWN: DataEnums.DayPhase = DataEnums.DayPhase.DAWN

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


# A solo session on `layout` as island `index` of the run at ramp `stage`, its one player on the
# landing with a full bag of health and no food.
func _island(index: int, stage: int, layout: IslandLayoutData = COAST_CAY, run_seed: int = 7) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state = {"run_seed": run_seed}
	spawner = CreatureSpawner.new()
	spawner.party_size = 1
	spawner.stage = stage
	spawner.journey_index = index
	session.add_child(spawner)
	spawner.setup(session, layout)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	raid = spawner.raid
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = IslandLayout.cell_center(spawner.built.solo_spawn)


func _extra_player(at: Vector2) -> PlayerBody:
	var other := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(other)
	other.player_input.enabled = false
	other.set_physics_process(false)
	other.global_position = at
	return other


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		raid.step(STEP_S)
		for raider: Creature in raid.raiders():
			raider.set_physics_process(false)
			raider.advance(STEP_S)


# Night falls and the rolled delay passes: the warning has just begun.
func _to_warning() -> void:
	spawner.apply_phase(NIGHT)
	assert_eq(raid.state, RaidDirector.Stage.WAITING)
	while raid.state == RaidDirector.Stage.WAITING:
		_run(STEP_S)
	assert_eq(raid.state, RaidDirector.Stage.WARNING)


func _raid_crabs() -> Array[Creature]:
	return spawner.creatures(tuning.raid_creature_id)


func _shallows_by_the_landing() -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_dist: float = INF
	for cell: Vector2i in spawner.built.terrain.cells:
		var dist: float = Vector2(cell - spawner.built.solo_spawn).length()
		if spawner.built.terrain.cells[cell] == DataEnums.Terrain.SHALLOWS and dist < best_dist:
			best = cell
			best_dist = dist
	return best


# --- the numbers (pure) --------------------------------------------------------------------------

func test_the_warning_is_24_s_shortens_3_s_a_stage_and_is_never_under_12() -> void:
	var expected: Array[float] = [24.0, 21.0, 18.0, 15.0, 12.0, 12.0, 12.0]
	for stage: int in expected.size():
		assert_eq(tuning.warning_for(stage), expected[stage], "stage %d" % stage)
	assert_gte(tuning.warning_for(0), 20.0)
	assert_eq(tuning.warning_for(40), 12.0)


func test_one_players_wave_is_the_base_2_then_4_5_6_7_by_stage() -> void:
	var expected: Array[int] = [2, 4, 5, 6, 7]
	for stage: int in expected.size():
		assert_eq(tuning.wave(stage, [false]), expected[stage], "stage %d" % stage)
		assert_eq(tuning.wave(stage, [false]), tuning.wave_for_one(stage), "solo is the base number")


func test_the_wave_is_per_player_with_a_discount_for_standing_together() -> void:
	var near := Vector2(100.0, 100.0)
	var far := Vector2(100.0 + 20.0 * 16.0, 100.0)
	var apart: Array[Vector2] = [near, far]
	var together: Array[Vector2] = [near, near + Vector2(3.0 * 16.0, 0.0)]
	assert_eq(tuning.grouped_flags([near]), [false] as Array[bool], "one player is never discounted")
	assert_eq(tuning.grouped_flags(apart), [false, false] as Array[bool])
	assert_eq(tuning.grouped_flags(together), [true, true] as Array[bool])
	assert_eq(tuning.wave(1, tuning.grouped_flags(apart)), 8, "two apart at stage 1: 4 each")
	assert_eq(tuning.wave(1, tuning.grouped_flags(together)), 6, "two together: 3 each")
	assert_eq(tuning.wave(4, [true, true, true, true]), 21, "four together at stage 4")
	assert_eq(tuning.wave(4, [false, false, false, false]), 24, "four apart: 28, capped at wave_max")
	assert_eq(tuning.wave(4, [true, true, false]), 18, "a pair and a loner: 5.25 + 5.25 + 7")


func test_the_nest_adds_2_a_night_for_3_nights() -> void:
	assert_eq(tuning.wave(1, [false], 0), 4)
	assert_eq(tuning.wave(1, [false], 1), 6)
	assert_eq(tuning.wave(1, [false], 3), 10)
	assert_eq(tuning.wave(1, [false], 9), 10, "it stops growing")


func test_the_raids_rolls_repeat_for_a_run_seed_and_island() -> void:
	var a := RaidDirector.raid_stream(11, &"coast_cay")
	var b := RaidDirector.raid_stream(11, &"coast_cay")
	var c := RaidDirector.raid_stream(12, &"coast_cay")
	var first: float = a.randf()
	assert_eq(b.randf(), first)
	assert_ne(c.randf(), first)


# --- the nest ------------------------------------------------------------------------------------

func test_the_nest_is_dug_in_scrub_away_from_the_landing_and_the_shore() -> void:
	for layout: IslandLayoutData in [COAST_CAY, SANDBAR]:
		var built := IslandLayout.build(layout)
		var cell: Vector2i = RaidDirector.nest_cell(built, tuning)
		assert_eq(built.terrain.terrain_at(cell), DataEnums.Terrain.SCRUB, String(layout.id))
		assert_gte(built.walk_distances_from(built.solo_spawn)[cell], tuning.nest_min_landing_tiles, String(layout.id))
		for step: Vector2i in CreatureNav.STEPS_8:
			assert_false(TerrainQuery.is_water(built.terrain.terrain_at(cell + step)), String(layout.id))
		assert_eq(RaidDirector.nest_cell(IslandLayout.build(layout), tuning), cell, "the same cell every time")


func test_the_nest_is_dug_on_generated_reefs() -> void:
	for run_seed: int in range(1, 13):
		var island := ReefSamples.island(run_seed)
		var cell: Vector2i = RaidDirector.nest_cell(island.built, tuning)
		assert_true(cell.x >= 0, "seed %d has a nest" % run_seed)
		if cell.x < 0:
			continue
		assert_false(TerrainQuery.is_water(island.built.terrain.terrain_at(cell)))
		assert_gte(island.built.walk_distances_from(island.built.solo_spawn)[cell], tuning.nest_min_landing_tiles)


func test_solo_island_1_has_no_nest_and_no_raid() -> void:
	_island(1, 0, SANDBAR)
	assert_null(raid.nest)
	assert_eq(spawner.creatures(tuning.nest_creature_id).size(), 0)
	spawner.apply_phase(NIGHT)
	_run(400.0)
	assert_eq(raid.state, RaidDirector.Stage.IDLE)
	assert_eq(_raid_crabs().size(), 0)
	assert_eq(body.meters.health, 100.0)


func test_solo_island_2_has_one_nest_and_a_token_raid_of_2() -> void:
	_island(2, 0)
	assert_eq(spawner.creatures(tuning.nest_creature_id).size(), 1)
	assert_eq(raid.nest.state_name(), &"QUIET")
	spawner.apply_phase(DataEnums.DayPhase.DAY)
	_run(400.0)
	assert_eq(_raid_crabs().size(), 0, "no raid by day")
	_to_warning()
	assert_eq(_raid_crabs().size(), 2)
	assert_eq(raid.nest.state_name(), &"STIRRING")


# --- the warning and the wave --------------------------------------------------------------------

func test_solo_the_warning_comes_20_to_60_s_into_the_night_and_precedes_the_wave_by_its_lead() -> void:
	_island(3, 1)
	body.inventory.add(&"coco", 1)
	# 2026-12-10, landing-grace: the roll alone applies to a party past its first 150 s here.
	_run(tuning.landing_grace_s)
	spawner.apply_phase(NIGHT)
	assert_between(raid.left_s, tuning.night_delay_s.x, tuning.night_delay_s.y)
	assert_eq(_raid_crabs().size(), 0)
	while raid.state == RaidDirector.Stage.WAITING:
		_run(STEP_S)
	assert_almost_eq(raid.left_s, 21.0, 0.001, "stage 1")
	var crabs := _raid_crabs()
	assert_eq(crabs.size(), 4)
	var starts: Array[Vector2] = []
	for crab: Creature in crabs:
		starts.append(crab.position)
		assert_lte(crab.position.distance_to(raid.nest.position), 3.0 * 16.0, "they come out at the nest")
	_run(20.8)
	for i: int in crabs.size():
		assert_eq(crabs[i].state_name(), &"GATHER", "still gathered 20.8 s in")
		assert_eq(crabs[i].position, starts[i])
	assert_eq(body.meters.health, 100.0)
	_run(0.5)
	assert_eq(raid.state, RaidDirector.Stage.RAID)
	for crab: Creature in crabs:
		assert_ne(crab.state_name(), &"GATHER", "released after the lead")


func test_solo_the_wave_at_stage_4_is_7_and_the_same_run_rolls_the_same_delay() -> void:
	_island(6, 4)
	spawner.apply_phase(NIGHT)
	var delay: float = raid.left_s
	while raid.state == RaidDirector.Stage.WAITING:
		_run(STEP_S)
	assert_eq(_raid_crabs().size(), 7)
	assert_eq(raid.last_wave, 7)
	session.queue_free()
	_island(6, 4)
	spawner.apply_phase(NIGHT)
	assert_eq(raid.left_s, delay)


func test_the_director_counts_the_party_as_it_stands_when_the_warning_starts() -> void:
	_island(3, 1)
	_extra_player(body.global_position + Vector2(3.0 * 16.0, 0.0))
	_to_warning()
	assert_eq(_raid_crabs().size(), 6, "two together at stage 1")
	var quarries: Dictionary = {}
	for crab: Creature in _raid_crabs():
		quarries[(crab.brain as NightRaid).quarry] = true
	assert_eq(quarries.size(), 2, "the wave is dealt round the party")


func test_two_players_apart_draw_a_full_wave_each() -> void:
	_island(3, 1)
	_extra_player(body.global_position + Vector2(12.0 * 16.0, 0.0))
	_to_warning()
	assert_eq(_raid_crabs().size(), 8)


# --- surviving it, alone -------------------------------------------------------------------------

func test_solo_a_full_health_player_who_does_nothing_survives_a_stage_4_raid_hurt() -> void:
	_island(6, 4)
	body.inventory.add(&"coco", 2)
	_to_warning()
	_run(tuning.warning_for(4) + tuning.raid_length_s + 60.0)
	assert_false(body.meters.dead)
	assert_false(body.meters.downed)
	assert_lt(body.meters.health, 100.0, "hurt")
	assert_gte(body.meters.health, 100.0 - 7.0 * 2.0 * 3.0, "at most 2 bites of 3 from each of 7")
	assert_eq(body.inventory.count_id(&"coco"), 0, "and the food is gone")
	assert_eq(_raid_crabs().size(), 0, "every raider went home")
	assert_eq(raid.state, RaidDirector.Stage.IDLE)
	assert_eq(raid.nest.state_name(), &"QUIET")


func test_solo_a_player_standing_in_the_shallows_sits_out_a_stage_4_raid_untouched() -> void:
	_island(6, 4)
	body.inventory.add(&"coco", 2)
	_to_warning()
	body.global_position = IslandLayout.cell_center(_shallows_by_the_landing())
	_run(tuning.warning_for(4) + tuning.raid_length_s + 60.0)
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)
	assert_eq(_raid_crabs().size(), 0, "called home after raid_length_s")
	assert_eq(raid.state, RaidDirector.Stage.IDLE)


func test_solo_dawn_calls_the_wave_home() -> void:
	_island(3, 1)
	body.inventory.add(&"coco", 1)
	body.global_position = IslandLayout.cell_center(_shallows_by_the_landing())
	_to_warning()
	_run(tuning.warning_for(1) + 5.0)
	assert_eq(raid.state, RaidDirector.Stage.RAID)
	spawner.apply_phase(DAWN)
	_run(60.0)
	assert_eq(_raid_crabs().size(), 0)
	assert_eq(raid.state, RaidDirector.Stage.IDLE)


func test_solo_dawn_during_the_warning_sends_the_wave_back_in() -> void:
	_island(3, 1)
	_to_warning()
	spawner.apply_phase(DAWN)
	assert_eq(_raid_crabs().size(), 0)
	assert_eq(raid.state, RaidDirector.Stage.IDLE)
	assert_eq(raid.nest.state_name(), &"QUIET")


# --- the nest grows and is kicked in -------------------------------------------------------------

func test_solo_each_night_grows_the_next_wave_by_2_and_a_kick_by_day_resets_it() -> void:
	_island(3, 1)
	body.global_position = IslandLayout.cell_center(_shallows_by_the_landing())
	_to_warning()
	assert_eq(_raid_crabs().size(), 4, "the first night: the base")
	spawner.apply_phase(DAWN)
	assert_eq(raid.nights(), 1)
	_to_warning()
	assert_eq(_raid_crabs().size(), 6, "the second night: 2 more")
	spawner.apply_phase(DAWN)
	assert_eq(raid.nights(), 2)
	spawner.apply_phase(DataEnums.DayPhase.DAY)
	# By day the player walks up and kicks it in: a 3 s hold.
	var nest := raid.nest
	assert_eq(nest.interactable.hold_time_s, 3.0)
	assert_eq(nest.interactable.prompt_id, &"kick_nest")
	assert_true(nest.brain.can_interact(nest))
	body.global_position = nest.position + Vector2(16.0, 0.0)
	nest.interactable.interacted.emit(body)
	assert_eq(raid.nights(), 0)
	assert_eq(nest.state_name(), &"KICKED")
	assert_false(nest.brain.can_interact(nest), "once a day")
	assert_eq(body.meters.energy, 100.0 - tuning.kick_energy)
	assert_eq(body.inventory.count_id(&"crab_raw"), 3, "1, and 1 more per night it had grown")
	nest.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"crab_raw"), 3, "a kicked nest pays nothing more")
	body.global_position = IslandLayout.cell_center(_shallows_by_the_landing())
	_to_warning()
	assert_eq(_raid_crabs().size(), 4, "the third night: the base again")


func test_solo_the_kick_is_refused_without_the_energy_from_too_far_and_while_it_stirs() -> void:
	_island(3, 1)
	var nest := raid.nest
	body.global_position = nest.position + Vector2(16.0, 0.0)
	body.meters.energy = tuning.kick_energy - 1.0
	assert_false(nest.shoo(body), "too tired")
	body.meters.energy = 100.0
	body.global_position = nest.position + Vector2(5.0 * 16.0, 0.0)
	assert_false(nest.shoo(body), "out of reach")
	body.global_position = IslandLayout.cell_center(_shallows_by_the_landing())
	_to_warning()
	body.global_position = nest.position + Vector2(16.0, 0.0)
	assert_false(nest.brain.can_interact(nest))
	assert_false(nest.shoo(body), "not while the crabs are coming out")
	assert_eq(body.meters.energy, 100.0)
	assert_eq(body.inventory.count_id(&"crab_raw"), 0)


# --- landing-grace -------------------------------------------------------------------------------

func test_solo_a_night_landing_gets_its_grace_before_the_warning() -> void:
	assert_eq(tuning.landing_grace_s, 150.0)
	_island(2, 0)
	spawner.apply_phase(NIGHT)
	assert_eq(raid.state, RaidDirector.Stage.WAITING)
	assert_almost_eq(raid.left_s, 150.0, 0.001, "the grace, not the 20 to 60 s roll")
	_run(149.0)
	assert_eq(raid.state, RaidDirector.Stage.WAITING, "still quiet")
	_run(1.5)
	assert_eq(raid.state, RaidDirector.Stage.WARNING)


func test_solo_a_party_long_on_the_island_gets_the_rolled_delay() -> void:
	_island(2, 0)
	_run(200.0)
	spawner.apply_phase(NIGHT)
	assert_between(raid.left_s, tuning.night_delay_s.x, tuning.night_delay_s.y)


func test_solo_what_is_left_of_the_grace_counts() -> void:
	_island(2, 0)
	_run(120.0)
	spawner.apply_phase(NIGHT)
	assert_between(raid.left_s, 30.0, tuning.night_delay_s.y, "30 s of grace left, or a longer roll")
	assert_gte(raid.left_s, 30.0 - 0.001)
