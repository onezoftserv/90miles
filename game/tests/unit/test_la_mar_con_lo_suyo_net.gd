extends GutTest
## la-mar-con-lo-suyo (audio "The patrol left behind is not heard at sea", "What to dodge is heard coming", "A rope is
## heard to tighten") over ENet on localhost (NetHarness), a host and a guest, each with its own ears in the engine's own
## frames: whoever rides hears no boat of the island's, on either end of the line, while whoever stays has it coming; the
## sticks ahead are told to both; and a rope the guest pulls climbs for both, softer for the host. Sound only.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const K := CrossingBeat.Kind
const HOST: int = CoopSession.HOST_ID
const TIMEOUT_S: float = 8.0
const MOTOR: StringName = &"patrol_motor"
## By day a boat sees every launch and refuses it; by night only one whose light is on it.
const NIGHT_S: float = 430.0


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var levels: Dictionary[StringName, float] = {}
	## Each one-shot: [id, db, pitch].
	var shots: Array[Array] = []

	func has_loop(id: StringName) -> bool:
		return bank.entry(id) != null and bank.entry(id).loop

	func play_sfx(id: StringName, db: float = 0.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, _pan: float = 0.0, pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pitch])

	func set_loop_level(id: StringName, level: float) -> void:
		levels[id] = level

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		levels.clear()

	func level(id: StringName) -> float:
		return levels.get(id, 0.0)

	func of(id: StringName) -> Array[Array]:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id)

	func count(id: StringName) -> int:
		return of(id).size()


var net: NetHarness
var host: CoopSession
var guest: CoopSession
var guest_id: int = 0
var host_ear: Ear
var guest_ear: Ear
var islands: Array[SandbarIsland] = []
var listeners: Array[Node] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	NetManager.start_solo()
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	listeners.clear()
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.stop()
	NetManager.leave()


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


# All that `peer`'s own player hears of the patrol and of the sea in `session`.
func _listen(session: CoopSession, peer: int) -> Ear:
	var ear := Ear.new()
	add_child(ear)
	var run := RunSounds.new()
	run.audio = ear
	add_child(run)
	listeners.append(run)
	run.bind(session, peer)
	for node: Node in [SeaSigns.new(), SeaSounds.new()]:
		(node.get(&"out") as CueOut).audio = ear
		add_child(node)
		listeners.append(node)
		node.call(&"bind", session, peer)
	listeners.append(ear)
	return ear


func _pair() -> bool:
	host = net.add_host(_setup)
	guest = await net.join(_setup)
	assert_not_null(guest)
	if guest == null or not await net.settle():
		return false
	net.silence_input()
	guest_id = net.peer_id(guest)
	host_ear = _listen(host, HOST)
	guest_ear = _listen(guest, guest_id)
	return true


func _soon(what: Callable, why: String) -> bool:
	var ok: bool = await wait_until(what, TIMEOUT_S)
	assert_true(ok, why)
	return ok


# The host's boat, held as a motor beyond the horizon.
func _boat() -> Creature:
	var boat := host.spawn_creature(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData, host.body(HOST).position + Vector2(300.0, 0.0))
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.HORIZON
	boat.route_t = boat.data.patrol.horizon_warning_s * 0.6
	return boat


# `riders` stand by the raft, whoever else is far off, and `riders[0]` launches it; both ends' crossings, or none.
func _launch(riders: Array[int]) -> Array[Crossing]:
	var site := host.get_node("RaftSite") as BuildSite
	for peer: int in host.peer_ids():
		host.body(peer).global_position = site.global_position + (Vector2.ZERO if riders.has(peer) else Vector2(0.0, -400.0))
	for id: StringName in site.recipe.inputs:
		host.body(riders[0]).inventory.add(id, site.recipe.inputs[id])
	site.deposit(host.body(riders[0]))
	site.work(1.0)
	if riders.size() < host.peer_ids().size():
		host.start_route_for(riders[0], &"raft")  # the first press only warns who stays (uno-se-apura)
	assert_true(host.start_route_for(riders[0], &"raft"), "the raft leaves")
	var path := NodePath(Crossing.node_name_for(0))
	var here := func() -> bool:
		var theirs := guest.get_node_or_null(path) as Crossing
		return host.get_node_or_null(path) != null and theirs != null and theirs.plan != null
	var both: Array[Crossing] = []
	if await _soon(here, "on both screens"):
		both = [host.get_node(path) as Crossing, guest.get_node(path) as Crossing]
	return both


