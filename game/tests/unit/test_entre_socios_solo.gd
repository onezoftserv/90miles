extends GutTest
## entre-socios (audio "The raft's ropes and the tow are heard", "What friends do together is heard"): with exactly 1
## player, offline, the ropes pulled by one pair of hands, the blow they take and a raft in tow; then, in one session
## with no network, a second pair of hands, throws, the hand game and somebody new. Alone none of that is heard.
## Sound only.

const SEA: SeaSoundTuning = preload("res://resources/sea_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const K := CrossingBeat.Kind
const H := Suertes.Hand
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
const HOME: Vector2 = Vector2(200.0, 200.0)
const TILE: float = 16.0
const STEP_S: float = 0.1


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan].
	var shots: Array[Array] = []

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan])

	func count(id: StringName) -> int:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id).size()

	func first(id: StringName) -> Array:
		for shot: Array in shots:
			if shot[0] == id:
				return shot
		return []


## A finished raft on the beach, as RaftTow knows one.
class Beached extends Node2D:
	var integrity: float = 90.0


var ear: Ear
var sounds: SeaSounds
var company: CompanySounds
var session: CoopSession
var now_s: float = 100.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	now_s = 100.0
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _at_sea(crossing: Crossing) -> void:
	sounds = SeaSounds.new()
	sounds.out.audio = ear
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(crossing.session(), HOST)
	ear.shots.clear()


# `seconds` of the crossing, heard at every step.
func _ride(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		CrossingRig.run(crossing, STEP_S)
		sounds.step(STEP_S)


# The rider `peer` walks to rope `index` and holds interact there.
func _take(crossing: Crossing, peer: int, index: int) -> void:
	var body := crossing.body_of(peer)
	body.global_position = crossing.ropes.spot_of(crossing, index)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	crossing.ropes.pull(crossing, peer, index)


# The host's player and `others`, side by side ashore, heard by `listener`.
func _party(others: Array[int], listener: int = HOST) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.clock = func() -> float: return now_s
	session.start()
	var ground := GridTerrain.new()
	ground.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.BEACH)
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.set_physics_process(false)
		body.terrain = ground
		body.position = HOME
	Suertes.of(session).set_physics_process(false)
	company = CompanySounds.new()
	company.out.audio = ear
	add_child_autofree(company)
	company.set_process(false)
	company.bind(session, listener)
	ear.shots.clear()


func _listen(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		company.step(STEP_S)


func test_every_sound_they_name_is_in_the_bank() -> void:
	assert_eq(SEA.problems(), PackedStringArray())
	assert_eq(COMPANY.problems(), PackedStringArray())
	assert_eq(COMPANY.missed_after_s, WorldItem.FLY_S, "what falls is heard when it is seen to")
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [SEA.rope_haul_id, SEA.rope_tight_id, SEA.ropes_held_id, SEA.tow_id, COMPANY.throw_id, COMPANY.caught_id, COMPANY.missed_id, COMPANY.dare_id, COMPANY.count_id, COMPANY.shown_id, COMPANY.lost_id, COMPANY.draw_id, COMPANY.stowaway_id, COMPANY.newcomer_id]:
		assert_not_null(bank.entry(id), "%s is in the sound bank" % id)


# --- the ropes and the tow, alone -----------------------------------------------------------------

func test_solo_a_rope_is_heard_pulled_and_made_fast_once() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	_at_sea(crossing)
	_ride(crossing, 2.0)
	assert_eq(ear.count(&"rope_haul"), 0, "nobody pulls")
	_take(crossing, HOST, 0)
	_ride(crossing, crossing.ropes.tuning.alone_s + 1.0)
	assert_between(ear.count(&"rope_haul"), 6, 7, "a pull every second or so, not a rattle")
	assert_eq(ear.count(&"rope_tight"), 1)
	assert_gt(ear.shots.find(ear.first(&"rope_tight")), ear.shots.find(ear.first(&"rope_haul")))
	ear.shots.clear()
	_ride(crossing, 5.0)
	assert_eq(ear.count(&"rope_haul") + ear.count(&"rope_tight"), 0, "and then it stays quiet")


func test_solo_letting_go_and_taking_it_again_is_not_a_rattle() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	_at_sea(crossing)
	for i: int in 10:
		_take(crossing, HOST, 0)
		_ride(crossing, STEP_S)
		crossing.ropes.let_go(crossing, HOST)
		_ride(crossing, STEP_S)
	assert_lte(ear.count(&"rope_haul"), 2)


func test_solo_the_blow_that_tight_ropes_take_is_heard_and_a_slack_one_is_not() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(12.0, K.SQUALL), CrossingBeat.create(30.0, K.SQUALL)] as Array[RefCounted])
	_at_sea(crossing)
	_take(crossing, HOST, 0)
	_ride(crossing, 20.0)
	assert_eq(ear.count(&"rope_tight"), 1)
	assert_eq(ear.count(&"ropes_held"), 1)
	assert_eq(ear.count(&"hit_big"), 1, "over the blow itself")
	_ride(crossing, 20.0)
	assert_eq(ear.count(&"ropes_held"), 1, "slack ropes take nothing")
	assert_eq(ear.count(&"hit_big"), 2)


