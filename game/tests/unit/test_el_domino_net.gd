extends GutTest
## el-domino over ENet on localhost (NetHarness): a host and one client by a fire at 22:00
## (coop-networking "The dominoes table on every peer"). The client deals: the host seats both, and both
## peers show both at the table with the table's mark, the client's own lines and the faster night. The
## client's press gets both up at once, and both read why. A joiner finds the table already sitting. A
## full game's dawn lifts both to their ceiling, the fish left out goes on both peers, and both read the
## crabs' line. The host's rest keeper is stepped by hand for the night; its rate goes to a recorder.

const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(72.0, 56.0), Vector2(104.0, 56.0), Vector2(136.0, 56.0)]
const TIMEOUT_S: float = 5.0
const S := RestKeeper.State
const N := RestKeeper.Note
const DOMINOES: StringName = &"dominoes"
const FISH: StringName = &"fish_raw"
const TILE: float = 16.0
## 22:00 on the one clock.
const TEN_PM_S: float = 480.0

var net: NetHarness
var rest_tuning: RestTuning = RestTuning.standard()
var rates: Array[float] = []
var fire: Node2D


func before_each() -> void:
	net = NetHarness.new(self)
	rates.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	fire = Node2D.new()
	add_child_autofree(fire)
	fire.global_position = (SPAWNS[0] + SPAWNS[1]) / 2.0
	fire.add_to_group(PlayerBody.FIRE_GROUP)


func after_each() -> void:
	Engine.time_scale = 1.0
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = TEN_PM_S
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.setup(session)
	DominoNight.furnish(session)


static func _keeper(session: CoopSession) -> RestKeeper:
	return session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


static func _mark_of(body: PlayerBody) -> String:
	var mark := body.get_node_or_null(NodePath(RestKeeper.MARK_NAME)) as Label if body != null else null
	return mark.text if mark != null else ""


# The host and a client by the fire, the client's dominoes dealt through its use: both at the table on
# both peers. Empty on a timeout.
func _seated() -> Array[CoopSession]:
	var both: Array[CoopSession] = []
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	if client == null:
		return both
	net.silence_input()
	var peer: int = net.peer_id(client)
	var theirs := host.body(peer)
	theirs.inventory.add(DOMINOES, 1)
	client.use_item(_slot_of(theirs, DOMINOES), 0)
	var hosts := _keeper(host)
	var clients := _keeper(client)
	var sat := func() -> bool:
		return hosts.state_of(peer) == S.DOMINO and hosts.state_of(1) == S.DOMINO and clients.local_state() == S.DOMINO and clients.state_of(1) == S.DOMINO
	if not await wait_until(sat, TIMEOUT_S):
		return both
	both.append(host)
	both.append(client)
	return both


func test_a_clients_deal_seats_both_on_both_peers() -> void:
	var both: Array[CoopSession] = await _seated()
	assert_eq(both.size(), 2, "the client dealt and both sat")
	if both.size() != 2:
		return
	var host: CoopSession = both[0]
	var client: CoopSession = both[1]
	var peer: int = net.peer_id(client)
	var hosts := _keeper(host)
	var clients := _keeper(client)
	assert_eq(hosts.table_peers(), [1, peer] as Array[int])
	assert_eq(DominoNight.of(host).deal_px, host.body(peer).global_position, "dealt where the client stands")
	assert_eq(host.body(1).inventory.count_id(DOMINOES) + host.body(peer).inventory.count_id(DOMINOES), 1, "the box is not spent")
	assert_true(await wait_until(func() -> bool: return clients.last_note == N.TABLE_SAT, TIMEOUT_S), "the client reads that it sat")
	assert_eq(hosts.last_note, N.TABLE_SAT, "and so does the host")
	assert_eq(_mark_of(host.body(peer)), "[::]", "the table's mark on the host")
	assert_eq(_mark_of(client.body(1)), "[::]", "and on the client")
	assert_eq(net.own_body(client).rest_state, S.DOMINO as int, "the client's own body stays put")
	assert_true(await wait_until(func() -> bool: return clients.table_count_text() == "2 de 2 jugando o durmiendo", TIMEOUT_S))
	assert_true(await wait_until(func() -> bool: return rates == ([rest_tuning.table_rate] as Array[float]), TIMEOUT_S), "the whole party at the table: the faster night")
	await wait_process_frames(2)
	assert_eq(clients.overlay.title_shown(), "Jugando dominó…", "the client's screen")
	assert_eq(clients.overlay.count_shown(), "2 de 2 jugando o durmiendo")


