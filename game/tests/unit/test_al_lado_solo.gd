extends GutTest
## al-lado (audio "A friend's blow and meal are heard", "A friend's catch is heard", "Getting up and being dragged are
## heard", "A lost signal is heard", "The dead who help are heard", "Pulling free is heard"): with exactly 1 player,
## offline, getting up and pulling at a grip, and nothing that is a friend's; then, in one session with no network,
## friends hurt, fed, fishing, asleep, dragged, gone silent, and dead and helping. Sound only.

const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
const TITA_AGAIN: int = 31
const HOME: Vector2 = Vector2(200.0, 200.0)
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch])

	func count(id: StringName) -> int:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id).size()

	func first(id: StringName) -> Array:
		for shot: Array in shots:
			if shot[0] == id:
				return shot
		return []


var ear: Ear
var session: CoopSession
var ground: GridTerrain
var hands: HandSounds
var company: CompanySounds
var alarms: AlarmSounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# The host's player and `others`, a tile apart on a beach, heard by `listener`.
func _party(others: Array[int], listener: int = HOST) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.set_process(false)
	session.set_physics_process(false)
	ground = GridTerrain.new()
	ground.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.BEACH)
	for peer: int in others:
		session._add_player(peer)
	var nth: int = 0
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		body.player_input.enabled = false
		body.auto_advance = false
		body.set_physics_process(false)
		body.terrain = ground
		body.position = HOME + Vector2(nth * TILE, 0.0)
		nth += 1
	hands = HandSounds.new()
	company = CompanySounds.new()
	alarms = AlarmSounds.new()
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	for node: Node in [hands, company, alarms]:
		(node.get(&"out") as CueOut).audio = ear
		add_child_autofree(node)
		node.set_process(false)
		node.call(&"bind", session, listener)
	ear.shots.clear()


func _step() -> void:
	hands.step(STEP_S)
	company.step(STEP_S)
	alarms.step(STEP_S)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		_step()


# Long enough here that what happens next is news.
func _settle() -> void:
	_run(COMPANY.settle_s + 2.0 * STEP_S)
	ear.shots.clear()


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


func _lose(peer: int, health: float) -> void:
	session.body(peer).meters.health -= health


