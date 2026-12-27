extends GutTest
## un-no-tambien-se-oye (audio "A press that gets a no is heard", "The last strength in the water is heard", "A friend's
## drink is a swallow") in one session with others and no network: what a friend holds out to somebody with a full bag is
## one swallow, when it gets there, and softer for whoever only looks on; what the dead ask for and do not get is a no to
## them alone; and whoever runs out of strength in the water is heard by nobody but themselves. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const A := Anima.Act
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
const TILE: float = 16.0
const STEP_S: float = 0.1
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

	# What was heard since the last look.
	func ids() -> Array[StringName]:
		var list: Array[StringName] = []
		for shot: Array in shots:
			list.append(shot[0])
		shots.clear()
		return list


var session: CoopSession
var now_s: float = 100.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	now_s = 100.0


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# The host's player and `others` on a bare beach, moved by nobody.
func _beach(others: Array[int]) -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	add_child_autofree(session)
	session.clock = func() -> float: return now_s
	session.start()
	for id: int in others:
		session._add_player(id)
	for id: int in session.peer_ids():
		var body: PlayerBody = session.body(id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.set_physics_process(false)
		body.terrain = ground
		body.global_position = HERE


# A listener of `peer`'s own hands, settled.
func _hands_of(peer: int) -> HandSounds:
	var hands := HandSounds.new()
	var ear := Ear.new()
	add_child_autofree(ear)
	hands.out.audio = ear
	add_child_autofree(hands)
	hands.set_process(false)
	hands.bind(session, peer)
	_run(hands, HANDS.settle_s + STEP_S)
	ear.ids()
	return hands


func _ear(hands: HandSounds) -> Ear:
	return hands.out.audio as Ear


func _run(hands: HandSounds, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		now_s += STEP_S
		hands.step(STEP_S)


# --- a drink from a friend's hand -----------------------------------------------------------------

# `peer` has no room for one thing more and a throat for all of a cup.
func _full_and_thirsty(peer: int) -> void:
	var to: PlayerBody = session.body(peer)
	for slot: InventorySlot in to.inventory.slots:
		slot.item_id = &"knife"
		slot.count = 1
	to.meters.thirst = 20.0


# The flights under way end now: how many there were.
func _it_gets_there() -> int:
	var flying: int = 0
	for node: Node in session.get_children():
		var fly := node as TakeFly
		if fly != null and not fly.is_queued_for_deletion():
			flying += 1
			fly.step(10.0)
	return flying


func test_a_drink_from_the_hand_is_one_swallow_when_the_cup_is_there() -> void:
	_beach([TITA, PEPE])
	var gives := _hands_of(HOST)
	var drinks := _hands_of(TITA)
	var looks_on := _hands_of(PEPE)
	session.body(HOST).inventory.add(&"rain_cup", 2)
	_full_and_thirsty(TITA)
	watch_signals(session)
	assert_eq(session.give_for(HOST, 0, TITA), HandOver.Reason.OK)
	assert_signal_emitted(session, "item_sipped")
	assert_gt(session.body(TITA).meters.thirst, 40.0)
	var all: Array[HandSounds] = [gives, drinks, looks_on]
	for hands: HandSounds in all:
		_run(hands, 0.2)
		assert_eq(_ear(hands).shots, [], "it is on its way: nobody has swallowed yet, and nothing was handed over")
	assert_eq(_it_gets_there(), 1, "one cup")
	assert_eq(_ear(gives).shots, [[&"drink_gulp", 0.0]], "whoever holds it out has it before them")
	assert_eq(_ear(drinks).shots, [[&"drink_gulp", 0.0]], "and whoever drinks, their own throat")
	assert_eq(_ear(looks_on).shots, [[&"drink_gulp", HANDS.mate_db]], "softer to whoever looks on")
	for hands: HandSounds in all:
		_ear(hands).shots.clear()
		_run(hands, 2.0)
		assert_eq(_ear(hands).ids(), NONE, "once")


# CompanySounds tells what a friend beside them eats and drinks: not this, which HandSounds has told.
func test_whoever_looks_on_hears_one_swallow_and_not_two() -> void:
	_beach([TITA, PEPE])
	var looks_on := _hands_of(PEPE)
	session.body(HOST).inventory.add(&"rain_cup", 1)
	_full_and_thirsty(TITA)
	var company := CompanySounds.new()
	company.out.audio = _ear(looks_on)
	add_child_autofree(company)
	company.set_process(false)
	company.bind(session, PEPE)
	var live := func(seconds: float) -> void:
		for i: int in roundi(seconds / STEP_S):
			_run(looks_on, STEP_S)
			company.step(STEP_S)
	live.call(company.tuning.settle_s + 1.0)
	_ear(looks_on).ids()
	assert_eq(session.give_for(HOST, 0, TITA), HandOver.Reason.OK)
	live.call(company.tuning.meal_within_s + STEP_S)
	assert_eq(_it_gets_there(), 1)
	live.call(company.tuning.meal_within_s + 1.0)
	assert_eq(_ear(looks_on).ids(), [HANDS.sip_id] as Array[StringName])


func test_one_thrown_from_further_leaves_a_hand_first() -> void:
	_beach([TITA, PEPE])
	session.body(TITA).global_position = HERE + Vector2(4.0 * TILE, 0.0)
	var all: Array[HandSounds] = [_hands_of(HOST), _hands_of(TITA), _hands_of(PEPE)]
	session.body(HOST).inventory.add(&"rain_cup", 1)
	_full_and_thirsty(TITA)
	assert_eq(session.toss_for(HOST, 0, TITA), HandOver.Reason.OK)
	var thrown: Array[Array] = []
	for hands: HandSounds in all:
		thrown.append(_ear(hands).shots.duplicate())
		assert_eq(_ear(hands).ids(), [&"throw_out"] as Array[StringName], "out of the hand that throws it")
	assert_almost_eq(float(thrown[2][0][1]), float(thrown[0][0][1]) + HANDS.mate_db, 0.01, "and softer to whoever looks on from there")
	assert_eq(_it_gets_there(), 1)
	for hands: HandSounds in all:
		assert_eq(_ear(hands).ids(), [&"drink_gulp"] as Array[StringName], "and down")
		_run(hands, 2.0)
		assert_eq(_ear(hands).ids(), NONE)


func test_what_is_taken_up_and_not_drunk_is_handed_over_as_ever() -> void:
	_beach([TITA])
	var drinks := _hands_of(TITA)
	session.body(HOST).inventory.add(&"rain_cup", 2)
	assert_eq(session.give_for(HOST, 0, TITA), HandOver.Reason.OK, "room in the bag")
	assert_eq(_ear(drinks).ids(), [HANDS.hand_over_id] as Array[StringName])
	_it_gets_there()
	assert_does_not_have(_ear(drinks).ids(), HANDS.sip_id, "it is in the bag, and nobody drank")
	# What they pick up right after a drink is no second one.
	_full_and_thirsty(TITA)
	assert_eq(session.give_for(HOST, 0, TITA), HandOver.Reason.OK)
	var other := TakeFly.new()
	other.target = session.body(TITA)
	session.add_child(other)
	assert_eq(_it_gets_there(), 2)
	assert_eq(_ear(drinks).ids(), [HANDS.sip_id] as Array[StringName])


func test_out_of_hearing_nobody_hears_them_drink() -> void:
	_beach([TITA, PEPE])
	session.body(PEPE).global_position = HERE + Vector2(80.0 * TILE, 0.0)
	var far := _hands_of(PEPE)
	session.body(HOST).inventory.add(&"rain_cup", 1)
	_full_and_thirsty(TITA)
	assert_eq(session.give_for(HOST, 0, TITA), HandOver.Reason.OK)
	_it_gets_there()
	assert_eq(_ear(far).ids(), NONE)


func test_the_friend_who_drinks_hears_no_cue_of_their_bars_with_it() -> void:
	_beach([TITA])
	for told: bool in [true, false]:
		_full_and_thirsty(TITA)
		var gains := ToldGains.new()
		gains.bind(session, TITA)
		var meters := METERS_SCENE.instantiate() as MetersHud
		add_child_autofree(meters)
		meters.set_process(false)
		meters.bind(session.body(TITA).meters)
		if told:
			meters.gains_told = gains.has_meters
		var cued: Array[StringName] = []
		meters.hurt_cued.connect(func(id: StringName) -> void: cued.append(id))
		for i: int in 10:
			gains.step(now_s)
			meters.step(STEP_S)
			now_s += STEP_S
		cued.clear()
		session.body(HOST).inventory.add(&"rain_cup", 1)
		assert_eq(session.give_for(HOST, 0, TITA), HandOver.Reason.OK)
		for i: int in 5:
			gains.step(now_s)
			meters.step(STEP_S)
			now_s += STEP_S
		assert_eq(cued, NONE if told else [&"use_done"] as Array[StringName], "the gulp is what tells of it" if told else "which the bars would have said over it")
		_it_gets_there()


# --- what the dead ask for ------------------------------------------------------------------------

# The host's player is dead and watches Tita, who lives: their keys.
func _dead_and_watching() -> AnimaControl:
	_beach([TITA])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.refresh()
	session.body(HOST).meters._die(DeathCause.OTHER)
	hud.spectate.update()
	return hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl


func test_what_the_dead_ask_for_too_soon_is_a_soft_no_to_them() -> void:
	var keys: AnimaControl = _dead_and_watching()
	assert_true(keys.active())
	var dead := _hands_of(HOST)
	var alive := _hands_of(TITA)
	keys.asks.connect(dead.anima_asked)
	assert_true(keys.ask(A.POINT))
	_run(dead, 2.0)
	assert_eq(_ear(dead).ids(), NONE, "everybody sees the mark: that is a yes")
	# Again at once, three times, while the mark is still warm.
	for i: int in 3:
		keys.ask(A.POINT)
	_run(dead, HANDS.asked_wait_s - STEP_S)
	var early: Array[StringName] = _ear(dead).ids()
	_run(dead, STEP_S * 2.0)
	var late: Array[Array] = _ear(dead).shots.duplicate()
	assert_eq(early, NONE, "it may still come")
	assert_eq(late, [[HANDS.no_id, HANDS.asked_no_db]], "one no for all three, and softer than to the living")
	_ear(dead).shots.clear()
	_run(dead, 3.0)
	assert_eq(_ear(dead).ids(), NONE)
	_run(alive, 3.0)
	assert_eq(_ear(alive).ids(), NONE, "nobody else hears what the host said no to")


func test_a_warning_with_nothing_to_warn_of_is_a_no() -> void:
	var keys: AnimaControl = _dead_and_watching()
	var dead := _hands_of(HOST)
	keys.asks.connect(dead.anima_asked)
	assert_true(keys.ask(A.WARN))
	_run(dead, 1.0)
	assert_eq(_ear(dead).ids(), [HANDS.no_id] as Array[StringName], "there is no threat there")


# de-cangrejo: the same key and the same warning, with claws.
func test_a_crab_that_snaps_at_nothing_hears_a_no() -> void:
	var keys: AnimaControl = _dead_and_watching()
	var dead := _hands_of(HOST)
	keys.asks.connect(dead.anima_asked)
	var crabs := Cangrejos.of(session)
	crabs.set_physics_process(false)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.COME, TITA))
	crabs.step(0.2)
	assert_true(keys.as_crab())
	_run(dead, 1.0)
	_ear(dead).ids()
	assert_true(keys.ask(A.WARN))
	_run(dead, 1.0)
	assert_eq(_ear(dead).shots, [[HANDS.no_id, HANDS.asked_no_db]], "there is no threat there")
	_ear(dead).ids()
	var at: Vector2 = session.body(TITA).position + Vector2(32.0, 0.0)
	session.spawn_creature(GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData, at).set_physics_process(false)
	assert_true(keys.ask(A.WARN))
	_run(dead, 1.0)
	assert_does_not_have(_ear(dead).ids(), HANDS.no_id, "the claws go up: that is a yes")
	# To look for something to carry, and to joke, are no asks of an ánima's.
	for act: int in [A.POINT, A.NUDGE]:
		keys.ask(act)
	_run(dead, 1.0)
	assert_does_not_have(_ear(dead).ids(), HANDS.no_id)


