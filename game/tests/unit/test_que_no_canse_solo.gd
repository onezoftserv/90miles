extends GutTest
## que-no-canse (audio "Things picked up in a row climb a scale", "What is heard all the time does not tire") with
## exactly 1 player, offline, on a flat test ground: a chest emptied goes up a scale and stays on top, a pause starts it
## again, and a step in the brush is no louder than one on sand. Then the same with a friend in one session and no
## network: each climbs with their own bag alone. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PICKUP: StringName = &"pickup"
const TILE: float = 16.0
const STEP_S: float = 0.1
## What the raft's locker holds (raft_cajon.tres).
const LOCKER_SLOTS: int = 6
## Light things that share no slot.
const THINGS: Array[StringName] = [&"cloth", &"rope", &"nailon", &"coco", &"driftwood", &"plastic_jug", &"sea_grapes", &"fishing_line"]


## Stands in for the AudioManager: the one-shots asked for, each [id, db, pan, pitch].
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass


var bank: SoundBank
var ground: GridTerrain
var session: CoopSession
var body: PlayerBody
## What each player's own listener hears, by peer.
var ears: Dictionary[int, Ear] = {}
var bags: Dictionary[int, RunSounds] = {}


func before_each() -> void:
	bank = load(SoundBank.STANDARD_PATH) as SoundBank
	ears.clear()
	bags.clear()


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


# The host's player and `others`, side by side on a beach with empty bags, each with a listener of their own.
func _start(others: Array[int] = []) -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	for peer: int in others:
		session._add_player(peer)
	for peer: int in session.peer_ids():
		var each: PlayerBody = session.body(peer)
		each.player_input.enabled = false
		each.auto_advance = false
		each.set_physics_process(false)
		each.position = Vector2(TILE * 20.5, TILE * 20.5)
		for slot: InventorySlot in each.inventory.slots:
			slot.clear()
		var ear := Ear.new()
		add_child_autofree(ear)
		ears[peer] = ear
		var bag := RunSounds.new()
		bag.audio = ear
		bag.settle_s = 0.0
		add_child_autofree(bag)
		bag.set_process(false)
		bag.bind(session, peer)
		bags[peer] = bag
	body = session.body(HOST)
	_run(2.0)
	for ear: Ear in ears.values():
		ear.shots.clear()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		for bag: RunSounds in bags.values():
			bag.step(STEP_S)


# The player walks up to one more thing on the sand and takes it, `after_s` after the last.
func _take(id: StringName, after_s: float) -> void:
	_run(after_s - STEP_S)
	var thing: WorldItem = session.spawn_pickup(id, 1, body.global_position)
	thing.interactable.interacted.emit(body)
	_run(STEP_S)


func _blips(peer: int = HOST) -> Array[Array]:
	return ears[peer].shots.filter(func(shot: Array) -> bool: return shot[0] == PICKUP)


# How far each blip stands over the first, in semitones to the nearest hundredth.
func _climbed(peer: int = HOST) -> Array[float]:
	var found: Array[float] = []
	var blips: Array[Array] = _blips(peer)
	for shot: Array in blips:
		found.append(snappedf(12.0 * log((shot[3] as float) / (blips[0][3] as float)) / log(2.0), 0.01))
	return found


func test_the_scale_is_the_banks_and_nothing_puts_it_out_of_tune() -> void:
	assert_eq(bank.problems(), PackedStringArray())
	assert_eq(bank.pickup_steps, PackedFloat32Array([0.0, 2.0, 4.0, 7.0, 9.0, 12.0]), "a pentatonic scale, five steps up to the octave")
	assert_eq(bank.entry(PICKUP).pitch_spread, 0.0, "no pitch of its own for each blip")
	assert_almost_eq(bank.pickup_pitch(0), 1.0, 0.0001)
	assert_almost_eq(bank.pickup_pitch(5), 2.0, 0.0001)
	assert_almost_eq(bank.pickup_pitch(40), 2.0, 0.0001, "the top is the top")
	assert_almost_eq(bank.pickup_db(40), 5.0 * bank.pickup_step_db, 0.0001)
	var made := SoundBank.new()
	assert_eq(made.problems(), PackedStringArray())
	made.pickup_steps = [0.0, 4.0, 4.0]
	assert_eq(made.problems(), PackedStringArray(["the pick-up's step 2 is not over step 1"]))
	made.pickup_steps = []
	assert_eq(made.problems(), PackedStringArray(["the pick-up's steps do not start at 0"]))
	assert_eq(made.pickup_pitch(3), 1.0, "no scale, the file as it is")


