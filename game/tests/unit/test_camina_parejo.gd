extends GutTest
## camina-parejo (coop-networking "A friend walks at the pace of their own steps"): a friend's steps come to
## the host unevenly over a phone's line. The body takes them as they come; the figure walks evenly, on the
## host and on every other client. Driven by hand, no network.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const DT: float = 1.0 / 60.0
const PACE_PX: float = 64.0 / 60.0
const EAST := Vector2.RIGHT
const TILE_PX: float = 16.0
const Role := PlayerNet.Role
const FRIEND: int = 7
## The steps that arrive in each frame, over and over: six frames without one, then the seven at once.
const UNEVEN: Array[int] = [1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 7, 1, 1, 1, 1, 1]

var now_s: float = 0.0


func before_each() -> void:
	now_s = 0.0


func _spawn(owner_peer: int, role: PlayerNet.Role) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	var net := body.get_node(^"PlayerNet") as PlayerNet
	net.attach(owner_peer, role, func(_intents: Array[PendingIntent]) -> void: pass)
	net.clock = func() -> float: return now_s
	add_child_autofree(body)
	body.player_input.enabled = false
	net.set_physics_process(false)
	net.set_process(false)
	return body


# One frame of the host with a friend's `steps` in it.
func _host_frame(body: PlayerBody, first_seq: int, steps: int) -> void:
	now_s += DT
	for i: int in steps:
		body.net.enqueue(first_seq + i, MoveIntent.create(EAST), DT)
	body.net._physics_process(DT)
	body.net._process(DT)


# The most `places` go in one frame, and the least, once the first second is over.
func _paces(places: Array[float]) -> Array[float]:
	var most: float = -INF
	var least: float = INF
	for i: int in range(61, places.size()):
		most = maxf(most, places[i] - places[i - 1])
		least = minf(least, places[i] - places[i - 1])
	return [most, least]


func test_on_the_host_the_figure_walks_evenly_where_the_body_does_not() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	var stood: Array[float] = []
	var drawn: Array[float] = []
	var seq: int = 1
	for frame: int in 300:
		var steps: int = UNEVEN[frame % UNEVEN.size()]
		_host_frame(body, seq, steps)
		seq += steps
		stood.append(body.position.x)
		drawn.append(body.position.x + body.drawn_off.x)
	assert_gt(_paces(stood)[0], 6.0 * PACE_PX, "the body goes seven steps in a frame")
	assert_eq(_paces(stood)[1], 0.0, "and stands still for others")
	assert_lt(_paces(drawn)[0], 1.6 * PACE_PX, "the figure never leaps")
	assert_gt(_paces(drawn)[1], 0.4 * PACE_PX, "nor stops")
	assert_lt(absf(body.drawn_off.x), 12.0, "and is never far from the body")


func test_on_an_even_line_the_figure_is_a_step_or_two_behind() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	for frame: int in 300:
		_host_frame(body, frame + 1, 1)
	assert_between(body.drawn_off.x, -3.0 * PACE_PX, 0.0)
	assert_eq(body.drawn_off.y, 0.0)


func test_a_friend_whose_steps_stop_coming_is_drawn_where_the_body_is() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	for frame: int in 120:
		_host_frame(body, frame + 1, 1)
	var at: Vector2 = body.position
	var farthest: float = 0.0
	for frame: int in 60:
		_host_frame(body, 121, 0)
		farthest = maxf(farthest, body.drawn_off.x)
	assert_gt(farthest, 3.0, "they went on along their way for a moment")
	assert_eq(body.position, at)
	assert_eq(body.drawn_off, Vector2.ZERO)


# What the figure does after a cut of `cut_s`, on the host: the most it goes in a frame, how far off its body
# it is half a second after, and the most it goes back in a frame.
func _host_after_a_cut(cut_s: float) -> Array[float]:
	var body := _spawn(FRIEND, Role.HOST)
	for frame: int in 120:
		_host_frame(body, frame + 1, 1)
	var steps: int = roundi(cut_s / DT)
	for frame: int in steps:
		_host_frame(body, 121, 0)
	var was: float = body.position.x + body.drawn_off.x
	var most: float = 0.0
	var back: float = 0.0
	var off: float = 0.0
	for frame: int in 60:
		_host_frame(body, 121 if frame == 0 else 120 + steps + frame, steps if frame == 0 else 1)
		var now: float = body.position.x + body.drawn_off.x
		most = maxf(most, now - was)
		back = maxf(back, was - now)
		was = now
		if frame >= 30:
			off = maxf(off, body.drawn_off.length())
	return [most, off, back]


