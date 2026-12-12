extends GutTest
## wreck-repair over ENet on localhost (NetHarness): the launch's care (bailed, the units of each
## step given, gone) is the host's and reaches every client through IslandRoutes (a node every peer
## has), a joiner included, so every peer's prompt names the same step; the parts are laid by the
## host only; and a client's launch takes everyone beside the wreck, which is then gone for all.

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
	copy.id = &"test_sandbar_wreck_net"
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = copy
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)


func _wreck(session: CoopSession) -> RouteSighting:
	return session.get_node_or_null(RouteSighting.node_name(&"wreck_repair")) as RouteSighting


func _routes(session: CoopSession) -> IslandRoutes:
	return session.get_node("Routes") as IslandRoutes


func _host() -> CoopSession:
	var host := net.add_host(_setup)
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	return host


# The host bails the launch and gives `units` units of its care, with its own hands.
func _tend(host: CoopSession, units: int) -> void:
	var wreck := _wreck(host)
	var me := host.body(1)
	me.global_position = wreck.global_position
	wreck.interacted.emit(me)
	me.inventory.add(&"nails", 4)
	me.inventory.add(&"resin", 2)
	me.inventory.add(&"bidon", 1)
	for i: int in units:
		wreck.interacted.emit(me)


func test_the_care_and_its_step_reach_every_client_and_a_joiner() -> void:
	var host := _host()
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var on_client := _wreck(client)
	assert_not_null(on_client, "every peer places the wreck")
	if on_client == null:
		return
	assert_eq(on_client.position, _wreck(host).position, "at the same cell")
	assert_eq(on_client.stage(), RouteSighting.Stage.FREE)
	_tend(host, 5)
	assert_true(await wait_until(func() -> bool: return on_client.fed == 5, TIMEOUT_S), "the client hears the units")
	assert_true(on_client.freed)
	assert_eq(on_client.prompt_id, &"caulk_wreck_repair", "the client's prompt names the step under way")
	var late := await net.join(_setup)
	assert_true(await net.settle())
	var on_late := _wreck(late)
	assert_true(await wait_until(func() -> bool: return on_late.fed == 5 and on_late.freed, TIMEOUT_S), "a joiner hears the care")
	assert_eq(on_late.prompt_id, &"caulk_wreck_repair")
	assert_false(_routes(host).start_for(net.peer_id(client), &"wreck_repair"), "still leaking")
	assert_true(RouteFinds.furnish(client, islands[1].built, islands[1].layout, 1, _routes(client).offered).is_empty(), "a client lays no parts")


func test_a_client_sails_it_with_everyone_beside_and_it_is_gone_for_all() -> void:
	var host := _host()
	var client := await net.join(_setup)
	var other := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_tend(host, 7)
	var wreck := _wreck(host)
	var client_id: int = net.peer_id(client)
	var other_id: int = net.peer_id(other)
	host.body(client_id).global_position = wreck.global_position
	host.body(1).global_position = wreck.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	host.body(other_id).global_position = wreck.global_position + Vector2(2.0 * PlayerBody.TILE_SIZE, 0.0)
	_routes(host).discover_check()
	assert_true(await wait_until(func() -> bool: return _wreck(client).stage() == RouteSighting.Stage.RIDE, TIMEOUT_S))
	client.start_route(&"wreck_repair")
	assert_true(await wait_until(func() -> bool: return started.size() == 1, TIMEOUT_S))
	assert_eq(started[0][0], &"wreck_repair")
	assert_eq((started[0][1] as Array).size(), 3, "everyone beside it")
	assert_true(await wait_until(func() -> bool: return _wreck(other).stage() == RouteSighting.Stage.GONE, TIMEOUT_S), "gone on every screen")
