extends GutTest
## la-vigilancia: the longer the party stays on one island, the tighter the coast guard gets. With
## exactly 1 player, offline (the game shell on the real sandbar, NetManager.start_solo):
## - the stay clock runs on every island, the first included, and a hand-built world has none;
## - the level rises at each `vigil_after_s` and never inside the landing grace;
## - each level's effects: a shorter away stretch (a boat already past it starts its horizon warning at
##   once), a longer searchlight reach (the launch is seen from farther), a faster spot fill and a
##   longer squad search;
## - the loudhailer calls the level's formal line the first time the boat is in sight at it, and the
##   horizon chip carries one lit pip per level.
## The boat's clock is set by hand and its brain stepped by hand where a test needs exact seconds.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
var settings_path: String = UserTmp.path("test_la_vigilancia_solo_settings.cfg")
const TILE: float = 16.0
const STEP_S: float = 0.1
const NIGHT_S: float = 430.0
const DAY_S: float = 100.0
const NIGHT := DataEnums.DayPhase.NIGHT

var shell: GameShell
var session: CoopSession
var body: PlayerBody
var spawner: CreatureSpawner
var boat: Creature
var brain: PatrolRoute
var patrol: PatrolData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


# A solo run on the sandbar at `at_s` seconds since dawn, its one boat found, held by hand.
func _start(at_s: float) -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(at_s)
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	var boats := spawner.creatures(&"patrol_boat")
	assert_eq(boats.size(), 1, "a solo run on the sandbar has exactly one patrol boat")
	boat = boats[0]
	boat.set_physics_process(false)
	brain = boat.brain as PatrolRoute
	patrol = boat.data.patrol


func _clock(seconds: float) -> void:
	brain.set_clock(seconds)
	boat.advance(0.0)


# The party has stayed `seconds` on the island: the boat reads it on its next tick.
func _stay(seconds: float) -> void:
	spawner.world.stay_s = seconds
	boat.advance(0.0)


func _look() -> PatrolLook:
	return boat.get_node(^"PatrolLook") as PatrolLook


# The point `tiles` along the boat's beam centre, in pixels.
func _on_beam(tiles: float) -> Vector2:
	return boat.position + Vector2.from_angle(deg_to_rad(boat.beam)) * tiles * TILE


# --- the data ---------------------------------------------------------------------------------------

func test_the_patrol_boat_tightens_twice_after_the_grace_with_a_formal_line_for_each_level() -> void:
	var data := load("res://resources/creatures/patrol_boat.tres") as CreatureData
	var p: PatrolData = data.patrol
	assert_eq(p.vigil_max_level(), 2)
	assert_gt(p.vigil_after_s[0], p.landing_squad_grace_s, "no level begins inside the landing grace")
	assert_gt(p.vigil_after_s[1], p.vigil_after_s[0])
	assert_eq(p.vigil_lines_es.size(), 2)
	assert_eq(p.vigil_lines_en.size(), 2)
	for line: String in p.vigil_lines_es:
		assert_false(line.contains("pa'") or line.contains("'tá") or line.contains("na'"), "an official notice keeps formal Spanish: %s" % line)
	assert_eq(ContentValidator._check_vigilance("patrol_boat", p).size(), 0)


func test_the_level_counts_the_thresholds_passed_and_is_0_inside_the_landing_grace() -> void:
	var p := PatrolData.new()
	p.landing_squad_grace_s = 60.0
	p.vigil_after_s = [400.0, 800.0]
	assert_eq(p.vigil_level(0.0), 0)
	assert_eq(p.vigil_level(399.9), 0)
	assert_eq(p.vigil_level(400.0), 1)
	assert_eq(p.vigil_level(799.0), 1)
	assert_eq(p.vigil_level(800.0), 2)
	assert_eq(p.vigil_level(5000.0), 2, "no level past the data's last")
	assert_eq(p.vigil_level(900.0, 59.0), 0, "never during the landing grace")
	assert_eq(p.vigil_level(900.0, 60.0), 2)
	assert_eq(p.vigil_level(900.0, INF), 2, "the first island, where nobody landed, has no grace")
	assert_eq(PatrolData.new().vigil_level(99999.0), 0, "a patrol with no levels never tightens")


