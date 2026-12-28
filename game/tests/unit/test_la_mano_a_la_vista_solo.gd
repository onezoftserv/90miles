extends GutTest
## la-mano-a-la-vista (art-pass "Giving is seen", "What is won flies to the hands") with exactly 1 player, offline (no
## hosting, no port, no second peer): what a hand holds out is in sight whoever it is for, with no energy left too. What
## only two or three can do is drawn here with more bodies in the same offline session. What is seen is counted in the
## pixels of the shipped pictures, on the figures as they are drawn. The looks and the flights are stepped by hand.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 1.0 / 60.0
const HERE: Vector2 = Vector2(320.0, 160.0)
const PAPO: int = 7
const NENA: int = 9
const COCO: StringName = &"coco"
const FISH: StringName = &"fish_raw"
const CUP: StringName = &"rain_cup"
const TUBE: StringName = &"inner_tube"
## A round thing, a tall one and a long one.
const THINGS: Array[StringName] = [COCO, &"suero_casero", FISH]
const BEACH := DataEnums.Terrain.BEACH
const DEEP := DataEnums.Terrain.DEEP

var session: CoopSession = null
var me: PlayerBody = null
var look: PlayerLook = null
var _pictures: Dictionary[Texture2D, Image] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _start(ground: DataEnums.Terrain = BEACH) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = ground
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = grid
	add_child_autofree(session)
	session.start()
	Giving.of(session).set_process(false)
	me = _still(CoopSession.HOST_ID, HERE)
	look = _look(me)
	_watch(1.0)


# The body of `peer` at `at`, stepped by nobody but the test, with empty hands.
func _still(peer: int, at: Vector2) -> PlayerBody:
	if session.body(peer) == null:
		session._add_player(peer)
	var body := session.body(peer)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	body.position = at
	body.movement_state = MovementStep.Move.SWIM if session.terrain.terrain_at(body.cell()) == DEEP else MovementStep.Move.WALK
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	_look(body).set_process(false)
	# Nobody blinks while their eyes are looked for.
	_look(body).gesture._blink_in_s = INF
	return body


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func _watch(seconds: float, step_s: float = STEP_S) -> void:
	for i: int in ceili(seconds / step_s - 0.001):
		for peer: int in session.peer_ids():
			_look(session.body(peer)).step(step_s)


func _full_bag(body: PlayerBody) -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var pebble := ItemData.new()
	pebble.id = &"pebble_fixture"
	pebble.stack_size = 1
	body.inventory.register(pebble)
	body.inventory.add(&"pebble_fixture", body.inventory.slots.size())


# Where the middle of what `whose` hand holds out is drawn (global px), INF for nothing.
func _held_at(whose: PlayerLook) -> Vector2:
	var held: OfferLook = whose.hands.offered
	return held.to_global(held._shown[4]) if held.visible and whose.hands.visible and whose.sprite.visible else Vector2.INF


func _flight() -> TakeFly:
	for node: Node in session.get_children():
		if node is TakeFly and not node.is_queued_for_deletion():
			(node as TakeFly).set_process(false)
			return node as TakeFly
	return null


# --- counted in pixels --------------------------------------------------------------------------------

func _picture(texture: Texture2D) -> Image:
	if not _pictures.has(texture):
		_pictures[texture] = texture.get_image()
	return _pictures[texture]


# The pixels (global) of `whose` figure as it is drawn now, over the water line where it is in the water; with `eyes` only
# the white of the eyes.
func _figure(whose: PlayerLook, eyes: bool = false) -> Dictionary[Vector2i, bool]:
	var found: Dictionary[Vector2i, bool] = {}
	var sprite: AnimatedSprite2D = whose.sprite
	var image: Image = _picture(sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame))
	var line: float = whose.swim_ring.position.y if whose.water.in_water() else INF
	for y: int in image.get_height():
		if sprite.offset.y + y >= line:
			break
		for x: int in image.get_width():
			var seen: Color = image.get_pixel(image.get_width() - 1 - x if sprite.flip_h else x, y)
			if seen.a > 0.5 and (not eyes or (seen.v > 0.9 and seen.s < 0.15)):
				found[Vector2i((whose.global_position + sprite.offset).round()) + Vector2i(x, y)] = true
	return found


