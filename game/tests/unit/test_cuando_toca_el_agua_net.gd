extends GutTest
## cuando-toca-el-agua over ENet on localhost (NetHarness), a host and a guest, each listening for its own player in the
## engine's own frames, each with its own drawing of everybody: a rider who falls in is heard by both as each sees them
## reach the water; a swell's splash is the swept one's own and softer for the friend; a thing thrown over plops for both
## where it lands; a shark's jaws shut on the guest for both; a wading friend is heard walking; one goes off a cliff, with
## crouch held too; and the flood is told to both before it is there. Sound only.

const PROMPT_SCENE: PackedScene = preload("res://scenes/ui/interact_prompt.tscn")
const STRIP_SCENE: PackedScene = preload("res://scenes/ui/inventory_strip.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const BEASTS: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const PISADAS: PatrolCueTuning = preload("res://resources/patrol_cue_tuning.tres")
const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const T := DataEnums.Terrain
const HOST: int = CoopSession.HOST_ID
const TIMEOUT_S: float = 8.0
const TILE: float = 16.0
const HOME: Vector2 = Vector2(72.0, 72.0)


## Stands in for the AudioManager: what was asked for, and in which drawn frame.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db, frame].
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, Engine.get_process_frames()])

	func play_sfx_at(id: StringName, db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, Engine.get_process_frames()])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func of(id: StringName) -> Array[Array]:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id)

	func count(id: StringName) -> int:
		return of(id).size()

	func db(id: StringName) -> float:
		return float(of(id)[0][1]) if count(id) > 0 else -INF

	func frame(id: StringName) -> int:
		return int(of(id)[0][2]) if count(id) > 0 else -1


var net: NetHarness
var host: CoopSession
var guest: CoopSession
var guest_id: int = 0
var on_host: PlayerBody
var mine: PlayerBody
var host_ear: Ear
var guest_ear: Ear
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


# A beach, the shallows from the tenth column on, and far to the east a cliff over deep water.
func _shore(session: CoopSession) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = T.BEACH
	grid.fill_rect(Rect2i(10, -20, 10, 60), T.SHALLOWS)
	grid.fill_rect(Rect2i(30, -20, 6, 60), T.CLIFF)
	grid.fill_rect(Rect2i(36, -20, 40, 60), T.DEEP)
	session.terrain = grid


# The sandbar and its tide, in the small hours of low water, the same on both screens.
func _sandbar(session: CoopSession) -> void:
	var built := IslandLayout.build(SANDBAR)
	session.terrain = built.terrain
	session.climate.time_of_day_s = 100.0
	TideKeeper.furnish(session, built, SANDBAR, 0)


func _pair(ground: Callable = _shore) -> bool:
	host = net.add_host(ground)
	guest = await net.join(ground)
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
	await wait_seconds(maxf(COMPANY.settle_s, HANDS.settle_s) + 0.3)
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
	var strip := STRIP_SCENE.instantiate() as InventoryStrip
	add_child(strip)
	strip.set_process(false)
	var hands := HandSounds.new()
	for node: Node in [hands, CompanySounds.new(), SeaSigns.new(), SeaSounds.new()]:
		(node.get(&"out") as CueOut).audio = ear
		add_child(node)
		listeners.append(node)
		if node == hands:
			hands.bind(session, peer, prompt, strip)
		else:
			node.call(&"bind", session, peer)
	for node: Node in [CreatureSounds.new(), WorldSounds.new(), PatrolCues.new()]:
		node.set(&"audio", ear)
		add_child(node)
		listeners.append(node)
		node.call(&"bind", session, peer)
	listeners.append_array([prompt, strip, ear])
	return ear


func _hush() -> void:
	host_ear.shots.clear()
	guest_ear.shots.clear()


func _soon(what: Callable, why: String) -> bool:
	var ok: bool = await wait_until(what, TIMEOUT_S)
	assert_true(ok, why)
	return ok


