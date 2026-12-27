extends GutTest
## turtle-route over ENet on localhost (NetHarness): Vieja's care (freed, fish fed, gone) is the
## host's and reaches every client through IslandRoutes (a node every peer has), a joiner included;
## with three players beside her only two ride, the third keeps the island and its other routes, and
## she is gone for everyone.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 5.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var started: Array = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)
	started.clear()


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_turtle_net"
	copy.route_ids = [&"raft", &"turtle"] as Array[StringName]
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = copy
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)


func _vieja(session: CoopSession) -> RouteSighting:
	return session.get_node_or_null(RouteSighting.node_name(&"turtle")) as RouteSighting


func _routes(session: CoopSession) -> IslandRoutes:
	return session.get_node("Routes") as IslandRoutes


func _host() -> CoopSession:
	var host := net.add_host(_setup)
	_routes(host).route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	return host


# The host frees her and feeds her `fish` fish, with its own hands.
func _tend(host: CoopSession, fish: int) -> void:
	var vieja := _vieja(host)
	var me := host.body(1)
	me.global_position = vieja.global_position
	vieja.interacted.emit(me)
	me.inventory.add(&"fish_raw", fish)
	for i: int in fish:
		vieja.interacted.emit(me)


func test_her_care_reaches_every_client_and_a_joiner() -> void:
	var host := _host()
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var on_client := _vieja(client)
	assert_not_null(on_client, "every peer places her")
	if on_client == null:
		return
	assert_eq(on_client.position, _vieja(host).position, "at the same cell")
	assert_eq(on_client.stage(), RouteSighting.Stage.FREE)
	_tend(host, 2)
	assert_true(await wait_until(func() -> bool: return on_client.fed == 2, TIMEOUT_S), "the client hears the fish")
	assert_true(on_client.freed)
	assert_eq(on_client.stage(), RouteSighting.Stage.FEED)
	var late := await net.join(_setup)
	assert_true(await net.settle())
	var on_late := _vieja(late)
	assert_true(await wait_until(func() -> bool: return on_late.fed == 2 and on_late.freed, TIMEOUT_S), "a joiner hears her care")
	assert_false(_routes(host).start_for(net.peer_id(client), &"turtle"), "still hungry")


func test_three_beside_her_two_ride_and_she_is_gone_for_everyone() -> void:
	var host := _host()
	var client := await net.join(_setup)
	var other := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_tend(host, 3)
	var vieja := _vieja(host)
	var client_id: int = net.peer_id(client)
	var other_id: int = net.peer_id(other)
	host.body(client_id).global_position = vieja.global_position
	host.body(1).global_position = vieja.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	host.body(other_id).global_position = vieja.global_position + Vector2(2.0 * PlayerBody.TILE_SIZE, 0.0)
	_routes(host).discover_check()
	assert_true(await wait_until(func() -> bool: return _vieja(client).stage() == RouteSighting.Stage.RIDE, TIMEOUT_S))
	client.start_route(&"turtle")  # the first press only warns who stays (uno-se-apura)
	client.start_route(&"turtle")
	assert_true(await wait_until(func() -> bool: return started.size() == 1, TIMEOUT_S))
	assert_eq(started[0][0], &"turtle")
	assert_eq(started[0][1], [client_id, 1], "the sender and the nearest: two seats")
	assert_false(_routes(host).has_left(other_id), "the third stays, with the raft still on offer")
	assert_true(_routes(host).offered.any(func(r: RouteData) -> bool: return r.id == &"raft"))
	assert_true(await wait_until(func() -> bool: return _vieja(other).stage() == RouteSighting.Stage.GONE, TIMEOUT_S), "gone on the stayer's screen too")
	assert_false(_routes(host).start_for(other_id, &"turtle"), "she does not come back for the third")