# `peer` is hungry and thirsty and has `item` in the bag.
func _give(peer: int, item: StringName) -> int:
	var body := session.body(peer)
	body.meters.hunger = 40.0
	body.meters.thirst = 40.0
	assert_eq(body.inventory.add(item, 1), 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item:
			return i
	return -1


func test_every_sound_they_name_is_in_the_bank() -> void:
	assert_eq(HANDS.problems(), PackedStringArray())
	assert_eq(COMPANY.problems(), PackedStringArray())
	assert_eq(ALARMS.problems(), PackedStringArray())
	assert_eq(AnimaTuning.standard().problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	assert_eq(bank.entry(COMPANY.hurt_id).rumble, Vector2.ZERO, "a friend's blow does not shake this player's pad")
	for id: StringName in [ALARMS.signal_gone_id, ALARMS.signal_back_id]:
		assert_false(bank.entry(id).caption_es.is_empty(), "%s is written" % id)


# --- alone ----------------------------------------------------------------------------------------

func test_solo_getting_up_is_heard_once_and_not_from_the_dominoes() -> void:
	_party([])
	var body := session.body(HOST)
	_settle()
	body.rest_state = RestKeeper.State.SIESTA
	_step()
	assert_eq(_heard(), [&"lie_down"] as Array[StringName])
	body.rest_state = RestKeeper.State.AWAKE
	_run(1.0)
	assert_eq(ear.count(&"get_up"), 1)
	assert_almost_eq(float(ear.first(&"get_up")[1]), 0.0, 0.01)
	ear.shots.clear()
	body.rest_state = RestKeeper.State.DOMINO
	_step()
	body.rest_state = RestKeeper.State.AWAKE
	_step()
	assert_eq(_heard(), NONE)


func test_solo_whoever_a_blow_wakes_hears_the_blow() -> void:
	_party([])
	var body := session.body(HOST)
	_settle()
	body.rest_state = RestKeeper.State.SLEEP
	_step()
	ear.shots.clear()
	_lose(HOST, 12.0)
	body.rest_state = RestKeeper.State.AWAKE
	_run(1.0)
	assert_eq(ear.count(&"get_up"), 0)
	assert_eq(ear.count(&"mate_hurt"), 0, "and their own is the bars' to tell")


func test_solo_each_pull_at_a_grip_is_heard_and_a_held_key_is_one() -> void:
	_party([])
	var body := session.body(HOST)
	_settle()
	_press(body, true)
	_press(body, false)
	assert_eq(ear.count(&"grip_tug"), 0, "nothing holds them")
	body.set_gripped(true)
	for i: int in 3:
		_press(body, true)
		_press(body, false)
	assert_eq(ear.count(&"grip_tug"), 3)
	_press(body, true)
	_run(1.0)
	assert_eq(ear.count(&"grip_tug"), 4, "held down it is one pull")
	_press(body, false)
	body.set_gripped(false)
	_press(body, true)
	assert_eq(ear.count(&"grip_tug"), 4)


func test_mashing_is_a_rhythm_and_not_a_rattle() -> void:
	var tug: SoundData = (load(SoundBank.STANDARD_PATH) as SoundBank).entry(HANDS.tug_id)
	assert_gte(tug.min_interval_s, 0.15)
	assert_lt(tug.min_interval_s, 2.0 * PlayerInput.HOLD_TAP_TICKS / 60.0, "the pulses of a held key are all heard")
	assert_gte(tug.takes.size(), 1)


func _press(body: PlayerBody, down: bool) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, down)
	_step()


func test_solo_none_of_a_friends_sounds_are_heard() -> void:
	_party([])
	_settle()
	var slot: int = _give(HOST, &"crab_cooked")
	_step()
	assert_true(session.use_for(HOST, slot, 0, 0))
	_run(0.5)
	_lose(HOST, 30.0)
	session.body(HOST).net.net_silent = true
	_run(2.0)
	assert_eq(_heard(), NONE)
	assert_null(session.get_node_or_null(NodePath(AnimaView.NODE_NAME)))


# --- a friend's blow ------------------------------------------------------------------------------

func test_a_friends_blow_is_heard_at_once_from_their_side_and_a_big_one_is_lower() -> void:
	_party([TITA])
	_settle()
	_lose(TITA, 10.0)
	_step()
	assert_eq(ear.count(&"mate_hurt"), 1)
	var small: Array = ear.first(&"mate_hurt")
	assert_gt(float(small[2]), 0.0, "Tita is on the right")
	assert_eq(float(small[3]), 1.0)
	_run(1.0)
	assert_eq(_heard(), [&"mate_hurt"] as Array[StringName], "once")
	_lose(TITA, 30.0)
	_step()
	var big: Array = ear.first(&"mate_hurt")
	assert_gt(float(big[1]), float(small[1]))
	assert_lt(float(big[3]), 1.0)


func test_what_wears_a_friend_down_slowly_is_no_blow() -> void:
	_party([TITA])
	_settle()
	for i: int in 60:
		_lose(TITA, 0.2)
		_step()
	assert_eq(_heard(), NONE)


func test_a_friend_who_falls_is_one_sound() -> void:
	_party([TITA])
	_settle()
	session.body(TITA).meters.health = 0.0
	session.body(TITA).meters.downed = true
	_run(0.5)
	assert_eq(_heard(), [&"mate_down"] as Array[StringName])


func test_a_blow_that_takes_both_is_the_listeners_own() -> void:
	_party([TITA])
	_settle()
	_lose(TITA, 10.0)
	_lose(HOST, 10.0)
	_run(0.5)
	assert_eq(ear.count(&"mate_hurt"), 0)


func test_far_off_a_blow_is_not_heard() -> void:
	_party([TITA])
	session.body(TITA).position = HOME + Vector2(50.0 * TILE, 0.0)
	_settle()
	_lose(TITA, 10.0)
	_run(0.5)
	assert_eq(_heard(), NONE)


func test_whoever_watches_a_friend_reads_that_ones_blows_off_the_bars() -> void:
	_party([TITA, PEPE])
	_settle()
	session.body(HOST).meters.dead = true
	session.watched = session.body(TITA)
	_run(0.5)
	ear.shots.clear()
	_lose(TITA, 10.0)
	_run(0.5)
	assert_eq(ear.count(&"mate_hurt"), 0, "MetersHud shows Tita and says it")
	_lose(PEPE, 10.0)
	_run(0.5)
	assert_eq(ear.count(&"mate_hurt"), 1, "Pepe is beside her")


func test_whoever_joins_hears_nothing_old() -> void:
	_party([TITA])
	_step()
	# The host's word on how Tita is comes a moment after she is seen.
	_lose(TITA, 40.0)
	session.body(TITA).rest_state = RestKeeper.State.SIESTA
	session.body(TITA).net.net_silent = true
	_run(COMPANY.settle_s - 3.0 * STEP_S)
	assert_eq(ear.count(&"mate_hurt") + ear.count(&"lie_down") + ear.count(&"signal_gone"), 0)
	session.body(TITA).rest_state = RestKeeper.State.AWAKE
	_step()
	assert_eq(ear.count(&"get_up"), 0)


# --- a friend's meal ------------------------------------------------------------------------------

func test_a_friends_meal_is_heard_by_what_it_is() -> void:
	_party([TITA])
	_settle()
	for pair: Array in [[&"crab_cooked", &"munch"], [&"well_cup", &"drink_gulp"]]:
		var slot: int = _give(TITA, pair[0])
		_run(0.5)
		assert_true(session.use_for(TITA, slot, 0, 0), "%s" % pair[0])
		_step()
		assert_eq(ear.count(pair[1]), 1, "%s" % pair[0])
		assert_lt(float(ear.first(pair[1])[1]), 0.0, "softer than one's own")
		_run(1.0)
		assert_eq(_heard(), [pair[1]] as Array[StringName], "%s: once" % pair[0])


func test_a_friends_wound_dressed_is_heard_as_that() -> void:
	_party([TITA])
	_settle()
	var body := session.body(TITA)
	body.meters.set_status(DataEnums.Status.SUNBURN, true)
	var slot: int = _give(TITA, &"aloe")
	_run(0.5)
	assert_true(session.use_for(TITA, slot, 0, 0))
	_run(0.5)
	assert_eq(_heard(), [&"bandage"] as Array[StringName])


func test_food_that_hurts_is_one_sound() -> void:
	_party([TITA])
	_settle()
	var slot: int = _give(TITA, &"crab_cooked")
	_run(0.5)
	assert_true(session.use_for(TITA, slot, 0, 0))
	_lose(TITA, 8.0)
	_run(0.5)
	assert_eq(_heard(), [&"munch"] as Array[StringName])


func test_what_only_changes_hands_or_pockets_is_no_meal() -> void:
	_party([TITA])
	_settle()
	var slot: int = _give(TITA, &"crab_cooked")
	_run(1.0)
	var bag: Inventory = session.body(TITA).inventory
	var free: InventorySlot = bag.slots[slot + 1]
	free.item_id = bag.slots[slot].item_id
	free.count = bag.slots[slot].count
	free.uses_left = bag.slots[slot].uses_left
	bag.slots[slot].clear()
	session.body(TITA).meters.thirst = 80.0
	_run(1.0)
	assert_eq(_heard(), NONE, "moved to another pocket while she drinks at the shore")
	bag.remove_id(&"crab_cooked")
	_run(1.0)
	assert_eq(_heard(), NONE, "set down, and nobody ate it")


func test_a_friend_fed_by_another_is_heard_and_by_the_listener_is_not_heard_twice() -> void:
	_party([TITA, PEPE])
	_settle()
	for giver: int in [PEPE, HOST]:
		session.body(TITA).meters.set_status(DataEnums.Status.SUNBURN, true)
		var slot: int = _give(giver, &"aloe")
		session.body(TITA).meters.thirst = 40.0
		_run(1.0)
		ear.shots.clear()
		assert_true(session.use_for(giver, slot, 0, TITA), "%d dresses it" % giver)
		_run(0.5)
		assert_eq(ear.count(&"bandage"), 1 if giver == PEPE else 0, "the listener's own hands are heard as they do it")


func test_news_of_the_bag_and_of_the_meters_may_come_apart() -> void:
	_party([TITA])
	_settle()
	_give(TITA, &"crab_cooked")
	_run(0.5)
	session.body(TITA).meters.hunger = 70.0
	_run(0.2)
	assert_eq(ear.count(&"munch"), 0)
	session.body(TITA).inventory.remove_id(&"crab_cooked")
	_step()
	assert_eq(_heard(), [&"munch"] as Array[StringName])


# --- a friend's catch -----------------------------------------------------------------------------

func _fish(peer: int, prompt_id: StringName, takes_s: float) -> void:
	var body := session.body(peer)
	var thing := Interactable.new()
	thing.prompt_id = prompt_id
	thing.hold_time_s = takes_s
	session.add_child(thing)
	thing.global_position = body.global_position + Vector2(TILE, 0.0)
	for i: int in roundi(takes_s / STEP_S) - 1:
		body.interaction_hold.update(true, STEP_S, body, thing)
		_step()
	body.interaction_hold.update(false, STEP_S, body, null)
	thing.queue_free()


# What the host tells every peer to draw, seen all the way to the hands.
func _fly(peer: int, item: StringName) -> void:
	session.draw_take(item, session.body(peer).global_position + Vector2(20.0, 0.0), peer, true)
	for node: Node in session.get_children():
		if node is TakeFly:
			(node as TakeFly).set_process(false)
			for i: int in 8:
				if not node.is_queued_for_deletion():
					(node as TakeFly).step(STEP_S)
					_step()


func test_a_friends_fish_is_heard_as_it_reaches_their_hands() -> void:
	_party([TITA])
	_settle()
	_fish(TITA, &"net_cast", 1.0)
	_step()
	ear.shots.clear()
	_fly(TITA, &"fish_raw")
	assert_eq(ear.count(&"fish_landed"), 1)
	assert_lt(float(ear.first(&"fish_landed")[1]), 0.0)
	assert_gt(float(ear.first(&"fish_landed")[2]), 0.0)


func test_a_cup_dipped_in_the_sea_is_no_fish() -> void:
	_party([TITA])
	_settle()
	_fish(TITA, &"sea_scoop", 1.0)
	_step()
	_fly(TITA, &"seawater_cup")
	assert_eq(ear.count(&"sea_scoop"), 1, "the dip itself")
	assert_eq(ear.count(&"fish_landed"), 0)


func test_solo_ones_own_fish_is_heard_once_from_the_bag() -> void:
	_party([])
	_settle()
	_fish(HOST, &"net_cast", 1.0)
	session.body(HOST).inventory.add(Spoilage.tuning().cast_item_id, 1)
	_fly(HOST, &"fish_raw")
	assert_eq(ear.count(&"fish_landed"), 1)


# --- getting up, and dragged ----------------------------------------------------------------------

func test_a_friend_getting_up_is_softer_and_nobody_gets_up_who_fell() -> void:
	_party([TITA])
	_settle()
	var body := session.body(TITA)
	body.rest_state = RestKeeper.State.BED
	_step()
	ear.shots.clear()
	body.rest_state = RestKeeper.State.AWAKE
	_step()
	assert_eq(ear.count(&"get_up"), 1)
	assert_lt(float(ear.first(&"get_up")[1]), 0.0)
	body.rest_state = RestKeeper.State.SLEEP
	_step()
	ear.shots.clear()
	body.meters.downed = true
	body.rest_state = RestKeeper.State.AWAKE
	_step()
	assert_eq(ear.count(&"get_up"), 0)


# `by` walks `tiles` to the left with whoever they hold.
func _haul(who: PlayerBody, by: PlayerBody, tiles: float) -> void:
	for i: int in roundi(tiles * TILE / 3.0):
		by.position.x -= 3.0
		who.advance(STEP_S)
		_step()


func test_a_friend_dragged_scrapes_over_the_ground_and_stops_with_them() -> void:
	_party([TITA, PEPE])
	_settle()
	var tita := session.body(TITA)
	tita.meters.downed = true
	tita.set_downed(true)
	_run(0.5)
	ear.shots.clear()
	tita.drag_handle.use(session.body(PEPE))
	_haul(tita, session.body(PEPE), 6.0)
	assert_eq(tita.movement_state, MovementStep.Move.DRAGGED)
	assert_between(ear.count(&"body_drag"), 4, 6, "a slide every tile or so")
	ear.shots.clear()
	_run(1.0)
	assert_eq(ear.count(&"body_drag"), 0, "nobody pulls")
	tita.position.x += 100.0
	_step()
	assert_eq(ear.count(&"body_drag"), 0, "put somewhere, not dragged there")
	ground.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.SHALLOWS)
	_haul(tita, session.body(PEPE), 4.0)
	assert_eq(ear.count(&"body_drag"), 0, "it floats")


