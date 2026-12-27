extends GutTest
## bicho-que-se-ve-venir for a host and a client over ENet on localhost (NetHarness): a theft is seen on both screens
## (art-pass "A theft is seen"), the boa's coils too, and two crabs on one spot in the same places; what a friend's
## blow knocks out is offered to the client as they see it; a stroke that finds nobody at the press strikes once for
## a client as for the host; and the claws stay on a bitten client until their harm comes.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(80.0, 48.0), Vector2(64.0, 96.0), Vector2(80.0, 96.0)]
const TIMEOUT_S: float = 6.0

# Reads the crab and the one it bites on the client's screen after everything was drawn.
class Bitten:
	extends Node

	var look: CreatureLook = null
	var body: PlayerBody = null
	var health: float = 0.0
	## The most its claws were out before the harm, how far out they were as the harm came, and when that was.
	var most_px: float = 0.0
	var at_harm_px: float = -1.0
	var let_go_s: float = 0.0
	var _out: bool = false

	func _init() -> void:
		process_priority = 1000

	func _process(delta: float) -> void:
		var px: float = look.position.length()
		if at_harm_px >= 0.0:
			return
		if body.meters.health < health:
			at_harm_px = px
			return
		most_px = maxf(most_px, px)
		if px >= CreatureMotionTuning.standard().bite_least_px - 0.5 and look.motion.beats._bite_s < INF:
			_out = true
			let_go_s = 0.0
		elif _out:
			let_go_s += delta


var net: NetHarness
var host: CoopSession
var client: CoopSession
## The client's player on its own screen, and on the host's.
var mine: PlayerBody
var theirs: PlayerBody


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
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
	var pair: Array[Creature] = [made, client.entities.get_node(path) as Creature]
	return pair


func _look(creature: Creature) -> CreatureLook:
	return creature.get_node(^"Look") as CreatureLook


func _flies(session: CoopSession) -> int:
	return session.get_children().filter(func(child: Node) -> bool: return child is ThiefFly).size()


func _arc(body: PlayerBody) -> SwingArc:
	for child: Node in body.get_children():
		if child is SwingArc and not child.is_queued_for_deletion():
			return child as SwingArc
	return null


func test_a_theft_flies_and_is_carried_on_both_screens() -> void:
	if not await _pair():
		return
	var crab := await _beast(&"raid_crab", theirs, Vector2(24.0, 0.0))
	await wait_process_frames(6)
	assert_eq([_flies(host), _flies(client)], [0, 0])
	var seen: Array[int] = [0, 0]
	host.child_entered_tree.connect(func(child: Node) -> void: seen[0] += int(child is ThiefFly))
	client.child_entered_tree.connect(func(child: Node) -> void: seen[1] += int(child is ThiefFly))
	crab[0].carry(&"coco", 1, -1, -1.0, theirs)
	assert_true(await wait_until(func() -> bool: return seen[0] == 1 and seen[1] == 1, TIMEOUT_S), "it leaves their hands on both")
	assert_eq([crab[1].haul, crab[1].haul_from, crab[1].haul_count], [&"coco", net.peer_id(client), 1])
	for creature: Creature in crab:
		var carried := creature.get_node(^"Carried") as CarriedLook
		assert_true(await wait_until(func() -> bool: return carried.visible, TIMEOUT_S), "and is on the crab")
		assert_eq(carried.shown, &"coco")
	assert_eq(seen, [1, 1] as Array[int], "once")
	crab[0].carried.clear()
	assert_true(await wait_until(func() -> bool: return not (crab[1].get_node(^"Carried") as CarriedLook).visible, TIMEOUT_S), "it drops it on both")


func test_the_boa_and_the_crowd_are_drawn_alike_on_the_client() -> void:
	if not await _pair():
		return
	var boa := await _beast(&"boa", theirs, Vector2(18.0, 6.0))
	boa[0].state_id = boa[0].brain.names().find(&"HOLD")
	boa[0].brain.state = boa[0].state_id
	theirs.set_gripped(true)
	assert_true(await wait_until(func() -> bool: return _look(boa[1]).coil.offset != Vector2.ZERO, TIMEOUT_S), "on the held one's own screen")
	assert_true(await wait_until(func() -> bool: return _look(boa[1]).global_position.distance_to(mine.global_position) < 2.0, TIMEOUT_S), "round them")
	assert_true(await wait_until(func() -> bool: return _look(boa[0]).global_position.distance_to(theirs.global_position) < 2.0, TIMEOUT_S), "and on the host's")
	theirs.set_gripped(false)
	var one := await _beast(&"raid_crab", theirs, Vector2(0.0, 60.0))
	var two := await _beast(&"raid_crab", theirs, Vector2(0.0, 60.0))
	await wait_seconds(0.8)
	for pair: Array[Creature] in [one, two] as Array[Array]:
		assert_ne(_look(pair[0]).elbow.offset, Vector2.ZERO)
		assert_eq(_look(pair[0]).elbow.offset, _look(pair[1]).elbow.offset, "the same one on the same side")
	assert_ne(_look(one[0]).elbow.offset, _look(two[0]).elbow.offset)