func test_each_level_laps_more_often_lights_farther_searches_longer_and_fills_faster() -> void:
	var p: PatrolData = (load("res://resources/creatures/patrol_boat.tres") as CreatureData).patrol
	assert_eq(p.vigil_period_s(0), 180.0)
	assert_eq(p.vigil_period_s(1), 150.0)
	assert_eq(p.vigil_period_s(2), 130.0)
	assert_eq(p.vigil_range_tiles(0), 10.0)
	assert_eq(p.vigil_range_tiles(1), 12.0)
	assert_eq(p.vigil_range_tiles(2), 14.0)
	assert_eq(p.vigil_search_s(0), 180.0)
	assert_eq(p.vigil_search_s(1), 240.0)
	assert_eq(p.vigil_search_s(2), 300.0)
	assert_eq(p.vigil_fill_per_s(0), 1.0)
	assert_eq(p.vigil_fill_per_s(1), 1.0)
	assert_eq(p.vigil_fill_per_s(2), 1.5)


func test_the_away_cut_never_leaves_the_boat_less_than_its_minimum_out_of_sight() -> void:
	var p := PatrolData.new()
	p.route_period_s = 180.0
	p.horizon_warning_s = 20.0
	p.route_lap_s = 100.0
	p.vigil_after_s = [100.0]
	p.vigil_away_cut_s = [500.0]
	assert_eq(p.vigil_period_s(1), 20.0 + 100.0 + PatrolData.VIGIL_MIN_AWAY_S)


# --- the clock --------------------------------------------------------------------------------------

func test_a_hand_built_world_has_no_stay() -> void:
	assert_eq(CreatureWorld.new().stay_s, 0.0)


func test_a_lone_player_on_the_first_island_counts_the_stay_only_with_a_raft_on_the_beach() -> void:
	await _start(DAY_S)
	assert_eq(spawner.island_index(), 1)
	assert_eq(spawner.world.island_age_s, INF, "the first island has no landing grace")
	assert_true(spawner.world.rafts().is_empty(), "the run starts with no raft")
	var before: float = spawner.world.stay_s
	spawner._physics_process(2.0)
	assert_eq(spawner.world.stay_s, before, "building the first raft is not waiting")
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.position = body.global_position
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	# primera-hora: by day the boat would see the launch, so the wait is the one the game asks for and
	# the clock holds; at night it counts.
	spawner._physics_process(2.0)
	assert_eq(spawner.world.stay_s, before, "by day, waiting for the dark is not dawdling")
	WeatherManager.sky.start_at(NIGHT_S)
	spawner._physics_process(2.0)
	assert_almost_eq(spawner.world.stay_s, before + 2.0, 0.0001, "with a raft on the beach the stay is counted at night, on the first island too")


# --- the effects, solo --------------------------------------------------------------------------------

func test_solo_the_boat_runs_at_the_level_of_the_stay_with_its_reach_and_period() -> void:
	await _start(NIGHT_S)
	_clock(patrol.horizon_warning_s + 10.0)
	_stay(0.0)
	assert_eq(boat.vigilance, 0)
	_stay(patrol.vigil_after_s[0])
	assert_eq(boat.vigilance, 1)
	assert_eq(brain._light.range_tiles, 12.0)
	assert_eq(brain._period_s, 150.0)
	_stay(patrol.vigil_after_s[1])
	assert_eq(boat.vigilance, 2)
	assert_eq(brain._light.range_tiles, 14.0)
	assert_eq(brain._period_s, 130.0)


func test_solo_no_level_rises_inside_the_landing_grace() -> void:
	await _start(NIGHT_S)
	spawner.world.island_age_s = 0.0
	_stay(patrol.vigil_after_s[1] + 10.0)
	assert_eq(boat.vigilance, 0, "a party that has just landed meets the calm watch")
	spawner.world.island_age_s = patrol.landing_squad_grace_s
	boat.advance(0.0)
	assert_eq(boat.vigilance, 2)


func test_solo_a_boat_away_past_the_shorter_period_starts_its_horizon_warning_at_once() -> void:
	await _start(NIGHT_S)
	_clock(170.0)
	assert_eq(boat.state_name(), &"AWAY", "170 s into a 180 s period: away")
	_stay(patrol.vigil_after_s[1])
	assert_eq(boat.state_name(), &"HORIZON", "past the 130 s period: the warning starts, never an unannounced lap")
	assert_almost_eq(brain.clock_s, 0.0, 0.0001)


