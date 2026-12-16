extends GutTest
## el-fallo over ENet on localhost (NetHarness; coop-networking "A sign's reading on every peer"):
## each peer has the coast cay and one more sign, the piling's board, at the same path. A client's
## note opening there tells the host, which lands +5 Ánimo on its own copy of that client's player
## (synced back to the client) and sets `pilote_leido`, which reaches every peer; the host's player
## gets nothing from it. A read the host's copy of the reader is out of reach for lands nothing; the
## host's own read lands on the host at once; each player's first read is their own.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COAST_LAYOUT: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const BOARD_NAME: String = "SignPilote"
const PILING: StringName = &"el_pilote"
const FLAG: StringName = &"pilote_leido"
const TIMEOUT_S: float = 5.0
const MORALE_START: float = 50.0
const MORALE_SLACK: float = 0.5
const M := DataEnums.Meter

var net: NetHarness
var islands: Array[SandbarIsland] = []
# Freed before the sessions they read.
var huds: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.stop()


# The shell's order with the coast cay, then the piling's board as the level places a POI's sign: in
# the session, at the same path on every peer, knowing its POI.
func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_LAYOUT
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var poi := GameState.content.get_entry(&"pois", PILING) as PoiData
	var board := IslandSign.new()
	board.name = BOARD_NAME
	board.line_es = poi.sign_es
	board.line_en = poi.sign_en
	board.poi_id = PILING
	board.position = session.spawn_points[0] + Vector2(0.0, 2.0 * IslandLayout.TILE)
	session.add_child(board)


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


func _board(session: CoopSession) -> IslandSign:
	return session.get_node_or_null(NodePath(BOARD_NAME)) as IslandSign


# `body` stands `tiles` east of `board`, still.
func _beside(body: PlayerBody, board: IslandSign, tiles: float = 0.5) -> void:
	body.global_position = board.global_position + Vector2(tiles * IslandLayout.TILE, 0.0)
	body.velocity = Vector2.ZERO


func _morale(body: PlayerBody) -> float:
	return body.meters.value(M.MORALE)


# The host and one client, settled, input off. Empty when the client never joined.
func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	if client == null:
		return [] as Array[CoopSession]
	if not await net.settle():
		return [] as Array[CoopSession]
	net.silence_input()
	return [host, client] as Array[CoopSession]


func test_a_clients_read_lifts_that_client_alone_and_the_flag_reaches_every_peer() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var client_hud := _hud(client)
	var host_hud := _hud(host)
	var on_host: PlayerBody = host.body(net.peer_id(client))
	var mine: PlayerBody = net.own_body(client)
	var hosts_own: PlayerBody = host.body(CoopSession.HOST_ID)
	var board_on_host := _board(host)
	var board_on_client := _board(client)
	assert_not_null(board_on_host, "the board on the host")
	assert_not_null(board_on_client, "and on the client, at the same path")
	if board_on_host == null or board_on_client == null:
		return
	_beside(on_host, board_on_host)
	_beside(mine, board_on_client)
	on_host.meters.set_value(M.MORALE, MORALE_START)
	var hosts_morale: float = _morale(hosts_own)
	client_hud.sign_note.open(board_on_client)
	assert_true(client_hud.sign_note.is_open(), "the client's note opens")
	assert_true(await wait_until(func() -> bool: return _morale(on_host) > MORALE_START + 4.0, TIMEOUT_S), "the read reaches the host")
	assert_almost_eq(_morale(on_host), MORALE_START + 5.0, MORALE_SLACK, "+5 Ánimo for the reader")
	assert_almost_eq(_morale(hosts_own), hosts_morale, MORALE_SLACK, "none for the host's player")
	assert_true(host.run_record.has_flag(FLAG), "the flag on the host")
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(FLAG), TIMEOUT_S), "and on the client")
	assert_true(await wait_until(func() -> bool: return _morale(mine) > MORALE_START + 4.0, TIMEOUT_S), "the client's own meter shows it")
	host_hud.sign_note._process(0.1)
	assert_false(host_hud.sign_note.is_open(), "the host's HUD shows no note")
	# Read again: the ruling as ever, nothing more.
	client_hud.sign_note.close()
	var after_first: float = _morale(on_host)
	client_hud.sign_note.open(board_on_client)
	assert_true(client_hud.sign_note.is_open(), "it opens again")
	await wait_seconds(0.5)
	assert_almost_eq(_morale(on_host), after_first, MORALE_SLACK, "nothing more on the second read")


func test_out_of_reach_on_the_host_lands_nothing_and_each_first_read_is_its_own() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var client_hud := _hud(client)
	var host_hud := _hud(host)
	var on_host: PlayerBody = host.body(net.peer_id(client))
	var mine: PlayerBody = net.own_body(client)
	var hosts_own: PlayerBody = host.body(CoopSession.HOST_ID)
	var board_on_host := _board(host)
	var board_on_client := _board(client)
	if board_on_host == null or board_on_client == null:
		fail_test("the board stands on both peers")
		return
	# The client's own copy at the board, the host's copy of it 3 tiles off: the host goes by its own.
	_beside(mine, board_on_client)
	_beside(on_host, board_on_host, 3.0)
	on_host.meters.set_value(M.MORALE, MORALE_START)
	client_hud.sign_note.open(board_on_client)
	await wait_seconds(0.5)
	assert_almost_eq(_morale(on_host), MORALE_START, MORALE_SLACK, "out of reach on the host: nothing")
	assert_false(host.run_record.has_flag(FLAG), "and no flag")
	client_hud.sign_note.close()
	# The host's own player at the board: its read lands on the host at once, nothing on the client.
	_beside(hosts_own, board_on_host)
	hosts_own.meters.set_value(M.MORALE, MORALE_START)
	host_hud.sign_note.open(board_on_host)
	assert_true(host_hud.sign_note.is_open(), "the host's note opens")
	assert_almost_eq(_morale(hosts_own), MORALE_START + 5.0, MORALE_SLACK, "the host's read lands at once")
	assert_true(host.run_record.has_flag(FLAG), "the flag on the host")
	assert_almost_eq(_morale(on_host), MORALE_START, MORALE_SLACK, "nothing for the client's player")
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(FLAG), TIMEOUT_S), "the flag reaches the client")
	# The client swims in: its own first read still lands.
	_beside(on_host, board_on_host)
	client_hud.sign_note.open(board_on_client)
	assert_true(await wait_until(func() -> bool: return _morale(on_host) > MORALE_START + 4.0, TIMEOUT_S), "in reach, the client's own first read lands")
	assert_almost_eq(_morale(hosts_own), MORALE_START + 5.0, MORALE_SLACK, "the host's player keeps its one")
