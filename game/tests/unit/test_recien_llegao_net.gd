extends GutTest
## recien-llegao (audio "A friend rowed off is no all-clear", "The heavy find is heard going aboard", "A dead friend's
## crab is heard putting its load down") over ENet on localhost, a host and a guest: the guest hears a friend taken in
## the boat, the find lifted aboard at the real launch and what the crab brings, each once, from what every peer is
## told already. Sound only.

const LAYOUT: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const TIMEOUT_S: float = 6.0
const COAST: StringName = &"coast_cay"
const MOTOR: StringName = &"wreck_motor"
const HOST: int = CoopSession.HOST_ID


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var ids: Array[StringName] = []

	func play_sfx(id: StringName, _db: float = 0.0) -> void:
		ids.append(id)

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		ids.append(id)

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass


var net: NetHarness = null
var shells: ShellHarness = null
var listeners: Array[Node] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	listeners.clear()


func after_each() -> void:
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	if net != null:
		net.teardown()
		net = null
	if shells != null:
		shells.teardown()
		shells = null
	WeatherManager.stop()
	NetManager.leave()


func _soon(what: Callable, why: String) -> bool:
	var ok: bool = await wait_until(what, TIMEOUT_S)
	assert_true(ok, why)
	return ok


func _on_land(session: CoopSession) -> void:
	session.terrain = IslandLayout.build(LAYOUT).terrain


func _pair() -> CoopSession:
	net = NetHarness.new(self)
	net.add_host(_on_land)
	var guest := await net.join(_on_land)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	return guest


# `reader` listens in `session` for its own peer, in the engine's own frames.
func _listen(reader: Node, session: CoopSession) -> Ear:
	var ear := Ear.new()
	add_child(ear)
	listeners.append(ear)
	if reader is RunSounds:
		(reader as RunSounds).audio = ear
	else:
		(reader.get(&"out") as CueOut).audio = ear
	add_child(reader)
	listeners.push_front(reader)
	reader.call(&"bind", session, session.multiplayer.get_unique_id())
	return ear


# The host's boat on both screens, its physics off: the test moves it on.
func _boat(host: CoopSession) -> Creature:
	var spawner := CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	host.add_child(spawner)
	spawner.setup(host, LAYOUT)
	spawner.party_size = 1
	spawner.world.phase = DataEnums.DayPhase.DAY
	spawner.spawn_permanent()
	spawner.set_physics_process(false)
	var made: Creature = spawner.creatures(&"patrol_boat")[0]
	made.set_physics_process(false)
	return made


func test_the_guest_hears_the_host_rowed_off_and_no_all_clear() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var boat := _boat(host)
	if not await _soon(func() -> bool: return guest.entities.has_node(NodePath(boat.name)), "the boat on the guest's screen"):
		return
	var theirs := guest.entities.get_node(NodePath(boat.name)) as Creature
	var ears: Array[Ear] = [_listen(RunSounds.new(), host), _listen(RunSounds.new(), guest)]
	await wait_seconds(RunSounds.CLIENT_SETTLE_S + 0.3)
	# The squad ashore has the host's player, and rows out with them.
	boat.state_id = PatrolRoute.State.DOCKED
	boat.squad_state = PatrolRoute.Squad.ASHORE
	boat.alert_serial += 1
	await _soon(func() -> bool: return theirs.squad_state == PatrolRoute.Squad.ASHORE, "ashore")
	var taken := host.body(HOST)
	var patrol: PatrolData = boat.data.patrol
	CaptureRules.capture(taken, host.body(net.peer_id(guest)), patrol)
	taken.seat_captive(taken.global_position)
	CaptureScene.of(host).on_rowed_out([taken] as Array[PlayerBody], taken.global_position)
	boat.squad_state = PatrolRoute.Squad.ROWING_OUT
	assert_true(taken.taken)
	await _soon(func() -> bool: return guest.body(HOST).taken and theirs.squad_state == PatrolRoute.Squad.ROWING_OUT, "the guest sees them go")
	await wait_seconds(0.3)
	for ear: Ear in ears:
		assert_eq(ear.ids.count(&"patrol_alert"), 1)
		assert_eq(ear.ids.count(&"rowed_off"), 0, "still rowing out")
	# Aboard, and the boat goes on: all of it in one packet, as the host's brain does it.
	boat.squad_state = PatrolRoute.Squad.NONE
	boat.state_id = PatrolRoute.State.LAP
	boat.alert_serial += 1
	await _soon(func() -> bool: return ears[1].ids.has(&"rowed_off"), "the guest hears it")
	await wait_seconds(0.5)
	for ear: Ear in ears:
		assert_eq(ear.ids.count(&"rowed_off"), 1, "once, for whoever stays and for whoever goes")
		assert_eq(ear.ids.count(&"patrol_calm"), 0)
	boat.alert_serial += 1
	await _soon(func() -> bool: return ears[1].ids.has(&"patrol_calm"), "the next time it is only the boat")
	assert_eq(ears[1].ids.count(&"rowed_off"), 1)


# Somebody else's signal fire, as `session`'s peer has it; the test says when the guard is busy with it.
func _keeper(session: CoopSession) -> Humareda:
	var keeper := Humareda.new()
	keeper.name = String(Humareda.NAME)
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, Vector2i(80, 80), Humareda.NO_CELL, 1)
	return keeper


