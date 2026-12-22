extends GutTest
## la-gente-se-mueve (art-pass "Body gestures", "The oar is seen") for a host and a client: a teammate's work
## moves their arms on the other's screen from the row the host already sends, over ENet on localhost
## (NetHarness); and the crossing's play state names who paddles on which side, takes only riders and real
## sides, and rows them on a client.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0
const STEP_S: float = 1.0 / 60.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


func _flat(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func test_the_client_sees_the_hosts_hands_at_work() -> void:
	var host := net.add_host(_flat)
	var client := await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return
	var at: Vector2 = Vector2(120.0, 120.0)
	host.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, at)
	var builder := host.body(CoopSession.HOST_ID)
	builder.player_input.enabled = false
	builder.intent = MoveIntent.new()
	builder.global_position = at + Vector2(-8.0, 0.0)
	net.own_body(client).player_input.enabled = false
	var mirror := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return mirror.global_position.distance_to(builder.global_position) < 1.0, TIMEOUT_S), "the client draws the host by the catcher")
	await wait_physics_frames(4)
	builder.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(await wait_until(func() -> bool: return _look(mirror).sprite.animation == &"work_side", TIMEOUT_S), "the client sees the host's hands on it")
	assert_false(_look(mirror).sprite.flip_h, "turned to the catcher, on the right")
	builder.intent = MoveIntent.new()
	assert_true(await wait_until(func() -> bool: return _look(mirror).sprite.animation != &"work_side", TIMEOUT_S), "and off it when they let go")


func test_the_play_state_says_who_paddles_and_a_client_rows_them() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	var deck := crossing.deck_rect()
	var rower := crossing.body_of(2)
	rower.global_position = Vector2(deck.position.x + 6.0, deck.get_center().y)
	CrossingRig.hold(crossing, rower, 0.3)
	assert_eq(crossing.paddling_side(2), CrossingSteer.WEST)
	var play: Dictionary = crossing.play_state()
	assert_eq((play["crew"] as Dictionary)["paddlers"], {2: CrossingSteer.WEST})
	var mirror := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	mirror.apply_play(play)
	var drawn := mirror.body_of(2)
	drawn.global_position = Vector2(mirror.deck_rect().position.x + 6.0, mirror.deck_rect().get_center().y)
	assert_eq(mirror.paddling_side(2), CrossingSteer.WEST, "a client knows it from the play state alone")
	assert_eq(mirror.paddling_side(1), 0)
	_look(drawn).set_process(false)
	for i: int in 20:
		_look(drawn).step(STEP_S)
	assert_eq(_look(drawn).sprite.animation, &"row_side")
	assert_true(_look(drawn).sprite.flip_h, "over the west side")
	for bad: Variant in [{9: 1}, {2: 0}, {2: "1"}, {"2": 1}]:
		mirror.apply_play({"crew": {"paddlers": bad}})
		assert_eq(mirror.steer.paddlers, {}, "taken for nobody: %s" % [bad])
		mirror.apply_play(play)
	mirror.apply_play({"crew": {"paddlers": 3}})
	assert_eq(mirror.paddling_side(2), CrossingSteer.WEST, "a part that is no list is ignored")
