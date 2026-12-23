extends GutTest
## guardacostas-capture, group 7 (specs "Chase and shore squad", "Squad search", "Soldier sight",
## "Boat chase at sea", "The squad leaves"), with exactly 1 player, offline, on the real sandbar. The
## player is driven by the named input actions only; the boat's clock is set by hand, as
## test_patrol_solo.gd does, so it is in sight where the test needs it.
## - Spotted at night on open sand, the player runs inland until the light loses them and crouches in
##   scrub away from where they were lost: the squad never finds them, leaves after its 180 s and
##   the boat resumes its lap.
## - Crouching 1 tile from their own fire by day: the squad lands, a soldier searches the fire and
##   runs at them.
## - Spotted by a soldier 3 tiles behind, they run straight away over open sand and are caught: the
##   soldier is faster than a run (guardacostas-aprieta, 2026-12-11; before it they outran it).
## - Spotted by a soldier 3 tiles behind, they duck into scrub (the chase breaks), move on to other scrub
##   out of the point search's reach before the soldier searches where it lost them, and are not found.
## - Swimming in deep water, they are chased and hauled aboard; swimming for the shallows instead,
##   the chase breaks.
## - A day fire 5 tiles from the sea brings the squad, and the fire is its first point.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
var settings_path: String = UserTmp.path("test_capture_solo_settings.cfg")
const DT: float = 1.0 / 30.0
const IDLE_DT: float = 0.1
const TILE: float = 16.0
const STEER_PX: float = 1.0
const AT_TARGET_PX: float = 3.0
const FRAMES_PER_PX: float = 2.0
const MIN_WALK_FRAMES: int = 120
const NIGHT_S: float = 430.0
const DAY_S: float = 100.0
const MOVES: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]

var shell: GameShell
var session: CoopSession
var island: SandbarIsland
var body: PlayerBody
var spawner: CreatureSpawner
var boat: Creature
var brain: PatrolRoute
var patrol: PatrolData
var land: AStarGrid2D
var alerts: Array[StringName] = []
var _pressed: Dictionary[StringName, bool] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	alerts = []


func after_each() -> void:
	for action: StringName in _pressed.keys():
		_act(action, false)
	_pressed.clear()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# --- the run -------------------------------------------------------------------------------------

func _start(at_s: float) -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	island = shell.island
	body = session.body(CoopSession.HOST_ID)
	WeatherManager.sky.weather.rolls_enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(at_s)
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	boat = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute
	patrol = boat.data.patrol
	boat.patrol_alerted.connect(func(cause: StringName, _at: Vector2) -> void: alerts.append(cause))
	_clock(patrol.horizon_warning_s + patrol.route_lap_s + 1.0)
	land = AStarGrid2D.new()
	land.region = Rect2i(Vector2i.ZERO, island.built.size)
	land.cell_size = Vector2.ONE
	land.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	land.update()
	for y: int in island.built.size.y:
		for x: int in island.built.size.x:
			land.set_point_solid(Vector2i(x, y), TerrainQuery.is_water(island.terrain.terrain_at(Vector2i(x, y))))


func _clock(seconds: float) -> void:
	brain.set_clock(seconds)
	boat.advance(0.0)


# One frame in the engine's order: input, the body, the boat, the soldiers, the meter watch.
func _frame(dt: float = DT) -> void:
	body.player_input._physics_process(dt)
	body.net._physics_process(dt)
	body._physics_process(dt)
	boat.advance(dt)
	for creature: Creature in spawner.creatures():
		if creature != boat:
			creature.advance(dt)
	spawner._physics_process(dt)


func _idle(seconds: float) -> void:
	for i: int in roundi(seconds / IDLE_DT):
		_frame(IDLE_DT)


