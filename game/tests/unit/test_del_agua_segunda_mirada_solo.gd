extends GutTest
## del-agua-a-la-balsa, what a second reading of it found: moments in which the first drawing jumped, repeated
## itself or put the marks on somebody else (art-pass "Into the water and out of it", "Wading", "A shark's pass is
## seen", "A hunter strikes with its body"). Offline, with 1 player wherever one is enough; the looks are stepped
## by hand.

const P := preload("res://scripts/art/water_passage.gd")
const STEP_S: float = 1.0 / 60.0
const TILE: float = 16.0
const SHARK := CrossingBeat.Kind.SHARK_PASS
const E := CrossingBeat.Side.EAST


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	HurtCues.reduce_flashes = false


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func _crossing(route: StringName, players: int = 1, beats: Array[RefCounted] = []) -> Crossing:
	var crossing := CrossingRig.make(self, route, players, 100.0, 90.0, beats)
	crossing.set_physics_process(false)
	CrossingSharks.of(crossing).set_process(false)
	for peer: int in crossing.peers():
		_look(crossing.body_of(peer)).set_process(false)
	_sea(crossing, STEP_S)
	return crossing


func _sea(crossing: Crossing, seconds: float, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		CrossingRide.of(crossing).step(STEP_S)
		for peer: int in crossing.peers():
			_look(crossing.body_of(peer)).step(STEP_S)
		if each.is_valid():
			each.call()


# `peer` goes in as the crossing's own step does it: the state, and the body beside the hull.
func _throw(crossing: Crossing, peer: int = 1) -> void:
	var body := crossing.body_of(peer)
	crossing.throw_in(peer)
	body.global_position = crossing._edge_outside(body.global_position, crossing.deck_rect_of(peer))


func _ground(rows: Dictionary) -> GridTerrain:
	var terrain := GridTerrain.new()
	for y: int in range(0, 12):
		for x: int in range(0, 24):
			var ground: DataEnums.Terrain = DataEnums.Terrain.DEEP
			for from: int in rows:
				if x >= from:
					ground = rows[from]
			terrain.cells[Vector2i(x, y)] = ground
	return terrain


func _ashore(terrain: GridTerrain, at: Vector2) -> PlayerBody:
	var session := CrossingRig.make_session(self, 1)
	var body: PlayerBody = session.body(1)
	body.auto_advance = false
	body.set_physics_process(false)
	body.terrain = terrain
	body.global_position = at
	_look(body).set_process(false)
	_look(body).step(STEP_S)
	return body


# --- in and out ----------------------------------------------------------------------------------

func test_a_climb_gets_up_at_the_edge_wherever_the_body_was_put() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	var look := _look(body)
	body.global_position.x = crossing.deck_rect().end.x - 2.0
	_throw(crossing)
	var swims_at: Vector2 = body.global_position
	_sea(crossing, 2.0)
	crossing.bring_aboard(1)
	var deck: Rect2 = crossing.deck_rect()
	assert_gt(minf(body.global_position.x - deck.position.x, deck.end.x - body.global_position.x), 12.0, "its place is well inside")
	var up_at: Array[Vector2] = []
	var walked: Array[int] = [0]
	_sea(crossing, 1.6, func() -> void:
		if look.water.passage.act == P.Act.HEAVE:
			assert_eq(look.facing.dir, Facing.Dir.RIGHT if swims_at.x < deck.position.x else Facing.Dir.LEFT, "its face to the planks")
		if look.water.passage.act == P.Act.BOARD:
			walked[0] += 1
			if up_at.is_empty():
				up_at.append(look.global_position - look.ride_px))
	assert_eq(up_at.size(), 1)
	var sides: Rect2 = CrossingRide.sides(crossing, deck)
	var gap: float = minf(minf(absf(up_at[0].x - sides.position.x), absf(up_at[0].x - sides.end.x)), minf(absf(up_at[0].y - sides.position.y), absf(up_at[0].y - sides.end.y)))
	assert_lt(gap, 4.0, "it kneels on the edge it came over: %s of %s" % [up_at[0], sides])
	assert_gt(sides.size.x, deck.size.x, "which is the picture's, past the deck")
	assert_gt(walked[0], 6, "and walks from there")


func test_the_head_anchor_of_a_swimmer_is_the_same_beside_the_hull_and_far_off() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	var anchor := body.get_node(^"BodyLook") as BodyLook
	crossing.throw_in(1)
	body.movement_state = MovementStep.Move.SWIM
	body.global_position = Vector2(crossing.deck_rect().end.x + 1.0, crossing.deck_center().y)
	var near: float = anchor.head_anchor_y()
	body.global_position.x += 60.0
	assert_eq(near, anchor.head_anchor_y())


func test_a_state_that_comes_before_the_place_still_shows_the_fall() -> void:
	# As a client has a teammate: told it swims a moment before it is drawn off the rock.
	var body := _ashore(_ground({0: DataEnums.Terrain.ROCK, 4: DataEnums.Terrain.DEEP}), Vector2(3.6 * TILE, 5.5 * TILE))
	var look := _look(body)
	var told: Array[String] = []
	look.water.plunged.connect(func(_at: Vector2, _hard: bool) -> void: told.append("in"))
	look.water.surfaced.connect(func(_at: Vector2) -> void: told.append("up"))
	body.movement_state = MovementStep.Move.SWIM
	for i: int in 60:
		body.global_position.x += 60.0 * STEP_S
		look.step(STEP_S)
		if not TerrainQuery.is_water(body.terrain.terrain_at(body.cell())):
			assert_eq(look.sprite.offset, PlayerPose.OFFSET, "on the rock it stands on it")
			assert_false(PlayerPose.shows_water_line(look.pose))
	assert_eq(told, ["in", "up"] as Array[String])


func test_who_falls_in_diving_goes_over_the_edge_first_and_stays_under() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	var look := _look(body)
	var told: Array[String] = []
	look.water.plunged.connect(func(_at: Vector2, hard: bool) -> void: told.append("hard" if hard else "soft"))
	look.water.surfaced.connect(func(_at: Vector2) -> void: told.append("up"))
	for late: bool in [false, true]:
		told.clear()
		var last: Array[Vector2] = [look.global_position]
		var most: Array[float] = [0.0]
		var watch := func() -> void:
			most[0] = maxf(most[0], last[0].distance_to(look.global_position))
			last[0] = look.global_position
		_throw(crossing)
		if late:
			body.movement_state = MovementStep.Move.SWIM
			_sea(crossing, STEP_S, watch)
		body.movement_state = MovementStep.Move.DIVE
		_sea(crossing, 2.0, watch)
		assert_eq(told, ["hard"] as Array[String], "one splash, and it does not come up")
		assert_lte(most[0], 6.0, "no jump to the water")
		assert_eq(look.water.passage.sink_px(), WaterTuning.UNDER)
		body.movement_state = MovementStep.Move.SWIM
		_sea(crossing, 1.0)
		assert_eq(told, ["hard", "up"] as Array[String], "until its player comes up")
		crossing.bring_aboard(1)
		body.movement_state = MovementStep.Move.WALK
		_sea(crossing, 1.6)


func test_who_goes_down_wading_does_not_fall_as_on_land() -> void:
	var ground := _ground({0: DataEnums.Terrain.BEACH, 4: DataEnums.Terrain.SHALLOWS})
	var body := _ashore(ground, Vector2(5.0 * TILE, 5.5 * TILE))
	body.movement_state = MovementStep.Move.SWIM
	var look := _look(body)
	for i: int in 30:
		look.step(STEP_S)
	assert_true(look.water.passage.wading())
	body.set_downed(true)
	look.step(STEP_S)
	assert_true(PlayerPose.lies(look.pose))
	assert_false(look.falling(), "it goes down in the water")
	# On the sand it falls, as ever.
	var dry := _ashore(ground, Vector2(2.0 * TILE, 5.5 * TILE))
	dry.set_downed(true)
	_look(dry).step(STEP_S)
	assert_true(_look(dry).falling())


func test_a_drawn_body_moves_before_its_look_places_the_figure() -> void:
	var body := _ashore(_ground({0: DataEnums.Terrain.BEACH}), Vector2(2.0 * TILE, 5.5 * TILE))
	var net := body.get_node(^"PlayerNet") as PlayerNet
	assert_lt(net.process_priority, _look(body).process_priority)
	assert_gt(net.process_priority, CrossingRide.PRIORITY)


func test_who_hangs_on_a_hull_is_never_drawn_on_its_feet() -> void:
	var passage := P.new()
	var now := P.Moment.new()
	now.at = Vector2(140.0, 50.0)
	now.edge = Vector2(132.0, 50.0)
	now.is_in = P.In.WATER
	now.by = P.By.HULL
	passage.step(STEP_S, now)
	now.hauling = true
	var least: float = INF
	for i: int in 180:
		passage.step(STEP_S, now)
		least = minf(least, passage.sink)
		assert_eq(passage.figure, P.Figure.POSE, "a swimmer that pulls itself up")
		assert_false(passage.wading())
	assert_lt(least, 9.0)


func test_at_the_south_edge_a_slanted_push_leans_south() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	var deck: Rect2 = crossing.deck_rect()
	body.global_position = Vector2(deck.get_center().x, deck.end.y - 0.5)
	for push: Vector2 in [Vector2(-1.0, 1.0).normalized(), Vector2(0.9, 0.2)]:
		body.intent = MoveIntent.create(push)
		assert_eq(DeckEdge.pushes_off(deck, body), Vector2.DOWN)
	body.intent = MoveIntent.create(Vector2.LEFT)
	assert_eq(DeckEdge.pushes_off(deck, body), Vector2.ZERO, "along the edge is no push")
	# And it looks where it leans, though it slides along the planks.
	body.intent = MoveIntent.create(Vector2(-1.0, 1.0).normalized())
	_sea(crossing, 0.5, func() -> void: body.global_position.x -= 0.4)
	assert_true(_look(body).water.flails())
	assert_eq(_look(body).facing.dir, Facing.Dir.DOWN)


func test_the_hands_of_a_wader_are_as_low_as_the_wader() -> void:
	var body := _ashore(_ground({0: DataEnums.Terrain.BEACH, 4: DataEnums.Terrain.SHALLOWS}), Vector2(5.0 * TILE, 5.5 * TILE))
	body.movement_state = MovementStep.Move.SWIM
	var look := _look(body)
	for i: int in 30:
		look.step(STEP_S)
	assert_true(look.water.passage.wading())
	assert_gt(look.hands_drop(), 2.0)
	assert_eq(look.hands_drop(), look.sprite.offset.y - PlayerPose.OFFSET.y)


func test_solo_the_tide_comes_up_round_one_who_stands_still() -> void:
	var terrain := _ground({0: DataEnums.Terrain.BEACH, 4: DataEnums.Terrain.SHALLOWS})
	var body := _ashore(terrain, Vector2(4.5 * TILE, 5.5 * TILE))
	body.movement_state = MovementStep.Move.SWIM
	var name_over := body.get_node(^"Look") as PlayerLook
	name_over.step(STEP_S)
	var looks := body.find_children("*", "BodyLook", true, false)
	assert_eq(looks.size(), 1)
	var before: float = (looks[0] as BodyLook).head_anchor_y()
	for y: int in range(0, 12):
		for x: int in range(0, 24):
			terrain.set_cell(Vector2i(x, y), DataEnums.Terrain.DEEP)
	terrain.revision += 1
	assert_gt((looks[0] as BodyLook).head_anchor_y(), before + 1.0, "the name goes down with the head, without a step taken")


func test_a_pull_shows_on_the_one_who_is_pulled() -> void:
	var crossing := _crossing(&"raft", 3)
	for peer: int in [2, 3]:
		crossing.throw_in(peer)
		crossing.body_of(peer).global_position = Vector2(crossing.deck_rect().end.x + 1.0, crossing.deck_center().y + 8.0 * peer)
	# As a fourth player's screen has it: only what the mate's work is shown to be.
	var mate := crossing.body_of(1)
	mate.work_shown.prompt_id = BodyWater.PULL_PROMPT
	mate.work_shown.at = crossing.body_of(2).global_position
	mate.work_shown.duration_s = 2.0
	assert_true(BodyWater._works_on(mate, BodyWater.PULL_PROMPT, crossing.body_of(2), 2))
	assert_false(BodyWater._works_on(mate, BodyWater.PULL_PROMPT, crossing.body_of(3), 3), "8 px away, and nobody pulls them")


# --- a shark's pass ------------------------------------------------------------------------------

func _pass_at(at_s: float) -> Array[RefCounted]:
	return [CrossingBeat.create(at_s, SHARK, 0, E)] as Array[RefCounted]


func _swim(crossing: Crossing, until_s: float, each: Callable = Callable()) -> void:
	var sharks := CrossingSharks.of(crossing)
	while crossing.elapsed_s < until_s:
		crossing.advance(STEP_S)
		sharks.step(STEP_S)
		if each.is_valid():
			each.call()


func _rules_sharks(crossing: Crossing) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in crossing.session().entities.get_children():
		var creature := node as Creature
		if creature != null and creature.data.id == &"reef_shark" and not creature.is_queued_for_deletion():
			found.append(creature)
	return found


func test_a_pass_that_changes_its_mind_never_jumps_and_is_on_time() -> void:
	var size := FishSize.new()
	var there := Vector2(130.0, 30.0)
	for at_s: float in [-3.0, -1.6, -0.8, -0.45, -0.3]:
		for to: Array in [[there, true], [Vector2.INF, false], [Vector2.INF, true]]:
			for from: Array in [[there, true], [Vector2.INF, false], [Vector2.INF, true]]:
				if from == to:
					continue
				var look := SharkPass.new(size, Vector2(100.0, 0.0), 1.0, 170.0, -5.0)
				var last: Vector2 = Vector2.INF
				var worst: float = 0.0
				var t: float = -5.0
				while t < 5.8:
					if t < 0.0:
						var goes: Array = to if t >= at_s else from
						look.choose(t, goes[0], 1.0, goes[1])
					look.look(t)
					if last != Vector2.INF and look.part != SharkPass.Part.GONE:
						worst = maxf(worst, last.distance_to(look.at))
					last = look.at
					if absf(t) < STEP_S * 0.5 and to[1]:
						var bites_at: Vector2 = to[0] if to[0] != Vector2.INF else Vector2(100.0, 0.0)
						assert_lt(absf(look.at.x - bites_at.x - size.nose_px), SharkPass.PREY_PX + 0.5, "its jaws are there at the strike")
					t += STEP_S
				assert_lt(worst, 9.0, "%s to %s at %.2f" % [from, to, at_s])


func test_a_killed_shark_is_gone_from_its_pass_and_lies_where_it_was_seen() -> void:
	var crossing := _crossing(&"raft", 1, _pass_at(6.0))
	var sharks := CrossingSharks.of(crossing)
	_swim(crossing, 4.0)
	var pass_shown: CrossingSharks.Shown = sharks.shown(0)
	var shark: Creature = _rules_sharks(crossing)[0]
	(shark.get_node(^"Look") as CreatureLook).step(STEP_S)
	sharks.step(0.0)
	var seen_at: Vector2 = pass_shown.pass_look.at
	assert_true(pass_shown.sprite.visible)
	shark.modulate = Color(2.0, 2.0, 2.0)
	sharks.step(0.0)
	assert_gt(pass_shown.sprite.modulate.r, 1.5, "the blow lights up the shark that is seen")
	var fallen := FallenLook.lay(crossing.session().entities, shark.global_position, &"reef_shark", String(shark.name))
	assert_not_null(fallen)
	assert_lt(fallen.global_position.distance_to(seen_at), 12.0, "where it was seen, not where the rules had it")
	shark.free()
	var bites: Array[int] = [0]
	sharks.bit.connect(func(_at: Vector2, _swimmer: bool) -> void: bites[0] += 1)
	_swim(crossing, 7.0, func() -> void: assert_false(pass_shown.sprite.visible, "the dead one does not swim on"))
	assert_eq(bites[0], 0)
	for back: Creature in _rules_sharks(crossing):
		assert_true((back.get_node(^"Look") as CanvasItem).visible, "one that comes after it is seen as itself")


func test_the_tiger_swims_on_though_the_small_shark_that_stood_for_her_is_killed() -> void:
	var crossing := _crossing(&"raft", 1, _pass_at(6.0))
	crossing.boss_pass = 0
	var sharks := CrossingSharks.of(crossing)
	_swim(crossing, 4.0)
	var shark: Creature = _rules_sharks(crossing)[0]
	(shark.get_node(^"Look") as CreatureLook).step(STEP_S)
	sharks.step(0.0)
	var fallen := FallenLook.lay(crossing.session().entities, shark.global_position, &"reef_shark", String(shark.name))
	assert_not_null(fallen)
	assert_false(fallen.visible, "no reef shark lies where the tiger swims")
	assert_true(sharks.shown(0).sprite.visible)


func test_one_sent_off_does_not_take_the_next_ones_place() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(6.0, SHARK, 0, E), CrossingBeat.create(12.0, SHARK, 0, E)] as Array[RefCounted]
	var crossing := _crossing(&"raft", 1, beats)
	var sharks := CrossingSharks.of(crossing)
	_swim(crossing, 4.0)
	var first: Creature = sharks.shown(0).creature
	assert_true(crossing.shoo_shark(0))
	assert_true(first.is_queued_for_deletion(), "the rules let it go")
	first.free()
	_swim(crossing, 11.0)
	assert_null(sharks.shown(0).creature)
	var second: CrossingSharks.Shown = sharks.shown(1)
	assert_not_null(second)
	assert_true(is_instance_valid(second.creature))
	assert_lt((second.creature.global_position + CreatureLook.offset_of(second.creature)).distance_to(second.pass_look.at), 30.0, "its marks are on it")


