extends GutTest
## smouldering-scrub, with exactly 1 player, offline (no hosting, no port, no second peer): the
## numbers are data; when the sky lets scrub catch; where the patch starts; one patch at most; a
## lone player stamps it out with a hold; left alone it flares and is smoke a patrol sees by the
## rule it sees a fire's; a squall puts it out; and it burns out. The keeper is stepped by hand.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const DAY := DataEnums.DayPhase.DAY
const TILE: float = 16.0
const STEP_S: float = 0.5

var session: CoopSession
var me: PlayerBody
var keeper: LightKeeper
var grid: GridTerrain
var tuning: SmoulderTuning
var calm: WeatherData
var squall: WeatherData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	calm = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	squall = GameState.content.get_entry(&"weather", &"squall") as WeatherData
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	# A 30x12 beach on deep water with a block of scrub at x 20..25, y 2..7. The player stands at (4, 5).
	grid = GridTerrain.new()
	grid.default_terrain = T.DEEP
	grid.fill_rect(Rect2i(0, 0, 30, 12), T.BEACH)
	grid.fill_rect(Rect2i(20, 2, 6, 6), T.SCRUB)
	session.terrain = grid
	me.terrain = grid
	me.position = Vector2(4.5, 5.5) * TILE
	keeper = LightKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.smoulder_tuning = SmoulderTuning.standard().duplicate() as SmoulderTuning
	tuning = keeper.smoulder_tuning
	keeper.island_index_override = 3
	keeper.rng.seed = 11
	session.climate = ClimateState.new()
	session.climate.phase = DAY
	session.climate.midday = true
	session.climate.weather_id = &"calm"


func after_each() -> void:
	NetManager.leave()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		keeper.step(STEP_S)


func _patches() -> Array[SmoulderPatch]:
	var found: Array[SmoulderPatch] = []
	for node: Node in keeper.get_children():
		if node is SmoulderPatch and not node.is_queued_for_deletion():
			found.append(node as SmoulderPatch)
	return found


# --- data and rules -----------------------------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	var standard := SmoulderTuning.standard()
	assert_eq(standard.max_per_day, 1)
	assert_gt(standard.chance_near_fire, standard.chance_random, "a fire that burned makes it likelier")
	assert_lt(standard.chance_random, 0.2, "by itself it is rare")
	assert_gt(standard.window_s, standard.stamp_hold_s * 5.0, "time to walk over and stamp it")
	assert_true(standard.terrain.has(T.SCRUB))
	assert_gte(standard.first_island_index, 2, "never on the first island")
	var words := HudText.load_default()
	assert_eq(words.prompt_verb(SmoulderPatch.PROMPT_ID, "es"), "Pisar")
	assert_eq(words.prompt_label(SmoulderPatch.PROMPT_ID, "es"), "el humo")
	assert_eq(words.prompt_verb(SmoulderPatch.PROMPT_ID, "en"), "Stamp out")


func test_the_sky_lets_scrub_catch_only_at_midday_in_dry_heat() -> void:
	assert_true(SmoulderRules.sky_allows(tuning, true, calm))
	assert_false(SmoulderRules.sky_allows(tuning, false, calm), "not outside midday")
	assert_false(SmoulderRules.sky_allows(tuning, true, squall), "not in the wet")
	var cool := calm.duplicate() as WeatherData
	cool.heat_gain_mult = 0.5
	assert_false(SmoulderRules.sky_allows(tuning, true, cool), "not on a cool day")
	assert_true(SmoulderRules.is_wet(squall))
	assert_false(SmoulderRules.is_wet(calm))


