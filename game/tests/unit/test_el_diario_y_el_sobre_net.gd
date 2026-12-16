extends GutTest
## el-diario-y-el-sobre (npcs-dialogue "Found texts": "Only the reader sees it") over ENet on localhost
## (NetHarness), each peer with its own HUD: a client's player reads the envelope from their
## inventory with the session's use intent; the host gives that player the Ánimo once and sends the
## pages to that client alone, which opens them one at a time in its own sign-note card while the
## host's card stays shut; a page list not shaped like a found text's is dropped by the client; and a
## client's own `receive_pages` sent to the host is refused. Each branch builds the island, the
## IslandTravel and the reading the way the shell does.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TIMEOUT_S: float = 6.0
const ENVELOPE: StringName = &"sobre_tres_generaciones"
const DIARY: StringName = &"diario_periodo_especial"
const MORALE_START: float = 40.0
## Ánimo drifts a little while a message travels.
const MORALE_SLACK: float = 0.5

var net: NetHarness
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
	WeatherManager.stop()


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
	Lectura.attach(travel)


# `session`'s own HUD, its sign-note card the one its reading opens.
func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	Lectura.of(session).sign_note = hud.sign_note
	return hud


func _page(item_id: StringName, index: int, session: CoopSession) -> String:
	var text := GameState.content.get_entry(&"items", item_id) as TextData
	return Lectura.page_text(text.entries[index], CoopSession.locale_of(session))


# The host and a joined client, each with its HUD; null when the client did not join.
func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	if client == null:
		return []
	if not await net.settle():
		return []
	net.silence_input()
	_hud(host)
	_hud(client)
	return [host, client] as Array[CoopSession]


func test_a_clients_read_opens_on_that_client_alone() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var client_id: int = net.peer_id(client)
	var mine := Lectura.of(host)
	var theirs := Lectura.of(client)
	assert_not_null(theirs, "the client's run has its reading at the host's path")
	var reader: PlayerBody = host.body(client_id)
	for slot: InventorySlot in reader.inventory.slots:
		slot.clear()
	assert_eq(reader.inventory.add(ENVELOPE, 1), 1, "the client's player holds the envelope (host)")
	var slot_index: int = reader.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == ENVELOPE)
	reader.meters.morale = MORALE_START
	var hosts_morale: float = host.body(1).meters.morale
	watch_signals(mine)
	client.request_use.rpc_id(CoopSession.HOST_ID, slot_index, 0, 0)
	assert_true(await wait_until(func() -> bool: return theirs.is_reading(), TIMEOUT_S), "the pages reach the client")
	var their_note: SignNote = theirs.sign_note
	var my_note: SignNote = mine.sign_note
	assert_true(their_note.is_open(), "the client's card opens")
	assert_eq(their_note.text_shown(), _page(ENVELOPE, 0, client), "on the first letter")
	assert_eq(theirs.waiting(), 4, "the other four wait on the client")
	assert_false(my_note.is_open(), "the host's card stays shut")
	assert_false(mine.is_reading(), "the host opens nothing")
	assert_signal_not_emitted(mine, "pages_received", "the host's player was given no pages")
	assert_eq(mine.sent_count, 1, "one message, to the reader")
	assert_true(mine.has_read(client_id, ENVELOPE), "the host keeps who read it")
	assert_false(mine.has_read(CoopSession.HOST_ID, ENVELOPE))
	assert_almost_eq(reader.meters.morale, MORALE_START + 10.0, MORALE_SLACK, "+10 Ánimo for the reader")
	assert_almost_eq(host.body(1).meters.morale, hosts_morale, MORALE_SLACK, "none for the host's player")
	assert_eq(reader.inventory.count_id(ENVELOPE), 1, "reading spends nothing")
	# The next pages open on the client from what it was sent, with no more messages.
	their_note.close()
	assert_true(their_note.is_open())
	assert_eq(their_note.text_shown(), _page(ENVELOPE, 1, client), "the second letter")
	assert_eq(mine.sent_count, 1)
	theirs.stop()
	assert_false(their_note.is_open())
	# A second read: the pages again, no more Ánimo.
	var after_first: float = reader.meters.morale
	client.request_use.rpc_id(CoopSession.HOST_ID, slot_index, 0, 0)
	assert_true(await wait_until(func() -> bool: return mine.sent_count == 2 and theirs.is_reading(), TIMEOUT_S), "read again")
	assert_almost_eq(reader.meters.morale, after_first, MORALE_SLACK, "the Ánimo was the first read's")
	assert_false(my_note.is_open())


func test_a_client_drops_pages_not_shaped_like_a_found_text() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var client_id: int = net.peer_id(client)
	var mine := Lectura.of(host)
	var theirs := Lectura.of(client)
	var got: Array[StringName] = []
	theirs.pages_received.connect(func(item_id: StringName, _ids: PackedStringArray) -> void: got.append(item_id))
	var too_many := PackedStringArray()
	for i: int in Lectura.MAX_PAGES + 1:
		too_many.append("carta_1965")
	mine.receive_pages.rpc_id(client_id, &"rope", PackedStringArray(["carta_1965"]))
	mine.receive_pages.rpc_id(client_id, &"no_such_text", PackedStringArray(["carta_1965"]))
	mine.receive_pages.rpc_id(client_id, ENVELOPE, PackedStringArray(["apagon"]))
	mine.receive_pages.rpc_id(client_id, ENVELOPE, PackedStringArray())
	mine.receive_pages.rpc_id(client_id, ENVELOPE, too_many)
	# Reliable messages arrive in order: once this one is in, the five before it were read.
	mine.receive_pages.rpc_id(client_id, DIARY, PackedStringArray(["apagon"]))
	assert_true(await wait_until(func() -> bool: return not got.is_empty(), TIMEOUT_S), "the well-shaped pages arrive")
	assert_eq(got, [DIARY] as Array[StringName], "and only they were taken")
	assert_eq(theirs.sign_note.text_shown(), _page(DIARY, 0, client))
	assert_eq(theirs.waiting(), 0)


func test_a_client_cannot_give_the_host_pages() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var mine := Lectura.of(host)
	var theirs := Lectura.of(client)
	watch_signals(mine)
	theirs.receive_pages.rpc_id(CoopSession.HOST_ID, ENVELOPE, PackedStringArray(["carta_1965"]))
	await wait_seconds(0.3)
	assert_false(mine.is_reading(), "the host opens nothing")
	assert_false(mine.sign_note.is_open())
	assert_signal_not_emitted(mine, "pages_received")
	assert_engine_error("not allowed", "the host's engine refuses a non-authority call")
