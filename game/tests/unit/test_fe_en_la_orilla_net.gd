extends GutTest
## fe-en-la-orilla (crossing "False lights") over ENet on localhost (NetHarness), a host and one
## client on the run's last crossing: nothing of the lights is sent, yet both peers read the same
## window, the same side and the same true and false shores from the plan, clock and lateral
## position the crossing already syncs; each peer's own player sees their own horizon (a hopeful
## client sees the false lights, a tired host does not); a vessel the host holds off course on the
## false side runs slower on both peers and both riders read the line; and a client whose own copy
## of the vessel drifts off course costs the host nothing and is brought back to the host's clock.
## The session's island keeper is a stand-in that only says this is the last crossing, so the plan
## the host rolls is the ordinary one; both peers are then given the same 100 s plan with no beats.

const TIMEOUT_S: float = 6.0
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const LENGTH_S: float = 100.0


## Answers the one question FalseShore asks of a session's island keeper.
class LastCrossingKeeper:
	extends Node

	func is_final_crossing() -> bool:
		return true


var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var tuning: FeTuning = FeTuning.standard()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var keeper := LastCrossingKeeper.new()
	keeper.name = "LastCrossing"
	session.add_child(keeper)


# What the lights have the crossing's line say to `crossing`'s own player.
func _says(crossing: Crossing) -> String:
	return crossing.fe.line_for(crossing, crossing.session().multiplayer.get_unique_id(), "es")


func _view(crossing: Crossing) -> FalseShoreView:
	return crossing.get_node(NodePath(FalseShoreView.NODE_NAME)) as FalseShoreView