func test_the_patch_starts_in_scrub_away_from_players_and_by_the_fire_when_one_burned() -> void:
	var rng := RandomNumberGenerator.new()
	var players: Array[Vector2] = [Vector2(4.5, 5.5)]
	var none: Array[Vector2i] = []
	for seed_value: int in 20:
		rng.seed = seed_value
		var cell: Vector2i = SmoulderRules.pick(rng, tuning, grid.cells, none, players)
		assert_eq(grid.terrain_at(cell), T.SCRUB, "seed %d" % seed_value)
	# With a fire remembered at the scrub's north-west corner, only cells near it.
	var fires: Array[Vector2i] = [Vector2i(19, 1)]
	tuning.near_fire_tiles = 2.5
	for seed_value: int in 20:
		rng.seed = seed_value
		var cell: Vector2i = SmoulderRules.pick(rng, tuning, grid.cells, fires, players)
		assert_lte((Vector2(cell) - Vector2(19, 1)).length(), 2.5, "seed %d" % seed_value)
	# A player standing in the scrub pushes it at least `player_min_tiles` away.
	var inside: Array[Vector2] = [Vector2(20.5, 2.5)]
	for seed_value: int in 20:
		rng.seed = seed_value
		var cell: Vector2i = SmoulderRules.pick(rng, tuning, grid.cells, none, inside)
		assert_gte((Vector2(cell) + Vector2(0.5, 0.5)).distance_to(inside[0]), tuning.player_min_tiles)
	rng.seed = 5
	var first: Vector2i = SmoulderRules.pick(rng, tuning, grid.cells, none, players)
	rng.seed = 5
	assert_eq(SmoulderRules.pick(rng, tuning, grid.cells, none, players), first, "one seed, one cell")
	var sand := GridTerrain.new()
	sand.fill_rect(Rect2i(0, 0, 5, 5), T.BEACH)
	assert_eq(SmoulderRules.pick(rng, tuning, sand.cells, none, players), SmoulderRules.NO_CELL, "no scrub, no smoke")


# --- the roll -----------------------------------------------------------------------------------------

func test_solo_at_midday_the_roll_starts_one_patch_in_the_scrub_and_never_a_second() -> void:
	tuning.chance_random = 1.0
	_run(tuning.check_every_s - STEP_S)
	assert_eq(_patches().size(), 0, "not before the first roll")
	_run(STEP_S)
	assert_eq(_patches().size(), 1)
	assert_eq(grid.terrain_at(Vector2i((keeper.smoke.position / TILE).floor())), T.SCRUB)
	assert_false(keeper.smoke.flared)
	assert_null(keeper.start_smoke(Vector2i(21, 3)), "never more than one at a time")
	_run(tuning.check_every_s * 2.0)
	assert_eq(_patches().size(), 1)
	assert_eq(keeper.smoke_count, 1)
	keeper.smoke.interactable.use(me)
	await wait_process_frames(2)
	_run(tuning.check_every_s * 3.0)
	assert_eq(keeper.smoke_count, 1, "one a day")
	session.climate.day += 1
	_run(tuning.check_every_s + STEP_S)
	assert_eq(keeper.smoke_count, 2, "and another day another")


func test_solo_nothing_starts_off_midday_in_the_wet_on_the_first_island_or_at_no_odds() -> void:
	tuning.chance_random = 1.0
	session.climate.midday = false
	_run(tuning.check_every_s * 3.0)
	assert_eq(keeper.smoke_count, 0, "not outside midday")
	session.climate.midday = true
	session.climate.weather_id = &"squall"
	_run(tuning.check_every_s * 3.0)
	assert_eq(keeper.smoke_count, 0, "not in a squall")
	session.climate.weather_id = &"calm"
	keeper.island_index_override = 1
	_run(tuning.check_every_s * 3.0)
	assert_eq(keeper.smoke_count, 0, "not on the first island")
	keeper.island_index_override = 3
	tuning.chance_random = 0.0
	_run(tuning.check_every_s * 3.0)
	assert_eq(keeper.smoke_count, 0, "the odds are the data's")


func test_solo_a_fire_that_burned_uses_the_fires_odds_and_place() -> void:
	tuning.chance_random = 0.0
	tuning.chance_near_fire = 1.0
	tuning.near_fire_tiles = 3.0
	var fire := Node2D.new()
	fire.position = Vector2(19.5, 4.5) * TILE
	session.add_child(fire)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	keeper.step(STEP_S)
	fire.remove_from_group(PlayerBody.FIRE_GROUP)
	_run(tuning.check_every_s)
	assert_eq(keeper.smoke_count, 1, "the place is remembered after the fire is out")
	assert_lte(keeper.smoke.position.distance_to(fire.position), 3.0 * TILE)