func _act(action: StringName, pressed: bool) -> void:
	if _pressed.get(action, false) == pressed:
		return
	_pressed[action] = pressed
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	event.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _steer(toward: Vector2) -> void:
	var gap: Vector2 = toward - body.global_position
	_act(&"move_right", gap.x > STEER_PX)
	_act(&"move_left", gap.x < -STEER_PX)
	_act(&"move_down", gap.y > STEER_PX)
	_act(&"move_up", gap.y < -STEER_PX)


func _stop() -> void:
	for action: StringName in MOVES:
		_act(action, false)


func _cell_of(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / TILE), floori(at.y / TILE))


# Walks (or runs, or crouches, by the actions held) over land to `goal_cell`, input only.
func _walk_to(goal_cell: Vector2i, each_frame: Callable = Callable()) -> bool:
	var path := land.get_id_path(_cell_of(body.global_position), goal_cell)
	var waypoints: Array[Vector2] = []
	for i: int in range(1, path.size()):
		waypoints.append(IslandLayout.cell_center(path[i]))
	var budget: int = maxi(MIN_WALK_FRAMES, ceili(body.global_position.distance_to(IslandLayout.cell_center(goal_cell)) * FRAMES_PER_PX * 3.0))
	for waypoint: Vector2 in waypoints:
		while body.global_position.distance_to(waypoint) > AT_TARGET_PX:
			_steer(waypoint)
			_frame()
			if each_frame.is_valid():
				each_frame.call()
			budget -= 1
			if budget <= 0:
				_stop()
				return false
	_stop()
	_frame()
	return true


func _light_fire(cell: Vector2i) -> Fire:
	var lit := FIRE_SCENE.instantiate() as Fire
	lit.position = IslandLayout.cell_center(cell)
	session.add_child(lit)
	lit.light()
	return lit


func _soldiers() -> Array[Creature]:
	return brain.soldiers


func _land_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for cell: Vector2i in island.built.terrain.cells:
		if not TerrainQuery.is_water(island.built.terrain.cells[cell]):
			cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return cells


func _is(cell: Vector2i, terrain: DataEnums.Terrain) -> bool:
	return island.built.terrain.cells.get(cell, DataEnums.Terrain.DEEP) == terrain


# Runs frames until `done` or `limit_s` seconds pass (IDLE_DT frames). True if it happened.
func _until(done: Callable, limit_s: float, dt: float = IDLE_DT) -> bool:
	var seconds: float = 0.0
	while not done.call():
		if seconds >= limit_s:
			return false
		_frame(dt)
		seconds += dt
	return true


# The first lap time (0.1 s steps) from which the light covers `point_px` for `hold_s` running.
func _lit_from(point_px: Vector2, hold_s: float) -> float:
	var run: float = 0.0
	var t: float = 0.0
	while t < patrol.route_lap_s:
		_clock(patrol.horizon_warning_s + t)
		if brain.lights(point_px):
			run += 0.1
			if run >= hold_s - 0.0001:
				return t - run + 0.1
		else:
			run = 0.0
		t += 0.1
	return -1.0


# --- spotted at night, hidden away, the squad leaves ------------------------------------------------

