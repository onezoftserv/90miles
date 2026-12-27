extends GutTest
## por-donde-viene-la-ola with company: a host and a client over ENet on localhost (NetHarness), and two riders of one
## crossing as this machine has them (CrossingRig). The client's sea never steps back when the host's word is
## a little late, and goes back when it is far off (crossing "A guest's sea never steps back"); a rider whose
## place comes before their state climbs over the side they hung on, and whoever swims at the hull stays in the
## water on every screen, however slow their line (art-pass "Over the side they hung on"); what one of them wins
## flies on both screens; a teammate's cast is seen; and a swell that throws two throws both to the side it runs
## to, one beside the other.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 8.0
const STEP_S: float = 1.0 / 60.0
const HOST: int = 1
const K := CrossingBeat.Kind

# Draws a friend wherever it is told, as one whose next word is late goes on.
class GoesOn extends NetMotion:
	var at: Vector2 = Vector2.ZERO

	func drawn(_clock: HostClock, _now_s: float, _fallback: Vector2) -> Vector2:
		return at


var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	FixtureRoutes.put_in()
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	FixtureRoutes.take_out()
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


# A host and `joiners` more at sea on one raft with nothing coming at it: their crossings, the host's first.
func _at_sea(joiners: int = 1) -> Array[Crossing]:
	var none: Array[Crossing] = []
	var host := net.add_host(_setup)
	var clients: Array[CoopSession] = []
	for index: int in joiners:
		clients.append(await net.join(_setup))
		assert_not_null(clients[index])
	assert_true(await net.settle())
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(HOST)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(HOST, &"raft"), "the raft leaves with all")
	var theirs_path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		return clients.all(func(client: CoopSession) -> bool:
			var found := client.get_node_or_null(theirs_path) as Crossing
			return found != null and found.plan != null)
	assert_true(await wait_until(built, TIMEOUT_S), "the joiners build the crossing")
	var ours := host.get_node_or_null("Crossing0") as Crossing
	if ours == null or not built.call():
		return none
	var all: Array[Crossing] = [ours]
	for client: CoopSession in clients:
		all.append(client.get_node(theirs_path) as Crossing)
	for crossing: Crossing in all:
		crossing.plan = CrossingPlan.create(600.0)
	return all


func _flights(crossing: Crossing) -> int:
	return crossing.session().get_children().filter(func(node: Node) -> bool: return node is TakeFly).size()


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


# From now on the steps `body`'s player makes reach the host `late` frames after they are made, `together` frames of them
# at once.
func _line(body: PlayerBody, late: int, together: int = 1) -> void:
	var send: Callable = CoopSession.of(body).send_intents
	var on_the_way: Array[Array] = []
	var made: Array[int] = [0]
	body.net._send = func(intents: Array[PendingIntent]) -> void:
		made[0] += 1
		if made[0] % together == 0:
			on_the_way.append([made[0] + late, intents])
		while not on_the_way.is_empty() and int(on_the_way[0][0]) <= made[0]:
			send.call(on_the_way.pop_front()[1])


# What `crossing`'s screen shows of `swimmer` for `steps` physics steps in which the host has them in the water: the
# frames in which it takes them for aboard, their climbs, the frames in which their body stands on the deck, those in
# which nobody is offered to pull them out, and the farthest their body went from one to the next. A `hitch` stops the
# game a fifth of a second, three times.
func _watch_a_swimmer(host: Crossing, crossing: Crossing, swimmer: int, steps: int, hitch: bool = false) -> Dictionary:
	var body := crossing.body_of(swimmer)
	var passage: WaterPassage = _look(body).water.passage
	var pull := crossing._points[swimmer * 2 + 1] as RescuePoint
	var deck: Rect2 = crossing.deck_rect().grow(-DeckEdge.INSIDE_PX * 0.5)
	var seen: Dictionary = {"aboard": 0, "climbs": 0, "on_deck": 0, "no_hand": 0, "jump": 0.0}
	var climbed: bool = false
	var was: Vector2 = body.global_position
	var from: int = Engine.get_physics_frames()
	var frame: int = 0
	while Engine.get_physics_frames() < from + steps:
		frame += 1
		if hitch and frame in [5, 15, 25]:
			OS.delay_msec(200)
		await wait_process_frames(1)
		if host.rider_state(swimmer) != Crossing.Rider.IN_WATER:
			fail_test("in the water all along")
			break
		seen["aboard"] += 1 if crossing.has_come_aboard(swimmer) else 0
		seen["climbs"] += 1 if passage.boarding() and not climbed else 0
		climbed = passage.boarding()
		seen["on_deck"] += 1 if deck.has_point(body.global_position) else 0
		seen["no_hand"] += 0 if pull.enabled else 1
		seen["jump"] = maxf(seen["jump"], body.global_position.distance_to(was))
		was = body.global_position
	return seen


