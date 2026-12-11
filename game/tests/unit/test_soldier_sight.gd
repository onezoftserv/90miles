extends GutTest
## guardacostas-capture, group 5 (design.md §5, spec "Soldier sight"), with the numbers of
## guardacostas-aprieta (2026-12-11): a soldier's cone, 8 tiles and 120° by day and a 6-tile, 60°
## flashlight at night, fills the same spot meter as the searchlight through PatrolWatch. A hidden
## player is never seen, fog blinds every soldier, a spot sends the soldier running at the player, and
## its 6.5 tiles/s chase beats a 6 tiles/s run: the lead shrinks at 0.5 tiles/s and running alone never
## breaks the chase. Hiding, fog, or being past its sight length does. Ticks are 0.1 s on the brain,
## 1/60 s in the pure footrace.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FOG: WeatherData = preload("res://tests/fixtures/content/weather/fog_test.tres")
const STEP_S: float = 0.1
const TICK: float = 1.0 / 60.0
const TILE: float = 16.0
const TOLERANCE: float = 0.000001
const DAY := DataEnums.DayPhase.DAY
const NIGHT := DataEnums.DayPhase.NIGHT

var patrol: PatrolData
var island: SmallIsland
var world: CreatureWorld
var root: Node2D
var watch: PatrolWatch
var soldier: Creature


func before_each() -> void:
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	island = SmallIsland.make(SmallIsland.PLAIN)
	world = CreatureWorld.new()
	world.terrain = island.terrain
	world.nav = CreatureNav.build(island.terrain, island.size)
	world.phase = DAY
	world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	root = Node2D.new()
	add_child_autofree(root)
	watch = PatrolWatch.new()
	watch.world = world
	soldier = Creature.make(GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData)
	soldier.world = world
	root.add_child(soldier)
	(soldier.brain as SearchCapture).patrol = patrol
	soldier.position = Vector2(17.5, 19.5) * TILE
	soldier.facing = Vector2.RIGHT
	watch.soldiers.append(soldier)


func _player(at_tiles: Vector2) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.auto_advance = false
	body.global_position = at_tiles * TILE
	return body


