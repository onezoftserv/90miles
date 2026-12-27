extends GutTest
## el-dedo-apunta (phone-play "The thumb looks for the spot"): whoever helps a friend from where they are looks at
## any spot by them with the stick on the glass, near or far, as a real stick does; on their own feet, or as a
## crab, the same stick walks. What the host does with the ask is in test_anima.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const LAND: Rect2i = Rect2i(0, 0, 60, 60)
const PHONES: Array[Vector2] = [Vector2(2400.0, 1080.0), Vector2(1920.0, 1080.0)]
## How much of the reach the thumb gets to (el-amigo-camina).
const PART: float = 0.8375
const WAYS: Array[Vector2] = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN, Vector2(0.6, -0.8)]

var session: CoopSession
var hud: RunHud
var shell: GameShell
var controls: TouchControls


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	TouchNames.on = true


func after_each() -> void:
	if is_instance_valid(controls):
		controls.let_all_go()
		_heard()
		# The next script's sounds are written in their own corner again.
		controls.place_written(false)
		controls.shell = null
	TouchNames.on = false
	if is_instance_valid(shell):
		shell.free()
	WeatherManager.stop()
	NetManager.leave()


func _run_with(others: Array[int], screen: Vector2) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var ground := GridTerrain.new()
	ground.fill_rect(LAND, DataEnums.Terrain.BEACH)
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.terrain = ground
		body.position = Vector2(400.0, 400.0)
	Cangrejos.of(session).set_physics_process(false)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, others.is_empty())
	hud.set_process(false)
	hud.device = InputLabels.Device.GAMEPAD
	# Only what the glass asks a shell for: a run, and its HUD.
	shell = GameShell.new()
	shell.flow = GameShell.Flow.RUN
	shell.hud = hud
	controls = TouchControls.new()
	add_child_autofree(controls)
	controls.set_process(false)
	controls.lay_out(PhoneFit.new(screen))
	controls.shell = shell


func _dies() -> void:
	session.body(HOST).meters._die(DeathCause.OTHER)
	hud.spectate.update()
	controls.set_mode(TouchControls.Mode.PLAY)


func _heard() -> void:
	Input.flush_buffered_events()


func _keys() -> AnimaControl:
	return hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl


# How far from the friend, in tiles, a thumb `far` out from the stick's middle looks.
func _looks(way: Vector2, far: float) -> float:
	controls.drag(0, controls._stick_at + way * far)
	_heard()
	return _keys()._wanted().distance_to(session.body(TITA).global_position) / Anima.TILE_PX


func test_the_thumb_looks_near_and_far() -> void:
	for screen: Vector2 in PHONES:
		_run_with([TITA], screen)
		_dies()
		assert_true(_keys().active())
		var reach: float = AnimaTuning.standard().reach_tiles
		for way: Vector2 in WAYS:
			controls.press(0, controls.stick_rest())
			assert_eq(_looks(way, 0.0), 0.0, "at rest it is on the friend")
			var end: float = controls.reach_of(way, TouchControls.AIM_AT)
			var last: float = 0.0
			for part: float in [0.25, 0.5, 0.75, 1.0]:
				var now: float = _looks(way, lerpf(TouchControls.STICK_DEAD, end, part))
				assert_almost_eq(now, reach * PART * part, 0.02, "%d%% of the way %s on %s" % [part * 100.0, way, screen])
				assert_gt(now, last)
				last = now
			assert_almost_eq(_looks(way, end + 40.0), last, 0.02, "farther out is no farther")
			assert_almost_eq((_keys()._wanted() - session.body(TITA).global_position).normalized().angle_to(way), 0.0, 0.01)
			assert_false(controls._running, "nobody runs")
			controls.release(0)


# desde-la-otra-orilla: whoever landed first and waits alive has the same three.
func test_alive_on_the_next_shore_the_thumb_looks_the_same() -> void:
	_run_with([TITA], PHONES[1])
	session.body(HOST).left_island = true
	hud.spectate.update()
	controls.set_mode(TouchControls.Mode.PLAY)
	assert_true(_keys().from_afar())
	controls.press(0, controls.stick_rest())
	var end: float = controls.reach_of(Vector2.RIGHT, TouchControls.AIM_AT)
	assert_almost_eq(_looks(Vector2.RIGHT, lerpf(TouchControls.STICK_DEAD, end, 0.5)), AnimaTuning.standard().reach_tiles * PART * 0.5, 0.02)


