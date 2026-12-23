extends GutTest
## con-el-oido-puesto over ENet on localhost (NetHarness), a host and a guest, each listening for its own player in the
## engine's own frames: who hears what comes from what really goes over the line. An animal the guest feeds is heard eaten
## by the guest alone, and snores for both; the guest's weapon breaks once; a boss comes in for whoever meets it; the
## guest's things fall in the sea softer for the host, and the raft at its last for both; a friend swims; and the guest's
## own line is heard cut one way, and both. Sound only.

const PROMPT_SCENE: PackedScene = preload("res://scenes/ui/interact_prompt.tscn")
const STRIP_SCENE: PackedScene = preload("res://scenes/ui/inventory_strip.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const BEASTS: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const T := DataEnums.Terrain
const HOST: int = CoopSession.HOST_ID
const TIMEOUT_S: float = 6.0
const PRESS_FRAMES: int = 8
const CRAB: StringName = &"crab_cooked"
const BLADE: StringName = &"machete"
const HOME: Vector2 = Vector2(72.0, 72.0)
const TILE: float = 16.0


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db].
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db])

	func play_sfx_at(id: StringName, db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func count(id: StringName) -> int:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id).size()

	func db(id: StringName) -> float:
		for shot: Array in shots:
			if shot[0] == id:
				return shot[1]
		return -INF


var net: NetHarness
var host: CoopSession
var guest: CoopSession
var guest_id: int = 0
var on_host: PlayerBody
var mine: PlayerBody
var host_ear: Ear
var guest_ear: Ear
var guest_hands: HandSounds
# Freed before the sessions they read.
var listeners: Array[Node] = []


func before_each() -> void:
	NetManager.start_solo()
	net = NetHarness.new(self)
	listeners.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	net.teardown()
	WeatherManager.stop()
	NetManager.leave()


# A beach with deep water from the thirtieth column on.
func _shore(session: CoopSession) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = T.BEACH
	grid.fill_rect(Rect2i(30, -20, 40, 60), T.DEEP)
	session.terrain = grid


func _pair() -> bool:
	host = net.add_host(_shore)
	guest = await net.join(_shore)
	assert_not_null(guest)
	if guest == null or not await net.settle():
		return false
	net.silence_input()
	guest_id = net.peer_id(guest)
	on_host = host.body(guest_id)
	mine = guest.body(guest_id)
	_stand(guest_id, HOME)
	_stand(HOST, HOME + Vector2(0.0, 4.0 * TILE))
	host_ear = _listen(host, HOST)
	guest_ear = _listen(guest, guest_id)
	await wait_seconds(maxf(maxf(COMPANY.settle_s, ALARMS.settle_s), HANDS.settle_s) + 0.3)
	_hush()
	return true


# `peer`'s player stands at `at` on both screens.
func _stand(peer: int, at: Vector2) -> void:
	for session: CoopSession in [host, guest]:
		session.body(peer).position = at
		session.body(peer).net.landed(at)


# All that `peer`'s own player hears in `session`.
func _listen(session: CoopSession, peer: int) -> Ear:
	var ear := Ear.new()
	add_child(ear)
	var prompt := PROMPT_SCENE.instantiate() as InteractPrompt
	add_child(prompt)
	prompt.bind(session.body(peer), session)
	# Its buttons are the test's to press.
	var strip := STRIP_SCENE.instantiate() as InventoryStrip
	add_child(strip)
	strip.set_process(false)
	var hands := HandSounds.new()
	guest_hands = hands if session == guest else guest_hands
	var alarms := AlarmSounds.new()
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	for node: Node in [hands, CompanySounds.new(), alarms, SeaSigns.new(), SeaSounds.new()]:
		(node.get(&"out") as CueOut).audio = ear
		add_child(node)
		listeners.append(node)
		if node == hands:
			hands.bind(session, peer, prompt, strip)
		else:
			node.call(&"bind", session, peer)
	var beasts := CreatureSounds.new()
	beasts.audio = ear
	add_child(beasts)
	listeners.append(beasts)
	beasts.bind(session, peer)
	listeners.append_array([prompt, strip, ear])
	return ear


func _hush() -> void:
	host_ear.shots.clear()
	guest_ear.shots.clear()


func _soon(what: Callable, why: String) -> bool:
	var ok: bool = await wait_until(what, TIMEOUT_S)
	assert_true(ok, why)
	return ok


func _drawn_frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame
		await get_tree().process_frame


# The guest presses the button, in the engine's own frames.
func _press() -> void:
	await _drawn_frames(PRESS_FRAMES)
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await _drawn_frames(PRESS_FRAMES)
	mine.intent = MoveIntent.create()
	await _drawn_frames(PRESS_FRAMES)


