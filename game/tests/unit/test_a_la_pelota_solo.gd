extends GutTest
## a-la-pelota (audio "A game of ball is heard", "The launch with no gas is heard", "A deal is one sound") with exactly 1
## player, offline: alone nobody pitches, a trade and a refusal are one sound each, and whoever is sent back from the
## station hears the launch that leaves them there. Then, in one session with no network, friends who bat a coconut, and
## one the coast guard has no gas to take away. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const R := AlBate.Result
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
const COCO: StringName = &"coco"
const HOME: Vector2 = Vector2(400.0, 400.0)
const TILE: float = 16.0
const STEP_S: float = 0.02
const NONE: Array[StringName] = []
const RAMON: StringName = &"ramon"


## Stands in for the AudioManager: the one-shots asked for, each [id, db, pan].
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0])

	func play_ui(id: StringName, _pitch: float = 1.0) -> void:
		shots.append([id, 0.0, 0.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass

	func ids() -> Array[StringName]:
		var found: Array[StringName] = []
		for shot: Array in shots:
			found.append(shot[0])
		return found

	func first(id: StringName) -> Array:
		for shot: Array in shots:
			if shot[0] == id:
				return shot
		return []


var session: CoopSession
var bate: AlBate
var rig: PeopleRig = null
## What each listener hears.
var ears: Array[Ear] = []
var listeners: Array[Node] = []
var results: Array[AlBate.Result] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ears.clear()
	listeners.clear()
	results.clear()


func after_each() -> void:
	if rig != null:
		rig.after()
		rig = null
	WeatherManager.stop()
	NetManager.leave()


# The host's player at bat with a stick in hand, and `others` (Tita pitches from 5 tiles to the right).
func _party(others: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	session.terrain = ground
	for peer: int in others:
		session._add_player(peer)
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		body.player_input.enabled = false
		body.auto_advance = false
		body.set_physics_process(false)
		body.terrain = ground
		body.position = HOME
		for slot: InventorySlot in body.inventory.slots:
			slot.clear()
	if others.has(TITA):
		session.body(TITA).position = HOME + Vector2(5.0 * TILE, 0.0)
		session.body(TITA).inventory.add(COCO, 6)
	if others.has(PEPE):
		session.body(PEPE).position = HOME + Vector2(0.0, 6.0 * TILE)
	PeopleRig.hold(session.body(HOST), &"driftwood")
	bate = AlBate.of(session)
	bate.set_physics_process(false)
	SinGasolina.of(session).set_physics_process(false)
	bate.settled.connect(func(_batter: int, result: AlBate.Result) -> void: results.append(result))


# `reader` listens for `peer`, stepped by hand.
func _hear(reader: Node, peer: int = HOST) -> Ear:
	var ear := Ear.new()
	add_child_autofree(ear)
	ears.append(ear)
	if reader is RunSounds:
		(reader as RunSounds).audio = ear
		(reader as RunSounds).settle_s = 0.0
	elif reader is CreatureSounds:
		(reader as CreatureSounds).audio = ear
	else:
		(reader.get(&"out") as CueOut).audio = ear
	add_child_autofree(reader)
	reader.set_process(false)
	listeners.append(reader)
	reader.call(&"bind", session, peer)
	return ear


# `seconds` of the game, heard at every step.
func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		bate.step(STEP_S)
		for reader: Node in listeners:
			reader.call(&"step", STEP_S)


func _hush() -> void:
	for ear: Ear in ears:
		ear.shots.clear()


# Tita throws the host's player a coconut, who swings `off_s` from its arrival (never with NOT_SWUNG).
func _pitch(off_s: float = AlBate.NOT_SWUNG) -> void:
	results.clear()
	assert_eq(session.toss_for(TITA, 0, HOST), HandOver.Reason.OK)
	if off_s != AlBate.NOT_SWUNG:
		_run(bate.tuning.pitch_s + off_s)
		session.attack_for(HOST)
	for i: int in 200:
		if results.is_empty():
			_run(STEP_S)


func test_every_sound_they_name_is_in_the_bank() -> void:
	assert_eq(COMPANY.problems(), PackedStringArray())
	assert_eq(GUARDS.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [GUARDS.launch_id, GUARDS.jabita_id]:
		assert_not_null(bank.entry(id), "%s is in the sound bank" % id)
	assert_gt(GUARDS.jabita_after_s, bank.entry(GUARDS.launch_id).stream.get_length(), "the jabita once the launch is quiet")
	assert_gt(GUARDS.launch_after_s, bank.entry(&"take_away").stream.get_length(), "the launch once what was taken is told")
	var wrong := CompanySoundTuning.new()
	wrong.homer_id = &"no_such_sound"
	wrong.ball_tiles = 0.0
	assert_eq(wrong.problems(), PackedStringArray(["a ball that comes down needs a reach and a time", "no_such_sound is not in the sound bank"]))


# --- one player alone -------------------------------------------------------------------------------

func test_solo_nobody_pitches_and_a_stick_only_swings() -> void:
	_party([])
	var company := _hear(CompanySounds.new())
	session.body(HOST).inventory.add(COCO, 1)
	_run(0.5)
	assert_ne(session.toss_for(HOST, 0, HOST), HandOver.Reason.OK, "there is nobody to throw it to")
	assert_eq(session.attack_for(HOST), Pelea.Outcome.MISSED)
	_run(3.0)
	assert_eq(company.ids(), NONE, "no ball, no strike and no band: the stick's own air is CreatureSounds'")


func test_solo_a_trade_is_one_sound_and_so_is_a_no() -> void:
	rig = PeopleRig.new(self, "test_a_la_pelota")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var heard: Array[StringName] = []
	var hear := func(id: StringName) -> void:
		if [&"trade_done", &"refuse", &"ui_press", &"pickup", &"use_done", &"morale_up"].has(id):
			heard.append(id)
	var body := shell.session.body(HOST)
	var trades := NpcKeeper.of(shell.session).trade
	PeopleRig.talk(shell, RAMON)
	PeopleRig.hold(body, COCO, 4)
	await wait_seconds(1.0)
	var npc := NpcKeeper.of(shell.session).talk_of(RAMON).npc
	assert_true(trades.panel.show_for(npc, TraderData.of(RAMON), NpcKeeper.of(shell.session).body_of(RAMON)))
	await wait_seconds(0.8)
	AudioManager.sfx_played.connect(hear)
	await _press()
	assert_eq(trades.last_answer, TradeRules.Answer.OK)
	assert_gt(body.inventory.count_id(TraderData.of(RAMON).offers[0].item_id), 0, "the goods are in the bag")
	assert_eq(heard, [&"trade_done"] as Array[StringName], "the hands clink, and neither the press nor the bag says it again")
	# What they cannot pay is a no, once.
	heard.clear()
	trades.advance(5.0)
	await _press()
	assert_eq(trades.last_answer, TradeRules.Answer.SHORT)
	assert_eq(heard, [&"refuse"] as Array[StringName])
	# With nothing in hand nobody is asked, and the press is all there is.
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	await wait_seconds(0.3)
	heard.clear()
	await _press()
	assert_eq(heard, [&"ui_press"] as Array[StringName])
	# And what is picked up later is heard as ever.
	heard.clear()
	body.inventory.add(&"cloth", 1)
	await wait_seconds(0.3)
	assert_eq(heard, [&"pickup"] as Array[StringName])
	AudioManager.sfx_played.disconnect(hear)


# The interact key, down and up.
func _press() -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = &"interact"
		event.pressed = down
		Input.parse_input_event(event)
		await wait_process_frames(2)
	await wait_seconds(0.7)


func test_solo_sent_back_from_the_station_the_launch_leaves_them_on_the_beach() -> void:
	rig = PeopleRig.new(self, "test_a_la_pelota")
	rig.before()
	var shell := rig.shell()
	session = shell.session
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var body := session.body(HOST)
	body.inventory.add(&"lighter", 1)
	var ear := Ear.new()
	add_child_autofree(ear)
	var guards := shell.hud.find_children("*", "GuardSounds", true, false)[0] as GuardSounds
	guards.out.audio = ear
	var heard: Array[StringName] = []
	var hear := func(id: StringName) -> void:
		if [&"take_away", &"pickup", &"use_done"].has(id):
			heard.append(id)
	await wait_seconds(GUARDS.settle_s + 0.3)
	body.meters.thirst = 30.0
	await wait_process_frames(3)
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	var scene := CaptureScene.of(session)
	scene.on_captured(body, null)
	await wait_process_frames(2)
	assert_eq(ear.ids(), [GUARDS.grab_id] as Array[StringName])
	ear.shots.clear()
	AudioManager.sfx_played.connect(hear)
	for i: int in 40:
		if scene.playing:
			scene.skip()
	assert_false(scene.playing)
	assert_gt(body.inventory.count_id(&"milordo"), 0, "with the cook's jabita")
	await wait_seconds(GUARDS.launch_after_s + GUARDS.jabita_after_s + 0.6)
	AudioManager.sfx_played.disconnect(hear)
	assert_eq(ear.ids(), [GUARDS.launch_id, GUARDS.jabita_id] as Array[StringName], "the launch, then the bag; and nobody broke them free")
	assert_eq(heard, [&"take_away"] as Array[StringName], "what was taken comes first, and the bag and the meters say nothing more")


# --- a game of ball ---------------------------------------------------------------------------------

func test_a_pitch_let_by_is_a_throw_and_its_catch() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	var bag := _hear(RunSounds.new())
	_run(0.5)
	_hush()
	_pitch()
	assert_eq(results, [R.TAKEN] as Array[AlBate.Result])
	_run(1.5)
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.caught_id] as Array[StringName])
	assert_gt(float(company.first(COMPANY.throw_id)[2]), 0.0, "from Tita, on the right")
	assert_eq(float(company.first(COMPANY.caught_id)[2]), 0.0, "in one's own hands")
	assert_does_not_have(bag.ids(), &"pickup", "one sound for one catch")
	session.body(HOST).inventory.add(&"cloth", 1)
	_run(0.2)
	assert_has(bag.ids(), &"pickup", "what comes next is a pick-up again")


func test_a_pitch_with_no_room_for_it_falls_at_their_feet() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	_run(0.5)
	assert_eq(session.toss_for(TITA, 0, HOST), HandOver.Reason.OK)
	_run(0.1)
	# The bag fills up while it is on its way.
	for slot: InventorySlot in session.body(HOST).inventory.slots:
		if slot.is_empty():
			slot.item_id = &"compass"
			slot.count = 1
	_run(2.5)
	assert_eq(results, [R.TAKEN] as Array[AlBate.Result])
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.ball_falls_id] as Array[StringName])


