extends GutTest
## de-mano-a-mano (art-pass "Giving is seen", "What is won flies to the hands") with exactly 1 player, offline (no
## hosting, no port, no second peer): what a hand holds out is held over the water too, and one place says where it is.
## What only two can do, one hands and the other takes, is drawn here with a second body in the same offline session.
## The looks and the flights are stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const STEP_S: float = 1.0 / 60.0
const HERE: Vector2 = Vector2(320.0, 160.0)
const PAPO: int = 7
const WAYS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
## Two who hand each other something stand this far apart.
const APART_PX: float = 20.0
## And as far as a hand reaches: nearer, the thing is held nearer too (la-mano-a-la-vista).
const FAR_PX: float = 24.0

var session: CoopSession = null
var me: PlayerBody = null
var look: PlayerLook = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Input.action_release(InventoryStrip.GIVE_ACTION)
	WeatherManager.stop()
	NetManager.leave()


func _start(ground: DataEnums.Terrain = DataEnums.Terrain.BEACH) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = ground
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = grid
	add_child_autofree(session)
	session.start()
	me = _still(CoopSession.HOST_ID, HERE, ground)
	look = _look(me)
	_watch(1.0)


# The body of `peer` at `at`, stepped by nobody but the test.
func _still(peer: int, at: Vector2, ground: DataEnums.Terrain) -> PlayerBody:
	var body := session.body(peer)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	body.position = at
	body.movement_state = MovementStep.Move.SWIM if TerrainQuery.is_water(ground) else MovementStep.Move.WALK
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	_look(body).set_process(false)
	return body


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func _watch(seconds: float, step_s: float = STEP_S) -> void:
	for i: int in ceili(seconds / step_s):
		for peer: int in session.peer_ids():
			_look(session.body(peer)).step(step_s)


# Where the middle of what `whose` hand holds out is drawn, from the feet of its figure (INF: nothing is).
func _held_at(whose: PlayerLook) -> Vector2:
	var held: OfferLook = whose.hands.offered
	if not held.visible or not whose.hands.visible:
		return Vector2.INF
	return held._shown[4]


func _flights() -> Array[TakeFly]:
	var found: Array[TakeFly] = []
	for node: Node in session.get_children():
		if node is TakeFly and not node.is_queued_for_deletion():
			found.append(node as TakeFly)
	return found


# --- in the water ----------------------------------------------------------------------------------

func test_alone_in_the_water_the_bait_is_held_over_it() -> void:
	_start(DataEnums.Terrain.DEEP)
	assert_eq(look.pose, PlayerPose.Pose.SWIM)
	var shark := Creature.make(GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData)
	session.entities.add_child(shark)
	shark.set_physics_process(false)
	shark.global_position = me.global_position + Vector2(30.0, 4.0)
	me.inventory.add(&"carnada_dormida", 1)
	me.held_slot = 0
	assert_true(Feeding.feed(shark, me), "it takes the bait from whoever swims")
	_watch(0.1)
	assert_ne(_held_at(look), Vector2.INF, "and the bait is seen in the hand")
	assert_eq(look.hands.offered.gift.item_id, &"carnada_dormida")
	assert_eq(look.facing.dir, Facing.Dir.RIGHT, "turned to the shark")
	assert_eq(look.sprite.animation, &"float_side", "treading water, an arm out on it")
	assert_true(look.swim_ring.visible, "in the ring of foam")
	assert_true((look.sprite.material as ShaderMaterial).get_shader_parameter(&"water_line_on"))
	Giving.of(session)._process(Giving.HANDED_S)
	_watch(0.1)
	assert_eq(_held_at(look), Vector2.INF, "for a moment")


