extends GutTest
## pies-secos over ENet on localhost (NetHarness; coop-networking "A sign's exchange on every peer"):
## the client reads the piling's board and comes within earshot of Ramón on the host's copy; both peers
## show his two lines over him and the player's line over the client's player, once, while the host's
## own player, who has read nothing, starts nothing. A client whose note is still open shows its lines
## when it closes. A pairing the content does not have is ignored.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const BOARD_NAME: String = "SignPilote"
const PILING: StringName = &"el_pilote"
const RAMON: StringName = &"ramon"
const LINES: Array[StringName] = [&"ramon_sign_el_pilote_1", &"ramon_sign_el_pilote_2", &"ramon_sign_el_pilote_3"]
const TIMEOUT_S: float = 6.0
## A whole exchange at its own pace.
const EXCHANGE_S: float = 16.0

var net: NetHarness
# Freed before the sessions they read.
var huds: Array[Node] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	net = NetHarness.new(self)


func after_each() -> void:
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()
	WeatherManager.stop()
	NetManager.leave()


# The sandbar with the piling's board as the level places a POI's sign, then the run's people.
func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var board := IslandSign.new()
	board.name = BOARD_NAME
	board.line_es = (GameState.content.get_entry(&"pois", PILING) as PoiData).sign_es
	board.poi_id = PILING
	board.position = session.spawn_points[0] + Vector2(0.0, 2.0 * IslandLayout.TILE)
	session.add_child(board)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


func _board(session: CoopSession) -> IslandSign:
	return session.get_node_or_null(NodePath(BOARD_NAME)) as IslandSign


func _talk(session: CoopSession) -> SignTalkKeeper:
	return NpcKeeper.of(session).sign_talk


# Host and client, settled, Ramón standing 3 tiles from the board on both. Empty when that failed.
func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	if client == null or not await net.settle():
		return [] as Array[CoopSession]
	net.silence_input()
	var at: Vector2 = _board(host).position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	NpcKeeper.of(host).place.rpc(String(RAMON), 1, at, false)
	if not await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(RAMON) != null, TIMEOUT_S):
		return [] as Array[CoopSession]
	return [host, client] as Array[CoopSession]


# The client's player stands at the board on both peers, once the host's older positions have come in
# (one would move the client's copy back and close its note).
func _client_at_the_board(host: CoopSession, client: CoopSession) -> void:
	for session: CoopSession in [host, client] as Array[CoopSession]:
		var body: PlayerBody = session.body(net.peer_id(client))
		body.global_position = _board(session).global_position + Vector2(0.5 * IslandLayout.TILE, 0.0)
		body.velocity = Vector2.ZERO
	await wait_seconds(0.3)


func test_a_clients_reading_is_talked_about_on_both_peers_once() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined and Ramón stands on both")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var client_id: int = net.peer_id(client)
	var peers: Dictionary[CoopSession, Array] = {host: [], client: []}
	for session: CoopSession in pair:
		_talk(session).line_spoken.connect(func(_id: StringName, peer: int) -> void: peers[session].append(peer))
	await wait_seconds(0.3)
	assert_eq(_talk(host).said.size(), 0, "nobody has read it")
	await _client_at_the_board(host, client)
	_board(client).note_opened()
	for session: CoopSession in pair:
		assert_true(await wait_until(func() -> bool: return _talk(session).said.size() >= 3, EXCHANGE_S), "the whole exchange on each peer")
		assert_eq(_talk(session).said, LINES, "in order")
		assert_eq(peers[session], [0, client_id, 0], "the middle line over the client's player")
	_board(client).note_opened()
	await wait_seconds(0.5)
	assert_eq(_talk(host)._lines.size() + _talk(client)._lines.size(), 0, "once a run")


func test_an_open_note_holds_that_peers_lines_alone() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined and Ramón stands on both")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(client, net.peer_id(client), false)
	_talk(client).open(hud)
	await _client_at_the_board(host, client)
	hud.sign_note.open(_board(client))
	assert_true(hud.sign_note.is_open(), "the client reads the ruling")
	assert_true(await wait_until(func() -> bool: return _talk(host).said.size() >= 1, TIMEOUT_S), "the host's screen starts")
	assert_true(await wait_until(func() -> bool: return _talk(client)._lines.size() == 3, TIMEOUT_S), "the client has the exchange")
	assert_eq(_talk(client).said.size(), 0, "and holds it under the note")
	hud.sign_note.close()
	assert_true(await wait_until(func() -> bool: return _talk(client).said.size() >= 1, TIMEOUT_S), "the note closes and it starts")


func test_a_pairing_the_content_does_not_have_is_ignored() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined and Ramón stands on both")
	if pair.size() != 2:
		return
	_talk(pair[0]).play.rpc(String(PILING), "papo", 1)
	_talk(pair[0]).play.rpc("hoyo_azul", String(RAMON), 1)
	await wait_seconds(0.5)
	for session: CoopSession in pair:
		assert_eq(_talk(session)._lines.size() + _talk(session).said.size(), 0, "nothing is said")
