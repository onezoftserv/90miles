extends GutTest
## del-agua-a-la-balsa for a host and a client (art-pass "Into the water and out of it", "Wading", "A shark's
## pass is seen"): the client sees the host wade in and out from the place and the state it is already sent, over
## ENet on localhost (NetHarness); it sees them fall off and climb aboard from the crossing's own state, and the
## same shark strike at the same moment; and whoever learns of either only later is shown no old splash.

const SPAWNS: Array[Vector2] = [Vector2(8.0, 88.0), Vector2(8.0, 104.0), Vector2(8.0, 120.0), Vector2(8.0, 136.0)]
const TIMEOUT_S: float = 6.0
const STEP_S: float = 1.0 / 60.0
const SAND_X: int = 6
const SHALLOW_X: int = 12

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


# A beach: sand in the west, then shallows, then the deep.
func _beach(session: CoopSession) -> void:
	var terrain := GridTerrain.new()
	for y: int in range(0, 16):
		for x: int in range(0, 24):
			terrain.cells[Vector2i(x, y)] = DataEnums.Terrain.BEACH if x < SAND_X else (DataEnums.Terrain.SHALLOWS if x < SHALLOW_X else DataEnums.Terrain.DEEP)
	session.terrain = terrain
	session.spawn_points = SPAWNS.duplicate()


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func test_the_client_sees_the_host_wade_in_and_out() -> void:
	var host := net.add_host(_beach)
	var client := await net.join(_beach)
	assert_not_null(client)
	if client == null:
		return
	var swimmer := host.body(CoopSession.HOST_ID)
	swimmer.player_input.enabled = false
	net.own_body(client).player_input.enabled = false
	var mirror := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return mirror.global_position.distance_to(swimmer.global_position) < 1.0, TIMEOUT_S))
	var look := _look(mirror)
	var plunges: Array[int] = [0]
	var steps: Array[int] = [0]
	look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: plunges[0] += 1)
	look.water.waded.connect(func(_at: Vector2) -> void: steps[0] += 1)
	swimmer.intent = MoveIntent.create(Vector2.RIGHT)
	assert_true(await wait_until(func() -> bool: return look.water.passage.wading(), TIMEOUT_S), "to the knees first")
	assert_true(look.sprite.sprite_frames.has_animation(look.sprite.animation))
	assert_true(String(look.sprite.animation).begins_with("walk"), "on its feet: %s" % look.sprite.animation)
	assert_true(await wait_until(func() -> bool: return look.water.passage.sink_px() == WaterTuning.SWIM_SINK, TIMEOUT_S), "and then it swims")
	swimmer.intent = MoveIntent.create(Vector2.LEFT)
	assert_true(await wait_until(func() -> bool: return not look.water.holds(), TIMEOUT_S), "and walks out of it")
	swimmer.intent = MoveIntent.new()
	assert_eq(plunges[0], 0, "from a beach nobody plunges")
	assert_gt(steps[0], 0, "its feet are heard in the shallows")
	assert_lt(look.water.passage.dry_s, 1.0, "and it drips")


func test_who_joins_while_the_host_swims_sees_a_swimmer_and_no_fall() -> void:
	var host := net.add_host(_beach)
	var swimmer := host.body(CoopSession.HOST_ID)
	swimmer.player_input.enabled = false
	swimmer.global_position = Vector2(17.5 * 16.0, 88.0)
	await wait_physics_frames(4)
	var client := await net.join(_beach)
	assert_not_null(client)
	if client == null:
		return
	net.own_body(client).player_input.enabled = false
	var look := _look(client.body(CoopSession.HOST_ID))
	var seen: Array[int] = [0]
	look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: seen[0] += 1)
	look.water.surfaced.connect(func(_at: Vector2) -> void: seen[0] += 1)
	assert_true(await wait_until(func() -> bool: return look.water.in_water(), TIMEOUT_S))
	await wait_physics_frames(20)
	assert_eq(seen[0], 0)
	assert_eq(look.water.passage.act, WaterPassage.Act.NONE)
	assert_eq(look.position, Vector2.ZERO)


# --- on a crossing: a mirror that is told only what the host sends ------------------------------