func test_solo_the_blow_that_breaks_the_raft_is_no_joke() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(12.0, K.SQUALL)] as Array[RefCounted])
	_at_sea(crossing)
	_take(crossing, HOST, 0)
	_ride(crossing, 10.0)
	assert_eq(ear.count(&"rope_tight"), 1)
	crossing.integrity.value = 5.0
	_ride(crossing, 10.0)
	assert_false(crossing.integrity.intact())
	assert_eq(crossing.ropes.held, 1, "the rope did take its share")
	assert_eq(ear.count(&"raft_break"), 1)
	assert_eq(ear.count(&"ropes_held"), 0)


func test_a_guests_rope_put_a_hair_back_is_not_made_fast_twice() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	_at_sea(crossing)
	for tight: float in [1.0, 0.97, 1.0]:
		crossing.ropes.pulled[1] = tight
		sounds.step(STEP_S)
	assert_eq(ear.count(&"rope_tight"), 1)
	for tight: float in [0.0, 1.0]:
		crossing.ropes.pulled[1] = tight
		sounds.step(STEP_S)
	assert_eq(ear.count(&"rope_tight"), 2, "after a blow it is work again")


func test_whoever_joins_hears_nothing_old() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	crossing.ropes.pulled[1] = 1.0
	crossing.ropes.held = 3
	_at_sea(crossing)
	sounds.step(STEP_S)
	assert_eq(ear.count(&"rope_tight") + ear.count(&"ropes_held"), 0)


func test_solo_a_raft_in_tow_creaks_now_and_then_while_the_boat_is_whole() -> void:
	var crossing := CrossingRig.make(self, &"wreck_repair", 1, 100.0, 300.0)
	_at_sea(crossing)
	_ride(crossing, 30.0)
	assert_eq(ear.count(&"tow_creak"), 0, "nothing astern")
	var raft := Beached.new()
	raft.name = "Raft"
	raft.set_meta(&"recipe_id", &"raft")
	crossing.session().add_child(raft)
	crossing.body_of(HOST).left_island = true
	_ride(crossing, 60.0)
	assert_between(ear.count(&"tow_creak"), 4, 9)
	ear.shots.clear()
	crossing.integrity.hit(500.0)
	_ride(crossing, 20.0)
	assert_eq(ear.count(&"tow_creak"), 0, "it goes with the boat")


func test_two_pull_faster_and_your_own_hands_are_louder() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0)
	_at_sea(crossing)
	crossing.body_of(HOST).global_position = crossing.deck_center()
	_take(crossing, 2, 0)
	_ride(crossing, 5.2)
	var alone: int = ear.count(&"rope_haul")
	var theirs: float = ear.first(&"rope_haul")[1]
	ear.shots.clear()
	_take(crossing, 2, 1)
	_take(crossing, HOST, 1)
	_ride(crossing, 2.8)
	assert_gt(ear.count(&"rope_haul") / 2.8, alone / 5.2)
	assert_gt(float(ear.first(&"rope_haul")[1]), theirs)


# --- among friends --------------------------------------------------------------------------------

