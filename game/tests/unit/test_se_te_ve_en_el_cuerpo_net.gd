extends GutTest
## se-te-ve-en-el-cuerpo for a host and two guests over ENet on localhost (NetHarness): what happens to a player, or
## goes from one to another, is seen on every screen: what is held out to a friend ("Giving is seen"), a friend dragged
## behind whoever pulls ("What is dragged has weight"), somebody down in the water ("Whoever lies over water lies in
## it"), a throw between two ("Player facing") and the wind ("The wind is not a walk").

const TIMEOUT_S: float = 8.0
const TILE: float = 16.0
const HOST: int = CoopSession.HOST_ID
const SUERO: StringName = &"suero_casero"
## despues-del-ciclon: a machine with too much to do stops for so long, as the wind begins and once it blows (the ticks).
const STOP_MS: int = 400
const STOPS_AT: Array[int] = [3, 60]

var net: NetHarness
var ground: DataEnums.Terrain = DataEnums.Terrain.BEACH


func before_each() -> void:
	net = NetHarness.new(self)
	ground = DataEnums.Terrain.BEACH
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	net.teardown()
	WeatherManager.stop()


func _on_ground(session: CoopSession) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = ground
	session.terrain = grid


# The host and `guests` more, `who` of whom does things, all on the same ground, two tiles apart.
func _party(guests: int = 2) -> Array[CoopSession]:
	var all: Array[CoopSession] = [net.add_host(_on_ground)]
	for i: int in guests:
		var client := await net.join(_on_ground)
		assert_not_null(client)
		all.append(client)
	assert_true(await net.settle())
	net.silence_input()
	return all


func _look(session: CoopSession, peer: int) -> PlayerLook:
	return session.body(peer).get_node(^"Look") as PlayerLook


# The host puts `peer`'s body at `at`, and every screen has it there.
func _put(all: Array[CoopSession], peer: int, at: Vector2) -> void:
	all[0].body(peer).position = at
	var there := func() -> bool:
		return all.all(func(session: CoopSession) -> bool: return (session.body(peer).global_position + session.body(peer).drawn_off).distance_to(at) < 2.0)
	assert_true(await wait_until(there, TIMEOUT_S), "%d stands at %s on every screen" % [peer, at])


func _bring_down(all: Array[CoopSession], peer: int) -> void:
	all[0].body(peer).meters.harm(1000.0, &"land_crab")
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return session.body(peer).downed and not _look(session, peer).falling()), TIMEOUT_S), "down on every screen")


func test_what_is_held_out_to_a_friend_is_seen_on_every_screen() -> void:
	var all := await _party()
	var giver: int = net.peer_id(all[1])
	await _put(all, HOST, Vector2(200.0, 200.0))
	await _put(all, giver, Vector2(214.0, 200.0))
	all[0].body(giver).inventory.add(SUERO)
	assert_true(await wait_until(func() -> bool: return all[1].body(giver).inventory.count_id(SUERO) == 1, TIMEOUT_S))
	await _bring_down(all, HOST)
	Giving.of(all[1]).offer(0, HOST)
	assert_true(_look(all[1], giver).hands.offered.gift == null, "the look reads it in its own frame")
	await wait_process_frames(2)
	assert_true(_look(all[1], giver).hands.offered.visible, "on their own screen at once")
	for session: CoopSession in all:
		var look := _look(session, giver)
		assert_true(await wait_until(func() -> bool: return look.hands.offered.visible, TIMEOUT_S), "in the hand on every screen")
		assert_eq(look.hands.offered.gift.item_id, SUERO)
		assert_eq(look.facing.dir, Facing.Dir.LEFT, "turned to the friend")
		assert_eq(look.sprite.animation, &"crouch_side", "on a knee beside them")
	Giving.of(all[1]).withdraw()
	for session: CoopSession in all:
		var look := _look(session, giver)
		assert_true(await wait_until(func() -> bool: return not look.hands.offered.visible and look.sprite.animation != &"crouch_side", TIMEOUT_S), "and over on every screen")
	# Nothing in that slot, nobody there, or too far off: the others see nothing.
	await wait_seconds(Giving.EVERY_S * 2.0)
	Giving.of(all[1]).request_offer.rpc_id(HOST, 3, HOST)
	Giving.of(all[1]).request_offer.rpc_id(HOST, 0, 77777)
	Giving.of(all[1]).request_offer.rpc_id(HOST, 0, giver)
	await wait_seconds(0.4)
	assert_null(Giving.of(all[2]).gift_of(giver))
	await _put(all, giver, Vector2(300.0, 200.0))
	Giving.of(all[1]).request_offer.rpc_id(HOST, 0, HOST)
	await wait_seconds(0.4)
	assert_null(Giving.of(all[2]).gift_of(giver), "from here to there no hand goes")


