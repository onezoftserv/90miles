extends GutTest
## sin-apretar: "Un toque en vez de mantener la tecla" and "Agacharse y correr con un toque", with exactly
## 1 player, offline: one press works the raft's site, holds a paddle and gets loose of a grip; the next
## press, walking off or the end of the work lets go; a tap still does only what a tap did. The body and
## the prompt are stepped by hand from real key events.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COMFORT: PackedScene = preload("res://scenes/shell/comfort_screen.tscn")
const WHEEL: PackedScene = preload("res://scenes/ui/quick_chat_wheel.tscn")
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_sin_apretar_settings.cfg")
var session: CoopSession
var hud: RunHud
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	PlayerInput.one_press = true
	PlayerInput.toggles_pace = true


func after_each() -> void:
	for keycode: Key in [KEY_E, KEY_SHIFT, KEY_CTRL, KEY_D, KEY_F, KEY_G, KEY_V, KEY_Q]:
		_key(keycode, false)
	PlayerInput.one_press = false
	PlayerInput.toggles_pace = false
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _frame(times: int = 1) -> void:
	for _i: int in times:
		body.intent = body.player_input.build_intent()
		body.advance(STEP_S)
		body.crafter.advance(STEP_S)
		hud.prompt.tick(STEP_S)


func _tap(keycode: Key) -> void:
	_key(keycode, true)
	_frame()
	_key(keycode, false)
	_frame()


func _ground(terrain: DataEnums.Terrain) -> GridTerrain:
	var grid := GridTerrain.new()
	grid.default_terrain = terrain
	grid.current = Vector2.ZERO
	return grid


# The raft's site beside the player, with everything its stages take in the player's hands.
func _raft_site() -> BuildSite:
	var site := SITE_SCENE.instantiate() as BuildSite
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	site.position = body.position + Vector2(0.0, 8.0)
	session.add_child(site)
	var units: Dictionary[StringName, int] = {}
	units.assign(site.recipe.inputs)
	site.put_in(units)
	_frame()
	assert_same(hud.prompt.target.get_parent(), site, "the site is the candidate")
	return site


func test_a_latch_holds_what_one_press_began() -> void:
	var latch := PressLatch.new()
	assert_true(latch.update(true, false), "down is down")
	assert_true(latch.update(false, true), "up, and it goes on")
	assert_true(latch.holds())
	assert_false(latch.update(true, true), "the next press lets go")
	assert_false(latch.update(true, true), "and does nothing while it lasts")
	assert_false(latch.update(false, true))
	assert_true(latch.update(true, true), "a press of its own again")
	assert_false(latch.update(false, false), "nothing to go on with")
	latch.update(true, true)
	latch.let_go()
	assert_true(latch.update(true, true), "still down")
	assert_false(latch.update(false, true), "let go: it holds nothing")
	latch.update(true, true)
	assert_false(latch.follow(false), "with the option off the button is what it is")
	assert_false(latch.holds())


func test_one_press_works_the_raft_until_the_next() -> void:
	var site := _raft_site()
	_tap(KEY_E)
	_frame(20)
	var worked: float = site.progress()
	assert_gt(worked, 0.0, "the work goes on with the key up")
	assert_true(body.intent.interact_held)
	assert_eq(hud.prompt.lines()[0], "[E] Soltar", "the prompt says what the key does now")
	_tap(KEY_E)
	assert_false(body.intent.interact_held, "the next press lets go")
	worked = site.progress()
	_frame(10)
	assert_eq(site.progress(), worked, "and starts nothing")
	_tap(KEY_E)
	_frame(10)
	assert_gt(site.progress(), worked, "a third press goes back to work")


func test_walking_off_ends_the_work() -> void:
	var site := _raft_site()
	_tap(KEY_E)
	_frame(10)
	_key(KEY_D, true)
	_frame(2)
	_key(KEY_D, false)
	var worked: float = site.progress()
	_frame(10)
	assert_eq(site.progress(), worked)
	assert_false(body.intent.interact_held)


