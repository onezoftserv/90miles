extends GutTest
## la-red-fantasma over ENet on localhost (NetHarness): a host on a generated reef that holds Vieja's
## ghost net, and a client that builds the island from the host's canonical text (the path of a
## client whose own hash differed), put her on the same water cell beside the net and stand the net
## on the same cell. Nothing new is sent: the start travels inside the island text.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TURTLE: StringName = &"turtle"
const NET: StringName = &"red_fantasma"
## Run seeds searched for a first reef (island 3, the shipped chain) that offers the turtle with her net.
const SEARCH_SEEDS: int = 40

var net: NetHarness
var islands: Array[SandbarIsland] = []
var reef: GeneratedIsland = null


func before_all() -> void:
	for value: int in range(1, SEARCH_SEEDS + 1):
		var found: GeneratedIsland = ReefSamples.island(value)
		if found.layout.route_starts.has(TURTLE):
			reef = found
			return


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)


func after_each() -> void:
	net.teardown()
	for built: SandbarIsland in islands:
		built.free()
	islands.clear()


# Each peer furnishes its own island scene from `layout`, as the level does (creatures off).
func _setup_with(layout: IslandLayoutData) -> Callable:
	return func(session: CoopSession) -> void:
		var island := ISLAND_SCENE.instantiate() as SandbarIsland
		island.layout = layout
		add_child(island)
		islands.append(island)
		session.terrain = island.terrain
		session.climate = island.climate
		session.spawn_points = island.spawn_points(false)
		island.with_creatures = false
		island.furnish(session)


func _vieja(session: CoopSession) -> RouteSighting:
	return session.get_node_or_null(RouteSighting.node_name(TURTLE)) as RouteSighting


func test_every_peer_puts_vieja_at_the_same_net() -> void:
	assert_not_null(reef, "one of the first %d reefs offers the turtle with her net" % SEARCH_SEEDS)
	if reef == null:
		return
	var text: String = IslandLayoutWriter.write(reef.layout)
	assert_true(text.contains("\nstart turtle red_fantasma "), "the net is in the host's text")
	var received: IslandLayoutData = IslandLayoutWriter.parse(text, GameState.content)
	assert_not_null(received, "the client reads the host's text")
	if received == null:
		return
	assert_eq(IslandLayoutWriter.digest(received), reef.island_hash, "and ends on the host's island")
	var host := net.add_host(_setup_with(reef.layout))
	var client := await net.join(_setup_with(received))
	assert_true(await net.settle())
	net.silence_input()
	var mine := _vieja(host)
	var theirs := _vieja(client)
	assert_not_null(mine, "the host places her")
	assert_not_null(theirs, "the client places her")
	if mine == null or theirs == null:
		return
	assert_eq(theirs.position, mine.position, "at the same cell")
	var anchor: Vector2i = reef.layout.route_starts[TURTLE]
	var cell := CreatureNav.cell_of(mine.global_position)
	assert_eq(absi(cell.x - anchor.x) + absi(cell.y - anchor.y), 1, "beside the net's rock")
	assert_eq(islands.size(), 2)
	if islands.size() == 2:
		var entry: Dictionary = {"cell": anchor, "decor_id": NET}
		assert_true(islands[0].built.decor.has(entry), "the host stands the net there")
		assert_true(islands[1].built.decor.has(entry), "and so does the client")
		assert_eq(islands[1].built.route_starts, islands[0].built.route_starts)
	# The care still reaches the client as before: freed on the host, freed on the client.
	host.get_node("Routes").call(&"share_care", TURTLE, true, 0, false)
	assert_true(await wait_until(func() -> bool: return theirs.freed, 5.0), "the client sees her freed")