func test_two_strikes_fall_behind_and_the_third_is_called() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	var stick := _hear(CreatureSounds.new())
	_run(0.5)
	for nth: int in bate.tuning.strikes_out:
		_hush()
		_pitch(-0.6)
		assert_eq(results, [R.STRIKE] as Array[AlBate.Result])
		var id: StringName = COMPANY.struck_out_id if nth == bate.tuning.strikes_out - 1 else COMPANY.ball_falls_id
		assert_does_not_have(company.ids(), id, "not before it is down")
		await wait_process_frames(2)
		_run(1.0)
		assert_eq(company.ids(), [COMPANY.throw_id, id] as Array[StringName], "strike %d" % (nth + 1))
		assert_eq(stick.ids(), [&"swing"] as Array[StringName], "and the air of the stick once")


func test_a_foul_a_hit_and_a_homer_each_once_as_the_stick_meets_it() -> void:
	for row: Array in [[0.24, R.FOUL, COMPANY.foul_id], [0.14, R.HIT, COMPANY.hit_id], [0.0, R.HOMER, COMPANY.homer_id]]:
		listeners.clear()
		_party([TITA])
		var company := _hear(CompanySounds.new())
		_run(0.5)
		_pitch(row[0])
		assert_eq(results, [row[1]] as Array[AlBate.Result])
		assert_eq(company.ids(), [COMPANY.throw_id] as Array[StringName], "the arm is still back")
		_run(PeleaTuning.standard().swing_s)
		assert_eq(company.ids(), [COMPANY.throw_id, row[2]] as Array[StringName])
		assert_eq(float(company.first(row[2])[1]), 0.0, "the batter's own")
		_run(4.0)
		assert_eq(company.ids(), [COMPANY.throw_id, row[2], COMPANY.ball_falls_id] as Array[StringName], "and it comes down where nobody stands")


