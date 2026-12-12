extends GutTest
## la-pelea over ENet on localhost (NetHarness): a client's attack button reaches the host, which
## swings for that client's player; the struck creature's flash and its death reach the client.

const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _first(session: CoopSession, kind: Variant) -> Node:
	for node: Node in session.entities.get_children():
		if is_instance_of(node, kind) and not node.is_queued_for_deletion():
			return node
	return null


func test_a_clients_swing_strikes_and_kills_on_every_peer() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	var theirs := host.body(id)
	var data := GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData
	var shark := host.spawn_creature(data, host.to_local(theirs.global_position) + Vector2(12, 0))
	shark.set_physics_process(false)
	shark.health_left = 4.0
	shark.brain.chase_target = theirs
	assert_true(await wait_until(func() -> bool: return _first(client, Creature) != null, TIMEOUT_S))
	var their_shark := _first(client, Creature) as Creature
	assert_eq(their_shark.hit_serial, 0)
	client.attack()
	assert_true(await wait_until(func() -> bool: return their_shark.hit_serial == 1, TIMEOUT_S), "the client sees the blow land")
	assert_almost_eq(shark.health_left, 1.0, 0.001)
	await wait_seconds(PeleaTuning.standard().period_for(ItemData.WeaponClass.NONE) + 0.1)
	# Ids, not the nodes: a lambda that captures a freed node errors.
	var host_id: int = shark.get_instance_id()
	var client_id: int = their_shark.get_instance_id()
	client.attack()
	assert_true(await wait_until(func() -> bool: return not is_instance_id_valid(host_id), TIMEOUT_S), "the host swung for the client and the fist killed it")
	assert_true(await wait_until(func() -> bool: return not is_instance_id_valid(client_id), TIMEOUT_S), "it is gone on the client too")
	# loot-fling: the client draws the loot flying out of the body.
	assert_true(await wait_until(func() -> bool: return client.pickups.get_child_count() > 0, TIMEOUT_S), "the loot reaches the client")
	var their_loot := client.pickups.get_child(0) as WorldItem
	assert_true(their_loot.fly_from.is_finite(), "thrown from the body on the client too")
	# el-recogido: the host's take shows on the client.
	host.show_take(&"fish_raw", theirs.global_position + Vector2(8, 0), theirs)
	assert_true(await wait_until(func() -> bool:
		for child: Node in client.get_children():
			if child is TakeFly:
				return true
		return false, TIMEOUT_S), "the client draws the take")


# coop-full-run: a client's album keeps the run's kills, so the client counts a kill the host counted.
func test_a_counted_kill_is_counted_on_the_client_too() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var theirs := host.body(net.peer_id(client))
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := host.spawn_creature(data, host.to_local(theirs.global_position) + Vector2(12, 0))
	crab.set_physics_process(false)
	crab.world = CreatureWorld.new()
	crab.world.record = host.run_record
	crab.health_left = 1.0
	assert_true(await wait_until(func() -> bool: return _first(client, Creature) != null, TIMEOUT_S))
	client.attack()
	assert_true(await wait_until(func() -> bool: return client.run_record.kill_count(&"land_crab") == 1, TIMEOUT_S), "the client counted the kill")
	assert_eq(host.run_record.kill_count(&"land_crab"), 1, "and the host counted it once")


func test_an_uncounted_kill_is_not_counted_on_the_client() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var theirs := host.body(net.peer_id(client))
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := host.spawn_creature(data, host.to_local(theirs.global_position) + Vector2(12, 0))
	crab.set_physics_process(false)
	crab.health_left = 1.0
	assert_true(await wait_until(func() -> bool: return _first(client, Creature) != null, TIMEOUT_S))
	var client_id: int = _first(client, Creature).get_instance_id()
	client.attack()
	assert_true(await wait_until(func() -> bool: return not is_instance_id_valid(client_id), TIMEOUT_S), "gone on the client")
	await wait_seconds(0.2)
	assert_eq(client.run_record.kill_count(&"land_crab"), 0, "a kill outside a creature world is never counted")


# coop-full-run: a player who joins, or comes back, mid-run hears the kills so far.
func test_a_joiner_hears_the_kills_so_far() -> void:
	var host := net.add_host()
	host.run_record.count_kill(&"land_crab")
	host.run_record.count_kill(&"land_crab")
	host.run_record.count_kill(&"morena")
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await wait_until(func() -> bool: return client.run_record.kill_count(&"land_crab") == 2, TIMEOUT_S), "the joiner has the crabs")
	assert_eq(client.run_record.kill_count(&"morena"), 1, "and the moray")


func test_a_kill_list_with_unknown_kinds_keeps_only_known_ones() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	client.run_record.kills.clear()
	client.receive_kills({"land_crab": 3, "no_such_beast": 2, "morena": -1, "seagull": "x"})
	assert_eq(client.run_record.kills.size(), 0, "a call not from the host changes nothing")
	host.receive_kills.rpc_id(net.peer_id(client), {"land_crab": 3, "no_such_beast": 2, "morena": -1, "seagull": "x"})
	assert_true(await wait_until(func() -> bool: return client.run_record.kill_count(&"land_crab") == 3, TIMEOUT_S))
	assert_eq(client.run_record.kills.size(), 1, "only the known kind with a sane count")
