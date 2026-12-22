extends GutTest
## vela-de-lona (crossing "Tarp sail") over ENet on localhost (NetHarness), a host and one client:
## a client's crossing, built with no fittings of its own, learns the sail from the host's plan and
## runs its clock at the sail's pace; the host's furl and set reach the client in the play state; a
## client rider's hold at the mast furls the host's sail; a sail left set rips in the host's squall
## and the client loses the fitting too; and a hold the client's own mast reports changes nothing.

const TIMEOUT_S: float = 6.0
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const VELA: StringName = &"raft_vela"
const S := CrossingSail.State
const K := CrossingBeat.Kind

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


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


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


# Both peers' crossings of one raft fitted with the sail, the client's built first with no fittings
# (as the shell builds it), both on the same 600 s plan with `beats`. [host's, client's], or [].
func _crossings(beats: Array[RefCounted] = []) -> Array[Crossing]:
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
	var mine := Crossing.launch(host, route, peers, 100.0, DataEnums.DistanceBand.COAST, rng, _fit([VELA]))
	if not await wait_until(func() -> bool: return theirs.plan != null, TIMEOUT_S):
		fail_test("the plan never reached the client")
		return both
	for crossing: Crossing in [mine, theirs]:
		crossing.plan = CrossingPlan.create(600.0, beats)
	both = [mine, theirs]
	return both


func test_the_client_learns_the_sail_and_runs_at_its_pace() -> void:
	var both := await _crossings()
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	assert_eq(mine.sail.state, S.SET, "the host's raft leaves with the sail set")
	assert_eq(theirs.fittings, _fit([VELA]), "the client hears the sail with the plan")
	assert_eq(theirs.sail.state, S.SET, "and sets it too")
	assert_not_null(theirs.sail.mast, "the client has the mast to hold")
	assert_not_null(theirs.sail.seat, "and the lone rider's seat")
	assert_eq(theirs.sail.mast.position, mine.sail.mast.position, "the mast stands where the host's does")
	assert_eq(theirs.sail.pace(theirs), 1.25, "the client's clock runs at the sail's pace")
	var start: float = mine.elapsed_s
	var ran := func() -> bool: return mine.elapsed_s - start >= 2.5
	assert_true(await wait_until(ran, TIMEOUT_S))
	assert_almost_eq(theirs.elapsed_s, mine.elapsed_s, 0.5, "the client's clock keeps up with the host's")


func test_the_hosts_furl_and_set_reach_the_client() -> void:
	var both := await _crossings()
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	assert_true(mine.sail.toggle(mine))
	assert_eq(mine.sail.state, S.FURLED)
	assert_true(await wait_until(func() -> bool: return theirs.sail.state == S.FURLED, TIMEOUT_S), "furled on the client")
	assert_eq(theirs.sail.pace(theirs), 1.0, "a furled sail gives nothing on the client either")
	assert_eq(theirs.sail.mast.look(), &"furled", "and is drawn furled")
	assert_true(mine.sail.toggle(mine))
	assert_true(await wait_until(func() -> bool: return theirs.sail.state == S.SET, TIMEOUT_S), "set again on the client")
	assert_eq(theirs.sail.pace(theirs), 1.25)


func test_a_client_riders_hold_at_the_mast_furls_the_hosts_sail() -> void:
	var both := await _crossings()
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	var client: CoopSession = net.sessions[1]
	var client_id: int = net.peer_id(client)
	assert_true(mine.sail.mast.usable_by(mine.body_of(client_id)), "the client's rider may work the sail")
	# The host's rider stays well off the mast, at the deck's east edge.
	var deck := mine.deck_rect()
	mine.body_of(1).global_position = Vector2(deck.end.x - 2.0, deck.position.y + 4.0)
	var at: Vector2 = mine.sail.mast.global_position
	mine.body_of(client_id).global_position = at
	theirs.body_of(client_id).global_position = at
	theirs.body_of(client_id).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var furled := func() -> bool: return mine.sail.state == S.FURLED
	assert_true(await wait_until(furled, TIMEOUT_S), "the host furls the sail on the client's hold")
	theirs.body_of(client_id).intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	assert_true(await wait_until(func() -> bool: return theirs.sail.state == S.FURLED, TIMEOUT_S), "and the client sees it furled")


func test_a_sail_left_set_rips_in_the_hosts_squall_on_both_peers() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(1.0, K.SQUALL_WARN), CrossingBeat.create(3.0, K.SQUALL)]
	var both := await _crossings(beats)
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	var ripped := func() -> bool: return mine.sail.state == S.RIPPED
	assert_true(await wait_until(ripped, TIMEOUT_S), "the blow rips the set sail on the host")
	assert_eq(mine.fittings, _fit([]), "the host's raft loses the sail")
	assert_true(await wait_until(func() -> bool: return theirs.sail.state == S.RIPPED, TIMEOUT_S), "ripped on the client")
	assert_eq(theirs.fittings, _fit([]), "the client's raft loses it too")
	assert_eq(theirs.sail.mast.look(), &"ripped", "drawn torn")
	var same := func() -> bool: return is_equal_approx(theirs.integrity.value, mine.integrity.value)
	assert_true(await wait_until(same, TIMEOUT_S), "the client shows the host's hull after the blow and the rip")
	assert_lt(theirs.integrity.value, 100.0)


func test_the_bolt_on_the_mast_is_marked_and_falls_on_the_client_too() -> void:
	# el-rayo-en-el-palo: the host aims; the client draws the same mark and the same bolt, and harms nobody.
	var beats: Array[RefCounted] = [CrossingBeat.create(1.0, K.SQUALL_WARN), CrossingBeat.create(4.0, K.SQUALL)]
	var both := await _crossings(beats)
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	var marked: Array[Vector2] = []
	var fallen: Array[Vector2] = []
	theirs.lightning.marked.connect(func(point: Vector2, _strike: int) -> void: marked.append(point))
	theirs.lightning.fell.connect(func(point: Vector2, _strike: int) -> void: fallen.append(point))
	assert_true(await wait_until(func() -> bool: return not fallen.is_empty(), TIMEOUT_S), "the bolt falls on the client")
	assert_eq(marked, fallen, "where it was marked")
	assert_eq(fallen[0], theirs.session().to_local(theirs.sail.mast.global_position), "on the client's own mast")
	assert_eq(mine.lightning.strikes, theirs.lightning.strikes)
	assert_eq(theirs.lightning.hits, 0, "only the host strikes")


func test_a_hold_the_clients_own_mast_reports_changes_nothing() -> void:
	var both := await _crossings()
	if both.is_empty():
		return
	var mine: Crossing = both[0]
	var theirs: Crossing = both[1]
	var client_id: int = net.peer_id(net.sessions[1])
	theirs.sail.mast.interacted.emit(theirs.body_of(client_id))
	assert_eq(theirs.sail.state, S.SET, "the client decides nothing")
	await wait_physics_frames(10)
	assert_eq(mine.sail.state, S.SET, "the host's sail is still set")
	assert_eq(theirs.sail.state, S.SET)