func test_on_boards_the_jaws_are_on_the_board_the_strike_took() -> void:
	var crossing := _crossing(&"tabla", 3, _pass_at(6.0))
	var sharks := CrossingSharks.of(crossing)
	var bites: Array[Vector2] = []
	sharks.bit.connect(func(at: Vector2, _swimmer: bool) -> void: bites.append(at))
	var left: Array[float] = []
	_swim(crossing, 4.0)
	var warned: Vector2 = sharks.shown(0).edge
	# A rock on the way takes the board the fin was warned at, and the turn goes on.
	crossing.hit_vessel(10.0)
	for peer: int in [1, 2, 3]:
		left.append(crossing.boards[peer].value)
	_swim(crossing, 6.6)
	var struck: int = 0
	for peer: int in [1, 2, 3]:
		if crossing.boards[peer].value < left[peer - 1]:
			struck = peer
	assert_gt(struck, 0)
	assert_eq(bites.size(), 1)
	assert_almost_eq(bites[0].x, crossing.deck_rect_of(struck).end.x, 0.5, "on the board that lost, not at %s" % warned)


func test_a_board_gone_under_is_not_rushed_at() -> void:
	var crossing := _crossing(&"tabla", 2, _pass_at(6.0))
	var sharks := CrossingSharks.of(crossing)
	_swim(crossing, 3.0)
	var edge: Vector2 = sharks.shown(0).edge
	for peer: int in [1, 2]:
		if CrossingSharks._has_side_at(crossing.deck_rect_of(peer), edge):
			crossing.boards[peer].hit(1000.0)
	sharks.step(STEP_S)
	assert_false(sharks.shown(0).pass_look.strikes)