func test_a_throw_is_heard_where_it_leaves_and_where_it_lands() -> void:
	_party([TITA])
	session.body(TITA).position = HOME + Vector2(5.0 * TILE, 0.0)
	session.body(HOST).inventory.add(&"coco", 2)
	assert_eq(session.toss_for(HOST, 0, TITA), HandOver.Reason.OK)
	assert_eq(ear.count(COMPANY.throw_id), 1)
	_listen(0.2)
	assert_eq(ear.count(&"toss_caught"), 0, "it is in the air")
	_listen(0.3)
	assert_eq(ear.count(&"toss_caught"), 1)
	assert_gt(float(ear.first(&"toss_caught")[2]), 0.0, "in Tita's hands, on the right")
	session.body(TITA).rest_state = 1
	assert_eq(session.toss_for(HOST, 0, TITA), HandOver.Reason.OK)
	_listen(0.2)
	assert_eq(ear.count(&"toss_missed"), 0)
	_listen(0.4)
	assert_eq(ear.count(&"toss_missed"), 1, "on the head of somebody asleep")
	assert_eq(ear.count(&"toss_caught"), 1)


func test_a_third_friend_hears_the_throw_softer_and_from_its_side() -> void:
	_party([TITA, PEPE], PEPE)
	session.body(TITA).position = HOME + Vector2(4.0 * TILE, 0.0)
	session.body(HOST).inventory.add(&"coco", 2)
	assert_eq(session.toss_for(HOST, 0, TITA), HandOver.Reason.OK)
	assert_almost_eq(float(ear.first(COMPANY.throw_id)[1]), COMPANY.others_db, 0.01, "it leaves the hands right beside him")
	_listen(0.6)
	assert_eq(ear.count(&"toss_caught"), 1)
	var theirs: Array = ear.first(&"toss_caught")
	assert_gt(float(theirs[2]), 0.0, "on the right")
	session.body(TITA).rest_state = 1
	session.toss_for(HOST, 0, TITA)
	_listen(0.6)
	assert_eq(ear.count(&"toss_missed"), 1)
	assert_gt(float(ear.first(&"toss_missed")[2]), 0.0, "from the side of whoever was asleep")
	session.body(TITA).rest_state = 0
	session.body(TITA).inventory.add(&"coco", 1)
	ear.shots.clear()
	session.body(HOST).position = HOME + Vector2(8.0 * TILE, 0.0)
	session.body(TITA).position = HOME + Vector2(4.0 * TILE, 0.0)
	session.body(PEPE).position = HOME
	company.local_peer = TITA
	session.toss_for(TITA, 0, HOST)
	assert_almost_eq(float(ear.first(COMPANY.throw_id)[1]), 0.0, 0.01, "and whoever throws hears it whole")


func test_what_a_friend_throws_is_no_pick_up_and_breaks_nothing() -> void:
	_party([TITA])
	session.body(TITA).position = HOME + Vector2(4.0 * TILE, 0.0)
	var bags := RunSounds.new()
	bags.audio = AudioManager
	add_child_autofree(bags)
	bags.set_process(false)
	bags.settle_s = 0.0
	bags.bind(session, HOST)
	var picked: Array[StringName] = []
	var note := func(id: StringName) -> void: picked.append(id)
	AudioManager.sfx_played.connect(note)
	session.body(TITA).inventory.add(&"coco", 1)
	assert_eq(session.toss_for(TITA, 0, HOST), HandOver.Reason.OK)
	bags.step(STEP_S)
	assert_eq(session.body(HOST).inventory.count_id(&"coco"), 1)
	assert_eq(picked.count(&"pickup"), 0, "it is heard when it gets here, and that is the clap")
	AudioManager.reset_guard()
	for i: int in 10:
		bags.step(STEP_S)
	session.body(HOST).inventory.add(&"coco", 1)
	bags.step(STEP_S)
	assert_eq(picked.count(&"pickup"), 1, "what one picks up is heard as always")
	AudioManager.sfx_played.disconnect(note)