# The watch alone (the soldier stands still, facing right): `seconds` of 0.1 s ticks.
func _watch_for(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		watch.step(STEP_S)


# --- the cones ------------------------------------------------------------------------------------

# Re-pinned 2026-12-11 (guardacostas-aprieta): day sight 6 -> 8 tiles.
func test_by_day_the_cone_is_8_tiles_and_120_degrees() -> void:
	var cone := SightCone.for_soldier(patrol, DAY)
	assert_almost_eq(cone.range_tiles, 8.0, TOLERANCE)
	assert_almost_eq(cone.cone_deg, 120.0, TOLERANCE)
	var eye := Vector2(10.0, 10.0)
	assert_true(cone.sees(eye + Vector2(4.0, 0.0), eye, Vector2.RIGHT), "4 tiles ahead")
	assert_true(cone.sees(eye + Vector2(6.1, 0.0), eye, Vector2.RIGHT), "6.1 tiles ahead: out of sight before, seen now")
	assert_true(cone.sees(eye + Vector2(8.0, 0.0), eye, Vector2.RIGHT), "8 tiles ahead")
	assert_false(cone.sees(eye + Vector2(8.1, 0.0), eye, Vector2.RIGHT), "past 8 tiles")
	assert_true(cone.sees(eye + Vector2.RIGHT.rotated(deg_to_rad(59.0)) * 4.0, eye, Vector2.RIGHT), "59° off")
	assert_false(cone.sees(eye + Vector2.RIGHT.rotated(deg_to_rad(61.0)) * 4.0, eye, Vector2.RIGHT), "61° off")
	assert_false(cone.sees(eye + Vector2(-3.0, 0.0), eye, Vector2.RIGHT), "behind")


# Re-pinned 2026-12-11 (guardacostas-aprieta): night sight 5 -> 6 tiles.
func test_at_night_it_is_a_6_tile_60_degree_flashlight() -> void:
	var cone := SightCone.for_soldier(patrol, NIGHT)
	assert_almost_eq(cone.range_tiles, 6.0, TOLERANCE)
	assert_almost_eq(cone.cone_deg, 60.0, TOLERANCE)
	var eye := Vector2(10.0, 10.0)
	assert_true(cone.sees(eye + Vector2(6.0, 0.0), eye, Vector2.RIGHT), "6 tiles: the end of the flashlight")
	assert_false(cone.sees(eye + Vector2(6.1, 0.0), eye, Vector2.RIGHT), "past the flashlight")
	assert_false(cone.sees(eye + Vector2(7.0, 0.0), eye, Vector2.RIGHT), "7 tiles is past the flashlight")
	assert_true(cone.sees(eye + Vector2.RIGHT.rotated(deg_to_rad(29.0)) * 3.0, eye, Vector2.RIGHT))
	assert_false(cone.sees(eye + Vector2.RIGHT.rotated(deg_to_rad(31.0)) * 3.0, eye, Vector2.RIGHT))


# --- the shared spot meter ------------------------------------------------------------------------

# Spec "Seen on open sand": 4 tiles in front by day, spotted at 2 s, and the soldier runs at them.
func test_a_player_4_tiles_in_front_by_day_is_spotted_at_2_s_and_chased() -> void:
	var body := _player(Vector2(21.5, 19.5))
	_watch_for(1.9)
	assert_eq(soldier.state_name(), &"SEARCH", "not yet")
	assert_almost_eq(body.spot_meter.value, 1.9, 0.0001)
	_watch_for(0.1)
	assert_eq(soldier.state_name(), &"CHASE", "spotted at 2 s: the soldier runs at them")
	assert_eq((soldier.brain as SearchCapture).target, body)


# Spec "Crouching in scrub": a hidden player's meter never fills.
func test_a_hidden_player_in_front_is_never_seen() -> void:
	var body := _player(Vector2(20.5, 19.5))
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_watch_for(5.0)
	assert_eq(body.spot_meter.value, 0.0)
	assert_eq(soldier.state_name(), &"SEARCH")


# Spec "A flashlight at night": a player past the flashlight stays at 0. Re-pinned 2026-12-11
# (guardacostas-aprieta): the flashlight reaches 6 tiles now, so the player stands 7 tiles in front
# (it was 6 tiles against a 5-tile flashlight), and one at 6 tiles is spotted.
func test_at_night_a_player_7_tiles_in_front_is_not_seen_and_one_at_6_is() -> void:
	world.phase = NIGHT
	var body := _player(Vector2(24.5, 19.5))
	_watch_for(3.0)
	assert_eq(body.spot_meter.value, 0.0)
	assert_eq(soldier.state_name(), &"SEARCH")
	body.global_position = Vector2(23.5, 19.5) * TILE
	_watch_for(2.0)
	assert_eq(soldier.state_name(), &"CHASE", "6 tiles in front is inside the flashlight now")


func test_in_fog_no_soldier_sees_anyone() -> void:
	world.weather_override = FOG
	var body := _player(Vector2(20.5, 19.5))
	_watch_for(3.0)
	assert_eq(body.spot_meter.value, 0.0)


func test_a_boats_light_and_a_soldier_fill_one_meter_once() -> void:
	world.phase = NIGHT
	var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.world = world
	root.add_child(boat)
	watch.boats.append(boat)
	var route := boat.brain as PatrolRoute
	route.set_clock(patrol.horizon_warning_s + 5.0)
	boat.advance(0.0)
	var body := _player(Vector2(20.5, 19.5))
	# Put the body where the boat's light falls, and the soldier 3 tiles from it, facing it.
	var lit_at: Vector2 = Vector2.ZERO
	for x: int in range(10, 30):
		for y: int in range(10, 30):
			var spot := Vector2(x + 0.5, y + 0.5) * TILE
			if route.lights(spot):
				lit_at = spot
	assert_ne(lit_at, Vector2.ZERO, "the boat lights some cell")
	body.global_position = lit_at
	soldier.position = lit_at - Vector2(3.0, 0.0) * TILE
	soldier.facing = Vector2.RIGHT
	assert_true((soldier.brain as SearchCapture).sees(soldier, body.global_position))
	watch.step(1.0)
	assert_almost_eq(body.spot_meter.value, 1.0, 0.0001, "1 s of meter, not 2: one meter, filled once")


func test_a_downed_player_is_never_chased_by_a_soldier() -> void:
	var body := _player(Vector2(21.5, 19.5))
	body.meters.downed = true
	_watch_for(2.0)
	assert_eq(soldier.state_name(), &"SEARCH", "soldiers ignore downed bodies")


# --- the footrace -----------------------------------------------------------------------------------

# guardacostas-aprieta (2026-12-11) replaces the spec "Outrunning a soldier", which had the runner's lead
# grow by 1 tile a second until the chase broke at 6 tiles. Spotted 3 tiles behind by day, the player
# runs straight away at 6 tiles/s; the soldier at 6.5 gains 0.5 tiles a second, the chase never breaks,
# and it is within touch (1 tile) after 4 s.
func test_a_runner_never_beats_the_chase_and_the_lead_shrinks_at_half_a_tile_a_second() -> void:
	assert_gt(patrol.soldier_chase_tiles_s, MovementModel.RUN_SPEED, "the soldier is faster than a run")
	assert_almost_eq(patrol.soldier_chase_tiles_s - MovementModel.RUN_SPEED, 0.5, TOLERANCE)
	var cone := SightCone.for_soldier(patrol, DAY)
	var eye := Vector2(0.0, 0.0)
	var runner := Vector2(3.0, 0.0)
	var seconds: float = 0.0
	var no_senses: Array[DataEnums.Sense] = []
	var lead_at_2_s: float = -1.0
	while cone.chase_holds(runner, eye, false, no_senses) and runner.x - eye.x > patrol.capture_touch_tiles and seconds < 20.0:
		eye.x += patrol.soldier_chase_tiles_s * TICK
		runner.x += MovementModel.RUN_SPEED * TICK
		seconds += TICK
		if lead_at_2_s < 0.0 and seconds >= 2.0 - TOLERANCE:
			lead_at_2_s = runner.x - eye.x
	assert_true(cone.chase_holds(runner, eye, false, no_senses), "running did not break the chase")
	assert_almost_eq(lead_at_2_s, 2.0, 0.01, "3 tiles of lead are 2 after 2 s")
	assert_almost_eq(seconds, 4.0, TICK + TOLERANCE, "3 tiles of lead are down to the 1-tile touch in 4 s")
	# The longest lead a chase can start with is the sight length: 8 tiles, 14 s to the touch.
	assert_almost_eq((cone.range_tiles - patrol.capture_touch_tiles) / (patrol.soldier_chase_tiles_s - MovementModel.RUN_SPEED), 14.0, TOLERANCE)
	# What does break it: hiding, weather that takes sight, or being past the sight length.
	assert_false(cone.chase_holds(Vector2(1.0, 0.0), Vector2.ZERO, true, no_senses), "hiding breaks it at once")
	assert_false(cone.chase_holds(Vector2(1.0, 0.0), Vector2.ZERO, false, [DataEnums.Sense.SIGHT] as Array[DataEnums.Sense]), "fog breaks it")
	assert_true(cone.chase_holds(Vector2(8.0, 0.0), Vector2.ZERO, false, no_senses), "8 tiles: still chased")
	assert_false(cone.chase_holds(Vector2(8.1, 0.0), Vector2.ZERO, false, no_senses), "past 8 tiles: lost")


# Re-pinned 2026-12-11 (guardacostas-aprieta): the sight length is 8 tiles by day, so the player is put
# 9 tiles off (it was 7 against 6). A run alone no longer gets there; a soldier held up by the terrain
# or a lead from before the spot can.
func test_on_the_brain_the_chase_breaks_past_8_tiles_into_a_search_where_it_lost_them() -> void:
	var body := _player(Vector2(20.5, 19.5))
	var brain := soldier.brain as SearchCapture
	brain.spot(soldier, body)
	assert_eq(soldier.state_name(), &"CHASE")
	# 7 tiles off, which used to lose it, is still a chase.
	var seen_at: Vector2 = body.global_position
	soldier.advance(STEP_S)
	body.global_position = soldier.position + Vector2(7.0, 0.0) * TILE
	soldier.advance(STEP_S)
	assert_eq(soldier.state_name(), &"CHASE", "7 tiles is inside its sight")
	body.global_position = seen_at
	soldier.advance(STEP_S)
	# The player is suddenly 9 tiles off: the soldier loses them and searches where it last saw them.
	body.global_position = soldier.position + Vector2(9.0, 0.0) * TILE
	soldier.advance(STEP_S)
	assert_ne(soldier.state_name(), &"CHASE", "the chase broke")
	assert_null(brain.target)
	assert_eq(brain.lost_at, CreatureNav.cell_of(seen_at), "where it last saw them")