func test_spotted_at_night_running_inland_and_crouching_in_scrub_outlasts_the_squad() -> void:
	await _start(NIGHT_S)
	# Open sand that the light falls on for 3 s, with scrub at least 14 tiles from where the boat is
	# then and 5 tiles from the sand.
	var sand: Vector2i = Vector2i(-1, -1)
	var start_t: float = -1.0
	var hide: Vector2i = Vector2i(-1, -1)
	# The open sand nearest the boat's loop, tried nearest first.
	var loop := PatrolLoop.build(island.terrain, island.built.size, patrol.route_lap_s, patrol.route_offshore_tiles)
	var shore: Array[Vector2i] = []
	for cell: Vector2i in _land_cells():
		if _is(cell, DataEnums.Terrain.BEACH) and not island.terrain.is_shaded(cell):
			shore.append(cell)
	var near_loop := func(cell: Vector2i) -> float:
		var best: float = INF
		for i: int in int(loop.lap_s / 5.0):
			best = minf(best, IslandLayout.cell_center(cell).distance_to(loop.pose_px(i * 5.0)))
		return best
	var gaps: Dictionary[Vector2i, float] = {}
	for cell: Vector2i in shore:
		gaps[cell] = near_loop.call(cell)
	shore.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return gaps[a] < gaps[b])
	for cell: Vector2i in shore.slice(0, 30):
		var t: float = _lit_from(IslandLayout.cell_center(cell), 3.0)
		if t < 0.0:
			continue
		_clock(patrol.horizon_warning_s + t)
		for scrub: Vector2i in _land_cells():
			if not _is(scrub, DataEnums.Terrain.SCRUB):
				continue
			var from_boat: float = IslandLayout.cell_center(scrub).distance_to(boat.position) / TILE
			if from_boat >= 14.0 and Vector2(scrub - cell).length() >= 5.0 and land.get_id_path(cell, scrub).size() > 0:
				hide = scrub
				break
		if hide.x >= 0:
			sand = cell
			start_t = t
			break
	assert_gte(start_t, 0.0, "the night light falls on some open sand with scrub far inland")
	_clock(patrol.horizon_warning_s + patrol.route_lap_s + 1.0)
	assert_true(_walk_to(sand), "walked to the sand")
	_clock(patrol.horizon_warning_s + start_t)
	assert_true(_until(func() -> bool: return alerts.has(&"sight"), 4.0, DT), "spotted on the sand")
	assert_eq(boat.state_name(), &"DOCKED", "a spot on land brings the squad")
	# Run inland (the lock breaks past 10 tiles), then crouch the last steps onto the scrub.
	_act(&"run", true)
	var lost_at: Array[Vector2i] = []
	var watch_lock := func() -> void:
		if brain.locked == null and lost_at.is_empty():
			lost_at.append(_cell_of(body.global_position))
	assert_true(_walk_to(hide, watch_lock), "ran to the scrub")
	_act(&"run", false)
	_act(&"crouch", true)
	_frame()
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "crouched in the scrub")
	assert_false(lost_at.is_empty(), "the light lost them on the way")
	assert_gt(Vector2(hide - lost_at[0]).length(), patrol.point_search_tiles, "out of the point search's reach of where they were lost")
	# The squad lands, searches and walks the island for its 180 s, then rows out.
	assert_true(_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 15.0), "the squad lands")
	assert_true(_until(func() -> bool: return boat.state_name() == &"LAP", patrol.search_duration_s + 90.0), "the squad leaves and the boat resumes its lap")
	assert_false(body.captive, "never found")
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN)
	assert_eq(boat.squad_state, PatrolRoute.Squad.NONE)


# --- hiding by your own fire ----------------------------------------------------------------------

func _scrub_beside_beach() -> Array[Vector2i]:
	for cell: Vector2i in _land_cells():
		if not _is(cell, DataEnums.Terrain.SCRUB):
			continue
		for step: Vector2i in CreatureNav.STEPS_4:
			if _is(cell + step, DataEnums.Terrain.BEACH) and not island.terrain.is_shaded(cell + step):
				return [cell, cell + step] as Array[Vector2i]
	return [] as Array[Vector2i]


