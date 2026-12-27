extends GutTest
## marisol with a host and a client over ENet on localhost (NetHarness): her standing figure under a
## palm of the sandbar is on both peers; the client's player talks her into the party on the host and
## her body reaches the client; a whole-party capture softens the captain on the host, the party is
## released at the next island and her body stands there on the client too; a launch on the dolphins
## leaves her (she calls her refusal out on every peer) and every player's morale drops, the client's
## included; a joiner hears she was left behind. Her rule is opened (chance 1) in the cache.

const MARISOL: StringName = &"marisol"
const TIMEOUT_S: float = 8.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	var npc := (GameState.content.get_entry(&"npcs", MARISOL) as NpcData).duplicate(true) as NpcData
	npc.spawn_rules[0].chance = 1.0
	GameState.content._cache["npcs/%s" % MARISOL] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("npcs/%s" % MARISOL)
	WeatherManager.stop()
	NetManager.leave()


func _setup(session: CoopSession) -> void:
	var island := (load("res://scenes/levels/sandbar_island.tscn") as PackedScene).instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func test_she_joins_is_released_with_the_party_and_her_loss_reaches_every_peer() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(MARISOL) != null, TIMEOUT_S), "the client sees Marisol under the palm")
	var standing := NpcKeeper.of(host).body_of(MARISOL)
	assert_not_null(standing)
	if standing == null:
		return
	# The client's player talks; the host decides, and she joins.
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	var host_player: PlayerBody = host.body(CoopSession.HOST_ID)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	PeopleRig.say_yes(on_host, standing)
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(MARISOL) != null, TIMEOUT_S), "her body reaches the client")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"marisol_join_1"), TIMEOUT_S), "the talker hears her")
	# Both players caught: the captain softens on the host and releases the party at the next island.
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var capture := CaptureScene.of(host)
	CaptureRules.capture(host_player, host_player, patrol)
	CaptureRules.capture(on_host, on_host, patrol)
	capture.on_captured(on_host, null)
	assert_true(await wait_until(func() -> bool: return capture.playing, TIMEOUT_S), "the scene plays")
	assert_true(await wait_until(func() -> bool: return CaptureScene.of(client).current_line_id == &"captura_marisol_open", TIMEOUT_S), "the client sees him soften")
	var guard: int = 0
	while capture.playing and guard < 40:
		capture.skip()
		guard += 1
	assert_true(await wait_until(func() -> bool: return _travel(client).history.current_index() == 2, TIMEOUT_S), "released at the next island, on the client too")
	assert_eq(host_keeper.members[MARISOL].where, CompanionKeeper.Where.ISLAND, "she came along")
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(MARISOL) != null, TIMEOUT_S), "and the client sees her there")
	# The dolphins leave her: her refusal on every peer, and every player's morale drops.
	var landed := host_keeper.body_of(MARISOL)
	host_player = host.body(CoopSession.HOST_ID)
	on_host = host.body(client_id)
	host_player.meters.morale = 80.0
	on_host.meters.morale = 80.0
	landed.global_position = host_player.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	var dolphins := GameState.content.get_entry(&"routes", &"dolphins") as RouteData
	host_keeper.board(dolphins, host_player.global_position, [host_player, on_host] as Array[PlayerBody])
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call).begins_with("marisol_refuse_binoculars_swim"), TIMEOUT_S), "the client hears her refuse")
	assert_true(await wait_until(func() -> bool: return client_keeper.fates().get(MARISOL) == EndingRoleData.NpcEndState.LEFT_BEHIND, TIMEOUT_S), "the client knows she stayed")
	assert_almost_eq(host_player.meters.morale, 65.0, 0.01, "the host's player carries it")
	assert_almost_eq(on_host.meters.morale, 65.0, 0.01, "so does the client's, on the host")
	var own: PlayerBody = client.body(client_id)
	assert_true(await wait_until(func() -> bool: return absf(own.meters.morale - 65.0) < 1.0, TIMEOUT_S), "and the client sees its own morale fall")
	# A joiner hears she was left behind.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).fates().get(MARISOL) == EndingRoleData.NpcEndState.LEFT_BEHIND, TIMEOUT_S), "a joiner knows")