func test_a_captive_walks_and_does_not_slide() -> void:
	_party([TITA, PEPE])
	_settle()
	var tita := session.body(TITA)
	tita.set_captive(true, session.body(PEPE))
	_haul(tita, session.body(PEPE), 6.0)
	assert_eq(ear.count(&"body_drag"), 0)


# --- the signal -----------------------------------------------------------------------------------

func test_a_signal_lost_is_heard_once_however_it_goes_and_once_when_it_is_back() -> void:
	_party([TITA])
	session.body(TITA).position = HOME + Vector2(50.0 * TILE, 0.0)
	_settle()
	session.body(TITA).net.net_silent = true
	_run(1.0)
	assert_eq(ear.count(&"signal_gone"), 1, "however far they are")
	assert_gt(float(ear.first(&"signal_gone")[2]), 0.0, "from their side")
	assert_eq(float(ear.first(&"signal_gone")[1]), 0.0)
	session._on_peer_disconnected(TITA)
	_run(1.0)
	assert_true(session.is_dropped(TITA))
	assert_eq(_heard(), [&"signal_gone"] as Array[StringName], "given up is the same signal lost")
	session._dropped.erase(TITA)
	session.body(TITA).net.net_dropped = false
	session.body(TITA).set_downed(false)
	session._rebind_body(TITA, TITA_AGAIN)
	_run(1.0)
	assert_eq(_heard(), [&"signal_back"] as Array[StringName], "her place was kept")


