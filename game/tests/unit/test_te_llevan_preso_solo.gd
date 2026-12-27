extends GutTest
## te-llevan-preso with exactly 1 player, offline, through the game shell on the real sandbar (no hosting, no port, no
## second peer), stepped by hand:
## - guardacostas-stealth "The arrest is seen to its end", "The launch waits for the scene": caught, the lone player is
##   out of play and drawn, led on the rope to the dinghy, rowed out in it and sat on the launch's deck, which lies
##   there till the captain has said it all; hurried on, it ends clean.
## - "Capture staging": the view holds a place of the world, whatever the host does with the body the camera hangs on.
## - art-pass "Whoever is in a guard's boat sits in it": no hull opens round them; the swimmer hauled aboard is lifted
##   out of the water and sits. "The squad comes ashore in its boat": its soldiers stand at the hull's sides, haul it and
##   get in one after another, its bow where it lay. "The launch comes from the open sea", its dinghy let down beside
##   it. "Soldiers stand in the water they are in".
## - "A second capture on one visit": the party is set down again behind the dark.
## - And what two readers found after it: nobody thinks aloud over the beach they were led from; whoever was hurried off
##   beside the hull is seen through houses again; the launch that saw a raft leave sails in too, its dinghy beside it;
##   and with two launches about the view is on the one that took them.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.05
const NIGHT_S: float = 430.0
## A picture that goes farther than this in one step of STEP_S has jumped.
const VIEW_STEP_PX: float = 40.0
## The middle of the beached dinghy, from its keel's: whoever is drawn there stands in it.
const HULL_MIDDLE: Rect2 = Rect2(-16.0, -6.0, 32.0, 12.0)

var settings_path: String = UserTmp.path("test_te_llevan_preso_solo_settings.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var keeper: CaptureScene
var patrol: PatrolData
var boat: Creature
var brain: PatrolRoute
var deck: PatrolLook
var squad: SquadLook


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The solo run on the sandbar, its one boat and its player moved by the test alone.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	keeper = CaptureScene.of(session)
	await wait_physics_frames(2)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	_weather(&"calm")
	spawner.set_physics_process(false)
	for creature: Creature in spawner.creatures():
		creature.set_physics_process(false)
	boat = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute
	deck = boat.get_node(^"PatrolLook") as PatrolLook
	squad = boat.get_node(^"SquadLook") as SquadLook


func _weather(id: StringName) -> void:
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.world.weather_override = GameState.content.get_entry(&"weather", id) as WeatherData


# One step of the host's rules and of everybody's drawing.
func _tick(delta: float = STEP_S) -> void:
	boat.advance(delta)
	for soldier: Creature in brain.soldiers.duplicate():
		if is_instance_valid(soldier) and not soldier.is_queued_for_deletion():
			soldier.set_physics_process(false)
			soldier.advance(delta)
	body.advance(delta)
	deck.step(delta)
	squad.step(delta)
	for soldier: Creature in _soldiers():
		(soldier.get_node(^"SquadLook") as SquadLook).step(delta)
	var look := body.get_node(^"Look") as PlayerLook
	look.step(delta)
	look.acts.place(look)
	shell.hud.capture_stage.tick(delta)


# Every soldier who still stands on the island.
func _soldiers() -> Array[Creature]:
	var found: Array[Creature] = []
	for soldier: Creature in brain.soldiers:
		if is_instance_valid(soldier) and not soldier.is_queued_for_deletion():
			found.append(soldier)
	return found


# The boat on its lap, off the beach, and its squad ashore for somebody it saw on land.
func _land_squad() -> void:
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	_tick(0.0)
	brain.spot(body, &"sight")
	body.stealth_state = MovementStep.Stealth.SUBMERGED
	_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 20.0)
	assert_eq(boat.squad_state, PatrolRoute.Squad.ASHORE)
	body.stealth_state = MovementStep.Stealth.VISIBLE


# Steps until `done`, for `most_s` seconds at most; whether it came. `each` is called after every step.
func _tick_until(done: Callable, most_s: float, each: Callable = Callable()) -> bool:
	for i: int in roundi(most_s / STEP_S):
		if done.call():
			return true
		_tick()
		if each.is_valid():
			each.call()
	return done.call()