# `swimmer` falls off the east side, and is seen in the water by everybody.
func _thrown_in(all: Array[Crossing], swimmer: int) -> void:
	all[0].throw_in(swimmer, 1.0)
	var out := func() -> bool: return all.all(func(crossing: Crossing) -> bool:
		return crossing.rider_state(swimmer) == Crossing.Rider.IN_WATER and not crossing.deck_rect().has_point(crossing.body_of(swimmer).global_position) \
			and _look(crossing.body_of(swimmer)).water.passage.act == WaterPassage.Act.NONE)
	assert_true(await wait_until(out, TIMEOUT_S), "in the water on every screen")


# Two riders of one crossing, with everything stepped by hand.
func _two(beats: Array = []) -> Crossing:
	var typed: Array[RefCounted] = []
	typed.assign(beats)
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, typed)
	crossing.set_physics_process(false)
	for peer: int in crossing.peers():
		_look(crossing.body_of(peer)).set_process(false)
	return crossing


# --- the guest's clock ------------------------------------------------------------------------------

# Both seas are stepped by hand, a sixtieth of a second a frame, so the word's own way over the line takes a frame or
# two of them however busy the machine is.
func test_the_joiners_sea_waits_for_a_word_that_is_a_little_late() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var theirs: Crossing = pair[1]
	pair[0].set_physics_process(false)
	theirs.set_process(false)
	# Nothing of before is still on its way.
	await wait_process_frames(10)
	# The word that comes now was on its way a sixth of a second longer than the last one.
	theirs.elapsed_s = pair[0].elapsed_s + 0.15
	theirs._wait_s = 0.0
	var was: float = theirs.elapsed_s
	var stood: int = 0
	pair[0].touch()
	for frame: int in 60:
		pair[0].advance(STEP_S)
		await wait_process_frames(1)
		theirs._process(STEP_S)
		assert_gte(theirs.elapsed_s, was, "never back")
		stood += 1 if theirs.elapsed_s == was else 0
		was = theirs.elapsed_s
	assert_between(stood, 8, 14, "it waited for as long as it was ahead")
	assert_lt(absf(theirs.elapsed_s - pair[0].elapsed_s), 0.1, "and goes on with the host's")
	# A word from a sea that is really elsewhere is taken at once.
	theirs.elapsed_s = pair[0].elapsed_s + 5.0
	pair[0].touch()
	for frame: int in 60:
		pair[0].advance(STEP_S)
		await wait_process_frames(1)
		theirs._process(STEP_S)
	assert_lt(absf(theirs.elapsed_s - pair[0].elapsed_s), 0.1, "far off, it goes there")


func test_the_clock_moves_before_the_hits_are_looked_for() -> void:
	var crossing := _two()
	assert_lt(crossing.process_priority, CrossingHits.of(crossing).process_priority)
	crossing.elapsed_s = 10.0
	crossing._apply_state({}, 100.0, 9.9)
	assert_eq(crossing.elapsed_s, 10.0, "a tenth ahead: it stands")
	crossing._apply_state({}, 100.0, 10.2)
	assert_eq(crossing.elapsed_s, 10.2, "behind: it goes on to the host's")
	crossing._apply_state({}, 100.0, 9.0)
	assert_eq(crossing.elapsed_s, 9.0, "over a second ahead: back")


# --- over the side ------------------------------------------------------------------------------------