func test_who_comes_in_the_middle_of_a_pass_finds_it_where_it_is() -> void:
	for at_s: float in [3.0, 5.8, 7.0]:
		var crossing := _crossing(&"raft", 1, _pass_at(6.0))
		var sharks := CrossingSharks.of(crossing)
		_swim(crossing, at_s)
		var here: Vector2 = sharks.shown(0).pass_look.at
		var part: SharkPass.Part = sharks.shown(0).pass_look.part
		# The same crossing, seen by a screen that starts now.
		sharks.shown(0).sprite.free()
		sharks._shown.clear()
		sharks._last_s = NAN
		var told: Array[int] = [0]
		sharks.bit.connect(func(_at: Vector2, _swimmer: bool) -> void: told[0] += 1)
		sharks.step(0.0)
		assert_not_null(sharks.shown(0), "at %.1f" % at_s)
		assert_eq(sharks.shown(0).pass_look.part, part)
		assert_lt(sharks.shown(0).pass_look.at.distance_to(here), 1.0)
		if at_s > 6.0:
			_swim(crossing, at_s + 0.5)
			assert_eq(told[0], 0, "with no old bite")
		crossing.get_parent().queue_free()


func test_a_clock_set_back_a_little_tells_nothing_twice() -> void:
	var crossing := _crossing(&"raft", 1, _pass_at(6.0))
	var sharks := CrossingSharks.of(crossing)
	var told: Array[String] = []
	sharks.surfaced.connect(func(_at: Vector2) -> void: told.append("up"))
	sharks.lunged.connect(func(_at: Vector2) -> void: told.append("rush"))
	sharks.bit.connect(func(_at: Vector2, _swimmer: bool) -> void: told.append("bite"))
	_swim(crossing, 6.05)
	for t: float in [5.98, 5.7, 6.02, 6.08, 6.1]:
		crossing.elapsed_s = t
		sharks.step(STEP_S)
	assert_eq(told, ["up", "rush", "bite"] as Array[String])