func test_whoever_rides_hears_no_boat_and_whoever_stays_does() -> void:
	for rider_is_guest: bool in [true, false]:
		WeatherManager.sky.start_at(NIGHT_S)
		if not await _pair():
			return
		_boat()
		if not await _soon(func() -> bool: return host_ear.level(MOTOR) > 0.0 and guest_ear.level(MOTOR) > 0.0, "ashore both have it coming"):
			return
		var rider: int = guest_id if rider_is_guest else HOST
		var riders: Array[int] = [rider]
		var both := await _launch(riders)
		if both.is_empty():
			return
		assert_eq(both[0].peers(), riders)
		var at_sea: Ear = guest_ear if rider_is_guest else host_ear
		var ashore: Ear = host_ear if rider_is_guest else guest_ear
		await _soon(func() -> bool: return at_sea.level(MOTOR) == 0.0, "nobody waits for it out there")
		await wait_seconds(1.0)
		assert_eq(at_sea.level(MOTOR), 0.0)
		assert_gt(ashore.level(MOTOR), 0.0, "and the one on the island still does (the guest rides: %s)" % rider_is_guest)
		after_each()
		before_each()


func test_the_sticks_and_a_rope_are_heard_at_both_ends() -> void:
	if not await _pair():
		return
	var both := await _launch([HOST, guest_id] as Array[int])
	if both.is_empty():
		return
	for crossing: Crossing in both:
		crossing.plan = CrossingPlan.create(600.0)
	var spot: Vector2 = both[0].ropes.spot_of(both[0], 2)
	for crossing: Crossing in both:
		crossing.body_of(guest_id).global_position = spot
	await wait_physics_frames(10)
	both[1].body_of(guest_id).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await _soon(func() -> bool: return both[1].ropes.hands_on(2) == 1, "the guest has hold of it")
	await wait_until(func() -> bool: return both[1].ropes.is_tight(2) and both[0].ropes.is_tight(2), both[0].ropes.tuning.alone_s + 4.0)
	assert_true(both[1].ropes.is_tight(2), "made fast")
	for ear: Ear in [host_ear, guest_ear]:
		var pulls: Array[Array] = ear.of(SEA.rope_haul_id)
		assert_gte(pulls.size(), 5)
		for at: int in pulls.size():
			assert_almost_eq(float(pulls[at][1]), 0.0 if ear == guest_ear else SEA.mate_db, 0.5, "the hands are the guest's")
			if at > 0:
				assert_gt(float(pulls[at][2]), float(pulls[at - 1][2]) - 0.005, "it never slackens to the ear, pull %d" % at)
		assert_gt(float(pulls[-1][2]) - float(pulls[0][2]), 0.12, "from slack to nearly fast")
	var at_s: float = both[0].elapsed_s + both[0].tuning.hazard_lead_s + 2.0
	for crossing: Crossing in both:
		crossing.plan = CrossingPlan.create(600.0, [CrossingBeat.create(at_s, K.DEBRIS, 0)] as Array[RefCounted])
	await _soon(func() -> bool: return host_ear.count(SEA.sticks_ahead_id) == 1 and guest_ear.count(SEA.sticks_ahead_id) == 1, "both are told")
	await _soon(func() -> bool: return host_ear.count(SEA.hit_sticks_id) == 1 and guest_ear.count(SEA.hit_sticks_id) == 1, "and then they hit")
	assert_eq([host_ear.count(SEA.sticks_ahead_id), guest_ear.count(SEA.sticks_ahead_id)], [1, 1], "once each")