func test_the_hand_game_is_heard_from_the_dare_to_its_end() -> void:
	_party([TITA])
	var hands := Suertes.of(session)
	hands.answer_dare(TITA, HOST)
	assert_eq(ear.count(&"hand_dare"), 1)
	hands.answer_dare(HOST, TITA)
	assert_eq(ear.count(&"hand_count"), 1)
	hands.answer_hand(HOST, H.ROCK)
	assert_eq(ear.count(&"hand_shown"), 0, "nobody hears a choice made in secret")
	hands.answer_hand(TITA, H.ROCK)
	hands.step(0.1)
	assert_eq(ear.count(&"hand_shown"), 1)
	hands.step(hands.tuning.show_s)
	assert_eq(ear.count(&"hand_count"), 2, "a draw goes again")
	hands.answer_hand(HOST, H.PAPER)
	hands.answer_hand(TITA, H.ROCK)
	hands.step(0.1)
	hands.step(hands.tuning.show_s)
	assert_eq(ear.count(&"hand_lost"), 1)
	assert_eq(ear.count(&"hand_draw"), 0)
	var order: Array = ear.shots.map(func(shot: Array) -> StringName: return shot[0])
	assert_eq(order, [&"hand_dare", &"hand_count", &"hand_shown", &"hand_count", &"hand_shown", &"hand_lost"])
	assert_eq(float(ear.first(&"hand_lost")[1]), float(ear.first(&"hand_dare")[1]), "whoever won hears it whole")


func test_a_last_draw_is_heard_and_nobody_lost() -> void:
	_party([TITA])
	var hands := Suertes.of(session)
	hands.answer_dare(TITA, HOST)
	hands.answer_dare(HOST, TITA)
	for i: int in hands.tuning.rounds:
		hands.answer_hand(HOST, H.ROCK)
		hands.answer_hand(TITA, H.ROCK)
		hands.step(0.1)
		hands.step(hands.tuning.show_s)
	assert_eq(ear.shots[-1][0], &"hand_draw")
	assert_eq([ear.count(&"hand_dare"), ear.count(&"hand_draw"), ear.count(&"hand_lost")], [1, 1, 0])


func test_whoever_watches_the_winner_hears_the_end_as_loud_as_the_rest() -> void:
	_party([TITA, PEPE], PEPE)
	session.body(PEPE).meters.dead = true
	session.watched = session.body(TITA)
	var hands := Suertes.of(session)
	hands.answer_dare(TITA, HOST)
	hands.answer_dare(HOST, TITA)
	hands.answer_hand(TITA, H.PAPER)
	hands.answer_hand(HOST, H.ROCK)
	hands.step(0.1)
	hands.step(hands.tuning.show_s)
	assert_eq(EarSpot.peer(session, PEPE), TITA)
	assert_almost_eq(float(ear.first(&"hand_lost")[1]), float(ear.first(&"hand_dare")[1]), 0.01)


func test_a_game_of_two_others_is_softer() -> void:
	_party([TITA, PEPE])
	var hands := Suertes.of(session)
	hands.answer_dare(TITA, HOST)
	var own: float = ear.first(&"hand_dare")[1]
	ear.shots.clear()
	now_s += 60.0
	hands.answer_dare(TITA, PEPE)
	assert_almost_eq(float(ear.first(&"hand_dare")[1]), own + COMPANY.others_db, 0.01)


func test_somebody_new_knocks_or_was_aboard_all_along() -> void:
	_party([TITA])
	var door := Llegadas.of(session)
	door.arrived.emit(TITA, Llegadas.How.ABOARD, 1, false)
	assert_eq(ear.count(&"stowaway"), 1)
	assert_eq(ear.count(&"tun_tun"), 0)
	session.body(TITA).position = HOME + Vector2(40.0 * TILE, 0.0)
	door.arrived.emit(TITA, Llegadas.How.ASHORE, 2, true)
	assert_eq(ear.count(&"tun_tun"), 1, "however far they are")
	assert_gt(float(ear.first(&"tun_tun")[2]), 0.0)


func test_alone_none_of_it_is_heard() -> void:
	_party([])
	session.body(HOST).inventory.add(&"coco", 2)
	assert_ne(session.toss_for(HOST, 0, TITA), HandOver.Reason.OK)
	assert_false(Suertes.of(session).answer_dare(HOST, TITA))
	_listen(3.0)
	assert_eq(ear.shots, [] as Array[Array])
