extends GutTest
## un-no-tambien-se-oye (audio "A press that gets a no is heard", "The last strength in the water is heard", "Low-thirst
## cue", "A friend's drink is a swallow") over ENet on localhost, a host and guests: what a dead guest asks for is a mark for
## all or a no for them alone; a cup held out or thrown to a full bag is one swallow for each of them, softer for the one
## who only looks on; and a guest out of strength in the water, or thirsty, hears it by what the host sends, and nobody
## else does. Sound only.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const HOST: int = CoopSession.HOST_ID
const A := Anima.Act
const TILE: float = 16.0
const STEP_S: float = 0.1
const TIMEOUT_S: float = 6.0
const HERE: Vector2 = Vector2(200.0, 200.0)
const NONE: Array[StringName] = []


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db].
	var shots: Array[Array] = []

	func has_loop(_id: StringName) -> bool:
		return false

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db])

	func play_sfx_at(id: StringName, db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func count(id: StringName) -> int:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id).size()

	# What was heard since the last look.
	func ids() -> Array[StringName]:
		var list: Array[StringName] = []
		for shot: Array in shots:
			list.append(shot[0])
		shots.clear()
		return list


var net: NetHarness = null
var shells: ShellHarness = null
var listeners: Array[Node] = []
var islands: Array[SandbarIsland] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	listeners.clear()


func after_each() -> void:
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	net.teardown()
	if shells != null:
		shells.teardown()
		shells = null
		AudioManager.stop_loops()
		NetManager.leave()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.stop()


func _soon(what: Callable, why: String) -> bool:
	var ok: bool = await wait_until(what, TIMEOUT_S)
	assert_true(ok, why)
	return ok


# `reader` listens in `session` for its own peer. The test counts its time, so a slow machine takes none of it.
func _listen(reader: Node, session: CoopSession, settle_s: float) -> Ear:
	var ear := Ear.new()
	add_child(ear)
	listeners.append(ear)
	(reader.get(&"out") as CueOut).audio = ear
	add_child(reader)
	listeners.push_front(reader)
	reader.set_process(false)
	reader.call(&"bind", session, session.multiplayer.get_unique_id())
	_live(reader, settle_s + STEP_S)
	ear.shots.clear()
	return ear


