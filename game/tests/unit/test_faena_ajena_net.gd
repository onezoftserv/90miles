extends GutTest
## faena-ajena (coop-networking "A teammate's work is shown", inventory-hud "A teammate's hold ring",
## art-pass "Work lands visibly") over ENet on localhost (NetHarness), a host and one client:
## - the client sees the host's take-down: the host's player shows working on the client, a filling ring
##   is drawn over it in the client's marks and the client's copy of the catcher ticks; letting go clears
##   both and the catcher still stands;
## - the host sees the client's take-down as a ring over the client's player;
## - neither peer draws a ring over its own player.
## Each peer's player input is off and its intent set by hand; the host still runs every hold.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const TIMEOUT_S: float = 6.0

var net: NetHarness
# Freed before the sessions they read.
var views: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	views.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for view: Node in views:
		if is_instance_valid(view):
			view.free()
	views.clear()
	net.teardown()
	WeatherManager.stop()


func _flat(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _marks(session: CoopSession) -> BodyMarks:
	var marks := BodyMarks.new()
	add_child(marks)
	views.append(marks)
	marks.bind(session, net.peer_id(session))
	return marks


func _fx(session: CoopSession) -> WorkFx:
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child(recorder)
	var fx := WorkFx.new()
	fx.audio = recorder
	add_child(fx)
	views.append(fx)
	views.append(recorder)
	fx.bind(session, net.peer_id(session))
	return fx


# A rain catcher the host spawns at `at`, once the client has its copy: [host's, client's].
func _catcher(host: CoopSession, client: CoopSession, at: Vector2) -> Array[Node2D]:
	var made := host.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, at) as Node2D
	var theirs := func() -> Node2D: return client.entities.get_node_or_null(NodePath(made.name)) as Node2D
	assert_true(await wait_until(func() -> bool: return theirs.call() != null, TIMEOUT_S), "the client has the catcher")
	var pair: Array[Node2D] = [made, theirs.call()]
	return pair


func _hold(body: PlayerBody, held: bool) -> void:
	body.player_input.enabled = false
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, held)


func test_the_client_sees_the_hosts_take_down_and_its_end() -> void:
	var host := net.add_host(_flat)
	var client := await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return
	var cid: int = net.peer_id(client)
	var at: Vector2 = Vector2(120.0, 120.0)
	var catchers := await _catcher(host, client, at)
	var builder := host.body(CoopSession.HOST_ID)
	_hold(builder, false)
	builder.global_position = at + Vector2(-8.0, 0.0)
	_hold(net.own_body(client), false)
	var marks := _marks(client)
	var host_marks := _marks(host)
	var fx := _fx(client)
	var mirror := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return mirror.global_position.distance_to(builder.global_position) < 1.0, TIMEOUT_S), "the client draws the host's player by the catcher")
	await wait_physics_frames(2)
	_hold(builder, true)
	assert_true(await wait_until(func() -> bool: return mirror.work_fraction() > 0.2, TIMEOUT_S), "the client shows the host's player working")
	assert_eq(mirror.work_shown.prompt_id, &"dismantle", "on the take-down")
	assert_almost_eq(mirror.work_shown.duration_s, 3.0, 0.001, "of 3 s")
	var their_point: Interactable = null
	for child: Node in catchers[1].find_children("*", "", true, false):
		if child is Interactable and (child as Interactable).prompt_id == &"dismantle":
			their_point = child as Interactable
	assert_not_null(their_point, "the client's copy has its take-down point")
	assert_lte(mirror.work_shown.at.distance_to(their_point.global_position), WorkFx.SHOWN_MATCH_PX, "the row names the client's own copy by its place")
	assert_almost_eq(mirror.work_fraction(), WorkShown.hold_fraction(builder.interaction_hold, builder), 0.2, "about as far along as the host's own hold")
	marks.tick()
	assert_true(marks.has_ring(mirror), "a ring over the host's player in the client's marks")
	assert_between(marks.ring_fill(mirror), 0.0, 1.0)
	assert_true(marks.has_marker(mirror), "the prompt and bubbles stack above it")
	assert_false(marks.has_ring(net.own_body(client)), "none over the client's own player")
	host_marks.tick()
	assert_false(host_marks.has_ring(builder), "the host draws none over its own player")
	assert_true(await wait_until(func() -> bool: return fx.tick_count > 0, TIMEOUT_S), "the host's work lands on the client")
	assert_true(fx.worked_now().has(their_point), "on the client's own copy of the point")
	_hold(builder, false)
	assert_true(await wait_until(func() -> bool: return mirror.work_fraction() < 0.0, TIMEOUT_S), "let go: the client shows nothing")
	marks.tick()
	assert_false(marks.has_ring(mirror), "and the ring is gone")
	await wait_physics_frames(2)
	assert_true(fx.worked_now().is_empty(), "and nothing is worked on the client")
	assert_true(is_instance_valid(catchers[0]) and not catchers[0].is_queued_for_deletion(), "the catcher still stands on the host")
	assert_gt(cid, 1)


func test_the_host_sees_the_clients_take_down_as_a_ring() -> void:
	var host := net.add_host(_flat)
	var client := await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return
	var cid: int = net.peer_id(client)
	var at: Vector2 = Vector2(120.0, 120.0)
	await _catcher(host, client, at)
	_hold(host.body(CoopSession.HOST_ID), false)
	var mine := net.own_body(client)
	_hold(mine, false)
	host.body(cid).global_position = at + Vector2(-8.0, 0.0)
	mine.global_position = at + Vector2(-8.0, 0.0)
	var host_marks := _marks(host)
	var marks := _marks(client)
	await wait_physics_frames(3)
	_hold(mine, true)
	var theirs := host.body(cid)
	assert_true(await wait_until(func() -> bool: return theirs.work_fraction() > 0.2, TIMEOUT_S), "the host runs the client's hold")
	host_marks.tick()
	assert_true(host_marks.has_ring(theirs), "a ring over the client's player in the host's marks")
	assert_almost_eq(host_marks.ring_fill(theirs), theirs.work_fraction(), 0.0001, "filled as far as the hold has gone")
	marks.tick()
	assert_false(marks.has_ring(mine), "the client draws none over its own player: its ring is the prompt's")
	_hold(mine, false)
	assert_true(await wait_until(func() -> bool: return theirs.work_fraction() < 0.0, TIMEOUT_S), "let go")
	host_marks.tick()
	assert_false(host_marks.has_ring(theirs))
