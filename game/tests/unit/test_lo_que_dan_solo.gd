extends GutTest
## la-gente-tambien, what a companion gives (vale-la-pena) as it is seen (art-pass "What a companion gives is
## seen"), with exactly 1 player, offline (no hosting, no port, no second peer), through the game shell: what one
## found comes out of its hands, one who tends puts them to a hurt player now and then and a cross goes up, and at sea
## Papo gets up from his seat, works at the leak and goes back.

const TILE: float = 16.0
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_lo_que_dan_solo")
	rig.before()


func after_each() -> void:
	rig.after()


# The lone player, held still, with companion `id` of their party beside them.
func _with(shell: GameShell, id: StringName, off: Vector2) -> CompanionBody:
	var body := shell.session.body(1)
	body.auto_advance = false
	body.set_physics_process(false)
	(body.get_node(^"Look") as PlayerLook).set_process(false)
	var keeper := CompanionKeeper.of(shell.session)
	keeper.join_later(id, body.global_position + off)
	await wait_physics_frames(3)
	keeper.set_physics_process(false)
	var mate := keeper.body_of(id)
	assert_not_null(mate)
	if mate != null:
		mate.global_position = body.global_position + off
		mate.thirst = 100.0
		mate.hunger = 100.0
		mate.look.set_process(false)
		mate.look.step(STEP_S)
	return mate


func _draw(mate: CompanionBody, seconds: float, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		mate.look.step(STEP_S)
		if each.is_valid():
			each.call()


func test_solo_what_one_found_comes_out_of_its_hands() -> void:
	var shell := rig.shell()
	var mate := await _with(shell, &"yusnavy", Vector2(-2.0 * TILE, 0.0))
	if mate == null:
		return
	watch_signals(mate.look)
	var body := shell.session.body(1)
	shell.session.spawn_pickup(&"coco", 1, body.global_position + Vector2(30.0, 40.0), 0.0, body.global_position)
	assert_signal_not_emitted(mate.look, "threw", "what a player throws is theirs")
	shell.session.spawn_pickup(&"nails", 1, body.global_position, 0.0, mate.global_position)
	assert_signal_not_emitted(mate.look, "threw", "nor is a thing it never finds")
	shell.session.spawn_pickup(&"coco", 1, body.global_position, 0.0, mate.global_position)
	assert_signal_emitted_with_parameters(mate.look, "threw", [CompanionLook.FIND])
	mate.look.step(STEP_S)
	assert_eq(mate.look.life.gesture.now, BodyGesture.SWING)
	assert_gt(mate.look.life.gesture.toward.x, 0.0, "to the player")
	var found := shell.session.pickups.get_child(-1) as WorldItem
	assert_gt(found.fly_left_s, 0.0)
	assert_eq(found.fly_offset().y, ThrowLook.HAND.y, "from the hands, not from the ground")


func test_solo_care_is_hands_and_a_cross() -> void:
	var shell := rig.shell()
	var mate := await _with(shell, &"dayana", Vector2(-1.5 * TILE, 0.0))
	if mate == null:
		return
	var body := shell.session.body(1)
	watch_signals(mate.look)
	var worked: Array[int] = [0]
	var count := func() -> void: worked[0] += int(mate.look.life.gesture.now == BodyGesture.WORK)
	_draw(mate, CaringHand.EVERY_S, count)
	assert_eq(worked[0], 0, "a healthy player needs none")
	assert_signal_not_emitted(mate.look, "tended")
	body.meters.health = 60.0
	_draw(mate, CaringHand.EVERY_S, count)
	assert_between(worked[0] * STEP_S, CaringHand.HANDS_S * 0.6, CaringHand.HANDS_S, "her hands are on them for a while")
	assert_signal_emit_count(mate.look, "tended", 1)
	var cross := body.get_node_or_null(NodePath(TendMark.NODE_NAME)) as TendMark
	assert_not_null(cross, "and a cross goes up beside them")
	if cross != null:
		var from: float = cross.position.y
		cross.step(1.0 / TendMark.HZ)
		assert_eq(cross.position, cross.position.round())
		assert_lt(cross.position.y, from)
		# cada-nombre-se-lee: in the frames between two of its pictures too, and wherever the figure is drawn.
		var there: Vector2 = cross.position
		cross.step(0.1 / TendMark.HZ)
		assert_eq(cross.position, there, "it stays at the shoulder")
		body.drawn_off = Vector2(5.0, -3.0)
		cross.step(0.1 / TendMark.HZ)
		assert_eq(cross.position, there + Vector2(5.0, -3.0))
		body.drawn_off = Vector2.ZERO
		cross.step(TendMark.PICTURES / TendMark.HZ)
		assert_true(cross.is_queued_for_deletion())
	worked[0] = 0
	body.global_position += Vector2(4.0 * TILE, 0.0)
	_draw(mate, CaringHand.EVERY_S, count)
	assert_eq(worked[0], 0, "a few steps off it still does good, but no hands reach that far")
	assert_signal_emit_count(mate.look, "tended", 2)
	assert_eq(body.meters.health, 60.0, "the drawing gives nothing")
	body.rest_state = PlayerBody.REST_SLEEP
	_draw(mate, CaringHand.EVERY_S * 2.0, count)
	assert_signal_emit_count(mate.look, "tended", 2, "whoever sleeps is seen to by the night")
	body.rest_state = 0


func test_solo_papo_goes_to_the_leak_and_back_to_his_seat() -> void:
	var shell := rig.shell()
	var mate := await _with(shell, &"papo", Vector2(-1.0 * TILE, 0.0))
	if mate == null:
		return
	var member: CompanionKeeper.Member = CompanionKeeper.of(shell.session).members[&"papo"]
	member.where = CompanionKeeper.Where.ABOARD
	member.riders = [1] as Array[int]
	var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 60.0, [] as Array[RefCounted])
	crossing.set_physics_process(false)
	var aboard: CrossingCompanionsLook = null
	for child: Node in crossing.get_children():
		aboard = child as CrossingCompanionsLook if child is CrossingCompanionsLook else aboard
	assert_not_null(aboard)
	if aboard == null:
		return
	aboard.set_process(false)
	aboard.step(STEP_S)
	var life: AboardLife = aboard.lives.get(&"papo")
	assert_not_null(life)
	if life == null:
		return
	var seat: Vector2 = life.at
	assert_eq(life.life.stance, "sit")
	var id: int = crossing.leaks.open(0, true, 3)
	var crack: Vector2 = crossing.leak_position(crossing.leaks.get_leak(id))
	var last: Vector2 = seat
	var worked: int = 0
	for i: int in 180:
		aboard.step(STEP_S)
		assert_lte(life.at.distance_to(last), 2.0, "he walks there, and never jumps")
		last = life.at
		worked += int(life.life.gesture.now == BodyGesture.WORK)
	assert_lt(life.at.distance_to(crack), 12.0, "beside the crack")
	assert_true(crossing.deck_rect().has_point(life.at), "on the planks")
	assert_gt(worked, 60, "with his hands on it")
	assert_eq(crossing.leaks.list.size(), 1, "the drawing plugs nothing")
	crossing.leaks.plug(id)
	for i: int in 180:
		aboard.step(STEP_S)
	assert_eq(life.at, seat, "and back in his seat")
	assert_eq(life.life.stance, "sit")