func test_a_silence_that_ends_is_a_signal_back() -> void:
	_party([TITA])
	_settle()
	session.body(TITA).net.net_silent = true
	_run(0.5)
	session.body(TITA).net.net_silent = false
	_run(1.0)
	assert_eq(_heard(), [&"signal_gone", &"signal_back"] as Array[StringName])


func test_whoever_never_comes_back_makes_no_second_sound() -> void:
	_party([TITA])
	_settle()
	session._on_peer_disconnected(TITA)
	_run(0.5)
	assert_eq(_heard(), [&"signal_gone"] as Array[StringName])
	session._dropped.erase(TITA)
	session._remove_player(TITA)
	_run(3.0)
	assert_eq(ear.count(&"signal_back"), 0)


func test_a_guest_hears_the_hosts_signal_go_and_come_back() -> void:
	_party([TITA], TITA)
	_settle()
	var net: PlayerNet = session.body(TITA).net
	net.role = PlayerNet.Role.PREDICTED
	net.silent_s = PlayerNet.SILENCE_S + 0.1
	_run(3.0)
	assert_eq(_heard(), [&"signal_gone"] as Array[StringName], "the line is shown again every second, the sound is not")
	net.silent_s = 0.0
	_run(1.0)
	assert_eq(_heard(), [&"signal_back"] as Array[StringName])