# The pixels of `item_id` with its middle at `at`, whole or half as big.
func _icon(item_id: StringName, at: Vector2, size: float = 1.0) -> Dictionary[Vector2i, bool]:
	var found: Dictionary[Vector2i, bool] = {}
	var image: Image = _picture((GameState.content.get_entry(&"items", item_id) as ItemData).sprite)
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				found[Vector2i((at + (Vector2(x + 0.5, y + 0.5) - Vector2(image.get_size()) / 2.0) * size).floor())] = true
	return found


func _in_both(one: Dictionary[Vector2i, bool], other: Dictionary[Vector2i, bool]) -> int:
	var count: int = 0
	for at: Vector2i in one:
		count += 1 if other.has(at) else 0
	return count


# --- one player ------------------------------------------------------------------------------------------

# 762-5: for somebody above in the picture it was held behind one's own head.
func test_alone_what_is_held_out_upward_is_seen() -> void:
	for ground: DataEnums.Terrain in [BEACH, DEEP]:
		_start(ground)
		for low: bool in [false, true]:
			for aside: float in [0.0, 8.0, -8.0]:
				for thing: StringName in THINGS + ([CUP, TUBE] as Array[StringName]):
					Giving.handed(me, me.global_position + Vector2(aside, -18.0), thing, low)
					for beat: int in 3:
						_watch(0.3)
						var told: String = "%s for one %s px aside, low %s, %s, beat %d" % [thing, aside, low, DataEnums.Terrain.keys()[ground], beat]
						assert_eq(look.facing.dir, Facing.Dir.UP, told)
						var at: Vector2 = _held_at(look)
						assert_ne(at, Vector2.INF, "held out: " + told)
						var icon := _icon(thing, at)
						assert_lt(_in_both(icon, _figure(look)) * 2, icon.size(), "more than half of it in sight: " + told)
						assert_eq(at.x > me.global_position.x, aside >= 0.0, "on the side they are on: " + told)
						if ground == DEEP:
							assert_lte(at.y - look.global_position.y + 8.0, look.swim_ring.position.y + 1.0, "over the water: " + told)


# 762-5: and so in the shallows, however deep they stand.
func test_alone_a_wader_holds_it_in_sight() -> void:
	_start(DataEnums.Terrain.SHALLOWS)
	var grid := session.terrain as GridTerrain
	var shore: int = me.cell().y + 1
	for x: int in range(me.cell().x - 3, me.cell().x + 4):
		grid.cells[Vector2i(x, shore)] = BEACH
	var depths: Dictionary[int, bool] = {}
	for up_px: int in range(0, 17, 4):
		me.position = Vector2(HERE.x, shore * 16.0 - 1.0 - up_px)
		me.movement_state = MovementStep.Move.SWIM
		_watch(1.0)
		assert_true(look.water.passage.wading())
		depths[look.water.passage.sink_px()] = true
		for thing: StringName in THINGS:
			Giving.handed(me, me.global_position + Vector2(0.0, -18.0), thing)
			_watch(0.1)
			var icon := _icon(thing, _held_at(look))
			assert_lt(_in_both(icon, _figure(look)) * 2, icon.size(), "%s, %d px deep" % [thing, look.water.passage.sink_px()])
	assert_gt(depths.size(), 3)


