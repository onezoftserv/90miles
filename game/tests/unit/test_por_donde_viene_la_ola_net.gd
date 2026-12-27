extends GutTest
## por-donde-viene-la-ola with company: a host and a client over ENet on localhost (NetHarness), and two riders of one
## crossing as this machine has them (CrossingRig). The client's sea never steps back when the host's word is
## a little late, and goes back when it is far off (crossing "A guest's sea never steps back"); a rider whose
## place comes before their state climbs over the side they hung on (art-pass "Over the side they hung on"); what
## one of them wins flies on both screens; a teammate's cast is seen; and a swell that throws two throws both to
## the side it runs to, one beside the other.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 8.0
const STEP_S: float = 1.0 / 60.0
const HOST: int = 1
const K := CrossingBeat.Kind

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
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


# A host and a joiner at sea on one raft with nothing coming at it: the two crossings, the host's first.
func _at_sea() -> Array[Crossing]:
	var none: Array[Crossing] = []
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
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
	assert_true(host.start_route_for(HOST, &"raft"), "the raft leaves with both")
	var theirs_path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := client.get_node_or_null(theirs_path) as Crossing
		return found != null and found.plan != null
	assert_true(await wait_until(built, TIMEOUT_S), "the joiner builds the crossing")
	var ours := host.get_node_or_null("Crossing0") as Crossing
	if ours == null or not built.call():
		return none
	var pair: Array[Crossing] = [ours, client.get_node(theirs_path) as Crossing]
	for crossing: Crossing in pair:
		crossing.plan = CrossingPlan.create(600.0)
	return pair


func _flights(crossing: Crossing) -> int:
	return crossing.session().get_children().filter(func(node: Node) -> bool: return node is TakeFly).size()


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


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

func test_the_joiners_sea_waits_for_a_word_that_is_a_little_late() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var theirs: Crossing = pair[1]
	await wait_process_frames(5)
	# The word that comes now was on its way a fifth of a second longer than the last one.
	theirs.elapsed_s = pair[0].elapsed_s + 0.2
	var was: float = theirs.elapsed_s
	var stood: int = 0
	pair[0].touch()
	for frame: int in 60:
		await wait_process_frames(1)
		assert_gte(theirs.elapsed_s, was, "never back")
		stood += 1 if theirs.elapsed_s == was else 0
		was = theirs.elapsed_s
	assert_gt(stood, 0, "it waited")
	assert_lt(absf(theirs.elapsed_s - pair[0].elapsed_s), 0.2, "and goes on with the host's")
	# A word from a sea that is really elsewhere is taken at once.
	theirs.elapsed_s = pair[0].elapsed_s + 5.0
	pair[0].touch()
	assert_true(await wait_until(func() -> bool: return absf(theirs.elapsed_s - pair[0].elapsed_s) < 0.3, TIMEOUT_S), "far off, it goes there")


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
	body.global_position = Vector2(crossing.deck_rect().end.x - 0.5, body.global_position.y)
	assert_false(crossing.has_come_aboard(2), "at the edge they are still in the water")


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
