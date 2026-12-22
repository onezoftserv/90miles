extends GutTest
## yusnavy with a host and a client over ENet on localhost (NetHarness): his standing figure is on
## both peers; the client's player talks him into the party on the host and his body reaches the
## client; a crab that goes for the client's player is stoned on the host and the client sees his
## call; the client's player, out of breath in the water, is hauled ashore by the host and its own
## body follows; his sore arm, set on the host, reaches the client's badge; a joiner gets his body.
## A test copy of the sandbar stands in for his reef cay as island 2 (his rule is opened for it in
## the cache).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_yusnavy_net"
const YUSNAVY: StringName = &"yusnavy"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", YUSNAVY) as NpcData).duplicate(true) as NpcData
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	rule.stand_terrains = [] as Array[DataEnums.Terrain]
	rule.chain_ids = [] as Array[StringName]
	rule.min_island = 2
	rule.max_island = 2
	rule.chance = 1.0
	GameState.content._cache["npcs/%s" % YUSNAVY] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % YUSNAVY)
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


# A cell of water over the head on `body`'s own ground, within 2 to 9 tiles of `at`, or `at`.
func _water_near(body: PlayerBody, at: Vector2) -> Vector2:
	var from: Vector2i = CreatureNav.cell_of(at)
	var best: Vector2 = at
	var best_px: float = INF
	for dy: int in range(-9, 10):
		for dx: int in range(-9, 10):
			var cell := from + Vector2i(dx, dy)
			# donde-da-pie: nobody runs out of breath where they can stand.
			var ground: DataEnums.Terrain = body.terrain.terrain_at(cell)
			if not TerrainQuery.is_water(ground) or TerrainQuery.stands_in(ground):
				continue
			var spot := IslandLayout.cell_center(cell)
			var px: float = spot.distance_to(at)
			if px > 2.0 * PlayerBody.TILE_SIZE and px <= 9.0 * PlayerBody.TILE_SIZE and px < best_px:
				best = spot
				best_px = px
	return best


func test_his_stones_rope_and_arm_reach_every_peer() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(YUSNAVY) != null, TIMEOUT_S), "the client sees Yusnavy on island 2")
	var standing := NpcKeeper.of(host).body_of(YUSNAVY)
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
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(YUSNAVY) != null, TIMEOUT_S), "his body reaches the client")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"yusnavy_join_1"), TIMEOUT_S), "the talker hears him")
	var yus_host := host_keeper.body_of(YUSNAVY)
	var on_client := client_keeper.body_of(YUSNAVY)
	var block: CompanionData = host_keeper.members[YUSNAVY].npc.companion
	# A crab goes for the client's player: the host stones it, and the client sees the call.
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := host.spawn_creature(data, yus_host.position + Vector2(3.0 * PlayerBody.TILE_SIZE, 0.0))
	crab.set_physics_process(false)
	crab.brain.chase_target = on_host
	assert_true(await wait_until(func() -> bool: return crab.health_left < float(data.health), TIMEOUT_S), "stoned on the host")
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call).begins_with("yusnavy_stone_"), TIMEOUT_S), "the client sees him call it")
	crab.brain.chase_target = null
	# The client's player runs out of breath in the water near him: the host hauls it ashore.
	var own := client.body(client_id)
	var water: Vector2 = _water_near(on_host, yus_host.global_position)
	assert_ne(water, yus_host.global_position, "water within his rope")
	host_keeper.members[YUSNAVY].rope_wait_s = 0.0
	on_host.global_position = water
	on_host.meters.energy = 0.0
	assert_true(await wait_until(func() -> bool: return not TerrainQuery.is_water(on_host.terrain.terrain_at(on_host.cell())), TIMEOUT_S), "hauled ashore on the host")
	on_host.meters.energy = 100.0
	var ashore: Vector2 = on_host.global_position
	assert_true(await wait_until(func() -> bool: return own.global_position.distance_to(ashore) < 1.5 * PlayerBody.TILE_SIZE, TIMEOUT_S), "and the client's own body follows")
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call).begins_with("yusnavy_rope_"), TIMEOUT_S), "the client hears him shout")
	# His sore arm, set on the host, reaches the client's badge.
	var member: CompanionKeeper.Member = host_keeper.members[YUSNAVY]
	member.state.statuses.append(&"brazo")
	yus_host.show_state(member.state)
	assert_true(await wait_until(func() -> bool: return Array(on_client.statuses).has("brazo"), TIMEOUT_S), "the client has the status")
	assert_eq(CompanionNeed.of(CompanionState.of_node(on_client), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.REST, "the client's badge asks for a night")
	# A joiner gets his body and his record.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).body_of(YUSNAVY) != null, TIMEOUT_S), "a joiner sees him")
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late).has_joined(YUSNAVY), TIMEOUT_S), "and knows he is with the party")
	assert_null(NpcKeeper.of(late).body_of(YUSNAVY), "with no standing figure")
