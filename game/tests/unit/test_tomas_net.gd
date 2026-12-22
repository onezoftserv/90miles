extends GutTest
## tomas with a host and a client over ENet on localhost (NetHarness): his standing figure is on
## both peers; the client's player talks him into the party on the host, the host marks the island's
## hidden routes and the client hears him name them in its own locale; his ask to stay reaches the
## client's badge; the client's player insists through the host and the morale it costs reaches the
## client; asked again and left by the boat, he stays, and the client's record says STAYED. A test
## copy of the sandbar stands in for his reef cay as island 2 (his rule is opened for it in the cache).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_tomas_net"
const TOMAS: StringName = &"tomas"
const STAY: StringName = &"quedarse"
const TIMEOUT_S: float = 6.0

var net: NetHarness
var shown: Array[String] = []


func before_each() -> void:
	shown.clear()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", TOMAS) as NpcData).duplicate(true) as NpcData
	var rule: NpcSpawnRuleData = npc.spawn_rules[0]
	rule.chain_ids = [] as Array[StringName]
	rule.poi_id = &""
	rule.min_island = 2
	rule.max_island = 2
	rule.chance = 1.0
	GameState.content._cache["npcs/%s" % TOMAS] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % TOMAS)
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
		if CompanionLot.plan_for(run_seed, GameState.content).get(TOMAS, -1) == 2:
			return run_seed
	return 0


func test_his_routes_his_ask_and_his_staying_reach_every_peer() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = _seed()
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	client.call_shown.connect(func(_speaker: Node2D, text: String) -> void: shown.append(text))
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(TOMAS) != null, TIMEOUT_S), "the client sees the old man on island 2")
	var standing := NpcKeeper.of(host).body_of(TOMAS)
	assert_not_null(standing)
	if standing == null:
		return
	var routes := host.get_node(^"Routes") as IslandRoutes
	assert_false(routes.is_discovered(&"binoculars_swim"), "the swim is hidden before him")
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	PeopleRig.say_yes(on_host, standing)
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(TOMAS) != null, TIMEOUT_S), "his body reaches the client")
	assert_true(routes.is_discovered(&"binoculars_swim"), "the host knows the swim now")
	var swim_name: String = (GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData).get_display_name("es")
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call).begins_with("tomas_reveal_"), TIMEOUT_S), "the client hears him")
	assert_true(await wait_until(func() -> bool:
		for text: String in shown:
			if text.contains(swim_name):
				return true
		return false, TIMEOUT_S), "naming the swim")
	# His ask to stay (as on the last island) reaches the client's badge.
	var member: CompanionKeeper.Member = host_keeper.members[TOMAS]
	var tomas_host := host_keeper.body_of(TOMAS)
	member.state.statuses.append(STAY)
	tomas_host.show_state(member.state)
	var badges := CompanionBadges.new()
	add_child_autofree(badges)
	badges.bind(client)
	assert_true(await wait_until(func() -> bool:
		badges.refresh()
		return badges.badge_count() > 0 and badges.badge(0).need == "Se quiere quedar", TIMEOUT_S), "the client's badge: he wants to stay")
	# The client's player insists: the host decides, the morale it costs reaches the client.
	var own: PlayerBody = client.body(client_id)
	var morale: float = on_host.meters.morale
	tomas_host.global_position = on_host.global_position + Vector2(8.0, 0.0)
	tomas_host.interactable.use(on_host)
	assert_false(member.state.statuses.has(STAY), "insisted, on the host")
	assert_almost_eq(on_host.meters.morale, morale - 20.0, 0.5)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).last_heard.has(&"tomas_insisted_1"), TIMEOUT_S), "the insister hears him")
	assert_true(await wait_until(func() -> bool: return own.meters.morale <= morale - 19.0, TIMEOUT_S), "the client sees the cost")
	# Asked again and left by the boat: he stays, on every peer's record.
	member.state.statuses.append(STAY)
	tomas_host.show_state(member.state)
	var riders: Array[PlayerBody] = [host.body(1), on_host]
	tomas_host.global_position = on_host.global_position + Vector2(8.0, 0.0)
	host_keeper.board(GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData, on_host.global_position, riders)
	assert_eq(host_keeper.fates()[TOMAS], EndingRoleData.NpcEndState.STAYED, "he stayed, on the host")
	assert_true(await wait_until(func() -> bool: return client_keeper.fates().get(TOMAS, -1) == EndingRoleData.NpcEndState.STAYED, TIMEOUT_S), "and on the client")
	assert_true(await wait_until(func() -> bool: return String(client_keeper.last_call) == "tomas_stay_wave_1", TIMEOUT_S), "waving them off")
