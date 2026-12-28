extends GutTest
## la-mano-a-la-vista for a host and two guests over ENet on localhost (NetHarness; art-pass "Giving is seen", "What is won
## flies to the hands"): what the host decides is drawn alike on all three screens. A tube that a swimmer gives away is
## round them, in their hand or on its way, and never two of these, also while a guest's bag has not heard yet that it is
## gone; a cup thrown to a friend with a full bag is thrown on every screen; and whoever holds something out to one friend
## turns to no other who gives them something.

const TIMEOUT_S: float = 8.0
const HOST: int = CoopSession.HOST_ID
const COCO: StringName = &"coco"
const FISH: StringName = &"fish_raw"
const CUP: StringName = &"rain_cup"
const TUBE: StringName = &"inner_tube"


# Looks at every screen once a frame, after all that is drawn has moved.
class Watcher:
	extends Node
	var look_at_it: Callable = Callable()

	func _init() -> void:
		process_priority = 1000

	func _process(_delta: float) -> void:
		look_at_it.call()


var net: NetHarness
var ground: DataEnums.Terrain = DataEnums.Terrain.BEACH
var all: Array[CoopSession] = []


func before_each() -> void:
	net = NetHarness.new(self)
	ground = DataEnums.Terrain.BEACH
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().multiplayer_poll = true
	all.clear()
	net.teardown()
	WeatherManager.stop()


func _on_ground(session: CoopSession) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = ground
	session.terrain = grid


func _look(session: CoopSession, peer: int) -> PlayerLook:
	return session.body(peer).get_node(^"Look") as PlayerLook


# A host and two guests who stand at `places` on every screen: the host's player first.
func _party(places: Array[Vector2]) -> Array[int]:
	all = [net.add_host(_on_ground)]
	for i: int in 2:
		var client := await net.join(_on_ground)
		assert_not_null(client)
		all.append(client)
	assert_true(await net.settle())
	net.silence_input()
	var peers: Array[int] = [HOST, net.peer_id(all[1]), net.peer_id(all[2])]
	for nth: int in 3:
		all[0].body(peers[nth]).position = places[nth]
		for slot: InventorySlot in all[0].body(peers[nth]).inventory.slots:
			slot.clear()
	var ready := func() -> bool:
		for session: CoopSession in all:
			for nth: int in 3:
				var body := session.body(peers[nth])
				if (body.global_position + body.drawn_off).distance_to(places[nth]) > 1.0 or _look(session, peers[nth]).facing.moving():
					return false
		return true
	assert_true(await wait_until(ready, TIMEOUT_S), "they stand where they are put, on every screen")
	return peers


func _held_out(whose: PlayerLook) -> bool:
	return whose.hands.offered.visible and whose.sprite.visible


func _flights(session: CoopSession) -> Array[TakeFly]:
	var found: Array[TakeFly] = []
	for node: Node in session.get_children():
		if node is TakeFly and not node.is_queued_for_deletion():
			found.append(node as TakeFly)
	return found


# Has `item_id` in the first slot of the host's bag for `peer`, and that peer's own screen knows it.
func _carries(session: CoopSession, peer: int, item_id: StringName) -> void:
	all[0].body(peer).inventory.add(item_id, 1)
	assert_true(await wait_until(func() -> bool: return session.body(peer).inventory.count_id(item_id) == 1, TIMEOUT_S))


