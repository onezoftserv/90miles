extends GutTest
## los-bichos-vivos for a host and a client over ENet on localhost (NetHarness): an animal, a companion and a soldier
## glide on the client's screen between the places the host sends, drawn where their nodes are, the host
## draws them where they are, and the client sees a killed animal fall too.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0
const SPEED_PX_S: float = 80.0

# Reads what is drawn after every node drew itself: a synced place comes just before that.
class Probe:
	extends Node

	const SETTLED_S: float = 0.4

	var real: Node2D
	var copy: Node2D
	var drawn: Callable
	## How long the drawing has been on its way, NAN until the walk is seen here: on a busy machine the first place of it
	## can take half a second to come, and nothing of that is how the drawing goes.
	var clock_s: float = NAN
	## The most the drawing went in one frame past what twice the body's speed allows, the longest it stood still, the most
	## it was behind the last place it heard of, and the most it stood off its own node.
	var leap_px: float = 0.0
	var still_s: float = 0.0
	var behind_px: float = 0.0
	var off_px: float = 0.0
	var _was: float = NAN
	var _still_s: float = 0.0
	var _seen_at_s: float = 0.0
	var _last_passed_s: float = 0.0

	func _init() -> void:
		process_priority = 1000

	func _process(delta: float) -> void:
		var now: float = drawn.call()
		var raw: float = copy.global_position.x
		# By the clock on the wall, as the client draws: on a busy machine a frame that took 73 ms tells its `delta`
		# as 7, and what is drawn after it is no leap.
		var seen_at_s: float = Time.get_ticks_usec() / 1000000.0
		var passed_s: float = maxf(seen_at_s - _seen_at_s, delta)
		if not is_nan(clock_s):
			clock_s += delta
		elif not is_nan(_was) and now != _was:
			clock_s = 0.0
		if clock_s > SETTLED_S:
			off_px = maxf(off_px, absf(now - raw))
			# What a late frame held back is drawn in the short one after it.
			leap_px = maxf(leap_px, now - _was - SPEED_PX_S * 2.0 * maxf(passed_s, _last_passed_s))
			_still_s = _still_s + delta if now == _was else 0.0
			still_s = maxf(still_s, _still_s)
			# Behind the last place that came, past what the host's clock grants on an uneven line and what a late frame
			# brings together: places lost on the way are the line's doing.
			var clock: HostClock = copy.get(&"_host_clock")
			var states: SnapshotInterpolator = (copy.get(&"_motion") as NetMotion).states
			var granted_s: float = clock.delay_s() - HostClock.DELAY_MIN_S + maxf(passed_s, _last_passed_s)
			behind_px = maxf(behind_px, absf(states.sample(states.newest_s()).x - now) - SPEED_PX_S * granted_s)
		_was = now
		_seen_at_s = seen_at_s
		_last_passed_s = passed_s

	# On the host's steps, which are what its states tell the time by: on a busy machine they fall behind the clock.
	func _physics_process(delta: float) -> void:
		real.position.x += SPEED_PX_S * delta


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


# Walks `real` right at SPEED_PX_S, for a second and a half once it is seen to walk, and checks what `drawn` says the
# client drew. The probe it returns goes on walking it.
func _walks(real: Node2D, copy: Node2D, who: String, drawn: Callable) -> Probe:
	var probe := Probe.new()
	probe.real = real
	probe.copy = copy
	probe.drawn = drawn
	add_child_autofree(probe)
	assert_true(await wait_until(func() -> bool: return probe.clock_s > Probe.SETTLED_S + 1.1, 30.0), "%s: it walks on this screen" % who)
	probe.set_process(false)
	assert_lt(probe.off_px, 2.0, "%s: it is drawn where its node is" % who)
	assert_lte(probe.leap_px, 1.0, "%s: its drawing goes a pixel at a time" % who)
	assert_lt(probe.still_s, 0.08, "%s: nor stands still between two" % who)
	assert_lt(probe.behind_px, 24.0, "%s: and is never far behind" % who)
	return probe