func _landing() -> Vector2:
	return IslandLayout.cell_center(boat.landing)


# A dry cell inland of the landing, about `tiles` from it.
func _inland(tiles: float) -> Vector2:
	var best: Vector2 = Vector2.INF
	for y: int in range(-14, 15):
		for x: int in range(-14, 15):
			var at: Vector2 = _landing() + Vector2(x, y) * TILE
			if not GroundLook.is_dry(session, session.to_global(at)):
				continue
			if not best.is_finite() or absf(at.distance_to(_landing()) - tiles * TILE) < absf(best.distance_to(_landing()) - tiles * TILE):
				best = at
	return best


# The nearest soldier runs up to the player at `at` and catches them; the captain's scene begins.
func _get_caught(at: Vector2) -> Creature:
	body.global_position = session.to_global(at)
	var soldier: Creature = brain.soldiers[0]
	soldier.position = at - Vector2(TILE * 0.5, 0.0)
	(soldier.brain as SearchCapture).spot(soldier, body)
	assert_true(_tick_until(func() -> bool: return body.captive or keeper.playing, 6.0), "caught")
	await wait_process_frames(2)
	assert_true(keeper.playing, "alone, that is the whole party: the captain speaks")
	return soldier


func _play_out() -> void:
	for i: int in 40:
		if not keeper.playing:
			break
		keeper.skip()
	await wait_process_frames(3)


# --- taken, from the hand on the shoulder to the launch ---------------------------------------------

func test_solo_caught_you_are_led_to_the_boat_rowed_out_and_sat_on_the_launch() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(7.0))
	var look := body.get_node(^"Look") as PlayerLook
	assert_true(body.left_island, "out of play from the first moment")
	assert_eq(body.collision_layer, 0)
	assert_true(body.led_away)
	assert_true(body.is_visible_in_tree(), "and still there to be seen")
	var seen: Dictionary[String, bool] = {}
	var from: Vector2 = body.global_position
	var stage: CaptureStage = shell.hud.capture_stage
	var view: Array[Vector2] = [Vector2.INF]
	var each := func() -> void:
		var rider := BoatRider.of(body)
		if rider == null:
			seen["walked"] = seen.has("walked") or body.global_position.distance_to(from) > 2.0 * TILE
			assert_true(look.visible, "drawn on their own feet")
			for soldier: Creature in _soldiers():
				seen["roped"] = seen.has("roped") and seen["roped"] or (soldier.get_node(^"SquadLook") as SquadLook).rope_to != Vector2.INF
		else:
			assert_false(look.visible, "one picture of one person")
			assert_true(rider.is_visible_in_tree())
			assert_eq(rider.offset, rider.offset.round(), "whole pixels")
			seen["in the dinghy" if rider.get_parent() is DinghyLook else "on the deck"] = true
			if boat.squad_state == PatrolRoute.Squad.ROWING_OUT:
				seen["rowed"] = true
				assert_false(rider.get_parent() is DinghyLook and not squad.dinghy.visible, "in a boat that is there")
		for soldier_hull: CanvasItem in [squad.dinghy.sprite, deck.hull]:
			var through := soldier_hull.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
			if through != null and rider != null:
				assert_eq(through.points_behind().size(), 0, "no hole through a hull round whoever is in it")
		if view[0].is_finite():
			assert_lt(stage.view_px.distance_to(view[0]), VIEW_STEP_PX, "the view never jumps")
		view[0] = stage.view_px
	var aboard := func() -> bool:
		var rider := BoatRider.of(body)
		return rider != null and rider.get_parent() is PatrolLook and rider.over >= 1.0
	assert_true(_tick_until(aboard, 40.0, each), "they sit on the launch in the end")
	for stage_seen: String in ["walked", "roped", "in the dinghy", "rowed", "on the deck"]:
		assert_true(seen.get(stage_seen, false), stage_seen)
	assert_true(keeper.playing, "while the captain talks")
	await _play_out()
	assert_false(body.left_island, "and it ends clean")
	assert_false(body.led_away)
	assert_true(look.visible)
	assert_true(body.visible)
	assert_null(BoatRider.of(body))
	assert_false(body.is_in_group(BoatAfloat.RIDES))


