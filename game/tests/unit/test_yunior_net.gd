extends GutTest
## yunior with a host and a client over ENet on localhost (NetHarness): the client's prompt over his
## standing figure offers the cooked fish its player holds; the host, checking the bag it keeps for
## that player, takes the fish and he joins with the client's player as his feeder; his body reaches
## the client; he walks after the client's player though the host's stands nearer; a reef shark near
## him costs both players 10 morale, and the client hears him shout. A test copy of the sandbar
## stands in for his island (his rule is opened for it in the catalog's cache: any ground, island 2,
## always).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_yunior_net"
const YUNIOR: StringName = &"yunior"
const TIMEOUT_S: float = 6.0
const TILE: float = 16.0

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
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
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


func _hold(player: PlayerBody, id: StringName) -> void:
	player.inventory.add(id, 1)
	for index: int in player.inventory.slots.size():
		if player.inventory.slots[index].item_id == id:
			player.held_slot = index
			return


func test_the_client_feeds_him_and_he_follows_the_client() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(YUNIOR) != null, TIMEOUT_S), "the client sees him on island 2")
	var standing := NpcKeeper.of(host).body_of(YUNIOR)
	assert_not_null(standing)
	if standing == null:
		return
	var client_id: int = net.peer_id(client)
	var own := client.body(client_id)
	var on_host: PlayerBody = host.body(client_id)
	# The client's player holds a cooked fish: the client's prompt offers it.
	_hold(own, &"fish_cooked")
	assert_eq(NpcKeeper.of(client).prompt_for(YUNIOR, own, "es"), "Darle de comer a Yunior", "the client's prompt")
	# The host checks the bag it keeps for that player and takes the fish; he joins.
	_hold(on_host, &"fish_cooked")
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_eq(on_host.inventory.count_id(&"fish_cooked"), 0, "the host took the fish")
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(YUNIOR) != null, TIMEOUT_S), "his body reaches the client")
	var yunior := host_keeper.body_of(YUNIOR)
	var member: CompanionKeeper.Member = host_keeper.members[YUNIOR]
	assert_eq(member.feeder, on_host, "the client's player fed him first")
	assert_almost_eq(CompanionState.of_node(client_keeper.body_of(YUNIOR)).hunger, 50.0, 0.5, "the client reads his meal")
	# The host's player stands beside him, the client's some tiles off: he walks after the client's.
	var mine := host.body(1)
	var start: Vector2i = CreatureNav.cell_of(yunior.global_position)
	var near: Vector2i = NpcPlacement.NO_CELL
	var far: Vector2i = NpcPlacement.NO_CELL
	var travel := _travel(host)
	for cell: Vector2i in NpcPlacement.free_cells(travel.island.built):
		var gap: float = Vector2(cell - start).length()
		if near == NpcPlacement.NO_CELL and gap >= 1.0 and gap <= 2.0:
			near = cell
		if far == NpcPlacement.NO_CELL and gap >= 6.0 and gap <= 9.0:
			far = cell
	assert_ne(near, NpcPlacement.NO_CELL)
	assert_ne(far, NpcPlacement.NO_CELL)
	mine.global_position = IslandLayout.cell_center(near)
	on_host.global_position = IslandLayout.cell_center(far)
	var before: float = yunior.global_position.distance_to(on_host.global_position)
	for step: int in 40:
		host_keeper._physics_process(0.1)
	assert_lt(yunior.global_position.distance_to(on_host.global_position), before - TILE, "he walks after the client's player")
	# A reef shark near him: both players lose 10 and the client hears him shout.
	mine.meters.morale = 80.0
	on_host.meters.morale = 80.0
	var shark := host.spawn_creature(GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData, yunior.global_position + Vector2(4.0 * TILE, 0.0))
	assert_not_null(shark)
	shark.process_mode = Node.PROCESS_MODE_DISABLED
	shark.global_position = yunior.global_position + Vector2(4.0 * TILE, 0.0)
	host_keeper._physics_process(0.01)
	assert_almost_eq(mine.meters.morale, 70.0, 0.05, "the host's player loses 10")
	assert_almost_eq(on_host.meters.morale, 70.0, 0.05, "and the client's")
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call).begins_with("yunior_shark_panic"), TIMEOUT_S), "the client hears him shout")
