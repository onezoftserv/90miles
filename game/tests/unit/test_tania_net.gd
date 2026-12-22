extends GutTest
## tania with a host and a client over ENet on localhost (NetHarness): her standing figure is on
## both peers; the client's player talks her into the party on the host and her body reaches the
## client; the client's own badge reads the launch's synced clock; a squad landing on the host sends
## her into the water and the client sees it (her badge) without deciding it; the client's player
## talks her back through the host; a joiner gets her body and her record. A test copy of the
## sandbar stands in for the coast cay as island 2 (her rule is opened for it in the cache).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_tania_net"
const TANIA: StringName = &"tania"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", TANIA) as NpcData).duplicate(true) as NpcData
	npc.spawn_rules[0].stand_by_hut = false
	npc.spawn_rules[0].chance = 1.0
	GameState.content._cache["npcs/%s" % TANIA] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % TANIA)
	WeatherManager.stop()
	NetManager.leave()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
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


func test_her_forecast_and_her_flight_reach_every_peer() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(TANIA) != null, TIMEOUT_S), "the client sees Tania on island 2")
	var standing := NpcKeeper.of(host).body_of(TANIA)
	assert_not_null(standing)
	if standing == null:
		return
	# The client's player talks; the host decides, and she joins.
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	PeopleRig.say_yes(on_host, standing)
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(TANIA) != null, TIMEOUT_S), "her body reaches the client")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"tania_join_1"), TIMEOUT_S), "the talker hears her")
	var on_client := client_keeper.body_of(TANIA)
	var tania_host := host_keeper.body_of(TANIA)
	var block: CompanionData = host_keeper.members[TANIA].npc.companion
	# A boat on the host: the client's own badge reads its synced clock.
	var data := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	var boat := host.spawn_creature(data, Vector2(8.0, 8.0))
	boat.set_physics_process(false)
	boat.state_id = 0
	boat.route_t = 150.0
	var badges := CompanionBadges.new()
	add_child_autofree(badges)
	badges.bind(client)
	assert_true(await wait_until(func() -> bool:
		badges.refresh()
		return badges.badge_count() > 0 and badges.badge(0).need.begins_with("Lancha en"), TIMEOUT_S), "the client's badge counts the launch down")
	# The squad rows in on the host: she runs into the water there, and the client sees it.
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	assert_true(await wait_until(func() -> bool: return tania_host.fled, TIMEOUT_S), "fled on the host")
	assert_true(await wait_until(func() -> bool: return on_client.fled, TIMEOUT_S), "and on the client, which saw no squad decide it")
	assert_eq(CompanionNeed.of(CompanionState.of_node(on_client), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.FLED, "the client's badge")
	# The client's player talks her back: the host decides, and every peer sees her out.
	on_host.global_position = tania_host.global_position + Vector2(8.0, 0.0)
	tania_host.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"tania_talked_back_1"), TIMEOUT_S), "the client hears her come out")
	assert_true(await wait_until(func() -> bool: return not on_client.fled, TIMEOUT_S), "and sees it")
	boat.squad_state = PatrolRoute.Squad.NONE
	# A joiner gets her body and her record.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).body_of(TANIA) != null, TIMEOUT_S), "a joiner sees her")
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late).has_joined(TANIA), TIMEOUT_S), "and knows she is with the party")
	assert_null(NpcKeeper.of(late).body_of(TANIA), "with no standing figure")
