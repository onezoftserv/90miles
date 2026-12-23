extends GutTest
## guardacostas-capture, group 7 (design.md §4–§7, specs "Captives", "Free a captive", "The squad
## leaves"): the docked boat and its soldiers on a test world (a 28×12 beach on deep water, no session).
## A land alert docks the boat, the dinghy rows in at 2 tiles/s and three soldiers step ashore. A
## soldier leads its captive to the dinghy at drag speed and goes back to its plan, its touch resets
## when contact breaks, it never targets a downed or dropped body, a free player frees a seated captive
## with a 1 s hold while no soldier is within 3 tiles, and a soldier coming back cancels the hold.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const STEP_S: float = 0.1
const TILE: float = 16.0
const TOLERANCE: float = 0.000001
const SIZE: Vector2i = Vector2i(48, 40)
const BEACH: Rect2i = Rect2i(10, 14, 28, 12)

var terrain: GridTerrain
var world: CreatureWorld
var root: Node2D
var watch: PatrolWatch
var boat: Creature
var brain: PatrolRoute
var patrol: PatrolData
var spawned: Array[Creature] = []


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	terrain = GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.DEEP
	terrain.fill_rect(Rect2i(Vector2i.ZERO, SIZE), DataEnums.Terrain.DEEP)
	terrain.fill_rect(BEACH, DataEnums.Terrain.BEACH)
	terrain.fill_rect(Rect2i(30, 20, 3, 3), DataEnums.Terrain.SCRUB)
	world = CreatureWorld.new()
	world.terrain = terrain
	world.nav = CreatureNav.build(terrain, SIZE)
	world.phase = DataEnums.DayPhase.DAY
	world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	world.island_id = &"test_beach"
	world.spawner = _spawn
	root = Node2D.new()
	add_child_autofree(root)
	watch = PatrolWatch.new()
	watch.world = world
	world.watch = watch
	spawned.clear()
	boat = Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.world = world
	root.add_child(boat)
	brain = boat.brain as PatrolRoute
	patrol = boat.data.patrol
	watch.boats.append(boat)
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)


func _spawn(data: CreatureData, at: Vector2) -> Creature:
	var made := Creature.make(data)
	made.position = at
	root.add_child(made)
	spawned.append(made)
	return made


func _player(cell: Vector2) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.auto_advance = false
	body.global_position = (cell + Vector2(0.5, 0.5)) * TILE
	return body


# The boat, its soldiers and the meter watch, for `seconds` of 0.1 s ticks.
func _run(seconds: float, bodies: Array[PlayerBody] = []) -> void:
	for i: int in roundi(seconds / STEP_S):
		_tick(bodies)


func _tick(bodies: Array[PlayerBody] = []) -> void:
	for body: PlayerBody in bodies:
		body.advance(STEP_S)
	boat.advance(STEP_S)
	for soldier: Creature in brain.soldiers.duplicate():
		if is_instance_valid(soldier):
			soldier.advance(STEP_S)
	watch.step(STEP_S)


# A player spotted on the beach docks the boat; the squad is ashore when this returns. The spotted
# player is moved far off (and hidden), so no soldier chases them.
func _land_squad() -> PlayerBody:
	var spotted := _player(Vector2(20, 15))
	brain.spot(spotted, &"sight")
	assert_eq(boat.state_name(), &"DOCKED", "a spot on land docks the boat")
	assert_eq(boat.squad_state, PatrolRoute.Squad.ROWING_IN)
	spotted.global_position = Vector2(2.5, 2.5) * TILE
	spotted.stealth_state = MovementStep.Stealth.SUBMERGED
	var seconds: float = 0.0
	while boat.squad_state == PatrolRoute.Squad.ROWING_IN and seconds < 20.0:
		_tick()
		seconds += STEP_S
	assert_eq(boat.squad_state, PatrolRoute.Squad.ASHORE)
	assert_eq(brain.soldiers.size(), 3, "three soldiers step ashore")
	return spotted


func _soldier(index: int = 0) -> Creature:
	return brain.soldiers[index]


func _landing_px() -> Vector2:
	return IslandLayout.cell_center(boat.landing)


# The cell `tiles` from the landing, inland along the beach (toward its middle).
func _inland(tiles: int) -> Vector2:
	var middle: Vector2 = Vector2(BEACH.get_center())
	var step: int = 1 if middle.x > boat.landing.x else -1
	return Vector2(boat.landing) + Vector2(step * tiles, 0)


