extends GutTest
## coop-hands over ENet on localhost (NetHarness), a host and one client: a hand-over in both
## directions with its float on both players, a hand-over the host refuses, the reviver's morale,
## the downed drain, and the vigía's earlier warning on both peers. Only the client gets a HUD: the
## buttons are read from the one global Input.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TIMEOUT_S: float = 6.0
const M := DataEnums.Meter
const K := CrossingBeat.Kind
const HALF_TILE: Vector2 = Vector2(8.0, 0.0)

var net: NetHarness
# Freed before the sessions they read.
var huds: Array[Node] = []
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	net = NetHarness.new(self)
	huds.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Input.action_release(InventoryStrip.USE_ACTION)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _flat(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	watch_signals(hud.strip)
	return hud


# The host and a client on a flat island, the host's player half a tile from the client's.
func _pair_side_by_side() -> Array[CoopSession]:
	var host := net.add_host(_flat)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return []
	var on_host := host.body(net.peer_id(client))
	host.body(CoopSession.HOST_ID).global_position = on_host.global_position + HALF_TILE
	var beside := func() -> bool:
		var mirror := client.body(CoopSession.HOST_ID)
		return mirror != null and mirror.global_position.distance_to(net.own_body(client).global_position) <= InteractionPicker.REACH_PX
	assert_true(await wait_until(beside, TIMEOUT_S), "the client sees the host beside it")
	var pair: Array[CoopSession] = [host, client]
	return pair


func test_the_host_hands_a_coconut_to_the_client() -> void:
	var pair := await _pair_side_by_side()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var cid: int = net.peer_id(client)
	var hud := _hud(client)
	host.body(CoopSession.HOST_ID).inventory.add(&"coco", 2)
	host.give_item(0, cid)
	var arrived := func() -> bool: return net.own_body(client).inventory.count_id(&"coco") == 1
	assert_true(await wait_until(arrived, TIMEOUT_S), "the coconut reaches the client's inventory")
	assert_eq(host.body(CoopSession.HOST_ID).inventory.count_id(&"coco"), 1, "one unit left the host's stack")
	assert_eq(host.body(cid).inventory.count_id(&"coco"), 1, "the host holds the client's inventory")
	var floated := func() -> bool:
		return hud.floats.texts_over(net.own_body(client)).has("+1 Coco") and hud.floats.texts_over(client.body(CoopSession.HOST_ID)).has("-1 Coco")
	assert_true(await wait_until(floated, TIMEOUT_S), "the client sees +1 Coco over itself and -1 Coco over the host")


func test_the_client_hands_a_coconut_to_the_host() -> void:
	var pair := await _pair_side_by_side()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var cid: int = net.peer_id(client)
	var hud := _hud(client)
	watch_signals(host)
	host.body(cid).inventory.add(&"coco", 3)
	var named := func() -> bool: return hud.strip.item_line.text == "Coco · [F] Beber · [G] Dar: %s" % client.player_name(CoopSession.HOST_ID)
	assert_true(await wait_until(named, TIMEOUT_S), "the client's line names the give key and the host: %s" % hud.strip.item_line.text)
	var seen_at_send: Array[int] = []
	hud.strip.give_sent.connect(func(_slot: int, _peer: int) -> void: seen_at_send.append(net.own_body(client).inventory.count_id(&"coco")))
	Input.action_press(InventoryStrip.GIVE_ACTION)
	var given := func() -> bool: return host.body(CoopSession.HOST_ID).inventory.count_id(&"coco") == 1
	assert_true(await wait_until(given, TIMEOUT_S), "the host moves one coconut to its own player")
	# Still held: one press hands one unit.
	await wait_seconds(1.0)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_eq(host.body(cid).inventory.count_id(&"coco"), 2, "one unit, not the stack and not one per hold time")
	assert_eq(host.body(CoopSession.HOST_ID).inventory.count_id(&"coco"), 1)
	assert_eq(seen_at_send, [3] as Array[int], "the client changed nothing itself when it sent")
	assert_signal_emitted_with_parameters(hud.strip, "give_sent", [0, CoopSession.HOST_ID])
	assert_signal_emitted_with_parameters(host, "item_handed", [cid, CoopSession.HOST_ID, &"coco"])
	var synced := func() -> bool: return net.own_body(client).inventory.count_id(&"coco") == 2
	assert_true(await wait_until(synced, TIMEOUT_S), "the client's strip follows the host")


func test_the_host_refuses_a_hand_over_to_a_loaded_teammate() -> void:
	var pair := await _pair_side_by_side()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var cid: int = net.peer_id(client)
	var hud := _hud(client)
	watch_signals(client)
	watch_signals(host)
	host.body(cid).inventory.add(&"coco", 1)
	host.body(CoopSession.HOST_ID).inventory.add(&"driftwood", 15)
	var loaded := func() -> bool:
		return net.own_body(client).inventory.count_id(&"coco") == 1 and client.body(CoopSession.HOST_ID).inventory.count_id(&"driftwood") == 15
	assert_true(await wait_until(loaded, TIMEOUT_S))
	# The client's own check refuses with the line and sends nothing.
	Input.action_press(InventoryStrip.GIVE_ACTION)
	await wait_seconds(0.8)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	var host_name: String = client.player_name(CoopSession.HOST_ID)
	assert_eq(hud.strip.notice.shown_text(), "%s no puede con más peso." % host_name)
	assert_signal_not_emitted(hud.strip, "give_sent")
	# A request sent anyway is refused by the host, which says why.
	client.request_give.rpc_id(CoopSession.HOST_ID, 0, CoopSession.HOST_ID)
	var told := func() -> bool: return get_signal_emit_count(client, "give_refused") == 1
	assert_true(await wait_until(told, TIMEOUT_S), "the host answers the refusal")
	assert_signal_emitted_with_parameters(client, "give_refused", [HandOver.Reason.TOO_HEAVY, CoopSession.HOST_ID])
	assert_eq(host.body(cid).inventory.count_id(&"coco"), 1, "nothing moved")
	assert_eq(host.body(CoopSession.HOST_ID).inventory.count_id(&"coco"), 0)
	assert_signal_not_emitted(host, "item_handed")
	# A forged give for an empty slot, to a peer that is not there, and to itself change nothing.
	var before: Array = host.body(cid).inventory.to_net()
	client.request_give.rpc_id(CoopSession.HOST_ID, 5, CoopSession.HOST_ID)
	client.request_give.rpc_id(CoopSession.HOST_ID, 0, 99)
	client.request_give.rpc_id(CoopSession.HOST_ID, 0, cid)
	client.request_give.rpc_id(CoopSession.HOST_ID, -1, CoopSession.HOST_ID)
	await wait_physics_frames(20)
	assert_eq(host.body(cid).inventory.to_net(), before)
	assert_signal_not_emitted(host, "item_handed")


func test_the_reviver_gains_morale_on_both_peers() -> void:
	var pair := await _pair_side_by_side()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var cid: int = net.peer_id(client)
	var helper := host.body(cid)
	helper.inventory.add(&"rain_cup", 1)
	helper.meters.morale = 50.0
	var fallen := host.body(CoopSession.HOST_ID)
	fallen.meters.solo = false
	fallen.meters.add(M.HEALTH, -fallen.meters.health)
	assert_true(fallen.meters.downed)
	var ready := func() -> bool:
		var mirror := client.body(CoopSession.HOST_ID)
		return mirror.meters.downed and net.own_body(client).inventory.count_id(&"rain_cup") == 1 and absf(net.own_body(client).meters.morale - 50.0) < 1.0
	assert_true(await wait_until(ready, TIMEOUT_S))
	var plan := UsePlan.choose(net.own_body(client), 0, client)
	assert_eq(plan.target_peer, CoopSession.HOST_ID, "the cup is aimed at the downed host")
	client.use_item(0, plan.use_index, plan.target_peer)
	var stood := func() -> bool: return not fallen.meters.downed
	assert_true(await wait_until(stood, TIMEOUT_S), "the host's player stands")
	assert_almost_eq(fallen.meters.health, 30.0, 0.5, "at 30 health")
	assert_almost_eq(helper.meters.morale, 65.0, 0.5, "the reviver gains 15 on the host")
	var shown := func() -> bool: return absf(net.own_body(client).meters.morale - 65.0) < 0.6
	assert_true(await wait_until(shown, TIMEOUT_S), "and the client sees its own morale at 65")


func test_a_downed_teammate_drains_the_standing_player_on_both_peers() -> void:
	var host := net.add_host(_flat)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	var cid: int = net.peer_id(client)
	var standing := host.body(cid)
	var fallen := host.body(CoopSession.HOST_ID)
	# The harness runs both peers in one tree, so each body's mirror on the other peer stands on
	# it and counts as company (+2 a minute) whatever the distance: the downed cost is read as the
	# change in the rate, -4 a minute.
	fallen.global_position = standing.global_position + Vector2(160.0, 0.0)
	await wait_physics_frames(5)
	standing.meters.morale = 50.0
	var before_rate: float = await _morale_rate(standing, 2.0)
	fallen.meters.solo = false
	fallen.meters.add(M.HEALTH, -fallen.meters.health)
	assert_true(fallen.meters.downed)
	var after_rate: float = await _morale_rate(standing, 2.0)
	assert_almost_eq((after_rate - before_rate) * 60.0, -4.0, 0.8, "one downed teammate costs the standing player 4 morale a minute on the host")
	var on_client := net.own_body(client)
	var seen := func() -> bool: return absf(on_client.meters.morale - standing.meters.morale) < 0.05 and on_client.meters.morale < 50.05
	assert_true(await wait_until(seen, TIMEOUT_S), "and the client sees the host's value")
	assert_almost_eq(fallen.meters.morale, 100.0, 0.01, "the downed player pays nothing")


# Morale per second of `player` over about `seconds`, by the host's physics clock.
func _morale_rate(player: PlayerBody, seconds: float) -> float:
	var frames: int = roundi(seconds * Engine.physics_ticks_per_second)
	var from: float = player.meters.morale
	await wait_physics_frames(frames)
	return (player.meters.morale - from) / (float(frames) / Engine.physics_ticks_per_second)


func _island(session: CoopSession) -> void:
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


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


# Both players build the raft and the host launches it; the host's crossing gets a 600 s plan.
func _raft_for_both(host: CoopSession) -> Crossing:
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(1)
	builder.inventory.add(&"driftwood", 8)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 4)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var crossing := host.get_node_or_null("Crossing0") as Crossing
	if crossing != null:
		crossing.plan = CrossingPlan.create(600.0)
	return crossing


