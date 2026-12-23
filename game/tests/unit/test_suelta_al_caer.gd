extends GutTest
## suelta-al-caer, with exactly 1 player, offline, unless a test names a teammate: whoever goes down lets
## go of what their press held; and with "Un toque en vez de mantener la tecla" the press that meant to let
## go, coming just after the work ended by itself, starts nothing else.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const LINE: StringName = &"fishing_line"
const STEP_S: float = 0.1
const LATE_TICKS: int = 5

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


func after_each() -> void:
	_key(false)
	PlayerInput.one_press = false
	NetManager.leave()


func _key(pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_E
	event.keycode = KEY_E
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


# One step of the crossing, the body and the prompt, `times` over, at `delta` seconds each.
func _step(crossing: Crossing, times: int, delta: float = STEP_S) -> void:
	for _i: int in times:
		body.intent = body.player_input.build_intent()
		crossing.advance(delta)
		body.advance(delta)
		hud.prompt.tick(delta)


func _tap(crossing: Crossing) -> void:
	_key(true)
	_step(crossing, 1, 0.01)
	_key(false)
	_step(crossing, 1, 0.01)


func _raft_at_sea() -> Crossing:
	var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 120.0)
	body.inventory.add(LINE, 1)
	crossing.troll.bites = []
	# jalen-parejo: the ropes pulled, so nothing but the line and the paddles asks for the button.
	crossing.ropes.pulled = PackedFloat32Array([1.0, 1.0, 1.0, 1.0])
	return crossing


# At the stern with the line out and a fish on, reeling by one press.
func _reeling() -> Crossing:
	var crossing := _raft_at_sea()
	body.global_position = crossing.troll.point.global_position
	crossing.troll.cast(crossing)
	crossing.troll.bites = [crossing.elapsed_s + 0.05]
	_step(crossing, 2)
	assert_eq(crossing.troll.state, CrossingTroll.State.BITE)
	_tap(crossing)
	assert_eq(crossing.troll.reeler, 1, "one press reels")
	assert_true(body.player_input.keeps_press())
	return crossing


func test_a_press_too_late_to_ease_the_line_starts_nothing() -> void:
	var crossing := _reeling()
	crossing.troll.progress = 0.999
	_step(crossing, 2)
	assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.LANDED)
	assert_false(body.player_input.keeps_press(), "landed, the press is over")
	assert_true(hud.prompt.target is RescuePoint, "and the paddle is what the button would do now")
	_step(crossing, LATE_TICKS, 0.01)
	_tap(crossing)
	assert_false(body.intent.interact_held, "the press meant for the line is swallowed")
	assert_true(crossing.steer.paddlers.is_empty())
	_step(crossing, PlayerInput.END_REST_TICKS, 0.01)
	_tap(crossing)
	assert_true(body.player_input.keeps_press(), "a moment later a press is a press")
	assert_true(crossing.steer.paddlers.has(1))


func test_a_parted_line_ends_the_press() -> void:
	var crossing := _reeling()
	crossing.troll._end(crossing, CrossingTroll.Outcome.SNAPPED, CrossingTroll.State.IN)
	_step(crossing, 8)
	assert_true(crossing.troll.point.usable_by(body), "the line can be cast again")
	assert_false(body.player_input.keeps_press(), "but this press reels nothing")
	assert_eq(crossing.troll.state, CrossingTroll.State.IN)


func test_one_press_still_casts() -> void:
	var crossing := _raft_at_sea()
	body.global_position = crossing.troll.point.global_position
	_step(crossing, 1)
	_tap(crossing)
	_step(crossing, ceili(crossing.troll.tuning.cast_hold_s / STEP_S) + 1)
	assert_eq(crossing.troll.state, CrossingTroll.State.OUT)
	_step(crossing, 1)
	assert_false(body.player_input.keeps_press())


func test_a_latch_rests_only_when_told_to() -> void:
	var latch := PressLatch.new()
	latch.rest(3)
	assert_false(latch.update(true, true), "a press in the rest does nothing")
	assert_false(latch.update(true, true), "nor while it lasts")
	assert_false(latch.update(false, true))
	assert_true(latch.update(true, true), "the rest is over")
	latch.rest(3)
	assert_true(latch.follow(true), "with the option off a press is always a press")


func test_going_down_drops_the_press() -> void:
	var crossing := _reeling()
	body.set_downed(true)
	assert_eq(crossing.troll._hand, 0, "nobody has the line")
	assert_null(body.interaction_hold.target)


func test_a_teammate_dragged_by_whoever_goes_down_is_free_for_the_next() -> void:
	var mates: Array[PlayerBody] = []
	for i: int in 3:
		var mate := PLAYER_SCENE.instantiate() as PlayerBody
		mate.position = Vector2(4000.0 + 8.0 * i, 0.0)
		add_child_autofree(mate)
		mates.append(mate)
	var down: PlayerBody = mates[1]
	down.set_downed(true)
	mates[0].intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	mates[0].advance(STEP_S)
	assert_same(down.drag_handle.dragger, mates[0])
	# A dropped peer's body steps no more, so nothing but going down can take the press off.
	mates[0].set_downed(true)
	assert_null(down.drag_handle.dragger, "let go at once")
	mates[2].intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	mates[2].advance(STEP_S)
	assert_true(is_instance_valid(mates[2].interaction_hold.target))