# Every soldier but `keep` stands far up the beach, idle (walking nowhere).
func _send_away(keep: Creature = null) -> void:
	var at: int = 0
	for soldier: Creature in brain.soldiers:
		if soldier == keep:
			continue
		soldier.position = Vector2(36.5 - at, 24.5) * TILE
		at += 1


# --- the boat while its squad is ashore -------------------------------------------------------------

# la-lancha-espera: a swimmer the boat sees meanwhile turns its light, and no more: it stays docked, its
# squad's time goes on, and the squad leaves when it is up.
func test_a_swimmer_seen_while_the_squad_is_ashore_never_makes_the_boat_forget_it() -> void:
	var swimmer := _land_squad()
	swimmer.global_position = boat.position + Vector2(3.0 * TILE, 0.0)
	swimmer.stealth_state = MovementStep.Stealth.VISIBLE
	swimmer.movement_state = MovementStep.Move.SWIM
	watch_signals(boat)
	_run(5.0)
	assert_signal_emitted(boat, "patrol_alerted", "the boat sees them")
	assert_eq(boat.state_name(), &"DOCKED", "and waits for its squad")
	assert_eq(brain.locked, swimmer, "its light on them")
	swimmer.global_position = Vector2(2.5, 2.5) * TILE
	swimmer.stealth_state = MovementStep.Stealth.SUBMERGED
	var seconds: float = 5.0
	while brain.squad_ashore() and seconds < patrol.vigil_search_s(0) + 60.0:
		_tick()
		seconds += STEP_S
	assert_false(brain.squad_ashore(), "the squad goes when its time is up")
	assert_true(brain.soldiers.is_empty(), "no soldier left behind")


# --- the landing ----------------------------------------------------------------------------------

func test_a_land_alert_docks_the_boat_and_the_dinghy_rows_in_at_2_tiles_per_second() -> void:
	var spotted := _player(Vector2(20, 15))
	var at: Vector2 = boat.position
	watch_signals(boat)
	brain.spot(spotted, &"sight")
	assert_eq(boat.state_name(), &"DOCKED")
	assert_signal_emit_count(boat, "patrol_alerted", 1)
	assert_true(terrain.terrain_at(boat.landing) == DataEnums.Terrain.BEACH, "the landing is beach")
	var row_s: float = SquadPlan.row_time_s(at / TILE, boat.landing, patrol.landing_speed_tiles_s)
	spotted.global_position = Vector2(2.5, 2.5) * TILE
	spotted.stealth_state = MovementStep.Stealth.SUBMERGED
	var seconds: float = 0.0
	while boat.squad_state == PatrolRoute.Squad.ROWING_IN and seconds < 20.0:
		_tick()
		seconds += STEP_S
	assert_almost_eq(seconds, row_s, STEP_S + TOLERANCE, "the row takes distance / 2 tiles/s")
	assert_eq(boat.position, at, "the boat stopped where it was")
	assert_eq(brain.soldiers.size(), 3)
	for soldier: Creature in brain.soldiers:
		assert_lte(soldier.position.distance_to(_landing_px()), 1.5 * TILE, "on the landing")
		assert_eq((soldier.brain as SearchCapture).squad, brain)
	assert_eq(watch.soldiers.size(), 3, "every soldier is a sight source")


# --- the escort -----------------------------------------------------------------------------------

