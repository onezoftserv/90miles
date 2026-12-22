extends GutTest
## alfredo with a host and a client over ENet on localhost (NetHarness): his standing figure is on
## both peers; the client's player talks him into the party on the host and his body reaches the
## client with his pills; the client's player hands him a bottle through the host and the client sees
## the count; beside him an unknown plant in the client's player's bag is named for the party by
## the host and the client's own item card knows it; a dawn with no pill on the host reaches the
## client as his call and his badge. A test copy
## of the sandbar stands in for his reef cay as island 2 (his rule is opened for it in the cache).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_alfredo_net"
const ALFREDO: StringName = &"alfredo"
const PILLS: StringName = &"pastillas_vencidas"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", ALFREDO) as NpcData).duplicate(true) as NpcData
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	rule.chain_ids = [] as Array[StringName]
	rule.stand_terrains = [] as Array[DataEnums.Terrain]
	rule.min_island = 2
	rule.max_island = 2
	rule.chance = 1.0
	GameState.content._cache["npcs/%s" % ALFREDO] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % ALFREDO)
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


# A run seed whose lot (with his rule opened) stands him on island 2.
func _seed() -> int:
	for run_seed: int in range(1, 100):
		if CompanionLot.plan_for(run_seed, GameState.content).get(ALFREDO, -1) == 2:
			return run_seed
	return 0


func test_his_pills_his_plants_and_his_heart_reach_every_peer() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = _seed()
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(ALFREDO) != null, TIMEOUT_S), "the client sees the doctor on island 2")
	var standing := NpcKeeper.of(host).body_of(ALFREDO)
	assert_not_null(standing)
	if standing == null:
		return
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	PeopleRig.say_yes(on_host, standing)
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(ALFREDO) != null, TIMEOUT_S), "his body reaches the client")
	var on_client := client_keeper.body_of(ALFREDO)
	var alfredo_host := host_keeper.body_of(ALFREDO)
	assert_true(await wait_until(func() -> bool: return on_client.doses == 3, TIMEOUT_S), "with three pills, on the client too")
	# The client's player hands him a bottle: the host decides, every peer sees the count.
	on_host.inventory.add(PILLS, 1)
	for index: int in on_host.inventory.slots.size():
		if on_host.inventory.slots[index].item_id == PILLS:
			on_host.held_slot = index
	alfredo_host.global_position = on_host.global_position + Vector2(8.0, 0.0)
	alfredo_host.interactable.use(on_host)
	assert_eq(host_keeper.members[ALFREDO].state.doses, 4, "taken on the host")
	assert_true(await wait_until(func() -> bool: return on_client.doses == 4, TIMEOUT_S), "and seen on the client")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"alfredo_dose_given_1"), TIMEOUT_S), "the giver hears him")
	# Beside him, an unknown plant in the client's player's bag is named for the party on the host,
	# and the client's own card then knows it. Re-pinned 2026-12-13 (fruta-roja's crossing fix): the
	# identify keeper now lasts across crossings, so after the trip to island 2 the client's card no
	# longer reads every plant as itself (it had no keeper); it reads what the party knows, as the
	# solo test does.
	var own: PlayerBody = client.body(client_id)
	var manzanillo := GameState.content.get_entry(&"items", &"manzanillo") as ItemData
	var tuning := load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	alfredo_host.global_position = on_host.global_position + Vector2(8.0, 0.0)
	on_host.inventory.add(&"manzanillo", 1)
	own.inventory.add(&"manzanillo", 1)
	assert_true(await wait_until(func() -> bool: return IdentifyKeeper.of(host).knows(&"manzanillo"), TIMEOUT_S), "the host names it beside him")
	assert_true(await wait_until(func() -> bool:
		return ItemCardText.build(manzanillo, null, own, tuning, HudText.load_default()).text().contains("manzanita de la muerte"), TIMEOUT_S), "the client reads the plant beside him")
	# A dawn with no pill: the host decides, the client hears it and its badge asks for pills.
	host_keeper.members[ALFREDO].state.doses = 0
	host_keeper._night_turned(true)
	host_keeper._night_turned(false)
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call).begins_with("alfredo_no_pill_"), TIMEOUT_S), "the client hears his heart")
	var badges := CompanionBadges.new()
	add_child_autofree(badges)
	badges.bind(client)
	assert_true(await wait_until(func() -> bool:
		badges.refresh()
		return badges.badge_count() > 0 and badges.badge(0).need == "Sin pastillas", TIMEOUT_S), "the client's badge asks for pills")
	assert_true(await wait_until(func() -> bool: return on_client.health <= 81.0, TIMEOUT_S), "and shows the health it cost")
