extends GutTest
## la-corriente over ENet on localhost (NetHarness), host and clients: a raft leaving a mid island (a
## stand-in island keeper on every peer answers the band, as el-canal-68's tests do) rides the Gulf
## Stream on every peer from what each already knows, with nothing more sent: the host's crossing and
## the client's are both given the push, both HUDs open with the Stream's line, the client hears the
## riders steer and its offset follows the host's; a player who joins while the raft is at sea builds
## the crossing in the Stream too, the host's offset with it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
## Nothing is called in the opening seconds of the crossing this rolls. One roll in 200 calls a waterspout
## at once, and then its line comes before the Stream's (el-aviso-primero), as it should for a player.
const SEED: int = 1


## A stand-in for the island keeper: what ConditionCheck and the crossing ask it by method.
class StandInKeeper extends Node:
	func distance_band() -> int:
		return DataEnums.DistanceBand.MID

	func is_final_crossing() -> bool:
		return false


var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	net = NetHarness.new(self)
	rng.seed = SEED
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var keeper := StandInKeeper.new()
	keeper.name = "StandInKeeper"
	session.add_child(keeper)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


# Host and client on the raft site; the host builds the raft and launches it with both aboard.
func _launched(host: CoopSession) -> bool:
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(1)
	for id: StringName in site.recipe.inputs:
		builder.inventory.add(id, site.recipe.inputs[id])
	site.deposit(builder)
	site.work(1.0)
	await wait_process_frames(2)
	return host.start_route_for(1, &"raft")


func test_both_peers_ride_the_stream_and_the_client_drifts_with_the_host() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	assert_true(await _launched(host), "the raft launches")
	var on_host := await _crossing_on(host)
	var on_client := await _crossing_on(client)
	assert_not_null(on_host)
	assert_not_null(on_client)
	if on_host == null or on_client == null:
		return
	# Nothing but the Stream at sea: no beat comes, nor is one called on either screen.
	on_host.plan = CrossingPlan.create(600.0)
	on_client.plan = CrossingPlan.create(600.0)
	assert_eq(on_host.peers().size(), 2, "both ride")
	assert_true(on_host.in_stream, "the host's crossing rides the Stream")
	assert_true(on_client.in_stream, "and the client's, from its own island keeper")
	assert_eq(on_host.route.current_tiles_per_s, 1.0)
	assert_eq(on_client.route.current_tiles_per_s, 1.0)
	var line: String = CrossingText.pick(text.stream_opening, "es")
	assert_eq((on_host.get_node("Hud") as CrossingHud).current_line("es"), line, "the host's HUD opens with the Stream's line")
	# un-texto-a-la-vez: a client says nothing about the course until the host's word on who holds it has come.
	assert_true(await wait_until(func() -> bool: return on_client.drift.mode == CrossingDrift.Mode.STEERED, TIMEOUT_S), "the client hears the riders steer")
	assert_eq((on_client.get_node("Hud") as CrossingHud).current_line("es"), line, "so does the client's")
	await wait_physics_frames(30)
	assert_gt(on_host.drift.offset_tiles, 0.0, "the raft drifts east")
	assert_gt(on_client.drift.offset_tiles, 0.0, "on the client too")
	assert_almost_eq(on_client.drift.offset_tiles, on_host.drift.offset_tiles, 0.5, "the client's offset follows the host's")


func test_a_player_who_joins_at_sea_builds_the_crossing_in_the_stream() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	assert_true(await _launched(host), "the raft launches")
	var on_host := await _crossing_on(host)
	assert_not_null(on_host)
	if on_host == null:
		return
	on_host.plan = CrossingPlan.create(600.0)
	assert_true(await wait_until(func() -> bool: return on_host.drift.offset_tiles > 1.0, 15.0), "the raft has drifted")
	var late := await net.join(_setup)
	assert_not_null(late, "a third player joins")
	if late == null:
		return
	var on_late := await _crossing_on(late)
	assert_not_null(on_late, "the joiner builds the crossing under way")
	if on_late == null:
		return
	assert_true(on_late.in_stream, "in the Stream, from its own island keeper")
	assert_eq(on_late.route.current_tiles_per_s, 1.0)
	assert_true(await wait_until(func() -> bool: return absf(on_late.drift.offset_tiles - on_host.drift.offset_tiles) < 0.5, TIMEOUT_S), "with the host's offset")