func test_a_captive_is_led_to_the_dinghy_at_2_tiles_per_second_and_the_soldier_goes_back() -> void:
	_land_squad()
	var soldier := _soldier()
	_send_away(soldier)
	var body := _player(_inland(6))
	soldier.position = body.global_position - Vector2(TILE * 0.5, 0.0)
	(soldier.brain as SearchCapture).spot(soldier, body)
	var seconds: float = 0.0
	while not body.captive and seconds < 5.0:
		_tick([body])
		seconds += STEP_S
	# Re-pinned 2026-12-11 (guardacostas-aprieta): capture_touch_s 2 -> 1.
	assert_true(body.captive, "a 1 s touch captures")
	assert_almost_eq(seconds, 1.0, STEP_S + TOLERANCE)
	assert_eq(soldier.state_name(), &"ESCORT")
	var walk: float = 0.0
	while soldier.state_name() == &"ESCORT" and walk < 10.0:
		_tick([body])
		walk += STEP_S
		assert_lte(body.global_position.distance_to(soldier.position), 1.6 * TILE, "the captive follows its soldier")
	var gap_tiles: float = 6.0
	assert_almost_eq(walk, gap_tiles / MovementModel.DRAG_SPEED, 1.0, "at drag speed, about 3 s")
	assert_true(brain.seated.has(body), "sitting in the dinghy")
	assert_eq(body.global_position, _landing_px(), "on the landing cell")
	assert_ne(soldier.state_name(), &"ESCORT", "the soldier goes back to its plan")
	assert_ne(soldier.state_name(), &"CHASE")
	_run(2.0, [body])
	assert_eq(body.global_position, _landing_px(), "a seated captive stays put")


func test_a_captive_cannot_move() -> void:
	_land_squad()
	var body := _player(Vector2(boat.landing))
	CaptureRules.capture(body, _soldier(), patrol)
	brain.seat(body)
	body.intent = MoveIntent.create(Vector2.RIGHT, true, false, false)
	var at: Vector2 = body.global_position
	_run(1.0, [body])
	assert_eq(body.global_position, at)


# --- the touch ------------------------------------------------------------------------------------

func test_the_touch_resets_when_contact_breaks() -> void:
	_land_squad()
	var soldier := _soldier()
	_send_away(soldier)
	var body := _player(_inland(6))
	var brain_s := soldier.brain as SearchCapture
	soldier.position = body.global_position - Vector2(TILE * 0.5, 0.0)
	brain_s.spot(soldier, body)
	# Re-pinned 2026-12-11 (guardacostas-aprieta): capture_touch_s 2 -> 1, so the contact that breaks is
	# 0.5 s long (it was 1.5 s of 2) and the fresh count is 1 s.
	for i: int in 5:
		body.global_position = soldier.position + Vector2(TILE * 0.5, 0.0)
		_tick()
	assert_almost_eq(brain_s.touch_s, 0.5, 0.11)
	assert_false(body.captive)
	# Out of reach for a tick (still in sight): the count starts again.
	body.global_position = soldier.position + Vector2(3.0 * TILE, 0.0)
	_tick()
	assert_eq(brain_s.touch_s, 0.0)
	var seconds: float = 0.0
	while not body.captive and seconds < 5.0:
		body.global_position = soldier.position + Vector2(TILE * 0.5, 0.0)
		_tick()
		seconds += STEP_S
	assert_almost_eq(seconds, 1.0, STEP_S + TOLERANCE, "a fresh 1 s of touch")


func test_downed_and_dropped_bodies_are_never_targets() -> void:
	_land_squad()
	var soldier := _soldier()
	var downed := _player(_inland(2))
	downed.meters.downed = true
	(soldier.brain as SearchCapture).spot(soldier, downed)
	assert_ne(soldier.state_name(), &"CHASE")
	var dropped := _player(_inland(3))
	dropped.net.net_dropped = true
	(soldier.brain as SearchCapture).spot(soldier, dropped)
	assert_ne(soldier.state_name(), &"CHASE")
	assert_false(SearchCapture.can_target(downed))
	assert_false(SearchCapture.can_target(dropped))


# --- freeing --------------------------------------------------------------------------------------

func _seated_captive() -> PlayerBody:
	_land_squad()
	var body := _player(Vector2(boat.landing))
	CaptureRules.capture(body, _soldier(), patrol)
	brain.seat(body)
	return body


func _hold(helper: PlayerBody, captive: PlayerBody, seconds: float, each: Callable = Callable()) -> void:
	helper.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in roundi(seconds / STEP_S):
		if each.is_valid():
			each.call(i)
		captive.advance(STEP_S)
		helper.advance(STEP_S)


func test_a_free_player_frees_a_seated_captive_with_a_1_s_hold_when_no_soldier_is_within_3_tiles() -> void:
	var captive := _seated_captive()
	_send_away()
	var helper := _player(Vector2(boat.landing) + Vector2(0.6, 0))
	assert_false(captive.free_handle.guard_near())
	_hold(helper, captive, 0.9)
	assert_true(captive.captive, "not yet")
	_hold(helper, captive, 0.2)
	assert_false(captive.captive, "freed after 1 s")
	assert_eq(captive.global_position, _landing_px(), "standing on the landing beach")