func test_solo_the_launch_waits_for_the_captain_even_in_a_squall() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(3.0))
	assert_true(_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.NONE, 40.0), "rowed out")
	var at: Vector2 = boat.global_position
	_weather(&"squall")
	for i: int in 400:
		_tick()
	assert_true(keeper.playing)
	assert_eq(boat.global_position, at, "it lies where it was")
	assert_true(deck.hull_visible, "in the picture")
	assert_not_null(BoatRider.of(body), "with them on its deck")


func test_solo_a_press_hurries_it_and_it_ends_clean_on_the_way_to_the_boat() -> void:
	await _start()
	var solid: int = body.collision_layer
	_land_squad()
	await _get_caught(_inland(7.0))
	for i: int in 10:
		_tick()
	assert_null(BoatRider.of(body), "still on the way")
	await _play_out()
	assert_false(keeper.playing)
	assert_false(body.left_island)
	assert_false(body.led_away)
	assert_true(body.is_visible_in_tree())
	assert_eq(body.collision_layer, solid, "solid again")
	assert_false(body.is_in_group(BoatAfloat.RIDES))


# --- the view ---------------------------------------------------------------------------------------

func test_solo_the_view_holds_its_place_when_the_body_is_set_down_elsewhere() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(3.0))
	var stage: CaptureStage = shell.hud.capture_stage
	var framed: Vector2 = CaptureStage.framed_px(boat) + Vector2(0.0, CaptureStage.FRAME_LIFT_PX)
	# Well inside the picture, so nothing has to go after them.
	body.global_position = framed
	stage.tick(1.0)
	assert_almost_eq(stage.view_px, framed, Vector2(0.51, 0.51), "the boat and its landing")
	assert_almost_eq(body.camera.get_screen_center_position(), framed, Vector2(0.51, 0.51))
	body.global_position += Vector2(28.0, -31.0)
	stage.tick(STEP_S)
	assert_almost_eq(stage.view_px, framed, Vector2(0.51, 0.51))
	assert_almost_eq(body.camera.get_screen_center_position(), framed, Vector2(0.51, 0.51), "not a pixel of it went along")


# --- the soldiers and their boat --------------------------------------------------------------------

func test_solo_the_soldiers_stand_round_the_boat_and_get_in_one_by_one() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(3.0))
	var last: Dictionary[String, Vector2] = {}
	var within: Array[int] = [0]
	var note := func() -> void:
		if boat.squad_state != PatrolRoute.Squad.ASHORE:
			return
		last.clear()
		for soldier: Creature in _soldiers():
			last[soldier.name] = (soldier.get_node(^"SquadLook") as SquadLook).global_position
			if HULL_MIDDLE.has_point(last[soldier.name] - squad.dinghy.global_position):
				within[0] += 1
	assert_true(_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ROWING_OUT, 40.0, note), "they push off")
	assert_eq(last.size(), 3)
	assert_eq(within[0], 0, "and on the way there nobody walks through it")
	var stood: Array[Vector2] = last.values()
	for one: int in stood.size():
		for other: int in one:
			assert_gt(stood[one].distance_to(stood[other]), 10.0, "nobody stands on anybody")
	var bow: bool = squad.dinghy.mirrored
	assert_not_null(squad.dinghy.crew, "the crew takes over at once")
	for figure: Sprite2D in squad.dinghy.crew.figures:
		var near: float = INF
		for place: Vector2 in stood:
			near = minf(near, figure.global_position.distance_to(place))
		assert_lt(near, 12.0, "from where each of them stood")
	var sat: Array[int] = []
	var climbs := func() -> void:
		if squad.dinghy.crew == null or not squad.dinghy.visible:
			return
		assert_eq(squad.dinghy.mirrored, bow, "backed out, its bow where it lay")
		var now: int = 0
		for life: PersonLife in squad.dinghy.crew.lives:
			now += 1 if String(life.animation).begins_with("sit") else 0
		if sat.is_empty() or sat[sat.size() - 1] != now:
			sat.append(now)
	_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.NONE, 20.0, climbs)
	assert_eq(sat, [0, 1, 2, 3] as Array[int], "in one after another")


