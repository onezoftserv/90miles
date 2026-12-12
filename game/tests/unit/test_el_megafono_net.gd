extends GutTest
## el-megafono "The cutter is heard on every peer it rides with", over ENet on localhost (NetHarness):
## host and one client on the raft, each peer with its own RunSounds playing into its own
## AudioManager instance as a recorder. The host's cutter calls, sweeps, spots the raft and rams it;
## the client hears its pass from the play state (the cutter's spot and outcome) and the crossing's
## result: on both peers the same loudhailer lines and the arrest, the siren once, no arrival.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const TIMEOUT_S: float = 6.0
## The sweep starts this long after the plan is set, so the call is still ahead (AWAY) when each
## peer first hears the crossing, and every line comes after a client's settling seconds.
const SWEEP_IN_S: float = 9.0
const K := CrossingBeat.Kind

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
## Peer id -> the ids its recorder played.
var heard: Dictionary[int, Array] = {}
# Freed before the sessions they read, newest first.
var listeners: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	heard.clear()
	listeners.clear()


func after_each() -> void:
	listeners.reverse()
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	listeners.clear()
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
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	return pair


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


# Both players build the raft and the host launches it; the host's crossing gets a 600 s plan.
func _raft_for_both(host: CoopSession) -> Crossing:
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(1)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var crossing := host.get_node_or_null("Crossing0") as Crossing
	if crossing != null:
		crossing.plan = CrossingPlan.create(600.0)
	return crossing


# This peer's RunSounds, playing into a recorder of its own.
func _listen(session: CoopSession) -> void:
	var peer: int = net.peer_id(session)
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child(recorder)
	listeners.append(recorder)
	var ids: Array[StringName] = []
	heard[peer] = ids
	recorder.sfx_played.connect(func(id: StringName) -> void: ids.append(id))
	var sounds := RunSounds.new()
	sounds.audio = recorder
	add_child(sounds)
	listeners.append(sounds)
	sounds.bind(session, peer)


func _count(peer: int, id: StringName) -> int:
	return (heard.get(peer, []) as Array).count(id)


func test_both_peers_hear_the_same_calls_the_siren_once_and_the_arrest() -> void:
	var pair := await _pair()
	var host_id: int = net.peer_id(pair[0])
	var client_id: int = net.peer_id(pair[1])
	var host_crossing := _raft_for_both(pair[0])
	var theirs := await _crossing_on(pair[1])
	if host_crossing == null or theirs == null:
		fail_test("no crossing")
		return
	var sweep_at: float = host_crossing.elapsed_s + SWEEP_IN_S
	for crossing: Crossing in [host_crossing, theirs]:
		var beats: Array[RefCounted] = [CrossingBeat.create(sweep_at, K.CUTTER, 0, CrossingBeat.Side.EAST)]
		crossing.plan = CrossingPlan.create(600.0, beats)
	_listen(pair[0])
	_listen(pair[1])
	assert_eq(theirs.cutter.phase(theirs), CrossingCutter.Phase.AWAY, "the call is still ahead")
	var ended: Array[CrossingResult] = []
	theirs.ended.connect(func(result: CrossingResult) -> void: ended.append(result))
	var rammed := func() -> bool: return not ended.is_empty() and host_crossing.finished
	assert_true(await wait_until(rammed, SWEEP_IN_S + 20.0), "the ram ends the crossing on both peers")
	if ended.is_empty():
		return
	assert_true(ended[0].caught, "caught, as the host has it")
	# The host's count of the lines its cutter called before the ram, plus the arrest.
	var calls: int = CutterSwell.hails(host_crossing) + 1
	assert_gt(calls, 2, "lines in the call, the sweep and the chase")
	assert_eq(_count(host_id, &"loudhailer"), calls, "the host hears every line and the arrest")
	assert_eq(_count(client_id, &"loudhailer"), calls, "and so does the client")
	assert_eq(_count(host_id, &"cutter_siren"), 1, "the siren once on the host")
	assert_eq(_count(client_id, &"cutter_siren"), 1, "and once on the client")
	assert_eq(_count(host_id, &"arrival"), 0, "nobody arrived")
	assert_eq(_count(client_id, &"arrival"), 0)