func test_a_soldier_coming_within_3_tiles_cancels_the_hold() -> void:
	var captive := _seated_captive()
	_send_away()
	var helper := _player(Vector2(boat.landing) + Vector2(0.6, 0))
	var guard := _soldier(1)
	_hold(helper, captive, 1.5, func(i: int) -> void:
		if i == 5:
			guard.position = captive.global_position + Vector2(2.0 * TILE, 0.0))
	assert_true(captive.captive, "the guard came back at 0.5 s: the captive stays a captive")
	assert_true(captive.free_handle.guard_near())


func test_a_captive_hauled_aboard_cannot_be_freed() -> void:
	var body := _player(Vector2(2, 2))
	CaptureRules.capture(body, boat, patrol, true)
	assert_true(body.captive)
	assert_false(body.can_be_freed())


# --- leaving --------------------------------------------------------------------------------------

func test_the_squad_leaves_with_its_captive_and_the_boat_resumes_its_lap() -> void:
	var captive := _seated_captive()
	var free_player := _player(Vector2(2, 2))
	free_player.global_position = Vector2(36.5, 15.5) * TILE
	free_player.stealth_state = MovementStep.Stealth.HIDDEN
	watch_signals(brain)
	var clock_at: float = brain.clock_s
	brain.plan.elapsed_s = patrol.search_duration_s
	var seconds: float = 0.0
	while boat.state_name() == &"DOCKED" and seconds < 60.0:
		_tick([captive])
		seconds += STEP_S
	assert_eq(boat.state_name(), &"LAP", "the boat resumes its lap")
	assert_eq(brain.clock_s, clock_at, "where it stopped")
	assert_eq(boat.squad_state, PatrolRoute.Squad.NONE)
	assert_signal_emitted(brain, "rowed_out")
	var rowed: Array = get_signal_parameters(brain, "rowed_out", 0)
	assert_eq(rowed[0], [captive] as Array[PlayerBody], "with its captive")
	assert_eq(boat.alert_cause, PatrolData.TAKEN, "atencion-atencion: and it does not call that nobody was found")
	for soldier: Creature in spawned:
		assert_true(not is_instance_valid(soldier) or soldier.is_queued_for_deletion(), "the soldiers went aboard")


# --- found or seen (design.md §5) ---------------------------------------------------------------------

# Spec "Hiding by your own fire", on the brain: a hidden player within 2 tiles of a searched point is
# found and captured where they hide.
func test_a_hidden_player_found_at_a_point_is_captured_where_they_hide() -> void:
	_land_squad()
	var soldier := _soldier()
	_send_away(soldier)
	var point: Vector2i = Vector2i(_inland(4))
	brain.plan.set_last_known(point, {0: soldier.position / TILE})
	var body := _player(Vector2(point) + Vector2(1, 0))
	body.stealth_state = MovementStep.Stealth.HIDDEN
	var seconds: float = 0.0
	while not body.captive and seconds < 30.0:
		_tick()
		body.stealth_state = MovementStep.Stealth.HIDDEN
		seconds += STEP_S
	assert_true(body.captive, "found by the point search, then caught by the touch while still hiding")


# Design.md §5 rejects the Bush Hat rule: a player spotted by sight who then hides shakes the soldier.
func test_a_player_spotted_by_sight_who_hides_shakes_the_soldier() -> void:
	_land_squad()
	var soldier := _soldier()
	_send_away(soldier)
	var body := _player(_inland(6))
	soldier.position = body.global_position - Vector2(3.0 * TILE, 0.0)
	(soldier.brain as SearchCapture).spot(soldier, body)
	_tick()
	assert_eq(soldier.state_name(), &"CHASE")
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_tick()
	assert_ne(soldier.state_name(), &"CHASE", "hiding breaks a chase by sight")
	assert_false(body.captive)


# --- the soldier is faster (guardacostas-aprieta, 2026-12-11) ------------------------------------------

