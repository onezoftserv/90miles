extends GutTest
## dayana with a host and a client over ENet on localhost (NetHarness): her standing figure is on
## both peers; the client's player talks her into the party on the host and her body reaches the
## client with her broken ankle (the badge, the slow walk); the client's player holds out aloe and
## a rag, the host splints the ankle and the client sees it cured; her heal reads the synced body
## on the client too, and a joiner gets her body and state. A test copy of the sandbar stands in
## for a reef cay (her rule's chain and range are opened for it in the catalog's cache).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_dayana_net"
const COAST: StringName = &"coast_cay"
const DAYANA: StringName = &"dayana"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", DAYANA) as NpcData).duplicate(true) as NpcData
	npc.spawn_rules[0].chain_ids = [] as Array[StringName]
	npc.spawn_rules[0].chance = 1.0
	npc.spawn_rules[0].min_island = 3
	npc.spawn_rules[0].max_island = 3
	GameState.content._cache["npcs/%s" % DAYANA] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % DAYANA)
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


func _hold(player: PlayerBody, id: StringName) -> void:
	for index: int in player.inventory.slots.size():
		if player.inventory.slots[index].item_id == id:
			player.held_slot = index
			return


func test_her_ankle_and_its_cure_reach_every_peer() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _travel(client).island != null and _travel(client).island.layout.id == COAST, TIMEOUT_S), "both on the coast cay")
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(DAYANA) != null, TIMEOUT_S), "the client sees Dayana on island 3")
	var standing := NpcKeeper.of(host).body_of(DAYANA)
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
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(DAYANA) != null, TIMEOUT_S), "her body reaches the client")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"dayana_join_1"), TIMEOUT_S), "the talker hears her")
	var on_client := client_keeper.body_of(DAYANA)
	var block: CompanionData = host_keeper.members[DAYANA].npc.companion
	assert_eq(CompanionState.of_node(on_client).statuses, [&"tobillo"] as Array[StringName], "the client sees the ankle")
	assert_eq(CompanionNeed.of(CompanionState.of_node(on_client), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.CURE, "and its badge asks for what mends it")
	# The client's player holds out aloe and a rag: the client's prompt offers the splint. The host
	# keeps that player's inventory and sends it with every state, so the cure goes in there and the
	# client waits to see it (items added on the client alone are wiped by the next state).
	on_host.inventory.add(&"aloe", 1)
	on_host.inventory.add(&"cloth", 1)
	var own := client.body(client_id)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"aloe") == 1 and own.inventory.count_id(&"cloth") == 1, TIMEOUT_S), "the client sees the aloe and the rag")
	_hold(own, &"aloe")
	await wait_until(func() -> bool: return on_client.global_position.distance_to(host_keeper.body_of(DAYANA).global_position) < 2.0, TIMEOUT_S)
	assert_eq(client_keeper.prompt_for(on_client, own, "es"), "Entablillarle el tobillo a Dayana", "the client's prompt")
	# The host checks the inventory it keeps for that player and takes the cure.
	_hold(on_host, &"aloe")
	var dayana_host := host_keeper.body_of(DAYANA)
	on_host.global_position = dayana_host.global_position + Vector2(8.0, 0.0)
	dayana_host.interactable.use(on_host)
	assert_eq(on_host.inventory.count_id(&"aloe") + on_host.inventory.count_id(&"cloth"), 0, "the host took both")
	assert_true(host_keeper.members[DAYANA].state.statuses.is_empty())
	assert_true(await wait_until(func() -> bool: return CompanionState.of_node(on_client).statuses.is_empty(), TIMEOUT_S), "the client sees her cured")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"dayana_cured_1"), TIMEOUT_S), "and hears her")
	# Her heal reads the synced body on the client as on the host.
	var host_player: PlayerBody = host.body(1)
	dayana_host.global_position = host_player.global_position
	assert_true(await wait_until(func() -> bool: return on_client.global_position.distance_to(dayana_host.global_position) < 2.0, TIMEOUT_S), "she stands where the host has her")
	assert_eq(CompanionSkill.heal_per_night_at(host_player), 30.0, "beside the host's player")
	assert_eq(CompanionSkill.heal_per_night_at(client.body(1)), 30.0, "the client reads the same")
	# A joiner gets her body and her state.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).body_of(DAYANA) != null, TIMEOUT_S), "a joiner sees her")
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late).has_joined(DAYANA), TIMEOUT_S), "and knows she is with the party")
	assert_true(CompanionState.of_node(CompanionKeeper.of(late).body_of(DAYANA)).statuses.is_empty(), "already splinted")