# cada-mano-con-lo-suyo: a hold begun again right after another was never told, and one to somebody else was taken for
# the same.
func test_a_hold_begun_too_soon_is_told_a_moment_later() -> void:
	var all := await _party()
	var giver: int = net.peer_id(all[1])
	var third: int = net.peer_id(all[2])
	await _put(all, HOST, Vector2(200.0, 200.0))
	await _put(all, giver, Vector2(214.0, 200.0))
	await _put(all, third, Vector2(228.0, 200.0))
	all[0].body(giver).inventory.add(SUERO)
	assert_true(await wait_until(func() -> bool: return all[1].body(giver).inventory.count_id(SUERO) == 1, TIMEOUT_S))
	var theirs := Giving.of(all[2])
	var held_to := func(peer: int) -> bool:
		return theirs.gift_of(giver) != null and theirs.gift_of(giver).to_peer == peer
	# Let go and begun again before the host would hear another: it is told once the time is up.
	Giving.of(all[1]).offer(0, HOST)
	Giving.of(all[1]).withdraw()
	Giving.of(all[1]).offer(0, HOST)
	assert_true(await wait_until(held_to.bind(HOST), TIMEOUT_S))
	await wait_seconds(Giving.EVERY_S * 2.0)
	assert_true(held_to.call(HOST), "and it is still held out")
	# The same thing to somebody else is not the same offer.
	Giving.of(all[1]).offer(0, third)
	assert_true(await wait_until(held_to.bind(third), TIMEOUT_S), "now to the other")
	# One that waited and was let go in the meantime is told to nobody.
	await wait_seconds(Giving.EVERY_S * 2.0)
	Giving.of(all[1]).withdraw()
	Giving.of(all[1]).offer(0, HOST)
	Giving.of(all[1]).withdraw()
	Giving.of(all[1]).offer(0, HOST)
	Giving.of(all[1]).withdraw()
	await wait_seconds(Giving.EVERY_S * 3.0)
	assert_null(theirs.gift_of(giver))
	assert_null(Giving.of(all[0]).gift_of(giver))


func test_what_stands_is_given_with_the_arm_out() -> void:
	var all := await _party(1)
	var taker: int = net.peer_id(all[1])
	await _put(all, HOST, Vector2(200.0, 200.0))
	await _put(all, taker, Vector2(200.0, 214.0))
	all[0].body(HOST).inventory.add(SUERO)
	Giving.of(all[0]).offer(0, taker)
	for session: CoopSession in all:
		var look := _look(session, HOST)
		assert_true(await wait_until(func() -> bool: return look.hands.offered.visible, TIMEOUT_S))
		assert_eq(look.sprite.animation, &"work_down", "on their feet, the arms to them")
	# The giver's game is gone before it says so: nobody holds it out for ever.
	Giving.of(all[1])._gifts[HOST].left_s = 0.05
	assert_true(await wait_until(func() -> bool: return Giving.of(all[1]).gift_of(HOST) == null, TIMEOUT_S))