# 762-3: whoever has no energy left crawls, standing still too, and gives all the same.
func test_alone_with_no_energy_left_it_is_in_the_hand() -> void:
	_start()
	me.meters.energy = 0.0
	me.movement_state = MovementStep.Move.CRAWL
	_watch(0.5)
	assert_eq(look.pose, PlayerPose.Pose.CRAWL)
	for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		Giving.handed(me, me.global_position + Vector2(way) * 18.0, FISH)
		_watch(0.1)
		assert_eq(Facing.way_of(look.facing_way()), way)
		var at: Vector2 = _held_at(look)
		assert_ne(at, Vector2.INF, "held out, %s" % way)
		assert_eq(at, look.global_position + OfferLook.reach(Vector2(way) * 18.0, way, true, look.hands_drop()), "as low as a crouched body's hands")
	# And to a friend, whose hand it leaves from there.
	Giving.of(session)._gifts.clear()
	var papo := _still(PAPO, HERE + Vector2(20.0, 0.0))
	me.inventory.add(FISH, 1)
	Giving.of(session).offer(0, PAPO)
	_watch(0.2)
	var held: Vector2 = _held_at(look)
	assert_ne(held, Vector2.INF, "and to a friend")
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	assert_eq(_flight().drawn_at(), held.round(), "it goes from the hand that held it")
	assert_eq(_flight().target, papo)
	# Whoever crawls on holds nothing out.
	me.position.x -= 4.0
	_watch(STEP_S)
	assert_eq(_held_at(look), Vector2.INF)


# 762-7: they sat in the tube and held it out.
func test_alone_the_tube_in_hand_and_the_one_held_out_are_not_two() -> void:
	_start(DEEP)
	var papo := _still(PAPO, HERE + Vector2(18.0, 0.0))
	me.inventory.add(TUBE, 1)
	me.held_slot = 0
	_watch(0.1)
	assert_true(look.tube_front.visible and look.tube_back.visible, "they float in it")
	Giving.of(session).offer(0, PAPO)
	_watch(0.1)
	assert_ne(_held_at(look), Vector2.INF)
	assert_false(look.tube_front.visible or look.tube_back.visible, "held out, it is round nobody")
	assert_true(look.swim_ring.visible, "and they swim as anybody does")
	Giving.of(session).withdraw()
	_watch(STEP_S)
	assert_true(look.tube_front.visible and look.tube_back.visible, "let go of: they are in it again")
	me.inventory.add(TUBE, 1)
	assert_eq(me.inventory.slots[0].count, 2)
	Giving.of(session).offer(0, PAPO)
	_watch(0.1)
	assert_ne(_held_at(look), Vector2.INF)
	assert_true(look.tube_front.visible, "of two, one is held out and one is round them")
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	Giving.of(session).withdraw()
	_watch(STEP_S)
	assert_true(look.tube_front.visible, "and the other stays")
	Giving.of(session).offer(0, PAPO)
	_watch(0.1)
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	Giving.of(session).withdraw()
	for i: int in 20:
		_watch(STEP_S)
		assert_false(look.tube_front.visible, "the last is gone, frame %d" % i)
	assert_eq(papo.inventory.count_id(TUBE), 2)


# 762-7: a broken raft's tube is not theirs to give: it stays round them while they hold theirs out.
func test_alone_a_broken_rafts_tube_stays_round_them() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [])
	var rider := crossing.body_of(1)
	PeopleRig.empty_hands(rider)
	PeopleRig.hold(rider, TUBE)
	var seen := _look(rider)
	seen.set_process(false)
	var gift := Giving.Gift.new()
	gift.item_id = TUBE
	gift.to_peer = PAPO
	seen.hands.offered.gift = gift
	assert_true(seen._gives_tube(rider))
	assert_false(PlayerLook.on_a_tube(rider, false), "with none of the raft's they are on none")
	assert_true(PlayerLook.on_a_tube(rider))
	crossing.apply_play({"cling": [1]})
	assert_true(crossing.clinging(1))
	assert_true(PlayerLook.on_a_tube(rider, not seen._gives_tube(rider)))


# --- side by side (762-1) -----------------------------------------------------------------------------------

# From the hold to the hand, it lies over the eyes of neither, also when one of them stands higher or lower in the picture.
func test_side_by_side_it_goes_over_nobodys_eyes() -> void:
	for ground: DataEnums.Terrain in [BEACH, DEEP]:
		_start(ground)
		for way: float in [1.0, -1.0]:
			for apart: float in [16.0, 18.0, 20.0, 24.0]:
				for lower: float in [0.0, 4.0, -4.0, 8.0, -8.0, 14.0, -14.0]:
					# Further off nobody hands anything over.
					if Vector2(apart, lower).length() > PlayerBody.HOLD_REACH_PX:
						continue
					# Frames as long as these skip most of the way: only where the two are level.
					for step_s: float in ([STEP_S, 0.05] if lower == 0.0 else [STEP_S]) as Array[float]:
						for thing: StringName in THINGS:
							_pass_beside(Vector2(way * apart, lower), thing, step_s, ground)