func test_an_animal_glides_on_the_clients_screen_and_is_seen_to_die_there() -> void:
	var host := net.add_host(_flat)
	var client := await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := host.spawn_creature(data, Vector2(60.0, 120.0))
	crab.set_physics_process(false)
	crab.facing = Vector2.RIGHT
	assert_true(await wait_until(func() -> bool: return client.entities.get_node_or_null(NodePath(String(crab.name))) != null, TIMEOUT_S))
	var copy := client.entities.get_node(NodePath(String(crab.name))) as Creature
	var look := copy.get_node(^"Look") as CreatureLook
	await wait_process_frames(4)
	var probe := await _walks(crab, copy, "the crab", func() -> float: return look.global_position.x)
	assert_true(await wait_until(func() -> bool: return look.sprite.animation == &"move", TIMEOUT_S), "it walks as it goes")
	probe.set_physics_process(false)
	assert_eq((crab.get_node(^"Look") as CreatureLook).position, Vector2.ZERO, "the host draws it where it is")
	assert_eq((crab.get_node(^"Look") as CreatureLook).motion.pace.phase, look.motion.pace.phase, "in the same time on both")
	var world := CreatureWorld.new()
	world.record = host.run_record
	crab.world = world
	assert_true(crab.struck(500.0, host.body(CoopSession.HOST_ID)))
	var seen := func() -> bool:
		for node: Node in client.entities.get_children():
			if node is FallenLook and (node as FallenLook).id == &"land_crab":
				return true
		return false
	assert_true(await wait_until(seen, TIMEOUT_S), "the client sees it fall")
	assert_true(await wait_until(func() -> bool: return not seen.call(), TIMEOUT_S), "and lie no longer than it should")


func test_in_a_bunch_the_client_sees_the_right_one_die() -> void:
	var host := net.add_host(_flat)
	var client := await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crabs: Array[Creature] = [host.spawn_creature(data, Vector2(60.0, 120.0)), host.spawn_creature(data, Vector2(90.0, 120.0))]
	for crab: Creature in crabs:
		crab.set_physics_process(false)
	var copy_of := func(crab: Creature) -> Creature: return client.entities.get_node_or_null(NodePath(String(crab.name))) as Creature
	assert_true(await wait_until(func() -> bool: return copy_of.call(crabs[0]) != null and copy_of.call(crabs[1]) != null, TIMEOUT_S))
	await wait_process_frames(6)
	var living := copy_of.call(crabs[1]) as Creature
	# They change places on the host, and the first dies before the client hears of the change.
	crabs[0].position = Vector2(90.0, 120.0)
	crabs[1].position = Vector2(60.0, 120.0)
	var world := CreatureWorld.new()
	world.record = host.run_record
	crabs[0].world = world
	assert_true(crabs[0].struck(500.0, host.body(CoopSession.HOST_ID)))
	var seen := func() -> bool: return client.entities.get_children().any(func(node: Node) -> bool: return node is FallenLook)
	assert_true(await wait_until(seen, TIMEOUT_S))
	assert_true((living.get_node(^"Look") as CreatureLook).visible, "the living one is not taken for the dead one")
	assert_true(await wait_until(func() -> bool: return copy_of.call(crabs[1]) != null and client.entities.get_children().filter(func(node: Node) -> bool: return node is Creature).size() == 1, TIMEOUT_S))
	assert_true((living.get_node(^"Look") as CreatureLook).visible)


func test_a_companion_glides_on_the_clients_screen() -> void:
	var host := net.add_host(_flat)
	var client := await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return
	var papo := host.spawn_companion(&"papo", Vector2(60.0, 120.0))
	assert_not_null(papo)
	assert_true(await wait_until(func() -> bool: return client.entities.get_node_or_null(NodePath(String(papo.name))) != null, TIMEOUT_S))
	var copy := client.entities.get_node(NodePath(String(papo.name))) as CompanionBody
	await wait_process_frames(4)
	var probe := await _walks(papo, copy, "the companion", func() -> float: return copy.sprite.global_position.x)
	probe.set_physics_process(false)


func test_a_soldier_glides_on_the_clients_screen() -> void:
	var host := net.add_host(_flat)
	var client := await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return
	var soldier_data: CreatureData = null
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data.behavior == CreatureData.Behavior.SEARCH_CAPTURE:
			soldier_data = data
			break
	assert_not_null(soldier_data)
	var soldier := host.spawn_creature(soldier_data, Vector2(60.0, 120.0))
	soldier.set_physics_process(false)
	assert_true(await wait_until(func() -> bool: return client.entities.get_node_or_null(NodePath(String(soldier.name))) != null, TIMEOUT_S))
	var copy := client.entities.get_node(NodePath(String(soldier.name))) as Creature
	var look := copy.get_node(^"SquadLook") as SquadLook
	await wait_process_frames(4)
	var probe := await _walks(soldier, copy, "the soldier", func() -> float: return look.global_position.x)
	assert_true(await wait_until(func() -> bool: return look.pose == PlayerPose.Pose.WALK, TIMEOUT_S), "they walk as they go")
	probe.set_physics_process(false)
	assert_eq((soldier.get_node(^"SquadLook") as SquadLook).position, Vector2.ZERO)
