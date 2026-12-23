extends GutTest
## golpe-al-momento over a real connection (player-movement "The attack button"): a client sees its own
## swing on the frame of the press and once, the others see it when the host shows it, and the harm is
## still the host's.

const TIMEOUT_S: float = 5.0

var net: NetHarness
var host: CoopSession
var client: CoopSession
var mine: PlayerBody
var theirs: PlayerBody


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	host = net.add_host()


func after_each() -> void:
	net.teardown()


func _pair() -> bool:
	client = await net.join()
	assert_not_null(client)
	if client == null:
		return false
	net.silence_input()
	assert_true(await net.settle())
	mine = net.own_body(client)
	theirs = host.body(net.peer_id(client))
	return true


func _arcs(body: PlayerBody) -> int:
	return body.get_children().filter(func(child: Node) -> bool: return child is SwingArc and not child.is_queued_for_deletion()).size()


# How many swings appear on `body` in `seconds`.
func _swings(body: PlayerBody, seconds: float) -> int:
	var count: Array[int] = [0]
	var see := func(child: Node) -> void: count[0] += int(child is SwingArc)
	body.child_entered_tree.connect(see)
	await wait_seconds(seconds)
	body.child_entered_tree.disconnect(see)
	return count[0]


func test_a_client_sees_its_swing_as_it_presses_and_only_once() -> void:
	if not await _pair():
		return
	client.attack()
	assert_eq(_arcs(mine), 1, "on the frame of the press")
	assert_eq(_arcs(theirs), 0, "the host has not heard yet")
	assert_eq(await _swings(mine, 0.5), 0, "the host's own word of it draws no second one")
	assert_gt(theirs.meters.energy, 0.0)
	assert_lt(theirs.meters.energy, SurvivalMeters.MAX_ENERGY, "the host's swing cost what it costs")


# A press as the host stops for a while: its word of the swing comes 1.7 s later.
func test_a_late_word_of_the_host_draws_no_second_swing() -> void:
	if not await _pair():
		return
	client.attack()
	assert_eq(_arcs(mine), 1)
	var before: Callable = client.clock
	client.clock = func() -> float: return float(before.call()) + 1.7
	assert_eq(await _swings(mine, 0.5), 0)
	assert_lt(theirs.meters.energy, SurvivalMeters.MAX_ENERGY, "though it has come")


# At sea nobody swings: the host refuses it, so a client's arm stays down too.
func test_aboard_the_raft_a_client_draws_no_swing() -> void:
	if not await _pair():
		return
	var peer: int = net.peer_id(client)
	for session: CoopSession in [host, client]:
		var routes := IslandRoutes.new()
		routes.name = "Routes"
		routes.departed[peer] = &"raft"
		session.add_child(routes)
		assert_true(session.has_left(peer))
	client.attack()
	assert_eq(_arcs(mine), 0)
	assert_eq(await _swings(mine, 0.3), 0)
	assert_eq(theirs.meters.energy, SurvivalMeters.MAX_ENERGY)


# A ball in the client's hand and a crab `away` px from them on the host.
func _ball_and_crab(away: float) -> Creature:
	theirs.inventory.add(&"pelota", 1)
	var crab: Creature = host.spawn_creature(GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData, theirs.position + Vector2(away, 0.0))
	crab.set_physics_process(false)
	var there := func() -> bool: return mine.inventory.count_id(&"pelota") == 1 and client.entities.get_node_or_null(NodePath(crab.name)) != null
	assert_true(await wait_until(there, TIMEOUT_S))
	for body: PlayerBody in [mine, theirs]:
		body.held_slot = range(body.inventory.slots.size()).filter(func(i: int) -> bool: return body.inventory.slots[i].item_id == &"pelota")[0]
	assert_true(Pelea.is_thrown(Pelea.weapon_of(mine)))
	return crab