func test_whoever_climbs_comes_over_the_side_whatever_word_comes_first() -> void:
	for state_first: bool in [true, false]:
		for east: bool in [true, false]:
			var crossing := _two()
			var body := crossing.body_of(2)
			var look := _look(body)
			var deck: Rect2 = crossing.deck_rect()
			look.step(STEP_S)
			crossing.throw_in(2, 1.0 if east else -1.0)
			for i: int in 120:
				look.step(STEP_S)
			assert_true(look.water.in_water())
			# The two halves of the host's one step, a few frames apart.
			var acts: Array[Callable] = [
				func() -> void: crossing._states[2] = Crossing.Rider.ABOARD,
				func() -> void: body.global_position = crossing._spot(1),
			]
			if not state_first:
				acts.reverse()
			acts[0].call()
			var heaved: bool = false
			for i: int in 90:
				if i == 4:
					acts[1].call()
				look.step(STEP_S)
				var drawn: Vector2 = body.global_position + look.water.passage.lag
				if look.water.passage.act == WaterPassage.Act.HEAVE and not heaved:
					heaved = true
					assert_lt(absf(drawn.x - (deck.end.x if east else deck.position.x)), 14.0, "state first %s: at the side they hung on" % state_first)
				if look.water.passage.figure == WaterPassage.Figure.SWIM and i > 4:
					assert_false(deck.grow(-14.0).has_point(drawn), "state first %s: no swimmer in the middle of the planks" % state_first)
			assert_true(heaved, "they climb")
			assert_false(look.water.in_water())


func test_whoever_falls_goes_over_at_once_though_their_place_comes_later() -> void:
	var crossing := _two()
	var look := _look(crossing.body_of(2))
	look.step(STEP_S)
	crossing._states[2] = Crossing.Rider.IN_WATER
	for i: int in 4:
		look.step(STEP_S)
		assert_ne(look.water.passage.act, WaterPassage.Act.NONE, "on the way over the side")
	assert_false(crossing.has_come_aboard(2))


func test_who_has_come_aboard_is_offered_no_hand() -> void:
	var crossing := _two()
	var body := crossing.body_of(2)
	crossing.throw_in(2, 1.0)
	assert_false(crossing.has_come_aboard(2))
	crossing._refresh_points()
	body.global_position = crossing._spot(1)
	assert_true(crossing.has_come_aboard(2), "their place says so before their state")
	crossing._refresh_points()
	for node: Node in crossing.get_children():
		var point := node as RescuePoint
		if point != null and point.kind == RescuePoint.Kind.PULL:
			assert_false(point.enabled, "nobody to pull in")
	# They may walk on before their state is told: on the planks up to the very edge, where whoever is aboard is kept.
	body.global_position = Vector2(crossing.deck_rect().end.x + 1.0, body.global_position.y)
	DeckEdge.keep_on(crossing.deck_rect(), body)
	assert_true(crossing.has_come_aboard(2), "they have not fallen back in")
	body.global_position = Vector2(crossing.deck_rect().end.x + Crossing.EDGE_GAP_PX, body.global_position.y)
	assert_false(crossing.has_come_aboard(2), "beside it they are in the water")


# The host makes a friend's steps in a heap when their line stutters, and puts the friend off the hull after them all.
func test_the_place_the_host_tells_of_a_swimmer_is_never_in_a_hull() -> void:
	for route: StringName in [&"raft", &"test_board"]:
		var crossing := CrossingRig.make(self, route, 2, 100.0, 90.0)
		var body := crossing.body_of(2)
		body.net.attach(2, PlayerNet.Role.HOST, Callable())
		var seq: int = 0
		for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			crossing._states[2] = Crossing.Rider.ABOARD
			crossing.throw_in(2)
			for heap: int in 6:
				var deck: Rect2 = crossing.deck_rect_of(2)
				if heap == 0:
					body.global_position = deck.get_center() - way * (deck.size * 0.5 + Vector2.ONE)
				for step: int in PlayerNet.MAX_STEPS_PER_FRAME:
					seq += 1
					body.net.enqueue(seq, MoveIntent.create(way, true), STEP_S)
				body.net._physics_process(STEP_S)
				crossing._tick_rider(2, STEP_S)
				assert_eq(body.net.net_position, body.position, "%s, %s: where they are after it all" % [route, way])
				assert_false(deck.has_point(body.net.net_position), "off the hull")
				assert_false(crossing.has_come_aboard(2))


func test_the_joiner_who_swims_at_the_hull_stays_in_the_water_on_their_own_screen() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var joiner: int = net.peer_id(CoopSession.of(pair[1]))
	var body := pair[1].body_of(joiner)
	await _thrown_in(pair, joiner)
	for late: int in [0, 4, 6, 9]:
		for run: bool in [false, true]:
			_line(body, late)
			body.intent = MoveIntent.create(Vector2.LEFT, run)
			var seen: Dictionary = await _watch_a_swimmer(pair[0], pair[1], joiner, 60, late == 6)
			var how: String = "%d frames late, run %s: %s" % [late, run, seen]
			assert_eq(seen["aboard"], 0, how)
			assert_eq(seen["climbs"], 0, how)
			assert_eq(seen["on_deck"], 0, how)
			assert_lt(seen["jump"], 6.0, how)
			assert_true((pair[1]._points[joiner * 2] as RescuePoint).enabled, "the way back aboard is offered, " + how)