func test_a_friends_answer_is_not_ones_own() -> void:
	_beach([TITA, PEPE])
	var dead := _hands_of(TITA)
	dead.anima_asked(A.POINT)
	session.anima_shown.emit(PEPE, A.POINT, HERE, HERE)
	session.anima_shown.emit(TITA, A.NUDGE, HERE, HERE)
	_run(dead, 1.0)
	assert_eq(_ear(dead).ids(), [HANDS.no_id] as Array[StringName])
	dead.anima_asked(A.POINT)
	session.anima_shown.emit(TITA, A.POINT, HERE, HERE)
	_run(dead, 1.0)
	assert_eq(_ear(dead).ids(), NONE)


# --- the last strength in the water ---------------------------------------------------------------

func test_nobody_hears_a_friend_run_out_of_breath() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 300.0)
	var ears: Array[Ear] = []
	var listeners: Array[AlarmSounds] = []
	for peer: int in [1, 2]:
		var alarms := AlarmSounds.new()
		ears.append(Ear.new())
		add_child_autofree(ears.back())
		alarms.out.audio = ears.back()
		alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
		add_child_autofree(alarms)
		alarms.set_process(false)
		alarms.bind(crossing.session(), peer)
		listeners.append(alarms)
	var live := func(seconds: float) -> void:
		for i: int in roundi(seconds / STEP_S):
			for alarms: AlarmSounds in listeners:
				alarms.step(STEP_S)
	live.call(ALARMS.settle_s + STEP_S)
	for ear: Ear in ears:
		ear.ids()
	crossing.throw_in(2)
	crossing.body_of(2).meters.energy = 5.0
	live.call(3.0)
	assert_eq(ears[1].ids(), [&"out_of_breath"] as Array[StringName], "whoever is in the water")
	assert_eq(ears[0].ids(), NONE, "and not whoever stands on the deck")


