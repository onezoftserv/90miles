extends GutTest
## cada-golpe-a-su-tiempo for a host and a client over ENet on localhost (NetHarness): an animal that a friend's swing
## or the client's own kills stands on the client's screen until the stroke lands there, also when the client's copy of
## the game had shown it out of reach (art-pass "A swing, then its blow"); and what a thief takes from the client beside
## its nest flies all the way on both screens, though the thief is gone from both (art-pass "A theft is seen").

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(80.0, 48.0), Vector2(64.0, 96.0), Vector2(80.0, 96.0)]
const TIMEOUT_S: float = 6.0
const DIE: StringName = &"die"
## The game runs this slow while it is watched, so that a swing and a flight take many frames on a busy machine too.
const SLOW: float = 0.2


# What the client is shown of a death, read after everything of a frame was drawn.
class Watched:
	extends Node

	var client: CoopSession = null
	var die: Texture2D = null
	## Its frames as it was, those of them with no swing under way, and those of its end before the blow; and whether it has fallen.
	var stood: int = 0
	var early: int = 0
	var fell: bool = false
	## The arm of the client's own blow, and whether it was still on its way when the host's word of the death came.
	var arc: SwingArc = null
	var in_time: bool = false
	var _told: bool = false

	func _init() -> void:
		process_priority = 1000

	func _process(_delta: float) -> void:
		for node: Node in client.entities.get_children():
			var left := node as FallenLook
			if left == null:
				continue
			if not _told:
				_told = true
				in_time = is_instance_valid(arc) and arc.blow_in_s() > 0.0
			var ends: bool = (left.get_node(^"Body") as Sprite2D).texture == die
			var waits: bool = SwingArc.until_blow(left, left.global_position) > 0.0
			stood += int(waits and not ends)
			early += int(waits and ends)
			fell = fell or ends


# How many of the one coconut a screen shows, read after everything of each frame was drawn.
class Counted:
	extends Node

	var session: CoopSession = null
	var seen: Array[int] = []

	func _init() -> void:
		process_priority = 1000

	func _process(_delta: float) -> void:
		var drawn: int = 0
		for child: Node in session.entities.get_children():
			var carried := child.get_node_or_null(^"Carried") as CarriedLook
			var left := child as FallenLook
			drawn += int(carried != null and carried.is_visible_in_tree() and not child.is_queued_for_deletion())
			drawn += int(left != null and left._haul != null)
		for item: WorldItem in session.pickups.get_children():
			drawn += int(item.item_id == &"coco" and item.look.visible)
		seen.append(drawn)


var net: NetHarness
var host: CoopSession
var client: CoopSession
## The client's player on its own screen, and on the host's.
var mine: PlayerBody
var theirs: PlayerBody


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	Engine.time_scale = 1.0
	net.teardown()
	WeatherManager.stop()


func _flat(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _pair() -> bool:
	host = net.add_host(_flat)
	client = await net.join(_flat)
	assert_not_null(client)
	if client == null:
		return false
	assert_true(await net.settle())
	mine = net.own_body(client)
	theirs = host.body(net.peer_id(client))
	return true


# A creature of the host's `off` `body`, its brain off, and the client's copy of it.
func _beast(id: StringName, body: PlayerBody, off: Vector2) -> Array[Creature]:
	var made := host.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, host.to_local(body.global_position) + off)
	made.set_physics_process(false)
	made.world = CreatureWorld.new()
	made.world.record = host.run_record
	var path := NodePath(String(made.name))
	assert_true(await wait_until(func() -> bool: return client.entities.get_node_or_null(path) != null, TIMEOUT_S))
	await wait_process_frames(6)
	return [made, client.entities.get_node(path) as Creature]


func _watch(beast: Creature) -> Watched:
	var eye := Watched.new()
	eye.client = client
	eye.die = beast.data.sprite_frames.get_frame_texture(DIE, 0)
	add_child_autofree(eye)
	Engine.time_scale = SLOW
	return eye


func _arc(body: PlayerBody) -> SwingArc:
	for child: Node in body.get_children():
		if child is SwingArc and not child.is_queued_for_deletion():
			return child as SwingArc
	return null


func test_a_friends_blow_is_seen_on_the_client_before_its_death() -> void:
	if not await _pair():
		return
	var own := host.body(CoopSession.HOST_ID)
	for id: StringName in [&"perro_jibaro", &"morena"]:
		var beast := await _beast(id, own, Vector2(12.0, 0.0))
		var eye := _watch(beast[0])
		beast[0].health_left = 0.01
		own.meters.energy = SurvivalMeters.MAX_ENERGY
		host.pelea._ready_at.clear()
		assert_eq(host.attack_for(CoopSession.HOST_ID), Pelea.Outcome.KILLED)
		assert_true(await wait_until(func() -> bool: return eye.fell, TIMEOUT_S), "%s: it falls" % id)
		assert_eq(eye.early, 0, "%s: and not before the friend's blade is there" % id)
		assert_gt(eye.stood, 0, "%s: it stood until then" % id)
		eye.set_process(false)
		Engine.time_scale = 1.0
		assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 0, TIMEOUT_S))


