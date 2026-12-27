extends GutTest
## de-mano-a-mano for a host and two guests over ENet on localhost (NetHarness): one guest hands the host something with
## the button. Three screens show it by three ways: the giver's own knows of the hold first and of the gift last, the
## host's hears of the hold and decides the gift, and the third is told of both. On each of them the thing is in the hand
## or on its way in every frame, and once ("What is won flies to the hands"); and it is held over the water ("Giving is
## seen").

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TIMEOUT_S: float = 8.0
const HOST: int = CoopSession.HOST_ID
const COCO: StringName = &"coco"
const SUERO: StringName = &"suero_casero"


# Looks at every screen once a frame, after all that is drawn has moved: "-" the thing is nowhere, "h" in the hand, "f" on
# its way, "2" in two places.
class Watcher:
	extends Node
	var giver: int = 0
	var seen: Dictionary[CoopSession, String] = {}
	var held_at: Dictionary[CoopSession, Vector2] = {}
	var left_at: Dictionary[CoopSession, Vector2] = {}
	var after: Callable = Callable()

	func _init() -> void:
		process_priority = 1000

	func _process(_delta: float) -> void:
		for session: CoopSession in seen:
			var look := session.body(giver).get_node(^"Look") as PlayerLook
			var held: OfferLook = look.hands.offered
			var in_hand: bool = held.visible and look.sprite.visible
			var at: Vector2 = look.global_position + OfferLook.point(held._way, held._shown[3], held._shown[2]) if in_hand else Vector2.INF
			var flight: TakeFly = null
			for node: Node in session.get_children():
				if node is TakeFly and not node.is_queued_for_deletion():
					flight = node as TakeFly
			if in_hand:
				held_at[session] = at
			if flight != null and not left_at.has(session):
				left_at[session] = flight.from
			var twice: bool = in_hand and flight != null and flight.drawn_at().distance_to(at) > 1.0
			seen[session] += "2" if twice else "f" if flight != null else "h" if in_hand else "-"
		if after.is_valid():
			after.call()


var net: NetHarness
var ground: DataEnums.Terrain = DataEnums.Terrain.BEACH
# Freed before the session it reads.
var hud: RunHud = null


func before_each() -> void:
	net = NetHarness.new(self)
	ground = DataEnums.Terrain.BEACH
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Input.action_release(InventoryStrip.GIVE_ACTION)
	if is_instance_valid(hud):
		hud.free()
	hud = null
	net.teardown()
	WeatherManager.stop()


func _on_ground(session: CoopSession) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = ground
	session.terrain = grid


func _look(session: CoopSession, peer: int) -> PlayerLook:
	return session.body(peer).get_node(^"Look") as PlayerLook


# The host and two guests, the first of whom, who has `item`, stands to the right of the host's player.
func _party(item: StringName) -> Array[CoopSession]:
	var all: Array[CoopSession] = [net.add_host(_on_ground)]
	for i: int in 2:
		var client := await net.join(_on_ground)
		assert_not_null(client)
		all.append(client)
	assert_true(await net.settle())
	net.silence_input()
	var giver: int = net.peer_id(all[1])
	var places: Dictionary[int, Vector2] = {HOST: Vector2(200.0, 200.0), giver: Vector2(220.0, 200.0), net.peer_id(all[2]): Vector2(200.0, 280.0)}
	for peer: int in places:
		all[0].body(peer).position = places[peer]
	all[0].body(giver).inventory.add(item)
	var ready := func() -> bool:
		for session: CoopSession in all:
			for peer: int in places:
				var body := session.body(peer)
				if (body.global_position + body.drawn_off).distance_to(places[peer]) > 1.0 or _look(session, peer).facing.moving():
					return false
		return all[1].body(giver).inventory.count_id(item) == 1
	assert_true(await wait_until(ready, TIMEOUT_S), "they stand where they are put, on every screen")
	return all