func test_solo_things_taken_one_after_another_climb_and_stay_on_top() -> void:
	_start()
	for id: StringName in THINGS:
		_take(id, 0.5)
		assert_eq(body.inventory.count_id(id), 1, "%s is in the bag" % id)
	assert_eq(_climbed(), [0.0, 2.0, 4.0, 7.0, 9.0, 12.0, 12.0, 12.0] as Array[float])
	var levels: Array[float] = []
	for shot: Array in _blips():
		levels.append(shot[1])
		assert_eq(shot[2], 0.0, "it is one's own bag: from no side")
	assert_eq(levels, [0.0, -1.0, -2.0, -3.0, -4.0, -5.0, -5.0, -5.0] as Array[float], "each a little softer than the last")


func test_solo_a_pause_starts_it_from_the_bottom() -> void:
	_start()
	for after_s: float in [2.0, 0.6, bank.pickup_run_s, bank.pickup_run_s + 0.2, 1.0]:
		_take(&"cloth", after_s)
	var tuned: float = _blips()[3][3]
	assert_almost_eq(_blips()[0][1] as float, 0.0, 0.001)
	assert_almost_eq(_blips()[2][1] as float, -2.0, 0.001, "just in time")
	assert_almost_eq(_blips()[3][1] as float, 0.0, 0.001, "too late: the first of another run")
	assert_almost_eq((_blips()[4][3] as float) / tuned, bank.pickup_pitch(1), 0.0001, "and that one climbs in turn")


func test_solo_what_is_taken_now_and_then_is_never_quite_the_same() -> void:
	_start()
	var pitches: Dictionary[float, bool] = {}
	for i: int in 12:
		_take(&"cloth", 4.0)
		body.inventory.remove_id(&"cloth", 1)
		var shot: Array = _blips()[-1]
		assert_eq(shot[1], 0.0, "each on its own, at its own level")
		assert_between(shot[3] as float, 1.0 - bank.pickup_spread, 1.0 + bank.pickup_spread)
		pitches[shot[3]] = true
	assert_eq(_blips().size(), 12)
	assert_gt(pitches.size(), 6, "tuned anew each time")


func test_solo_the_rafts_locker_emptied_row_by_row_is_the_whole_scale() -> void:
	_start()
	var locker := RaftLocker.new()
	add_child_autofree(locker)
	locker.set_slots(LOCKER_SLOTS)
	for i: int in LOCKER_SLOTS:
		assert_eq(locker.contents.add(THINGS[i], 2), 2)
	for i: int in LOCKER_SLOTS:
		assert_eq(locker.take_to(body, i), 2, "the whole stack")
		_run(0.4)
	assert_eq(_climbed(), [0.0, 2.0, 4.0, 7.0, 9.0, 12.0] as Array[float], "a step a stack, however many are in it")
	assert_almost_eq(_blips()[-1][1] as float, -5.0, 0.001)


func test_solo_what_comes_all_at_once_is_one_blip() -> void:
	_start()
	for id: StringName in THINGS.slice(0, 4):
		body.inventory.add(id, 1)
	_run(1.0)
	assert_eq(_climbed(), [0.0] as Array[float])
	body.inventory.remove_id(THINGS[0], 1)
	_run(0.2)
	_take(THINGS[0], 0.3)
	assert_eq(_climbed(), [0.0, 2.0] as Array[float], "taking out is not heard and takes no step")


func test_solo_one_too_soon_to_be_heard_takes_no_step() -> void:
	_start()
	var guard_s: float = bank.entry(PICKUP).min_interval_s
	body.inventory.add(THINGS[0], 1)
	bags[HOST].step(guard_s)
	body.inventory.add(THINGS[1], 1)
	bags[HOST].step(guard_s * 0.5)
	body.inventory.add(THINGS[2], 1)
	bags[HOST].step(guard_s)
	assert_eq(_climbed(), [0.0, 0.0, 2.0] as Array[float], "AudioManager drops the second, so the third is the next step")


func test_solo_the_pause_is_the_listeners_while_the_night_runs_fast() -> void:
	_start()
	body.inventory.add(THINGS[0], 1)
	bags[HOST]._process(STEP_S)
	Engine.time_scale = 6.0
	bags[HOST]._process(6.0)
	body.inventory.add(THINGS[1], 1)
	bags[HOST]._process(0.6)
	assert_eq(_climbed(), [0.0, 2.0] as Array[float], "six seconds of the world are one of theirs")