# Both ride one raft, and nothing waits on the way but a beat of `kind`, `in_s` seconds from now.
func _ride(kind: int = -1, in_s: float = 0.0) -> Array[Crossing]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var peers: Array[int] = [HOST, guest_id]
	var rides: Array[Crossing] = []
	for session: CoopSession in [host, guest]:
		rides.append(Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))
	await _soon(func() -> bool: return rides[1].plan != null and Crossing.ridden_by(guest, guest_id) == rides[1], "both ride")
	var at_s: float = rides[0].elapsed_s + in_s
	for crossing: Crossing in rides:
		var beats: Array[RefCounted] = []
		if kind >= 0:
			beats.append(CrossingBeat.create(at_s, kind as CrossingBeat.Kind, 0, CrossingBeat.Side.EAST))
		crossing.plan = CrossingPlan.create(600.0, beats)
	await wait_seconds(0.6)
	_hush()
	return rides


# The drawn frames in which `body` is seen to go through the water.
func _plunges_of(body: PlayerBody) -> Array[int]:
	var seen: Array[int] = []
	(body.get_node(^"Look") as PlayerLook).water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: seen.append(Engine.get_process_frames()))
	return seen


func test_a_rider_who_falls_in_is_heard_by_each_as_each_sees_it() -> void:
	if not await _pair():
		return
	var rides := await _ride()
	var on_guest := _plunges_of(mine)
	var on_the_host := _plunges_of(on_host)
	rides[0].throw_in(guest_id)
	await _soon(func() -> bool: return guest_ear.count(SEA.fall_id) == 1 and host_ear.count(SEA.fall_id) == 1, "both hear the splash")
	await wait_seconds(1.5)
	assert_eq([guest_ear.count(SEA.fall_id), host_ear.count(SEA.fall_id)], [1, 1])
	assert_eq([on_guest.size(), on_the_host.size()], [1, 1], "drawn on both screens")
	if on_guest.size() == 1 and on_the_host.size() == 1:
		assert_between(guest_ear.frame(SEA.fall_id) - on_guest[0], 0, 1, "in its own picture's frame")
		assert_between(host_ear.frame(SEA.fall_id) - on_the_host[0], 0, 1)
	assert_almost_eq(guest_ear.db(SEA.fall_id), 0.0, 0.5, "the guest's own")
	assert_lt(host_ear.db(SEA.fall_id), SEA.mate_db * 0.5, "a friend's is softer")


func test_a_swell_that_takes_both_is_each_ones_own_splash() -> void:
	if not await _pair():
		return
	var rides := await _ride(CrossingBeat.Kind.SWELL, 4.0)
	var own: Array[Array] = [_plunges_of(host.body(HOST)), _plunges_of(mine)]
	await _soon(func() -> bool: return rides[1].swell.landed.has(0), "it lands on both screens")
	await _soon(func() -> bool: return guest_ear.count(BEASTS.swell_swept_id) == 1 and host_ear.count(BEASTS.swell_swept_id) == 1, "each hears their own")
	await wait_seconds(1.2)
	for index: int in 2:
		var ear: Ear = [host_ear, guest_ear][index]
		assert_eq([ear.count(BEASTS.swell_crash_id), ear.count(BEASTS.swell_swept_id), ear.count(SEA.fall_id)], [1, 1, 1], "the crash, their own splash and their friend's: %s" % [ear.shots])
		assert_gt(ear.frame(BEASTS.swell_swept_id), ear.frame(BEASTS.swell_crash_id), "first the sea, then the body")
		assert_eq(own[index].size(), 1)
		if own[index].size() == 1:
			assert_between(ear.frame(BEASTS.swell_swept_id) - int(own[index][0]), 0, 1, "as they see themselves reach the water")
		assert_lt(ear.db(SEA.fall_id), SEA.mate_db * 0.5)


