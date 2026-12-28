extends GutTest
## lo-que-se-perdio: what a friend who joins, or drops and rejoins, has of the run: the islands stood
## on, Caridad's lamp on the final crossing, the sunk almendrón and the secret cay's open chest.
## Every joiner connects with the first island only, so the host has to bring it the rest.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COAST: StringName = &"coast_cay"
const REEF: StringName = &"reef_traps"
const CAY: StringName = &"cayo_sin_norte"
const LAMP: StringName = &"caridad_lamp"
const CAR: StringName = &"almendron"
const SUNK: StringName = &"almendron_hundido"
const TIMEOUT_S: float = 10.0

var net: NetHarness
var papo: PlayerIdentity


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	net = NetHarness.new(self)
	papo = PlayerIdentity.create()


func after_each() -> void:
	net.teardown()
	Journey.use(null)
	WeatherManager.stop()


func _journey(islands: Array[StringName]) -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = islands
	var miles := PackedInt32Array()
	for i: int in islands.size():
		miles.append(20 * i)
	journey.island_miles = miles
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)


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


func _papos(session: CoopSession) -> void:
	session.local_identity = papo
	session.local_name = "Papo"
	_setup(session)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


# A rejoin: Papo is aboard from the start and drops before `what` happens; a join: nobody yet.
func _aboard(host: CoopSession, rejoin: bool) -> CoopSession:
	if not rejoin:
		return null
	var client := await net.join(_papos)
	assert_not_null(client)
	return client


func _leave(host: CoopSession, client: CoopSession) -> void:
	if client == null:
		return
	var peer: int = net.peer_id(client)
	net.drop(client)
	assert_true(await wait_until(func() -> bool: return host.is_dropped(peer), TIMEOUT_S), "the host holds Papo as dropped")


# Papo connects (again) and stands where the host does.
func _come(host: CoopSession) -> CoopSession:
	var late := await net.join(_papos)
	assert_not_null(late)
	var there := func() -> bool: return _travel(late).island.layout.id == _travel(host).island.layout.id
	assert_true(await wait_until(there, TIMEOUT_S), "on the host's island")
	await wait_seconds(0.5)
	return late


func _stood(session: CoopSession) -> Array:
	var out: Array = []
	for entry: IslandHistory.Entry in _travel(session).history.entries:
		var text: String = "%d:%s:%s" % [entry.index, entry.layout_id, entry.off_graph]
		if out.is_empty() or out.back() != text:
			out.append(text)
	return out


func _after_the_cay(rejoin: bool) -> void:
	_journey([&"sandbar", COAST, REEF, &"storm_family"] as Array[StringName])
	var host := net.add_host(_setup)
	var friend := await _aboard(host, rejoin)
	await _leave(host, friend)
	var travel := _travel(host)
	host.body(1).inventory.add(&"mapa_sin_norte", 1)
	host.body(1).inventory.add(&"brujula_rota", 1)
	for to: StringName in [COAST, CAY, REEF]:
		travel.travel(to)
		await wait_process_frames(3)
	assert_false(travel.needle_offered(), "not again on the host")
	var late := await _come(host)
	assert_eq(_stood(late), _stood(host), "the islands the party stood on")
	assert_false(_travel(late).needle_offered(), "nor on the joiner's screen")
	assert_eq(_travel(late).next_id(), travel.next_id())


func test_a_joiner_knows_the_islands_stood_on() -> void:
	await _after_the_cay(false)


func test_a_rejoined_player_knows_the_islands_stood_on() -> void:
	await _after_the_cay(true)


func _beam(rejoin: bool) -> void:
	_journey([&"sandbar", COAST] as Array[StringName])
	var host := net.add_host(_setup)
	var friend := await _aboard(host, rejoin)
	host.run_record.set_flag(LAMP)
	_travel(host).travel(COAST)
	await wait_process_frames(3)
	var riders: Array[int] = [1]
	if friend != null:
		riders.append(net.peer_id(friend))
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var crossing := Crossing.launch(host, raft, riders, 100.0, DataEnums.DistanceBand.COAST, RandomNumberGenerator.new())
	assert_true(crossing.in_strait and crossing.lamp_lit, "the host sees the beam")
	await _leave(host, friend)
	var late := await net.join(_papos)
	var theirs := func() -> Crossing: return late.get_node_or_null(NodePath(crossing.name)) as Crossing
	assert_true(await wait_until(func() -> bool: return theirs.call() != null, TIMEOUT_S), "the joiner has the crossing")
	var there: Crossing = theirs.call()
	assert_true(there.in_strait and there.lamp_lit, "the joiner sees the beam")
	assert_eq(there.route.current_tiles_per_s, crossing.route.current_tiles_per_s, "the same current")
	assert_not_null(there.get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))))


func test_a_joiner_on_the_final_crossing_has_caridads_beam() -> void:
	await _beam(false)