func test_hiding_1_tile_from_your_own_fire_is_found_when_a_soldier_searches_it() -> void:
	await _start(DAY_S)
	var pair := _scrub_beside_beach()
	assert_eq(pair.size(), 2)
	assert_true(_walk_to(pair[0]), "walked onto the scrub")
	_act(&"crouch", true)
	_frame()
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN)
	_light_fire(pair[1])
	_clock(patrol.horizon_warning_s + 1.0)
	assert_true(_until(func() -> bool: return boat.state_name() == &"DOCKED", 3.0), "the smoke brings the squad")
	assert_true(_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 15.0))
	assert_eq(brain.plan.points[0].cell, pair[1], "the fire is the first point")
	var found := func() -> bool:
		for soldier: Creature in _soldiers():
			if (soldier.brain as SearchCapture).target == body:
				return true
		return false
	assert_true(_until(found, 90.0), "a soldier searches the fire and runs at them")
	# Found where they hide, they stay crouched: the soldier's touch captures them, and through the
	# boat's captured signal and the session's keeper, la_captura plays at once (a solo capture is the
	# whole party's).
	assert_true(_until(func() -> bool: return body.captive, 15.0, DT), "a found player is captured where they hide")
	await wait_process_frames(2)
	assert_true(CaptureScene.of(session).playing, "la_captura plays at once")
	assert_eq(Fechorias.of(body).count(Fechorias.Deed.SEEN), 1, "otro-nombrete: found where they hid is seen, once")


# --- outrunning a soldier ---------------------------------------------------------------------------

# The start of the longest straight run of open land along a row (no water, no scrub), and its length.
func _straight_run() -> Array:
	var best: Vector2i = Vector2i(-1, -1)
	var best_len: int = 0
	for y: int in island.built.size.y:
		var length: int = 0
		for x: int in island.built.size.x:
			var cell := Vector2i(x, y)
			var open: bool = (_is(cell, DataEnums.Terrain.BEACH) or _is(cell, DataEnums.Terrain.DUNE)) and not island.terrain.is_shaded(cell)
			length = length + 1 if open else 0
			if length > best_len:
				best_len = length
				best = Vector2i(x - length + 1, y)
	return [best, best_len]


# guardacostas-aprieta (2026-12-11) replaces the spec "Outrunning a soldier". This case had the runner's
# 3 tiles of lead grow past the soldier's 6-tile sight in about 3 s. The soldier chases at 6.5 tiles/s
# now and the run is 6: the lead shrinks by 0.5 tiles a second, running never breaks the chase, and
# about 5 s on (4 s to the 1-tile touch, 1 s of touch) the runner is a captive.
func test_running_straight_away_in_the_open_is_caught() -> void:
	await _start(DAY_S)
	var run := _straight_run()
	var start: Vector2i = run[0]
	assert_gte(run[1], 36, "an open stretch long enough to run 5 s along")
	# Land the squad with a smoke alert far from the stretch, then pick one soldier.
	var pair := _scrub_beside_beach()
	_light_fire(pair[1])
	_clock(patrol.horizon_warning_s + 1.0)
	assert_true(_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 18.0))
	assert_true(_walk_to(start + Vector2i(3, 0)), "on the stretch")
	var soldier: Creature = _soldiers()[0]
	soldier.position = IslandLayout.cell_center(start)
	soldier.facing = Vector2.RIGHT
	(soldier.brain as SearchCapture).spot(soldier, body)
	assert_eq(Fechorias.of(body).count(Fechorias.Deed.SEEN), 1, "otro-nombrete: a guard who saw them counts")
	assert_eq(soldier.state_name(), &"CHASE")
	assert_gt(patrol.soldier_chase_tiles_s, MovementModel.RUN_SPEED, "the soldier is faster than a run")
	_act(&"run", true)
	_act(&"move_right", true)
	var seconds: float = 0.0
	var lead_at_2_s: float = -1.0
	var widest: float = 0.0
	while not body.captive and seconds < 8.0:
		_frame()
		seconds += DT
		if not body.captive:
			assert_eq(soldier.state_name(), &"CHASE", "running does not break the chase")
			assert_eq(body.movement_state, MovementStep.Move.RUN, "at a full run all the way")
		var lead: float = body.global_position.distance_to(soldier.position) / TILE
		widest = maxf(widest, lead)
		if lead_at_2_s < 0.0 and seconds >= 2.0:
			lead_at_2_s = lead
	_stop()
	_act(&"run", false)
	assert_true(body.captive, "caught in the open")
	assert_lte(widest, 3.3, "the 3 tiles of lead never grow")
	assert_almost_eq(lead_at_2_s, 3.0 - 2.0 * (patrol.soldier_chase_tiles_s - MovementModel.RUN_SPEED), 0.3, "the lead shrinks at 0.5 tiles/s")
	assert_almost_eq(seconds, 5.0, 0.6, "2 tiles to lose at 0.5 tiles/s, then the 1 s touch")
	assert_true(_is(_cell_of(body.global_position), DataEnums.Terrain.BEACH) or _is(_cell_of(body.global_position), DataEnums.Terrain.DUNE), "still on open sand")
	assert_eq((soldier.brain as SearchCapture).lost_at, SearchCapture.NO_CELL, "it never lost them")
	await wait_process_frames(2)
	assert_true(CaptureScene.of(session).playing, "a solo capture is the whole party's: la_captura plays")