func test_who_is_dragged_lies_behind_whoever_drags_them_on_every_screen() -> void:
	var all := await _party()
	var hurt: int = net.peer_id(all[1])
	await _put(all, hurt, Vector2(200.0, 200.0))
	await _put(all, HOST, Vector2(218.0, 200.0))
	await _bring_down(all, hurt)
	var sides: Array = all.map(func(session: CoopSession) -> bool: return _look(session, hurt).sprite.flip_h)
	var puller := all[0].body(HOST)
	all[0].body(hurt).drag_handle.dragger = puller
	puller.intent = MoveIntent.create(Vector2.RIGHT, false, false, true)
	await wait_seconds(1.5)
	all[0].show_bubble(puller, "Aguanta")
	puller.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await wait_seconds(2.5)
	for nth: int in all.size():
		var session: CoopSession = all[nth]
		var theirs := _look(session, hurt)
		var gap: Vector2 = session.body(hurt).global_position + session.body(hurt).drawn_off - session.body(HOST).global_position - session.body(HOST).drawn_off
		assert_lt(absf(gap.x), 12.0, "the body itself comes to half a tile")
		assert_lt(gap.x + theirs.acts.aside.x, -DragLook.BESIDE_PX + 3.0, "and is drawn clear of them, screen %d" % nth)
		assert_lt(theirs.z_index, _look(session, HOST).z_index, "under them")
		assert_eq(theirs.sprite.flip_h, sides[nth], "lying to the side they fell to")
		assert_eq(String(_look(session, HOST).sprite.animation).get_slice("_", 0), "carry", "the rope in both hands, whatever is said, screen %d" % nth)
	all[0].body(hurt).drag_handle.dragger = null
	await wait_seconds(0.6)
	for session: CoopSession in all:
		assert_gt(absf(_look(session, hurt).acts.drag.behind.x), 8.0, "let go, they lie where they were left")
	assert_true(all[0].body(hurt).meters.revive())
	for session: CoopSession in all:
		assert_true(await wait_until(func() -> bool: return not PlayerPose.lies(_look(session, hurt).pose) and _look(session, hurt).acts.drag.behind == Vector2.ZERO, TIMEOUT_S), "and up, they are in their place")


# Hauled for real over the sand by the host, who never waits for them, past a friend who stands beside the way.
func test_the_rope_holds_however_far_the_puller_goes() -> void:
	var all := await _party()
	var hurt: int = net.peer_id(all[1])
	var other: int = net.peer_id(all[2])
	await _put(all, hurt, Vector2(200.0, 200.0))
	await _put(all, HOST, Vector2(218.0, 200.0))
	await _put(all, other, Vector2(290.0, 206.0))
	await _bring_down(all, hurt)
	var puller := all[0].body(HOST)
	all[0].body(hurt).drag_handle.dragger = puller
	puller.intent = MoveIntent.create(Vector2.RIGHT, false, false, true)
	await wait_seconds(0.8)
	var wrong: PackedStringArray = []
	var watch := func() -> bool:
		for nth: int in all.size():
			var pulls := _look(all[nth], HOST)
			var rope: PlayerBody = _look(all[nth], hurt).acts.drag.puller
			if rope != all[nth].body(HOST) or String(pulls.sprite.animation).get_slice("_", 0) != "carry":
				var gap: float = all[nth].body(hurt).global_position.distance_to(all[nth].body(HOST).global_position)
				wrong.append("screen %d at %.1f tiles: rope to %s, %s" % [nth, gap / TILE, rope.name if rope != null else &"nobody", pulls.sprite.animation])
		return false
	await wait_until(watch, 4.2)
	puller.intent = MoveIntent.create(Vector2.DOWN, true, false, true)
	await wait_until(watch, 1.5)
	assert_gt(all[0].body(hurt).global_position.distance_to(puller.global_position), DragLook.REACH_TILES * TILE, "far past where the rope was once lost")
	assert_eq(wrong.size(), 0, "walking and running: %s" % ", ".join(wrong.slice(0, 3)))
	# Struck on the way: the blade has its arm, and then the rope both hands again.
	var sweeps: Array[Array] = [[], [], []]
	puller.intent = MoveIntent.create(Vector2.DOWN, false, false, true)
	for session: CoopSession in all:
		_look(session, HOST).bounce_swing(Vector2.RIGHT)
	await wait_until(func() -> bool:
		for nth: int in all.size():
			var pulls := _look(all[nth], HOST)
			if pulls.gesture.now == BodyGesture.SWING:
				sweeps[nth].append(String(pulls.sprite.animation).get_slice("_", 0))
		return false, 0.5)
	for nth: int in all.size():
		assert_gt(sweeps[nth].count("swing"), 2, "screen %d" % nth)
		assert_eq(sweeps[nth].count("carry"), 0)
		assert_eq(String(_look(all[nth], HOST).sprite.animation).get_slice("_", 0), "carry", "screen %d" % nth)
	all[0].body(hurt).drag_handle.dragger = null
	for session: CoopSession in all:
		assert_true(await wait_until(func() -> bool: return _look(session, hurt).acts.drag.puller == null and not _look(session, HOST).acts.hands_full, TIMEOUT_S), "let go, it is gone")