# One hands `thing` to another who stands `toward` from them, and every frame of it is looked at.
func _pass_beside(toward: Vector2, thing: StringName, step_s: float, ground: DataEnums.Terrain) -> void:
	var papo := _still(PAPO, HERE + toward)
	_still(CoopSession.HOST_ID, HERE)
	me.inventory.add(thing, 1)
	_watch(0.6, 0.1)
	# Whoever takes it looks at us until then.
	_look(papo).facing.turn(Vector2.DOWN)
	Giving.of(session).offer(0, PAPO)
	var told: String = "%s to one %s from them, %s, frames of %s s" % [thing, toward, DataEnums.Terrain.keys()[ground], step_s]
	# The arm out, and drawn back.
	for held_s: float in [STEP_S, 0.4]:
		_watch(held_s, held_s)
		for body: PlayerBody in [papo, me]:
			_eyes_are_seen(_icon(thing, _held_at(look)), body, 0, "held out: " + told)
	Giving.of(session)._gifts.clear()
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK, told)
	var fly := _flight()
	var small: bool = false
	while not fly.is_queued_for_deletion():
		fly.step(step_s)
		_watch(step_s, step_s)
		if fly.is_queued_for_deletion():
			break
		small = small or fly.scale.x < 1.0
		var icon := _icon(thing, fly.drawn_at(), fly.scale.x)
		for body: PlayerBody in [papo, me]:
			_eyes_are_seen(icon, body, 0, "%s of the way: %s" % [fly.progress(), told])
		if ground == DEEP and toward.y <= 0.0:
			assert_lte(fly.drawn_at().y + 8.0 * fly.scale.x, look.global_position.y + look.swim_ring.position.y + 1.0, "over the water: " + told)
	assert_true(small, "the hands close on it: " + told)
	fly.free()


func _eyes_are_seen(icon: Dictionary[Vector2i, bool], body: PlayerBody, spare: int, told: String) -> void:
	var theirs := _figure(_look(body), true)
	assert_gt(theirs.size(), 1, "eyes to be seen")
	assert_lte(_in_both(icon, theirs), spare, "the eyes of player %d, %s" % [session.peer_of(body), told])


# Two who swap hold both things out at once: each is seen, more than half of it.
func test_side_by_side_the_things_of_two_who_swap_are_both_seen() -> void:
	for ground: DataEnums.Terrain in [BEACH, DEEP]:
		_start(ground)
		for toward: Vector2 in [Vector2(16.0, 0.0), Vector2(18.0, 0.0), Vector2(20.0, 4.0), Vector2(22.0, 0.0), Vector2(-24.0, 0.0), Vector2(-16.0, 0.0), Vector2(0.0, 18.0), Vector2(0.0, -18.0)] as Array[Vector2]:
			var papo := _still(PAPO, HERE + toward)
			var nena := _still(NENA, HERE + Vector2(0.0, 64.0))
			_still(CoopSession.HOST_ID, HERE)
			_watch(0.6, 0.1)
			_look(papo).facing.turn(Vector2.DOWN)
			var giving := Giving.of(session)
			giving._show(CoopSession.HOST_ID, PAPO, COCO)
			_watch(STEP_S)
			var alone: Vector2 = _held_at(look)
			giving._show(PAPO, CoopSession.HOST_ID, FISH)
			for beat: int in 3:
				_watch(0.3, 0.1)
				var told: String = "for one %s from them, %s, beat %d" % [toward, DataEnums.Terrain.keys()[ground], beat]
				var mine := _icon(COCO, _held_at(look))
				var theirs := _icon(FISH, _held_at(_look(papo)))
				assert_lt(_in_both(mine, theirs) * 2, mini(mine.size(), theirs.size()), "neither hides the other: " + told)
				if toward.x != 0.0:
					for body: PlayerBody in [me, papo]:
						_eyes_are_seen(mine, body, 0, "the coconut, " + told)
						_eyes_are_seen(theirs, body, 0, "the fish, " + told)
			# One who holds something out to somebody else is no reason.
			giving._show(PAPO, NENA, FISH)
			_watch(STEP_S)
			giving._gifts[CoopSession.HOST_ID].left_s = 1.0
			look.hands.offered._age_s = 0.0
			_watch(STEP_S)
			assert_eq(_held_at(look), alone, "held as to anybody: %s" % toward)
			assert_not_null(nena)
			giving._gifts.clear()