func test_a_friend_back_from_a_cut_of_a_second_or_two_goes_with_their_body() -> void:
	for cut_s: float in [0.5, 1.0, 1.5, 1.9]:
		var seen: Array[float] = _host_after_a_cut(cut_s)
		assert_lt(seen[0], 12.0 * PACE_PX, "no leap after %s s" % cut_s)
		assert_lt(seen[1], 6.0, "nor left behind after %s s" % cut_s)
		assert_lt(seen[2], 0.5, "nor back after %s s" % cut_s)


# The figure is let back to the body's place, half a tile the other way: the friend goes on looking where they
# went, and does not walk there.
func test_a_friend_whose_steps_stop_does_not_turn_round() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	var look := body.get_node(^"Look") as PlayerLook
	look.set_process(false)
	for frame: int in 120:
		_host_frame(body, frame + 1, 1)
		look.step(DT)
	assert_eq(look.facing.dir, Facing.Dir.RIGHT)
	for frame: int in 60:
		_host_frame(body, 121, 0)
		look.step(DT)
		assert_eq(look.facing.dir, Facing.Dir.RIGHT)
	assert_false(look.facing.moving())
	for frame: int in 30:
		_host_frame(body, 121 + frame, 1)
		look.step(DT)
	assert_true(look.facing.moving(), "and walks again with their steps")


# How a friend is seen who walks east for two seconds and whose line then brings nothing for `gap` frames:
# [the frames they face another way, the last frame after the gap in which their legs go]. After it come one
# step of walking and the gap's of standing, all at once; or, if the gap's steps were never made, they walk
# on. On the host, or on another client.
func _seen_after_a_gap(role: PlayerNet.Role, gap: int, walk_on: bool) -> Array[int]:
	var body := _spawn(FRIEND, role)
	var look := body.get_node(^"Look") as PlayerLook
	look.set_process(false)
	var walked: int = 0
	var seq: int = 0
	var turned: int = 0
	var went: int = -1
	for frame: int in 120 + gap + 60:
		now_s += DT
		var after: int = frame - 120 - gap
		var steps: int = 1 if after != 0 or walk_on else gap + 1
		if frame >= 120 and after < 0:
			steps = 0
		for i: int in steps:
			var walks: bool = frame < 120 or walk_on or (after == 0 and i == 0)
			seq += 1
			walked += int(walks)
			if role == Role.HOST:
				body.net.enqueue(seq, MoveIntent.create(EAST if walks else Vector2.ZERO), DT)
		if role == Role.HOST:
			body.net._physics_process(DT)
		elif frame % 3 == 0:
			body.net.net_step = frame + 1
			body.net.net_ack_seq = seq
			body.net.net_position = Vector2(float(walked) * PACE_PX, 0.0)
			body.net.apply_host_state()
		body.net._process(DT)
		look.step(DT)
		if frame >= 60:
			turned += int(look.facing.dir != Facing.Dir.RIGHT)
		if after >= 0 and look.facing.moving():
			went = after
	return [turned, went]


# The figure had gone on past the place where they stopped: it comes back to it, and they do not turn their
# back on whoever they walked up to.
func test_a_friend_who_stops_on_an_uneven_line_goes_on_looking_where_they_went() -> void:
	for role: PlayerNet.Role in [Role.HOST, Role.REMOTE]:
		for gap: int in range(1, 13):
			var seen: Array[int] = _seen_after_a_gap(role, gap, false)
			assert_eq(seen[0], 0, "%s after %d frames" % [Role.keys()[role], gap])
			assert_lt(seen[1], 15, "%s: their legs stop" % Role.keys()[role])


func test_a_friend_whose_game_hitched_does_not_turn_round_as_they_walk_on() -> void:
	for role: PlayerNet.Role in [Role.HOST, Role.REMOTE]:
		for gap: int in range(18, 48, 2):
			assert_eq(_seen_after_a_gap(role, gap, true)[0], 0, "%s after %d frames" % [Role.keys()[role], gap])


# A phone's game that hitches never makes the steps of the hitch: their count is late for good.
func test_a_friend_whose_game_lost_steps_is_soon_drawn_behind_their_body_again() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	for frame: int in 300:
		_host_frame(body, frame + 1, 1)
	for frame: int in 18:
		_host_frame(body, 301, 0)
	var ahead: int = 0
	for frame: int in 300:
		_host_frame(body, 301 + frame, 1)
		ahead += int(body.drawn_off.x > 1.0)
	assert_lt(ahead * DT, 2.2, "seconds ahead of it")