func test_whoever_catches_it_calls_the_out_and_nobody_hears_a_pick_up() -> void:
	_party([TITA, PEPE])
	var pepe := session.body(PEPE)
	pepe.position = HOME + Vector2(bate.tuning.homer_tiles * bate.tuning.balls[COCO] * TILE, 0.0)
	pepe.meters.morale = 40.0
	var company := _hear(CompanySounds.new(), PEPE)
	var bag := _hear(RunSounds.new(), PEPE)
	_run(0.5)
	_hush()
	_pitch(0.0)
	assert_false((listeners[1] as RunSounds).gains.has_meters(), "the hit is somebody else's cheer")
	_run(bate.tuning.fly_s(6.5) + 0.1)
	assert_eq(pepe.inventory.count_id(COCO), 1)
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.homer_id, COMPANY.ball_out_id] as Array[StringName], "the catch is not told twice")
	assert_almost_eq(float(company.first(COMPANY.homer_id)[1]), COMPANY.others_db, 3.0, "somebody else's is softer")
	assert_eq(float(company.first(COMPANY.ball_out_id)[1]), 0.0, "the out is Pepe's own")
	assert_true((listeners[1] as RunSounds).gains.has_meters(), "and so is the Animo it gives")
	_run(1.5)
	assert_does_not_have(bag.ids(), &"pickup")
	assert_eq(company.shots.size(), 3)