# The keeper's word comes by RPC and the boat's by its synchroniser, a few frames later.
func test_at_somebody_elses_fire_the_guest_hears_one_word_for_both_ways() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var boat := _boat(host)
	if not await _soon(func() -> bool: return guest.entities.has_node(NodePath(boat.name)), "the boat on the guest's screen"):
		return
	var theirs := guest.entities.get_node(NodePath(boat.name)) as Creature
	var keeper := _keeper(host)
	var copy := _keeper(guest)
	var at := Vector2(400.0, 400.0)
	keeper.receive_lit.rpc_id(net.peer_id(guest), at)
	keeper._lit_at(at, true)
	await _soon(func() -> bool: return copy.was_lit(), "the fire on the guest's screen")
	var ear := _listen(RunSounds.new(), guest)
	await wait_seconds(RunSounds.CLIENT_SETTLE_S + 0.3)
	for friend: bool in [false, true]:
		boat.state_id = PatrolRoute.State.DOCKED
		boat.squad_state = PatrolRoute.Squad.ASHORE
		boat.alert_serial += 1
		keeper.set_busy(true)
		await _soon(func() -> bool: return ear.ids.has(&"sea_open"), "nobody watches the sea")
		if friend:
			var taken := host.body(HOST)
			CaptureRules.capture(taken, host.body(net.peer_id(guest)), boat.data.patrol)
			taken.seat_captive(taken.global_position)
			CaptureScene.of(host).on_rowed_out([taken] as Array[PlayerBody], taken.global_position)
			boat.squad_state = PatrolRoute.Squad.ROWING_OUT
			await _soon(func() -> bool: return guest.body(HOST).taken and theirs.squad_state == PatrolRoute.Squad.ROWING_OUT, "the guest sees them go")
		ear.ids.clear()
		# The line first, as an RPC mostly is.
		keeper.set_busy(false)
		await _soon(func() -> bool: return not copy.busy, "the line on the guest's screen")
		boat.squad_state = PatrolRoute.Squad.NONE
		boat.state_id = PatrolRoute.State.LAP
		boat.alert_serial += 1
		await wait_seconds(1.5)
		var said: Array[StringName] = ear.ids.filter(func(id: StringName) -> bool: return [&"sea_shut", &"rowed_off", &"patrol_calm"].has(id))
		assert_eq(said, [&"rowed_off" if friend else &"sea_shut"] as Array[StringName])


func test_the_guest_hears_what_the_crab_puts_down() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var id: int = net.peer_id(guest)
	host.body(id).global_position = host.body(HOST).global_position
	var crabs := Cangrejos.of(host)
	host.body(HOST).meters._die(DeathCause.OTHER)
	await _soon(func() -> bool: return guest.body(HOST).meters.dead, "dead on the guest's screen")
	assert_true(crabs.answer(HOST, Cangrejos.Ask.COME, id))
	await _soon(func() -> bool: return Cangrejos.of(guest).has(HOST), "a crab on the guest's screen")
	var ear := _listen(CompanySounds.new(), guest)
	await wait_seconds(0.3)
	host.spawn_pickup(&"rope", 1, crabs._crabs[HOST].at)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.CARRY))
	await _soon(func() -> bool: return Cangrejos.of(guest).carries(HOST), "on its back")
	await wait_seconds(0.3)
	assert_eq(ear.ids.count(&"put_down"), 0)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.CARRY))
	await _soon(func() -> bool: return ear.ids.has(&"put_down"), "and down again, heard")
	await wait_seconds(0.8)
	assert_eq(ear.ids.count(&"put_down"), 1, "once")
	# Loaded again, it goes back to watching: the thing stays with the living.
	assert_true(crabs.answer(HOST, Cangrejos.Ask.CARRY))
	await _soon(func() -> bool: return Cangrejos.of(guest).carries(HOST), "on its back again")
	await wait_seconds(0.3)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.GO))
	await _soon(func() -> bool: return not Cangrejos.of(guest).has(HOST), "the crab is gone")
	await wait_seconds(0.8)
	assert_eq(ear.ids.count(&"put_down"), 2, "and is heard as it is left")


func test_the_guest_hears_the_find_go_aboard_at_the_launch() -> void:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 3)
	var guest := await shells.join_lobby("Papo")
	assert_not_null(guest)
	if guest == null or not await shells.begin_run():
		return
	var both: Array[GameShell] = [host, guest]
	for shell: GameShell in both:
		shell.island.with_creatures = false
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.launched = 100.0
	result.maximum = 100.0
	result.integrity = 90.0
	host.travel._results.append(result)
	host.travel.travel(COAST)
	var landed := func() -> bool:
		return both.all(func(shell: GameShell) -> bool: return shell.travel.history.current_id() == COAST and shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) is Raft)
	if not await _soon(landed, "both on the coast cay, with the raft"):
		return
	shells.silence_input()
	WeatherManager.stop()
	var raft := host.session.get_node(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	HeavyLoads.of(host.session).lay(MOTOR, raft.position + Vector2(0.0, 16.0))
	for peer: int in host.session.peer_ids():
		var body := host.session.body(peer)
		body.global_position = raft.work_point.global_position
	var near := func() -> bool:
		var own := guest.session.body(shells.peer_id(guest))
		return HeavyLoads.of(guest.session).loads.any(func(find: HeavyLoad) -> bool: return find.item_id == MOTOR) and own.global_position.distance_to(raft.work_point.global_position) < 32.0
	if not await _soon(near, "the motor and the guest by the raft"):
		return
	var ears: Array[Ear] = [_listen(HandSounds.new(), host.session), _listen(HandSounds.new(), guest.session)]
	await wait_seconds(0.5)
	assert_true((host.session.get_node(^"Routes") as IslandRoutes).start_for(HOST, &"raft"), "to sea")
	await _soon(func() -> bool: return ears[1].ids.has(&"heavy_lift"), "the guest hears it lifted aboard")
	await wait_seconds(0.5)
	for ear: Ear in ears:
		assert_eq(ear.ids.count(&"heavy_lift"), 1, "once")
		assert_eq(ear.ids.count(&"heavy_drop"), 0)
