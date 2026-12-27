extends GutTest
## a-bordo-con-nombre over ENet on localhost (NetHarness), a host (Yuni) and one client (Yadira) on one raft: each peer
## builds its own words from the rider states, the lookout, the stern line and the floating things the host already sent,
## so nothing new travels. Each reads the other's name, and their own words about themselves.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(called: String, session: CoopSession) -> void:
	session.local_name = called
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


# The crossing of both on the raft, the host's and the client's, on a quiet 600 s sea and with empty bags; [] on a timeout.
func _at_sea() -> Array[Crossing]:
	var none: Array[Crossing] = []
	var host := net.add_host(func(session: CoopSession) -> void: _setup("Yuni", session))
	var client := await net.join(func(session: CoopSession) -> void: _setup("Yadira", session))
	assert_not_null(client)
	if client == null or not await net.settle():
		return none
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
		for slot: InventorySlot in host.body(id).inventory.slots:
			slot.clear()
	var builder := host.body(1)
	for id: StringName in site.recipe.inputs:
		builder.inventory.add(id, site.recipe.inputs[id])
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var path := NodePath(Crossing.node_name_for(0))
	var sailing := func() -> bool:
		var theirs := client.get_node_or_null(path) as Crossing
		return theirs != null and theirs.plan != null and host.get_node_or_null(path) != null
	if not await wait_until(sailing, TIMEOUT_S):
		return none
	var both: Array[Crossing] = [host.get_node(path) as Crossing, client.get_node(path) as Crossing]
	for crossing: Crossing in both:
		crossing.plan = CrossingPlan.create(600.0)
		crossing.troll.bites.clear()
	return both


func _row(crossing: Crossing) -> CrossingHud:
	return crossing.get_node(^"Hud") as CrossingHud


# Whether `line` comes up on the row of `crossing`'s own player.
func _reads(crossing: Crossing, line: String, why: String) -> void:
	assert_true(await wait_until(func() -> bool: return _row(crossing).shown_line == line, TIMEOUT_S), "%s: \"%s\", and it says \"%s\"" % [why, line, _row(crossing).shown_line])


func test_each_reads_that_the_other_is_in_the_water() -> void:
	var both := await _at_sea()
	if both.is_empty():
		fail_test("no crossing")
		return
	var hers: int = both[1].multiplayer.get_unique_id()
	both[0].throw_in(hers)
	await _reads(both[0], "¡Yadira 'tá en el agua! Arrímate y dale la mano.", "the host, aboard")
	await _reads(both[1], text.fell_in[0], "she, in the water")
	both[0].bring_aboard(hers)
	assert_true(await wait_until(func() -> bool: return both[1].rider_state(hers) == Crossing.Rider.ABOARD and _row(both[0]).shown_line.is_empty(), TIMEOUT_S), "out of the water, and out of the row")
	both[1].session().locale = "en"
	both[0].throw_in(1)
	await _reads(both[1], "Yuni is in the water! Get close and pull them in.", "the client, aboard, in her language")


func test_the_watch_the_fish_and_what_floats_carry_a_name() -> void:
	var both := await _at_sea()
	if both.is_empty():
		fail_test("no crossing")
		return
	var hers: int = both[1].multiplayer.get_unique_id()
	var on_host := both[0].body_of(hers)
	# The host's rider takes the bow.
	both[0].body_of(1).global_position = both[0].bow_spot(1)
	await _reads(both[1], "Yuni de vigía en la proa: se ve más lejos.", "the client")
	# She has the line: only she is sent to it, and the fish she loses is hers.
	on_host.inventory.add(&"fishing_line", 1)
	assert_true(both[0].troll.cast(both[0]))
	both[0].troll.bites = [both[0].elapsed_s] as Array[float]
	await _reads(both[1], "¡Picó! ¡Al cordel, a popa!", "the client, who has the line")
	await _reads(both[0], "¡Picó algo en el cordel de popa!", "the host, who has none")
	var stern: Vector2 = both[0].troll.point.global_position
	on_host.global_position = stern
	both[1].body_of(hers).global_position = stern
	both[1].body_of(hers).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(await wait_until(func() -> bool: return both[0].troll.outcome == CrossingTroll.Outcome.SNAPPED, TIMEOUT_S * 2.0), "she never lets go")
	both[1].body_of(hers).intent = MoveIntent.new()
	assert_eq(both[0].troll.last_reeler, hers)
	await _reads(both[0], "¡A Yadira se le partió el nylon!", "the host")
	assert_eq(both[1].troll.last_reeler, hers, "both know who had it")
	# And what falls from the host's hands is his, on her screen.
	both[0].body_of(1).inventory.add(&"pliers", 1)
	both[0].body_of(1).held_slot = both[0].body_of(1).inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == &"pliers")
	both[0].throw_in(1)
	assert_true(await wait_until(func() -> bool: return both[1].overboard.adrift.size() == 1 and not both[1].overboard._points.is_empty(), TIMEOUT_S), "his pliers float on her sea")
	var point := both[1].overboard._points.values()[0] as AdriftPoint
	assert_eq(point.prompt_target(both[1].body_of(hers), "es"), "%s de Yuni" % HudText.item_name(&"pliers", "es"))