func test_an_old_coconut_lying_there_is_not_the_ball() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	var spot: Vector2 = HOME + Vector2(bate.tuning.homer_tiles * bate.tuning.balls[COCO] * TILE, 0.0)
	session.spawn_pickup(COCO, 1, spot)
	_run(0.5)
	_pitch(0.0)
	_run(0.5)
	assert_does_not_have(company.ids(), COMPANY.ball_falls_id, "the ball is still up")
	_run(1.5)
	assert_eq(company.ids().count(COMPANY.ball_falls_id), 1)
	session.spawn_pickup(COCO, 1, spot)
	_run(0.5)
	assert_eq(company.ids().count(COMPANY.ball_falls_id), 1, "nor is another that is laid there later")


func test_with_a_friend_on_the_ground_the_band_keeps_quiet() -> void:
	_party([TITA, PEPE])
	var pepe := session.body(PEPE)
	pepe.meters.health = 0.0
	pepe.meters.downed = true
	var company := _hear(CompanySounds.new())
	_run(0.5)
	_pitch(0.0)
	_run(2.0)
	assert_eq(results, [R.HOMER] as Array[AlBate.Result])
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.hit_id, COMPANY.ball_falls_id] as Array[StringName], "a hit like any other")


func test_the_dead_hear_the_game_with_the_friend_they_watch() -> void:
	_party([TITA, PEPE])
	session.body(PEPE).position = HOME + Vector2(80.0 * TILE, 0.0)
	var far := _hear(CompanySounds.new(), PEPE)
	_run(0.5)
	_pitch()
	_run(1.0)
	assert_eq(far.ids(), NONE, "out of hearing")
	session.watched = session.body(HOST)
	_pitch()
	_run(1.0)
	session.watched = null
	assert_eq(far.ids(), [COMPANY.throw_id, COMPANY.caught_id] as Array[StringName])
	assert_eq(float(far.first(COMPANY.caught_id)[1]), 0.0, "as the one they watch hears it")