func test_solo_a_joiners_or_kept_bag_is_no_run() -> void:
	_start()
	var late := RunSounds.new()
	late.audio = ears[HOST]
	late.settle_s = 1.5
	add_child_autofree(late)
	late.set_process(false)
	late.bind(session, HOST)
	bags[HOST] = late
	ears[HOST].shots.clear()
	for id: StringName in THINGS.slice(0, 4):
		body.inventory.add(id, 1)
		_run(0.3)
	assert_eq(_blips().size(), 0, "a bag that is still arriving")
	_run(0.5)
	_take(THINGS[5], 0.3)
	assert_eq(_blips().size(), 1)
	assert_almost_eq(_blips()[0][1] as float, 0.0, 0.001, "and the first thing taken is the bottom of the scale")


func test_with_a_friend_each_climbs_with_their_own_bag() -> void:
	_start([TITA])
	for i: int in 3:
		_take(THINGS[i], 0.5)
		session.body(TITA).inventory.add(THINGS[i], 1)
		if i < 2:
			session.body(TITA).inventory.add(THINGS[i + 4], 1)
	_run(0.5)
	assert_eq(_climbed(HOST), [0.0, 2.0, 4.0] as Array[float], "what Tita takes is no step of mine")
	assert_eq(_climbed(TITA), [0.0, 2.0, 4.0] as Array[float], "nor mine of hers")


func test_what_a_friend_throws_in_between_takes_no_step() -> void:
	_start([TITA])
	session.body(TITA).position = body.position + Vector2(4.0 * TILE, 0.0)
	session.body(TITA).inventory.add(&"coco", 1)
	_run(3.0)
	_take(THINGS[0], 0.5)
	var slot: int = 0
	while session.body(TITA).inventory.slots[slot].item_id != &"coco":
		slot += 1
	assert_eq(session.toss_for(TITA, slot, HOST), HandOver.Reason.OK)
	_run(0.6)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	_take(THINGS[1], 0.4)
	assert_eq(_climbed(), [0.0, 2.0] as Array[float], "the coconut was heard as a clap of hands, not as a blip")


# The loudest 50 ms of a file (dB of full scale), as tools/audio/mix.py measures it.
func _loudest_db(stream: AudioStream) -> float:
	var wav: AudioStreamWAV = AudioStreamWAV.load_from_file(stream.resource_path, {"compress/mode": 0})
	assert_eq(wav.format, AudioStreamWAV.FORMAT_16_BITS)
	var size: int = int(wav.mix_rate * 0.05)
	var count: int = wav.data.size() / 2
	var best: float = 0.0
	for start: int in range(0, count, size):
		var sum: float = 0.0
		var end: int = mini(start + size, count)
		for i: int in range(start, end):
			sum += pow(wav.data.decode_s16(i * 2) / 32768.0, 2.0)
		best = maxf(best, sum / (end - start))
	return 10.0 * log(best) / log(10.0)


func test_solo_a_step_in_the_brush_is_no_louder_than_one_on_sand() -> void:
	_start()
	var steps := PatrolCues.new()
	steps.audio = ears[HOST]
	add_child_autofree(steps)
	steps.set_process(false)
	steps.bind(session, HOST)
	var levels: Dictionary[T, float] = {}
	for kind: T in [T.BEACH, T.SCRUB, T.HAMMOCK] as Array[T]:
		ground.default_terrain = kind
		body.movement_state = MovementStep.Move.WALK
		ears[HOST].shots.clear()
		for i: int in 24:
			body.global_position += Vector2(TILE / 10.0, 0.0)
			steps.step(1.0 / 60.0)
		assert_gte(ears[HOST].shots.size(), 2, "both feet on ground %d" % kind)
		var loudest: float = -INF
		for shot: Array in ears[HOST].shots:
			var sound: SoundData = bank.entry(shot[0])
			for stream: AudioStream in [sound.stream] + sound.takes:
				loudest = maxf(loudest, _loudest_db(stream) + sound.volume_db + (shot[1] as float))
		levels[kind] = loudest
	for kind: T in [T.SCRUB, T.HAMMOCK] as Array[T]:
		assert_lte(levels[kind], levels[T.BEACH], "ground %d: its rustle is brighter, so it need not be louder" % kind)
		assert_gt(levels[kind], levels[T.BEACH] - 5.0, "and it is still heard")


func test_listening_changes_nothing() -> void:
	_start()
	_take(THINGS[0], 0.5)
	var before: Array = [body.global_position, body.inventory.to_net(), body.meters.energy, session.get_child_count(), session.pickups.get_child_count()]
	_run(5.0)
	assert_eq([body.global_position, body.inventory.to_net(), body.meters.energy, session.get_child_count(), session.pickups.get_child_count()], before)