# The shark a client draws goes along the host's clock: it is still on its circle, beside one swimmer, when the word
# comes that it struck another.
func test_a_strike_is_drawn_on_the_one_it_landed_on() -> void:
	var host := net.add_host(_beach)
	var client := await net.join(_beach)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var circled := client.body(CoopSession.HOST_ID)
	var bitten := net.own_body(client)
	var at: Vector2 = Vector2(280.0, 120.0)
	for body: PlayerBody in [circled, bitten]:
		body.auto_advance = false
		body.set_physics_process(false)
		body.movement_state = MovementStep.Move.SWIM
	circled.position = at
	bitten.position = at + Vector2(24.0, 0.0)
	host.spawn_creature(GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData, at)
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S))
	var theirs := client.entities.get_child(0) as Creature
	await wait_physics_frames(2)
	theirs.set_physics_process(false)
	circled.position = at
	bitten.position = at + Vector2(24.0, 0.0)
	var swim := (theirs.get_node(^"Look") as CreatureLook).swim
	theirs.position = at
	theirs.net_position = at
	assert_eq(swim._struck(theirs), circled)
	theirs.net_position = at + Vector2(24.0, 0.0)
	assert_eq(theirs.position, at, "it is drawn where it was")
	assert_eq(swim._struck(theirs), bitten, "and its jaws go to the one it struck")


func _pair(beats: Array[RefCounted] = []) -> Array[Crossing]:
	var pair: Array[Crossing] = []
	for index: int in 2:
		var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, beats)
		crossing.set_physics_process(false)
		for peer: int in crossing.peers():
			_look(crossing.body_of(peer)).set_process(false)
		pair.append(crossing)
	return pair


func test_a_mate_goes_overboard_and_climbs_back_on_both_screens() -> void:
	var pair := _pair()
	var heard: Array[Array] = [[], []]
	for index: int in 2:
		var told: Array = heard[index]
		var water: BodyWater = _look(pair[index].body_of(2)).water
		water.plunged.connect(func(_at: Vector2, hard: bool) -> void: told.append("in" if hard else "step"))
		water.surfaced.connect(func(_at: Vector2) -> void: told.append("up"))
		water.climbed_out.connect(func(_at: Vector2) -> void: told.append("out"))
		_look(pair[index].body_of(2)).step(STEP_S)
	for act: Callable in [func() -> void: pair[0].throw_in(2), func() -> void: pair[0].bring_aboard(2)]:
		act.call()
		var rider: Crossing.Rider = pair[0].rider_state(2)
		pair[1]._states[2] = rider
		pair[1].body_of(2).global_position = pair[0].body_of(2).global_position
		for i: int in 90:
			for crossing: Crossing in pair:
				_look(crossing.body_of(2)).step(STEP_S)
			assert_eq(_look(pair[1].body_of(2)).water.passage.act, _look(pair[0].body_of(2)).water.passage.act, "the same moment of it")
	assert_eq(heard, [["in", "up", "out"], ["in", "up", "out"]])


func test_a_client_sees_the_same_shark_strike_at_the_same_moment() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(12.0, CrossingBeat.Kind.SHARK_PASS, 0, CrossingBeat.Side.EAST)] as Array[RefCounted]
	var pair := _pair(beats)
	var bites: Array[Array] = [[], []]
	for index: int in 2:
		var told: Array = bites[index]
		var crossing: Crossing = pair[index]
		CrossingSharks.of(crossing).bit.connect(func(_at: Vector2, swimmer: bool) -> void: told.append([snappedf(crossing.elapsed_s, 0.1), swimmer]))
	while pair[0].elapsed_s < 14.0:
		pair[0].advance(STEP_S)
		pair[1].elapsed_s = pair[0].elapsed_s
		pair[1].apply_play(pair[0].play_state())
		for crossing: Crossing in pair:
			CrossingSharks.of(crossing).step(STEP_S)
		var here := CrossingSharks.of(pair[0]).shown(0)
		var there := CrossingSharks.of(pair[1]).shown(0)
		assert_eq(here == null, there == null)
		if here != null and there != null:
			assert_eq(there.part, here.part, "the same part of the pass")
	assert_eq(bites[0].size(), 1, "one bite")
	assert_eq(bites[1], bites[0], "the same on both")
	# One who learns of it only when it is over is shown no strike.
	var late := _pair(beats)[1]
	late.elapsed_s = pair[0].elapsed_s
	late.apply_play(pair[0].play_state())
	var old: Array[int] = [0]
	CrossingSharks.of(late).bit.connect(func(_at: Vector2, _swimmer: bool) -> void: old[0] += 1)
	for i: int in 30:
		CrossingSharks.of(late).step(STEP_S)
	assert_eq(old[0], 0)