# The first guest's button is held until `done`; what each screen showed, frame by frame.
func _give(all: Array[CoopSession], done: Callable, on_frame: Callable = Callable()) -> Watcher:
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(all[1], net.peer_id(all[1]), false)
	await wait_process_frames(2)
	var watcher := Watcher.new()
	watcher.giver = net.peer_id(all[1])
	watcher.after = on_frame
	for session: CoopSession in all:
		watcher.seen[session] = ""
	add_child_autofree(watcher)
	Input.action_press(InventoryStrip.GIVE_ACTION)
	assert_true(await wait_until(done, TIMEOUT_S))
	Input.action_release(InventoryStrip.GIVE_ACTION)
	await wait_seconds(0.8)
	watcher.set_process(false)
	return watcher


func test_a_gift_is_in_the_hand_or_on_its_way_on_every_screen() -> void:
	for over: DataEnums.Terrain in [DataEnums.Terrain.BEACH, DataEnums.Terrain.DEEP]:
		ground = over
		var all := await _party(COCO)
		var watcher := await _give(all, func() -> bool: return all[0].body(HOST).inventory.count_id(COCO) == 1)
		for nth: int in all.size():
			var told: String = "%s, screen %d: " % [DataEnums.Terrain.keys()[over], nth]
			var seen: String = watcher.seen[all[nth]]
			var whole: String = seen.lstrip("-").rstrip("-")
			assert_true(whole.begins_with("h") and whole.ends_with("f"), told + "held, and then given: " + seen)
			assert_false(whole.contains("-"), told + "never out of sight between the two: " + seen)
			assert_false(whole.contains("2"), told + "nor seen twice: " + seen)
			assert_false(whole.contains("fh"), told + "nor back in the hand: " + seen)
			assert_almost_eq(watcher.left_at[all[nth]], watcher.held_at[all[nth]], Vector2(1.0, 1.0), told + "it leaves from the hand")
			assert_eq(_look(all[nth], HOST).facing.dir, Facing.Dir.RIGHT, told + "whoever takes it has turned to it")
		hud.free()
		net.teardown()
		net = NetHarness.new(self)


func test_a_gift_the_host_refuses_is_put_away_on_every_screen() -> void:
	var all := await _party(COCO)
	var answers: Array[int] = [0]
	all[1].give_refused.connect(func(_reason: int, _to: int) -> void: answers[0] += 1)
	# The host's player picks up all they can carry in the moment the asking is on its way.
	var load_up := func() -> void:
		if hud.strip._handed and all[0].body(HOST).inventory.count_id(&"driftwood") == 0:
			all[0].body(HOST).inventory.add(&"driftwood", 15)
	var watcher := await _give(all, func() -> bool: return answers[0] > 0, load_up)
	assert_eq(answers[0], 1)
	for nth: int in all.size():
		var seen: String = watcher.seen[all[nth]]
		assert_true(seen.contains("h") and not seen.contains("f"), "screen %d: %s" % [nth, seen])
		assert_true(seen.ends_with("-"), "it is put away, screen %d: %s" % [nth, seen])
		assert_false(seen.lstrip("-").rstrip("-").contains("-"), "held until the answer, screen %d: %s" % [nth, seen])
	assert_eq(all[0].body(net.peer_id(all[1])).inventory.count_id(COCO), 1, "and still theirs")


func test_who_swims_holds_the_serum_out_to_a_friend_who_is_down() -> void:
	ground = DataEnums.Terrain.DEEP
	var all := await _party(SUERO)
	var giver: int = net.peer_id(all[1])
	all[0].body(HOST).meters.harm(1000.0, &"land_crab")
	assert_true(await wait_until(func() -> bool: return all.all(func(session: CoopSession) -> bool: return session.body(HOST).downed), TIMEOUT_S))
	Giving.of(all[1]).offer(0, HOST)
	for session: CoopSession in all:
		var look := _look(session, giver)
		assert_true(await wait_until(func() -> bool: return look.hands.offered.visible, TIMEOUT_S), "in the hand on every screen")
		assert_eq(look.pose, PlayerPose.Pose.SWIM, "with nobody on their knees")
		assert_eq([look.sprite.animation, look.facing.dir], [&"float_side", Facing.Dir.LEFT], "an arm out on the water to the friend")
		assert_lte(look.hands.offered._shown[2], look.hands_drop(), "as low as a swimmer's hands")
	Giving.of(all[1]).withdraw()
	for session: CoopSession in all:
		assert_true(await wait_until(func() -> bool: return not _look(session, giver).hands.offered.visible, TIMEOUT_S), "and over on every screen")
