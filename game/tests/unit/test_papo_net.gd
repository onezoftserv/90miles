extends GutTest
## papo with a host and clients over ENet on localhost (NetHarness): Papo's standing figure is on
## every peer; a client's player talks him into the party on the host, his figure goes everywhere
## and his body appears on every peer at the same path; the host walks him and steps his meters,
## and every client sees where he stands and his flask (his badge, the prompt, his skill's factor)
## without ever moving him; a player who joins later gets his body and his record.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_papo_net"
const COAST: StringName = &"coast_cay"
const PAPO: StringName = &"papo"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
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


func _on_copy(session: CoopSession) -> bool:
	var travel := _travel(session)
	return travel.island != null and travel.island.layout.id == COPY_ID


func test_his_body_and_state_reach_every_client_and_a_joiner() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _travel(client).island != null and _travel(client).island.layout.id == COAST, TIMEOUT_S), "both on the coast cay")
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return _on_copy(client) and NpcKeeper.of(client).body_of(PAPO) != null, TIMEOUT_S), "the client sees Papo by the wreck")
	var standing := NpcKeeper.of(host).body_of(PAPO)
	assert_not_null(standing)
	if standing == null:
		return
	assert_eq(NpcKeeper.of(client).body_of(PAPO).position, standing.position, "on the same spot")
	# The client's player talks; the host decides, and he joins the party.
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	PeopleRig.say_yes(on_host, standing)
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(PAPO) != null, TIMEOUT_S), "his body reaches the client")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"papo_join_1"), TIMEOUT_S), "only the talker hears him")
	assert_true(NpcKeeper.of(host).last_heard.is_empty(), "not the host's player")
	assert_true(host_keeper.has_joined(PAPO))
	assert_true(client_keeper.has_joined(PAPO), "the client knows he joined")
	assert_null(NpcKeeper.of(client).body_of(PAPO), "his standing figure is gone on the client")
	var papo_host := host_keeper.body_of(PAPO)
	var papo_client := client_keeper.body_of(PAPO)
	assert_eq(papo_client.name, papo_host.name, "at the same path")
	# The host walks him; the client sees where he goes and never moves him itself.
	var member: CompanionKeeper.Member = host_keeper.members[PAPO]
	var yuni: PlayerBody = host.body(1)
	var cells: Array[Vector2i] = NpcPlacement.free_cells(_travel(host).island.built)
	for cell: Vector2i in cells:
		if IslandLayout.cell_center(cell).distance_to(papo_host.global_position) > 8.0 * PlayerBody.TILE_SIZE:
			yuni.global_position = IslandLayout.cell_center(cell)
			on_host.global_position = yuni.global_position
			break
	var from: Vector2 = papo_host.global_position
	assert_true(await wait_until(func() -> bool: return papo_host.global_position.distance_to(from) > 2.0 * PlayerBody.TILE_SIZE, TIMEOUT_S), "the host walks him")
	assert_true(await wait_until(func() -> bool: return papo_client.global_position.distance_to(papo_host.global_position) < PlayerBody.TILE_SIZE, TIMEOUT_S), "the client sees him where the host has him")
	# His flask runs dry on the host; the client's badge and prompt follow.
	member.flask = 0.0
	member.state.thirst = 90.0
	assert_true(await wait_until(func() -> bool: return CompanionState.of_node(papo_client).flask_empty(), TIMEOUT_S), "the client hears the flask is dry")
	assert_eq(CompanionNeed.of(CompanionState.of_node(papo_client), member.npc.companion, CompanionBadgeTuning.new()), CompanionNeed.Kind.FLASK)
	var own := client.body(client_id)
	own.inventory.add(&"rain_cup", 1)
	for index: int in own.inventory.slots.size():
		if own.inventory.slots[index].item_id == &"rain_cup":
			own.held_slot = index
	assert_eq(client_keeper.prompt_for(papo_client, own, "es"), "Llenarle el pomo a Papo", "the client's prompt offers the flask")
	# His skill reads the synced body on both peers.
	var mend := GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData
	papo_host.global_position = yuni.global_position
	await wait_until(func() -> bool: return papo_client.global_position.distance_to(own.global_position) < 4.0 * PlayerBody.TILE_SIZE or papo_client.global_position.distance_to(yuni.global_position) < 2.0, TIMEOUT_S)
	assert_eq(CompanionSkill.work_factor_at(yuni, mend), 2.0, "beside the host's player")
	# A joiner gets his body and his record.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).body_of(PAPO) != null, TIMEOUT_S), "a joiner sees him")
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late).has_joined(PAPO), TIMEOUT_S), "and knows he is with the party")
	assert_null(NpcKeeper.of(late).body_of(PAPO), "with no standing figure")
	assert_true(await wait_until(func() -> bool: return CompanionState.of_node(CompanionKeeper.of(late).body_of(PAPO)).flask_empty(), TIMEOUT_S), "and his dry flask")
