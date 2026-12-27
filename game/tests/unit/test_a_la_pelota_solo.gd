extends GutTest
## a-la-pelota (audio "A game of ball is heard", "The launch with no gas is heard", "A deal is one sound") with exactly 1
## player, offline: alone nobody pitches, a trade and a refusal are one sound each, and whoever is sent back from the
## station hears the launch that leaves them there. Then, in one session with no network, friends who bat a coconut, and
## one the coast guard has no gas to take away. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const METERS_HUD: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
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
const MIRTA: StringName = &"mirta"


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
	for id: StringName in [COMPANY.homer_id, GUARDS.launch_id]:
		var sound: SoundData = bank.entry(id)
		assert_gte(sound.min_interval_s, sound.stream.get_length() / (1.0 - sound.pitch_spread), "%s never starts over itself" % id)
	assert_ne(bank.entry(COMPANY.ball_falls_id).caption_es, bank.entry(CocoDropTuning.standard().land_sound_id).caption_es, "a ball that lands is not written as a coconut off a palm")
	var wrong := CompanySoundTuning.new()
	wrong.homer_id = &"no_such_sound"
	wrong.ball_tiles = 0.0
	assert_eq(wrong.problems(), PackedStringArray(["a ball that comes down needs a reach and a time", "no_such_sound is not in the sound bank"]))


# --- one player alone -------------------------------------------------------------------------------

func test_solo_nobody_pitches_and_a_stick_only_swings() -> void:
	_party([])
	var company := _hear(CompanySounds.new())
	var stick := _hear(CreatureSounds.new())
	session.body(HOST).inventory.add(COCO, 1)
	_run(0.5)
	assert_ne(session.toss_for(HOST, 0, HOST), HandOver.Reason.OK, "there is nobody to throw it to")
	assert_eq(session.attack_for(HOST), Pelea.Outcome.MISSED)
	await wait_process_frames(2)
	_run(3.0)
	assert_eq(stick.ids(), [&"swing_fist"] as Array[StringName], "their arm, once, as before: driftwood is no weapon")
	assert_eq(company.ids(), NONE, "no ball, no strike and no band")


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
	assert_eq(heard, [&"trade_done"] as Array[StringName], "the coins clink, and neither the press nor the bag says it again")
	# What they cannot pay is a no, once.
	heard.clear()
	trades.advance(5.0)
	await _press()
	assert_eq(trades.last_answer, TradeRules.Answer.SHORT)
	assert_eq(heard, [&"refuse"] as Array[StringName])
	# With nothing in hand nobody is asked.
	# 2026-12-27, change un-no-tambien-se-oye: and the window says so, which is a no like any other and no press that works.
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	await wait_seconds(0.3)
	heard.clear()
	await _press()
	assert_eq(heard, [&"refuse"] as Array[StringName])
	# And what is picked up later is heard as ever.
	heard.clear()
	body.inventory.add(&"cloth", 1)
	await wait_seconds(0.3)
	assert_eq(heard, [&"pickup"] as Array[StringName])
	AudioManager.sfx_played.disconnect(hear)


func test_solo_a_favour_that_feeds_is_the_coins_alone() -> void:
	rig = PeopleRig.new(self, "test_a_la_pelota")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, 4)
	var body := shell.session.body(HOST)
	var trades := NpcKeeper.of(shell.session).trade
	PeopleRig.talk(shell, MIRTA)
	var plate: int = TraderData.of(MIRTA).offers.find_custom(func(offer: TradeOfferData) -> bool: return offer.is_favour())
	assert_gte(plate, 0, "Mirta has a hot plate")
	body.meters.hunger = 20.0
	PeopleRig.hold(body, &"cuc_coin", 6)
	body.global_position = NpcKeeper.of(shell.session).body_of(MIRTA).global_position + Vector2(8.0, 0.0)
	await wait_seconds(1.0)
	var heard: Array[StringName] = []
	var hear := func(id: StringName) -> void:
		if [&"trade_done", &"refuse", &"ui_press", &"pickup", &"use_done", &"morale_up"].has(id):
			heard.append(id)
	AudioManager.sfx_played.connect(hear)
	trades.send_ask(MIRTA, plate, &"cuc_coin")
	await wait_seconds(0.3)
	assert_eq(trades.last_answer, TradeRules.Answer.OK)
	assert_gt(body.meters.hunger, 50.0, "fed")
	assert_eq(heard, [&"trade_done"] as Array[StringName], "and the meter's own cue says nothing over it")
	# The same plate with nobody to sell it is a meal, and that is heard.
	heard.clear()
	await wait_seconds(ToldGains.TOLD_S)
	body.meters.hunger = 20.0
	await wait_process_frames(2)
	body.meters.hunger = 65.0
	await wait_process_frames(3)
	AudioManager.sfx_played.disconnect(hear)
	assert_eq(heard, [&"use_done"] as Array[StringName])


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