func test_solo_a_launch_past_the_calm_reach_is_seen_once_the_watch_tightens() -> void:
	await _start(NIGHT_S)
	_clock(patrol.horizon_warning_s + 10.0)
	_stay(0.0)
	assert_true(boat.light_on, "night: the light is on in the lap")
	var point: Vector2 = _on_beam(11.5)
	var calm := GameState.content.get_entry(&"weather", &"calm") as WeatherData
	assert_null(LaunchSight.seen_by([boat], NIGHT, calm, point), "11.5 tiles: past the calm reach of 10")
	_stay(patrol.vigil_after_s[0])
	assert_eq(LaunchSight.seen_by([boat], NIGHT, calm, point), boat, "level 1 reaches 12 tiles")
	assert_true(brain.lights(point))


func test_solo_a_lit_player_fills_the_meter_faster_at_the_second_level() -> void:
	await _start(NIGHT_S)
	_clock(patrol.horizon_warning_s + 10.0)
	_stay(patrol.vigil_after_s[1])
	body.global_position = _on_beam(5.0)
	assert_true(brain.lights(body.global_position))
	spawner.watch.step(STEP_S)
	assert_eq(body.spot_meter.fill_per_s, 1.5)
	assert_almost_eq(body.spot_meter.value, 0.15, 0.0001, "0.1 s lit at 1.5 per second")


func test_solo_the_squad_searches_longer_at_the_second_level() -> void:
	await _start(DAY_S)
	# This boat has made its sweep already: the squad here comes for the smoke.
	brain._swept = true
	_clock(patrol.horizon_warning_s + patrol.route_lap_s + 1.0)
	_stay(patrol.vigil_after_s[1])
	var triggers := PatrolTriggers.build(session.terrain, spawner.built.size, patrol)
	var fire_cell := Vector2i(-1, -1)
	var cells: Array[Vector2i] = []
	for cell: Vector2i in spawner.built.terrain.cells:
		var terrain: DataEnums.Terrain = spawner.built.terrain.cells[cell]
		if terrain == DataEnums.Terrain.BEACH or terrain == DataEnums.Terrain.DUNE:
			cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	for cell: Vector2i in cells:
		if absf(triggers.distance_at(cell) - 5.0) < 0.5:
			fire_cell = cell
			break
	assert_ne(fire_cell, Vector2i(-1, -1), "a cell 5 tiles from the sea")
	var fire := FIRE_SCENE.instantiate() as Fire
	fire.position = IslandLayout.cell_center(fire_cell)
	session.add_child(fire)
	fire.light()
	_clock(patrol.horizon_warning_s + 1.0)
	var ashore: bool = false
	for i: int in 300:
		boat.advance(STEP_S)
		if boat.squad_state == PatrolRoute.Squad.ASHORE:
			ashore = true
			break
	assert_true(ashore, "the smoke lands the squad")
	assert_eq(brain.plan.search_duration_s, 300.0, "180 s and 120 s more at the second level")


func test_solo_at_the_sweep_level_the_boat_lands_its_squad_once_with_no_alert() -> void:
	await _start(DAY_S)
	assert_eq(patrol.vigil_sweep_level, 2)
	var causes: Array[StringName] = []
	boat.patrol_alerted.connect(func(cause: StringName, _at: Vector2) -> void: causes.append(cause))
	_clock(patrol.horizon_warning_s + patrol.route_lap_s + 1.0)
	_stay(patrol.vigil_after_s[0])
	assert_false(brain.sweep_due(), "no sweep at the first level")
	_stay(patrol.vigil_after_s[1])
	assert_true(brain.sweep_due())
	assert_eq(boat.state_name(), &"AWAY", "it waits for its lap")
	_clock(patrol.horizon_warning_s + 1.0)
	assert_eq(boat.state_name(), &"DOCKED", "on its lap it docks")
	assert_eq(causes, [&"sweep"] as Array[StringName])
	assert_false(brain.sweep_due(), "once")
	var ashore: bool = false
	for i: int in 300:
		boat.advance(STEP_S)
		if boat.squad_state == PatrolRoute.Squad.ASHORE:
			ashore = true
			break
	assert_true(ashore, "the squad steps ashore")
	assert_eq(brain.soldiers.size(), patrol.squad_size)
	assert_eq(brain.plan.search_duration_s, patrol.vigil_search_s(2))
	assert_false(body.captive, "nobody is caught by the landing itself")
	var combed: Array[Vector2i] = []
	for point: SquadPlan.Point in brain.plan.points:
		if point.kind == SquadPlan.PointKind.COVER:
			combed.append(point.cell)
	assert_gt(combed.size(), 0, "the sweep combs the hiding places")
	assert_lte(combed.size(), patrol.vigil_sweep_points)
	for cell: Vector2i in combed:
		assert_true(HiddenRules.is_hidden_on_land(spawner.built.terrain.terrain_at(cell), true, false), "a place a crouched player hides in")


