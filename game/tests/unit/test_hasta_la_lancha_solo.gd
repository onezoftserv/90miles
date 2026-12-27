extends GutTest
## hasta-la-lancha with exactly 1 player, offline, through the game shell on the real sandbar (no hosting, no port, no
## second peer), stepped by hand. Alone, whoever is caught is the whole party, so the captain speaks at once and all of
## it is seen in his scene:
## - art-pass "One rope, to the soldier who leads": whoever of the squad comes past on the way back, and with frames of
##   any length, the rope goes to the one who has the lone player, and to nobody else.
## - "Nobody sits in a guard's boat in the colours of a blow": bitten just before the launch hauls them out, they are seen
##   on its deck.
## - guardacostas-stealth "The launch waits for the scene": with them on its deck it lies still, and it is the one in the
##   picture.
## - "Capture staging": whoever is told only later that they are the captive sees no jump of the view.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
const STEP_S: float = 0.05
const LONG_S: float = 0.2
## A picture that goes farther than this in one step of STEP_S has jumped.
const VIEW_STEP_PX: float = 40.0

var settings_path: String = UserTmp.path("test_hasta_la_lancha_solo_settings.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var look: PlayerLook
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
	HurtCues.reduce_flashes = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The solo run on the sandbar, its one boat and its player moved by the test alone; the captain's words wait for it.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	look = body.get_node(^"Look") as PlayerLook
	keeper = CaptureScene.of(session)
	keeper.set_physics_process(false)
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
	for soldier: Creature in _soldiers():
		soldier.set_physics_process(false)
		soldier.advance(delta)
	body.advance(delta)
	deck.step(delta)
	squad.step(delta)
	for soldier: Creature in _soldiers():
		_look_of(soldier).set_process(false)
		_look_of(soldier).step(delta)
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


func _look_of(soldier: Creature) -> SquadLook:
	return soldier.get_node(^"SquadLook") as SquadLook


# Steps until `done`, for `most_s` seconds at most; whether it came. `each` is called after every step.
func _tick_until(done: Callable, most_s: float, each: Callable = Callable(), step_s: float = STEP_S) -> bool:
	for i: int in ceili(most_s / step_s):
		if done.call():
			return true
		_tick(step_s)
		if each.is_valid():
			each.call()
	return done.call()


# The boat on its lap, off the beach, and its squad ashore for somebody it saw on land.
func _land_squad() -> void:
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	_tick(0.0)
	brain.spot(body, &"sight")
	body.stealth_state = MovementStep.Stealth.SUBMERGED
	_tick_until(func() -> bool: return boat.squad_state == PatrolRoute.Squad.ASHORE, 20.0)
	assert_eq(boat.squad_state, PatrolRoute.Squad.ASHORE)
	body.stealth_state = MovementStep.Stealth.VISIBLE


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


# --- one rope ----------------------------------------------------------------------------------------

func test_solo_the_rope_goes_to_the_one_who_has_them_whoever_comes_past() -> void:
	await _start()
	for step_s: float in [STEP_S, LONG_S] as Array[float]:
		_land_squad()
		var leads: Creature = await _get_caught(_inland(7.0))
		var past: Creature = _soldiers()[1]
		var nearer: Array[int] = [0]
		var walked: Array[int] = [0]
		var each := func() -> void:
			if not _soldiers().has(leads) or BoatRider.of(body) != null:
				return
			walked[0] += 1
			if past.position.distance_to(body.position) < leads.position.distance_to(body.position):
				nearer[0] += 1
			for soldier: Creature in _soldiers():
				var roped: bool = _look_of(soldier).rope_to != Vector2.INF
				assert_eq(roped, soldier == leads, "%s, step %d" % ["whoever leads them has the rope" if soldier == leads else "nobody else has one", walked[0]])
			if walked[0] < 5:
				_come_past(past, step_s)
		# He had come running too: for a few steps he is at their side, then goes on, faster than anybody can be dragged.
		_come_past(past, step_s)
		assert_true(_tick_until(func() -> bool: return BoatRider.of(body) != null, 40.0, each, step_s), "into the dinghy")
		assert_gt(nearer[0], 0, "for a while the other one was the nearer")
		assert_gt(walked[0], 3)
		# The next one from the start: set down again, and the boat on its way.
		CaptureRules.release(body)
		keeper.playing = false
		body.left_island = false
		body.led_away = false
		brain.to_port()
		brain.enter(PatrolRoute.State.AWAY)
		_tick(1.0)
		_tick()


# `soldier` where the step he takes next, towards the boat, brings him to the player's side.
func _come_past(soldier: Creature, step_s: float) -> void:
	soldier.position = body.position + (body.position - _landing()).normalized() * soldier.data.speed_tiles_s * TILE * step_s * 0.5


# --- in the boat --------------------------------------------------------------------------------------

func test_solo_bitten_just_before_the_haul_they_are_seen_on_the_deck() -> void:
	await _start()
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	_tick(0.0)
	_tick()
	body.global_position = boat.global_position + Vector2(12.0, 4.0)
	_tick()
	# Each time so long after the bite: white, hidden and shown again; the last time it is a red that stays.
	for at_s: float in [0.0, 0.225, 0.325, 0.3] as Array[float]:
		HurtCues.reduce_flashes = at_s == 0.3
		body.meters.health -= 10.0
		look.step(0.0)
		assert_true(look.hurt_blink().active(), "the bite shows on them")
		look.step(at_s)
		look.step(0.0)
		var own := look.sprite.material as ShaderMaterial
		var marked: bool = own.get_shader_parameter(&"hurt_white") or own.get_shader_parameter(&"hurt_hidden") or (own.get_shader_parameter(&"hurt_tint") as Color).a > 0.0
		assert_true(marked, "in the middle of the blink, %s s after it" % at_s)
		CaptureRules.capture(body, boat, patrol, true)
		deck.step(STEP_S)
		var rider := BoatRider.of(body)
		assert_not_null(rider, "in the boat")
		if rider == null:
			return
		var seen := rider.material as ShaderMaterial
		assert_false(seen.get_shader_parameter(&"hurt_white"), "not a white shape")
		assert_false(seen.get_shader_parameter(&"hurt_hidden"), "nor nobody at all")
		assert_eq((seen.get_shader_parameter(&"hurt_tint") as Color).a, 0.0, "nor red for the whole way")
		CaptureRules.release(body)
		deck.step(STEP_S)
		assert_null(BoatRider.of(body))
		look.step(1.0)
		look.step(0.0)
		assert_false(look.hurt_blink().active())


func test_solo_the_launch_lies_still_with_them_to_the_captains_last_word() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(3.0))
	var rowed := func() -> bool: return boat.squad_state == PatrolRoute.Squad.NONE
	assert_true(_tick_until(rowed, 40.0, Callable(), LONG_S), "rowed out")
	assert_eq(boat.state_name(), &"LAP", "back on its lap by its rule")
	assert_false(boat.view().runs(boat), "whose clock nobody runs while he speaks")
	var at: Vector2 = boat.position
	var beam: float = boat.beam
	for i: int in 200:
		_tick(LONG_S)
	assert_eq(boat.position, at, "it lies where it was")
	assert_eq(boat.beam, beam)
	var rider := BoatRider.of(body)
	assert_true(rider != null and rider.get_parent() == deck and rider.is_visible_in_tree(), "with them on its deck")
	assert_same(CaptureStage.nearest_boat(session, body), boat, "in the picture")