# --- the dead who help ----------------------------------------------------------------------------

func test_a_point_and_a_nudge_are_heard_softly_from_the_mark() -> void:
	_party([TITA])
	var view := AnimaView.of(session)
	view.out.audio = ear
	var right := HOME + Vector2(6.0 * TILE, 0.0)
	var left := HOME - Vector2(6.0 * TILE, 0.0)
	session.anima_shown.emit(TITA, Anima.Act.POINT, right, right)
	assert_eq(ear.count(&"anima_point"), 1)
	assert_gt(float(ear.first(&"anima_point")[2]), 0.0)
	session.anima_shown.emit(TITA, Anima.Act.NUDGE, right, left)
	assert_eq(ear.count(&"anima_nudge"), 1)
	assert_lt(float(ear.first(&"anima_nudge")[2]), 0.0, "where the thing came to rest")
	ear.shots.clear()
	session.anima_shown.emit(TITA, Anima.Act.WARN, right, left)
	session.anima_shown.emit(TITA, Anima.Act.POINT, HOME + Vector2(60.0 * TILE, 0.0), HOME)
	assert_eq(_heard(), NONE, "the warning has its own gust, and a mark out of hearing is not heard")


# --- and nothing changes --------------------------------------------------------------------------

func test_listening_changes_nothing() -> void:
	_party([TITA, PEPE])
	_settle()
	var before: Array = []
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		before.append([body.position, body.meters.health, body.meters.hunger, body.inventory.to_net(), body.rest_state, body.capture_code()])
	seed(77)
	var dice: int = randi()
	seed(77)
	_run(3.0)
	assert_eq(randi(), dice, "none of the game's dice are thrown")
	var after: Array = []
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		after.append([body.position, body.meters.health, body.meters.hunger, body.inventory.to_net(), body.rest_state, body.capture_code()])
	assert_eq(after, before)