func test_solo_let_go_where_they_stand_after_the_scene_is_a_freeing_as_ever() -> void:
	rig = PeopleRig.new(self, "test_a_la_pelota")
	rig.before()
	var shell := rig.shell()
	session = shell.session
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var body := session.body(HOST)
	# The visit has its acta already, so the captain will not write another and nobody is sent anywhere (el-acta).
	session.run_record.set_flag(CaptureScene.ACTA_FLAG)
	var ear := Ear.new()
	add_child_autofree(ear)
	(shell.hud.find_children("*", "GuardSounds", true, false)[0] as GuardSounds).out.audio = ear
	await wait_seconds(GUARDS.settle_s + 0.3)
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	var scene := CaptureScene.of(session)
	var here: Array[bool] = []
	scene.released_here.connect(func() -> void: here.append(true))
	scene.on_captured(body, null)
	await wait_process_frames(2)
	for i: int in 40:
		if scene.playing:
			scene.skip()
	assert_eq(here, [true] as Array[bool], "let go on the same cay")
	assert_false(body.captive)
	await wait_process_frames(2)
	assert_eq(ear.ids(), [GUARDS.grab_id] as Array[StringName], "word may still come that a launch brought them")
	await wait_seconds(GUARDS.one_moment_s + 0.1)
	assert_eq(ear.ids(), [GUARDS.grab_id, GUARDS.free_id] as Array[StringName])
	await wait_seconds(GUARDS.launch_after_s + GUARDS.jabita_after_s)
	assert_eq(ear.ids(), [GUARDS.grab_id, GUARDS.free_id] as Array[StringName], "and no launch and no bag of food")


# --- a game of ball ---------------------------------------------------------------------------------

func test_a_pitch_let_by_is_a_throw_and_its_catch() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	var bag := _hear(RunSounds.new())
	_run(0.5)
	_hush()
	_pitch()
	assert_eq(results, [R.TAKEN] as Array[AlBate.Result])
	_run(0.1)
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.caught_id] as Array[StringName])
	assert_gt(float(company.first(COMPANY.throw_id)[2]), 0.0, "from Tita, on the right")
	assert_eq(float(company.first(COMPANY.caught_id)[2]), 0.0, "in one's own hands")
	assert_eq(bag.ids(), NONE, "one sound for one catch")
	# Well inside the time in which the ball could still have come.
	session.body(HOST).inventory.add(&"cloth", 1)
	_run(0.1)
	assert_eq(bag.ids(), [&"pickup"] as Array[StringName], "what comes next is a pick-up again")
	_run(1.5)
	assert_eq(company.shots.size(), 2)


func test_a_find_right_after_a_plain_throw_is_heard() -> void:
	_party([TITA])
	var bag := _hear(RunSounds.new())
	session.body(TITA).inventory.add(&"rope", 1)
	_run(0.5)
	_hush()
	var slot: int = session.body(TITA).inventory.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == &"rope")
	assert_eq(session.toss_for(TITA, slot, HOST), HandOver.Reason.OK)
	_run(0.1)
	assert_eq(session.body(HOST).inventory.count_id(&"rope"), 1, "no ball, so it is in their hands at once")
	assert_eq(bag.ids(), NONE)
	session.body(HOST).inventory.add(&"cloth", 1)
	_run(0.1)
	assert_eq(bag.ids(), [&"pickup"] as Array[StringName], "one word is good for one gain")