# --- whoever comes back to a run already going ----------------------------------------------------

# A listener of `peer`'s own body in `run`, bound just now.
func _alarms_of(run: CoopSession, peer: int) -> AlarmSounds:
	var alarms := AlarmSounds.new()
	var ear := Ear.new()
	add_child_autofree(ear)
	alarms.out.audio = ear
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(alarms)
	alarms.set_process(false)
	alarms.bind(run, peer)
	return alarms


func _live(alarms: AlarmSounds, seconds: float) -> Array[StringName]:
	for i: int in roundi(seconds / STEP_S):
		alarms.step(STEP_S)
	return (alarms.out.audio as Ear).ids()


func test_whoever_comes_back_in_the_water_is_told_as_soon_as_news_counts() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 300.0)
	crossing.throw_in(2)
	crossing.body_of(2).meters.energy = crossing.tuning.pace_drain_per_s * 7.0
	var back := _alarms_of(crossing.session(), 2)
	assert_eq(_live(back, ALARMS.settle_s - STEP_S), NONE, "what was so already is no news yet")
	assert_eq(_live(back, 1.0), [ALARMS.winded_id] as Array[StringName], "but they may still climb out")
	assert_eq(_live(back, 5.0), NONE, "once")


# A guest's copy of their own body shows a rested player until the host's first word of it.
func test_how_tired_they_were_before_they_came_is_no_news() -> void:
	_beach([TITA])
	var fade := FADE_SCENE.instantiate() as ScreenFade
	add_child_autofree(fade)
	fade.set_process(false)
	for lands_s: float in [1.0, 3.0]:
		fade.cover(Color.BLACK)
		fade.opening = true
		session.body(TITA).meters.energy = 100.0
		var back := _alarms_of(session, TITA)
		var under: Array[StringName] = _live(back, lands_s)
		session.body(TITA).meters.energy = 18.0
		under.append_array(_live(back, 4.0 - lands_s))
		assert_true(fade.is_busy())
		fade.advance(fade.tuning.safety_s)
		assert_false(fade.is_busy())
		assert_eq(under + _live(back, 3.0), NONE, "it lands %d s in, under the dark they arrive by" % roundi(lands_s))
		session.body(TITA).meters.energy = 100.0
		_live(back, 1.0)
		session.body(TITA).meters.energy = 18.0
		assert_eq(_live(back, 1.0), [ALARMS.tired_id] as Array[StringName], "and the next time it is")