# Whoever watches a friend from the host's screen sees them walk evenly over the ground too.
func test_the_camera_and_a_lamp_go_with_the_figure() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	var spot := LightSpot.new()
	spot.source = LightSpot.Source.CARRIED
	spot.light_radius_tiles = 4.0
	spot.carrier = body
	add_child_autofree(spot)
	spot.add_child(LightLook.make(spot))
	var night := NightDarkness.make(null)
	add_child_autofree(night)
	var seq: int = 1
	var most: float = 0.0
	for frame: int in 60:
		var steps: int = UNEVEN[frame % UNEVEN.size()]
		_host_frame(body, seq, steps)
		seq += steps
		spot._process(DT)
		(spot.get_child(0) as LightLook)._process(DT)
		var figure: Vector2 = body.global_position + body.drawn_off
		most = maxf(most, body.drawn_off.length())
		assert_almost_eq(body.camera.global_position, figure, Vector2(0.01, 0.01))
		assert_almost_eq((spot.get_child(0) as LightLook).global_position, figure, Vector2(0.01, 0.01))
		assert_eq(spot.global_position, body.global_position, "the rules read the body's place")
		var pools: Array[Vector3] = night.world_lights(null)
		assert_true(pools.any(func(pool: Vector3) -> bool: return Vector2(pool.x, pool.y).distance_to(figure) < 0.01))
	assert_gt(most, 3.0, "off it at times")


# 2.5 s of steps come at once and the body runs through them, eight a frame: the figure runs too.
func test_a_friend_back_from_a_long_cut_runs_to_their_place() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	for frame: int in 120:
		_host_frame(body, frame + 1, 1)
	for frame: int in 300:
		_host_frame(body, 121, 0)
	var was: float = body.position.x + body.drawn_off.x
	var most: float = 0.0
	_host_frame(body, 121, 150)
	for frame: int in 120:
		var now: float = body.position.x + body.drawn_off.x
		most = maxf(most, now - was)
		assert_gte(now - was, 0.0, "never back")
		was = now
		_host_frame(body, 271 + frame, 1)
	assert_lt(most, 12.0 * PACE_PX, "no leap")
	assert_lt(body.drawn_off.length(), 6.0, "and they walk on together")


func test_a_friend_put_elsewhere_is_drawn_there_at_once() -> void:
	var body := _spawn(FRIEND, Role.HOST)
	for frame: int in 120:
		_host_frame(body, frame + 1, 1)
	body.position = Vector2(900.0, 40.0)
	body.net._process(DT)
	assert_eq(body.drawn_off, Vector2.ZERO)
	for frame: int in 30:
		_host_frame(body, 121 + frame, 1)
		assert_lt(body.drawn_off.length(), 6.0)


func test_another_client_draws_the_friend_by_the_steps_the_host_has_taken() -> void:
	var body := _spawn(FRIEND, Role.REMOTE)
	var net := body.net
	var drawn: Array[float] = []
	var seq: int = 0
	for frame: int in 300:
		now_s += DT
		seq += UNEVEN[frame % UNEVEN.size()]
		if frame % 3 == 0:
			net.net_step = frame + 1
			net.net_ack_seq = seq
			net.net_position = Vector2(float(seq) * PACE_PX, 0.0)
			net.apply_host_state()
		net._process(DT)
		drawn.append(body.position.x)
	assert_lt(_paces(drawn)[0], 1.6 * PACE_PX)
	assert_gt(_paces(drawn)[1], 0.4 * PACE_PX)
	assert_eq(body.drawn_off, Vector2.ZERO, "on a client the body itself is what is drawn")


func test_a_friend_who_comes_back_counts_from_one_again() -> void:
	var body := _spawn(FRIEND, Role.REMOTE)
	var net := body.net
	for seq: int in [600, 603, 606, 3, 6, 9, 12, 15, 18, 21, 24]:
		now_s += 0.05
		net.net_step += 3
		net.net_ack_seq = seq
		net.net_position = Vector2(float(seq % 600) * PACE_PX, 0.0)
		net.apply_host_state()
		net._process(0.05)
	assert_between(body.position.x, 12.0 * PACE_PX, 26.0 * PACE_PX, "they walk on by the new count")


