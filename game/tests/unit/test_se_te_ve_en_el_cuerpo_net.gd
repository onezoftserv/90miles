extends GutTest
## se-te-ve-en-el-cuerpo for a host and two guests over ENet on localhost (NetHarness): what happens to a player, or
## goes from one to another, is seen on every screen: what is held out to a friend ("Giving is seen"), a friend dragged
## behind whoever pulls ("What is dragged has weight"), somebody down in the water ("Whoever lies over water lies in
## it"), a throw between two ("Player facing") and the wind ("The wind is not a walk").

const TIMEOUT_S: float = 8.0
const TILE: float = 16.0
const HOST: int = CoopSession.HOST_ID
const SUERO: StringName = &"suero_casero"

var net: NetHarness
var ground: DataEnums.Terrain = DataEnums.Terrain.BEACH


func before_each() -> void:
	net = NetHarness.new(self)
	ground = DataEnums.Terrain.BEACH
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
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
		for nth: int in all.size():
			for peer: int in all[0].peer_ids():
				var look := _look(all[nth], peer)
				if look.facing.dir != Facing.Dir.UP or look.pose != PlayerPose.Pose.STANDING:
					seen.append("screen %d player %d: %s %s" % [nth, all[0].peer_ids().find(peer), Facing.Dir.keys()[look.facing.dir], PlayerPose.Pose.keys()[look.pose]])
		return absf(all[0].body(HOST).position.x - from[0]) > 32.0
	assert_true(await wait_until(watch, TIMEOUT_S), "the wind takes them two tiles")
	assert_gt(frames[0], 20)
	assert_eq(seen.size(), 0, "and nobody turned or took a step: %s of %d" % [seen.slice(0, 4), frames[0]])