# --- breaking sight and moving on (guardacostas-aprieta) ----------------------------------------------

# Open sand with scrub 2 to 3 tiles away to duck into, more scrub past the point search's reach of that
# to move on to (a walk of at most 9 cells), and a land cell about 3 tiles behind for the soldier, all
# at least `clear_tiles` from `fire`: {sand, first, next, behind}, or empty.
func _escape_route(fire: Vector2i, clear_tiles: float) -> Dictionary:
	var scrubs: Array[Vector2i] = []
	var sands: Array[Vector2i] = []
	for cell: Vector2i in _land_cells():
		if Vector2(cell - fire).length() < clear_tiles:
			continue
		if _is(cell, DataEnums.Terrain.SCRUB):
			scrubs.append(cell)
		elif (_is(cell, DataEnums.Terrain.BEACH) or _is(cell, DataEnums.Terrain.DUNE)) and not island.terrain.is_shaded(cell):
			sands.append(cell)
	var best: Dictionary = {}
	var best_steps: int = 10
	for first: Vector2i in scrubs:
		for next: Vector2i in scrubs:
			if Vector2(next - first).length() <= patrol.point_search_tiles + 0.5:
				continue
			var steps: int = land.get_id_path(first, next).size()
			if steps == 0 or steps >= best_steps:
				continue
			for sand: Vector2i in sands:
				var gap: float = Vector2(sand - first).length()
				if gap < 2.0 or gap > 3.0 or land.get_id_path(sand, first).size() > 4:
					continue
				var behind: Vector2i = sand + Vector2i((Vector2(sand - first) / gap * 3.0).round())
				if sands.has(behind) and Vector2(behind - first).length() >= gap + 2.0:
					best = {"sand": sand, "first": first, "next": next, "behind": behind}
					best_steps = steps
					break
	return best