# la-pelota: arm, ball and mark go together, so a ball waits for the host's word.
func test_a_ball_is_thrown_once_when_the_host_throws_it() -> void:
	if not await _pair():
		return
	var crab := await _ball_and_crab(32.0)
	var health: float = crab.health_left
	client.attack()
	assert_eq(_arcs(mine), 0, "not on the frame of the press")
	assert_eq(await _swings(mine, 0.5), 1, "with the host's word, once")
	assert_true(not is_instance_valid(crab) or crab.health_left < health, "and hits it")
	assert_eq(mine.inventory.count_id(&"pelota"), 0)


# The crab comes nearer: it is in the ball's reach on the host and not yet on the client's screen.
func test_a_ball_thrown_at_the_edge_of_its_reach_swings_the_arm_once() -> void:
	if not await _pair():
		return
	var weapon := GameState.content.get_entry(&"items", &"pelota") as ItemData
	var reach: float = client.pelea.reach_px(weapon)
	var crab := await _ball_and_crab(reach - 8.0)
	var shown := client.entities.get_node(NodePath(crab.name)) as Creature
	shown.set_process(false)
	shown.set_physics_process(false)
	shown.position = mine.position + Vector2(reach + 8.0, 0.0)
	assert_null(client.pelea.target_for(mine, weapon, [shown] as Array[Node]))
	client.attack()
	assert_eq(_arcs(mine), 0, "not before the host has said whether there was anything")
	assert_eq(await _swings(mine, 0.5), 1, "once")
	assert_eq(mine.inventory.count_id(&"pelota"), 0, "and the ball is gone from the hand")


# donde-ibas: the host answers but hears nothing: the player stands still, and so does their arm.
func test_whoever_is_not_heard_swings_when_they_are() -> void:
	if not await _pair():
		return
	mine.net.set_physics_process(false)
	for i: int in PredictionBuffer.MAX_PENDING:
		mine.net.buffer.push(MoveIntent.create(), 1.0 / 60.0, 0)
	assert_true(mine.net.is_cut_off())
	client.attack()
	assert_eq(_arcs(mine), 0)
	assert_eq(await _swings(mine, 0.5), 1, "with the host's word of it")


func test_too_soon_draws_nothing_and_asks_nothing() -> void:
	if not await _pair():
		return
	client.attack()
	await wait_seconds(0.3)
	var energy: float = theirs.meters.energy
	client.attack()
	assert_eq(_arcs(mine), 0)
	await wait_seconds(0.2)
	assert_almost_eq(theirs.meters.energy, energy, 0.5, "no second swing on the host")


func test_who_cannot_swing_sees_no_swing() -> void:
	if not await _pair():
		return
	theirs.meters.health = 0.0
	theirs.meters.downed = true
	assert_true(await wait_until(func() -> bool: return mine.meters.downed, TIMEOUT_S))
	client.attack()
	assert_eq(await _swings(mine, 0.3), 0)


func test_two_presses_an_uneven_line_brings_together_both_count() -> void:
	if not await _pair():
		return
	var peer: int = net.peer_id(client)
	var now: Array[float] = [100.0]
	host.clock = func() -> float: return now[0]
	var period: float = PeleaTuning.standard().period_for(ItemData.WeaponClass.NONE)
	assert_eq(host.attack_for(peer), Pelea.Outcome.MISSED)
	now[0] += period - 0.1
	assert_eq(host.attack_for(peer), Pelea.Outcome.MISSED, "a tenth of a second too soon is the line's doing")
	now[0] += period - 0.1
	assert_eq(host.attack_for(peer), Pelea.Outcome.REFUSED, "but it cannot be won twice: nobody swings faster than their weapon")
	now[0] += 0.1
	assert_eq(host.attack_for(peer), Pelea.Outcome.MISSED)


func test_the_hosts_own_player_and_one_alone_get_no_slack() -> void:
	# Exactly 1 player: the swing is drawn once, by the host's rules, on the same frame.
	var alone := host.body(CoopSession.HOST_ID)
	host.attack()
	assert_eq(_arcs(alone), 1)
	var now: float = host.clock.call()
	host.clock = func() -> float: return now + PeleaTuning.standard().period_for(ItemData.WeaponClass.NONE) - 0.1
	assert_eq(host.attack_for(CoopSession.HOST_ID), Pelea.Outcome.REFUSED)