func test_what_a_friends_blow_knocks_out_is_offered_as_the_client_sees_it() -> void:
	if not await _pair():
		return
	var own := host.body(CoopSession.HOST_ID)
	var crab := await _beast(&"land_crab", own, Vector2(14.0, 0.0))
	crab[0].health_left = 0.01
	var early: Array[int] = [0]
	var watch := func() -> void:
		for node: Node in client.pickups.get_children():
			var item := node as WorldItem
			if not item.look.visible and item.interactable.usable_by(mine):
				early[0] += 1
	get_tree().process_frame.connect(watch)
	assert_eq(host.attack_for(CoopSession.HOST_ID), Pelea.Outcome.KILLED)
	assert_true(await wait_until(func() -> bool: return client.pickups.get_child_count() > 0, TIMEOUT_S))
	var meat := client.pickups.get_child(0) as WorldItem
	assert_true(await wait_until(func() -> bool: return meat.look.visible and meat.interactable.usable_by(mine), TIMEOUT_S), "with the friend's blow")
	get_tree().process_frame.disconnect(watch)
	assert_eq(early[0], 0, "and never before it is drawn")


func test_a_clients_stroke_strikes_what_comes_into_it_once_and_goes_to_it() -> void:
	if not await _pair():
		return
	var shark := await _beast(&"reef_shark", theirs, Vector2(200.0, 0.0))
	shark[0].health_left = 1000.0
	shark[0].world = null
	var swings: Array[int] = [0]
	mine.child_entered_tree.connect(func(child: Node) -> void: swings[0] += int(child is SwingArc))
	client.attack()
	var arc := _arc(mine)
	assert_not_null(arc)
	if arc == null:
		return
	assert_false(arc.landed, "nobody there as they press")
	assert_true(await wait_until(func() -> bool: return _arc(theirs) != null, TIMEOUT_S), "the host has swung for them")
	shark[0].position = host.to_local(theirs.global_position) + Vector2(-14.0, 0.0)
	assert_true(await wait_until(func() -> bool: return shark[1].hit_serial == 1, TIMEOUT_S), "the stroke has found it")
	assert_true(not is_instance_valid(arc) or arc.landed, "and the client's own swing knows")
	await wait_seconds(0.4)
	assert_eq(shark[0].hit_serial, 1, "once")
	assert_eq(swings[0], 1, "and the arm goes once")


func test_the_claws_stay_on_a_bitten_client_until_their_harm_comes() -> void:
	if not await _pair():
		return
	var crab := await _beast(&"land_crab", theirs, Vector2(0.0, -16.0))
	crab[0].state_id = crab[0].brain.names().find(&"PINCH")
	crab[0].facing = Vector2.DOWN
	var probe := Bitten.new()
	probe.look = _look(crab[1])
	probe.body = mine
	probe.health = mine.meters.health
	add_child_autofree(probe)
	for step: int in 12:
		crab[0].windup = float(step + 1) / 12.0
		await wait_seconds(0.05)
	# The host has let go of the strike and waits for the client's line before it hurts them.
	await wait_seconds(0.3)
	crab[0].windup = 0.0
	theirs.meters.add(DataEnums.Meter.HEALTH, -5.0)
	assert_true(await wait_until(func() -> bool: return probe.at_harm_px >= 0.0, TIMEOUT_S))
	assert_gte(probe.most_px, CreatureMotionTuning.standard().bite_least_px - 0.5, "its claws came to them")
	assert_lte(probe.let_go_s, 0.12, "and were there, or had only just let go, as it hurt")
	assert_true(await wait_until(func() -> bool: return probe.look.position == Vector2.ZERO, TIMEOUT_S), "then it draws them back")


# The host's own player stands nearer to the crab, on its other side: the claws are not for them on any screen.
func test_a_friend_who_stands_nearer_draws_no_claw_of_a_bite_that_is_not_theirs() -> void:
	if not await _pair():
		return
	var crab := await _beast(&"land_crab", theirs, Vector2(0.0, -16.0))
	host.body(1).global_position = crab[0].global_position + Vector2(8.0, -8.0)
	crab[0].state_id = crab[0].brain.names().find(&"PINCH")
	crab[0].facing = Vector2.DOWN
	var friend: PlayerBody = client.body(1)
	assert_true(await wait_until(func() -> bool: return friend.global_position.distance_to(crab[1].global_position) < 12.0, TIMEOUT_S))
	var looks: Array[CreatureLook] = [_look(crab[0]), _look(crab[1])]
	for step: int in 12:
		crab[0].windup = float(step + 1) / 12.0
		await wait_seconds(0.05)
	var least: float = CreatureMotionTuning.standard().bite_least_px - 0.5
	assert_true(await wait_until(func() -> bool: return looks[1].position.y >= least and looks[0].position.y >= least, 0.3), "its claws are on the client's player")
	# They step out of it while the harm still waits: it has missed, and does not turn to the friend.
	mine.global_position += Vector2(0.0, 48.0)
	var most_up: float = 0.0
	for frame: int in 12:
		await wait_process_frames(1)
		most_up = minf(most_up, looks[1].position.y)
	assert_eq(most_up, 0.0, "nor does it go for the friend")