# guardacostas-aprieta's way out, re-pinned 2026-12-12 (el-rastro), with exactly 1 player, offline: a
# soldier 3 tiles behind has spotted them. They run the 2 or 3 tiles to scrub and crouch (hidden: the
# chase by sight breaks, and where the soldier last saw them becomes the place it searches), then get
# up and run on to other scrub more than 3 tiles from that place and crouch again, before the soldier
# has walked there and searched for 3 s. The run between the two is shorter than the 2 s a soldier's
# sight needs. The first search finds nobody, but the soldier reads their tracks in the sand (the
# next scrub is within `track_tiles`), searches there and takes them.
func test_breaking_sight_in_scrub_and_moving_on_a_few_tiles_is_tracked_and_caught() -> void:
	await _start(DAY_S)
	var pair := _scrub_beside_beach()
	var route := _escape_route(pair[1], 12.0)
	assert_false(route.is_empty(), "the sandbar has two scrub patches a short run apart, beside open sand")
	if route.is_empty():
		return
	var sand: Vector2i = route["sand"]
	var first: Vector2i = route["first"]
	var next: Vector2i = route["next"]
	assert_true(_walk_to(sand), "on the open sand")
	_light_fire(pair[1])
	_clock(patrol.horizon_warning_s + 1.0)
	assert_true(_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 18.0))
	assert_false(body.captive)
	var soldier: Creature = _soldiers()[0]
	var hunter := soldier.brain as SearchCapture
	soldier.position = IslandLayout.cell_center(route["behind"])
	soldier.facing = (body.global_position - soldier.position).normalized()
	hunter.spot(soldier, body)
	assert_eq(soldier.state_name(), &"CHASE")
	# Into the scrub and down: out of sight.
	_act(&"run", true)
	assert_true(_walk_to(first), "ran into the scrub")
	_act(&"run", false)
	_act(&"crouch", true)
	_frame()
	_frame()
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "crouched in the scrub")
	assert_ne(soldier.state_name(), &"CHASE", "hiding breaks the chase by sight")
	assert_false(body.captive)
	var lost: Vector2i = hunter.lost_at
	assert_lte(Vector2(lost - first).length(), 1.5, "it will search where it last saw them")
	# Up and on to the next scrub, and down again.
	_act(&"crouch", false)
	_act(&"run", true)
	assert_true(_walk_to(next), "ran on to the next scrub")
	_act(&"run", false)
	_act(&"crouch", true)
	_frame()
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "hidden again")
	assert_false(body.captive)
	assert_ne(soldier.state_name(), &"CHASE", "not spotted on the way: the run is shorter than its 2 s")
	assert_gt(IslandLayout.cell_center(lost).distance_to(body.global_position) / TILE, patrol.point_search_tiles, "out of the search's reach of where it lost them")
	assert_lte(IslandLayout.cell_center(lost).distance_to(body.global_position) / TILE, patrol.track_tiles, "within reach of its tracks")
	# The soldier walks to where it lost them, searches for 3 s and finds nobody there.
	var searched: Array[bool] = [false]
	var search_over := func() -> bool:
		searched[0] = searched[0] or (soldier.state_name() == &"POINT_SEARCH" and hunter.lost_at == lost)
		return searched[0] and hunter.lost_at != lost
	assert_true(_until(search_over, 20.0, DT), "it searched where it lost them")
	assert_eq(hunter.lost_at, _cell_of(body.global_position), "and read their tracks to where they hide")
	assert_true(_until(func() -> bool: return body.captive, 30.0, DT), "found where the tracks led and captured")


# --- at sea -----------------------------------------------------------------------------------------

# Walks to the east shore nearest the loop's start and swims out to it; true when swimming there.
func _swim_out() -> Vector2:
	var loop := PatrolLoop.build(island.terrain, island.built.size, patrol.route_lap_s, patrol.route_offshore_tiles)
	var start: Vector2 = loop.pose_px(0.0)
	var shore: Vector2i = Vector2i(-1, -1)
	for cell: Vector2i in _land_cells():
		if not _is(cell, DataEnums.Terrain.BEACH) and not _is(cell, DataEnums.Terrain.DUNE):
			continue
		if shore.x < 0 or IslandLayout.cell_center(cell).distance_to(start) < IslandLayout.cell_center(shore).distance_to(start):
			shore = cell
	assert_true(_walk_to(shore))
	var budget: int = 600
	while body.global_position.distance_to(start) > AT_TARGET_PX and budget > 0:
		_steer(start)
		_frame()
		budget -= 1
	_stop()
	return start