func test_the_comb_picks_the_hiding_places_nearest_the_landing_spaced_apart() -> void:
	var cover: Array[Vector2i] = [Vector2i(20, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(7, 0), Vector2i(13, 0), Vector2i(14, 0)]
	var picked: Array[Vector2i] = SquadPlan.comb_cells(cover, Vector2i(0, 0), 6.0, 3)
	assert_eq(picked, [Vector2i(1, 0), Vector2i(7, 0), Vector2i(13, 0)] as Array[Vector2i], "nearest first, 6 tiles apart, at most 3")
	assert_eq(SquadPlan.comb_cells(cover, Vector2i(0, 0), 6.0, 0).size(), 0)


# --- telling the player -------------------------------------------------------------------------------

func test_solo_the_loudhailer_calls_the_level_the_first_time_the_boat_is_in_sight_at_it() -> void:
	await _start(NIGHT_S)
	_clock(patrol.horizon_warning_s + patrol.route_lap_s + 1.0)
	_stay(0.0)
	_look().step(0.0)
	var shown: int = _look().lines_shown
	_stay(patrol.vigil_after_s[0])
	assert_eq(boat.state_name(), &"AWAY")
	_look().step(0.0)
	assert_eq(_look().lines_shown, shown, "out of sight: nothing is called")
	_clock(patrol.horizon_warning_s + 1.0)
	_look().step(0.0)
	var locale: String = CoopSession.locale_of(session)
	assert_eq(_look().lines_shown, shown + 1)
	assert_eq(_look().last_line, patrol.vigil_line(1, locale))
	assert_false(_look().last_line.is_empty())
	_look().step(0.0)
	assert_eq(_look().lines_shown, shown + 1, "called once per level")
	_stay(patrol.vigil_after_s[1])
	assert_eq(boat.state_name(), &"DOCKED", "in its lap at the sweep level it lands the squad")
	_look().step(0.0)
	assert_eq(_look().lines_shown, shown + 2)
	assert_eq(_look().last_line, patrol.vigil_line(2, locale), "la-ultima-lectura: its own line says that the shore will be searched")
	_look().step(CallWindows.show_s(_look().last_line))
	boat.squad_state = PatrolRoute.Squad.NONE
	boat.state_id = PatrolRoute.State.LAP
	boat.alert_serial += 1
	_look().step(0.0)
	assert_eq(_look().lines_shown, shown + 3, "it says that they are done")
	_look().step(60.0)
	assert_eq(_look().lines_shown, shown + 3, "and does not announce a search after it")


func test_solo_the_cone_is_drawn_at_the_levels_reach() -> void:
	await _start(NIGHT_S)
	_clock(patrol.horizon_warning_s + 10.0)
	_stay(patrol.vigil_after_s[1])
	_look().step(0.0)
	assert_almost_eq(_look().light.texture_scale, 1.4, 0.0001, "14 tiles over the base 10")


func test_solo_the_horizon_chip_shows_one_lit_pip_per_level() -> void:
	await _start(NIGHT_S)
	var horizon: PatrolHorizon = shell.hud.patrol_horizon
	_clock(1.0)
	_stay(0.0)
	assert_eq(boat.state_name(), &"HORIZON")
	horizon.tick()
	assert_eq(horizon.mark_count(), 1)
	assert_eq(horizon.vigil_pips(0), 0, "calm: the chip alone")
	assert_eq(horizon.row_count(0), 0)
	_stay(patrol.vigil_after_s[1])
	_clock(1.0)
	horizon.tick()
	assert_eq(horizon.vigil_pips(0), 2)
	assert_false(horizon.is_landing(0))
	assert_eq(horizon.pip_rect(0, 1).position.y, horizon.mark_rect(0).end.y + PatrolHorizon.PIP_DROP_PX)