func test_what_the_guest_throws_over_plops_for_both_once_it_is_in_the_water() -> void:
	if not await _pair():
		return
	var rides := await _ride()
	on_host.inventory.add(&"rope", 1)
	var slot: int = 0
	for index: int in on_host.inventory.slots.size():
		if on_host.inventory.slots[index].item_id == &"rope":
			slot = index
	await _soon(func() -> bool: return mine.inventory.count_id(&"rope") == 1, "the guest has it")
	_hush()
	host.set_down_for(guest_id, slot)
	await _soon(func() -> bool: return rides[1].overboard.adrift.size() == 1, "it floats on both screens")
	assert_eq([guest_ear.count(SEA.plop_id), host_ear.count(SEA.plop_id)], [0, 0], "in the air it makes no noise")
	await _soon(func() -> bool: return guest_ear.count(SEA.plop_id) == 1 and host_ear.count(SEA.plop_id) == 1, "both hear it go in")
	await wait_seconds(1.0)
	assert_eq([guest_ear.count(SEA.plop_id), host_ear.count(SEA.plop_id)], [1, 1])
	assert_gt(guest_ear.db(SEA.plop_id), host_ear.db(SEA.plop_id), "the guest's own is the louder")


func test_a_shark_that_bites_the_guest_sounds_like_one_to_both() -> void:
	if not await _pair():
		return
	var rides := await _ride(CrossingBeat.Kind.SHARK_PASS, 8.5)
	var over_s: float = rides[0].plan.beat_at(0).time_s + 3.0
	rides[0].throw_in(guest_id)
	await _soon(func() -> bool: return rides[1].rider_state(guest_id) == Crossing.Rider.IN_WATER, "in the water")
	on_host.meters.set_status(DataEnums.Status.BLEEDING, true)
	var bitten: Array[int] = [0, 0]
	for index: int in 2:
		CrossingSharks.of(rides[index]).bit.connect(func(_at: Vector2, swimmer: bool) -> void: bitten[index] += int(swimmer))
	var jaws := func() -> bool: return rides[1].elapsed_s > over_s
	assert_true(await wait_until(jaws, 20.0), "the pass goes by")
	assert_eq(bitten, [1, 1] as Array[int], "drawn on both screens to bite somebody")
	for ear: Ear in [host_ear, guest_ear]:
		assert_eq([ear.count(SEA.fin_id), ear.count(SEA.lunge_id), ear.count(SEA.bite_id)], [1, 1, 1], "%s" % [ear.shots])


func test_the_guest_hears_the_host_wade_and_then_go_off_a_cliff() -> void:
	if not await _pair():
		return
	var shore := Vector2(10.6 * TILE, 72.0)
	_stand(HOST, shore)
	_stand(guest_id, shore + Vector2(-2.0 * TILE, 2.0 * TILE))
	var friend: PlayerBody = guest.body(HOST)
	var water: BodyWater = (friend.get_node(^"Look") as PlayerLook).water
	await _soon(func() -> bool: return water.passage.wading(), "the guest sees them stand in it")
	await wait_seconds(0.3)
	_hush()
	host.body(HOST).intent = MoveIntent.create(Vector2.DOWN)
	await _soon(func() -> bool: return guest_ear.count(PISADAS.step_wading_sound_id) >= 2, "one foot and the other")
	host.body(HOST).intent = MoveIntent.new()
	assert_eq([guest_ear.count(PISADAS.water_cue_id), host_ear.count(PISADAS.water_cue_id)], [0, 0], "nobody swims there")
	assert_gt(host_ear.count(PISADAS.step_wading_sound_id), 0, "and hears it themselves")
	assert_gt(host_ear.db(PISADAS.step_wading_sound_id), guest_ear.db(PISADAS.step_wading_sound_id), "louder")
	var edge := Vector2(35.6 * TILE, 72.0)
	_stand(HOST, edge)
	_stand(guest_id, edge + Vector2(-3.0 * TILE, 0.0))
	await wait_seconds(0.5)
	_hush()
	host.body(HOST).intent = MoveIntent.create(Vector2.RIGHT)
	await _soon(func() -> bool: return guest_ear.count(HANDS.fall_in_id) == 1 and host_ear.count(HANDS.fall_in_id) == 1, "over the edge")
	host.body(HOST).intent = MoveIntent.new()
	await wait_seconds(1.5)
	assert_eq([guest_ear.count(HANDS.fall_in_id), host_ear.count(HANDS.fall_in_id)], [1, 1], "%s" % [guest_ear.shots])
	assert_gt(host_ear.db(HANDS.fall_in_id), guest_ear.db(HANDS.fall_in_id))


