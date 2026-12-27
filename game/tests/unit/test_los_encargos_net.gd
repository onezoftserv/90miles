extends GutTest
## los-encargos with a host and a client over ENet on localhost (NetHarness), on a journey of two
## islands whose second, a test copy of the sandbar, is the last (Yunior's rule is opened for it in
## the catalog's cache: any ground, island 2, always). The client's player feeds him, then carries the
## solar charger: the client's prompt offers it; the host takes it from the bag it keeps for that
## player, both peers know the favour is done, the client hears the done lines and his missed call
## home (the last island), and neither peer's prompt offers the favour again. The client's player then
## holds out the watch: the client's prompt offers the truth, and only the client's player loses 15
## morale.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_los_encargos_net"
const YUNIOR: StringName = &"yunior"
const CHARGER: StringName = &"cargador_solar"
const WATCH: StringName = &"reloj_del_tio"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", YUNIOR) as NpcData).duplicate(true) as NpcData
	# falta-en-la-lista: his rule names his cays, and the copy of the sandbar is none of them.
	npc.spawn_rules[0].chain_ids = [] as Array[StringName]
	npc.spawn_rules[0].layout_ids = [] as Array[StringName]
	npc.spawn_rules[0].stand_terrains = [] as Array[DataEnums.Terrain]
	npc.spawn_rules[0].chance = 1.0
	npc.spawn_rules[0].min_island = 2
	npc.spawn_rules[0].max_island = 2
	GameState.content._cache["npcs/%s" % YUNIOR] = npc
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", COPY_ID] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	Journey.use(null)
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % YUNIOR)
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


# Adds one `id` to `player`'s bag and selects it.
func _hold(player: PlayerBody, id: StringName) -> void:
	player.inventory.add(id, 1)
	for index: int in player.inventory.slots.size():
		if player.inventory.slots[index].item_id == id:
			player.held_slot = index
			return


func test_the_client_hands_over_the_charger_and_tells_him() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(YUNIOR) != null, TIMEOUT_S), "the client sees him on island 2")
	assert_true(_travel(host).on_last_island(), "island 2 is this journey's last")
	var standing := NpcKeeper.of(host).body_of(YUNIOR)
	assert_not_null(standing)
	if standing == null:
		return
	var client_id: int = net.peer_id(client)
	var own := client.body(client_id)
	var on_host: PlayerBody = host.body(client_id)
	var mine := host.body(1)
	# The client's player feeds him: he joins.
	_hold(on_host, &"fish_cooked")
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	PeopleRig.say_yes(on_host, standing)
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(YUNIOR) != null, TIMEOUT_S), "his body reaches the client")
	var yunior := host_keeper.body_of(YUNIOR)
	assert_not_null(yunior)
	if yunior == null:
		return
	host_keeper.members[YUNIOR].state.hunger = 100.0
	# The client's player carries the charger: the client's prompt offers it.
	for player: PlayerBody in [own, on_host]:
		player.held_slot = -1
		player.inventory.add(CHARGER, 1)
	assert_eq(client_keeper.prompt_for(client_keeper.body_of(YUNIOR), own, "es"), "Darle el cargador a Yunior", "the client's prompt")
	# The host takes it from its own copy of that bag.
	on_host.global_position = yunior.global_position + Vector2(8.0, 0.0)
	yunior.interactable.use(on_host)
	assert_eq(on_host.inventory.count_id(CHARGER), 0, "the host took the charger")
	assert_true(host.run_record.has_flag(&"yunior_el_telefono_done"))
	var client_talk := NpcKeeper.of(client).talk_of(YUNIOR)
	assert_true(await wait_until(func() -> bool: return client_talk.quest_done, TIMEOUT_S), "the client knows the favour is done")
	var done_lines: Array[StringName] = [&"yunior_charger_done_1", &"yunior_charger_done_2"]
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard == done_lines, TIMEOUT_S), "the client hears the done lines")
	assert_true(await wait_until(func() -> bool: return client_keeper.last_call == &"yunior_phone_call", TIMEOUT_S), "and his call on the last island")
	assert_eq(host_keeper.last_call, &"yunior_phone_call", "the host shows it too")
	# A second charger: neither peer offers the favour again.
	for player: PlayerBody in [own, on_host]:
		player.inventory.add(CHARGER, 1)
	assert_eq(client_keeper.prompt_for(client_keeper.body_of(YUNIOR), own, "es"), "Hablar con Yunior", "not on the client")
	assert_eq(host_keeper.prompt_for(yunior, on_host, "es"), "Hablar con Yunior", "nor on the host")
	# The client's player holds out the watch: the truth, and only the teller pays.
	mine.meters.morale = 60.0
	on_host.meters.morale = 60.0
	_hold(own, WATCH)
	_hold(on_host, WATCH)
	assert_eq(client_keeper.prompt_for(client_keeper.body_of(YUNIOR), own, "es"), "Darle el reloj del tío a Yunior", "the client's prompt")
	yunior.interactable.use(on_host)
	assert_eq(on_host.inventory.count_id(WATCH), 0, "the watch is his")
	assert_almost_eq(on_host.meters.morale, 45.0, 0.01, "the client's player loses 15")
	assert_almost_eq(mine.meters.morale, 60.0, 0.01, "the host's player loses none")
	assert_true(await wait_until(func() -> bool: return absf(own.meters.morale - 45.0) < 0.5, TIMEOUT_S), "the client reads its player's morale")
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(&"yunior_tio_done"), TIMEOUT_S), "the flag reaches the client")
