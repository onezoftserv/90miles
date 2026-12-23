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


# --- al-bate ----------------------------------------------------------------------------------------

# TITA throws a coconut to the host's player, who has a stick in hand.
func _pitch() -> AlBate:
	_party([TITA])
	var batter := session.body(HOST)
	var bate := AlBate.of(session)
	bate.set_physics_process(false)
	batter.inventory.add(&"hardwood", 1)
	batter.held_slot = 0
	session.body(TITA).inventory.add(&"coco", 1)
	bate.pitch(TITA, 0, HOST)
	return bate


func _balls() -> Array[Node]:
	return session.get_children().filter(func(node: Node) -> bool: return node is BallFly and not node.is_queued_for_deletion())


func test_the_batter_waits_with_the_stick_back_and_swings() -> void:
	var bate := _pitch()
	var look := _look(HOST)
	_draw(STEP_S * 2.0)
	var stance := look.acts.batting
	stance.step(STEP_S)
	assert_eq(look.gesture.now, BodyGesture.SWING)
	assert_eq(look.gesture.frame, 0, "the arm back")
	assert_eq(look.facing.dir, Facing.Dir.RIGHT, "turned to who throws it")
	assert_true(stance.visible)
	assert_eq(stance.weapon, (GameState.content.get_entry(&"items", &"hardwood") as ItemData).sprite, "the stick they hold")
	assert_lt(stance.hand().x, 0.0, "back over the shoulder")
	assert_eq(_balls().size(), 1)
	bate.step(bate.tuning.pitch_s)
	bate.swing(HOST)
	bate.step(STEP_S)
	assert_eq(_balls().size(), 1, "the pitch is gone and the batted ball flies")
	var ball := _balls()[0] as BallFly
	assert_true(ball.marks_spot)
	assert_eq(ball.trail, 3, "a long one leaves the longest trail")
	assert_true(stance.is_queued_for_deletion())
	await wait_process_frames(2)
	_draw(0.4)
	assert_ne(look.gesture.now, BodyGesture.SWING, "nobody is left with the arm back")
	assert_true(await wait_until(func() -> bool:
		_draw(STEP_S)
		return look.gesture.now == BodyGesture.CHEER, 2.0), "and they jump")


func test_a_pitch_nobody_swings_at_ends_in_their_hands() -> void:
	var bate := _pitch()
	var look := _look(HOST)
	var ball := _balls()[0] as BallFly
	ball.set_process(false)
	session.body(HOST).position += Vector2(0.0, 6.0)
	_draw(0.3)
	ball.step(bate.tuning.pitch_s + 0.01)
	assert_eq(ball.position, session.body(HOST).position, "it goes where they stand now")
	assert_false(ball.is_queued_for_deletion(), "a late swing still reaches it")
	ball.step(bate.tuning.foul_s)
	assert_true(ball.is_queued_for_deletion())
	await wait_process_frames(1)
	_draw(STEP_S)
	assert_eq(look.gesture.now, BodyGesture.TAKE)
	assert_false(is_instance_valid(look.acts.batting))


func test_three_strikes_and_the_shoulders_fall() -> void:
	var bate := _pitch()
	bate.show_strike(HOST, "hardwood", true, 1)
	await wait_process_frames(1)
	_draw(0.4)
	assert_eq(_look(HOST).gesture.now, BodyGesture.LOW)
	_draw(DuelGesture.LOST_S + 0.1)
	assert_ne(_look(HOST).gesture.now, BodyGesture.LOW)


func test_a_batted_ball_raises_what_it_falls_on() -> void:
	_party([TITA])
	var fallen := func() -> Array: return session.get_children().filter(func(node: Node) -> bool: return node is BeastFx).map(func(node: Node) -> StringName: return (node as BeastFx).animation)
	for spot: Vector2 in [HOME + Vector2(0.0, 160.0), HOME] as Array[Vector2]:
		var ball := BallFly.new()
		ball.to = spot
		ball.life_s = 0.1
		ball.marks_spot = true
		session.add_child(ball)
		ball.step(0.2)
		assert_true(ball.is_queued_for_deletion())
	assert_eq(fallen.call(), [&"puff"], "the second one is caught by who stands there")


# --- sin-gasolina -----------------------------------------------------------------------------------

func test_the_guard_rows_a_friend_back_and_leaves() -> void:
	_party([TITA])
	var sea := GridTerrain.new()
	sea.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.BEACH)
	sea.fill_rect(Rect2i(0, 0, 11, 60), DataEnums.Terrain.SHALLOWS)
	session.terrain = sea
	var body := session.body(TITA)
	IslandArrival.hold(body)
	SinGasolina.of(session)._set_down(TITA, HOME, 1, true)
	var boats: Array[Node] = body.get_parent().get_children().filter(func(node: Node) -> bool: return node is DinghyDrop)
	assert_eq(boats.size(), 1)
	var drop := boats[0] as DinghyDrop
	drop.set_process(false)
	watch_signals(drop)
	assert_eq(drop.way, Vector2.LEFT, "the sea is to the west")
	assert_true(GroundLook.is_water(body, drop.boat.global_position))
	assert_true(drop.boat.mirrored, "its bow is out to sea")
	assert_eq(drop.boat.crew.figures.size(), DinghyDrop.CREW)
	assert_eq(body.position, HOME, "they are where the host says")
	assert_false(body.left_island, "and free, from the first frame")
	_draw(STEP_S)
	assert_lt(_look(TITA).acts.aside.x, -8.0, "seen on their way from the boat")
	_draw(DinghyDrop.OVER_S)
	assert_eq(_look(TITA).acts.aside, Vector2.ZERO)
	var lay: float = drop.boat.global_position.x
	drop.step(DinghyDrop.LIES_S)
	assert_signal_emitted(drop, "shoved_off")
	drop.step(DinghyDrop.AWAY_S * 0.8)
	assert_lt(drop.boat.global_position.x, lay - 40.0, "it rows out")
	drop.step(DinghyDrop.AWAY_S)
	assert_true(drop.is_queued_for_deletion(), "and is gone")


func test_far_from_the_sea_there_is_no_boat() -> void:
	_party([TITA])
	session.terrain = session.body(TITA).terrain
	assert_null(DinghyDrop.bring(session.body(TITA), _look(TITA)))
	assert_eq(_look(TITA).acts.aside, Vector2.ZERO)