# --- a hunter off an island ----------------------------------------------------------------------

func _hunter(rig: CreatureRig, id: StringName, at: Vector2) -> Creature:
	var shark := rig.creature(id, Vector2i(12, 12))
	shark.position = at
	shark.state_id = shark.brain.names().find(&"CIRCLE")
	shark.brain.state = shark.state_id
	return shark


func _swimmer(rig: CreatureRig, at: Vector2) -> PlayerBody:
	var body := rig.player(Vector2i(12, 12))
	body.terrain = rig.terrain
	body.global_position = at
	body.movement_state = MovementStep.Move.SWIM
	return body


func test_of_two_swimmers_it_rushes_at_the_one_it_circles() -> void:
	var rig := CreatureRig.make(self)
	var prey := _swimmer(rig, Vector2(200.0, 200.0))
	var mate := _swimmer(rig, Vector2(240.0, 200.0))
	for body: PlayerBody in [prey, mate]:
		body.meters.set_status(DataEnums.Status.BLEEDING, true)
	# On the mate's side of the circle round its prey: the mate is nearer.
	var shark := _hunter(rig, &"reef_shark", Vector2(248.0, 200.0))
	var look := shark.get_node(^"Look") as CreatureLook
	var rushes: Array[int] = [0]
	look.swim.lunged.connect(func(_at: Vector2) -> void: rushes[0] += 1)
	var wind: float = shark.data.windup_s
	var left: float = 0.6
	while left > 0.0:
		shark.windup = clampf(1.0 - left / wind, 0.0, 1.0)
		look.step(STEP_S)
		left -= STEP_S
	assert_eq(look.swim._who, prey)
	assert_eq(rushes[0], 1, "one rush, told once")
	# The host puts it beside whom it struck.
	shark.position = prey.global_position + Vector2(16.0, 0.0)
	shark.windup = 0.0
	shark.state_id = shark.brain.names().find(&"RETREAT")
	shark.brain.state = shark.state_id
	look.step(STEP_S)
	assert_eq(look.swim.act, HunterSwim.Act.BITING)
	assert_eq(look.swim._prey, prey.global_position)