func test_solo_whoever_gets_the_far_place_goes_round_the_hull_to_it() -> void:
	await _start()
	_land_squad()
	squad.step(0.0)
	var hull: DinghyLook = squad.dinghy
	# Two stand at this end and behind it, so the one who comes last has the place at the other end.
	var far: float = -1.0 if hull.mirrored else 1.0
	var three: Array[Creature] = _soldiers()
	assert_eq(three.size(), 3)
	var last: Creature = three[2]
	for index: int in 3:
		var soldier: Creature = three[index]
		soldier.set_physics_process(false)
		(soldier.get_node(^"SquadLook") as SquadLook).step(STEP_S)
	hull.stands.clear()
	hull.stands[hull_number(three[0])] = 0
	hull.stands[hull_number(three[1])] = 1
	var look := last.get_node(^"SquadLook") as SquadLook
	var keel: Vector2 = hull.global_position
	last.state_id = SearchCapture.State.RETURN
	last.global_position = keel + Vector2(80.0 * far, -30.0)
	look.step(10.0)
	var before: Vector2 = look.global_position
	for i: int in 80:
		last.global_position = last.global_position.move_toward(keel, last.data.speed_tiles_s * TILE * STEP_S)
		look.step(STEP_S)
		assert_false(DinghyLook.BLOCKS.grow(-1.0).has_point(look.global_position - keel), "beside the hull, not in it, at %s" % (look.global_position - keel))
		assert_lt(look.global_position.distance_to(before), 8.0, "at a walk")
		before = look.global_position
	assert_almost_eq(look.global_position.distance_to(hull.place_of(2, true)), 0.0, 1.0, "and there at last")


# The number a soldier of the squad has at its boat.
func hull_number(soldier: Creature) -> int:
	return GuardacostasArt.node_number(String(soldier.name)) % DinghyCrew.SEATS.size()


func test_solo_a_captive_is_led_through_the_water_as_deep_as_the_soldier() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(4.0))
	assert_true(_tick_until(func() -> bool: return body.movement_state == MovementStep.Move.DRAGGED, 5.0), "led")
	# The tide comes in over all the sand.
	var flood := GridTerrain.new()
	flood.default_terrain = DataEnums.Terrain.SHALLOWS
	session.terrain = flood
	body.terrain = flood
	for i: int in 20:
		_tick()
	assert_eq(body.movement_state, MovementStep.Move.DRAGGED, "still led")
	var look := body.get_node(^"Look") as PlayerLook
	assert_true(look.water.passage.wet(), "in the water, not on it")
	assert_almost_eq(look.water.passage.sink_px(), WadeDepth.sink_at(flood, body.global_position, WaterTuning.standard()), 1, "as deep as anybody there, give or take the swell")
	assert_false(look.shadow.visible, "no shadow on it")


func test_solo_soldiers_stand_in_the_water_they_are_in() -> void:
	await _start()
	_land_squad()
	var soldier: Creature = brain.soldiers[0]
	var look := soldier.get_node(^"SquadLook") as SquadLook
	soldier.set_physics_process(false)
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	for x: int in range(3, 12):
		for y: int in 9:
			ground.set_cell(Vector2i(x, y), DataEnums.Terrain.SHALLOWS if x < 8 else DataEnums.Terrain.DEEP)
	session.terrain = ground
	var shadow := look.get_node(^"Shadow") as CanvasItem
	# se-ve-al-preso: clear of the boat he came in first, whichever side of it he got out on.
	soldier.global_position = session.to_global(Vector2(24.0, 72.0))
	for i: int in 40:
		look.step(STEP_S)
	assert_eq(look.position, Vector2.ZERO)
	var waded: bool = false
	for x: int in range(24, 170, 2):
		var at := Vector2(x, 72.0)
		soldier.global_position = session.to_global(at)
		look.step(STEP_S)
		var sink: int = WadeDepth.sink_at(ground, at, WaterTuning.standard())
		if sink == 0:
			assert_true(shadow.visible, "dry, with a shadow, at %d" % x)
			assert_null(look.soldier_sprite.material)
			continue
		waded = true
		assert_false(shadow.visible, "no shadow on water, at %d" % x)
		assert_not_null(look.soldier_sprite.material, "cut where the water stands")
		if sink < WaterPassage.SWIMS_FROM:
			assert_eq(look.life.life.sunk_px, sink, "as deep as a player beside it")
	assert_true(waded)
	assert_true(look.life.life.afloat, "and swims out there")