func test_a_rejoined_rider_has_caridads_beam() -> void:
	await _beam(true)


func _offered(session: CoopSession) -> Array[StringName]:
	var out: Array[StringName] = []
	for route: RouteData in (session.get_node("Routes") as IslandRoutes).offered:
		out.append(route.id)
	return out


func _sunk_car(rejoin: bool) -> void:
	var host := net.add_host(_setup)
	var friend := await _aboard(host, rejoin)
	await _leave(host, friend)
	var found: bool = false
	for seed_try: int in range(1, 30):
		host.world_state["run_seed"] = seed_try
		var layout := _travel(host).resolve(REEF, 2).get("layout") as IslandLayoutData
		if layout != null and layout.route_ids.has(CAR):
			found = true
			break
	assert_true(found, "a seed whose reef holds the car")
	host.run_record.set_flag(SUNK)
	_travel(host).travel(REEF)
	await wait_process_frames(3)
	assert_false(_offered(host).has(CAR), "the host offers no car")
	var late := await _come(host)
	assert_eq(_offered(late), _offered(host), "the joiner offers what the host does")
	assert_null(late.get_node_or_null(NodePath(RouteSighting.node_name(CAR))), "no car on the shore")


func test_a_joiner_sees_no_sunk_car() -> void:
	await _sunk_car(false)


func test_a_rejoined_player_sees_no_sunk_car() -> void:
	await _sunk_car(true)


# cada-tabla-su-aleta: Papo left in the island's own car, the sea took it with the host still ashore, and Papo's line
# dropped. Back, he has left as the host has it, though nobody is offered that car any more.
func test_a_rejoined_rider_of_a_car_that_sank_has_left_the_island() -> void:
	var host := net.add_host(_setup)
	var friend := await _aboard(host, true)
	if friend == null:
		return
	for seed_try: int in range(1, 30):
		host.world_state["run_seed"] = seed_try
		var layout := _travel(host).resolve(REEF, 2).get("layout") as IslandLayoutData
		if layout != null and layout.route_ids.has(CAR):
			break
	_travel(host).travel(REEF)
	await wait_process_frames(3)
	assert_true(_offered(host).has(CAR), "the reef holds the car")
	(host.get_node("Routes") as IslandRoutes).departed[net.peer_id(friend)] = CAR
	host.run_record.set_flag(SUNK)
	await _leave(host, friend)
	var late := await _come(host)
	assert_false(_offered(late).has(CAR), "it is offered no more")
	var peer: int = net.peer_id(late)
	assert_true((host.get_node("Routes") as IslandRoutes).has_left(peer), "gone, on the host")
	assert_true((late.get_node("Routes") as IslandRoutes).has_left(peer), "and on his own screen")


func _chest(rejoin: bool) -> void:
	var host := net.add_host(_setup)
	var friend := await _aboard(host, rejoin)
	await _leave(host, friend)
	_travel(host).travel(CAY)
	await wait_process_frames(3)
	var chest := host.get_node(NodePath(Chest.NAME)) as Chest
	chest._on_interacted(host.body(1))
	assert_true(chest.opened, "open on the host")
	var late := await _come(host)
	var theirs := late.get_node(NodePath(Chest.NAME)) as Chest
	assert_true(await wait_until(func() -> bool: return theirs.opened, TIMEOUT_S), "the joiner's chest is open")
	assert_eq(theirs.entry_id, chest.entry_id, "with the same note")


func test_a_joiner_sees_the_chest_open() -> void:
	await _chest(false)


func test_a_rejoined_player_sees_the_chest_open() -> void:
	await _chest(true)


func test_a_history_entry_that_is_no_island_of_the_journey_is_dropped() -> void:
	var host := net.add_host(_setup)
	var late := await net.join(_papos)
	var theirs := _travel(late)
	theirs.follow({"history": PackedStringArray(["0|sandbar", "99|sandbar", "x|sandbar", "2|", "sandbar", "1|sandbar", "2|" + String(CAY)])})
	assert_eq(_stood(late), ["1:sandbar:false", "2:%s:true" % CAY])
	assert_eq(_travel(host).history.entries.size(), 1, "the host's own is untouched")


# mientras-duerme: how sound the raft on the beach is, too.
func test_a_joiner_finds_the_raft_as_worn_as_it_is() -> void:
	var host := net.add_host(_setup)
	host.travel_to.rpc(String(COAST), 2, "", {1: {"health": 100.0, "energy": 100.0}}, 42.0)
	await wait_process_frames(3)
	assert_eq((host.get_node("Raft") as Raft).integrity, 42.0)
	var late := await _come(host)
	var raft := late.get_node_or_null(^"Raft") as Raft
	assert_not_null(raft)
	if raft != null:
		assert_eq(raft.integrity, 42.0)
