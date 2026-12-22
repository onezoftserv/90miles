extends GutTest
## el-chino with a host and a client over ENet on localhost (NetHarness): his standing figure is on
## both peers; the client's player talks him into the party on the host and his body reaches the
## client; a fire lit on the host near him at night frightens him there, and the client sees his
## fear (the badge, the aura) without ever deciding it; his stealth reads the synced body, so the
## client's own spot eye fills slower beside him; a joiner gets his body and his state. A test copy
## of the sandbar stands in for the coast cay as island 2 (his rule is opened for it in the cache).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_chino_net"
const CHINO: StringName = &"el_chino"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", CHINO) as NpcData).duplicate(true) as NpcData
	npc.spawn_rules[0].stand_terrains = [] as Array[DataEnums.Terrain]
	npc.spawn_rules[0].chance = 1.0
	GameState.content._cache["npcs/%s" % CHINO] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % CHINO)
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


func test_his_fear_and_his_stealth_reach_every_peer() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(CHINO) != null, TIMEOUT_S), "the client sees El Chino on island 2")
	var standing := NpcKeeper.of(host).body_of(CHINO)
	assert_not_null(standing)
	if standing == null:
		return
	# The client's player talks; the host decides, and he joins.
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	PeopleRig.say_yes(on_host, standing)
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(CHINO) != null, TIMEOUT_S), "his body reaches the client")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"el_chino_join_1"), TIMEOUT_S), "the talker hears him")
	var on_client := client_keeper.body_of(CHINO)
	var chino_host := host_keeper.body_of(CHINO)
	var block: CompanionData = host_keeper.members[CHINO].npc.companion
	# A fire on the host near him at night: the host decides he is afraid, the client sees it.
	assert_eq(host.climate.phase, DataEnums.DayPhase.NIGHT)
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	host.add_child(fire)
	fire.global_position = chino_host.global_position + Vector2(2.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_true(await wait_until(func() -> bool: return chino_host.afraid, TIMEOUT_S), "afraid on the host")
	assert_true(await wait_until(func() -> bool: return on_client.afraid, TIMEOUT_S), "and on the client, which lit nothing")
	assert_eq(CompanionNeed.of(CompanionState.of_node(on_client), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.FIRE, "the client's badge")
	assert_eq(on_client.animo_aura_id, &"candela_de_noche")
	fire.queue_free()
	assert_true(await wait_until(func() -> bool: return not on_client.afraid, TIMEOUT_S), "the fire out, the client sees him calm")
	# His stealth reads the synced body: the client's own spot eye fills slower beside him.
	var own := client.body(client_id)
	assert_true(await wait_until(func() -> bool: return on_client.global_position.distance_to(own.global_position) < 6.0 * PlayerBody.TILE_SIZE, TIMEOUT_S), "he keeps near the client's player")
	own.spot_meter.spot_time_s = 2.0
	own.spot_meter.value = 2.0
	assert_almost_eq(own.spot_fraction(), 2.0 / 3.5, 0.001, "the client's eye, beside him")
	# A joiner gets his body and his record.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).body_of(CHINO) != null, TIMEOUT_S), "a joiner sees him")
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late).has_joined(CHINO), TIMEOUT_S), "and knows he is with the party")
	assert_null(NpcKeeper.of(late).body_of(CHINO), "with no standing figure")