func test_beside_a_swimmer_it_is_over_the_water_line_and_never_in_it() -> void:
	for step_s: float in [STEP_S, 0.2]:
		_start(DataEnums.Terrain.DEEP)
		for low: bool in [false, true]:
			for way: Vector2i in WAYS:
				Giving.handed(me, me.global_position + Vector2(way) * APART_PX, &"suero_casero", low)
				_watch(0.4, step_s)
				var told: String = "%s, on the ground %s, frames of %s s" % [way, low, step_s]
				var at: Vector2 = _held_at(look)
				assert_ne(at, Vector2.INF, "held out: " + told)
				if at == Vector2.INF:
					continue
				assert_eq(Facing.way_of(look.facing_way()), way, told)
				assert_eq(look.pose, PlayerPose.Pose.SWIM, "nobody kneels on the sea: " + told)
				if way.x != 0:
					assert_gt(at.x * way.x, 0.0, told)
					assert_lte(at.y + 8.0, look.swim_ring.position.y + 1.0, "its foot is on the water line: " + told)
				if way == Vector2i.DOWN:
					# Only their head is there to see, over the line: the thing is before the ring, and not before their face.
					for far: bool in [false, true]:
						assert_gte(OfferLook.point(way, far, look.hands_drop()).y - 8.0, look.swim_ring.position.y, "clear of their face, arm out %s: %s" % [far, told])
					assert_almost_eq(at, OfferLook.point(way, look.hands.offered.reaches(), look.hands_drop()), Vector2(0.01, 0.01), told)


# One who has just gone in, ducks, swims on or lies there has no hand free over the water.
func test_what_is_cut_short_in_the_water_leaves_nothing_hanging() -> void:
	_start(DataEnums.Terrain.DEEP)
	var hold := func() -> void:
		Giving.handed(me, me.global_position + Vector2(APART_PX, 0.0), &"suero_casero")
		_watch(0.1)
	hold.call()
	assert_ne(_held_at(look), Vector2.INF)
	me.position.x += 4.0
	_watch(STEP_S)
	assert_eq(_held_at(look), Vector2.INF, "they swim off")
	_watch(0.5)
	hold.call()
	me.stealth_state = MovementStep.Stealth.SUBMERGED
	_watch(0.3)
	assert_eq(_held_at(look), Vector2.INF, "they duck")
	me.stealth_state = MovementStep.Stealth.VISIBLE
	hold.call()
	assert_eq(_held_at(look), Vector2.INF, "their head is still on its way up")
	_watch(1.0)
	assert_ne(_held_at(look), Vector2.INF, "and out of the water")
	me.downed = true
	_watch(0.1)
	assert_eq(_held_at(look), Vector2.INF, "they go down")


# --- from hand to hand -------------------------------------------------------------------------------

func test_one_place_says_where_a_hand_holds_it() -> void:
	_start()
	for low: bool in [false, true]:
		for way: Vector2i in WAYS:
			Giving.handed(me, me.global_position + Vector2(way) * FAR_PX, &"fish_raw", low)
			_watch(0.2)
			var beside: Vector2 = OfferLook.HELD[Vector2i.RIGHT if way.x != 0 else way][1 if look.hands.offered.reaches() else 0]
			var there := Vector2(beside.x * (way.x if way.x != 0 else 1), beside.y + (OfferLook.KNEE_PX if low else 0.0))
			assert_eq(_held_at(look), there, "%s, low %s" % [way, low])
			assert_eq(OfferLook.hand_of(me, Vector2.DOWN), look.global_position + there, "it leaves from there, wherever it goes")
	Giving.of(session)._process(Giving.HANDED_S)
	_watch(0.2)
	assert_eq(OfferLook.hand_of(me, Vector2(-FAR_PX, 3.0)), look.global_position + OfferLook.point(Vector2i.LEFT, true, 0.0), "with nothing held out, from the arm put out to them")


# Every frame of a gift from the hand that holds it to the one that takes it, on the ground and in the water.
func test_what_is_handed_over_goes_from_one_hand_into_the_other() -> void:
	for ground: DataEnums.Terrain in [DataEnums.Terrain.BEACH, DataEnums.Terrain.DEEP]:
		for way: Vector2i in WAYS:
			_start(ground)
			session._add_player(PAPO)
			var papo := _still(PAPO, HERE + Vector2(way) * APART_PX, ground)
			_watch(1.0)
			me.inventory.add(&"fish_raw", 1)
			Giving.of(session).offer(0, PAPO)
			_watch(0.45)
			var told: String = "%s, %s" % [DataEnums.Terrain.keys()[ground], way]
			var held: Vector2 = look.global_position + _held_at(look)
			assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK, told)
			var flights := _flights()
			assert_eq(flights.size(), 1, told)
			var fly: TakeFly = flights[0]
			fly.set_process(false)
			assert_almost_eq(fly.drawn_at(), held, Vector2(0.5, 0.5), "it leaves from where it was held: " + told)
			var last: Vector2 = held
			var frames: int = 0
			while not fly.is_queued_for_deletion() and frames < 60:
				frames += 1
				fly.step(STEP_S)
				_watch(STEP_S)
				if fly.is_queued_for_deletion():
					break
				assert_lt(fly.drawn_at().distance_to(last), 5.0, "frame %d in one go: %s" % [frames, told])
				last = fly.drawn_at()
				if way.x != 0:
					assert_between((last.x - HERE.x) * way.x, 8.0, APART_PX, "between the two of them: " + told)
			assert_lt(frames, 15, "at once: " + told)
			var end: Vector2 = last - _look(papo).global_position
			if way.x != 0:
				assert_between(-end.x * way.x, 3.0, 9.0, "into the hand on their side: " + told)
			assert_eq(Facing.way_of(_look(papo).facing_way()), -way, "whoever takes it has turned to it: " + told)
			if way == Vector2i.UP:
				assert_between(fly.global_position.y, papo.global_position.y + 0.5, me.global_position.y - 0.5, "on the far side of the one, before the other: " + told)
				assert_eq(fly.z_index, 0)
			assert_eq(_look(papo).facing.moving(), false)
			fly.queue_free()


