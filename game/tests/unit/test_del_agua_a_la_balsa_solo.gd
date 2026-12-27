extends GutTest
## del-agua-a-la-balsa (art-pass "Into the water and out of it", "Wading", "A swimmer keeps up", "A shark's pass
## is seen", "A hunter strikes with its body") with exactly 1 player, offline: a body falls in an arc and with a
## splash, comes up, climbs over the edge and drips; it wades deeper from the sand on; it swims to keep up; and
## none of it moves the body. The looks are stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const P := preload("res://scripts/art/water_passage.gd")
const STEP_S: float = 1.0 / 60.0
const TILE: float = 16.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	HurtCues.reduce_flashes = false


# --- the way in and out, alone ------------------------------------------------------------------

func _moment(at: Vector2, is_in: WaterPassage.In, by: WaterPassage.By = P.By.HULL, depth: int = 12) -> WaterPassage.Moment:
	var now := P.Moment.new()
	now.at = at
	now.is_in = is_in
	now.by = by
	now.depth = depth
	return now


func _run(passage: WaterPassage, now: WaterPassage.Moment, seconds: float, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		passage.step(STEP_S, now)
		assert_eq(passage.lag, passage.lag.round(), "in whole pixels")
		if each.is_valid():
			each.call()


func test_a_fall_is_an_arc_a_plunge_and_a_head_that_comes_up() -> void:
	var passage := P.new()
	_run(passage, _moment(Vector2(100.0, 50.0), P.In.DRY), 0.1)
	assert_eq(passage.figure, P.Figure.POSE)
	var seen: Array[int] = []
	var lags: Array[float] = []
	var sinks: Array[float] = []
	var plunges: Array[int] = [0, 0]
	_run(passage, _moment(Vector2(120.0, 50.0), P.In.WATER), 2.0, func() -> void:
		if not seen.has(passage.act):
			seen.append(passage.act)
		if passage.aloft():
			lags.append(passage.lag.x)
			sinks.append(passage.sink)
		plunges[0] += int(passage.plunged)
		plunges[1] += int(passage.surfaced))
	assert_eq(seen, [P.Act.FALL, P.Act.PLUNGE, P.Act.RISE, P.Act.NONE], "over, through, up and swimming")
	assert_lt(lags[0], -17.0, "from where it was drawn")
	for index: int in range(1, lags.size()):
		assert_gte(lags[index], lags[index - 1], "it only goes on toward the water")
	assert_lt(sinks.min(), -4.0, "up over the edge on the way")
	assert_eq(plunges, [1, 1] as Array[int], "one splash, one rise")
	assert_true(passage.hard)
	assert_eq(passage.lag, Vector2.ZERO)
	assert_eq(passage.sink_px(), WaterTuning.SWIM_SINK, "and it ends as a swimmer")
	assert_eq(passage.figure, P.Figure.POSE)


func test_a_climb_goes_up_over_the_edge_and_walks_to_the_place_aboard() -> void:
	var passage := P.new()
	var water := _moment(Vector2(140.0, 50.0), P.In.WATER)
	water.edge = Vector2(132.0, 50.0)
	_run(passage, water, 0.5)
	water.hauling = true
	var highs: Array[float] = []
	_run(passage, water, 1.0, func() -> void: highs.append(passage.sink))
	assert_true(passage.hauling())
	assert_lt(highs.min(), 9.0, "it pulls itself up")
	assert_gt(highs.max(), 11.0, "and sinks back, over and over")
	assert_eq(passage.lag, Vector2(-8.0, 0.0), "up against the side")
	var aboard := _moment(Vector2(100.0, 50.0), P.In.DRY)
	aboard.edge = Vector2(132.0, 50.0)
	var figures: Array[int] = []
	var places: Array[float] = []
	_run(passage, aboard, 1.4, func() -> void:
		if not figures.has(passage.figure):
			figures.append(passage.figure)
		places.append(100.0 + passage.lag.x))
	assert_eq(figures, [P.Figure.SWIM, P.Figure.KNEEL, P.Figure.POSE], "arms on the edge, knees on it, on its feet")
	assert_gt(places[0], 130.0, "it does not jump aboard")
	for index: int in range(1, places.size()):
		assert_lte(places[index], places[index - 1])
		assert_lte(places[index - 1] - places[index], 4.0, "nor on the way")
	assert_eq(passage.lag, Vector2.ZERO)
	assert_lt(passage.dry_s, 2.0, "still wet")


func test_who_walks_on_at_once_gets_up_quicker() -> void:
	var times: Array[float] = []
	for walks: bool in [false, true]:
		var passage := P.new()
		var water := _moment(Vector2(140.0, 50.0), P.In.WATER)
		water.edge = Vector2(132.0, 50.0)
		_run(passage, water, 0.1)
		var aboard := _moment(Vector2(100.0, 50.0), P.In.DRY)
		aboard.edge = water.edge
		var took: float = 0.0
		passage.step(STEP_S, aboard)
		while passage.boarding() and took < 3.0:
			if walks:
				aboard.at.x += 0.5
			passage.step(STEP_S, aboard)
			took += STEP_S
		times.append(took)
	assert_lt(times[1], times[0] * 0.7)


func test_a_body_first_seen_or_put_somewhere_is_shown_no_way() -> void:
	var passage := P.new()
	passage.step(STEP_S, _moment(Vector2(100.0, 50.0), P.In.WATER))
	assert_false(passage.plunged, "a late joiner sees a swimmer, not a fall")
	assert_eq(passage.sink_px(), WaterTuning.SWIM_SINK)
	passage.step(STEP_S, _moment(Vector2(900.0, 50.0), P.In.DRY))
	assert_eq(passage.act, P.Act.NONE, "a landing is no climb")
	assert_eq(passage.lag, Vector2.ZERO)
	passage.step(STEP_S, _moment(Vector2(900.0, 50.0), P.In.NOWHERE))
	passage.step(STEP_S, _moment(Vector2(910.0, 50.0), P.In.WATER))
	assert_eq(passage.act, P.Act.NONE, "nor does a body that lay down fall in")


func test_a_wreck_drops_its_rider_without_a_leap_and_a_dive_ducks() -> void:
	var passage := P.new()
	_run(passage, _moment(Vector2.ZERO, P.In.DRY), 0.1)
	var sinks: Array[float] = []
	_run(passage, _moment(Vector2(4.0, 0.0), P.In.WATER, P.By.WRECK), 1.5, func() -> void: sinks.append(passage.sink))
	assert_gte(sinks.min(), 0.0, "nothing to leap from")
	var events: Array[int] = [0, 0]
	_run(passage, _moment(Vector2(4.0, 0.0), P.In.UNDER), 0.5, func() -> void: events[0] += int(passage.ducked))
	assert_eq(passage.sink_px(), WaterTuning.UNDER)
	_run(passage, _moment(Vector2(4.0, 0.0), P.In.WATER), 1.0, func() -> void: events[1] += int(passage.surfaced))
	assert_eq(events, [1, 1] as Array[int])
	assert_eq(passage.sink_px(), WaterTuning.SWIM_SINK)


# --- the body on the ground ---------------------------------------------------------------------

func _terrain(rows: Dictionary) -> GridTerrain:
	var terrain := GridTerrain.new()
	for y: int in range(0, 12):
		for x: int in range(0, 24):
			var ground: DataEnums.Terrain = DataEnums.Terrain.DEEP
			for from: int in rows:
				if x >= from:
					ground = rows[from]
			terrain.cells[Vector2i(x, y)] = ground
	return terrain


func _body(terrain: GridTerrain) -> PlayerBody:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	body.terrain = terrain
	_look(body).set_process(false)
	return body


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


# Walks the body `px` at `way` px a second, its state from its ground as the simulation gives it.
func _walk(body: PlayerBody, way: Vector2, seconds: float, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.global_position += way * STEP_S
		var wet: bool = TerrainQuery.is_water(body.terrain.terrain_at(body.cell()))
		body.movement_state = MovementStep.Move.SWIM if wet else MovementStep.Move.WALK
		_look(body).step(STEP_S)
		if each.is_valid():
			each.call()


func test_wading_in_sinks_step_by_step_and_wading_out_rises() -> void:
	for ground: DataEnums.Terrain in [DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.DEEP]:
		var body := _body(_terrain({0: DataEnums.Terrain.BEACH, 4: ground, 8: DataEnums.Terrain.DEEP}))
		var look := _look(body)
		body.global_position = Vector2(3.5 * TILE, 5.5 * TILE)
		look.step(STEP_S)
		assert_eq(look.sprite.offset, PlayerPose.OFFSET, "dry")
		var depths: Array[int] = [0]
		var walked: Array[bool] = []
		var rings: Array[int] = [0, 0]
		look.water.waded.connect(func(_at: Vector2) -> void: rings[0] += 1)
		_walk(body, Vector2(48.0, 0.0), 1.6, func() -> void:
			var depth: int = int(look.sprite.offset.y - PlayerPose.OFFSET.y)
			if depth != depths[-1]:
				depths.append(depth)
			if depth > 0 and depth < 11:
				walked.append(String(look.sprite.animation).begins_with("walk") and not look.shadow.visible)
				look.gesture_beat.emit(&"walk", 0)
				rings[1] = maxi(rings[1], look.water.under.rings()))
		for index: int in range(1, depths.size()):
			assert_gt(depths[index], depths[index - 1], "never up on the way in")
			assert_lte(depths[index] - depths[index - 1], 3, "a step at a time")
		assert_eq(depths[-1], WaterTuning.SWIM_SINK)
		assert_gt(walked.size(), 4)
		assert_false(walked.has(false), "on its feet, with no shadow, until it swims")
		assert_eq(rings[0], walked.size(), "each foot is told")
		assert_gt(rings[1], 0, "and opens a ring")
		assert_true(String(look.sprite.animation).begins_with("stroke"))
		_walk(body, Vector2(-48.0, 0.0), 1.7)
		assert_eq(look.sprite.offset, PlayerPose.OFFSET, "dry again")
		assert_true(look.shadow.visible)
		assert_gt(look.water.over.drops(), 0, "and dripping")
		var at: Vector2 = body.global_position
		_walk(body, Vector2.ZERO, 4.0)
		assert_eq(look.water.over.drops(), 0, "but not for ever")
		assert_true(look.water.over.is_empty() and look.water.under.is_empty())
		assert_eq(body.global_position, at)


func test_off_a_rock_it_steps_off_and_off_a_cliff_it_falls() -> void:
	for ground: DataEnums.Terrain in [DataEnums.Terrain.ROCK, DataEnums.Terrain.CLIFF]:
		var body := _body(_terrain({0: ground, 4: DataEnums.Terrain.DEEP}))
		var look := _look(body)
		body.global_position = Vector2(3.5 * TILE, 5.5 * TILE)
		var told: Array[bool] = []
		look.water.plunged.connect(func(_at: Vector2, hard: bool) -> void: told.append(hard))
		var highest: Array[float] = [0.0]
		_walk(body, Vector2(48.0, 0.0), 1.0, func() -> void: highest[0] = minf(highest[0], look.sprite.offset.y - PlayerPose.OFFSET.y))
		assert_eq(told, [ground == DataEnums.Terrain.CLIFF] as Array[bool])
		assert_lt(highest[0], -10.0 if ground == DataEnums.Terrain.CLIFF else -1.0)
		# And heaves itself out again.
		var climbed: Array[int] = [0]
		look.water.climbed_out.connect(func(_at: Vector2) -> void: climbed[0] += 1)
		_walk(body, Vector2(-48.0, 0.0), 1.5)
		assert_eq(climbed[0], 1)
		assert_eq(look.sprite.offset, PlayerPose.OFFSET)


func test_the_head_anchor_follows_the_wader() -> void:
	var body := _body(_terrain({0: DataEnums.Terrain.BEACH, 4: DataEnums.Terrain.SHALLOWS}))
	var anchor := body.get_node(^"BodyLook") as BodyLook
	body.movement_state = MovementStep.Move.SWIM
	body.global_position = Vector2(4.0 * TILE + 2.0, 5.5 * TILE)
	var near: float = anchor.head_anchor_y()
	body.global_position.x = 9.0 * TILE
	assert_almost_eq(near, anchor.head_anchor_y() - 10.0, 0.01, "ten px higher by the shore")


# --- on a crossing -------------------------------------------------------------------------------

func _crossing(route: StringName, beats: Array[RefCounted] = []) -> Crossing:
	var crossing := CrossingRig.make(self, route, 1, 100.0, 90.0, beats)
	crossing.set_physics_process(false)
	_look(crossing.body_of(1)).set_process(false)
	_sea(crossing, STEP_S)
	return crossing


func _sea(crossing: Crossing, seconds: float, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		CrossingRide.of(crossing).step(STEP_S)
		_look(crossing.body_of(1)).step(STEP_S)
		if each.is_valid():
			each.call()


func test_overboard_and_back_nothing_jumps_and_the_body_is_where_it_was() -> void:
	for route: StringName in [&"raft", &"almendron", &"tabla"]:
		var crossing := _crossing(route)
		var body := crossing.body_of(1)
		var look := _look(body)
		var drawn: Array[Vector2] = [look.global_position]
		var most: Array[float] = [0.0]
		var watch := func() -> void:
			most[0] = maxf(most[0], drawn[0].distance_to(look.global_position))
			drawn[0] = look.global_position
		crossing.throw_in(1)
		var swims_at: Vector2 = body.global_position
		_sea(crossing, 2.0, watch)
		assert_eq(body.global_position, swims_at, "%s: the body is where the crossing put it" % route)
		assert_lte(most[0], 6.0, "%s: over the edge without a jump" % route)
		assert_true(look.water.keeps_up(), "%s: and swims to keep up" % route)
		assert_eq(look.sprite.animation, &"stroke_up")
		assert_true(look.water.under.wake_on)
		crossing.bring_aboard(1)
		var stands_at: Vector2 = body.global_position
		_sea(crossing, 1.6, watch)
		assert_eq(body.global_position, stands_at)
		assert_lte(most[0], 6.0, "%s: and back without one" % route)
		assert_eq(look.position, look.ride_px)
		assert_eq(look.sprite.offset.y, PlayerPose.OFFSET.y)
		assert_false(look.water.under.wake_on)
		crossing.queue_free()


func test_who_pushes_at_the_edge_totters_and_who_paddles_does_not() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	var look := _look(body)
	var deck: Rect2 = crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - 0.5, deck.get_center().y)
	body.intent = MoveIntent.create(Vector2.RIGHT)
	_sea(crossing, 0.15)
	assert_false(look.water.flails(), "not at the first push")
	_sea(crossing, 0.35)
	assert_true(look.water.flails())
	assert_eq(look.sprite.animation, &"cheer_side")
	assert_false(look.sprite.flip_h)
	crossing.steer.paddlers[1] = CrossingSteer.EAST
	_sea(crossing, 0.1)
	assert_false(look.water.flails(), "whoever reaches for the paddle stands")
	assert_eq(look.position, look.ride_px)


func test_a_wet_body_swims_at_once_though_its_states_lag() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	body.movement_state = MovementStep.Move.WALK
	_sea(crossing, 1.5)
	assert_true(PlayerPose.shows_water_line(_look(body).pose), "never a man who stands on the sea")
	crossing.bring_aboard(1)
	body.movement_state = MovementStep.Move.SWIM
	_sea(crossing, 1.6)
	assert_eq(_look(body).pose, PlayerPose.Pose.STANDING, "nor one who swims on the planks")


# --- a shark's pass ------------------------------------------------------------------------------

const SHARK := CrossingBeat.Kind.SHARK_PASS
const E := CrossingBeat.Side.EAST
const W := CrossingBeat.Side.WEST


func _shark_crossing(route: StringName, at_s: float, side: CrossingBeat.Side, players: int = 1) -> Crossing:
	var crossing := CrossingRig.make(self, route, players, 100.0, 90.0, [CrossingBeat.create(at_s, SHARK, 0, side)] as Array[RefCounted])
	crossing.set_physics_process(false)
	return crossing


# Runs the crossing to `until_s`, its sharks drawn every step; `each` is told the pass and the seconds to its strike.
func _swim_pass(crossing: Crossing, until_s: float, each: Callable) -> void:
	var sharks := CrossingSharks.of(crossing)
	sharks.set_process(false)
	while crossing.elapsed_s < until_s:
		crossing.advance(STEP_S)
		sharks.step(STEP_S)
		var pass_shown: CrossingSharks.Shown = sharks.shown(0)
		if pass_shown != null and pass_shown.sprite != null:
			each.call(pass_shown, crossing.elapsed_s - (crossing.plan.beat_at(0) as CrossingBeat).time_s)


func test_a_pass_comes_circles_rushes_and_strikes_the_hull_at_the_beat_and_goes() -> void:
	for tiger: bool in [false, true]:
		for side: CrossingBeat.Side in [E, W]:
			var crossing := _shark_crossing(&"raft", 7.0, side)
			crossing.boss_pass = 0 if tiger else -1
			var way: float = 1.0 if side == E else -1.0
			# The hull as it is drawn, past the deck of the rules.
			var deck: Rect2 = CrossingRide.drawn_rect(crossing, 0)
			var parts: Array[int] = []
			var last: Array[Vector2] = [Vector2.INF]
			var worst: Array[float] = [0.0]
			var over: Array[String] = []
			var bites: Array[float] = []
			var bitten: Array[bool] = []
			var sharks := CrossingSharks.of(crossing)
			sharks.bit.connect(func(at: Vector2, swimmer: bool) -> void:
				bites.append(at.x)
				bitten.append(swimmer))
			_swim_pass(crossing, 13.5, func(pass_shown: CrossingSharks.Shown, t: float) -> void:
				var look: SharkPass = pass_shown.pass_look
				if look.part != SharkPass.Part.GONE:
					if parts.is_empty() or parts[-1] != look.part:
						parts.append(look.part)
					if last[0] != Vector2.INF:
						worst[0] = maxf(worst[0], last[0].distance_to(look.at))
					last[0] = look.at
				assert_eq(pass_shown.data.id, &"el_tigre" if tiger else &"reef_shark")
				var box: Rect2 = sharks.drawn_box(0)
				if box.has_area() and (box.intersects(deck) or not crossing.sea_rect().encloses(box)):
					over.append("%.2f %s" % [t, box])
				if look.part == SharkPass.Part.BITING and t < 0.1:
					var nose: float = box.position.x if way > 0.0 else box.end.x
					assert_almost_eq(nose, deck.end.x if way > 0.0 else deck.position.x, 1.5, "its jaws are on the planks")
					assert_eq(pass_shown.sprite.animation, &"strike")
					assert_eq(pass_shown.sprite.flip_h, way > 0.0, "turned to the hull"))
			var P2 := SharkPass.Part
			assert_eq(parts, [P2.COMING, P2.CIRCLING, P2.DRAWING_BACK, P2.RUSHING, P2.BITING, P2.AWAY, P2.AGAIN, P2.LEAVING] as Array[int])
			assert_lt(worst[0], 6.0, "it never jumps")
			assert_eq(over, [] as Array[String], "off the planks and in the sea")
			assert_eq(bites.size(), 1, "one strike")
			assert_false(bitten[0])
			crossing.get_parent().queue_free()


func test_the_rules_shark_is_where_it_was_and_only_its_look_is_put_out() -> void:
	var places: Array[PackedVector2Array] = []
	for drawn: bool in [false, true]:
		var crossing := _shark_crossing(&"raft", 6.0, E)
		var sharks := CrossingSharks.of(crossing)
		sharks.set_process(false)
		var seen := PackedVector2Array()
		var integrity := PackedFloat32Array()
		while crossing.elapsed_s < 9.0:
			crossing.advance(STEP_S)
			if drawn:
				sharks.step(STEP_S)
			for node: Node in crossing.session().entities.get_children():
				var shark := node as Creature
				if shark != null and shark.data.id == &"reef_shark":
					seen.append(shark.position)
					if drawn:
						assert_false((shark.get_node(^"Look") as CanvasItem).visible)
						assert_false((shark.get_node(^"Tell") as CanvasItem).visible, "no second fin")
			integrity.append(crossing.integrity.value)
		places.append(seen)
		places.append(PackedVector2Array([Vector2(integrity[-1], seen.size())]))
		crossing.get_parent().queue_free()
	assert_gt(places[0].size(), 100)
	assert_eq(places[0], places[2])
	assert_eq(places[1], places[3])


func test_at_a_swimmer_it_dives_and_comes_up_with_its_jaws_on_them() -> void:
	var crossing := _shark_crossing(&"raft", 6.0, E)
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	body.global_position = Vector2(crossing.deck_rect().end.x + 3.0, crossing.deck_center().y)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	var hidden: Array[bool] = [false]
	var gaps: Array[float] = []
	var told: Array[bool] = []
	var sharks := CrossingSharks.of(crossing)
	sharks.bit.connect(func(_at: Vector2, swimmer: bool) -> void: told.append(swimmer))
	_swim_pass(crossing, 6.3, func(pass_shown: CrossingSharks.Shown, t: float) -> void:
		if t > -0.7 and t < -0.3:
			hidden[0] = hidden[0] or not pass_shown.sprite.visible
		if t >= 0.0 and t < 0.1:
			gaps.append(sharks.drawn_box(0).position.x - body.global_position.x - CrossingRide.beside(crossing, 1, body.global_position).x))
	assert_true(hidden[0], "it goes under first")
	assert_eq(told, [true] as Array[bool])
	assert_gt(gaps.size(), 0)
	assert_between(gaps[0], 1.0, 8.0, "its jaws beside them")


func test_a_shark_that_is_sent_off_turns_and_flees_and_one_with_nobody_to_strike_does_not() -> void:
	var crossing := _shark_crossing(&"raft", 6.0, E)
	var sharks := CrossingSharks.of(crossing)
	var fled: Array[Vector2] = []
	var bites: Array[bool] = []
	sharks.fled.connect(func(at: Vector2) -> void: fled.append(at))
	sharks.bit.connect(func(_at: Vector2, swimmer: bool) -> void: bites.append(swimmer))
	var shown_after: Array[int] = [0]
	_swim_pass(crossing, 5.0, func(_pass: CrossingSharks.Shown, _t: float) -> void: pass)
	assert_true(crossing.shoo_shark(0))
	_swim_pass(crossing, 9.0, func(pass_shown: CrossingSharks.Shown, _t: float) -> void:
		if pass_shown.pass_look.part == SharkPass.Part.FLEEING:
			assert_gt(pass_shown.pass_look.heading.x, 0.0, "away from the hull")
			shown_after[0] += int(pass_shown.sprite.visible))
	assert_eq(fled.size(), 1)
	assert_gt(shown_after[0], 20, "it is seen going")
	assert_false(sharks.shown(0).sprite.visible)
	assert_eq(bites, [] as Array[bool])
	crossing.get_parent().queue_free()
	# A swimmer who neither bleeds nor tires, and no vessel.
	var alone := _shark_crossing(&"raft", 6.0, E)
	alone.hit_vessel(alone.integrity.value)
	var parts: Array[int] = []
	CrossingSharks.of(alone).bit.connect(func(_at: Vector2, swimmer: bool) -> void: bites.append(swimmer))
	_swim_pass(alone, 12.0, func(pass_shown: CrossingSharks.Shown, _t: float) -> void:
		if not parts.has(pass_shown.pass_look.part):
			parts.append(pass_shown.pass_look.part))
	assert_false(parts.has(SharkPass.Part.RUSHING))
	assert_true(parts.has(SharkPass.Part.LEAVING), "it looks and goes")
	assert_eq(bites, [] as Array[bool])


func test_between_two_boards_it_goes_up_and_down_and_touches_neither() -> void:
	var crossing := _shark_crossing(&"tabla", 6.0, E, 4)
	for index: int in 3:
		var over: Array[String] = []
		var spot: Vector2 = crossing.deck_rect_of(index + 1).get_center() + Vector2(8.0 + 16.0, 0.0)
		crossing.fins[0] = spot
		crossing.elapsed_s = 1.0
		var sharks := CrossingSharks.of(crossing)
		sharks._shown.clear()
		sharks._last_s = NAN
		sharks.set_process(false)
		for step: int in 260:
			crossing.elapsed_s += STEP_S
			sharks.step(STEP_S)
			var box: Rect2 = sharks.drawn_box(0)
			for peer: int in [1, 2, 3, 4]:
				if box.has_area() and box.intersects(crossing.deck_rect_of(peer)):
					over.append("%.2f %s" % [crossing.elapsed_s - 6.0, box])
		assert_eq(over, [] as Array[String], "beside board %d" % (index + 1))


func test_the_pass_fits_an_animal_of_any_length() -> void:
	for long: float in [10.0, 16.0, 24.0, 36.0, 60.0]:
		var size := FishSize.new()
		size.nose_px = long
		size.tail_px = long
		size.half_wide_px = long * 0.4
		size.bite_frames = 4
		size.bite_frame = 2
		var look := SharkPass.new(size, Vector2(100.0, 0.0), 1.0, 170.0, -5.0)
		var turn := SideTurn.new()
		var last: Vector2 = Vector2.INF
		var bites: Array[int] = []
		for step: int in roundi(10.9 / STEP_S):
			var t: float = -5.0 + step * STEP_S
			look.look(t)
			var facing: Vector2 = turn.step(look.heading, true, STEP_S)
			var half: float = long if CreatureAnim.facing_suffix(facing) == CreatureAnim.SIDE else size.half_wide_px
			if look.part != SharkPass.Part.GONE and look.depth < 0.9:
				assert_gte(look.at.x - half, 99.9, "%d px long, %.2f s, %s" % [int(long), t, SharkPass.Part.keys()[look.part]])
			if look.part != SharkPass.Part.GONE:
				if look.depth < 1.0:
					assert_lte(look.at.x + half, 270.1, "%d px long, %.2f s, %s: in the open water" % [int(long), t, SharkPass.Part.keys()[look.part]])
				if last != Vector2.INF:
					assert_lt(last.distance_to(look.at), 6.0, "%d px long, %.2f s, %s: no leap" % [int(long), t, SharkPass.Part.keys()[look.part]])
				last = look.at
			if look.bite >= 0 and (bites.is_empty() or bites[-1] != look.bite):
				bites.append(look.bite)
		assert_eq(bites, [0, 1, 2, 3] as Array[int], "every frame of its strike, the jaws shut at the beat")


# --- a hunter off an island ----------------------------------------------------------------------

func _look_of(creature: Creature) -> CreatureLook:
	return creature.get_node(^"Look") as CreatureLook


func test_a_shark_rushes_at_its_prey_and_its_jaws_are_on_them_at_the_strike() -> void:
	for id: StringName in [&"reef_shark", &"tiburon_toro", &"el_tigre"]:
		for side: float in [-1.0, 1.0]:
			var rig := CreatureRig.make(self)
			var body := rig.player(Vector2i(18, 15))
			body.auto_advance = false
			body.set_physics_process(false)
			body.terrain = rig.terrain
			body.movement_state = MovementStep.Move.SWIM
			body.meters.set_status(DataEnums.Status.BLEEDING, true)
			var data := (GameState.content.get_entry(&"creatures", id) as CreatureData).duplicate() as CreatureData
			data.circle_time_s = Vector2(3.0, 3.0)
			var shark := rig.creature(id, Vector2i(18 + int(side) * 3, 15), data)
			var look := _look_of(shark)
			var brain := shark.brain as PatrolCircleStrike
			var most: Array[float] = [0.0]
			var last: Vector2 = Vector2.INF
			var told: Array[Vector2] = []
			look.swim.bit.connect(func(at: Vector2) -> void: told.append(at))
			for step: int in 60 * 8:
				shark.advance(STEP_S)
				look.step(STEP_S)
				if last != Vector2.INF:
					most[0] = maxf(most[0], last.distance_to(look.global_position))
				last = look.global_position
				if brain.strikes > 0:
					break
			assert_eq(brain.strikes, 1, "%s struck" % id)
			assert_eq(told.size(), 1, "and was seen to, in the same step")
			assert_eq(look.sprite.animation, &"strike")
			var size := FishSize.of(shark.data, look.art.entry(id))
			assert_almost_eq(absf(look.global_position.x - body.global_position.x), size.nose_px + HunterSwim.PREY_PX, 1.5, "its jaws on them, its body beside them")
			assert_eq(look.sprite.flip_h, look.global_position.x > body.global_position.x, "and turned to them")
			assert_lt(most[0], 12.0, "without a leap of a tile")
			for step: int in 90:
				shark.advance(STEP_S)
				look.step(STEP_S)
				most[0] = maxf(most[0], last.distance_to(look.global_position))
				last = look.global_position
			assert_lt(most[0], 12.0, "nor on its way back")
			assert_eq(look.swim.offset, Vector2.ZERO, "it ends where the rules have it")
			rig.root.queue_free()


func test_the_hammerhead_goes_under_the_planks_and_bites_beside_them() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	var riders := CrossingCreatures.attach(crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [GameState.content.get_entry(&"creatures", &"cornuda") as CreatureData] as Array[CreatureData])
	if riders.creatures().is_empty():
		riders.place([GameState.content.get_entry(&"creatures", &"cornuda") as CreatureData] as Array[CreatureData])
	var shark: Creature = riders.creatures()[0]
	var look := _look_of(shark)
	crossing.throw_in(1)
	body.movement_state = MovementStep.Move.SWIM
	var bites: Array[Vector2] = []
	look.swim.bit.connect(func(at: Vector2) -> void: bites.append(at))
	var most: float = 0.0
	var last: Vector2 = Vector2.INF
	for step: int in 60 * 8:
		shark.advance(STEP_S)
		look.step(STEP_S)
		if last != Vector2.INF:
			most = maxf(most, last.distance_to(look.global_position))
		last = look.global_position
	assert_lt(look.z_index, (crossing.get_node(^"Deck") as Node2D).z_index, "the vessel hides what swims under it")
	assert_eq(bites, [body.global_position + _look(body).ride_px] as Array[Vector2])
	assert_lt(most, 12.0, "without a leap")


func test_a_windup_cut_short_strikes_nobody() -> void:
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(18, 15))
	body.terrain = rig.terrain
	body.movement_state = MovementStep.Move.SWIM
	var shark := rig.shark(Vector2i(20, 15))
	var look := _look_of(shark)
	shark.state_id = PatrolCircleStrike.State.CIRCLE
	for step: int in 30:
		shark.windup = 0.45 + step / 60.0
		look.step(STEP_S)
	assert_ne(look.swim.offset, Vector2.ZERO, "it was about to")
	shark.windup = 0.0
	shark.state_id = PatrolCircleStrike.State.LEAVE
	var bites: Array[int] = [0]
	look.swim.bit.connect(func(_at: Vector2) -> void: bites[0] += 1)
	for step: int in 60:
		look.step(STEP_S)
	assert_eq(bites[0], 0)
	assert_eq(look.swim.offset, Vector2.ZERO)


# --- turning -------------------------------------------------------------------------------------

func test_a_long_animal_turns_by_its_other_view_and_never_flickers() -> void:
	var turn := SideTurn.new()
	var last: StringName = &""
	var changes: Array[float] = []
	var flips: Array[float] = []
	var side: float = 0.0
	# Once round at the pace of a circling shark, its way shaking a little each step.
	for step: int in 380:
		var angle: float = TAU * step / 380.0 + 0.3 + 0.12 * (1.0 if step % 2 == 0 else -1.0)
		var facing: Vector2 = turn.step(Vector2.from_angle(angle), true, STEP_S)
		var suffix: StringName = CreatureAnim.facing_suffix(facing)
		if last != &"" and suffix != last:
			changes.append(step * STEP_S)
		if suffix == CreatureAnim.SIDE:
			if side != 0.0 and signf(facing.x) != side and last == CreatureAnim.SIDE:
				flips.append(step * STEP_S)
			side = signf(facing.x)
		last = suffix
	assert_eq(changes.size(), 4, "side, down, side, up, and round")
	assert_eq(flips, [] as Array[float], "never from one side to the other at once")
	for index: int in range(1, changes.size()):
		assert_gt(changes[index] - changes[index - 1], 0.5)
	turn = SideTurn.new()
	turn.step(Vector2.RIGHT, true, STEP_S)
	# bicho-que-se-ve-venir: once that side has lasted, and not on its first frame.
	var kept_s: float = 0.0
	while CreatureAnim.facing_suffix(turn.step(Vector2(-1.0, -0.1), true, STEP_S)) == CreatureAnim.SIDE and kept_s < 1.0:
		kept_s += STEP_S
	assert_between(kept_s, SideTurn.LASTS_S - STEP_S * 2.0, SideTurn.LASTS_S + STEP_S)
	assert_eq(CreatureAnim.facing_suffix(turn.drawn), CreatureAnim.UP, "back the way it came, by the nearer view")
	for step: int in 12:
		turn.step(Vector2(-1.0, -0.1), true, STEP_S)
	assert_eq(turn.drawn, Vector2(-1.0, -0.1))
	# With one view alone it holds each side a moment.
	turn = SideTurn.new()
	var held: int = 0
	var was: float = 1.0
	turn.step(Vector2.RIGHT, false, STEP_S)
	for step: int in 120:
		var facing: Vector2 = turn.step(Vector2.LEFT if (step / 2) % 2 == 0 else Vector2.RIGHT, false, STEP_S)
		if facing.x != was:
			held += 1
		was = facing.x
	assert_lte(held, 12, "no more than five a second and a bit")


func test_a_sheet_with_a_turning_picture_shows_it_between_two_views() -> void:
	var frames := SpriteFrames.new()
	var cell := PlaceholderTexture2D.new()
	cell.size = Vector2(32.0, 16.0)
	for name: StringName in [&"move_side", &"move_up", &"move_down", &"turn", &"idle"]:
		frames.add_animation(name)
		frames.add_frame(name, cell)
	frames.remove_animation(&"default")
	var anim := CreatureAnim.new()
	var entry := CreatureArtEntry.new()
	anim.observe(Vector2.ZERO, STEP_S)
	anim.observe(Vector2.ONE, STEP_S)
	assert_eq(anim.update(frames, entry, &"circle", Vector2.RIGHT, STEP_S), &"move_side")
	assert_eq(anim.update(frames, entry, &"circle", Vector2.UP, STEP_S), &"turn")
	for step: int in 7:
		anim.observe(Vector2(step, 0.0), STEP_S)
		anim.update(frames, entry, &"circle", Vector2.UP, STEP_S)
	assert_eq(anim.animation, &"move_up")