# The host's two words come apart on a real line: the place is on every state, the state itself may be lost and sent again.
func test_the_joiner_who_climbs_aboard_stays_there_though_their_state_comes_late() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var joiner: int = net.peer_id(CoopSession.of(pair[1]))
	var body := pair[1].body_of(joiner)
	await _thrown_in(pair, joiner)
	_line(body, 6)
	body.intent = MoveIntent.create(Vector2.LEFT)
	await wait_physics_frames(20)
	pair[0].bring_aboard(joiner)
	# And they walk on, to the edge they came over and against it.
	body.intent = MoveIntent.create(Vector2.RIGHT)
	var passage: WaterPassage = _look(body).water.passage
	var climbs: int = 0
	var boarded: bool = false
	var back_in: int = 0
	var off_deck: int = 0
	var from: int = Engine.get_physics_frames()
	while Engine.get_physics_frames() < from + 50:
		# After this frame's messages, before anything is drawn.
		await get_tree().process_frame
		if Engine.get_physics_frames() < from + 24:
			pair[1]._states[joiner] = Crossing.Rider.IN_WATER
		if Engine.get_physics_frames() > from + 35:
			body.intent = MoveIntent.new()
		climbs += 1 if passage.boarding() and not boarded else 0
		boarded = passage.boarding()
		back_in += 1 if climbs > 0 and (passage.act == WaterPassage.Act.FALL or passage.act == WaterPassage.Act.PLUNGE) else 0
		off_deck += 1 if climbs > 0 and not pair[1].deck_rect().has_point(body.global_position) else 0
	assert_eq(pair[0].rider_state(joiner), Crossing.Rider.ABOARD)
	assert_eq(climbs, 1, "one climb")
	assert_eq(back_in, 0, "and not back in")
	assert_eq(off_deck, 0, "they stop at the edge, as whoever is aboard does")


func test_a_third_player_sees_a_friend_at_the_hull_stay_in_the_water() -> void:
	var all := await _at_sea(2)
	if all.is_empty():
		return
	var swimmer: int = net.peer_id(CoopSession.of(all[1]))
	var body := all[1].body_of(swimmer)
	await _thrown_in(all, swimmer)
	for together: int in [1, 5, 8]:
		for run: bool in [false, true]:
			_line(body, 2, together)
			body.intent = MoveIntent.create(Vector2.LEFT, run)
			var seen: Dictionary = await _watch_a_swimmer(all[0], all[2], swimmer, 90)
			var how: String = "%d steps at once, run %s: %s" % [together, run, seen]
			assert_eq(seen["aboard"], 0, how)
			assert_eq(seen["climbs"], 0, how)
			assert_eq(seen["on_deck"], 0, how)
			assert_eq(seen["no_hand"], 0, how)


# Past the last word of the host a friend is drawn going on as they went, while a word is late.
func test_a_friend_whose_word_is_late_is_not_drawn_into_the_hull() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var friend: PlayerBody = pair[1].body_of(HOST)
	await _thrown_in(pair, HOST)
	assert_eq(friend.net.role, PlayerNet.Role.REMOTE)
	var deck: Rect2 = pair[1].deck_rect()
	var goes_on := GoesOn.new()
	friend.net.motion = goes_on
	var ahead: Vector2 = friend.position - friend.global_position
	for y: float in [lerpf(deck.position.y, deck.end.y, 0.3), deck.get_center().y, lerpf(deck.position.y, deck.end.y, 0.7)]:
		friend.global_position = Vector2(deck.end.x + 2.0, y)
		for into: float in [1.0, 3.0, 6.0]:
			goes_on.at = Vector2(deck.end.x - into, y) + ahead
			friend.net.update_drawn_position(0.0)
			assert_false(deck.has_point(friend.global_position), "%d px on, they are at its side" % into)
			assert_almost_eq(friend.global_position.x, deck.end.x, 2.0, "the side they swim at")
	# Whoever is thrown is still over the planks when their state says water: they go over the side.
	friend.global_position = deck.get_center()
	goes_on.at = deck.get_center() + Vector2(6.0, 0.0) + ahead
	friend.net.update_drawn_position(0.0)
	assert_eq(friend.global_position, deck.get_center() + Vector2(6.0, 0.0), "drawn on their way")
	# And who walks aboard is drawn where the host has them, though that is a pixel off the edge.
	pair[1]._states[HOST] = Crossing.Rider.ABOARD
	goes_on.at = Vector2(deck.end.x + 1.0, deck.get_center().y) + ahead
	friend.net.update_drawn_position(0.0)
	assert_eq(friend.global_position + ahead, goes_on.at)