func test_it_does_not_rush_at_the_dead_or_the_taken_and_one_it_killed_is_still_bitten() -> void:
	var rig := CreatureRig.make(self)
	var body := _swimmer(rig, Vector2(200.0, 200.0))
	var shark := _hunter(rig, &"reef_shark", Vector2(248.0, 200.0))
	var look := shark.get_node(^"Look") as CreatureLook
	var size := FishSize.of(shark.data, look.art.entry(&"reef_shark"))
	assert_eq(look.swim._likely(shark), body)
	body.captive = true
	assert_null(look.swim._likely(shark))
	body.captive = false
	look.swim._go_for(shark, body, size)
	body.meters.dead = true
	assert_null(look.swim._likely(shark))
	shark.position = body.global_position + Vector2(16.0, 0.0)
	assert_eq(look.swim._struck(shark), body)


func test_a_long_shark_comes_up_on_the_side_with_water_for_all_of_it() -> void:
	var rig := CreatureRig.make(self)
	# Three cells of water between them and the beach, and the tiger on that side.
	var body := _swimmer(rig, CreatureRig.center(Vector2i(CreatureRig.BEACH_COLUMNS + 2, 12)))
	var shark := _hunter(rig, &"el_tigre", body.global_position - Vector2(20.0, 30.0))
	var look := shark.get_node(^"Look") as CreatureLook
	assert_eq(HunterSwim._side_of(shark, body, FishSize.of(shark.data, look.art.entry(&"el_tigre"))), 1.0, "out at sea")
	body.global_position.x += 8.0 * TILE
	shark.position.x += 8.0 * TILE
	assert_eq(HunterSwim._side_of(shark, body, FishSize.of(shark.data, look.art.entry(&"el_tigre"))), -1.0, "its own where there is room")


