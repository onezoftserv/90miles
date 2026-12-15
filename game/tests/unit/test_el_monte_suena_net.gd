extends GutTest
## el-monte-suena over ENet on localhost (NetHarness), a host and one client, closing the change's
## task 4.1: each peer reads only its own terrain and player. Each peer builds its own copy of one
## long beach (sea east of x = 40 and west of x = -40, growth around (0, 30), a pond at (-20, 0), as
## test_monte_ambience.gd) and gets its own MonteAmbience, playing into an AudioManager instance of
## its own as a recorder, so what each peer asked for can be told apart in one process:
## - the host's player on the east shore and the client's on the west: each peer's surf comes from
##   its own player's side, and the client's reading is what the host's state of that player implies
##   on the client's own terrain;
## - the client's player in the growth and the host's by the pond: the inland bed on the client only,
##   the lagoon on the host only, and the client's beds follow its player to the shore;
## - a client whose player the host's synced meters say is dead hears none of the beds; the host's
##   living player still hears the surf.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const T := DataEnums.Terrain
const TIMEOUT_S: float = 5.0
const EAST_SHORE: Vector2i = Vector2i(37, 0)
const WEST_SHORE: Vector2i = Vector2i(-38, 0)
const IN_GROWTH: Vector2i = Vector2i(0, 30)
const BY_POND: Vector2i = Vector2i(-16, 0)
const DAY := DataEnums.DayPhase.DAY

var net: NetHarness
var host: CoopSession
var client: CoopSession
var client_id: int = 0
## Each peer's ambience and recorder, by peer id.
var beds: Dictionary[int, MonteAmbience] = {}
var recorders: Dictionary[int, Node] = {}
# Freed before the sessions they read, newest first.
var listeners: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	beds.clear()
	recorders.clear()
	listeners.clear()


func after_each() -> void:
	listeners.reverse()
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	listeners.clear()
	net.teardown()
	WeatherManager.stop()


# Every peer builds the beach itself, as each peer builds an island from the layout it holds.
func _setup(session: CoopSession) -> void:
	var ground := GridTerrain.new()
	ground.fill_rect(Rect2i(40, -60, 40, 120), T.SHALLOWS)
	ground.fill_rect(Rect2i(-80, -60, 40, 120), T.DEEP)
	ground.fill_rect(Rect2i(-4, 26, 9, 9), T.SCRUB)
	ground.fill_rect(Rect2i(-21, -1, 3, 3), T.BRACKISH)
	session.terrain = ground
	session.spawn_points = [IslandLayout.cell_center(Vector2i(0, 0)), IslandLayout.cell_center(Vector2i(2, 0)), IslandLayout.cell_center(Vector2i(4, 0)), IslandLayout.cell_center(Vector2i(6, 0))] as Array[Vector2]


func _pair() -> bool:
	host = net.add_host(_setup)
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return false
	assert_true(await net.settle())
	net.silence_input()
	client_id = net.peer_id(client)
	_listen(host)
	_listen(client)
	return true


func _listen(session: CoopSession) -> void:
	var peer: int = net.peer_id(session)
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child(recorder)
	listeners.append(recorder)
	var monte := MonteAmbience.new()
	monte.audio = recorder
	monte.phase_source = func() -> DataEnums.DayPhase: return DAY
	add_child(monte)
	listeners.append(monte)
	monte.bind(session, peer)
	beds[peer] = monte
	recorders[peer] = recorder


# Puts each player on the cell `cells` says, on the host, and waits until the client has them there.
func _stand(cells: Dictionary[int, Vector2i]) -> bool:
	for peer: int in cells:
		host.body(peer).global_position = IslandLayout.cell_center(cells[peer])
	var placed := func() -> bool:
		for peer: int in cells:
			if client.body(peer).global_position.distance_to(IslandLayout.cell_center(cells[peer])) > 1.0:
				return false
		return true
	return await wait_until(placed, TIMEOUT_S)


func _level(peer: int, id: StringName) -> float:
	return recorders[peer].loop_target(id)