# As a guest has it, who is not told who drags: two or three on one screen, their looks stepped by hand.
func test_a_late_word_takes_no_rope_from_the_hands() -> void:
	for frame_s: float in [1.0 / 60.0, 0.2]:
		var session := CrossingRig.make_session(self, 3)
		var looks: Array[PlayerLook] = []
		for peer: int in [1, 2, 3]:
			var body := session.body(peer)
			body.set_physics_process(false)
			body.auto_advance = false
			looks.append(_look(session, peer))
			looks[-1].set_process(false)
		var hurt := session.body(2)
		var puller := session.body(1)
		var friend := session.body(3)
		hurt.position = Vector2(200.0, 200.0)
		puller.position = Vector2(216.0, 200.0)
		friend.position = Vector2(260.0, 260.0)
		hurt.downed = true
		var go := func(seconds: float, by: Vector2, pulls: Vector2, waits: bool = false) -> void:
			for i: int in maxi(roundi(seconds / frame_s), 1):
				hurt.position += by * TILE * frame_s
				puller.position += pulls * TILE * frame_s
				hurt.movement_state = MovementStep.Move.WALK if waits else MovementStep.Move.DRAGGED
				for look: PlayerLook in looks:
					look.step(frame_s)
		go.call(0.6, Vector2.ZERO, Vector2.ZERO, true)
		go.call(1.0, Vector2(2.0, 0.0), Vector2(4.0, 0.0))
		var drag: DragLook = looks[1].acts.drag
		assert_eq(drag.puller, puller)
		# Drawn too far on for want of a word, they come back a little when it is there, and lie still.
		go.call(0.2, Vector2(-2.0, 0.0), Vector2.ZERO)
		go.call(1.0, Vector2.ZERO, Vector2.ZERO)
		assert_eq(drag.puller, puller, "the rope is still in the same hands")
		assert_true(looks[0].acts.hands_full)
		go.call(6.0, Vector2(2.0, 0.0), Vector2(4.0, 0.0))
		assert_gt(hurt.position.distance_to(puller.position), DragLook.REACH_TILES * TILE)
		assert_eq(drag.puller, puller, "however far")
		# The one lets go and the other takes hold with no word between the two: it is seen by the way they go.
		friend.position = hurt.position + Vector2(0.0, 40.0)
		go.call(1.0, Vector2(0.0, 1.5), Vector2.ZERO)
		assert_eq(drag.puller, friend, "now it is in the other's")
		go.call(maxf(DragLook.LET_GO_S * 2.0, frame_s), Vector2.ZERO, Vector2.ZERO, true)
		go.call(frame_s, Vector2.ZERO, Vector2.ZERO, true)
		assert_null(drag.puller, "let go")
		assert_false(looks[2].acts.hands_full)