func test_two_pitches_in_the_air_are_two_catches() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	var bag := _hear(RunSounds.new())
	_run(0.5)
	_hush()
	for nth: int in 2:
		assert_eq(session.toss_for(TITA, 0, HOST), HandOver.Reason.OK)
		_run(0.4)
	_run(bate.tuning.pitch_s + bate.tuning.foul_s - 0.7)
	assert_eq(results, [R.TAKEN] as Array[AlBate.Result], "the first is in the bag and the second on its way")
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.throw_id, COMPANY.caught_id] as Array[StringName])
	_run(0.5)
	assert_eq(session.body(HOST).inventory.count_id(COCO), 2)
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.throw_id, COMPANY.caught_id, COMPANY.caught_id] as Array[StringName])
	assert_eq(bag.ids(), NONE, "neither is told again by the bag")
	session.body(HOST).inventory.add(COCO, 1)
	_run(0.1)
	assert_eq(bag.ids(), [&"pickup"] as Array[StringName], "a third, off the sand, is a pick-up")


func test_a_coconut_that_leaves_the_bag_meanwhile_does_not_hide_the_catch() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	var bag := _hear(RunSounds.new())
	var own: Inventory = session.body(HOST).inventory
	own.add(COCO, 2)
	_run(0.5)
	_hush()
	assert_eq(session.toss_for(TITA, 0, HOST), HandOver.Reason.OK)
	_run(0.3)
	own.take_one(own.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == COCO))
	_run(1.5)
	assert_eq(own.count_id(COCO), 2, "one gone and one come")
	assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.caught_id] as Array[StringName])
	assert_eq(bag.ids(), NONE)


func test_a_strike_nobody_saw_pitched_is_heard_all_the_same() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	_run(0.5)
	for out: bool in [false, true]:
		_hush()
		bate.missed.emit(HOST, out)
		_run(1.0)
		assert_eq(company.ids(), [COMPANY.struck_out_id if out else COMPANY.ball_falls_id] as Array[StringName], "out: %s" % out)
	assert_eq(float(company.shots[0][1]), 0.0, "the batter's own")


# A baseball is a thing thrown to hit: it is down sooner than a coconut.
func test_a_strike_with_the_old_baseball_is_down_sooner() -> void:
	_party([TITA])
	var company := _hear(CompanySounds.new())
	_run(0.5)
	var hers := session.body(TITA).inventory
	for slot: InventorySlot in hers.slots:
		slot.clear()
	hers.add(&"pelota", 1)
	_pitch(-0.6)
	assert_eq(results, [R.STRIKE] as Array[AlBate.Result])
	await wait_process_frames(2)
	var waited_s: float = 0.0
	while not company.ids().has(COMPANY.ball_falls_id) and waited_s < 1.0:
		_run(STEP_S)
		waited_s += STEP_S
	assert_between(waited_s, WorldItem.THROW_S - 2.0 * STEP_S, WorldItem.THROW_S + 2.0 * STEP_S)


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
		var batter := RunSounds.new()
		var pitcher := RunSounds.new()
		_hear(batter)
		_hear(pitcher, TITA)
		_run(0.5)
		_pitch(row[0])
		assert_eq(results, [row[1]] as Array[AlBate.Result])
		for own: RunSounds in [batter, pitcher]:
			assert_eq(own.gains.has_meters(), row[1] != R.FOUL, "the hit tells the Animo it gives them both, and a foul gives none")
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


func test_the_catch_is_the_ball_that_came_down_there() -> void:
	_party([TITA, PEPE])
	var company := _hear(CompanySounds.new(), TITA)
	_run(0.5)
	# The host's player hits one far, and Tita one that is down long before it, in the hands of Pepe beside her.
	session.body(TITA).position = session.body(PEPE).position
	var far: Vector2 = HOME + Vector2(8.0 * TILE, 0.0)
	bate.batted.emit(HOST, COCO, far, 1.0, R.HIT)
	bate.batted.emit(TITA, COCO, session.body(PEPE).position, 0.5, R.HIT)
	_run(0.5)
	bate.caught.emit(PEPE)
	assert_eq(float(company.first(COMPANY.ball_out_id)[1]), 0.0, "Tita stands there, and it was her own ball")
	_run(0.5)
	session.spawn_pickup(COCO, 1, far)
	_run(0.1)
	assert_eq(company.ids().count(COMPANY.ball_falls_id), 1, "and the other one is heard to come down")