func test_a_swell_throws_two_to_its_far_side_one_beside_the_other() -> void:
	for side: int in [CrossingBeat.Side.WEST, CrossingBeat.Side.EAST]:
		var crossing := _two([CrossingBeat.create(20.0, K.SWELL, 0, side)])
		var deck: Rect2 = crossing.deck_rect()
		for peer: int in [1, 2]:
			crossing.body_of(peer).global_position = deck.get_center()
		crossing.elapsed_s = 19.95
		crossing.advance(0.1)
		assert_eq(crossing.swell.landed[0].size(), 2, "who falls is as before")
		for peer: int in [1, 2]:
			var x: float = crossing.body_of(peer).global_position.x
			assert_true(x >= deck.end.x if side == CrossingBeat.Side.WEST else x <= deck.position.x, "both with the wave")
		assert_gte(absf(crossing.body_of(1).global_position.y - crossing.body_of(2).global_position.y), Crossing.SWIM_APART_PX - 1.0, "two heads, not one")


func test_two_thrown_at_once_each_let_go_from_their_own_hands() -> void:
	var crossing := _two([CrossingBeat.create(20.0, K.SWELL, 0, CrossingBeat.Side.WEST)])
	var hands: Dictionary[int, Vector2] = {}
	for peer: int in [1, 2]:
		var body := crossing.body_of(peer)
		body.inventory.from_net([])
		body.inventory.add(&"coco", 1)
		body.held_slot = 0
		_look(body).step(STEP_S)
		hands[peer] = _look(body).global_position + TakeFly.HANDS
	crossing.elapsed_s = 19.95
	crossing.advance(0.1)
	var points: Array[Node] = crossing.get_children().filter(func(node: Node) -> bool: return node is AdriftPoint)
	assert_eq(points.size(), 2)
	for node: Node in points:
		var point := node as AdriftPoint
		var owner: int = crossing.overboard.thing(point.thing_id)["owner"]
		assert_almost_eq(point.drawn_at(), hands[owner], Vector2(1.0, 1.0), "where that one is still drawn")


# --- what is won, and the line, on every screen ---------------------------------------------------------

func test_what_one_wins_flies_on_both_screens() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var joiner: int = net.peer_id(CoopSession.of(pair[1]))
	var coco: int = pair[0].tuning.flotsam_items.find(&"coco")
	for crossing: Crossing in pair:
		crossing.plan = CrossingPlan.create(600.0, [CrossingBeat.create(pair[0].elapsed_s + 1.0, K.FLOTSAM, 3, coco)] as Array[RefCounted])
	pair[0].body_of(joiner).inventory.from_net([])
	assert_true(pair[0].take_flotsam(0, joiner), "the joiner has it")
	assert_eq(_flights(pair[0]), 1)
	assert_true(await wait_until(func() -> bool: return _flights(pair[1]) == 1, TIMEOUT_S), "and sees it come")


func test_the_joiner_sees_the_hosts_cast_and_the_float_run_out() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var angler := pair[0].body_of(HOST)
	angler.inventory.from_net([])
	angler.inventory.add(&"fishing_line", 1)
	angler.held_slot = ToolVerbs.NO_SLOT
	angler.global_position = pair[0].troll.point.global_position
	await wait_physics_frames(4)
	var fishing: FishingLook = _look(pair[1].body_of(HOST)).hands.fishing
	angler.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(await wait_until(func() -> bool: return fishing.kind == FishingLook.Kind.LINE, TIMEOUT_S), "the arm")
	assert_true(await wait_until(func() -> bool: return fishing.out(), TIMEOUT_S), "the float on the water")
	assert_true(await wait_until(func() -> bool: return pair[1].troll.state == CrossingTroll.State.OUT, TIMEOUT_S))
	angler.intent = MoveIntent.new()
	var point: TrollPoint = pair[1].troll.point
	assert_true(await wait_until(func() -> bool: return point.float_at().y == TrollPoint.TRAIL_PX, TIMEOUT_S), "out to where it trails")
	assert_eq(fishing.kind, FishingLook.Kind.NONE)