# Close by it is held nearer to oneself, and never behind oneself; it goes on from there and not back.
func test_close_by_it_is_held_between_the_two() -> void:
	_start()
	for way: int in [1, -1]:
		var last: float = 0.0
		for apart: int in range(4, 40):
			var at: Vector2 = OfferLook.reach(Vector2(way * apart, 3.0), Vector2i(way, 0), true, 0.0)
			assert_gte(at.x * way, last, "%d px apart" % apart)
			assert_between(at.x * way, OfferLook.CLOSE_PX, OfferLook.HELD[Vector2i.RIGHT][1].x)
			last = at.x * way
		assert_eq(last, OfferLook.HELD[Vector2i.RIGHT][1].x, "as far as the arm goes where there is room")
	assert_eq(OfferLook.reach(Vector2(12.0, 0.0), Vector2i.RIGHT, true, OfferLook.KNEE_PX, true), OfferLook.point(Vector2i.RIGHT, true, OfferLook.KNEE_PX), "over one who lies there, as ever")


# 762-5: from below it goes by the side of the head, in sight, and in the water over it.
func test_given_upward_it_goes_by_the_side_of_the_head() -> void:
	for ground: DataEnums.Terrain in [BEACH, DEEP]:
		_start(ground)
		for step_s: float in [STEP_S, 0.05]:
			for aside: float in [0.0, -9.0, 9.0]:
				for apart: float in [16.0, 20.0, 22.0]:
					for thing: StringName in THINGS:
						var papo := _still(PAPO, HERE + Vector2(aside, -apart))
						_still(CoopSession.HOST_ID, HERE)
						me.inventory.add(thing, 1)
						_watch(0.6, 0.1)
						Giving.of(session).offer(0, PAPO)
						_watch(STEP_S)
						Giving.of(session)._gifts.clear()
						assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
						var fly := _flight()
						while true:
							fly.step(step_s)
							_watch(step_s, step_s)
							if fly.is_queued_for_deletion():
								break
							var told: String = "%s, %s px above and %s aside, %s, %s of the way" % [thing, apart, aside, DataEnums.Terrain.keys()[ground], fly.progress()]
							var icon := _icon(thing, fly.drawn_at(), fly.scale.x)
							var hidden: int = _in_both(icon, _figure(look))
							assert_lt(hidden * 3, icon.size() * 2, "a third of it and more is in sight: " + told)
							assert_lt(fly.global_position.y, me.global_position.y, "on the far side of them: " + told)
							_eyes_are_seen(icon, papo, 1, told)
						fly.free()


# --- the hand keeps hold (762-2, 762-4) ----------------------------------------------------------------------