# --- the patch ------------------------------------------------------------------------------------------

func test_solo_a_lone_player_stamps_it_out_with_a_hold() -> void:
	var patch := keeper.start_smoke(Vector2i(22, 4))
	assert_not_null(patch)
	assert_eq(patch.interactable.hold_time_s, tuning.stamp_hold_s)
	assert_eq(patch.interactable.prompt_id, SmoulderPatch.PROMPT_ID)
	assert_true(patch.interactable.usable_by(me))
	_run(tuning.window_s - 5.0)
	assert_false(patch.flared, "still only smouldering")
	assert_false(patch.is_in_group(PlayerBody.FIRE_GROUP))
	assert_eq(session.events.smoke_count, 0)
	patch.interactable.use(me)
	assert_eq(keeper.smoke_ended, &"stamped")
	assert_null(keeper.smoke)
	await wait_process_frames(2)
	assert_eq(_patches().size(), 0)
	assert_eq(session.events.smoke_sources().size(), 0, "nothing for a patrol to see")


func test_solo_left_alone_it_flares_and_is_smoke_a_patrol_sees() -> void:
	var patch := keeper.start_smoke(Vector2i(25, 7))
	_run(tuning.window_s)
	assert_true(patch.flared, "the window ran out")
	assert_true(patch.is_in_group(PlayerBody.FIRE_GROUP))
	assert_eq(session.events.smoke_count, 1, "smoke rose on the world's bus")
	var sources: Array[Node2D] = session.events.smoke_sources()
	assert_eq(sources.size(), 1)
	assert_eq(sources[0], patch as Node2D)
	# The patrol's own smoke rule, on this island: by day, 5 tiles from the sea, it alerts once a lap.
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var triggers := PatrolTriggers.build(grid, Vector2i(34, 16), patrol)
	assert_true(triggers.smoke_qualifies(Vector2i(25, 7), DAY))
	assert_eq(triggers.smoke_alerts(sources, DAY, true).size(), 1, "it draws the patrol as a fire's smoke does")
	assert_eq(triggers.smoke_alerts(sources, DAY, true).size(), 0, "once a lap")
	assert_eq(triggers.smoke_alerts(sources, DAY, false).size(), 0)
	# Stamped out late, the smoke is gone, whatever it already called.
	patch.interactable.use(me)
	assert_eq(session.events.smoke_sources().size(), 0)
	assert_eq(keeper.smoke_ended, &"stamped")


func test_solo_it_burns_out_by_itself() -> void:
	keeper.start_smoke(Vector2i(22, 4))
	_run(tuning.window_s + tuning.smoke_s - 1.0)
	assert_not_null(keeper.smoke)
	_run(1.0)
	assert_null(keeper.smoke)
	assert_eq(keeper.smoke_ended, &"burnt")
	assert_eq(session.events.smoke_sources().size(), 0)


func test_solo_a_squall_puts_it_out() -> void:
	var patch := keeper.start_smoke(Vector2i(22, 4))
	_run(tuning.window_s)
	assert_true(patch.flared)
	session.climate.weather_id = &"squall"
	_run(squall.fire_extinguish_s - STEP_S)
	assert_not_null(keeper.smoke, "not yet")
	_run(STEP_S)
	assert_null(keeper.smoke)
	assert_eq(keeper.smoke_ended, &"rain")
	assert_eq(session.events.smoke_sources().size(), 0)


func test_solo_leaving_the_island_leaves_the_smoke_behind() -> void:
	keeper.start_smoke(Vector2i(22, 4))
	session.island_travel_requested.emit(&"reef_traps", {}, 0.0, 4, "")
	assert_null(keeper.smoke)
	assert_eq(keeper.smoke_ended, &"travel")