func test_the_marks_of_a_hunter_drift_with_the_sea_on_a_crossing_alone() -> void:
	var rig := CreatureRig.make(self)
	assert_eq(HunterSwim._drift(_hunter(rig, &"reef_shark", Vector2(200.0, 200.0))), Vector2.ZERO)
	var crossing := _crossing(&"raft", 1, _pass_at(6.0))
	_swim(crossing, 3.0)
	assert_gt(HunterSwim._drift(_rules_sharks(crossing)[0]).y, 0.0)


# --- the raft's ropes ------------------------------------------------------------------------------

# --- who turns -----------------------------------------------------------------------------------

func test_solo_the_patrols_boats_come_about_and_are_seen_from_their_ends() -> void:
	for id: StringName in [&"patrol_boat", &"jet_ski"]:
		var rig := CreatureRig.make(self)
		var boat := rig.creature(id, Vector2i(12, 12))
		boat.state_id = PatrolRoute.State.LAP
		var look := boat.get_node(^"PatrolLook") as PatrolLook
		look.set_process(false)
		boat.facing = Vector2.RIGHT
		look.step(STEP_S)
		assert_eq([look.view, look.mirrored], [CreatureAnim.SIDE, false], String(id))
		boat.facing = Vector2.LEFT
		var seen: Array[StringName] = []
		var end_on_s: float = 0.0
		for i: int in 60:
			look.step(STEP_S)
			if look.view != CreatureAnim.SIDE:
				end_on_s += STEP_S
				assert_false(look.hull.flip_h, "one picture for both ways")
			if seen.is_empty() or seen[-1] != look.view:
				seen.append(look.view)
		assert_eq(seen, [CreatureAnim.DOWN, CreatureAnim.SIDE] as Array[StringName], "%s: its bow comes round, then its other side" % id)
		assert_almost_eq(end_on_s, PatrolLook.COMES_ROUND_S, 2.0 * STEP_S)
		assert_true(look.mirrored)
		for way: Array in [[Vector2.UP, CreatureAnim.UP], [Vector2.DOWN, CreatureAnim.DOWN]]:
			boat.facing = way[0]
			for i: int in 60:
				boat.position += (way[0] as Vector2) * 0.5
				look.step(STEP_S)
			assert_eq(look.view, way[1])
			assert_eq(look.hull.animation, StringName("move_%s" % way[1]))
			var picture: Vector2 = look.hull.sprite_frames.get_frame_texture(look.hull.animation, 0).get_size()
			var corner: Vector2 = look.hull.position + look.hull.offset
			assert_eq(corner.x, -picture.x * 0.5, "its middle on the boat's place")
			assert_between(corner.y + picture.y, 8.0, 60.0, "its near end south of it")
		# Along a diagonal it keeps the view it has.
		boat.facing = Vector2(0.75, 0.7)
		for i: int in 30:
			look.step(STEP_S)
		assert_eq(look.view, CreatureAnim.DOWN)


