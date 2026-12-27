extends GutTest
## anima and la-promesa over ENet on localhost (NetHarness): a dead client asks the host, the host
## decides, and every peer is told what to draw; a living client's ask is not answered; and a
## promise made on the host for a client's player shows on that client's own meters and to a
## player who joins later.

const TIMEOUT_S: float = 6.0
const A := Anima.Act

var net: NetHarness
var heard: Dictionary[String, Array] = {}


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	heard.clear()


func after_each() -> void:
	net.teardown()


func _listen(session: CoopSession, key: String) -> void:
	heard[key] = []
	session.anima_shown.connect(func(peer_id: int, act: int, at: Vector2, to: Vector2) -> void: heard[key].append([peer_id, act, at, to]))


func test_a_dead_client_points_and_every_peer_sees_it() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	_listen(host, "host")
	_listen(client, "client")
	var id: int = net.peer_id(client)
	var mine := net.own_body(client)
	var at: Vector2 = host.body(CoopSession.HOST_ID).position + Vector2(16.0, 0.0)
	# Alive: the ask is not answered.
	client.ask_anima(A.POINT, at)
	await wait_process_frames(10)
	assert_eq(heard["host"].size(), 0)
	host.body(id).meters._die(DeathCause.OTHER)
	assert_true(await wait_until(func() -> bool: return mine.meters.dead, TIMEOUT_S))
	client.ask_anima(A.POINT, at)
	assert_true(await wait_until(func() -> bool: return heard["client"].size() == 1, TIMEOUT_S), "the client is told")
	assert_eq(heard["host"].size(), 1, "the host drew it too")
	assert_eq(heard["client"][0], [id, A.POINT, at, at])
	# Asking again at once is not answered: the host keeps the cooldown.
	client.ask_anima(A.POINT, at)
	await wait_process_frames(10)
	assert_eq(heard["host"].size(), 1)
	# (`show_anima` is an authority RPC: the engine itself refuses one sent by a client.)


func test_a_promise_made_on_the_host_reaches_the_players_own_peer_and_a_joiner() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var tuning := PromesaTuning.standard()
	var id: int = net.peer_id(client)
	var mine := net.own_body(client)
	assert_eq(mine.meters.health_max, 100.0)
	assert_true(host.body(id).meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max))
	assert_true(await wait_until(func() -> bool: return mine.meters.promise == SurvivalMeters.Promise.OWED, TIMEOUT_S), "the mark on the client's own HUD")
	assert_true(await wait_until(func() -> bool: return mine.meters.health_max == 100.0 - tuning.health_cost, TIMEOUT_S))
	assert_lte(mine.meters.health, mine.meters.health_max)
	var late := await net.join()
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return late.body(id) != null and late.body(id).meters.promise == SurvivalMeters.Promise.OWED, TIMEOUT_S), "a joiner sees it")
	assert_eq(late.body(id).meters.health_max, 100.0 - tuning.health_cost)
	# Kept on the host: the client hears it.
	host.body(id).meters.solo = true
	host.body(id).meters.harm(500.0, DeathCause.OTHER)
	assert_true(await wait_until(func() -> bool: return mine.meters.promise == SurvivalMeters.Promise.KEPT, TIMEOUT_S))
	assert_false(mine.meters.dead)


func test_a_client_on_the_next_shore_points_for_the_friend_who_stayed() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	_listen(host, "host")
	_listen(client, "client")
	var id: int = net.peer_id(client)
	var at: Vector2 = host.body(CoopSession.HOST_ID).position + Vector2(16.0, 0.0)
	for peer: CoopSession in [host, client]:
		IslandArrival.hold(peer.body(id))
	client.ask_anima(A.POINT, at)
	assert_true(await wait_until(func() -> bool: return heard["client"].size() == 1 and heard["host"].size() == 1, TIMEOUT_S), "both draw it")
	assert_eq(heard["host"][0], [id, A.POINT, at, at])
