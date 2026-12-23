extends GutTest
## al-lado over ENet on localhost (NetHarness): what a guest hears of the host's player is what really comes over the
## line and in the order it comes: a blow, a meal, a fish out of the water, a friend who is dragged and one who gets up
## or is beaten out of sleep; and the host hears a guest's signal go and come back. Nothing is sent for any of it.

const SPAWNS: Array[Vector2] = [Vector2(120.0, 40.0), Vector2(104.0, 40.0), Vector2(88.0, 40.0), Vector2(72.0, 40.0)]
const T := DataEnums.Terrain
const TIMEOUT_S: float = 6.0
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var ids: Array[StringName] = []

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		ids.append(id)


var net: NetHarness
var ear: Ear
# Freed before the sessions they read.
var listeners: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	listeners.clear()
	ear = Ear.new()
	add_child_autofree(ear)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	HandWork.roll = Callable()
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	net.teardown()
	WeatherManager.stop()


# Every body stands on a beach with deep water from the ninth column on.
func _shore(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var terrain := GridTerrain.new()
	terrain.default_terrain = T.BEACH
	for x: int in range(9, 16):
		for y: int in range(-8, 12):
			terrain.set_cell(Vector2i(x, y), T.DEEP)
	session.terrain = terrain
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	keeper.storm_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.setup(session)


func _still(body: PlayerBody, held: bool = false) -> void:
	body.player_input.enabled = false
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, held)


# The host and a guest, who listens unless `host_listens`, long enough in that what happens next is news. Null when
# nobody joined.
func _pair(host_listens: bool = false) -> CoopSession:
	var host := net.add_host(_shore)
	var guest := await net.join(_shore)
	assert_not_null(guest)
	if guest == null:
		return null
	_still(host.body(1))
	_still(net.own_body(guest))
	for node: Node in [HandSounds.new(), CompanySounds.new(), AlarmSounds.new()]:
		(node.get(&"out") as CueOut).audio = ear
		add_child(node)
		listeners.append(node)
		node.call(&"bind", host if host_listens else guest, net.peer_id(host if host_listens else guest))
	await wait_seconds(COMPANY.settle_s + 0.3)
	ear.ids.clear()
	return host


func _comes(id: StringName) -> bool:
	return await wait_until(func() -> bool: return ear.ids.has(id), TIMEOUT_S)


func test_a_guest_hears_the_hosts_blow_and_meal_once_each() -> void:
	var host := await _pair()
	if host == null:
		return
	var body := host.body(1)
	body.meters.harm(12.0, DeathCause.OTHER)
	assert_true(await _comes(&"mate_hurt"))
	body.meters.hunger = 40.0
	body.inventory.from_net([])
	body.inventory.add(&"crab_cooked", 1)
	await wait_seconds(0.8)
	ear.ids.clear()
	assert_true(host.use_for(1, 0, 0, 0))
	assert_true(await _comes(&"munch"))
	await wait_seconds(0.6)
	assert_eq(ear.ids, [&"munch"] as Array[StringName])


func test_a_guest_hears_the_hosts_fish_reach_the_hands() -> void:
	var host := await _pair()
	if host == null:
		return
	var body := host.body(1)
	body.inventory.from_net([])
	body.inventory.add(&"fishing_line", 1)
	body.held_slot = 0
	body.global_position = Vector2(136.0, 72.0)
	HandWork.roll = func() -> float: return 0.0
	await wait_seconds(0.5)
	_still(body, true)
	assert_true(await wait_until(func() -> bool: return ear.ids.has(&"fish_landed"), 20.0), "%s" % [ear.ids])
	_still(body)
	await wait_seconds(0.6)
	assert_eq(ear.ids.count(&"fish_landed"), 1)


func test_a_guest_hears_the_host_dragged() -> void:
	var host := await _pair()
	if host == null:
		return
	var guest := host.body(host.peer_ids()[1])
	var body := host.body(1)
	body.meters.harm(500.0, DeathCause.OTHER)
	assert_true(await _comes(&"mate_down"))
	assert_eq(ear.ids.count(&"mate_hurt"), 0, "the fall says it")
	assert_true(body.downed)
	body.drag_handle.use(guest)
	(net.sessions[1] as CoopSession).body(net.peer_id(net.sessions[1])).intent.direction = Vector2.LEFT
	assert_true(await _comes(&"body_drag"))
	await wait_seconds(1.5)
	assert_between(ear.ids.count(&"body_drag"), 2, 6)


## The host's word that somebody is up comes at once, and their health with the next state: a few times over, for how far
## apart they come is chance.
func test_a_guest_hears_who_gets_up_and_not_who_is_beaten_out_of_sleep() -> void:
	var host := await _pair()
	if host == null:
		return
	var rest := host.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	var peers: Array[int] = host.peer_ids()
	var bed := BedData.new()
	for nth: int in 4:
		for peer: int in peers:
			assert_eq(rest.lie_in_bed(peer, bed), RestKeeper.Note.NONE)
		await wait_seconds(0.6)
		ear.ids.clear()
		for peer: int in peers:
			host.body(peer).meters.harm(12.0, DeathCause.OTHER)
		await wait_seconds(0.6)
		assert_eq(rest.state_of(peers[0]) + rest.state_of(peers[1]), 0, "both are up")
		assert_eq(ear.ids, [] as Array[StringName], "nobody got up, and the one blow is the guest's own")
	assert_eq(rest.lie_in_bed(1, bed), RestKeeper.Note.NONE)
	await wait_seconds(0.6)
	ear.ids.clear()
	host.body(1).meters.harm(12.0, DeathCause.OTHER)
	await wait_seconds(0.6)
	assert_eq(ear.ids, [&"mate_hurt"] as Array[StringName])
	assert_eq(rest.lie_in_bed(1, bed), RestKeeper.Note.NONE)
	await wait_seconds(0.6)
	ear.ids.clear()
	rest.wake_for(1, RestKeeper.Note.NONE)
	await wait_seconds(0.6)
	assert_eq(ear.ids, [&"get_up"] as Array[StringName])


func test_the_host_hears_a_guests_signal_go_and_come_back() -> void:
	var host := await _pair(true)
	if host == null:
		return
	var guest: CoopSession = net.sessions[1]
	for quiet: bool in [true, false]:
		guest.set_physics_process(not quiet)
		net.own_body(guest).net.set_physics_process(not quiet)
		assert_true(await _comes(&"signal_gone" if quiet else &"signal_back"))
		await wait_seconds(1.0)
	assert_eq(ear.ids, [&"signal_gone", &"signal_back"] as Array[StringName])