# --- the swimmer hauled aboard ----------------------------------------------------------------------

func test_solo_a_swimmer_is_lifted_over_the_side_and_sits() -> void:
	await _start()
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	_tick(0.0)
	_tick()
	body.global_position = boat.global_position + Vector2(12.0, 4.0)
	CaptureRules.capture(body, boat, patrol, true)
	assert_true(body.captive_aboard)
	deck.step(STEP_S)
	var rider := BoatRider.of(body)
	assert_not_null(rider, "drawn in the boat from the first moment")
	if rider == null:
		return
	var shown: Array[String] = []
	for i: int in 40:
		body.global_position = boat.global_position
		deck.step(STEP_S)
		var now: String = String(rider.life.animation).get_slice("_", 0)
		if shown.is_empty() or shown[shown.size() - 1] != now:
			shown.append(now)
	assert_false(shown.has("walk"), "nobody walks on the spot: %s" % [shown])
	assert_eq(shown[0], "cheer", "arms up to the rail")
	assert_eq(shown[shown.size() - 1], "sit", "and sat: %s" % [shown])
	assert_eq(rider.over, 1.0)
	var through := deck.hull.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_not_null(through)
	assert_eq(through.points_behind().size(), 0, "over the deck, in no hole")
	CaptureRules.release(body)
	deck.step(STEP_S)
	assert_null(BoatRider.of(body), "let go, they are themselves again")
	assert_true((body.get_node(^"Look") as PlayerLook).visible)


# --- the launch and the open sea --------------------------------------------------------------------

func test_solo_the_launch_sails_in_before_its_lap_and_out_after_it_with_its_light() -> void:
	await _start()
	WeatherManager.sky.start_at(NIGHT_S)
	brain.set_clock(patrol.horizon_warning_s - 4.0)
	_tick(0.0)
	var came: Array[float] = []
	var lap := func() -> bool: return boat.state_name() == &"LAP"
	var before := func() -> void:
		if lap.call():
			return
		assert_false(deck.hull_visible, "the rule has it over the horizon")
		if deck.hull.visible:
			came.append(deck.position.length())
	assert_true(_tick_until(lap, 6.0, before))
	assert_gt(came.size(), 10, "seen on its way in")
	assert_gt(came[0], 60.0, "from far out")
	for i: int in range(1, came.size()):
		assert_lte(came[i], came[i - 1], "nearer all the way")
	assert_lt(deck.position.length(), 4.0, "and there when its lap begins")
	_tick(1.0)
	_tick()
	assert_eq(deck.position, Vector2.ZERO)
	assert_eq(deck.modulate.a, 1.0)
	brain.set_clock(patrol.horizon_warning_s + patrol.route_lap_s - 1.0)
	_tick(0.0)
	_tick(0.0)
	var away := func() -> bool: return boat.state_name() == &"AWAY"
	assert_true(_tick_until(away, 3.0))
	assert_true(deck.hull.visible, "not gone from one frame to the next")
	assert_false(deck.hull_visible, "though the rule has it gone")
	var steps: Dictionary[float, bool] = {}
	for i: int in roundi((PatrolLook.SAIL_S + 0.2) / STEP_S):
		if deck.hull.visible:
			steps[snappedf(deck.modulate.a, 0.01)] = true
		_tick()
	assert_eq(steps.size(), 4, "it fades in four even steps: %s" % [steps.keys()])
	assert_false(deck.hull.visible, "and then it is gone")
	assert_false(deck.light.visible)