func test_with_the_option_off_letting_go_stops() -> void:
	PlayerInput.one_press = false
	var site := _raft_site()
	_tap(KEY_E)
	var worked: float = site.progress()
	_frame(10)
	assert_eq(site.progress(), worked)
	_key(KEY_E, true)
	_frame(10)
	assert_gt(site.progress(), worked)
	assert_ne(hud.prompt.lines()[0], "[E] Soltar")


func test_a_timed_hold_fills_by_itself_and_ends() -> void:
	var uses: Array[int] = [0]
	var thing := Interactable.new()
	thing.hold_time_s = 1.0
	thing.position = body.position + Vector2(0.0, 8.0)
	session.add_child(thing)
	thing.interacted.connect(func(_by: Node) -> void: uses[0] += 1)
	_frame()
	_tap(KEY_E)
	_frame(5)
	assert_eq(uses[0], 0)
	_frame(10)
	assert_eq(uses[0], 1, "one press, one use")
	assert_false(body.intent.interact_held, "and the key is free again")
	thing.hold_time_s = 0.0
	_tap(KEY_E)
	_tap(KEY_E)
	assert_eq(uses[0], 3, "quick presses on something instant all count")


func test_one_press_gets_loose_of_a_grip() -> void:
	body.gripped = true
	_tap(KEY_E)
	var presses: int = 0
	var was: bool = body.intent.interact_held
	for _tick: int in 60:
		await get_tree().physics_frame
		_frame()
		presses += int(body.intent.interact_held and not was)
		was = body.intent.interact_held
	assert_between(presses, 3, 5)
	assert_eq(hud.prompt.lines()[0], "[E] Zafarte: un toque")
	body.gripped = false
	_frame()
	assert_false(body.intent.interact_held, "loose, the press is over and picks nothing up")


func test_crouch_and_run_turn_on_and_off() -> void:
	_tap(KEY_CTRL)
	assert_true(body.intent.crouch)
	_frame(20)
	assert_eq(body.movement_state, MovementStep.Move.CROUCH)
	_tap(KEY_CTRL)
	assert_false(body.intent.crouch)
	_key(KEY_D, true)
	_tap(KEY_SHIFT)
	_frame(5)
	assert_eq(body.movement_state, MovementStep.Move.RUN)
	_key(KEY_D, false)
	_frame(2)
	_key(KEY_D, true)
	_frame(2)
	assert_eq(body.movement_state, MovementStep.Move.RUN, "changing direction is no stop")
	_key(KEY_D, false)
	_frame(ceili(PlayerInput.RUN_REST_S * Engine.physics_ticks_per_second) + 1)
	_key(KEY_D, true)
	_frame()
	assert_eq(body.movement_state, MovementStep.Move.WALK, "a stop ends the run")


func test_a_dive_takes_a_press_of_its_own() -> void:
	body.terrain = _ground(DataEnums.Terrain.DEEP)
	_frame()
	assert_eq(body.movement_state, MovementStep.Move.SWIM)
	_tap(KEY_CTRL)
	_frame(10)
	assert_eq(body.movement_state, MovementStep.Move.DIVE, "one press dives")
	_frame(60)
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "out of air")
	assert_false(body.intent.crouch)
	_tap(KEY_CTRL)
	assert_eq(body.movement_state, MovementStep.Move.DIVE, "and one press dives again")
	_tap(KEY_CTRL)
	body.terrain = _ground(DataEnums.Terrain.BEACH)
	_frame()
	_tap(KEY_CTRL)
	assert_true(body.intent.crouch)
	body.terrain = _ground(DataEnums.Terrain.DEEP)
	_frame()
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "walking into the sea low is no dive")


