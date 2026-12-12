extends GutTest
## el-nido over ENet on localhost (NetHarness): Vieja's nest lies at the same cell on every peer; the
## host's dig lays the eggs (an ordinary pick-up every client sees), and the dig reaches every client
## and a joiner through IslandRoutes (a node every peer has): the nest shows dug and Vieja refuses
## everyone, so a client's ride is refused by the host too.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 5.0

var net: NetHarness
var islands: Array[SandbarIsland] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


# The first nest seed whose roll gives the nest.
static func _nest_seed() -> int:
	var route := GameState.content.get_entry(&"routes", &"turtle") as RouteData
	for value: int in 200:
		if IslandRoutes.nest_rolls(route, value):
			return value
	return -1


func _setup(session: CoopSession) -> void:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_nest_net"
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
	# Every peer lays the nest as an island whose roll gives it does.
	_routes(session).place_nests(island.built, _nest_seed())


func _routes(session: CoopSession) -> IslandRoutes:
	return session.get_node("Routes") as IslandRoutes


func _nest(session: CoopSession) -> TurtleNest:
	return session.get_node_or_null(TurtleNest.node_name(&"turtle")) as TurtleNest


func _vieja(session: CoopSession) -> RouteSighting:
	return session.get_node_or_null(RouteSighting.node_name(&"turtle")) as RouteSighting


func _eggs(session: CoopSession) -> int:
	var total: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"turtle_eggs" and not item.is_queued_for_deletion():
			total += item.count
	return total


func test_the_dig_reaches_every_client_and_a_joiner_and_she_refuses_them() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var mine := _nest(host)
	var theirs := _nest(client)
	assert_not_null(mine)
	assert_not_null(theirs, "every peer lays the nest")
	if mine == null or theirs == null:
		return
	assert_eq(theirs.position, mine.position, "at the same cell")
	assert_false(theirs.dug)
	var digger := host.body(1)
	mine.interacted.emit(digger)
	assert_true(mine.dug)
	assert_true(await wait_until(func() -> bool: return theirs.dug, TIMEOUT_S), "the client sees the hole")
	assert_true(await wait_until(func() -> bool: return _vieja(client).spurned, TIMEOUT_S), "and Vieja refusing")
	assert_true(_routes(client).is_spurned(&"turtle"))
	assert_true(await wait_until(func() -> bool: return _eggs(client) == 4, TIMEOUT_S), "the eggs show as a pick-up")
	assert_eq(_vieja(client).prompt_id_for(client.body(net.peer_id(client))), &"spurned_turtle")
	# Freed and fed by the host, she still takes nobody, whoever asks.
	_routes(host).share_care(&"turtle", true, 3, false)
	var client_id: int = net.peer_id(client)
	host.body(client_id).global_position = _vieja(host).global_position
	_routes(host).discover_check()
	assert_false(_routes(host).start_for(client_id, &"turtle"), "the host refuses the client's ride")
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return _nest(late) != null and _nest(late).dug and _vieja(late).spurned, TIMEOUT_S), "a joiner hears the dig")
	assert_false(_routes(host).has_left(client_id))
