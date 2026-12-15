extends GutTest
## la-moto tasks 4.1: the jet-ski patrol with exactly 1 player, offline (no hosting, no port, no second
## peer), through the real shell on the real coast cay, on a run seed whose own jet-ski dice roll it:
## (a) by day a swimmer in open water within its 10 tiles is spotted, chased at its own 8 tiles a
## second and hauled aboard, which is the capture; (b) the same swimmer dives and the chase breaks;
## (c) a player standing on the beach all lap long is never spotted, since it has no searchlight;
## (d) at night it stays in port: out of sight a whole period, and a swimmer on its loop is not
## spotted; (e) it rolls from its own dice, so the coast guard launch keeps its own.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const JET_SKI: StringName = &"jet_ski"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const DT: float = 1.0 / 30.0
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_la_moto_solo_settings.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var spawner: CreatureSpawner
var moto: Creature
var brain: PatrolRoute
var patrol: PatrolData
var alerts: Array[StringName] = []
var hauled: Array[PlayerBody] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	alerts = []
	hauled = []


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose own jet-ski dice roll it on the coast cay (its chance is the stream's first
# draw).
func _seed() -> int:
	var data := GameState.content.get_entry(&"creatures", JET_SKI) as CreatureData
	for run_seed: int in range(1, 200):
		if CreatureSpawner.own_patrol_stream(run_seed, COAST, data.patrol.dice_stream).randf() <= data.spawn_rules[0].chance:
			return run_seed
	return 0


# A solo run on the coast cay, island 2, at `at_s` seconds since dawn, with the jet-ski found.
func _run(at_s: float) -> bool:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	session.world_state["run_seed"] = _seed()
	session.travel_to(String(COAST), 2, "", {1: ARRIVAL}, 0.0)
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(at_s)
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	var found := spawner.creatures(JET_SKI)
	assert_eq(found.size(), 1, "this seed's own dice roll one jet-ski on the coast cay")
	if found.size() != 1:
		return false
	moto = found[0]
	brain = moto.brain as PatrolRoute
	patrol = moto.data.patrol
	moto.patrol_alerted.connect(func(cause: StringName, _at: Vector2) -> void: alerts.append(cause))
	brain.captured.connect(func(who: PlayerBody) -> void: hauled.append(who))
	return true


# Puts the jet-ski `lap_t` seconds into its lap. One tick first, so a jet-ski coming out of port (the
# island began before its phase) has left it and does not restart its clock afterwards.
func _lap(lap_t: float) -> void:
	moto.advance(DT)
	brain.set_clock(patrol.horizon_warning_s + lap_t)
	moto.advance(0.0)


# One frame: the body (its terrain, so its swim or dive) then the jet-ski.
func _frame(dt: float = DT) -> void:
	body.player_input._physics_process(dt)
	body.net._physics_process(dt)
	body._physics_process(dt)
	moto.advance(dt)


func _frames(count: int) -> void:
	for i: int in count:
		_frame()


# The centre of a deep-water cell `tiles` (within half a tile) from the jet-ski, with deep water all
# round it, or Vector2.INF.
func _deep_near(tiles: float) -> Vector2:
	var terrain := shell.island.terrain
	var size: Vector2i = shell.island.built.size
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			var at: Vector2 = IslandLayout.cell_center(cell)
			if absf(at.distance_to(moto.position) / TILE - tiles) > 0.5:
				continue
			var open: bool = true
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					if terrain.terrain_at(cell + Vector2i(dx, dy)) != DataEnums.Terrain.DEEP:
						open = false
			if open:
				return at
	return Vector2.INF


func _beach_cell() -> Vector2i:
	var best := Vector2i(-1, -1)
	for cell: Vector2i in shell.island.built.terrain.cells:
		var terrain: DataEnums.Terrain = shell.island.built.terrain.cells[cell]
		if terrain != DataEnums.Terrain.BEACH:
			continue
		if best.x < 0 or IslandLayout.cell_center(cell).distance_to(moto.position) < IslandLayout.cell_center(best).distance_to(moto.position):
			best = cell
	return best


# --- (a) and (b) by day ---------------------------------------------------------------------------

func test_by_day_a_swimmer_in_open_water_is_spotted_chased_and_hauled() -> void:
	if not await _run(DayClock.MIDDAY_START_S):
		return
	_lap(5.0)
	assert_true(brain.in_sight(), "by day the jet-ski is out on its lap")
	assert_eq(moto.data.speed_tiles_s, 8.0)
	var spot: Vector2 = _deep_near(7.0)
	assert_ne(spot, Vector2.INF, "open water 7 tiles from the jet-ski")
	body.global_position = spot
	_frames(3)
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "swimming in the deep water")
	assert_eq(alerts, [&"water"] as Array[StringName], "a swimmer 7 tiles away is spotted at once, once")
	assert_eq(brain.state, PatrolRoute.State.CHASE, "and chased")
	_frames(30 * 6)
	assert_eq(hauled, [body] as Array[PlayerBody], "hauled aboard: the capture")
	assert_true(body.captive, "a captive aboard")