func test_an_animal_that_comes_about_shows_the_front_of_it() -> void:
	var art := load(CreatureArt.STANDARD_PATH) as CreatureArt
	for row: Array in [[&"stray_dog", &"move", &"turn"], [&"stray_dog", &"idle", &"turn"], [&"perro_jibaro", &"move", &"turn"], [&"hutia", &"move", &"turn"],
			[&"rata", &"move", &"turn"], [&"iguana", &"move", &"turn"], [&"el_viejo", &"hunt", &"hunt_turn"], [&"el_viejo", &"guard", &""], [&"perro_jibaro", &"growl", &""]]:
		var data := GameState.content.get_entry(&"creatures", row[0]) as CreatureData
		var anim := CreatureAnim.new()
		for i: int in 30:
			anim.observe(Vector2(i, 0.0), STEP_S)
			anim.update(data.sprite_frames, art.entry(data.id), row[1], Vector2.RIGHT, STEP_S)
		var shown: Array[StringName] = []
		for i: int in 30:
			anim.observe(Vector2(30 - i, 0.0), STEP_S)
			var now: StringName = anim.update(data.sprite_frames, art.entry(data.id), row[1], Vector2.LEFT, STEP_S)
			if String(now).ends_with("turn") and (shown.is_empty() or shown[-1] != now):
				shown.append(now)
				assert_true(CreatureAnim.flipped(now, anim.facing_drawn), "its head the new way already")
		assert_eq(shown, ([] if row[2] == &"" else [row[2]]) as Array, "%s %s" % [row[0], row[1]])


func test_who_pulls_a_rope_of_the_raft_works_at_it_with_both_hands() -> void:
	var crossing := _crossing(&"raft")
	var body := crossing.body_of(1)
	var look := _look(body)
	var stood: Vector2 = crossing.ropes.spot_of(crossing, 0) + Vector2(12.0, 0.0)
	body.global_position = stood
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	_sea(crossing, 0.2)
	assert_ne(look.gesture.now, BodyGesture.WORK, "not before they take hold")
	crossing.ropes.pull(crossing, 1, 0)
	_sea(crossing, 0.2)
	assert_eq(look.gesture.now, BodyGesture.WORK)
	assert_eq(look.facing.dir, Facing.Dir.LEFT, "facing the rope")
	assert_eq(body.global_position, stood, "drawing never moves the body")
	crossing.ropes.let_go(crossing, 1)
	_sea(crossing, 1.0)
	assert_ne(look.gesture.now, BodyGesture.WORK, "their hands are free again")