func test_one_press_paddles_until_the_next() -> void:
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0)
	var paddle: RescuePoint = null
	for point: RescuePoint in crossing._paddles:
		if point.side == CrossingSteer.EAST:
			paddle = point
	body.global_position = paddle.global_position
	_frame()
	assert_same(hud.prompt.target, paddle)
	_key(KEY_E, true)
	_at_sea(crossing, 1)
	_key(KEY_E, false)
	_at_sea(crossing, 20)
	var paddled: float = crossing.steer.position
	assert_gt(paddled, 1.0, "the paddling goes on with the key up")
	_key(KEY_E, true)
	_at_sea(crossing, 1)
	_key(KEY_E, false)
	_at_sea(crossing, 5)
	assert_lt(crossing.steer.position, paddled, "let go, the current takes it back")


func _at_sea(crossing: Crossing, times: int) -> void:
	for _i: int in times:
		_frame()
		crossing.advance(STEP_S)


func test_one_press_uses_the_item_and_a_second_stops() -> void:
	watch_signals(hud.strip)
	body.meters.thirst = 50.0
	body.inventory.add(&"knife", 1)
	body.inventory.add(&"coco", 2)
	hud.strip.select(1)
	_strip_tap(KEY_F)
	_strip(5)
	assert_gt(hud.strip.slot_view(1).ring, 0.0)
	_strip_tap(KEY_F)
	_strip(30)
	assert_signal_emit_count(hud.strip, "use_sent", 0, "the second press stops it")
	_strip_tap(KEY_F)
	_strip(30)
	assert_signal_emit_count(hud.strip, "use_sent", 1, "one press, one use")
	_strip_tap(KEY_V)
	_strip(5)
	assert_true(hud.strip.card.visible, "the card stays to be read")
	_strip_tap(KEY_V)
	assert_false(hud.strip.card.visible)


func _strip(times: int) -> void:
	for _i: int in times:
		hud.strip._process(STEP_S)


func _strip_tap(keycode: Key) -> void:
	_key(keycode, true)
	_strip(1)
	_key(keycode, false)
	_strip(1)


func test_with_a_teammate_one_press_hands_the_item_over() -> void:
	var mate := CoopSession.PLAYER_SCENE.instantiate() as PlayerBody
	mate.name = "2"
	session.players.add_child(mate)
	mate.player_input.enabled = false
	session._bodies[2] = mate
	mate.global_position = body.global_position + Vector2(8.0, 0.0)
	body.inventory.add(&"coco", 1)
	hud.strip.select(0)
	assert_same(hud.strip.give_receiver(), mate)
	_strip_tap(KEY_G)
	_strip(6)
	assert_eq(mate.inventory.count_id(&"coco"), 1)
	assert_eq(body.inventory.count_id(&"coco"), 0)


func test_the_quick_chat_wheel_opens_with_one_press_and_picks_with_the_next() -> void:
	var wheel := WHEEL.instantiate() as QuickChatWheel
	wheel.phrases = QuickChatPhrases.from_catalog(ContentCatalog.new())
	add_child_autofree(wheel)
	watch_signals(wheel)
	_key(KEY_Q, true)
	wheel._process(STEP_S)
	_key(KEY_Q, false)
	wheel._process(QuickChatWheel.PRESS_AGAIN_S)
	assert_true(wheel.visible, "open with the key up")
	wheel.aim(Vector2.RIGHT)
	_key(KEY_Q, true)
	wheel._process(STEP_S)
	assert_false(wheel.visible)
	assert_signal_emit_count(wheel, "phrase_picked", 1)


func test_the_window_keeps_both() -> void:
	var screen := COMFORT.instantiate() as ComfortScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	assert_false(screen.press_box.button_pressed or screen.pace_box.button_pressed, "off on a fresh install")
	screen.press_box.button_pressed = true
	screen.pace_box.button_pressed = true
	var kept := GameSettings.load_from(settings_path)
	assert_true(kept.one_press and kept.toggles_pace)
	var config := ConfigFile.new()
	config.set_value("play", "one_press", "si")
	config.set_value("play", "toggles_pace", 1)
	config.save(settings_path)
	var broken := GameSettings.load_from(settings_path)
	assert_false(broken.one_press or broken.toggles_pace)