func test_a_swimmer_who_dives_breaks_the_chase() -> void:
	if not await _run(DayClock.MIDDAY_START_S):
		return
	_lap(5.0)
	var spot: Vector2 = _deep_near(9.0)
	assert_ne(spot, Vector2.INF)
	body.global_position = spot
	_frames(3)
	assert_eq(brain.state, PatrolRoute.State.CHASE, "spotted and chased")
	body.player_input.enabled = true
	Input.action_press(&"crouch")
	_frames(3)
	assert_eq(body.movement_state, MovementStep.Move.DIVE, "under")
	assert_eq(brain.state, PatrolRoute.State.ALERT_SEARCH, "the dive breaks the chase into a search")
	_frames(30 * 3)
	Input.action_release(&"crouch")
	assert_eq(hauled.size(), 0, "nobody hauled")


# --- (c) on land ------------------------------------------------------------------------------------

func test_on_the_beach_all_lap_long_is_never_spotted() -> void:
	if not await _run(DayClock.MIDDAY_START_S):
		return
	_lap(0.0)
	var beach: Vector2i = _beach_cell()
	assert_gte(beach.x, 0, "a beach cell")
	body.global_position = IslandLayout.cell_center(beach)
	for i: int in roundi(patrol.route_period_s / DT):
		_frame()
	assert_eq(alerts.size(), 0, "no searchlight, and on land: never spotted")
	assert_false(moto.light_on, "it never lights a beam")


# --- (d) at night -----------------------------------------------------------------------------------

func test_at_night_it_stays_in_port() -> void:
	if not await _run(DayClock.NIGHT_START_S + 10.0):
		return
	assert_eq(WeatherManager.phase(), DataEnums.DayPhase.NIGHT)
	_lap(5.0)
	var spot: Vector2 = _deep_near(5.0)
	assert_ne(spot, Vector2.INF)
	body.global_position = spot
	var seen: int = 0
	for i: int in roundi(patrol.route_period_s / DT):
		_frame()
		if brain.in_sight():
			seen += 1
	assert_eq(seen, 0, "off duty at night: never in sight")
	assert_eq(alerts.size(), 0, "a swimmer on its loop is not spotted")
	assert_eq(hauled.size(), 0)


# --- (e) its own dice --------------------------------------------------------------------------------

func test_it_rolls_from_its_own_dice_not_the_launch_stream() -> void:
	var own := CreatureSpawner.own_patrol_stream(7, COAST, &"jet_ski")
	var launch := CreatureSpawner.patrol_stream(7, COAST)
	var again := CreatureSpawner.own_patrol_stream(7, COAST, &"jet_ski")
	var a: float = own.randf()
	assert_eq(a, again.randf(), "the same run and island roll the same")
	assert_ne(a, launch.randf(), "a stream of its own, apart from the launch's")