# Whoever walks or runs on as they take it: it goes on after them, and never back to the one who gave it.
func test_whoever_walks_on_with_it_in_the_air_gets_it_in_one_go() -> void:
	_start()
	session._add_player(PAPO)
	for step_s: float in [STEP_S, 0.2]:
		for way: Vector2i in WAYS:
			for apart: float in [16.0, 20.0, 24.0]:
				for speed: float in [0.0, 64.0, 96.0]:
					me.position = HERE
					var papo := _still(PAPO, HERE + Vector2(way) * apart, DataEnums.Terrain.BEACH)
					_watch(0.5)
					TakeFly.hand_over(session, me, papo, &"fish_raw")
					var fly: TakeFly = _flights()[0]
					fly.set_process(false)
					var told: String = "%s, %d px apart, at %d px/s, frames of %s s" % [way, apart, speed, step_s]
					var last: Vector2 = fly.drawn_at()
					var size: float = 1.0
					var time_s: float = 0.0
					while time_s < 1.0:
						time_s += step_s
						me.position += Vector2(way) * speed * step_s
						papo.position += Vector2(way) * speed * step_s
						_watch(step_s, step_s)
						fly.step(step_s)
						if fly.is_queued_for_deletion():
							break
						assert_gte((fly.drawn_at() - last).dot(Vector2(way)), -3.0, "never back: " + told)
						assert_lte(fly.scale.x, size, "nor whole again once the hands close on it: " + told)
						last = fly.drawn_at()
						size = fly.scale.x
					assert_lt(time_s, TakeFly.HAND_S + step_s + 0.001, "and at once: " + told)
					fly.free()


# Two who hand each other something: what comes takes nothing out of the hand that still holds.
func test_a_hand_that_takes_keeps_hold_of_what_it_gives() -> void:
	_start()
	session._add_player(PAPO)
	var papo := _still(PAPO, HERE + Vector2(APART_PX, 0.0), DataEnums.Terrain.BEACH)
	me.inventory.add(&"fish_raw", 1)
	papo.inventory.add(&"coco", 1)
	Giving.of(session).offer(0, PAPO)
	_watch(0.4)
	assert_eq(session.give_for(PAPO, 0, CoopSession.HOST_ID), HandOver.Reason.OK, "the coconut comes first")
	for fly: TakeFly in _flights():
		fly.set_process(false)
	for i: int in 40:
		for fly: TakeFly in _flights():
			fly.step(STEP_S)
		_watch(STEP_S)
		assert_ne(_held_at(look), Vector2.INF, "the fish is still in the hand, frame %d" % i)


# The giver's own button: the thing is in the hand or on its way in every frame, and once.
func test_the_button_lets_go_of_it_when_it_leaves() -> void:
	_start()
	session._add_player(PAPO)
	var papo := _still(PAPO, HERE + Vector2(APART_PX, 0.0), DataEnums.Terrain.BEACH)
	me.inventory.add(&"fish_raw", 2)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, false)
	var strip: InventoryStrip = hud.strip
	Input.action_press(InventoryStrip.GIVE_ACTION)
	assert_true(await wait_until(func() -> bool: return Giving.by(me) != null, 3.0))
	assert_true(await wait_until(func() -> bool: return papo.inventory.count_id(&"fish_raw") == 1, 5.0))
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_null(Giving.by(me), "the host has answered: the hand is empty")
	# A host who refuses: it stays in the hand until they say so, and then it is put away.
	Giving.of(session).offer(0, PAPO)
	strip._handed = true
	strip._cancel_give()
	assert_not_null(Giving.by(me))
	session.give_refused.emit(HandOver.Reason.FULL, PAPO)
	assert_null(Giving.by(me))