func test_solo_whoever_first_sees_the_launch_in_its_lap_sees_it_where_it_is() -> void:
	await _start()
	brain.set_clock(patrol.horizon_warning_s + 30.0)
	_tick(0.0)
	assert_true(deck.hull.visible)
	assert_eq(deck.position, Vector2.ZERO)
	assert_eq(deck.modulate.a, 1.0)


func test_solo_the_dinghy_goes_down_beside_the_launch() -> void:
	await _start()
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	_tick(0.0)
	_tick()
	brain.spot(body, &"sight")
	body.stealth_state = MovementStep.Stealth.SUBMERGED
	assert_true(_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ROWING_IN, 5.0))
	_tick()
	var off: Vector2 = squad.dinghy_px - boat.global_position
	assert_true(absf(off.x) >= SquadLook.BESIDE_END.x - 1.0 or off.y >= SquadLook.BESIDE.y - SquadLook.LOWER_PX - 1.0, "clear of the hull: %s" % off)
	assert_true(GroundLook.is_water(boat, squad.dinghy_px + Vector2(0.0, SquadLook.LOWER_PX)), "over water")
	assert_lt(squad.dinghy.modulate.a, 1.0, "swung out in steps")
	var last: Array[Vector2] = [squad.dinghy_px]
	var went := func() -> void:
		assert_lt(squad.dinghy_px.distance_to(last[0]), 0.7 * TILE, "and rowed from there")
		last[0] = squad.dinghy_px
	assert_true(_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 20.0, went))
	assert_eq(squad.dinghy.global_position, _landing(), "on the landing when the rule has it there")


# --- set down again ---------------------------------------------------------------------------------

func test_solo_set_down_again_on_the_same_island_the_picture_closes_first() -> void:
	await _start()
	var fade: ScreenFade = ScreenFade.over(shell.hud)
	assert_not_null(fade)
	fade.draws = true
	fade.set_process(false)
	_land_squad()
	await _get_caught(_inland(3.0))
	assert_false(fade.is_busy())
	keeper.release_here()
	assert_true(fade.is_busy(), "dark over the change of place")


# --- what two readers found -------------------------------------------------------------------------

# "The arrest is seen to its end": the body stays at the landing in sight, and who speaks in the scene has the window.
func test_solo_nobody_thinks_aloud_over_the_beach_they_were_led_from() -> void:
	await _start()
	var voices: MeterVoices = shell.hud.meter_voices
	voices.tick(voices.tuning.settle_s + 0.1)
	_land_squad()
	await _get_caught(_inland(4.0))
	assert_false(voices.held, "nothing else holds them")
	# The run up the beach has cost them: a step that was still waiting for its turn.
	body.meters.energy = 45.0
	var said: Array[StringName] = []
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	for i: int in 200:
		_tick()
		voices.tick(STEP_S)
		var up := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		if up != null:
			up._process(STEP_S)
			assert_false(up.visible, "no bubble over the empty beach")
			if up.is_queued_for_deletion():
				await wait_process_frames(1)
	assert_true(keeper.playing, "all under the captain's words")
	assert_true(body.is_visible_in_tree(), "with their body in sight")
	assert_eq(said, [] as Array[StringName], "they keep it to themselves")
	# Whatever else would have them say something: it is not hung over a beach they are not at.
	var bubble := session.show_bubble(body, "¡Ay, mi madre!")
	assert_false(bubble.visible)
	bubble._process(STEP_S)
	assert_false(bubble.visible, "nor a frame later")
	await _play_out()
	assert_false(body.led_away)
	bubble = session.show_bubble(body, "¡Ay, mi madre!")
	assert_true(bubble.visible, "in play again, their words are over their head")