# Two seconds of walking, `cut_s` without a step, eight steps a frame until those of the cut are done (no more
# than PredictionBuffer keeps), then one again. The host goes on telling where they are, `aside` px further
# down from a second on. Whoever draws them looks at them too.
func _seen_by_another(cut_s: float, aside: float = 0.0) -> Array[float]:
	var body := _spawn(FRIEND, Role.REMOTE)
	var look := body.get_node(^"Look") as PlayerLook
	look.set_process(false)
	var net := body.net
	var cut_to: int = 120 + roundi(cut_s / DT)
	var walked_to: int = 120 + mini(roundi(cut_s / DT), PredictionBuffer.MAX_PENDING)
	var seq: int = 0
	var was: float = 0.0
	var most: float = 0.0
	var back: float = 0.0
	var off: float = 0.0
	var turned: float = 0.0
	for frame: int in cut_to + 120:
		now_s += DT
		if frame < 120:
			seq += 1
		elif frame >= cut_to:
			seq = mini(seq + 8, walked_to) if seq < walked_to else seq + 1
		if frame % 3 == 0:
			net.net_step = frame + 1
			net.net_ack_seq = seq
			net.net_position = Vector2(float(seq) * PACE_PX, aside if frame >= 180 and frame < cut_to else 0.0)
			net.apply_host_state()
		net._process(DT)
		look.step(DT)
		if frame >= cut_to:
			most = maxf(most, body.position.x - was)
			back = maxf(back, was - body.position.x)
		if frame == cut_to - 1:
			off = body.position.distance_to(net.net_position)
			turned = float(look.facing.dir != (Facing.Dir.RIGHT if aside == 0.0 else Facing.Dir.DOWN))
		was = body.position.x
	assert_almost_eq(body.position.x, float(seq) * PACE_PX, 14.0, "and there they are")
	return [most, back, off, turned]


func test_another_client_sees_them_run_back_from_a_cut_too() -> void:
	for cut_s: float in [1.0, 1.5, 1.9, 5.0]:
		var seen: Array[float] = _seen_by_another(cut_s)
		assert_lt(seen[0], 12.0 * PACE_PX, "no leap after %s s" % cut_s)
		assert_lt(seen[1], 0.5, "nor back after %s s" % cut_s)
		assert_lt(seen[2], 0.2, "they stood where the host has them")
		assert_eq(seen[3], 0.0, "looking where they went")


func test_another_client_sees_what_the_host_does_with_a_friend_who_is_cut_off() -> void:
	assert_lt(_seen_by_another(3.0, 20.0)[2], 0.2, "pulled aboard by the others")


func test_a_friend_who_goes_down_is_drawn_by_the_hosts_time() -> void:
	var body := _spawn(FRIEND, Role.REMOTE)
	var net := body.net
	for i: int in 40:
		now_s += 0.05
		net.net_step += 3
		net.net_downed = i >= 20
		net.net_ack_seq = mini(i, 20) * 3
		net.net_position = Vector2(float(i) * 2.0, 0.0)
		net.apply_host_state()
		net._process(0.05)
	assert_almost_eq(body.position.x, 76.0, 4.0, "dragged along though they make no steps")


# A client's soldier walks east for a second, stops where he looks for them, and the states of his stop come
# late: the drawing has gone on past the place and is let back to it.
func test_a_soldier_who_stops_on_an_uneven_line_goes_on_looking_where_he_sees() -> void:
	var soldier := Creature.make(GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData)
	soldier.set_multiplayer_authority(2)
	add_child_autofree(soldier)
	soldier.set_process(false)
	soldier.set_physics_process(false)
	var look: SquadLook = null
	for child: Node in soldier.get_children():
		look = child as SquadLook if child is SquadLook else look
	assert_not_null(look)
	look.set_process(false)
	var clock := HostClock.new()
	var most: float = 0.0
	var back: float = 0.0
	var backwards: int = 0
	for frame: int in 180:
		now_s += DT
		if frame % 3 == 0 and (frame < 60 or frame >= 78):
			clock.hear(1, HostClock.seconds(frame), now_s)
			soldier.facing = EAST
			soldier._motion.take(HostClock.seconds(frame), EAST * minf(float(frame), 62.0) * 0.8)
		var was: float = soldier.position.x
		soldier.position = soldier._motion.drawn(clock, now_s, soldier.position)
		back = maxf(back, was - soldier.position.x)
		most = maxf(most, soldier.position.x)
		look.step(DT)
		if frame >= 30:
			assert_eq(look.facing.dir, Facing.Dir.RIGHT, "frame %d" % frame)
		backwards += int(soldier.position.x < was and look.pose == PlayerPose.Pose.WALK)
	assert_gt(most, 62.0 * 0.8 + 2.0, "he was drawn past the place")
	assert_gt(back, 0.1, "and let back to it")
	assert_lt(backwards, 15, "his legs stop: he does not walk back")
	soldier.facing = Vector2.UP
	look.step(DT)
	assert_eq(look.facing.dir, Facing.Dir.UP, "standing, he is drawn looking where he sees")