func test_a_pulled_rope_straightens_and_gives_at_each_tug() -> void:
	var slack: PackedVector2Array = RopePoint.loops(0.0, false, 0.0)
	assert_eq(slack, RopePoint.LOOSE, "slack as it always was")
	var bow := func(line: PackedVector2Array) -> float:
		var most: float = 0.0
		for at: Vector2 in line:
			most = maxf(most, at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[0], line[line.size() - 1])))
		return most
	var before: float = bow.call(slack)
	for share: float in [0.5, 1.0]:
		var now: float = bow.call(RopePoint.loops(share, false, 0.0))
		assert_lt(now, before, "straighter at %.1f" % share)
		before = now
	assert_lt(before, 1.0, "a line in the end")
	assert_eq(RopePoint.loops(0.3, false, 0.0), RopePoint.loops(0.3, false, 0.2), "still while nobody pulls")
	assert_ne(RopePoint.loops(0.3, true, 0.0), RopePoint.loops(0.3, true, RopePoint.TUG_S * 0.75), "it gives at each tug")
	for at: Vector2 in RopePoint.loops(0.6, true, 0.1):
		assert_eq(at, at.round(), "whole pixels")


func test_the_ropes_ride_with_the_planks_they_are_tied_to() -> void:
	var crossing := _crossing(&"raft")
	var point := crossing.ropes._points[0]
	var before: Vector2 = point.position
	var seen: Dictionary[Vector2, bool] = {}
	_swim(crossing, 6.0, func() -> void:
		CrossingRide.of(crossing).step(STEP_S)
		point._process(STEP_S)
		assert_eq(point._ride, CrossingRide.at(crossing, point.global_position))
		seen[point._ride] = true)
	assert_gt(seen.size(), 1, "the raft rides the waves")
	assert_eq(point.position, before, "the place to press stays where the rules have it")


# --- What the island left behind costs meanwhile --------------------------------------------------

func test_what_stands_off_the_screen_is_worked_out_now_and_then() -> void:
	var fires: Array[Fire] = []
	for at: Vector2 in [Vector2(200.0, 200.0), Vector2(3000.0, 200.0)] as Array[Vector2]:
		var fire := (load("res://scenes/structures/fire.tscn") as PackedScene).instantiate() as Fire
		fire.position = at
		fire.lit = true
		add_child_autofree(fire)
		fires.append(fire)
	var looks: Array[StructureLook] = []
	for fire: Fire in fires:
		var look := fire.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
		look.set_process(false)
		look._process(STEP_S)
		assert_true(look.sprite.visible, "the first frame is drawn wherever it is")
		look.sprite.visible = false
		look._process(STEP_S)
		looks.append(look)
	assert_true(looks[0].is_on_screen())
	assert_true(looks[0].sprite.visible, "on the screen, every frame")
	assert_false(looks[1].is_on_screen())
	assert_false(looks[1].sprite.visible, "off it, not yet")
	looks[1]._process(CreatureLook.AWAY_S)
	assert_true(looks[1].sprite.visible, "but before long")


func test_a_tall_thing_off_the_screen_opens_for_nobody() -> void:
	var house := Sprite2D.new()
	house.texture = GradientTexture2D.new()
	house.offset = Vector2(0.0, -32.0)
	house.position = Vector2(3000.0, 200.0)
	add_child_autofree(house)
	var shade := SeeThrough.over(house)
	var body := preload("res://scenes/player/player.tscn").instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	for at_x: float in [3000.0, 300.0]:
		house.position.x = at_x
		body.global_position = house.global_position + Vector2(0.0, -24.0)
		assert_false(shade.points_behind().is_empty(), "somebody is behind it")
		shade._process(STEP_S)
		assert_eq((house.material as ShaderMaterial).get_shader_parameter(&"seen") != null, at_x < 640.0, "it opens only where it can be seen")


func test_the_crossing_a_player_rides_is_found_among_those_there_are() -> void:
	var crossing := _crossing(&"raft", 2)
	var session: Node = crossing.get_parent()
	assert_eq(Crossing.ridden_by(session, 1), crossing)
	assert_null(Crossing.ridden_by(session, 99))
	assert_null(Crossing.ridden_by(self, 1), "of its own session only")
	session.remove_child(crossing)
	assert_null(Crossing.ridden_by(session, 1), "gone from it")
	session.add_child(crossing)
	assert_eq(Crossing.ridden_by(session, 1), crossing)