# Out of the sea by the arm, and left as soon as they are on the sand: their figure lies a tile behind, over the water.
func test_who_is_left_at_the_edge_lies_in_what_they_are_drawn_over() -> void:
	var shore := func(session: CoopSession) -> void:
		var grid := GridTerrain.new()
		for x: int in 60:
			for y: int in 40:
				grid.cells[Vector2i(x, y)] = DataEnums.Terrain.DEEP if x < 20 else DataEnums.Terrain.BEACH
		session.terrain = grid
	var all: Array[CoopSession] = [net.add_host(shore), await net.join(shore)]
	assert_true(await net.settle())
	net.silence_input()
	var hurt: int = net.peer_id(all[1])
	await _put(all, hurt, Vector2(296.0, 200.0))
	await _put(all, HOST, Vector2(312.0, 200.0))
	await _bring_down(all, hurt)
	var puller := all[0].body(HOST)
	all[0].body(hurt).drag_handle.dragger = puller
	for left: bool in [true, false]:
		var to_x: float = 336.0 if left else 368.0
		puller.intent = MoveIntent.create(Vector2.RIGHT, false, false, true)
		assert_true(await wait_until(func() -> bool: return puller.position.x >= to_x, TIMEOUT_S))
		puller.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		await wait_seconds(1.2)
		if not left:
			all[0].body(hurt).drag_handle.dragger = null
			await wait_seconds(0.6)
		for nth: int in all.size():
			var body := all[nth].body(hurt)
			var look := _look(all[nth], hurt)
			var drawn_x: float = body.global_position.x + body.drawn_off.x + look.acts.aside.x
			assert_gt(body.position.x, 320.0, "the body is on the sand, screen %d" % nth)
			assert_eq(drawn_x < 320.0, left, "its figure is at %s, screen %d" % [drawn_x, nth])
			assert_eq(look.water.lying.floats(), left, "in what it is drawn over, screen %d" % nth)
			assert_eq(look.shadow.visible, not left, "screen %d" % nth)