func test_the_clients_own_blow_is_seen_before_the_death_it_deals() -> void:
	if not await _pair():
		return
	# The second time the client's copy of the game shows the dog out of reach as they press: their arm goes at nobody,
	# and the host, who has it in reach, says that it struck.
	for far: bool in [false, true]:
		var dog := await _beast(&"perro_jibaro", theirs, Vector2(12.0, 0.0))
		var eye := _watch(dog[0])
		dog[0].health_left = 0.01
		theirs.meters.energy = SurvivalMeters.MAX_ENERGY
		var place: Vector2 = dog[1].position
		if far:
			dog[1].position += Vector2(120.0, 0.0)
		client.attack()
		dog[1].position = place
		var arc := _arc(mine)
		assert_not_null(arc, "their arm goes with the press")
		if arc == null:
			return
		assert_eq(arc.landed, not far)
		eye.arc = arc
		assert_true(await wait_until(func() -> bool: return eye.fell, TIMEOUT_S), "it falls")
		assert_true(not is_instance_valid(arc) or arc.landed, "the swing knows by now that it struck")
		assert_eq(eye.early, 0, "and not before their blade is there")
		assert_eq(eye.stood > 0, eye.in_time, "for it stood until then, if the host's word was quicker than their arm")
		eye.set_process(false)
		Engine.time_scale = 1.0
		assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 0, TIMEOUT_S))
		assert_true(await wait_until(func() -> bool: return _arc(mine) == null and _arc(theirs) == null, TIMEOUT_S))
		await wait_seconds(0.6)


func test_a_killed_thief_lets_go_of_one_coconut_on_both_screens() -> void:
	if not await _pair():
		return
	for how: String in ["the host's blow", "the client's blow", "no swing at all"]:
		var striker: PlayerBody = theirs if how == "the client's blow" else host.body(CoopSession.HOST_ID)
		var crab := await _beast(&"raid_crab", striker, Vector2(12.0, 0.0))
		crab[0].carry(&"coco", 1)
		assert_true(await wait_until(func() -> bool: return (crab[1].get_node(^"Carried") as CarriedLook).is_visible_in_tree(), TIMEOUT_S))
		var eyes: Array[Counted] = []
		for screen: CoopSession in [host, client]:
			var eye := Counted.new()
			eye.session = screen
			add_child_autofree(eye)
			eyes.append(eye)
		await wait_process_frames(2)
		Engine.time_scale = SLOW
		crab[0].health_left = 0.01
		striker.meters.energy = SurvivalMeters.MAX_ENERGY
		host.pelea._ready_at.clear()
		if how == "the client's blow":
			client.attack()
		elif how == "the host's blow":
			assert_eq(host.attack_for(CoopSession.HOST_ID), Pelea.Outcome.KILLED)
		else:
			assert_true(crab[0].struck(5.0, null))
		var lies := func(screen: CoopSession) -> bool: return screen.pickups.get_children().any(func(item: WorldItem) -> bool: return item.item_id == &"coco" and item.look.visible)
		assert_true(await wait_until(func() -> bool: return lies.call(host) and lies.call(client), TIMEOUT_S))
		await wait_seconds(0.3)
		for index: int in 2:
			var seen: Array[int] = eyes[index].seen
			assert_eq(seen.count(1), seen.size(), "%s, %s: never none and never two: %s" % [how, ["host", "client"][index], seen])
			eyes[index].set_process(false)
		Engine.time_scale = 1.0
		for item: Node in host.pickups.get_children():
			item.queue_free()
		assert_true(await wait_until(func() -> bool: return client.pickups.get_child_count() == 0 and client.entities.get_child_count() == 0, TIMEOUT_S))


func test_what_is_stolen_beside_the_nest_flies_home_on_both_screens() -> void:
	if not await _pair():
		return
	var crab := await _beast(&"raid_crab", theirs, Vector2(14.0, 0.0))
	var flights: Array[ThiefFly] = [null, null]
	var ends: Array[Vector2] = [Vector2.INF, Vector2.INF]
	var frames: Array[int] = [0, 0]
	host.child_entered_tree.connect(func(child: Node) -> void: flights[0] = child as ThiefFly if child is ThiefFly else flights[0])
	client.child_entered_tree.connect(func(child: Node) -> void: flights[1] = child as ThiefFly if child is ThiefFly else flights[1])
	var watch := func() -> void:
		for index: int in 2:
			if is_instance_valid(flights[index]) and not flights[index].is_queued_for_deletion():
				ends[index] = flights[index].global_position
				frames[index] += 1
	get_tree().process_frame.connect(watch)
	var mouth: Vector2 = crab[0].global_position
	Engine.time_scale = SLOW
	crab[0].carry(&"coco", 1, -1, -1.0, theirs)
	# It is home at once, and the nest takes it in, with the theft just sent: a tick each, and a frame to a tick.
	await wait_process_frames(2)
	host.entities.remove_child(crab[0])
	crab[0].queue_free()
	assert_true(await wait_until(func() -> bool: return frames[0] > 0 and frames[1] > 0, TIMEOUT_S), "it leaves their hands on both screens")
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 0, TIMEOUT_S), "with the thief gone from the client's too")
	assert_true(await wait_until(func() -> bool: return not is_instance_valid(flights[0]) and not is_instance_valid(flights[1]), TIMEOUT_S))
	get_tree().process_frame.disconnect(watch)
	for index: int in 2:
		assert_gt(frames[index], 3, "%s: seen going, and not for one frame" % ["host", "client"][index])
		assert_almost_eq(ends[index], mouth, Vector2(2.0, 2.0), "%s: into the nest" % ["host", "client"][index])