# --- the view -----------------------------------------------------------------------------------------

# A guest hears that the captain speaks before it hears that it is their captive: offline as everywhere the view goes over
# to holding them from where it is.
func test_solo_told_late_that_they_are_the_captive_the_view_does_not_jump() -> void:
	await _start()
	_land_squad()
	await _get_caught(_inland(3.0))
	var stage: CaptureStage = shell.hud.capture_stage
	# Far from the boat, where the view cannot hold both.
	body.global_position = _landing() + (_landing() - boat.position).normalized() * 18.0 * TILE
	body.captive = false
	stage._on_started()
	stage.tick(1.0)
	var framed: Vector2 = CaptureStage.framed_px(boat) + Vector2(0.0, CaptureStage.FRAME_LIFT_PX)
	assert_almost_eq(stage.view_px, framed, Vector2(0.51, 0.51), "nobody's captive: the boat and its landing")
	body.captive = true
	var last: Vector2 = stage.view_px
	for i: int in 40:
		stage.tick(STEP_S)
		assert_lt(stage.view_px.distance_to(last), VIEW_STEP_PX, "and then to them, step by step")
		last = stage.view_px
	assert_gt(last.distance_to(framed), 60.0, "it holds them now")
	var own: Vector2 = body.global_position + DragLook.off_of(body)
	assert_lte(absf(last.x - own.x), CaptureStage.KEEP_SIDE_PX + 1.0)