# Both peers' crossings of one raft on the same plan of LENGTH_S with no beats, the host's clock
# moved to `at_s`; waits until the client's clock follows. [host's, client's], or [].
func _crossings(at_s: float) -> Array[Crossing]:
	var both: Array[Crossing] = []
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return both
	assert_true(await net.settle())
	net.silence_input()
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var peers: Array[int] = host.peer_ids()
	var theirs := Crossing.launch(client, route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	var mine := Crossing.launch(host, route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	if not await wait_until(func() -> bool: return theirs.plan != null, TIMEOUT_S):
		fail_test("the plan never reached the client")
		return both
	for crossing: Crossing in [mine, theirs]:
		crossing.plan = CrossingPlan.create(LENGTH_S)
	mine.elapsed_s = at_s
	mine.touch()
	var followed := func() -> bool: return absf(theirs.elapsed_s - mine.elapsed_s) < 0.5
	if not await wait_until(followed, TIMEOUT_S):
		fail_test("the client's clock never followed the host's")
		return both
	both = [mine, theirs]
	return both


# Holds the host's vessel `tiles` off the line (nobody paddles, so the current would bring it back)
# until `done` or TIMEOUT_S. True when `done`.
func _hold_off(mine: Crossing, tiles: float, done: Callable) -> bool:
	var frames: int = int(TIMEOUT_S * Engine.physics_ticks_per_second)
	for i: int in frames:
		mine.steer.position = tiles
		if done.call():
			return true
		await wait_physics_frames(1)
	return false


func test_both_peers_read_the_same_lights_from_what_is_already_synced() -> void:
	var both := await _crossings(LENGTH_S * tuning.from_share - 3.0)
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	assert_true(mine.fe.is_final(mine), "the host knows this is the last crossing")
	assert_true(theirs.fe.is_final(theirs), "and so does the client, from its own island keeper")
	assert_eq(theirs.fe.window(theirs), mine.fe.window(mine), "the same window")
	assert_eq(theirs.fe.side(theirs), mine.fe.side(mine), "the false lights on the same side")
	assert_false(mine.fe.true_shown(mine), "before the window, no lights on the host")
	assert_false(theirs.fe.true_shown(theirs), "nor on the client")
	var shown := func() -> bool: return mine.fe.false_shown(mine) and theirs.fe.false_shown(theirs)
	assert_true(await wait_until(shown, TIMEOUT_S), "the window opens on both peers")
	assert_true(theirs.fe.true_shown(theirs))
	var host_view := _view(mine)
	var client_view := _view(theirs)
	assert_true(host_view.shows_true(), "the host's player sees the true shore")
	assert_true(client_view.shows_true(), "the client's player sees it too")
	assert_eq(client_view.true_center(theirs) - theirs.deck_center(), host_view.true_center(mine) - mine.deck_center(), "dead ahead on both")
	assert_eq(client_view.false_center(theirs) - theirs.deck_center(), host_view.false_center(mine) - mine.deck_center(), "the false shore in the same place")


func test_each_peer_sees_its_own_players_horizon() -> void:
	var both := await _crossings(LENGTH_S * tuning.from_share + 2.0)
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	var host: CoopSession = net.sessions[0]
	var client: CoopSession = net.sessions[1]
	var client_id: int = net.peer_id(client)
	host.body(1).meters.morale = tuning.hope_at - 20.0
	host.body(client_id).meters.morale = 100.0
	var synced := func() -> bool:
		return is_equal_approx(client.body(client_id).meters.morale, host.body(client_id).meters.morale) \
				and client.body(1).meters.morale < tuning.hope_at
	assert_true(await wait_until(synced, TIMEOUT_S), "the host's Ánimo reaches the client")
	var host_view := _view(mine)
	var client_view := _view(theirs)
	assert_true(theirs.fe.false_shown(theirs))
	assert_true(client_view.shows_false(), "the hopeful client sees the false lights")
	assert_eq(client_view.lean(), theirs.fe.side(theirs), "and its course mark leans to them")
	assert_true(host_view.shows_true())
	assert_false(host_view.shows_false(), "the tired host sees only the true shore")
	assert_eq(host_view.lean(), 0)


func test_off_course_slows_both_clocks_and_both_riders_are_told() -> void:
	var both := await _crossings(LENGTH_S * tuning.from_share + 1.0)
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	var off: float = float(mine.fe.side(mine)) * (tuning.off_course_tiles + 1.0)
	var both_off := func() -> bool: return mine.fe.off_course(mine) and theirs.fe.off_course(theirs)
	assert_true(await _hold_off(mine, off, both_off), "the client sees the vessel follow the false lights")
	assert_almost_eq(theirs.fe.pace(theirs), tuning.off_course_pace, 0.001, "and runs its clock at their pace")
	var host_from: float = mine.elapsed_s
	var real_from: int = Time.get_ticks_msec()
	var told := func() -> bool: return mine.fe.noticed() and _says(theirs) != ""
	assert_true(await _hold_off(mine, off, told), "long enough off course: the client is told")
	var real_s: float = float(Time.get_ticks_msec() - real_from) / 1000.0
	assert_lt(mine.elapsed_s - host_from, real_s * 0.9, "the host's clock ran slower than the sea's")
	assert_gt(mine.fe.lost_s, 0.0, "the host counts what it cost")
	assert_eq(_says(theirs), tuning.notice("es"), "the client reads the line")
	assert_eq(_says(mine), tuning.notice("es"), "as the host does")
	assert_almost_eq(theirs.elapsed_s, mine.elapsed_s, 0.5, "the client's clock keeps the host's")


func test_a_clients_own_drift_off_course_costs_the_host_nothing() -> void:
	var both := await _crossings(LENGTH_S * tuning.from_share + 1.0)
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	theirs.steer.position = float(theirs.fe.side(theirs)) * (tuning.off_course_tiles + 3.0)
	assert_true(theirs.fe.off_course(theirs), "the client's own copy follows the false lights")
	await wait_physics_frames(10)
	assert_false(mine.fe.off_course(mine), "the host's vessel holds the line")
	assert_eq(mine.fe.lost_s, 0.0, "the host loses nothing")
	var back := func() -> bool: return not theirs.fe.off_course(theirs) and absf(theirs.elapsed_s - mine.elapsed_s) < 0.3
	assert_true(await wait_until(back, TIMEOUT_S), "the host's position and clock bring the client back")
	assert_eq(mine.fe.lost_s, 0.0)