# art-pass: no hull opens round whoever is led up to it, and a wall opens again for them as soon as it is over.
func test_solo_hurried_off_beside_the_hull_they_are_seen_behind_houses_again() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(5.0))
	var beside := func() -> bool: return body.is_in_group(BoatAfloat.RIDES) and BoatRider.of(body) == null
	assert_true(_tick_until(beside, 30.0), "on the rope, at the hull's side")
	# As a press or the end of a line's time does it, in a tick of the rules: the boat is gone before it is drawn again.
	await get_tree().physics_frame
	for i: int in 40:
		if keeper.playing:
			keeper.skip()
	assert_false(keeper.playing)
	await wait_process_frames(3)
	assert_false(is_instance_valid(boat), "the launch is gone with its island")
	assert_false(body.is_in_group(BoatAfloat.RIDES), "and they are nobody's rider")


# "The launch comes from the open sea": called by a raft it saw leave, it is at its place by its rule from one instant to
# the next, and is seen to come all the same, with its dinghy at its side. Frames of any length.
func test_solo_the_launch_that_saw_a_raft_sails_in_with_its_dinghy_beside_it() -> void:
	await _start()
	for step_s: float in [STEP_S, 0.2]:
		brain.to_port()
		brain.enter(PatrolRoute.State.AWAY)
		boat.dinghy_stolen = false
		brain.set_clock(patrol.horizon_warning_s + patrol.route_lap_s + 5.0)
		body.stealth_state = MovementStep.Stealth.VISIBLE
		for i: int in 60:
			_tick(0.05)
		assert_eq(boat.state_name(), &"AWAY")
		assert_false(deck.hull.visible, "nothing on the water")
		brain.launch_seen(body)
		body.stealth_state = MovementStep.Stealth.SUBMERGED
		assert_eq(boat.state_name(), &"DOCKED", "the rule has it there at once")
		assert_eq(boat.squad_state, PatrolRoute.Squad.ROWING_IN)
		_tick(step_s)
		assert_lt(deck.modulate.a, 0.5, "drawn, it is only just coming up")
		assert_gt(deck.position.length(), 60.0, "far out")
		var came: float = deck.position.length()
		var apart: Vector2 = squad.dinghy.global_position - deck.global_position
		for i: int in ceili(PatrolLook.SAIL_S / step_s):
			assert_true(squad.dinghy.visible and squad.dinghy.modulate.a <= deck.modulate.a, "no dinghy comes before its launch")
			assert_lte(deck.position.length(), came, "nearer all the way")
			came = deck.position.length()
			var rowed: float = patrol.landing_speed_tiles_s * TILE * step_s * i
			assert_lt((squad.dinghy.global_position - deck.global_position).distance_to(apart), rowed + TILE, "beside it but for what it has rowed")
			_tick(step_s)
		assert_eq(deck.position, Vector2.ZERO, "there")
		assert_eq(deck.modulate.a, 1.0)
		for i: int in 400:
			if boat.squad_state == PatrolRoute.Squad.ASHORE:
				break
			_tick(step_s)
		assert_eq(squad.dinghy.global_position, _landing(), "and ashore when the rule has it there")


# "Capture staging": the view frames the boat that made the capture.
func test_solo_with_two_launches_the_view_is_on_the_one_that_took_them() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(4.0))
	var stage: CaptureStage = shell.hud.capture_stage
	var other := Creature.make(boat.data)
	other.name = "Creature92"
	session.entities.add_child(other)
	other.set_physics_process(false)
	other.position = body.global_position + Vector2(60.0, 0.0)
	other.state_id = PatrolRoute.State.LAP
	assert_lt(other.position.distance_to(body.global_position), boat.position.distance_to(body.global_position), "nearer than theirs")
	stage._on_started()
	var each := func() -> void:
		other.position += Vector2(2.0, 0.0)
		assert_same(stage._boat, boat)
	assert_true(_tick_until(func() -> bool: return BoatRider.of(body) != null and BoatRider.of(body).get_parent() is PatrolLook, 40.0, each), "to the launch's deck")
	# Aboard, its squad in: still theirs, whoever sails past them.
	other.position = boat.position + Vector2(8.0, 0.0)
	stage._on_started()
	_tick()
	assert_same(stage._boat, boat)