# `count` of `id` in the guest's hand, on both screens.
func _hold(id: StringName, count: int, uses: int = -1) -> void:
	for slot: InventorySlot in on_host.inventory.slots:
		slot.clear()
	on_host.inventory.add(id, count, uses)
	await _soon(func() -> bool: return mine.inventory.count_id(id) == count, "the guest has it")
	mine.held_slot = 0
	guest.hold_slot(0)
	await _soon(func() -> bool: return on_host.held_slot == 0, "in the hand")


# A creature of the host's, held still, `away` from the guest's player, and the guest's copy of it.
func _creature(id: StringName, away: Vector2) -> Array[Creature]:
	var made := host.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, on_host.position + away)
	made.set_physics_process(false)
	var there := func() -> bool: return guest.entities.get_node_or_null(NodePath(made.name)) != null
	if not await _soon(there, "%s on both screens" % id):
		return []
	await wait_seconds(0.3)
	return [made, guest.entities.get_node(NodePath(made.name)) as Creature]


func test_the_guest_hears_the_animal_it_feeds_and_both_hear_it_snore() -> void:
	if not await _pair():
		return
	var croc := await _creature(&"el_viejo", Vector2(TILE, 0.0))
	if croc.is_empty():
		return
	await _hold(CRAB, 2)
	_hush()
	await _press()
	await _soon(func() -> bool: return mine.inventory.count_id(CRAB) == 1, "he took it")
	await wait_seconds(0.4)
	assert_eq(guest_ear.count(&"munch"), 1, "whoever hands it over")
	assert_eq(host_ear.count(&"munch"), 0, "nobody shows the others a hand-over")
	croc[0].sleep_for(30.0)
	await _soon(func() -> bool: return croc[1].asleep, "asleep on both screens")
	await wait_seconds(BEASTS.asleep_after_s + 0.6)
	assert_eq(guest_ear.count(&"snore"), 1)
	assert_eq(host_ear.count(&"snore"), 1)


func test_the_guest_hears_nothing_eaten_when_the_host_says_no() -> void:
	if not await _pair():
		return
	var croc := await _creature(&"el_viejo", Vector2(TILE, 0.0))
	if croc.is_empty():
		return
	await _hold(CRAB, 2)
	(croc[0].brain as NestGuard).drive_off(croc[0], on_host.global_position)
	_hush()
	await _press()
	await wait_seconds(HANDS.fed_within_s)
	assert_eq(mine.inventory.count_id(CRAB), 2)
	assert_eq(guest_ear.count(&"munch"), 0)
	# With time to spare, for the machine that runs this may be slow.
	guest_hands.tuning = HANDS.duplicate() as HandSoundTuning
	guest_hands.tuning.fed_within_s = TIMEOUT_S
	await _press()
	guest_hands.strip.set_down_sent.emit(0)
	on_host.inventory.remove_id(CRAB, 1)
	await _soon(func() -> bool: return mine.inventory.count_id(CRAB) == 1, "set down at once")
	await wait_seconds(0.2)
	assert_eq(guest_ear.count(&"munch"), 0, "nobody ate that one")


func test_the_guests_weapon_breaks_once_and_for_the_guest_alone() -> void:
	if not await _pair():
		return
	var croc := await _creature(&"el_viejo", Vector2(1.2 * TILE, 0.0))
	if croc.is_empty():
		return
	await _hold(BLADE, 1, 1)
	_hush()
	guest.attack()
	await _soon(func() -> bool: return mine.inventory.count_id(BLADE) == 0, "its last use")
	await wait_seconds(0.6)
	assert_eq(guest_ear.count(&"tool_break"), 1)
	assert_eq(host_ear.count(&"tool_break"), 0)
	# The machete is heard on the crocodile no later than it breaks.
	var order: Array = guest_ear.shots.map(func(shot: Array) -> StringName: return shot[0])
	assert_true(order.has(croc[1].data.hurt_sound_id), "%s" % [order])


# With both peers in one tree a bar finds the same player for both: the test says for whom it is up.
func _bar(boss: Creature, up: bool) -> void:
	var bar := boss.get_node(NodePath(String(BossBar.NODE_NAME))) as BossBar
	bar.set_process(false)
	bar.shown = up


func test_a_boss_comes_in_for_whoever_meets_it() -> void:
	if not await _pair():
		return
	var tiger := await _creature(&"el_tigre", Vector2(10.0 * TILE, 0.0))
	if tiger.is_empty():
		return
	_bar(tiger[0], false)
	_bar(tiger[1], false)
	await wait_seconds(0.2)
	_hush()
	_bar(tiger[1], true)
	await wait_seconds(0.4)
	assert_eq([guest_ear.count(&"boss_sting"), host_ear.count(&"boss_sting")], [1, 0], "the guest has met it")
	tiger[0].health_left = tiger[0].data.health * 0.4
	await _soon(func() -> bool: return guest_ear.count(&"boss_rage") == 1, "the host's word of its health turns it")
	for up: bool in [false, true]:
		_bar(tiger[1], up)
		await wait_seconds(0.4)
	assert_eq([guest_ear.count(&"boss_sting"), guest_ear.count(&"boss_rage")], [1, 1], "out and in again is no second entrance")
	_bar(tiger[0], true)
	await wait_seconds(0.4)
	assert_eq([host_ear.count(&"boss_sting"), host_ear.count(&"boss_rage")], [1, 0], "the host meets it furious already")