# 762-2: the drink was seen as a drink, and what they held out was gone for as long as the cup was on its way.
func test_who_drinks_from_a_friends_hand_keeps_hold_of_what_they_give() -> void:
	_start()
	var papo := _still(PAPO, HERE + Vector2(20.0, 0.0))
	_full_bag(papo)
	for step_s: float in [STEP_S, 0.2]:
		papo.meters.thirst = 20.0
		me.inventory.add(CUP, 1)
		_watch(0.5)
		Giving.of(session)._show(PAPO, CoopSession.HOST_ID, FISH)
		_watch(0.4)
		assert_ne(_held_at(_look(papo)), Vector2.INF)
		assert_eq(session.give_for(CoopSession.HOST_ID, me.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == CUP), PAPO), HandOver.Reason.OK)
		assert_almost_eq(papo.meters.thirst, 45.0, 0.01, "drunk")
		var fly := _flight()
		for i: int in ceili(1.2 / step_s):
			if is_instance_valid(fly) and not fly.is_queued_for_deletion():
				fly.step(step_s)
			_watch(step_s, step_s)
			assert_ne(_held_at(_look(papo)), Vector2.INF, "the fish is in the hand, frame %d of %s s" % [i, step_s])
		fly.free()
		Giving.of(session)._gifts.clear()
		_watch(1.0)
	# With nothing held out a drink is seen as ever.
	papo.meters.thirst = 45.0
	_watch(STEP_S)
	papo.meters.thirst = 70.0
	_watch(STEP_S * 2.0)
	assert_eq(_look(papo).gesture.now, BodyGesture.USE)


# 762-4: three in a row: what comes from the left swung round what the middle one holds out to the right.
func test_what_comes_from_the_other_side_turns_nobody_who_holds_something_out() -> void:
	for step_s: float in [STEP_S, 0.2]:
		for thrown: bool in [false, true]:
			_start()
			var papo := _still(PAPO, HERE + Vector2(20.0, 0.0))
			var nena := _still(NENA, HERE + Vector2(-64.0 if thrown else -20.0, 0.0))
			nena.inventory.add(COCO, 1)
			me.inventory.add(FISH, 1)
			_watch(0.5)
			Giving.of(session).offer(0, PAPO)
			_watch(0.4)
			var told: String = "thrown %s, frames of %s s" % [thrown, step_s]
			assert_gt(_held_at(look).x, HERE.x, told)
			var reason: HandOver.Reason = session.toss_for(NENA, 0, CoopSession.HOST_ID) if thrown else session.give_for(NENA, 0, CoopSession.HOST_ID)
			assert_eq(reason, HandOver.Reason.OK, told)
			assert_eq(me.inventory.count_id(COCO), 1, told)
			var fly := _flight()
			assert_eq(fly.side, Vector2i.LEFT, told)
			for i: int in ceili(0.9 / step_s):
				if is_instance_valid(fly) and not fly.is_queued_for_deletion():
					fly.step(step_s)
				_watch(step_s, step_s)
				assert_eq(look.facing.dir, Facing.Dir.RIGHT, "turned to who it is for, frame %d: %s" % [i, told])
				assert_gt(_held_at(look).x, HERE.x, "and it with them, frame %d: %s" % [i, told])
				if i == ceili(0.1 / step_s):
					# Answered in that moment, theirs leaves on its own side.
					assert_gt(OfferLook.hand_of(me, papo.position - me.position).x, HERE.x + 8.0, told)
			fly.free()
			Giving.of(session)._gifts.clear()
			_watch(0.5)
			look.look_for(Vector2(-20.0, 0.0))
			assert_eq(look.facing.dir, Facing.Dir.LEFT, "with empty hands they look at what comes: " + told)


# --- a cup that is thrown (762-6) -----------------------------------------------------------------------------