func test_each_peers_surf_comes_from_its_own_players_shore() -> void:
	if not await _pair():
		return
	var own := net.own_body(client)
	assert_true(own.terrain == client.terrain, "the client's player stands on the client's own terrain")
	assert_false(client.terrain == host.terrain, "not the host's")
	assert_true(await _stand({CoopSession.HOST_ID: EAST_SHORE, client_id: WEST_SHORE} as Dictionary[int, Vector2i]))
	var tuning: MonteTuning = beds[client_id].tuning
	var surf: StringName = tuning.surf_id
	var both := func() -> bool: return _level(CoopSession.HOST_ID, surf) > 0.0 and _level(client_id, surf) > 0.0
	assert_true(await wait_until(both, TIMEOUT_S), "both players are three tiles from the sea: both peers hear the surf")
	assert_gt(recorders[CoopSession.HOST_ID].loop_pan(surf), 0.0, "the host's sea lies east")
	assert_lt(recorders[client_id].loop_pan(surf), 0.0, "the client's sea lies west")
	var implied: ShoreEar.Reading = ShoreEar.read(client.terrain, host.body(client_id).cell(), tuning)
	assert_eq(beds[client_id].reading.sea_tiles, implied.sea_tiles, "the client reads its own ground where the host has its player")
	assert_eq(beds[client_id].reading.sea_lean, implied.sea_lean)
	assert_almost_eq(_level(client_id, surf), tuning.surf_at(implied.sea_tiles), 0.0001)
	assert_almost_eq(recorders[client_id].loop_pan(surf), tuning.surf_pan(implied.sea_lean), 0.0001)
	assert_almost_eq(beds[CoopSession.HOST_ID].reading.sea_lean.x, -implied.sea_lean.x, 0.0001, "the host's reading mirrors it from the other shore")


func test_the_inland_bed_and_the_lagoon_follow_each_peers_own_player() -> void:
	if not await _pair():
		return
	assert_true(await _stand({CoopSession.HOST_ID: BY_POND, client_id: IN_GROWTH} as Dictionary[int, Vector2i]))
	var tuning: MonteTuning = beds[client_id].tuning
	var apart := func() -> bool: return _level(client_id, tuning.monte_id) > 0.0 and _level(CoopSession.HOST_ID, tuning.lagoon_id) > 0.0
	assert_true(await wait_until(apart, TIMEOUT_S), "the client's player in the growth, the host's by the pond")
	assert_eq(_level(client_id, tuning.lagoon_id), 0.0, "no pond near the client's player")
	assert_eq(_level(CoopSession.HOST_ID, tuning.monte_id), 0.0, "no growth near the host's player")
	assert_eq(_level(CoopSession.HOST_ID, tuning.surf_id), 0.0, "the sea is out of reach of both")
	assert_eq(_level(client_id, tuning.surf_id), 0.0)
	var host_lagoon: float = _level(CoopSession.HOST_ID, tuning.lagoon_id)
	assert_true(await _stand({client_id: EAST_SHORE} as Dictionary[int, Vector2i]))
	var moved := func() -> bool: return _level(client_id, tuning.surf_id) > 0.0 and _level(client_id, tuning.monte_id) == 0.0
	assert_true(await wait_until(moved, TIMEOUT_S), "the client's beds follow its player to the shore")
	assert_eq(_level(CoopSession.HOST_ID, tuning.lagoon_id), host_lagoon, "the host's bed stays with the host's player")
	assert_eq(_level(CoopSession.HOST_ID, tuning.surf_id), 0.0)


func test_a_client_whose_player_is_dead_hears_no_place_beds() -> void:
	if not await _pair():
		return
	assert_true(await _stand({CoopSession.HOST_ID: EAST_SHORE, client_id: EAST_SHORE + Vector2i(0, 4)} as Dictionary[int, Vector2i]))
	var surf: StringName = beds[client_id].tuning.surf_id
	var both := func() -> bool: return _level(CoopSession.HOST_ID, surf) > 0.0 and _level(client_id, surf) > 0.0
	assert_true(await wait_until(both, TIMEOUT_S))
	host.body(client_id).meters.dead = true
	var silent := func() -> bool: return net.own_body(client).meters.dead and _level(client_id, surf) == 0.0
	assert_true(await wait_until(silent, TIMEOUT_S), "the host's meters reach the client and its beds go quiet")
	assert_gt(_level(CoopSession.HOST_ID, surf), 0.0, "the host's living player still hears the surf")