func test_the_vigia_warns_both_peers_two_seconds_sooner() -> void:
	var host := net.add_host(_island)
	var client := await net.join(_island)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var cid: int = net.peer_id(client)
	var host_crossing := _raft_for_both(host)
	var theirs := await _crossing_on(client)
	if host_crossing == null or theirs == null:
		fail_test("no crossing")
		return
	# The client's rider walks to the bow; the host's stays at its spot.
	var bow: Vector2 = host_crossing.bow_spot(cid)
	host_crossing.body_of(cid).global_position = bow
	theirs.body_of(cid).global_position = bow
	var on_watch := func() -> bool: return host_crossing.lookout == cid and theirs.lookout == cid
	assert_true(await wait_until(on_watch, TIMEOUT_S), "both peers know the client's rider is the lookout")
	var strike_s: float = host_crossing.elapsed_s + 9.0
	var rock_s: float = host_crossing.elapsed_s + 9.5
	var beats: Array[RefCounted] = [CrossingBeat.create(strike_s, K.SHARK_PASS, 0, CrossingBeat.Side.EAST), CrossingBeat.create(rock_s, K.ROCK, 6)]
	var plan := CrossingPlan.create(600.0, beats)
	host_crossing.plan = plan
	theirs.plan = CrossingPlan.from_array(plan.to_array())
	var fin_seen := func() -> bool: return host_crossing.fins.has(0) and theirs.fins.has(0)
	assert_true(await wait_until(fin_seen, TIMEOUT_S), "the fin shows on both peers")
	assert_gt(strike_s - host_crossing.elapsed_s, host_crossing.tuning.shark_lead_s + 0.5, "more than 5.5 s before the strike on the host")
	assert_gt(strike_s - theirs.elapsed_s, theirs.tuning.shark_lead_s + 0.5, "and on the client")
	assert_true(host_crossing.warned_early(0) and theirs.warned_early(0), "both know it was seen early")
	var rock_called := func() -> bool: return host_crossing.warned_early(1) and theirs.warned_early(1)
	assert_true(await wait_until(rock_called, TIMEOUT_S), "the rock is called on both peers")
	assert_gt(rock_s - theirs.elapsed_s, theirs.tuning.hazard_lead_s, "before it shows on the client's sea")
	assert_eq((theirs.get_node("Hazards") as CrossingHazards).early_marks().size(), 1, "with its mark on the client")
