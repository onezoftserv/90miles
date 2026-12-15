extends GutTest
## la-leccion with a host and a client over ENet on localhost (NetHarness), on a two-island journey
## whose last island is the lighthouse key (restored after each test; never a pinned seed). At night
## the client's player is asked on the host: the sky is offered to the client alone, before her ask's
## lines. Its picks are asks: a star no sky holds, a pick out of her reach and a second pick change
## nothing; Polaris counts its first find on the host, her charts go into its bag and her answer plays
## on the client alone; the host's own player cannot answer for it. The host's player then finds
## Polaris in front of her and hears that their people already hold the charts: no second set. With
## the charts the client's player counts two finds more two hours apart, saying each on its own peer,
## and the third lifts Navegación two levels, made its own, on the host and in the client's copy.
## (The harness turns the island's creatures off.)

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const CARIDAD: StringName = &"caridad"
const CHAIN: StringName = &"lighthouse_caridad"
const CHARTS: StringName = &"cartas_de_caridad"
const RUN_SEED: int = 3
const TIMEOUT_S: float = 8.0
const LAND_S: float = 20.0
const NIGHT_9PM: float = 450.0
const ASK: Array[StringName] = [&"caridad_leccion_ask_1", &"caridad_leccion_ask_2"]
const FOUND_1: Array[StringName] = [&"caridad_leccion_found_1", &"caridad_leccion_found_1_charts"]
const FOUND_SHARED: Array[StringName] = [&"caridad_leccion_found_1_shared"]

var net: NetHarness
var tuning: LeccionTuning = LeccionTuning.standard()


# el-faro-apagado: these cases need Caridad's lighthouse, so the lighthouse key is pinned to its
# standard variant for the whole file (a run seed's own draw may give the dark lighthouse, which has no Caridad).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	Journey.use(null)
	WeatherManager.stop()
	get_tree().paused = false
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


func _on_island(session: CoopSession, index: int) -> bool:
	var travel := _travel(session)
	return travel.island != null and travel.history.current_index() == index


static func _at(seconds: float) -> void:
	var sky := WeatherManager.sky
	sky.clock.set_time(seconds, sky.clock.day)
	sky.advance(0.0)


func _charts_slot(body: PlayerBody) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == CHARTS:
			return index
	return -1