func test_one_who_goes_over_with_crouch_held_is_one_splash_to_both() -> void:
	if not await _pair():
		return
	var edge := Vector2(35.6 * TILE, 72.0)
	var diver: PlayerBody = host.body(HOST)
	var friend: PlayerBody = guest.body(HOST)
	_stand(HOST, edge)
	_stand(guest_id, edge + Vector2(-3.0 * TILE, 0.0))
	await wait_seconds(0.5)
	_hush()
	diver.intent = MoveIntent.create(Vector2.RIGHT, false, true)
	await _soon(func() -> bool: return diver.movement_state == MovementStep.Move.DIVE and friend.movement_state == MovementStep.Move.DIVE, "under water on both screens")
	await _soon(func() -> bool: return guest_ear.count(HANDS.fall_in_id) == 1 and host_ear.count(HANDS.fall_in_id) == 1, "both hear them go in")
	await wait_seconds(1.2)
	for ear: Ear in [host_ear, guest_ear]:
		assert_eq([ear.count(HANDS.fall_in_id), ear.count(HANDS.dive_id)], [1, 0], "one fall, one sound: %s" % [ear.shots])


func test_the_flood_is_told_to_both_before_it_is_there() -> void:
	if not await _pair(_sandbar):
		return
	var keepers: Array[TideKeeper] = [TideKeeper.of(host), TideKeeper.of(guest)]
	assert_eq([keepers[0].low, keepers[1].low], [true, true])
	var ears: Array[Ear] = [host_ear, guest_ear]
	var sand: Vector2 = IslandLayout.cell_center(WorldSounds.tidal_cells(keepers[0])[0])
	_stand(HOST, sand)
	_stand(guest_id, sand + Vector2(TILE, 0.0))
	var turn_s: float = keepers[0].time_s() + keepers[0].next_turn_in_s()
	# How long before the turn each heard it.
	var left_s: Array[float] = [-1.0, -1.0]
	var now_s: float = turn_s - 9.0
	while now_s < turn_s + 3.0:
		for session: CoopSession in [host, guest]:
			session.climate.time_of_day_s = now_s
		await wait_process_frames(1)
		for index: int in 2:
			if left_s[index] < 0.0 and ears[index].count(&"tide_flood") == 1:
				left_s[index] = turn_s - now_s
		now_s += 0.1
	assert_eq([keepers[0].low, keepers[1].low], [false, false], "it came in on both")
	for index: int in 2:
		assert_eq(ears[index].count(&"tide_flood"), 1, "once, and not again at the turn: %s" % [ears[index].shots])
		assert_almost_eq(left_s[index], TideCreep.TURN_S, 0.35, "while there is time to move")


func test_the_host_with_nobody_joined_hears_their_own_fall() -> void:
	host = net.add_host(_shore)
	net.silence_input()
	on_host = host.body(HOST)
	host_ear = _listen(host, HOST)
	guest_ear = host_ear
	await wait_seconds(HANDS.settle_s + 0.3)
	on_host.position = Vector2(35.6 * TILE, 72.0)
	on_host.net.landed(on_host.position)
	await wait_seconds(0.4)
	_hush()
	on_host.intent = MoveIntent.create(Vector2.RIGHT)
	await _soon(func() -> bool: return host_ear.count(HANDS.fall_in_id) == 1, "alone, and heard")
	on_host.intent = MoveIntent.new()
	await wait_seconds(1.2)
	assert_eq(host_ear.count(HANDS.fall_in_id), 1)