# --- what comes from further off --------------------------------------------------------------------------

func test_a_throw_ends_in_the_hand_on_its_side() -> void:
	_start()
	for way: Vector2i in WAYS:
		var fly := TakeFly.new()
		fly.from = me.global_position + Vector2(way) * 60.0
		fly.target = me
		fly.life_s = 0.5
		fly.hop_px = 20.0
		add_child_autofree(fly)
		fly.set_process(false)
		assert_eq(fly._hands() - look.global_position, TakeFly.NEAR_HAND[way], str(way))
	var found := TakeFly.new()
	found.from = me.global_position + Vector2(-10.0, 0.0)
	found.target = me
	add_child_autofree(found)
	found.set_process(false)
	assert_eq(found._hands() - look.global_position, TakeFly.HANDS, "what lay on the ground comes from no hand")


func test_a_throw_starts_in_the_hand_that_goes_back() -> void:
	_start()
	session._add_player(PAPO)
	for way: Vector2i in WAYS:
		var papo: PlayerBody = _still(PAPO, HERE + Vector2(way) * 64.0, DataEnums.Terrain.BEACH)
		session.show_tossed.rpc(CoopSession.HOST_ID, PAPO, "coco", true, 1)
		var fly: TakeFly = _flights()[0]
		fly.set_process(false)
		assert_eq(fly.drawn_at() - look.global_position, SwingArc.back_hand(way), str(way))
		assert_gt((fly.drawn_at() - look.global_position).distance_to(PlayerBody.HANDS_PX), 5.0, "never out of the face")
		assert_eq(fly.target, papo)
		_watch(STEP_S)
		assert_eq([look.gesture.now, look.gesture.frame], [BodyGesture.SWING, 0], "and that hand is back then")
		fly.free()
		_watch(0.5)
	assert_eq(SwingArc.back_hand(Vector2i.LEFT) * Vector2(-1.0, 1.0), SwingArc.back_hand(Vector2i.RIGHT))


# Nearly on a diagonal the hand it leaves and the body it comes from are not on the same side of whoever catches it.
func test_a_throw_is_looked_for_and_taken_on_one_side() -> void:
	_start()
	session._add_player(PAPO)
	for tiles: float in [2.0, 3.0, 5.0]:
		for turn: int in 72:
			var away: Vector2 = Vector2.from_angle(TAU * turn / 72.0) * tiles * 16.0
			var papo: PlayerBody = _still(PAPO, (HERE + away).round(), DataEnums.Terrain.BEACH)
			_watch(0.5, 0.1)
			session.show_tossed.rpc(CoopSession.HOST_ID, PAPO, "coco", true, 1)
			var fly: TakeFly = _flights()[0]
			fly.set_process(false)
			_watch(STEP_S)
			var told: String = "%d degrees, %d tiles" % [turn * 5, tiles]
			var seen: Vector2i = Facing.way_of(_look(papo).facing_way())
			assert_eq(seen, -Facing.way_of(papo.position - me.position), "they look at whoever throws: " + told)
			fly.step(fly.life_s)
			_watch(STEP_S)
			assert_eq(_look(papo).gesture.now, BodyGesture.TAKE, told)
			assert_eq(Facing.way_of(_look(papo).facing_way()), seen, "and take it from there: " + told)
			assert_eq(fly.side, seen, "in that hand: " + told)
			fly.free()


# Told late of a drink out of the hand, a guest may see the two far from each other: it takes the time the way asks. What is
# thrown to be drunk is a throw (la-mano-a-la-vista).
func test_what_is_drunk_from_afar_flies_as_far_as_it_is() -> void:
	_start()
	session._add_player(PAPO)
	_still(PAPO, HERE + Vector2(64.0, 0.0), DataEnums.Terrain.BEACH)
	TakeFly.hand_over(session, me, session.body(PAPO), &"rain_cup")
	var fly: TakeFly = _flights()[0]
	fly.set_process(false)
	assert_gt(fly.flight_s(), TakeFly.LIFE_S)
	assert_gt(fly.height_px(), TakeFly.HOP_PX)