func test_the_guests_things_go_over_the_side_and_the_raft_is_at_its_last() -> void:
	if not await _pair():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var peers: Array[int] = [HOST, guest_id]
	var rides: Array[Crossing] = []
	for session: CoopSession in [host, guest]:
		rides.append(Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))
	await _soon(func() -> bool: return rides[1].plan != null and Crossing.ridden_by(guest, guest_id) == rides[1], "both ride")
	await wait_seconds(0.5)
	_hush()
	on_host.inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
	await _soon(func() -> bool: return guest_ear.count(SEA.plop_id) == 1 and host_ear.count(SEA.plop_id) == 1, "both hear it go in")
	assert_almost_eq(guest_ear.db(SEA.plop_id), 0.0, 0.5, "the guest's own")
	assert_lt(host_ear.db(SEA.plop_id), guest_ear.db(SEA.plop_id) + SEA.mate_db * 0.5, "a friend's is softer")
	await wait_seconds(1.5)
	assert_eq([guest_ear.count(SEA.plop_id), host_ear.count(SEA.plop_id)], [1, 1])
	var vessel: VesselIntegrity = rides[0].vessel_of(HOST)
	vessel.hit(vessel.value - vessel.maximum * 0.2)
	await _soon(func() -> bool: return guest_ear.count(SEA.weak_id) == 1 and host_ear.count(SEA.weak_id) == 1, "she is on her last planks for both")
	await wait_seconds(1.5)
	assert_eq([guest_ear.count(SEA.weak_id), host_ear.count(SEA.weak_id)], [1, 1])


func test_the_guest_hears_the_host_swim() -> void:
	if not await _pair():
		return
	var water := Vector2(34.0 * TILE, 72.0)
	_stand(HOST, water)
	_stand(guest_id, water + Vector2(0.0, 2.0 * TILE))
	var swimmer: PlayerBody = guest.body(HOST)
	await _soon(func() -> bool: return swimmer.position.distance_to(water) < TILE, "there")
	await wait_seconds(0.3)
	_hush()
	await wait_seconds(0.6)
	var strokes: StringName = (load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning).water_cue_id
	assert_eq(guest_ear.count(strokes), 0, "whoever floats is not heard")
	host.body(HOST).intent = MoveIntent.create(Vector2.RIGHT)
	await _soon(func() -> bool: return swimmer.movement_state == MovementStep.Move.SWIM, "the guest sees them swim")
	await wait_seconds(1.8)
	host.body(HOST).intent = MoveIntent.new()
	assert_between(guest_ear.count(strokes), 1, 6)
	assert_eq(host_ear.count(strokes), 0, "one's own strokes are not this listener's")


func test_the_guest_hears_its_own_line_cut_one_way_and_then_both() -> void:
	if not await _pair():
		return
	var sends: Callable = mine.net._send
	mine.net._send = func(_intents: Array[PendingIntent]) -> void: pass
	await _soon(func() -> bool: return mine.net.is_cut_off(), "nothing gets there")
	assert_false(mine.net.waits_for_host(), "though the host is heard")
	await _soon(func() -> bool: return guest_ear.count(&"signal_gone") == 1, "the row is up, and heard")
	mine.net._send = sends
	await _soon(func() -> bool: return guest_ear.count(&"signal_back") == 1, "and it is back")
	assert_eq(guest_ear.count(&"signal_gone"), 1)
	_hush()
	var sync := mine.get_node(^"StateSync") as MultiplayerSynchronizer
	sync.synchronized.disconnect(mine.net.apply_host_state)
	await _soon(func() -> bool: return mine.net.waits_for_host(), "nothing comes from there")
	await _soon(func() -> bool: return guest_ear.count(&"signal_gone") == 1, "heard as before")
	assert_eq(host_ear.count(&"signal_gone"), 0, "the host's own line is never cut")


func test_the_host_with_nobody_joined_hears_none_of_it() -> void:
	host = net.add_host(_shore)
	net.silence_input()
	host_ear = _listen(host, HOST)
	await wait_seconds(2.0)
	for id: StringName in [&"signal_gone", &"signal_back", &"munch", &"tool_break", &"snore", &"boss_sting"]:
		assert_eq(host_ear.count(id), 0, String(id))
