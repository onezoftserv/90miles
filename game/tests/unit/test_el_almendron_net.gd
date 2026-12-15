extends GutTest
## el-almendron over ENet on localhost (NetHarness): the car's care (shaft freed, the units of each
## step fitted, gone) is the host's and reaches every client through IslandRoutes, a joiner included,
## so every peer's prompt names the same step; the parts are laid by the host only; and a client's
## start takes everyone beside the car (the whole party), sets the run's flag on the host only, and
## the car is gone on every screen.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 5.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var started: Array = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	started.clear()


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_almendron_net"
	copy.route_ids = [&"raft", &"almendron"] as Array[StringName]
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = copy
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)


func _car(session: CoopSession) -> RouteSighting:
	return session.get_node_or_null(RouteSighting.node_name(&"almendron")) as RouteSighting


func _routes(session: CoopSession) -> IslandRoutes:
	return session.get_node("Routes") as IslandRoutes


func _host() -> CoopSession:
	var host := net.add_host(_setup)
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	return host


# The host frees the shaft and fits `units` units of the car's care, with its own hands (fed in
# halves so the bag's weight limit never stops it).
func _tend(host: CoopSession, units: int) -> void:
	var car := _car(host)
	var me := host.body(1)
	me.global_position = car.global_position
	car.interacted.emit(me)
	var route := car.route
	for i: int in units:
		for item_id: StringName in route.care_items_at(car.fed):
			if me.inventory.count_id(item_id) == 0:
				me.inventory.add(item_id, 1)
			break
		car.interacted.emit(me)


func test_the_care_and_its_step_reach_every_client_and_a_joiner() -> void:
	var host := _host()
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var on_client := _car(client)
	assert_not_null(on_client, "every peer places the car")
	if on_client == null:
		return
	assert_eq(on_client.position, _car(host).position, "at the same cell")
	assert_eq(on_client.stage(), RouteSighting.Stage.FREE)
	_tend(host, 9)
	assert_eq(_car(host).fed, 9)
	assert_true(await wait_until(func() -> bool: return on_client.fed == 9, TIMEOUT_S), "the client hears the units")
	assert_true(on_client.freed)
	assert_eq(on_client.prompt_id, &"deck_almendron", "the client's prompt names the step under way")
	var late := await net.join(_setup)
	assert_true(await net.settle())
	var on_late := _car(late)
	assert_true(await wait_until(func() -> bool: return on_late.fed == 9 and on_late.freed, TIMEOUT_S), "a joiner hears the care")
	assert_eq(on_late.prompt_id, &"deck_almendron")
	assert_false(_routes(host).start_for(net.peer_id(client), &"almendron"), "no deck, no propeller, no fuel")
	assert_true(RouteFinds.furnish(client, islands[1].built, islands[1].layout, 1, _routes(client).offered).is_empty(), "a client lays no parts")


func test_a_client_starts_it_with_everyone_beside_and_it_is_gone_for_all() -> void:
	var host := _host()
	var client := await net.join(_setup)
	var other := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var car := _car(host)
	_tend(host, car.route.care_units())
	var client_id: int = net.peer_id(client)
	var other_id: int = net.peer_id(other)
	host.body(client_id).global_position = car.global_position
	host.body(1).global_position = car.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	host.body(other_id).global_position = car.global_position + Vector2(2.0 * PlayerBody.TILE_SIZE, 0.0)
	_routes(host).discover_check()
	assert_true(await wait_until(func() -> bool: return _car(client).stage() == RouteSighting.Stage.RIDE, TIMEOUT_S))
	client.start_route(&"almendron")
	assert_true(await wait_until(func() -> bool: return started.size() == 1, TIMEOUT_S))
	assert_eq(started[0][0], &"almendron")
	assert_eq((started[0][1] as Array).size(), 3, "the whole party")
	assert_true(host.run_record.has_flag(&"almendron_a_bordo"), "the host's run remembers the car")
	# la-botija: the client who started it holds the emptied jug, the others none.
	assert_eq(host.body(client_id).inventory.count_id(&"botija"), 1, "the starter holds a botija")
	assert_eq(host.body(1).inventory.count_id(&"botija"), 0, "the host none")
	assert_eq(host.body(other_id).inventory.count_id(&"botija"), 0, "the other client none")
	assert_true(await wait_until(func() -> bool: return _car(other).stage() == RouteSighting.Stage.GONE, TIMEOUT_S), "gone on every screen")