func _live(reader: Node, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		reader.call(&"step", STEP_S)


# A host and `guests` more on one spot of an empty world, each with the listener of their hands: [[session, ear, reader]].
func _party(guests: int) -> Array[Array]:
	net.add_host()
	for guest: int in guests:
		assert_not_null(await net.join())
	assert_true(await net.settle())
	net.silence_input()
	var all: Array[Array] = []
	for session: CoopSession in net.sessions:
		for id: int in session.peer_ids():
			var body: PlayerBody = session.body(id)
			body.auto_advance = false
			body.global_position = HERE
	for session: CoopSession in net.sessions:
		var reader := HandSounds.new()
		all.append([session, _listen(reader, session, HANDS.settle_s), reader])
	return all


# --- what the dead ask for ------------------------------------------------------------------------

func test_a_dead_guest_hears_a_no_and_nobody_else_does() -> void:
	var all: Array[Array] = await _party(1)
	var host: CoopSession = all[0][0]
	var guest: CoopSession = all[1][0]
	var hosts: Ear = all[0][1]
	var guests: Ear = all[1][1]
	var hands: HandSounds = all[1][2]
	var id: int = net.peer_id(guest)
	host.body(id).meters._die(DeathCause.OTHER)
	await _soon(func() -> bool: return net.own_body(guest).meters.dead, "the guest knows it")
	var marks: Array[int] = []
	guest.anima_shown.connect(func(_peer: int, act: int, _at: Vector2, _to: Vector2) -> void: marks.append(act))
	_live(hands, STEP_S)
	guests.shots.clear()
	# As the keys do it: told first, asked then.
	hands.anima_asked(A.POINT)
	guest.ask_anima(A.POINT, HERE)
	await _soon(func() -> bool: return marks == [A.POINT], "the mark, on the guest's own screen")
	_live(hands, 2.0)
	assert_eq(guests.count(HANDS.no_id), 0, "that was a yes")
	hands.anima_asked(A.POINT)
	guest.ask_anima(A.POINT, HERE)
	await wait_process_frames(20)
	assert_eq(marks.size(), 1, "the host says nothing: it is too soon")
	_live(hands, HANDS.asked_wait_s - STEP_S)
	assert_eq(guests.count(HANDS.no_id), 0, "it might still be on its way")
	_live(hands, 1.0)
	assert_eq(guests.shots, [[HANDS.no_id, HANDS.asked_no_db]])
	_live(all[0][2], 3.0)
	assert_eq(hosts.count(HANDS.no_id), 0, "the living hear nothing of it")


# The keys themselves, in the game's own shells and frames.
func test_the_keys_of_a_dead_guest_answer_in_the_real_run() -> void:
	NetManager.start_solo()
	shells = ShellHarness.new(self)
	var host: GameShell = shells.add_host("Yuni", func() -> int: return 7)
	var papo: GameShell = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	shells.silence_input()
	WeatherManager.stop()
	var ears: Array[Ear] = []
	for shell: GameShell in [host, papo] as Array[GameShell]:
		var ear := Ear.new()
		add_child(ear)
		listeners.append(ear)
		ears.append(ear)
		(shell.hud.get_node(^"HandSounds") as HandSounds).out.audio = ear
	var id: int = shells.peer_id(papo)
	host.session.body(id).meters._die(DeathCause.OTHER)
	var keys := papo.hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	assert_true(await wait_until(func() -> bool: return keys.active(), 12.0), "the guest watches the host from beyond")
	for shell: GameShell in [host, papo] as Array[GameShell]:
		for node: Node in shell.session.entities.get_children():
			if node is Creature and shell == host:
				node.free()
	for ear: Ear in ears:
		ear.shots.clear()
	assert_true(keys.ask(A.WARN), "of nothing: there is no threat")
	await _soon(func() -> bool: return ears[1].count(HANDS.no_id) > 0, "no answer is a no")
	assert_eq(ears[1].shots.filter(func(shot: Array) -> bool: return shot[0] == HANDS.no_id), [[HANDS.no_id, HANDS.asked_no_db]])
	# The row that says why, on the screen of whoever lives.
	host.hud.said_no.emit()
	assert_eq([ears[0].count(HANDS.no_id), ears[1].count(HANDS.no_id)], [1, 1], "each to its own")


# --- a drink from a friend's hand -----------------------------------------------------------------

# The host has `peer`'s bag full and their mouth dry, and `from` with a cup.
func _dry(host: CoopSession, peer: int, from: int) -> void:
	for slot: InventorySlot in host.body(peer).inventory.slots:
		slot.item_id = &"knife"
		slot.count = 1
	host.body(peer).meters.thirst = 20.0
	host.body(from).inventory.add(&"rain_cup", 1)


func test_each_of_three_hears_one_swallow() -> void:
	var all: Array[Array] = await _party(2)
	var host: CoopSession = all[0][0]
	var drinker: int = net.peer_id(all[1][0])
	_dry(host, drinker, HOST)
	assert_eq(host.give_for(HOST, 0, drinker), HandOver.Reason.OK)
	for one: Array in all:
		await _soon(func() -> bool: return (one[1] as Ear).count(HANDS.sip_id) > 0, "peer %d hears them drink" % net.peer_id(one[0]))
	for one: Array in all:
		_live(one[2], 1.0)
	assert_eq((all[0][1] as Ear).shots, [[HANDS.sip_id, 0.0]], "the host, whose cup it was")
	assert_eq((all[1][1] as Ear).shots, [[HANDS.sip_id, 0.0]], "the guest who drinks")
	assert_eq((all[2][1] as Ear).shots, [[HANDS.sip_id, HANDS.mate_db]], "and softer, the one who looks on")


func test_a_cup_a_guest_throws_leaves_their_hand_and_goes_down_for_both() -> void:
	var all: Array[Array] = await _party(1)
	var host: CoopSession = all[0][0]
	var guest: CoopSession = all[1][0]
	var thrower: int = net.peer_id(guest)
	for session: CoopSession in net.sessions:
		session.body(HOST).global_position = HERE + Vector2(4.0 * TILE, 0.0)
	_dry(host, HOST, thrower)
	await _soon(func() -> bool: return guest.body(thrower).inventory.count_id(&"rain_cup") == 1, "the cup is in the guest's bag")
	await wait_physics_frames(3)
	assert_eq(host.toss_for(thrower, 0, HOST), HandOver.Reason.OK)
	for one: Array in all:
		await _soon(func() -> bool: return (one[1] as Ear).count(HANDS.sip_id) > 0, "down it goes")
		assert_eq((one[1] as Ear).ids(), [HANDS.thrown_id, HANDS.sip_id] as Array[StringName], "peer %d" % net.peer_id(one[0]))


# --- the body speaks in time ----------------------------------------------------------------------

func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)