func test_a_swimmer_in_deep_water_is_chased_and_hauled_aboard() -> void:
	await _start(DAY_S)
	var start: Vector2 = _swim_out()
	assert_eq(body.movement_state, MovementStep.Move.SWIM)
	assert_eq(island.terrain.terrain_at(_cell_of(body.global_position)), DataEnums.Terrain.DEEP)
	# The boat comes round 5 tiles off: spotted by the water rule, chased.
	var loop := PatrolLoop.build(island.terrain, island.built.size, patrol.route_lap_s, patrol.route_offshore_tiles)
	var at_t: float = -1.0
	for i: int in int(patrol.route_lap_s * 10.0):
		if loop.pose_px(i * 0.1).distance_to(body.global_position) / TILE <= 5.0:
			at_t = i * 0.1
			break
	assert_gte(at_t, 0.0)
	_clock(patrol.horizon_warning_s + at_t)
	# Keep swimming out to sea.
	var away: Vector2 = (start - Vector2(island.built.size) * TILE / 2.0).normalized()
	_act(&"move_right", away.x > 0.3)
	_act(&"move_left", away.x < -0.3)
	_act(&"move_down", away.y > 0.3)
	_act(&"move_up", away.y < -0.3)
	assert_true(_until(func() -> bool: return body.captive, 10.0, DT), "hauled aboard")
	_stop()
	assert_true(body.captive_aboard, "aboard the boat")
	assert_false(body.can_be_freed(), "nobody can free a swimmer hauled aboard")
	assert_eq(alerts.count(&"water"), 1)
	assert_eq(Fechorias.of(body).count(Fechorias.Deed.SEEN), 1, "otro-nombrete: and a swimmer the boat saw")


func test_swimming_for_the_shallows_breaks_the_chase() -> void:
	await _start(DAY_S)
	_swim_out()
	var loop := PatrolLoop.build(island.terrain, island.built.size, patrol.route_lap_s, patrol.route_offshore_tiles)
	var at_t: float = -1.0
	for i: int in int(patrol.route_lap_s * 10.0):
		if loop.pose_px(i * 0.1).distance_to(body.global_position) / TILE <= 5.5:
			at_t = i * 0.1
			break
	_clock(patrol.horizon_warning_s + at_t)
	assert_true(_until(func() -> bool: return boat.state_name() == &"CHASE", 2.0, DT), "chased")
	# Swim straight back to the beach: the shallows are about 2 to 4 tiles in.
	var centre: Vector2 = Vector2(island.built.size) * TILE / 2.0
	var shallows_reached: Array[bool] = [false]
	var chase_over := func() -> bool:
		_steer(centre)
		if island.terrain.terrain_at(_cell_of(body.global_position)) == DataEnums.Terrain.SHALLOWS:
			shallows_reached[0] = true
		return boat.state_name() != &"CHASE"
	assert_true(_until(chase_over, 6.0, DT), "the chase breaks")
	_stop()
	assert_true(shallows_reached[0], "in the shallows")
	assert_false(body.captive, "nobody hauled aboard")


# --- a day fire -------------------------------------------------------------------------------------

func test_a_day_fire_5_tiles_from_the_sea_brings_the_squad_and_is_its_first_point() -> void:
	await _start(DAY_S)
	var triggers := PatrolTriggers.build(island.terrain, island.built.size, patrol)
	var fire_cell: Vector2i = Vector2i(-1, -1)
	for cell: Vector2i in _land_cells():
		if (_is(cell, DataEnums.Terrain.BEACH) or _is(cell, DataEnums.Terrain.DUNE)) and absf(triggers.distance_at(cell) - 5.0) < 0.5:
			fire_cell = cell
			break
	assert_ne(fire_cell, Vector2i(-1, -1), "a cell 5 tiles from the sea")
	_light_fire(fire_cell)
	_clock(patrol.horizon_warning_s + 1.0)
	assert_true(_until(func() -> bool: return alerts.has(&"smoke"), 3.0), "the smoke alert")
	assert_eq(alerts.count(&"sight"), 0, "with no player spotted")
	assert_eq(boat.state_name(), &"DOCKED")
	assert_true(_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 15.0), "a squad lands")
	assert_eq(brain.plan.points[0].cell, fire_cell, "the fire is the first point it searches")
	assert_eq(_soldiers().size(), 3)
