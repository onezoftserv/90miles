extends GutTest
## la-mano-al-que-cayo (inventory-hud "Prompt verbs and targets", crossing "Rescue timing") over ENet on
## localhost (NetHarness): the player who joined reads the same rescue prompts as the host. In the water
## beside the raft theirs says how to climb aboard; aboard, with the host in the water, it says to pull the
## host in, before the leak beside them; and with the deck gone neither is offered. Alone, offline, the
## one player reads the climb prompt too (exactly 1 player).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TIMEOUT_S: float = 8.0
const HOST: int = 1

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
# Freed before the session it reads.
var hud: RunHud = null


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if is_instance_valid(hud):
		hud.free()
	hud = null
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
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


# A host and a joiner at sea on one raft with nothing coming at it: the two crossings, the host's first.
func _at_sea() -> Array[Crossing]:
	var none: Array[Crossing] = []
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(HOST)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(HOST, &"raft"), "the raft leaves with both")
	var theirs_path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := client.get_node_or_null(theirs_path) as Crossing
		return found != null and found.plan != null
	assert_true(await wait_until(built, TIMEOUT_S), "the joiner builds the crossing")
	var ours := host.get_node_or_null("Crossing0") as Crossing
	if ours == null or not built.call():
		return none
	ours.plan = CrossingPlan.create(600.0)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(client, net.peer_id(client), false)
	var pair: Array[Crossing] = [ours, client.get_node(theirs_path) as Crossing]
	return pair


func _reads(line: String) -> bool:
	hud.prompt.tick(0.1)
	return hud.prompt.lines() == PackedStringArray([line])


func test_a_joiner_in_the_water_reads_how_to_climb_aboard() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var joiner: int = net.peer_id(CoopSession.of(pair[1]))
	pair[0].throw_in(joiner)
	assert_true(await wait_until(func() -> bool: return pair[1].rider_state(joiner) == Crossing.Rider.IN_WATER, TIMEOUT_S))
	assert_true(await wait_until(func() -> bool: return _reads("[E] Subir a la balsa"), TIMEOUT_S), "reads %s" % hud.prompt.lines())


func test_a_joiner_aboard_reads_to_pull_the_host_in_before_a_leak() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var session := CoopSession.of(pair[1])
	pair[0].throw_in(HOST)
	for east: bool in [false, true]:
		pair[0].leaks.open(0, east, pair[0].tuning.max_leaks)
	pair[0]._sync_plug_points()
	pair[0].touch()
	var named: String = "[E] Jalar a %s" % session.player_name(HOST)
	assert_true(await wait_until(func() -> bool: return _reads(named), TIMEOUT_S), "reads %s" % hud.prompt.lines())


func test_with_the_deck_gone_the_joiner_is_offered_neither() -> void:
	var pair := await _at_sea()
	if pair.is_empty():
		return
	var joiner: int = net.peer_id(CoopSession.of(pair[1]))
	pair[0].throw_in(joiner)
	assert_true(await wait_until(func() -> bool: return _reads("[E] Subir a la balsa"), TIMEOUT_S))
	pair[0].integrity.hit(pair[0].integrity.value)
	assert_true(await wait_until(func() -> bool: return pair[1].integrity.broken, TIMEOUT_S))
	await wait_process_frames(3)
	for node: Node in pair[1].get_children():
		var point := node as RescuePoint
		if point != null and (point.kind == RescuePoint.Kind.CLIMB or point.kind == RescuePoint.Kind.PULL):
			assert_false(point.enabled, "nothing to climb on, nobody to pull from it")


func test_alone_the_one_player_reads_it_too() -> void:
	NetManager.start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 60.0, 90.0)
	crossing.throw_in(HOST)
	CrossingRig.put_beside_deck(crossing, crossing.body_of(HOST), 8.0)
	CrossingRig.run(crossing, 0.1)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(CoopSession.of(crossing), CoopSession.HOST_ID, true)
	assert_true(_reads("[E] Subir a la balsa"), "reads %s" % hud.prompt.lines())
	NetManager.leave()