func test_a_guest_out_of_strength_at_sea_hears_it_and_the_host_does_not() -> void:
	var host := net.add_host(_setup)
	var guest := await net.join(_setup)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(guest)
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var rng := RandomNumberGenerator.new()
	# As the shell does it: the guest's first, so the host's plan finds it.
	var theirs: Crossing = Crossing.launch(guest, route, host.peer_ids(), 100.0, DataEnums.DistanceBand.COAST, rng)
	var ours: Crossing = Crossing.launch(host, route, host.peer_ids(), 100.0, DataEnums.DistanceBand.COAST, rng)
	ours.plan = CrossingPlan.create(600.0)
	await _soon(func() -> bool: return theirs.plan != null, "the guest is at sea too")
	var readers: Array[AlarmSounds] = [AlarmSounds.new(), AlarmSounds.new()]
	for alarms: AlarmSounds in readers:
		alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	var hosts: Ear = _listen(readers[0], host, ALARMS.settle_s)
	var guests: Ear = _listen(readers[1], guest, ALARMS.settle_s)
	ours.throw_in(id)
	await _soon(func() -> bool: return theirs.rider_state(id) == Crossing.Rider.IN_WATER, "the guest sees the fall")
	_live(readers[1], 2.0)
	assert_eq(guests.ids(), NONE, "with strength to spare")
	host.body(id).meters.energy = ours.tuning.pace_drain_per_s * (CrossingText.standard().drown_lead_s - 0.5)
	await _soon(func() -> bool: return theirs.strength_left_s(id) <= CrossingText.standard().drown_lead_s, "it runs out on the guest's screen")
	_live(readers[1], 3.0)
	_live(readers[0], 3.0)
	assert_eq(guests.ids(), [ALARMS.winded_id] as Array[StringName], "once, and no yawn")
	assert_eq(hosts.ids(), NONE, "the host's own chest is dry")


func test_a_thirsty_guest_hears_it_from_what_the_host_sends() -> void:
	var host := net.add_host()
	var guest := await net.join()
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(guest)
	var readers: Array[AlarmSounds] = [AlarmSounds.new(), AlarmSounds.new()]
	for alarms: AlarmSounds in readers:
		alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	var hosts: Ear = _listen(readers[0], host, ALARMS.settle_s)
	var guests: Ear = _listen(readers[1], guest, ALARMS.settle_s)
	host.body(id).meters.thirst = 20.0
	host.body(id).meters.hunger = 20.0
	await _soon(func() -> bool: return net.own_body(guest).meters.thirst <= 20.0 and net.own_body(guest).meters.hunger <= 20.0, "the guest's own bars")
	for i: int in 10:
		_live(readers[0], 0.5)
		_live(readers[1], 0.5)
	assert_eq(guests.ids(), [ALARMS.thirst_id, ALARMS.hunger_id] as Array[StringName], "one after the other")
	assert_eq(hosts.ids(), NONE)