func test_what_is_said_and_written_goes_with_who_is_dragged() -> void:
	var all := await _party(1)
	var hurt: int = net.peer_id(all[1])
	await _put(all, hurt, Vector2(200.0, 200.0))
	await _put(all, HOST, Vector2(218.0, 200.0))
	await _bring_down(all, hurt)
	var puller := all[0].body(HOST)
	all[0].body(hurt).drag_handle.dragger = puller
	puller.intent = MoveIntent.create(Vector2.RIGHT, false, false, true)
	await wait_seconds(1.0)
	puller.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await wait_seconds(2.0)
	all[0].body(hurt).drag_handle.dragger = null
	await wait_seconds(0.4)
	all[0].body(hurt).meters.set_status(DataEnums.Status.BLEEDING, true)
	var written: Array[ChangeFloats] = []
	for session: CoopSession in all:
		var floats := ChangeFloats.new()
		add_child_autofree(floats)
		floats.bind(session)
		written.append(floats)
	all[0].body(hurt).meters.wetness = SurvivalMeters.MAX_VALUE
	await wait_seconds(0.3)
	all[0].body(hurt).meters.set_status(DataEnums.Status.BLEEDING, false)
	all[1].say(0)
	for nth: int in all.size():
		var body := all[nth].body(hurt)
		var figure_x: float = body.global_position.x + body.drawn_off.x + _look(all[nth], hurt).acts.aside.x
		assert_gt(absf(figure_x - body.global_position.x), 8.0, "the figure lies off its body")
		var said := NodePath(CoopSession.BUBBLE_NAME)
		assert_true(await wait_until(func() -> bool: return body.has_node(said) and not written[nth].texts_over(body).is_empty(), TIMEOUT_S))
		await wait_seconds(0.2)
		assert_almost_eq((body.get_node(said) as Node2D).global_position.x, figure_x, 1.0, "the tail comes down on who speaks, screen %d" % nth)
		var float_rect: Rect2 = written[nth].rect_of(body, written[nth].texts_over(body)[0])
		var shift: Transform2D = body.get_global_transform_with_canvas() * body.get_global_transform().affine_inverse()
		var there_x: float = (shift * Vector2(figure_x, 0.0)).x
		assert_almost_eq(float_rect.get_center().x, there_x, 1.0, "and what heals them is written over them, screen %d" % nth)
		var marks := BodyMarks.new()
		add_child_autofree(marks)
		marks.bind(all[nth], net.peer_id(all[nth]))
		assert_true(marks.has_drips(body), "soaked")
		assert_almost_eq(marks._shoulders(body).x, there_x, 1.0, "the drips run off them")
		assert_almost_eq(marks._place(body).get_center().x, there_x, 1.0, "a mark is over them")
		var prompt := (load("res://scenes/ui/interact_prompt.tscn") as PackedScene).instantiate() as InteractPrompt
		add_child_autofree(prompt)
		assert_almost_eq(prompt.body_rect(body).get_center().x, there_x, 1.0, "they are where a prompt keeps clear of")
		assert_almost_eq(prompt._over_player(body).x, there_x, 1.0, "and theirs is over them")
	# Up again, their figure goes back to its place, and what they say goes along as one piece with it, in either size.
	Letra.size = Letra.Size.LARGE
	await wait_seconds(1.0)
	all[1].say(1)
	var said := NodePath(CoopSession.BUBBLE_NAME)
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return session.body(hurt).has_node(said)), TIMEOUT_S))
	await wait_seconds(SpeechBubble.POP_S * 2.0)
	assert_true(all[0].body(hurt).meters.revive())
	var trails: PackedStringArray = []
	var back := func() -> bool:
		for nth: int in all.size():
			var body := all[nth].body(hurt)
			var bubble := body.get_node_or_null(said) as SpeechBubble
			# The plate is placed in the bubble's frame, the figure in its look's: a step of it may lie between.
			if bubble != null and (absf(bubble.position.x - DragLook.off_of(body).x) > 2.0 or bubble._behind.x != 0.0):
				trails.append("screen %d: figure %.1f, tail %.1f, plate %.1f behind" % [nth, DragLook.off_of(body).x, bubble.position.x, bubble._behind.x])
		return all.all(func(session: CoopSession) -> bool: return DragLook.behind_of(session.body(hurt)) == Vector2.ZERO)
	assert_true(await wait_until(back, TIMEOUT_S))
	assert_eq(trails.size(), 0, ", ".join(trails.slice(0, 3)))


func test_who_goes_down_in_the_water_lies_in_it_on_every_screen() -> void:
	ground = DataEnums.Terrain.DEEP
	var all := await _party()
	var hurt: int = net.peer_id(all[1])
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return _look(session, hurt).pose == PlayerPose.Pose.SWIM), TIMEOUT_S))
	var splashes: Array[int] = [0, 0, 0]
	for nth: int in all.size():
		_look(all[nth], hurt).water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: splashes[nth] += 1)
	await _bring_down(all, hurt)
	await wait_seconds(0.5)
	assert_eq(splashes, [1, 1, 1] as Array[int], "one splash on each")
	for session: CoopSession in all:
		assert_true(_look(session, hurt).water.lying.floats())
		assert_true(_look(session, hurt).water.lying.visible, "and the foam round them")
	# Raised where they lie, by whoever's hand and on whoever's screen: a head that comes up, and nobody dives in.
	await _bring_down(all, HOST)
	for up: int in [hurt, HOST]:
		splashes.fill(0)
		var heads: Array[int] = [0, 0, 0]
		var acts: PackedStringArray = []
		for nth: int in all.size():
			var look := _look(all[nth], up)
			look.water.surfaced.connect(func(_at: Vector2) -> void: heads[nth] += 1)
			if up == HOST:
				look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: splashes[nth] += 1)
		assert_true(all[0].body(up).meters.revive())
		await wait_until(func() -> bool:
			for nth: int in all.size():
				var look := _look(all[nth], up)
				if not PlayerPose.lies(look.pose) and (look.pose != PlayerPose.Pose.SWIM or not look.sprite.visible):
					acts.append("screen %d %s %s" % [nth, PlayerPose.Pose.keys()[look.pose], WaterPassage.Act.keys()[look.water.passage.act]])
			return false, 1.5)
		assert_eq(splashes, [0, 0, 0] as Array[int], "%s: no splash" % ("the host" if up == HOST else "a guest"))
		assert_eq(heads, [1, 1, 1] as Array[int], "their head comes up on each")
		assert_eq(acts.size(), 0, "and they swim from the first: %s" % ", ".join(acts.slice(0, 3)))