func test_the_ear_changes_nothing_in_the_game() -> void:
	var ended: Array[Array] = []
	for heard: bool in [false, true]:
		listeners.clear()
		_party([TITA])
		if heard:
			_hear(CompanySounds.new())
			_hear(RunSounds.new())
		var before: int = session.get_child_count()
		_run(0.5)
		_pitch(0.14)
		_run(2.0)
		var lying: Array[Vector2] = []
		for node: Node in session.pickups.get_children():
			lying.append((node as WorldItem).position)
		ended.append([before, results.duplicate(), lying, session.body(HOST).meters.morale])
	assert_eq(ended[0], ended[1])


# --- the launch with no gas --------------------------------------------------------------------------

# Pepe has been rowed away, and the coast guard sets them ashore `jabita` or without it.
func _set_ashore(jabita: bool) -> void:
	var pepe := session.body(PEPE)
	var station := SinGasolina.of(session)
	station._set_down(PEPE, HOME + Vector2(-20.0 * TILE, 0.0), 1, jabita)
	if jabita:
		pepe.inventory.add(&"milordo", 2)
		pepe.inventory.add(&"compota", 1)


func test_a_friend_rowed_away_is_brought_back_by_a_launch_that_dies_there() -> void:
	_party([TITA, PEPE])
	var pepe := session.body(PEPE)
	var mine := _hear(GuardSounds.new())
	var theirs := _hear(GuardSounds.new(), PEPE)
	var bag := _hear(RunSounds.new(), PEPE)
	_run(GUARDS.settle_s + 0.2)
	pepe.taken = true
	IslandArrival.hold(pepe)
	_run(1.0)
	_hush()
	SinGasolina.of(session).rowed_away.emit(PEPE, 1)
	_run(1.0)
	assert_eq(mine.ids() + theirs.ids(), NONE, "the dinghy leaves the sand, and the boat says it when it goes")
	_set_ashore(true)
	_run(3.0)
	assert_eq(mine.ids(), [GUARDS.launch_id] as Array[StringName], "one launch, and nobody broke them out of anything")
	assert_eq(theirs.ids(), [GUARDS.launch_id, GUARDS.jabita_id] as Array[StringName], "and a bag put in their own hands")
	assert_eq(float(mine.shots[0][1]), GUARDS.launch_db)
	assert_lt(float(mine.shots[0][2]), 0.0, "from the beach, to the left, however far it is")
	assert_eq(theirs.shots[0], [GUARDS.launch_id, 0.0, 0.0])
	assert_does_not_have(bag.ids(), &"pickup", "the bag of food is one sound")
	# A second time on the same island there is no jabita.
	pepe.taken = true
	_run(1.0)
	_hush()
	_set_ashore(false)
	_run(3.0)
	assert_eq(theirs.ids(), [GUARDS.launch_id] as Array[StringName])
	# And whoever breaks a friend out of the soldiers' hands is heard as ever.
	pepe.captive = true
	_run(0.2)
	pepe.captive = false
	_run(0.2)
	assert_eq(theirs.ids(), [GUARDS.launch_id, GUARDS.grab_id, GUARDS.free_id] as Array[StringName])


func test_two_friends_set_ashore_at_once_come_in_one_launch() -> void:
	_party([TITA, PEPE])
	var mine := _hear(GuardSounds.new())
	_run(GUARDS.settle_s + 0.2)
	for peer: int in [TITA, PEPE]:
		session.body(peer).taken = true
	_run(0.5)
	_hush()
	SinGasolina.of(session)._set_down(TITA, HOME, 1, true)
	_set_ashore(true)
	_run(3.0)
	assert_eq(mine.ids(), [GUARDS.launch_id] as Array[StringName])