# 762-7. "r" round them, "h" held out, "f" on its way, "2" two of these in one frame, "-" none.
func test_a_guest_who_swims_gives_the_tube_away_and_there_is_one_of_it() -> void:
	ground = DataEnums.Terrain.DEEP
	var peers := await _party([Vector2(200.0, 200.0), Vector2(218.0, 200.0), Vector2(200.0, 280.0)])
	var giver: int = peers[1]
	await _carries(all[1], giver, TUBE)
	all[1].body(giver).held_slot = 0
	all[1].hold_slot(0)
	var knows := func() -> bool: return _look(all[0], giver).tube_front.visible and _look(all[1], giver).tube_front.visible
	assert_true(await wait_until(knows, TIMEOUT_S), "they float in it, on their screen and the host's")
	var seen: Array[String] = ["", "", ""]
	var watcher := Watcher.new()
	watcher.look_at_it = func() -> void:
		for nth: int in 3:
			var look := _look(all[nth], giver)
			var now: String = "r" if look.tube_front.visible else ""
			now += "h" if _held_out(look) else ""
			now += "f" if not _flights(all[nth]).is_empty() else ""
			seen[nth] += "2" if now.length() > 1 else now if now != "" else "-"
	add_child_autofree(watcher)
	# As the strip does it: held out until the host has answered.
	all[1].item_handed.connect(func(_from: int, _to: int, _id: StringName) -> void: Giving.of(all[1]).withdraw())
	Giving.of(all[1]).offer(0, HOST)
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return _held_out(_look(session, giver))), TIMEOUT_S))
	all[1].give_item(0, HOST)
	assert_true(await wait_until(func() -> bool: return all[1].body(giver).inventory.count_id(TUBE) == 0, TIMEOUT_S), "their bag hears of it")
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return _flights(session).is_empty()), TIMEOUT_S))
	await wait_process_frames(5)
	watcher.set_process(false)
	for nth: int in 3:
		var told: String = "screen %d: %s" % [nth, seen[nth]]
		assert_true(seen[nth].contains("h") and seen[nth].contains("f"), "held out and given, " + told)
		assert_false(seen[nth].contains("2"), "one of it, " + told)
		assert_false(seen[nth].substr(seen[nth].find("h")).contains("r"), "nor round them again, " + told)
	# Given back, it is round them as ever.
	await _carries(all[1], giver, TUBE)
	assert_true(await wait_until(knows, TIMEOUT_S), "another tube in that hand is one to float in")


# Whoever has two swims on in the other: also when the word that one is gone and the new bag come in one frame.
func test_a_guest_with_two_tubes_swims_on_in_the_other() -> void:
	ground = DataEnums.Terrain.DEEP
	var peers := await _party([Vector2(200.0, 200.0), Vector2(218.0, 200.0), Vector2(200.0, 280.0)])
	var giver: int = peers[1]
	var theirs := _look(all[1], giver)
	for thrown: bool in [false, true]:
		var bag: Inventory = all[0].body(giver).inventory
		all[0].body(HOST).inventory.slots[0].clear()
		bag.add(TUBE, 2 - bag.count_id(TUBE))
		all[0].body(giver).position = Vector2(248.0 if thrown else 218.0, 200.0)
		all[1].body(giver).held_slot = 0
		all[1].hold_slot(0)
		assert_true(await wait_until(func() -> bool: return theirs._tubes_seen == 2 and theirs.tube_front.visible and not theirs.facing.moving() \
			and all[1].body(giver).global_position.distance_to(all[0].body(giver).global_position) < 1.0, TIMEOUT_S), "in one of two")
		# The guest's line stands still for as long as the host needs to send both.
		var line: MultiplayerAPI = all[1].multiplayer
		get_tree().multiplayer_poll = false
		var reason: HandOver.Reason = all[0].toss_for(giver, 0, HOST) if thrown else all[0].give_for(giver, 0, HOST)
		assert_eq(reason, HandOver.Reason.OK)
		var at_ms: int = Time.get_ticks_msec()
		for i: int in 600:
			await wait_process_frames(1)
			all[0].multiplayer.poll()
			all[2].multiplayer.poll()
			if i > 20 and Time.get_ticks_msec() - at_ms > 700:
				break
		assert_eq(all[1].body(giver).inventory.slots[0].count, 2, "they have not heard")
		var gone: Array[int] = [0]
		var watcher := Watcher.new()
		watcher.look_at_it = func() -> void: gone[0] += 0 if theirs.tube_front.visible else 1
		add_child_autofree(watcher)
		line.poll()
		assert_eq(all[1].body(giver).inventory.slots[0].count, 1, "both came at once, thrown %s" % thrown)
		get_tree().multiplayer_poll = true
		await wait_process_frames(10)
		watcher.set_process(false)
		assert_eq(gone[0], 0, "the other tube stays round them, thrown %s" % thrown)
		await wait_seconds(0.5)


