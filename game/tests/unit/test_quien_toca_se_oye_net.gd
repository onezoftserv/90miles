extends GutTest
## quien-toca-se-oye (audio "Whoever cannot come in is heard to knock", "What a friend puts in a build is heard", "A heavy
## find goes in with its weight", "Whoever sleeps is heard") over ENet on localhost, a host and a guest: the host hears the
## knock and whoever knocked hears a no; what either puts in the raft's job is heard once by each, as their own or as a
## friend's; whoever comes later hears nothing of it; what a boatman takes is heard by both; and only the one with an eye
## open is quiet. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const RAFT_CELL: Vector2i = Vector2i(10, 6)
const MOTOR: StringName = &"wreck_motor"
const YOYO: StringName = &"yoyo"
const HOST: int = CoopSession.HOST_ID
const S := RestKeeper.State
const TIMEOUT_S: float = 6.0
const STEP_S: float = 0.1
## Longer than a guest waits to know whose it was, and than any second pat would take.
const AFTER_S: float = 0.8


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var ids: Array[StringName] = []
	## By sound: how much softer the last one was asked for.
	var db_of: Dictionary[StringName, float] = {}

	func has_loop(_id: StringName) -> bool:
		return false

	func play_ui(id: StringName, _pitch: float = 1.0) -> void:
		ids.append(id)

	func play_sfx(id: StringName, _db: float = 0.0) -> void:
		ids.append(id)

	func play_sfx_at(id: StringName, db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		ids.append(id)
		db_of[id] = db

	# What a build says, of what was heard since the last look.
	func fed() -> Array[StringName]:
		var list: Array[StringName] = ids.filter(func(id: StringName) -> bool: return id == HANDS.set_down_id or id == HANDS.drop_id)
		ids.clear()
		return list


var settings_path: String = UserTmp.path("test_quien_toca_se_oye_net.cfg")
var net: NetHarness = null
var listeners: Array[Node] = []
var _shell: GameShell = null
# The other end of the door: a guest that is only a socket, or a host that is.
var _guest: SceneMultiplayer = null
var _branch: Node = null
var _host_api: SceneMultiplayer = null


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
	if _guest != null:
		_guest.multiplayer_peer = null
		_guest = null
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()
	NetManager.leave()
	if _host_api != null:
		_host_api.multiplayer_peer.close()
		_host_api.multiplayer_peer = null
		get_tree().set_multiplayer(null, _branch.get_path())
		_host_api = null
	if is_instance_valid(_branch):
		_branch.free()
	WeatherManager.stop()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _soon(what: Callable, why: String) -> bool:
	var ok: bool = await wait_until(what, TIMEOUT_S)
	assert_true(ok, why)
	return ok


# --- the lobby's door -----------------------------------------------------------------------------

func _shell_heard() -> Ear:
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = settings_path
	_shell.port = 0
	add_child(_shell)
	var ear := Ear.new()
	add_child(ear)
	listeners.append(ear)
	_shell.menu_sounds.audio = ear
	return ear


# Another game comes to this one's door and says `hello`.
func _knock(hello: PackedByteArray) -> void:
	_guest = SceneMultiplayer.new()
	_guest.auth_callback = func(_peer_id: int, _data: PackedByteArray) -> void: pass
	_guest.peer_authenticating.connect(func(peer_id: int) -> void: _guest.send_auth(peer_id, hello))
	_guest.multiplayer_peer = NetPeers.create_client("127.0.0.1", NetManager.host_info().port)


func test_the_host_hears_another_version_at_the_door() -> void:
	var ear := _shell_heard()
	(_shell.screen as TitleScreen).host_requested.emit()
	await wait_process_frames(2)
	assert_false(ear.ids.has(&"tun_tun"), "nobody has come")
	var turned: Array[NetFailure.Reason] = []
	var count: Callable = func(reason: NetFailure.Reason, _who: String) -> void: turned.append(reason)
	NetManager.turned_away.connect(count)
	for attempt: int in 2:
		_knock(NetVersion.hello("9.9.850", "otro", []))
		await _soon(func() -> bool:
			_guest.poll()
			return turned.size() > attempt, "the host turns them away")
		_guest.multiplayer_peer.close()
	NetManager.turned_away.disconnect(count)
	await wait_process_frames(2)
	assert_eq(turned, [NetFailure.Reason.VERSION_DIFFERS, NetFailure.Reason.VERSION_DIFFERS] as Array[NetFailure.Reason])
	assert_eq(ear.ids.count(&"tun_tun"), 1, "they tried again at once: one knock")


# A host that is only a socket, and says `hello` to whoever comes.
func _socket_host(hello: PackedByteArray) -> int:
	_branch = Node.new()
	add_child(_branch)
	_host_api = SceneMultiplayer.new()
	_host_api.server_relay = false
	get_tree().set_multiplayer(_host_api, _branch.get_path())
	_host_api.auth_timeout = 0.0
	_host_api.auth_callback = func(_peer_id: int, _data: PackedByteArray) -> void: pass
	_host_api.peer_authenticating.connect(func(peer_id: int) -> void: _host_api.send_auth(peer_id, hello))
	_host_api.multiplayer_peer = NetPeers.create_server(0)
	return NetPeers.bound_port(_host_api.multiplayer_peer)


func test_whoever_knocks_with_another_version_hears_a_no() -> void:
	var ear := _shell_heard()
	_shell.show_join()
	await wait_process_frames(2)
	ear.ids.clear()
	var join := _shell.screen as JoinScreen
	join.address_field.text = "127.0.0.1:%d" % _socket_host(NetVersion.hello("9.9", "x"))
	join.connect_button.pressed.emit()
	await _soon(func() -> bool: return ear.ids.has(&"refuse"), "somebody answered, and said no")
	await wait_process_frames(3)
	assert_eq(ear.ids.count(&"refuse"), 1)
	assert_false(ear.ids.has(&"no_answer"), "nobody is out")
	assert_false(ear.ids.has(&"tun_tun"), "the knock is for the host")


# --- the raft and what goes in her ------------------------------------------------------------------

# Every peer: the spawn points, a worn raft lying at the same path as an island beaches one, and its heavy finds.
func _by_the_raft(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = SandbarIsland.RAFT_NAME
	raft.position = IslandLayout.cell_center(RAFT_CELL)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	raft.integrity = 40.0
	var keeper := HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper.setup(session, null, 0, false)


func _raft(session: CoopSession) -> Raft:
	return session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft


func _has_job(session: CoopSession) -> bool:
	var raft := _raft(session)
	return raft != null and raft.job != null and not raft.job.is_queued_for_deletion()


# How many units `session`'s copy of the job shows.
func _in_the_job(session: CoopSession) -> int:
	var units: int = 0
	if _has_job(session):
		for id: StringName in _raft(session).job.deposited:
			units += _raft(session).job.deposited[id]
	return units


# `reader` listens in `session` for its own peer, in the engine's own frames.
func _listen(reader: Node, session: CoopSession) -> Ear:
	var ear := Ear.new()
	add_child(ear)
	listeners.append(ear)
	(reader.get(&"out") as CueOut).audio = ear
	add_child(reader)
	listeners.push_front(reader)
	reader.call(&"bind", session, session.multiplayer.get_unique_id())
	return ear


# A host and a guest at the raft's work point, each with a listener that has settled: [host, guest, host's ear, guest's].
func _two_at_the_raft() -> Array:
	net = NetHarness.new(self)
	var host := net.add_host(_by_the_raft)
	var guest := await net.join(_by_the_raft)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	HeavyLoads.of(host).set_physics_process(false)
	for session: CoopSession in [host, guest]:
		for peer: int in [HOST, net.peer_id(guest)]:
			session.body(peer).global_position = _raft(host).work_point.global_position
	var ears: Array[Ear] = [_listen(HandSounds.new(), host), _listen(HandSounds.new(), guest)]
	await wait_seconds(HANDS.settle_s + 0.3)
	return [host, guest, ears[0], ears[1]]


func _open(host: CoopSession, guest: CoopSession, recipe: StringName) -> void:
	assert_true(host.craft_for(HOST, recipe, host.get_path_to(_raft(host))), "the host opens the job")
	await _soon(_has_job.bind(guest), "the guest has the job too")


func test_what_either_puts_in_each_hears_once() -> void:
	var all: Array = await _two_at_the_raft()
	var host: CoopSession = all[0]
	var guest: CoopSession = all[1]
	var hosts: Ear = all[2]
	var guests: Ear = all[3]
	await _open(host, guest, &"raft_mend")
	await wait_seconds(AFTER_S)
	assert_eq([hosts.fed(), guests.fed()], [[], []], "an empty job is no sound")
	# The guest's own hands, by a press that the host answers.
	host.body(net.peer_id(guest)).inventory.add(&"rope", 1)
	guest.deposit(guest.get_path_to(_raft(guest).job))
	await _soon(func() -> bool: return _in_the_job(guest) == 1, "the rope on the guest's screen")
	await wait_seconds(AFTER_S)
	assert_eq(guests.fed(), [HANDS.set_down_id] as Array[StringName], "their own, once")
	assert_almost_eq(guests.db_of[HANDS.set_down_id], 0.0, 0.01)
	assert_eq(hosts.fed(), [HANDS.set_down_id] as Array[StringName], "a friend's, once")
	assert_almost_eq(hosts.db_of[HANDS.set_down_id], HANDS.mate_db, 0.01, "and softer")
	# And the host's.
	host.body(HOST).inventory.add(&"driftwood", 1)
	host.deposit_for(HOST, host.get_path_to(_raft(host).job))
	await _soon(func() -> bool: return _in_the_job(guest) == 2, "the log on the guest's screen")
	await wait_seconds(AFTER_S)
	assert_eq(hosts.fed(), [HANDS.set_down_id] as Array[StringName])
	assert_almost_eq(hosts.db_of[HANDS.set_down_id], 0.0, 0.01, "their own")
	assert_eq(guests.fed(), [HANDS.set_down_id] as Array[StringName])
	assert_almost_eq(guests.db_of[HANDS.set_down_id], HANDS.mate_db, 0.01, "a friend's")


# The job comes to the guest first, and then what the host opened it with.
func test_a_job_opened_with_the_wood_in_hand_is_heard_by_the_other() -> void:
	var all: Array = await _two_at_the_raft()
	var host: CoopSession = all[0]
	var guest: CoopSession = all[1]
	host.body(HOST).inventory.add(&"driftwood", 1)
	host.body(HOST).inventory.add(&"rope", 1)
	await _open(host, guest, &"raft_mend")
	await _soon(func() -> bool: return _in_the_job(guest) == 2, "and all of it in")
	await wait_seconds(AFTER_S)
	for ear: Ear in [all[2], all[3]]:
		assert_eq(ear.fed(), [HANDS.set_down_id] as Array[StringName])


# A motor by the raft: in the hands of whoever has `carrier`'s peer number (1: the host, 2: the guest), or lying there and
# (0) put in by a press of the guest's that brings rope as well. Each hears it fall, once, and no pat.
func _a_motor_goes_in(carrier: int) -> void:
	var all: Array = await _two_at_the_raft()
	var host: CoopSession = all[0]
	var guest: CoopSession = all[1]
	var keeper := HeavyLoads.of(host)
	var me: int = net.peer_id(guest)
	await _open(host, guest, &"raft_fuera_borda")
	var motor := keeper.lay(MOTOR, _raft(host).work_point.global_position + Vector2(8.0, 0.0))
	await _soon(func() -> bool: return HeavyLoads.of(guest).loads.size() == 1, "the motor on the guest's screen")
	var theirs: HeavyLoad = HeavyLoads.of(guest).loads[0]
	if carrier > 0:
		assert_true(keeper.take(motor, host.body(HOST if carrier == 1 else me)))
		await _soon(func() -> bool: return not theirs.carriers.is_empty(), "in their hands")
	await wait_seconds(0.4)
	for ear: Ear in [all[2], all[3]]:
		ear.ids.clear()
	if carrier > 0:
		keeper._deliver(motor)
	else:
		host.body(me).inventory.add(&"rope", 2)
		guest.deposit(guest.get_path_to(_raft(guest).job))
	await _soon(func() -> bool: return theirs.consumed and _in_the_job(guest) > 0, "it is in, on the guest's screen")
	await wait_seconds(AFTER_S)
	assert_eq((all[2] as Ear).fed(), [HANDS.drop_id] as Array[StringName], "on the host")
	assert_eq((all[3] as Ear).fed(), [HANDS.drop_id] as Array[StringName], "on the guest")


func test_a_motor_the_host_brings_falls_once_for_each() -> void:
	await _a_motor_goes_in(1)


func test_a_motor_the_guest_brings_falls_once_for_each() -> void:
	await _a_motor_goes_in(2)


func test_a_motor_the_guest_pushes_in_with_the_rope_falls_once_for_each() -> void:
	await _a_motor_goes_in(0)


func test_whoever_comes_later_hears_nothing_of_what_was_in() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_by_the_raft)
	var at: Vector2 = _raft(host).work_point.global_position
	host.body(HOST).global_position = at
	host.body(HOST).inventory.add(&"rope", 1)
	assert_true(host.craft_for(HOST, &"raft_mend", host.get_path_to(_raft(host))))
	assert_eq(_in_the_job(host), 1)
	var guest := net.add_client(_by_the_raft)
	assert_true(await net.wait_connected(guest))
	# Bound as early as a screen binds it: before the host's first word of anything.
	var ear := _listen(HandSounds.new(), guest)
	await _soon(func() -> bool: return _in_the_job(guest) == 1, "the guest reads what is in it")
	net.silence_input()
	var me: int = net.peer_id(guest)
	await _soon(func() -> bool: return guest.body(me) != null, "and stands on the beach")
	host.body(me).global_position = at
	guest.body(me).global_position = at
	await wait_seconds(HANDS.settle_s + AFTER_S)
	assert_eq(ear.fed(), [] as Array[StringName], "that was before their time")
	host.body(HOST).inventory.add(&"driftwood", 1)
	host.deposit_for(HOST, host.get_path_to(_raft(host).job))
	await _soon(func() -> bool: return _in_the_job(guest) == 2, "the log on the guest's screen")
	await wait_seconds(AFTER_S)
	assert_eq(ear.fed(), [HANDS.set_down_id] as Array[StringName], "this one is news")


# Every peer: the spawn points and the site the raft is built on, at the same path.
func _by_the_site(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var site := SITE_SCENE.instantiate() as BuildSite
	site.name = SandbarIsland.RAFT_SITE_NAME
	site.recipe = GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	site.party_scaled = true
	site.synced = true
	site.position = IslandLayout.cell_center(RAFT_CELL)
	session.add_child(site)


# The site asks for each player's share, and a guest's copy shows no more than it asks for: a friend who leaves and comes
# back makes it shrink and grow, and nobody put that in.
func test_a_share_that_changes_is_nobodys_wood() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_by_the_site)
	var guest := await net.join(_by_the_site)
	assert_not_null(guest)
	net.silence_input()
	var where := NodePath(SandbarIsland.RAFT_SITE_NAME)
	var site := host.get_node(where) as BuildSite
	var copy := guest.get_node(where) as BuildSite
	var me: int = net.peer_id(guest)
	for session: CoopSession in [host, guest]:
		for peer: int in [HOST, me]:
			session.body(peer).global_position = site.global_position
	site.set_party(3)
	var wood: int = site.recipe.inputs[&"driftwood"]
	await _soon(func() -> bool: return copy.party == 3 and copy.holds_state(), "three to build it")
	var ear := _listen(HandSounds.new(), guest)
	await wait_seconds(0.3)
	host.body(HOST).inventory.add(&"driftwood", wood)
	assert_eq(site.feed(host.body(HOST)), wood)
	await _soon(func() -> bool: return copy.deposited.get(&"driftwood", 0) == wood, "all the wood on the guest's screen")
	await wait_seconds(AFTER_S)
	assert_eq(ear.fed(), [HANDS.set_down_id] as Array[StringName], "a friend's")
	for players: int in [1, 3]:
		site.set_party(players)
		await _soon(func() -> bool: return copy.party == players and copy.deposited[&"driftwood"] == mini(wood, copy.recipe.inputs[&"driftwood"]), "%d to build it" % players)
		await wait_seconds(AFTER_S)
	assert_eq(copy.deposited[&"driftwood"], wood, "as much as before")
	assert_eq(ear.fed(), [] as Array[StringName], "and nobody put it in")


# --- a boatman's motor -----------------------------------------------------------------------------

# Every peer: an island with its people, and the way to the next.
func _with_people(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


# The host says that the motor is used up, and then that Yoyo has it. A guest is told both in that order.
func test_a_motor_yoyo_takes_out_of_a_guests_hands_is_heard_by_each() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_with_people)
	host.world_state["run_seed"] = 7
	var travel := host.get_node("Travel") as IslandTravel
	for island: StringName in [&"coast_cay", &"reef_traps", &"reef_traps"]:
		travel.travel(island)
	await wait_process_frames(2)
	var yoyo: NpcBody = NpcKeeper.of(host).body_of(YOYO)
	assert_not_null(yoyo, "he waits on the second reef")
	var guest := await net.join(_with_people)
	assert_not_null(guest)
	await _soon(func() -> bool: return NpcKeeper.of(guest).body_of(YOYO) != null, "the guest sees him")
	net.silence_input()
	var keeper := HeavyLoads.of(host)
	keeper.set_physics_process(false)
	var me: int = net.peer_id(guest)
	for session: CoopSession in [host, guest]:
		for peer: int in [HOST, me]:
			session.body(peer).global_position = yoyo.global_position + Vector2(8.0, 0.0)
	yoyo.interactable.use(host.body(HOST))
	var ears: Array[Ear] = [_listen(HandSounds.new(), host), _listen(HandSounds.new(), guest)]
	var motor := keeper.lay(MOTOR, yoyo.position + Vector2(16.0, 0.0))
	assert_true(keeper.take(motor, host.body(me)))
	var theirs: HeavyLoads = HeavyLoads.of(guest)
	await _soon(func() -> bool: return theirs.loads.size() == keeper.loads.size() and not theirs.loads[-1].carriers.is_empty(), "the motor in the guest's hands")
	await wait_seconds(HANDS.settle_s + 0.3)
	for ear: Ear in ears:
		ear.ids.clear()
	yoyo.interactable.use(host.body(HOST))
	assert_true(motor.consumed)
	await _soon(func() -> bool: return theirs.loads[-1].consumed and NpcKeeper.of(guest).boatmen.given_of(YOYO) == 2, "he has it, on the guest's screen")
	await wait_seconds(AFTER_S)
	assert_eq(ears[0].fed(), [HANDS.drop_id] as Array[StringName], "on the host")
	assert_eq(ears[1].fed(), [HANDS.drop_id] as Array[StringName], "on the guest")


# --- one eye open ------------------------------------------------------------------------------------

func _by_the_fire(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.setup(session)


func _keeper(session: CoopSession) -> RestKeeper:
	return session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


# How many snores `reader` gives in the next `seconds`, stepped at once.
func _snores(reader: CompanySounds, ear: Ear, seconds: float) -> int:
	ear.ids.clear()
	for i: int in roundi(seconds / STEP_S):
		reader.step(STEP_S)
	return ear.ids.count(COMPANY.snore_id)


func test_only_the_one_with_an_eye_open_does_not_hear_the_snore() -> void:
	var fire := Node2D.new()
	add_child_autofree(fire)
	fire.global_position = SPAWNS[0]
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	net = NetHarness.new(self)
	var host := net.add_host(_by_the_fire)
	var guest := await net.join(_by_the_fire)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	var readers: Array[CompanySounds] = [CompanySounds.new(), CompanySounds.new()]
	var ears: Array[Ear] = [_listen(readers[0], host), _listen(readers[1], guest)]
	for reader: CompanySounds in readers:
		reader.set_process(false)
		reader.step(STEP_S)
	var me: int = net.peer_id(guest)
	_keeper(guest).ask_rest()
	await _soon(func() -> bool: return _keeper(guest).waits_for_friends() and host.body(me).rest_state == S.SLEEP, "the guest lies down, the host is up")
	assert_eq(_snores(readers[1], ears[1], 30.0), 0, "their own, with one eye open")
	assert_between(_snores(readers[0], ears[0], 30.0), 3, 6, "the host hears a friend asleep")
	_keeper(host).ask_rest()
	await _soon(func() -> bool: return not _keeper(guest).waits_for_friends() and guest.body(HOST).rest_state == S.SLEEP, "the host lies down too")
	assert_eq(_snores(readers[1], ears[1], 2.0), 1, "the eyes close, and the first one says so")
	assert_gt(_snores(readers[0], ears[0], 30.0), 5, "two of them now")