# A lone player and one soldier on the open beach: the soldier 2 tiles behind, both running the same way.
func _open_race(lead_tiles: float) -> Array:
	_land_squad()
	var soldier := _soldier()
	_send_away(soldier)
	var body := _player(Vector2(BEACH.position.x + 1.0 + lead_tiles, 16.0))
	soldier.position = body.global_position - Vector2(lead_tiles * TILE, 0.0)
	soldier.facing = Vector2.RIGHT
	(soldier.brain as SearchCapture).spot(soldier, body)
	assert_eq(soldier.state_name(), &"CHASE")
	return [soldier, body]


# Spec "A runner in the open is caught": a spotted player who runs straight away over open sand at
# 6 tiles/s loses 0.5 tiles of lead a second to the soldier's 6.5, and is captured after 1 s of touch.
func test_a_lone_runner_in_the_open_is_caught_by_the_faster_soldier() -> void:
	assert_gt(patrol.soldier_chase_tiles_s, MovementModel.RUN_SPEED, "the soldier is faster than a run")
	var race := _open_race(2.0)
	var soldier: Creature = race[0]
	var body: PlayerBody = race[1]
	body.intent = MoveIntent.create(Vector2.RIGHT, true, false, false)
	var closing: float = patrol.soldier_chase_tiles_s - MovementModel.RUN_SPEED
	var seconds: float = 0.0
	var widest: float = 2.0
	var gap_at_1_s: float = -1.0
	while not body.captive and seconds < 8.0:
		_tick([body])
		seconds += STEP_S
		assert_ne(soldier.state_name(), &"SEARCH", "running never breaks the chase")
		widest = maxf(widest, body.global_position.distance_to(soldier.position) / TILE)
		if is_equal_approx(seconds, 1.0):
			gap_at_1_s = body.global_position.distance_to(soldier.position) / TILE
	assert_true(body.captive, "caught in the open")
	assert_eq(terrain.terrain_at(Vector2i((body.global_position / TILE).floor())), DataEnums.Terrain.BEACH, "still on the open beach")
	assert_almost_eq(gap_at_1_s, 2.0 - closing, 0.2, "the lead shrinks at 0.5 tiles/s")
	assert_lte(widest, 2.0 + 6.0 * STEP_S + 0.01, "the lead never grows")
	# 1 tile of lead to lose at 0.5 tiles/s, then the 1 s touch.
	assert_almost_eq(seconds, (2.0 - patrol.capture_touch_tiles) / closing + patrol.capture_touch_s, 0.5)


# The lone player of `_open_race` hides (the chase by sight breaks), ends `away_tiles` from where the
# soldier lost them, still hidden, and the soldier searches that place. Returns [soldier, body] once its
# point search is over or it has found them.
func _hide_and_wait(away_tiles: float, toward: Vector2 = Vector2.DOWN) -> Array:
	var race := _open_race(4.0)
	var soldier: Creature = race[0]
	var body: PlayerBody = race[1]
	var brain_s := soldier.brain as SearchCapture
	_tick()
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_tick()
	assert_eq(soldier.state_name(), &"SEARCH", "hiding breaks the chase by sight")
	var lost: Vector2i = brain_s.lost_at
	assert_eq(lost, CreatureNav.cell_of(body.global_position), "it will search where it last saw them")
	body.global_position = CreatureNav.center_of(lost) + toward * away_tiles * TILE
	var seconds: float = 0.0
	var searched: bool = false
	while seconds < 15.0 and not body.captive and brain_s.target == null:
		_tick()
		body.stealth_state = MovementStep.Stealth.HIDDEN
		seconds += STEP_S
		if searched and soldier.state_name() != &"POINT_SEARCH":
			break
		searched = searched or soldier.state_name() == &"POINT_SEARCH"
	assert_true(searched, "the soldier searched the place")
	return [soldier, body]


# Spec "Breaking sight and moving on" (re-pinned 2026-12-12, el-rastro): hidden and more than
# `point_search_tiles` from where the soldier lost them when it searches there, a lone player is not
# found there; but within `track_tiles` on land the soldier reads their tracks, searches where they
# hide and finds them.
func test_a_lone_player_who_hides_a_few_tiles_on_is_tracked_and_found() -> void:
	assert_gt(patrol.track_tiles, patrol.point_search_tiles + 1.0, "tracks reach past the point search")
	var pair := _hide_and_wait(patrol.point_search_tiles + 1.0)
	var soldier: Creature = pair[0]
	var body: PlayerBody = pair[1]
	var brain_s := soldier.brain as SearchCapture
	assert_null(brain_s.target, "not found at the first place")
	assert_eq(brain_s.lost_at, CreatureNav.cell_of(body.global_position), "its tracks lead to where they hide")
	var seconds: float = 0.0
	while seconds < 15.0 and brain_s.target == null:
		_tick()
		body.stealth_state = MovementStep.Stealth.HIDDEN
		seconds += STEP_S
	assert_eq(brain_s.target, body, "found where the tracks led")
	assert_true(brain_s.is_exposed(), "found by a search: hiding there no longer hides them")