func test_a_client_learns_on_the_host_and_her_charts_carry_the_lesson() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = RUN_SEED
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(CHAIN)
	assert_true(await wait_until(func() -> bool: return _on_island(host, 2) and _on_island(client, 2), LAND_S), "both on the lighthouse key")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(CARIDAD) != null, TIMEOUT_S), "the client sees Caridad")
	var keeper := NpcKeeper.of(host)
	var client_keeper := NpcKeeper.of(client)
	var leccion := keeper.leccion
	var client_leccion := client_keeper.leccion
	var standing := keeper.body_of(CARIDAD)
	if standing == null:
		fail_test("Caridad on the host")
		return
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	var host_player: PlayerBody = host.body(1)
	var near: Vector2 = standing.global_position + Vector2(8.0, 0.0)
	_at(NIGHT_9PM)
	# The client's player meets her, then is asked: the sky reaches the client alone.
	on_host.global_position = near
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return not client_keeper.last_heard.is_empty(), TIMEOUT_S), "the client's player meets her")
	client_keeper.last_heard = []
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard.slice(-2) == ASK, TIMEOUT_S), "her ask on the client")
	assert_false(client_leccion.offered.is_empty(), "the client holds the sky she opened")
	assert_eq(int(client_leccion.offered.get("mode", -1)), LeccionTuning.SkyMode.GUIDED)
	assert_true(leccion.offered.is_empty(), "the host's own peer was offered nothing")
	assert_true(keeper.last_heard.is_empty(), "nor did its player hear her")
	var field: int = int(client_leccion.offered["field"])
	assert_true(PolarisSky.make(tuning, field, int(client_leccion.offered["view"])).has_star(tuning.pole_star), "a sky the client can draw")
	# Picks that are not taken.
	assert_false(leccion.decide(1, tuning.pole_star), "the host's player cannot answer for it")
	client_leccion.send_pick(&"sirius")
	on_host.global_position = standing.global_position + Vector2(5.0 * IslandLayout.TILE, 0.0)
	client_leccion.send_pick(tuning.pole_star)
	await wait_process_frames(10)
	assert_eq(leccion.finds_of(on_host), 0, "an unknown star and a pick out of her reach count nothing")
	# Polaris, in her reach: the first find, her charts and her answer on the client alone.
	on_host.global_position = near
	client_keeper.last_heard = []
	client_leccion.send_pick(tuning.pole_star)
	assert_true(await wait_until(func() -> bool: return leccion.finds_of(on_host) == 1, TIMEOUT_S), "the host counts the find")
	assert_eq(on_host.inventory.count_id(CHARTS), 1, "her charts in the client's player's bag")
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard == FOUND_1, TIMEOUT_S), "her answer on the client")
	assert_true(keeper.last_heard.is_empty(), "not on the host")
	client_leccion.send_pick(tuning.pole_star)
	await wait_process_frames(10)
	assert_eq(leccion.finds_of(on_host), 1, "a second pick changes nothing")
	# The host's player finds it in front of her: one set of charts a run.
	keeper.last_heard = []
	host_player.global_position = near + Vector2(0.0, 8.0)
	standing.interactable.use(host_player)
	standing.interactable.use(host_player)
	assert_eq(keeper.last_heard.slice(-2), ASK, "the host's player is asked too")
	keeper.last_heard = []
	assert_true(leccion.decide(1, tuning.pole_star))
	assert_eq(keeper.last_heard, FOUND_SHARED, "their people already hold her charts")
	assert_eq(host_player.inventory.count_id(CHARTS), 0, "no second set")
	assert_eq(leccion.finds_of(host_player), 1)
	# With her charts the client's player goes on: two finds more, each said on its own peer.
	var said: Array[StringName] = []
	client_leccion.line_said.connect(func(moment: StringName) -> void: said.append(moment))
	var host_said: Array[StringName] = []
	leccion.line_said.connect(func(moment: StringName) -> void: host_said.append(moment))
	var copy := Practica.of(net.own_body(client))
	var nav_before: int = Practica.of(on_host).level(DataEnums.Skill.NAVIGATION)
	for find: int in [2, 3]:
		var found_at: float = WeatherManager.sky.clock.time_of_day_s
		_at(found_at + 2.0 * DayClock.HOUR_S + 1.0)
		var slot: int = _charts_slot(on_host)
		assert_gte(slot, 0, "the charts in its bag")
		if slot < 0:
			return
		client_leccion.offered = {}
		client.request_use.rpc_id(CoopSession.HOST_ID, slot, 0, 0)
		assert_true(await wait_until(func() -> bool: return not client_leccion.offered.is_empty(), TIMEOUT_S), "the charts' sky reaches the client")
		assert_eq(int(client_leccion.offered["mode"]), LeccionTuning.SkyMode.CHARTS)
		client_leccion.send_pick(tuning.pole_star)
		assert_true(await wait_until(func() -> bool: return leccion.finds_of(on_host) == find, TIMEOUT_S), "find %d" % find)
		assert_true(await wait_until(func() -> bool: return said.size() == find - 1, TIMEOUT_S), "said on the client")
		assert_eq(said.back(), StringName("found_%d" % find))
	assert_true(host_said.is_empty(), "nothing said on the host's peer")
	assert_eq(leccion.finds_of(host_player), 1, "the host's player still has one")
	assert_eq(Practica.of(on_host).level(DataEnums.Skill.NAVIGATION), nav_before + 2, "two levels on the host")
	assert_true(Practica.of(on_host).is_own(DataEnums.Skill.NAVIGATION))
	assert_true(await wait_until(func() -> bool: return copy.level(DataEnums.Skill.NAVIGATION) == nav_before + 2, TIMEOUT_S), "and in the client's copy")
	assert_true(copy.is_own(DataEnums.Skill.NAVIGATION), "their own there too")
