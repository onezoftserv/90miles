extends GutTest
## la-gente-tambien (art-pass "The body says it too"): both bodies at rock, paper, scissors, and the one a
## badly thrown thing comes down on. One session with no network; the looks are stepped by hand. Solo, with
## exactly 1 player, nobody plays and nobody throws, and the body stands as it did.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const H := Suertes.Hand
const TITA: int = 9
const HOST: int = CoopSession.HOST_ID
const HOME: Vector2 = Vector2(200.0, 200.0)
const STEP_S: float = 1.0 / 60.0

var session: CoopSession
var hands: Suertes


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _party(others: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.clock = func() -> float: return 100.0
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
		body.position = HOME + Vector2(24.0 if peer_id == TITA else 0.0, 0.0)
		_look(peer_id).set_process(false)
	hands = Suertes.of(session)
	hands.set_physics_process(false)
	_draw(0.1)


func _look(peer_id: int) -> PlayerLook:
	return session.body(peer_id).get_node(^"Look") as PlayerLook


func _draw(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		for peer_id: int in session.peer_ids():
			_look(peer_id).step(STEP_S)


func _dare() -> void:
	hands.answer_dare(HOST, TITA)
	hands.answer_dare(TITA, HOST)


func _play(one: int, other: int) -> void:
	hands.answer_hand(HOST, one)
	hands.answer_hand(TITA, other)
	hands.step(0.1)


func test_both_beat_time_face_to_face_until_the_hands_show() -> void:
	_party([TITA])
	_dare()
	var stood: Vector2 = session.body(HOST).position
	var frames: Dictionary[int, bool] = {}
	for i: int in 60:
		_draw(STEP_S)
		frames[_look(HOST).sprite.frame] = true
	assert_eq(_look(HOST).gesture.now, BodyGesture.DUEL)
	assert_eq(_look(TITA).gesture.now, BodyGesture.DUEL)
	assert_eq(_look(HOST).facing.dir, Facing.Dir.RIGHT)
	assert_eq(_look(TITA).facing.dir, Facing.Dir.LEFT)
	assert_true(frames.has(DuelGesture.UP) and frames.has(DuelGesture.DOWN) and not frames.has(DuelGesture.OUT), "the fist goes up and down")
	_play(H.PAPER, H.ROCK)
	_draw(0.1)
	for peer_id: int in session.peer_ids():
		assert_eq(_look(peer_id).sprite.frame, DuelGesture.OUT, "the hand held out")
	var paper: DuelHand = _look(HOST).acts.duel.hand
	var rock: DuelHand = _look(TITA).acts.duel.hand
	assert_eq([paper.hand, paper.beats], [H.PAPER, 1])
	assert_eq([rock.hand, rock.beats], [H.ROCK, -1])
	assert_gt(paper.spot().x, 0.0, "over the hand, on the other one's side")
	assert_lt(rock.spot().x, 0.0)
	assert_lte(paper.spot().y, rock.spot().y - 2.0 * DuelHand.LEVEL_PX, "paper over stone")
	paper.step(1.2)
	rock.step(1.2)
	assert_true(paper.visible)
	assert_false(rock.visible, "paper beats rock")
	assert_eq(session.body(HOST).position, stood, "drawing moves nobody")


func test_the_winner_jumps_and_the_losers_shoulders_fall() -> void:
	_party([TITA])
	_dare()
	_play(H.PAPER, H.ROCK)
	hands.step(hands.tuning.show_s)
	_draw(0.1)
	assert_eq(_look(HOST).gesture.now, BodyGesture.CHEER)
	assert_eq(_look(TITA).gesture.now, BodyGesture.LOW)
	assert_null(_look(HOST).acts.duel.hand, "nothing is left over the hands")
	_draw(DuelGesture.LOST_S + 2.0)
	for peer_id: int in session.peer_ids():
		assert_false([BodyGesture.DUEL, BodyGesture.LOW, BodyGesture.CHEER].has(_look(peer_id).gesture.now), "and it is over")


func test_a_draw_begins_again_and_walking_off_ends_it() -> void:
	_party([TITA])
	_dare()
	_play(H.ROCK, H.ROCK)
	assert_eq(_look(HOST).acts.duel.hand.beats, 0)
	hands.step(hands.tuning.show_s)
	_draw(0.1)
	assert_null(_look(HOST).acts.duel.hand, "the next round")
	assert_eq(_look(HOST).gesture.now, BodyGesture.DUEL)
	session.body(TITA).position.x += 160.0
	hands.step(0.1)
	_draw(0.5)
	assert_ne(_look(HOST).gesture.now, BodyGesture.DUEL)


func test_what_is_thrown_at_busy_hands_comes_down_on_them() -> void:
	_party([TITA])
	session.item_tossed.emit(HOST, TITA, &"coco", false)
	_draw(STEP_S * 2.0)
	assert_ne(_look(TITA).gesture.now, BodyGesture.HURT, "it is still in the air")
	var knocked: bool = false
	for i: int in 60:
		_draw(STEP_S)
		knocked = knocked or _look(TITA).gesture.now == BodyGesture.HURT
		assert_ne(_look(HOST).gesture.now, BodyGesture.HURT, "not on the one who threw it")
	assert_true(knocked)
	assert_eq(session.body(TITA).meters.health, 100.0, "it hurts nobody")
	session.item_tossed.emit(HOST, TITA, &"coco", true)
	for i: int in 60:
		_draw(STEP_S)
		assert_ne(_look(TITA).gesture.now, BodyGesture.HURT, "a caught one is caught")


func test_solo_there_is_nobody_to_play_with() -> void:
	_party([])
	assert_eq(session.peer_ids().size(), 1)
	assert_false(hands.answer_dare(HOST, HOST))
	_draw(1.0)
	assert_eq(_look(HOST).acts.duel.doing, &"")
	assert_null(_look(HOST).acts.duel.against())