func test_a_cup_thrown_to_a_full_bag_flies_as_anything_thrown() -> void:
	_start()
	var tuning := TossTuning.standard()
	for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		for tiles: float in [1.75, 2.5, 4.0]:
			var toward: Vector2 = Vector2(way) * tiles * 16.0
			var papo := _still(PAPO, HERE + toward)
			_still(CoopSession.HOST_ID, HERE)
			_watch(0.5)
			var flown: Array = []
			for full: bool in [false, true]:
				me.inventory.slots[0].clear()
				me.inventory.add(CUP, 1)
				if full:
					_full_bag(papo)
				papo.meters.thirst = 20.0
				var told: String = "%s, %s tiles, a full bag %s" % [way, tiles, full]
				assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK, told)
				assert_eq(papo.meters.thirst > 40.0, full, "drunk as it comes: " + told)
				var fly := _flight()
				assert_eq(fly.drawn_at() - look.global_position, SwingArc.back_hand(way), "out of the hand that goes back: " + told)
				assert_almost_eq(fly.flight_s(), tuning.fly_s(toward.length()), 0.001, told)
				assert_eq(fly.height_px(), tuning.hop_px, told)
				_watch(STEP_S)
				assert_ne(_look(papo).gesture.now, BodyGesture.USE, "nor drinks from an empty hand: " + told)
				assert_eq([look.gesture.now, Facing.way_of(look.facing_way())], [BodyGesture.SWING, way], "with a throw's stroke: " + told)
				assert_ne(_look(papo).gesture.now, BodyGesture.TAKE, "nobody reaches for it before it is there: " + told)
				assert_eq(Facing.way_of(_look(papo).facing_way()), -way, "but they look at it: " + told)
				fly.step(fly.flight_s())
				_watch(STEP_S)
				assert_eq(_look(papo).gesture.now, BodyGesture.TAKE, told)
				flown.append([fly.from, fly.side, fly.life_s, fly.hop_px])
				fly.free()
				_watch(1.0)
			assert_eq(flown[0], flown[1], "one throw is as the other")


# They lifted their hands to the mouth as it left the other's, and reached for it once it had come.
func test_a_thrown_cup_is_drunk_once_it_is_in_the_hand() -> void:
	_start()
	for step_s: float in [STEP_S, 0.2]:
		for holds: bool in [false, true]:
			var papo := _still(PAPO, HERE + Vector2(48.0, 0.0))
			var theirs := _look(papo)
			_still(CoopSession.HOST_ID, HERE)
			_full_bag(papo)
			papo.meters.thirst = 20.0
			me.inventory.add(CUP, 1)
			_watch(1.0)
			if holds:
				Giving.of(session)._show(PAPO, CoopSession.HOST_ID, FISH)
				_watch(0.4)
			assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
			assert_gt(papo.meters.thirst, 40.0, "by the numbers it is drunk at once")
			var fly := _flight()
			var told: String = "frames of %s s, holds something out %s" % [step_s, holds]
			var seen: Array[StringName] = []
			while not fly.is_queued_for_deletion():
				_watch(step_s, step_s)
				assert_false(theirs.gesture.now in [BodyGesture.USE, BodyGesture.TAKE], "on its way: " + told)
				fly.step(step_s)
			for i: int in ceili(1.4 / step_s):
				_watch(step_s, step_s)
				if theirs.gesture.now != &"" and (seen.is_empty() or seen.back() != theirs.gesture.now):
					seen.append(theirs.gesture.now)
			fly.free()
			if holds:
				assert_false(seen.has(BodyGesture.USE), "the fish stays in the hand: " + told)
			else:
				var taken: int = seen.find(BodyGesture.TAKE)
				# A frame of a fifth of a second can be all there is of the taking.
				assert_true(taken == 0 or step_s >= BodyGesture.ONCE_S[BodyGesture.TAKE], "taken first: %s %s" % [seen, told])
				assert_eq(seen.count(BodyGesture.USE), 1, "and drunk once: %s %s" % [seen, told])
			Giving.of(session)._gifts.clear()
			_watch(1.0)
	# Knocked down before it comes, they do not drink it later on.
	var hit := _still(PAPO, HERE + Vector2(48.0, 0.0))
	hit.meters.thirst = 20.0
	me.inventory.add(CUP, 1)
	_full_bag(hit)
	_watch(0.5)
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	_watch(STEP_S)
	hit.downed = true
	_watch(1.5)
	hit.downed = false
	for i: int in 60:
		_watch(STEP_S)
		assert_ne(_look(hit).gesture.now, BodyGesture.USE)


func test_a_cup_held_out_is_no_throw() -> void:
	_start()
	var papo := _still(PAPO, HERE + Vector2(20.0, 0.0))
	_full_bag(papo)
	papo.meters.thirst = 20.0
	me.inventory.add(CUP, 1)
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	var fly := _flight()
	assert_eq(fly.flight_s(), TakeFly.HAND_S, "from hand to hand")
	_watch(STEP_S)
	assert_eq(look.gesture.now, BodyGesture.TAKE)