func test_with_a_friend_on_the_ground_nothing_makes_fun_of_it() -> void:
	for fights: bool in [false, true]:
		listeners.clear()
		_party([TITA, PEPE])
		var pepe := session.body(PEPE)
		pepe.meters.health = 0.0
		pepe.meters.downed = not fights
		pepe.meters.last_stand = fights
		var company := _hear(CompanySounds.new())
		_run(0.5)
		_pitch(0.0)
		_run(2.0)
		assert_eq(results, [R.HOMER] as Array[AlBate.Result])
		assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.hit_id, COMPANY.ball_falls_id] as Array[StringName], "a hit like any other")
		_hush()
		_pitch(0.0)
		# Put under it, and not walked there: farther at once than a step.
		session.body(TITA).position = bate._balls[0].spot + Vector2(0.0, TILE)
		_run(2.0)
		assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.hit_id, COMPANY.caught_id] as Array[StringName], "the out is a catch")
		session.body(TITA).position = HOME + Vector2(5.0 * TILE, 0.0)
		for nth: int in bate.tuning.strikes_out:
			_hush()
			_pitch(-0.6)
			_run(1.0)
			assert_eq(results, [R.STRIKE] as Array[AlBate.Result])
			assert_eq(company.ids(), [COMPANY.throw_id, COMPANY.ball_falls_id] as Array[StringName], "strike %d, and nobody whistles" % (nth + 1))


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


# As a guest has it: the word first, while their screen still shows the friend they watch, and what they drank after it.
func test_what_the_station_gave_is_told_once_even_to_whoever_still_watches_a_friend() -> void:
	_party([TITA, PEPE])
	var pepe := session.body(PEPE)
	var own := RunSounds.new()
	_hear(own, PEPE)
	var panel := METERS_HUD.instantiate() as MetersHud
	add_child_autofree(panel)
	panel.set_process(false)
	panel.gains_told = own.gains.has_meters
	var cues: Array[StringName] = []
	panel.hurt_cued.connect(func(id: StringName) -> void: cues.append(id))
	pepe.meters.thirst = 25.0
	pepe.taken = true
	IslandArrival.hold(pepe)
	session.watched = session.body(HOST)
	panel.bind(session.body(HOST).meters)
	_run(0.5)
	panel.step(STEP_S)
	_set_ashore(false)
	session.watched = null
	panel.bind(pepe.meters)
	_run(0.1)
	panel.step(STEP_S)
	pepe.meters.thirst = 70.0
	_run(STEP_S)
	panel.step(STEP_S)
	assert_eq(cues, NONE, "the launch told it")
	_run(ToldGains.TOLD_S)
	pepe.meters.thirst = 95.0
	panel.step(STEP_S)
	assert_eq(cues, [&"use_done"] as Array[StringName], "and what they drink themselves is heard")


func test_two_friends_set_ashore_at_once_come_in_one_launch() -> void:
	_party([TITA, PEPE])
	var mine := _hear(GuardSounds.new())
	var first := _hear(GuardSounds.new(), TITA)
	var second := _hear(GuardSounds.new(), PEPE)
	_run(GUARDS.settle_s + 0.2)
	for peer: int in [TITA, PEPE]:
		session.body(peer).taken = true
	_run(0.5)
	_hush()
	SinGasolina.of(session)._set_down(TITA, HOME, 1, true)
	_set_ashore(true)
	_run(3.0)
	assert_eq(mine.ids(), [GUARDS.launch_id] as Array[StringName])
	assert_eq(float(mine.shots[0][1]), GUARDS.launch_db)
	for own: Ear in [first, second]:
		assert_eq(own.ids(), [GUARDS.launch_id, GUARDS.jabita_id] as Array[StringName])
		assert_eq([own.shots[0][1], own.shots[0][2]], [0.0, 0.0], "their own launch, whoever is told first")