# Before the picture of who has just come in is right, the host's word of their friends comes in parts.
func test_who_joins_sees_a_friend_who_is_down_lie_there() -> void:
	for on: DataEnums.Terrain in [DataEnums.Terrain.DEEP, DataEnums.Terrain.BEACH]:
		ground = on
		var all := await _party(1)
		await _bring_down(all, HOST)
		await wait_seconds(0.5)
		var seen: PackedStringArray = []
		var splashes: Array[int] = [0]
		var late := net.add_client(_on_ground)
		var frames: Array[int] = [0]
		assert_true(await wait_until(func() -> bool:
			var body := late.body(HOST)
			if body == null:
				return false
			var look := _look(late, HOST)
			if frames[0] == 0:
				look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: splashes[0] += 1)
			frames[0] += 1
			if look.pose != PlayerPose.Pose.DOWNED or look.falling() or look.water.lying.floats() != (on == DataEnums.Terrain.DEEP):
				seen.append("frame %d: %s, falls %s, depth %s" % [frames[0], PlayerPose.Pose.keys()[look.pose], look.falling(), look.water.lying.depth])
			return frames[0] > 40, TIMEOUT_S))
		assert_eq(splashes[0], 0, "no splash")
		assert_eq(seen.size(), 0, "they lie from the first picture on: %s" % ", ".join(seen.slice(0, 4)))
		net.teardown()
		net = NetHarness.new(self)



func test_a_throw_turns_both_to_each_other_on_every_screen() -> void:
	var all := await _party()
	var one: int = net.peer_id(all[1])
	var other: int = net.peer_id(all[2])
	await _put(all, one, Vector2(200.0, 200.0))
	await _put(all, other, Vector2(232.0, 216.0))
	for session: CoopSession in all:
		for peer: int in [one, other]:
			_look(session, peer).facing.turn(Vector2.UP)
	all[0].body(one).inventory.add(SUERO)
	assert_eq(all[0].toss_for(one, 0, other), HandOver.Reason.OK)
	for session: CoopSession in all:
		assert_true(await wait_until(func() -> bool: return _look(session, one).facing.dir == Facing.Dir.RIGHT, TIMEOUT_S), "who throws")
		assert_true(await wait_until(func() -> bool: return _look(session, other).facing.dir == Facing.Dir.LEFT, TIMEOUT_S), "and who catches")


func test_the_wind_walks_nobody_on_any_screen() -> void:
	var all := await _party()
	var from: Array[float] = []
	var seen: Array[String] = []
	for session: CoopSession in all:
		from.append(session.body(HOST).position.x)
		for peer: int in all[0].peer_ids():
			_look(session, peer).facing.turn(Vector2.UP)
			session.body(peer).climate.wind_push = Vector2(-1.0, 0.0)
	var frames: Array[int] = [0]
	var watch := func() -> bool:
		frames[0] += 1
		if STOPS_AT.has(frames[0]):
			OS.delay_msec(STOP_MS)
		for nth: int in all.size():
			for peer: int in all[0].peer_ids():
				var look := _look(all[nth], peer)
				if look.facing.dir != Facing.Dir.UP or look.pose != PlayerPose.Pose.STANDING:
					seen.append("screen %d player %d: %s %s" % [nth, all[0].peer_ids().find(peer), Facing.Dir.keys()[look.facing.dir], PlayerPose.Pose.keys()[look.pose]])
		return absf(all[0].body(HOST).position.x - from[0]) > 32.0
	assert_true(await wait_until(watch, TIMEOUT_S), "the wind takes them two tiles")
	assert_gt(frames[0], 20)
	assert_eq(seen.size(), 0, "and nobody turned or took a step: %s of %d" % [seen.slice(0, 4), frames[0]])