# The host refuses whatever is past nine tiles from the friend: the end of the thumb's way must not be.
func test_the_farthest_spot_is_one_the_host_takes() -> void:
	_run_with([TITA], PHONES[0])
	_dies()
	controls.press(0, controls.stick_rest())
	var now_s: float = 100.0
	for turn: int in 16:
		var way: Vector2 = Vector2.UP.rotated(TAU * float(turn) / 16.0)
		_looks(way, controls.reach_of(way, TouchControls.AIM_AT))
		var at: Vector2 = _keys().spot(_keys()._wanted())
		now_s += 60.0
		assert_false(Anima.new().answer(session, HOST, Anima.Act.POINT, at, now_s).is_empty(), "%s" % way)


# el-amigo-camina: on a guest's phone the friend is drawn where they were, and walks on while the ask travels.
func test_and_takes_with_the_friend_walking_away() -> void:
	_run_with([TITA], PHONES[1])
	_dies()
	controls.press(0, controls.stick_rest())
	var friend: PlayerBody = session.body(TITA)
	var seen_at: Vector2 = friend.position
	# There and back, what a guest draws late, and a picture of thirty a second at each end.
	var late_s: float = 0.2 + HostClock.DELAY_MIN_S + 2.0 / 30.0
	var now_s: float = 100.0
	for turn: int in 16:
		var way: Vector2 = Vector2.UP.rotated(TAU * float(turn) / 16.0)
		friend.position = seen_at
		_looks(way, controls.reach_of(way, TouchControls.AIM_AT))
		var at: Vector2 = _keys().spot(_keys()._wanted())
		friend.position = seen_at - way * MovementModel.WALK_SPEED * late_s * Anima.TILE_PX
		now_s += 60.0
		assert_false(Anima.new().answer(session, HOST, Anima.Act.POINT, at, now_s).is_empty(), "%s" % way)


func test_a_nut_between_the_friend_and_the_end_is_pushed() -> void:
	_run_with([TITA], PHONES[1])
	_dies()
	var nut: WorldItem = session.spawn_pickup(&"coco", 1, session.body(TITA).position + Vector2(64.0, 0.0))
	assert_not_null(nut)
	controls.press(0, controls.stick_rest())
	var part: float = 4.0 / (AnimaTuning.standard().reach_tiles * PART)
	_looks(Vector2.RIGHT, lerpf(TouchControls.STICK_DEAD, controls.reach_of(Vector2.RIGHT, TouchControls.AIM_AT), part))
	var done: Dictionary = Anima.new().answer(session, HOST, Anima.Act.NUDGE, _keys().spot(_keys()._wanted()), 100.0)
	assert_false(done.is_empty(), "four tiles off, it is found")


func test_a_crab_walks_with_it() -> void:
	_run_with([TITA], PHONES[0])
	_dies()
	var crabs := Cangrejos.of(session)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.COME, TITA))
	crabs.step(0.2)
	controls.press(0, controls.stick_rest())
	controls.drag(0, controls._stick_at + Vector2(20.0, 0.0))
	assert_lt(controls._sent.x, 0.9, "until it is a crab, it looks")
	_keys()._step_crab(0.1, true)
	controls.set_mode(TouchControls.Mode.PLAY)
	assert_eq(controls._sent, Vector2.RIGHT, "and then it walks, with the thumb where it was")


func test_solo_a_short_push_walks_as_ever() -> void:
	_run_with([], PHONES[0])
	hud.spectate.update()
	controls.set_mode(TouchControls.Mode.PLAY)
	controls.press(0, controls.stick_rest())
	controls.drag(0, controls._stick_at + Vector2(12.0, 0.0))
	assert_eq(controls._sent, Vector2.RIGHT)
	assert_false(controls._running)
	controls.drag(0, controls._stick_at + Vector2(TouchControls.RUN_AT + 1.0, 0.0))
	assert_true(controls._running)