func test_a_clients_press_gets_both_up() -> void:
	var both: Array[CoopSession] = await _seated()
	assert_eq(both.size(), 2)
	if both.size() != 2:
		return
	var host: CoopSession = both[0]
	var client: CoopSession = both[1]
	var peer: int = net.peer_id(client)
	var hosts := _keeper(host)
	var clients := _keeper(client)
	clients.ask_wake()
	assert_true(await wait_until(func() -> bool: return hosts.state_of(1) == S.AWAKE and hosts.state_of(peer) == S.AWAKE, TIMEOUT_S), "both up on the host")
	assert_true(await wait_until(func() -> bool: return clients.local_state() == S.AWAKE and clients.state_of(1) == S.AWAKE, TIMEOUT_S), "and on the client")
	assert_eq(hosts.last_note, N.TABLE_BROKEN, "the host's player reads why")
	assert_true(await wait_until(func() -> bool: return clients.last_note == N.TABLE_BROKEN, TIMEOUT_S), "and so does the client's")
	assert_eq(_mark_of(client.body(1)), "", "no mark")
	assert_eq(_mark_of(host.body(peer)), "")
	assert_true(await wait_until(func() -> bool: return not rates.is_empty() and rates.back() == 1.0, TIMEOUT_S), "the night's own pace")
	assert_eq(DominoNight.of(host).deal_px, DominoNight.NO_POINT, "no game dealt")


func test_a_joiner_finds_the_table_sitting() -> void:
	var both: Array[CoopSession] = await _seated()
	assert_eq(both.size(), 2)
	if both.size() != 2:
		return
	var host: CoopSession = both[0]
	var client: CoopSession = both[1]
	var peer: int = net.peer_id(client)
	var joiner := await net.join(_setup)
	assert_not_null(joiner, "a second client joins mid-game")
	if joiner == null:
		return
	var joiners := _keeper(joiner)
	assert_true(await wait_until(func() -> bool: return joiners.state_of(1) == S.DOMINO and joiners.state_of(peer) == S.DOMINO, TIMEOUT_S), "the joiner hears who sits")
	assert_true(await wait_until(func() -> bool: return _mark_of(joiner.body(1)) == "[::]" and _mark_of(joiner.body(peer)) == "[::]", TIMEOUT_S), "with the table's marks")
	assert_eq(joiners.local_state(), S.AWAKE, "the joiner is on their feet")
	assert_true(await wait_until(func() -> bool: return joiners.count_text() == "2 de 3 durmiendo", TIMEOUT_S), "two of three count as asleep")
	assert_eq(_keeper(host).table_peers(), [1, peer] as Array[int], "the game goes on")


func test_a_full_game_lifts_both_and_the_crabs_line_reaches_both() -> void:
	var both: Array[CoopSession] = await _seated()
	assert_eq(both.size(), 2)
	if both.size() != 2:
		return
	var host: CoopSession = both[0]
	var client: CoopSession = both[1]
	var peer: int = net.peer_id(client)
	var hosts := _keeper(host)
	var games := DominoNight.of(host)
	var clients_game := DominoNight.of(client)
	var fish := host.spawn_pickup(FISH, 1, host.body(peer).position + Vector2(6.0, 0.0) * TILE)
	assert_true(await wait_until(func() -> bool: return _lying(client, FISH) == 1, TIMEOUT_S), "the client sees the fish")
	host.body(1).meters.morale = 40.0
	host.body(peer).meters.morale = 40.0
	# The host steps the night by hand: a full night's game, then dawn.
	hosts.set_physics_process(false)
	games.set_physics_process(false)
	for i: int in roundi(rest_tuning.full_night_s + 5.0):
		host.climate.time_of_day_s += 1.0
		hosts.step(1.0)
	host.climate.phase = DataEnums.DayPhase.DAWN
	host.climate.time_of_day_s = 0.0
	hosts.step(1.0)
	assert_eq(hosts.table_peers(), [] as Array[int], "dawn ends the game")
	assert_eq(hosts.last_note, N.TABLE_PLAYED)
	assert_eq(host.body(1).meters.morale, 100.0, "the host's player at the ceiling")
	assert_eq(host.body(peer).meters.morale, 100.0, "and the client's")
	assert_true(not is_instance_valid(fish) or fish.is_queued_for_deletion(), "the crabs took the fish")
	assert_eq(games.said, [DominoNight.FEAST_LINE] as Array[StringName], "the host reads the crabs' line")
	assert_true(await wait_until(func() -> bool: return clients_game.said == ([DominoNight.FEAST_LINE] as Array[StringName]), TIMEOUT_S), "and so does the client")
	assert_true(await wait_until(func() -> bool: return _lying(client, FISH) == 0, TIMEOUT_S), "the fish is gone on the client")
	assert_true(await wait_until(func() -> bool: return _keeper(client).last_note == N.TABLE_PLAYED, TIMEOUT_S), "the client reads how the night went")
	assert_true(await wait_until(func() -> bool: return net.own_body(client).meters.morale == 100.0, TIMEOUT_S), "the client's meter shows it")


static func _lying(session: CoopSession, item_id: StringName) -> int:
	var found: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and item.count > 0 and not item.is_queued_for_deletion():
			found += 1
	return found