# Spec "Breaking sight and moving on": farther than `track_tiles` on land when the place where it lost
# them has been searched, a lone player is neither found nor tracked.
func test_a_lone_player_who_breaks_sight_and_moves_on_far_is_not_found() -> void:
	var pair := _hide_and_wait(patrol.track_tiles + 1.0, Vector2.RIGHT)
	var soldier: Creature = pair[0]
	var body: PlayerBody = pair[1]
	var brain_s := soldier.brain as SearchCapture
	assert_null(brain_s.target, "moved on: not found")
	assert_ne(soldier.state_name(), &"CHASE")
	assert_ne(brain_s.lost_at, CreatureNav.cell_of(body.global_position), "too far: no tracks to read")
	assert_false(body.captive)
	for i: int in roundi(8.0 / STEP_S):
		_tick()
		body.stealth_state = MovementStep.Stealth.HIDDEN
	assert_null(brain_s.target, "and left alone afterwards")
	assert_false(body.captive)


# Spec "Water keeps no tracks": a lone player who breaks sight and slips into the sea a few tiles on
# is not tracked there.
func test_water_keeps_no_tracks() -> void:
	var pair := _hide_and_wait(patrol.point_search_tiles + 1.5, Vector2.UP)
	var soldier: Creature = pair[0]
	var body: PlayerBody = pair[1]
	var brain_s := soldier.brain as SearchCapture
	assert_eq(terrain.terrain_at(CreatureNav.cell_of(body.global_position)), DataEnums.Terrain.DEEP, "in the sea")
	assert_null(brain_s.target, "not found")
	assert_ne(brain_s.lost_at, CreatureNav.cell_of(body.global_position), "no tracks in the water")


# Spec "Breaking sight and moving on": tracks are read `track_reads` times, then given up.
func test_tracks_are_read_once_then_given_up() -> void:
	assert_eq(patrol.track_reads, 1, "one read")
	var pair := _hide_and_wait(patrol.point_search_tiles + 1.0)
	var soldier: Creature = pair[0]
	var body: PlayerBody = pair[1]
	var brain_s := soldier.brain as SearchCapture
	var first: Vector2i = brain_s.lost_at
	# They slip on again before the second search: 4 more tiles along the beach.
	body.global_position = CreatureNav.center_of(first) + Vector2(patrol.point_search_tiles + 1.0, 0.0) * TILE
	var seconds: float = 0.0
	var searched: bool = false
	while seconds < 15.0 and brain_s.target == null:
		_tick()
		body.stealth_state = MovementStep.Stealth.HIDDEN
		seconds += STEP_S
		if searched and soldier.state_name() != &"POINT_SEARCH":
			break
		searched = searched or soldier.state_name() == &"POINT_SEARCH"
	assert_true(searched, "it searched where the tracks led")
	assert_null(brain_s.target, "not found there")
	assert_ne(brain_s.lost_at, CreatureNav.cell_of(body.global_position), "no second read")


# Spec "Staying where it lost you": 2.5 tiles from that place was safe when the search reached 2 tiles;
# it reaches 3 now, so a player who does not move on is found, and hiding there no longer hides them.
func test_a_lone_player_who_hides_but_stays_near_the_lost_spot_is_found() -> void:
	var pair := _hide_and_wait(patrol.point_search_tiles - 0.5)
	var soldier: Creature = pair[0]
	var body: PlayerBody = pair[1]
	var brain_s := soldier.brain as SearchCapture
	assert_eq(brain_s.target, body, "still 2.5 tiles from where they were lost: found")
	assert_eq(soldier.state_name(), &"CHASE")
	assert_true(brain_s.is_exposed(), "found by a search: hiding there no longer hides them")


# --- one squad at a time --------------------------------------------------------------------------

