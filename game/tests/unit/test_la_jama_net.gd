extends GutTest
## la-jama with a host and a client over ENet on localhost (NetHarness): El Chino joins through the
## client's player; his hunger, kept on the host, reaches the client's badge through his synced
## body; his hungry call as it crosses the line is heard on the client; the client's prompt offers
## the cooked fish its player holds, and the host, checking the bag it keeps for that player, takes
## the fish and feeds him, which the client sees and hears. A test copy of the sandbar stands in for
## the coast cay (his rule's terrains and chance are opened for it in the catalog's cache).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_la_jama_net"
const CHINO: StringName = &"el_chino"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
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


func _hold(player: PlayerBody, id: StringName) -> void:
	for index: int in player.inventory.slots.size():
		if player.inventory.slots[index].item_id == id:
			player.held_slot = index
			return


func test_his_hunger_and_his_meal_reach_every_peer() -> void:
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
	assert_true(PeopleRig.say_yes(on_host, standing), "he asks, and the client says yes")
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(CHINO) != null, TIMEOUT_S), "his body reaches the client")
	var on_client := client_keeper.body_of(CHINO)
	var chino_host := host_keeper.body_of(CHINO)
	var member: CompanionKeeper.Member = host_keeper.members[CHINO]
	var block: CompanionData = member.npc.companion
	var tuning := load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning
	assert_almost_eq(CompanionState.of_node(on_client).hunger, CompanionState.FULL, 0.1, "full on the client too")
	# His hunger falls through the line on the host: the client hears the call and reads the badge.
	member.state.hunger = tuning.hunger_need_at + 0.02
	host_keeper._physics_process(1.0)
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call).begins_with("el_chino_hungry"), TIMEOUT_S), "the client hears his hungry call")
	assert_true(await wait_until(func() -> bool: return CompanionState.of_node(on_client).hunger <= tuning.hunger_need_at, TIMEOUT_S), "the client's copy is hungry")
	assert_eq(CompanionNeed.of(CompanionState.of_node(on_client), block, tuning), CompanionNeed.Kind.FOOD, "and its badge says so")
	# The client's player holds a cooked fish: the client's prompt offers it.
	var own := client.body(client_id)
	own.inventory.add(&"fish_cooked", 1)
	_hold(own, &"fish_cooked")
	assert_eq(client_keeper.prompt_for(on_client, own, "es"), "Darle de comer a El Chino", "the client's prompt")
	# The host checks the bag it keeps for that player and takes the fish.
	on_host.inventory.add(&"fish_cooked", 1)
	_hold(on_host, &"fish_cooked")
	on_host.global_position = chino_host.global_position + Vector2(8.0, 0.0)
	var before: float = member.state.hunger
	chino_host.interactable.use(on_host)
	assert_eq(on_host.inventory.count_id(&"fish_cooked"), 0, "the host took the fish")
	assert_almost_eq(member.state.hunger, before + 35.0, 0.001, "and he ate it")
	assert_true(await wait_until(func() -> bool: return CompanionState.of_node(on_client).hunger > tuning.hunger_need_at, TIMEOUT_S), "the client sees him fed")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.size() > 0 and String(NpcKeeper.of(client).last_heard[0]).begins_with("el_chino_fed"), TIMEOUT_S), "and the talker hears him")
	# A client's own call does nothing: only the host feeds.
	var hunger_now: float = member.state.hunger
	client_keeper.used(on_client, own)
	assert_eq(member.state.hunger, hunger_now, "the client decides nothing")
