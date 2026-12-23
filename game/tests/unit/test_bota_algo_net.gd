extends GutTest
## bota-algo over ENet on localhost (NetHarness), a host and one client on the raft: the client asks to throw
## what they hold over the side, the host does it, both screens see it float, and the host's player beside them
## can fish it out.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const NAILS: StringName = &"nails"

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	net = NetHarness.new(self)
	rng.seed = 7
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	(session.get_node("Routes") as IslandRoutes).route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	return session.get_node(path) as Crossing if await wait_until(built, TIMEOUT_S) else null


func test_a_client_throws_a_stack_over_and_both_see_it_float() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	if client == null:
		return
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
		for slot: InventorySlot in host.body(id).inventory.slots:
			slot.clear()
	for id: StringName in site.recipe.inputs:
		host.body(1).inventory.add(id, site.recipe.inputs[id])
	site.deposit(host.body(1))
	site.work(1.0)
	await wait_process_frames(2)
	var peer: int = client.multiplayer.get_unique_id()
	host.body(peer).inventory.add(NAILS, 2)
	assert_true(host.start_route_for(1, &"raft"))
	var on_host: Crossing = await _crossing_on(host)
	var on_client: Crossing = await _crossing_on(client)
	assert_not_null(on_client)
	if on_host == null or on_client == null:
		return
	var mine := client.body(peer)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(NAILS) == 2 and client.has_left(peer) and mine.aboard_of() == on_client, TIMEOUT_S), "the client knows they ride")
	assert_eq(SetDown.check(mine, 0, client.has_left(peer)), SetDown.Reason.OK, "their own screen offers it")
	client.set_down_item(0)
	assert_true(await wait_until(func() -> bool: return on_client.overboard.adrift.size() == 1 and mine.inventory.count_id(NAILS) == 0, TIMEOUT_S), "gone from the bag and afloat on the client")
	assert_eq(on_host.overboard.adrift.size(), 1)
	if on_client.overboard.adrift.size() == 1:
		assert_eq(on_client.overboard.adrift[0]["item"], NAILS)
		assert_eq(on_client.overboard.adrift[0]["count"], 2)
		assert_true(on_client.overboard.adrift[0]["thrown"])
	assert_true(on_host.overboard.take(on_host, int(on_host.overboard.adrift[0]["id"]), 1), "the host's player fishes it out")
	assert_eq(host.body(1).inventory.count_id(NAILS), 2)