# 762-6: the host's throw to a guest, and a guest's to the host: thrown on every screen.
func test_a_cup_thrown_to_a_full_bag_is_thrown_on_every_screen() -> void:
	var peers := await _party([Vector2(200.0, 200.0), Vector2(248.0, 200.0), Vector2(200.0, 280.0)])
	var tuning := TossTuning.standard()
	for turn: int in 2:
		var from: int = peers[turn]
		var to: int = peers[1 - turn]
		var way: Vector2i = Vector2i.RIGHT if turn == 0 else Vector2i.LEFT
		for slot: InventorySlot in all[0].body(to).inventory.slots:
			slot.clear()
		var pebble := ItemData.new()
		pebble.id = &"pebble_fixture"
		pebble.stack_size = 1
		all[0].body(to).inventory.register(pebble)
		all[0].body(to).inventory.add(&"pebble_fixture", all[0].body(to).inventory.slots.size())
		all[0].body(to).meters.thirst = 20.0
		for slot: InventorySlot in all[0].body(from).inventory.slots:
			slot.clear()
		await _carries(all[turn], from, CUP)
		var thrown: Array[Array] = [[], [], []]
		var swung: Array[bool] = [false, false, false]
		var watcher := Watcher.new()
		watcher.look_at_it = func() -> void:
			for nth: int in 3:
				for fly: TakeFly in _flights(all[nth]):
					if thrown[nth].is_empty():
						thrown[nth] = [fly.side, fly.life_s, fly.hop_px, (fly.from - _look(all[nth], from).global_position).round()]
				swung[nth] = swung[nth] or _look(all[nth], from).gesture.now == BodyGesture.SWING
		add_child_autofree(watcher)
		all[turn].toss_item(0, to)
		assert_true(await wait_until(func() -> bool: return thrown.all(func(what: Array) -> bool: return not what.is_empty()) and swung.all(func(yes: bool) -> bool: return yes), TIMEOUT_S), "turn %d: %s %s" % [turn, thrown, swung])
		watcher.set_process(false)
		assert_gt(all[0].body(to).meters.thirst, 40.0, "drunk as it comes")
		for nth: int in 3:
			var told: String = "turn %d, screen %d" % [turn, nth]
			assert_eq(thrown[nth][0], -way, told)
			assert_almost_eq(thrown[nth][1] as float, tuning.fly_s(48.0), 0.01, "in a throw's time, " + told)
			assert_eq(thrown[nth][2], tuning.hop_px, "as high, " + told)
			assert_eq(thrown[nth][3], SwingArc.back_hand(way), "out of the hand that goes back, " + told)
		assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return _flights(session).is_empty()), TIMEOUT_S))


# 762-4: three in a row, the host's player in the middle.
func test_who_holds_something_out_turns_to_nobody_else_on_any_screen() -> void:
	var peers := await _party([Vector2(200.0, 200.0), Vector2(220.0, 200.0), Vector2(180.0, 200.0)])
	all[0].body(HOST).inventory.add(FISH, 1)
	await _carries(all[2], peers[2], COCO)
	Giving.of(all[0]).offer(0, peers[1])
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return _held_out(_look(session, HOST)) and _look(session, HOST).facing.dir == Facing.Dir.RIGHT), TIMEOUT_S))
	var wrong: Array[int] = [0, 0, 0]
	var came: Array[bool] = [false, false, false]
	var watcher := Watcher.new()
	watcher.look_at_it = func() -> void:
		for nth: int in 3:
			var look := _look(all[nth], HOST)
			came[nth] = came[nth] or not _flights(all[nth]).is_empty()
			if look.facing.dir != Facing.Dir.RIGHT or not _held_out(look) or look.hands.offered._shown[4].x <= 0.0:
				wrong[nth] += 1
	add_child_autofree(watcher)
	all[2].give_item(0, HOST)
	assert_true(await wait_until(func() -> bool: return came.all(func(yes: bool) -> bool: return yes) and all.all(func(session: CoopSession) -> bool: return _flights(session).is_empty() and _look(session, HOST).gesture.now == BodyGesture.WORK), TIMEOUT_S), "it came, on every screen")
	watcher.set_process(false)
	assert_eq(all[0].body(HOST).inventory.count_id(COCO), 1)
	assert_eq(wrong, [0, 0, 0] as Array[int], "the fish stays held out to the one on the right")