# What a friend drags stays at the heels of their figure on the host's screen, and lies where it is let go.
func test_an_animal_that_stops_on_an_uneven_line_does_not_walk_back() -> void:
	var dog := Creature.make(GameState.content.get_entry(&"creatures", &"stray_dog") as CreatureData)
	dog.set_multiplayer_authority(2)
	add_child_autofree(dog)
	dog.set_process(false)
	dog.set_physics_process(false)
	var look := dog.get_node(^"Look") as CreatureLook
	look.set_process(false)
	var clock := HostClock.new()
	var back: float = 0.0
	var backwards: int = 0
	var walked: int = 0
	for frame: int in 180:
		now_s += DT
		if frame % 3 == 0 and (frame < 60 or frame >= 78):
			clock.hear(1, HostClock.seconds(frame), now_s)
			dog.facing = EAST
			dog._motion.take(HostClock.seconds(frame), EAST * minf(float(frame), 62.0) * 0.8)
		var was: float = dog.position.x
		dog.position = dog._motion.drawn(clock, now_s, dog.position)
		look.step(DT)
		back += maxf(was - dog.position.x, 0.0)
		backwards += int(dog.position.x < was)
		walked += int(dog.position.x < was and look.motion.travel_px > 0.0)
		if frame == 40:
			assert_gt(look.motion.travel_px, 0.0, "on its way its legs go")
	assert_gt(back, 2.0, "it was drawn past the place and is let back to it")
	assert_gt(backwards, 10)
	assert_lt(walked, 8, "its legs stop with its own steps")


func test_a_load_goes_with_the_figure_that_drags_it() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := CrossingRig.make_session(self, 1)
	var keeper := HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper.setup(session, null, 0, false)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	var body := session.body(1)
	body.player_input.enabled = false
	body.net.attach(FRIEND, Role.HOST, func(_intents: Array[PendingIntent]) -> void: pass)
	body.net.clock = func() -> float: return now_s
	body.net._forget_motion()
	body.net.set_physics_process(false)
	body.net.set_process(false)
	body.set_physics_process(false)
	body.global_position = Vector2(100.0, 100.0)
	body.intent.interact_held = true
	var drum := keeper.lay(&"wreck_drum", Vector2(94.0, 100.0))
	assert_true(keeper.take(drum, body))
	var seq: int = 1
	var most_off: float = 0.0
	var gaps: Array[float] = []
	for frame: int in 300:
		now_s += DT
		for i: int in UNEVEN[frame % UNEVEN.size()]:
			var step := MoveIntent.create(EAST)
			step.interact_held = true
			body.net.enqueue(seq, step, DT)
			seq += 1
		body.net._physics_process(DT)
		keeper.advance(DT)
		body.net._process(DT)
		keeper.draw_off(DT)
		if frame > 60:
			most_off = maxf(most_off, drum.drawn_off.length())
			gaps.append(body.global_position.x + body.drawn_off.x - drum.icon.global_position.x)
	assert_eq(drum.carriers.size(), 1, "dragged all the while")
	assert_gt(most_off, 1.0, "off its place at times")
	assert_almost_eq(gaps.min() as float, keeper.table.follow_gap_tiles * TILE_PX, 0.1)
	assert_almost_eq(gaps.max() as float, keeper.table.follow_gap_tiles * TILE_PX, 0.1)
	drum.carriers.clear()
	for frame: int in 60:
		keeper.draw_off(DT)
	assert_eq(drum.drawn_off, Vector2.ZERO, "and lies in its place")
	NetManager.leave()


# One offline player: their own figure is their own body.
func test_alone_nobody_is_drawn_off_their_place() -> void:
	NetManager.start_solo()
	var body := _spawn(multiplayer.get_unique_id(), Role.HOST)
	for frame: int in 60:
		_host_frame(body, frame + 1, 1)
		assert_eq(body.drawn_off, Vector2.ZERO)
	assert_gt(body.position.x, 0.0)
	NetManager.leave()