# --- hauled out of the sea --------------------------------------------------------------------------------

# Three riders on one raft on this screen, two of them thrown in and down in the water: their looks, stepped by hand.
func _down_at_sea() -> Crossing:
	NetManager.start_solo()
	var crossing := CrossingRig.make(self, &"raft", 3, 100.0, 60.0)
	crossing.set_physics_process(false)
	crossing.set_process(false)
	for peer: int in [2, 3]:
		_rider(crossing, peer).set_process(false)
		_rider(crossing, peer).step(1.0 / 60.0)
		crossing.throw_in(peer, 1.0)
	_steps(crossing, 1.0 / 60.0, 90)
	for peer: int in [2, 3]:
		crossing.body_of(peer).downed = true
	_steps(crossing, 1.0 / 60.0, 30)
	for peer: int in [2, 3]:
		assert_true(_rider(crossing, peer).water.lying.floats(), "they lie in the sea")
	return crossing


func _rider(crossing: Crossing, peer: int) -> PlayerLook:
	return crossing.body_of(peer).get_node(^"Look") as PlayerLook


func _steps(crossing: Crossing, frame_s: float, frames: int) -> void:
	for i: int in frames:
		for peer: int in [2, 3]:
			_rider(crossing, peer).step(frame_s)


func test_who_is_pulled_aboard_lies_dry_on_the_planks() -> void:
	for frame_s: float in [1.0 / 60.0, 0.2]:
		# The host puts them on the deck and changes their state in one step; a guest hears of the two in any order.
		for place_first: bool in [true, false]:
			var crossing := _down_at_sea()
			var body := crossing.body_of(2)
			var look := _rider(crossing, 2)
			var splashes: Array[int] = [0]
			look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: splashes[0] += 1)
			var acts: Array[Callable] = [
				func() -> void: crossing._states[2] = Crossing.Rider.ABOARD,
				func() -> void: body.global_position = crossing._spot(1),
			]
			if place_first:
				acts.reverse()
			acts[0].call()
			_steps(crossing, frame_s, 1)
			assert_eq(look.water.lying.depth, 0.0, "at the first word of it, their place before their state %s" % place_first)
			acts[1].call()
			for i: int in 4:
				_steps(crossing, frame_s, 1)
				assert_eq(look.water.lying.depth, 0.0, "dry, frame %d" % i)
				assert_true(look.shadow.visible)
				assert_false(look.water.lying.visible, "no foam on the planks")
				assert_eq((look.sprite.material as ShaderMaterial).get_shader_parameter(&"water_line_on"), false)
			assert_true(_rider(crossing, 3).water.lying.floats(), "whoever is still out there lies in the sea")
			assert_eq(splashes[0], 0)
			crossing.throw_in(2, 1.0)
			_steps(crossing, frame_s, 1)
			assert_eq([look.water.lying.floats(), splashes[0]], [true, 1], "washed off again, they go in with a splash")
			_steps(crossing, frame_s, 20)
			assert_eq(splashes[0], 1)
	NetManager.leave()


# Whoever joins in the middle of a crossing may have the bodies before the crossing they ride.
func test_who_joins_at_sea_hears_no_splash_of_one_who_lay_there() -> void:
	var crossing := _down_at_sea()
	var body := crossing.body_of(2)
	body.get_node(^"Look").free()
	crossing.finished = true
	var fresh := (load("res://scenes/art/player_look.tscn") as PackedScene).instantiate() as PlayerLook
	body.add_child(fresh)
	fresh.set_process(false)
	var splashes: Array[int] = [0]
	fresh.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: splashes[0] += 1)
	_steps(crossing, 1.0 / 60.0, 3)
	crossing.finished = false
	_steps(crossing, 1.0 / 60.0, 30)
	assert_true(fresh.water.lying.floats())
	assert_eq(splashes[0], 0)
	NetManager.leave()