# Specs "One squad at a time" and "A second boat while the squad is ashore".
func test_a_second_boat_lands_no_squad_and_moves_the_squads_last_known_position() -> void:
	_land_squad()
	var second := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	second.world = world
	root.add_child(second)
	watch.boats.append(second)
	var second_brain := second.brain as PatrolRoute
	second_brain.set_clock(patrol.horizon_warning_s + 40.0)
	second.advance(0.0)
	var seen := _player(_inland(8))
	var spawned_before: int = spawned.size()
	second_brain.spot(seen, &"sight")
	assert_eq(second.state_name(), &"ALERT_LOCK", "the plain alert")
	assert_eq(second.squad_state, PatrolRoute.Squad.NONE, "no second squad")
	assert_eq(spawned.size(), spawned_before, "nobody else landed")
	assert_eq(brain.plan.last_known(), CreatureNav.cell_of(seen.global_position), "the squad's last known position moved there")


# Spec "A squall recalls the squad".
func test_a_squall_recalls_the_squad_and_then_the_boat_leaves_sight() -> void:
	var captive := _seated_captive()
	var free_player := _player(Vector2(2, 2))
	free_player.global_position = Vector2(36.5, 15.5) * TILE
	free_player.stealth_state = MovementStep.Stealth.HIDDEN
	brain.plan.elapsed_s = 40.0
	watch_signals(brain)
	world.weather_override = GameState.content.get_entry(&"weather", &"squall") as WeatherData
	assert_true(world.weather_override.patrols_in_port)
	_tick([captive])
	assert_true(brain.squad_leaving(), "the soldiers walk back at once")
	assert_eq(boat.state_name(), &"DOCKED", "the boat waits for them")
	var seconds: float = 0.0
	while boat.state_name() != &"AWAY" and seconds < 60.0:
		_tick([captive])
		seconds += STEP_S
	assert_signal_emitted(brain, "rowed_out", "they rowed out with their captive")
	assert_eq(boat.state_name(), &"AWAY", "then the boat leaves sight")
	assert_eq(boat.squad_state, PatrolRoute.Squad.NONE)


# atencion-atencion: with nobody caught, a squad that goes back aboard, and a search that ends, are called off
# as they always were; with a swimmer aboard, the search ends on what they took.
func test_what_a_boat_calls_as_it_goes_on_tells_whether_it_caught_somebody() -> void:
	_land_squad()
	brain.plan.elapsed_s = patrol.search_duration_s
	var seconds: float = 0.0
	while boat.state_name() == &"DOCKED" and seconds < 60.0:
		_tick()
		seconds += STEP_S
	assert_eq(boat.state_name(), &"LAP")
	assert_ne(boat.alert_cause, PatrolData.TAKEN, "nobody was caught")
	for caught: bool in [false, true]:
		var swimmer := _player(Vector2(2, 2))
		swimmer.stealth_state = MovementStep.Stealth.SUBMERGED
		if caught:
			CaptureRules.capture(swimmer, boat, patrol, true)
			brain.aboard.append(swimmer)
		boat.alert_cause = PatrolData.ALERT_CAUSES.find(&"water")
		brain.call(&"_search_from", swimmer.global_position)
		var serial: int = boat.alert_serial
		_run(patrol.alert_s + 1.0)
		assert_eq(boat.alert_serial, serial + 1, "it calls once as it goes on")
		assert_eq(boat.alert_cause == PatrolData.TAKEN, caught)


# A swimmer hauled aboard rides with the boat; when it leaves sight it hands them to the keeper.
func test_a_hauled_captive_is_handed_over_when_the_boat_leaves_sight() -> void:
	var swimmer := _player(Vector2(2, 2))
	CaptureRules.capture(swimmer, boat, patrol, true)
	brain.aboard.append(swimmer)
	_tick([swimmer])
	assert_eq(swimmer.global_position, boat.position, "carried aboard")
	watch_signals(brain)
	brain.set_clock(patrol.horizon_warning_s + patrol.route_lap_s + 1.0)
	_tick([swimmer])
	assert_eq(boat.state_name(), &"AWAY")
	assert_signal_emitted(brain, "rowed_out")
	var handed: Array = get_signal_parameters(brain, "rowed_out", 0)
	assert_eq(handed[0], [swimmer] as Array[PlayerBody])
	assert_true(brain.aboard.is_empty())
