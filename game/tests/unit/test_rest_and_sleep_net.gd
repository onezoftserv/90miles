extends GutTest
## rest-and-sleep over ENet on localhost (NetHarness), a host and one client by a fire at night:
## the client asks to lie down and the host decides; every peer hears who sleeps ("1 de 2
## durmiendo"); the host's time runs faster only while both sleep; a threat wakes both at once and
## the client is told why; and a client's own idea of who rests reaches no one.

const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(72.0, 56.0), Vector2(104.0, 56.0), Vector2(136.0, 56.0)]
const TIMEOUT_S: float = 5.0
const S := RestKeeper.State
const N := RestKeeper.Note

var net: NetHarness
var tuning: RestTuning = RestTuning.standard()
var rates: Array[float] = []
var threat: bool = false
var fire: Node2D


func before_each() -> void:
	net = NetHarness.new(self)
	rates.clear()
	threat = false
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	fire = Node2D.new()
	add_child_autofree(fire)
	fire.global_position = SPAWNS[0]
	fire.add_to_group(PlayerBody.FIRE_GROUP)


func after_each() -> void:
	Engine.time_scale = 1.0
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return threat
	session.add_child(keeper)
	keeper.setup(session)


func _keeper(session: CoopSession) -> RestKeeper:
	return session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


func test_the_party_sleeps_together_and_a_threat_wakes_both() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var hosts := _keeper(host)
	var clients := _keeper(client)
	# A client's own idea of who rests is its own: the host hears nothing of it.
	clients.apply_rest(PackedInt32Array([1, peer]), PackedByteArray([S.SLEEP, S.SLEEP]), 2, 2)
	await wait_physics_frames(5)
	assert_eq(hosts.state_of(peer), S.AWAKE)
	assert_eq(hosts.state_of(1), S.AWAKE)
	assert_eq(rates, [] as Array[float])
	clients.apply_rest(PackedInt32Array(), PackedByteArray(), 0, 2)
	# The client asks; the host lets its player lie down and tells every peer.
	clients.ask_rest()
	assert_true(await wait_until(func() -> bool: return hosts.state_of(peer) == S.SLEEP, TIMEOUT_S), "the host lays the client's player down")
	assert_true(await wait_until(func() -> bool: return clients.local_state() == S.SLEEP, TIMEOUT_S), "and the client hears it")
	assert_eq(host.body(peer).rest_state, S.SLEEP)
	assert_eq(net.own_body(client).rest_state, S.SLEEP, "the client's own body lies still in its prediction")
	assert_eq(clients.count_text(), "1 de 2 durmiendo")
	assert_false(hosts.all_asleep())
	await wait_physics_frames(5)
	# con-un-ojo-abierto: the host's player is up, so the client's sees the island meanwhile.
	assert_true(clients.waits_for_friends())
	assert_false(hosts.waits_for_friends(), "nor whoever is up")
	assert_eq(clients.overlay.title_shown(), "Con un ojo abierto…")
	assert_true(clients.overlay.table_shown(), "its lines in a window, not over a cover")
	assert_eq(rates, [] as Array[float], "one of two asleep: the night keeps its pace")
	assert_not_null(client.body(1), "the client holds the host's body")
	assert_not_null(client.body(peer).get_node_or_null(NodePath(RestKeeper.MARK_NAME)), "the mark on the client")
	assert_not_null(host.body(peer).get_node_or_null(NodePath(RestKeeper.MARK_NAME)), "and on the host")
	# The host's own player lies down too: everyone sleeps, time runs faster.
	hosts.ask_rest()
	assert_eq(hosts.state_of(1), S.SLEEP)
	assert_true(await wait_until(func() -> bool: return rates == ([tuning.sleep_rate] as Array[float]), TIMEOUT_S), "both asleep: the faster night")
	assert_true(await wait_until(func() -> bool: return clients.count_text() == "2 de 2 durmiendo", TIMEOUT_S))
	assert_eq(client.body(1).rest_state, S.SLEEP, "the client sees the host's player asleep")
	assert_true(await wait_until(func() -> bool: return clients.overlay.title_shown() == "Durmiendo…", TIMEOUT_S), "everybody sleeps: the eyes close")
	assert_false(clients.waits_for_friends())
	assert_false(clients.overlay.table_shown())
	# A threat: both up at once, the ordinary pace, and the client is told why.
	threat = true
	assert_true(await wait_until(func() -> bool: return clients.local_state() == S.AWAKE and hosts.local_state() == S.AWAKE, TIMEOUT_S), "both wake")
	assert_eq(rates, [tuning.sleep_rate, 1.0] as Array[float])
	assert_eq(hosts.last_note, N.WOKE_THREAT)
	assert_true(await wait_until(func() -> bool: return clients.last_note == N.WOKE_THREAT, TIMEOUT_S), "the client reads what woke it")
	assert_eq(net.own_body(client).rest_state, S.AWAKE)
	assert_null(client.body(peer).get_node_or_null(NodePath(RestKeeper.MARK_NAME)))
	# Under the threat the host refuses, and says so to the client alone.
	clients.ask_rest()
	assert_true(await wait_until(func() -> bool: return clients.last_note == N.THREAT, TIMEOUT_S), "refused, with the reason")
	assert_eq(hosts.state_of(peer), S.AWAKE)
	assert_eq(hosts.last_note, N.WOKE_THREAT, "the host's own player was told nothing new")


## te-sacude: the client reads the name of whoever woke them, which only the host knows.
func test_a_client_reads_which_companion_shook_them_awake() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var hosts := _keeper(host)
	var clients := _keeper(client)
	hosts.shaken_by = &"marisol"
	hosts.tell(net.peer_id(client), N.MATE_DRY)
	assert_true(await wait_until(func() -> bool: return clients.last_note == N.MATE_DRY, TIMEOUT_S))
	assert_string_starts_with(clients.note_text(N.MATE_DRY), "Marisol te sacude")
	assert_eq(hosts.last_note, N.NONE, "told to that client alone")


func test_a_client_moving_wakes_only_itself() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var hosts := _keeper(host)
	var clients := _keeper(client)
	host.body(peer).meters.energy = 20.0
	hosts.ask_rest()
	clients.ask_rest()
	assert_true(await wait_until(func() -> bool: return hosts.all_asleep() and clients.local_state() == S.SLEEP, TIMEOUT_S))
	# el-sueno-cunde: the client watches its own energy fill as the host gives it.
	assert_true(await wait_until(func() -> bool: return clients.overlay.energy_shown() > 20.3 and clients.overlay.energy_shown() < 30.0, TIMEOUT_S), "a client's bar fills over its closed eyes")
	clients.ask_wake()
	assert_true(await wait_until(func() -> bool: return hosts.state_of(peer) == S.AWAKE and clients.local_state() == S.AWAKE, TIMEOUT_S), "the client is up")
	assert_eq(hosts.state_of(1), S.SLEEP, "the host's player sleeps on")
	assert_true(await wait_until(func() -> bool: return rates.back() == 1.0, TIMEOUT_S), "but the night is back to its pace")
	assert_true(await wait_until(func() -> bool: return clients.count_text() == "1 de 2 durmiendo", TIMEOUT_S))
	# el-sueno-que-paga: the client knows how much of the night it slept, as the host counted it.
	assert_gt(hosts.slept_s(peer), 0.0)
	assert_almost_eq(clients.night_slept_s(), hosts.slept_s(peer), 0.001)


## la-espera: by day beside a raft that waits for the dark, one resting does not hurry the other.
func test_the_day_goes_by_only_when_both_wait() -> void:
	var by_day := func(session: CoopSession) -> void:
		_setup(session)
		session.climate.phase = DataEnums.DayPhase.DAY
		session.climate.time_of_day_s = 100.0
		var ground := GridTerrain.new()
		ground.set_shaded(Rect2i(0, 0, 40, 40))
		session.terrain = ground
		_keeper(session).wait_source = func() -> bool: return true
	var host := net.add_host(by_day)
	var client := await net.join(by_day)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var hosts := _keeper(host)
	var clients := _keeper(client)
	clients.ask_rest()
	assert_true(await wait_until(func() -> bool: return clients.local_state() == S.WAIT, TIMEOUT_S), "the client lies down to wait")
	assert_eq(clients.count_text(), "1 de 2 descansando")
	# te-esperan: the one lying down reads who is missing; the one still up reads that they are waited for.
	assert_eq(clients.waiting_text(), "1 de 2 descansando. Falta %s" % client.player_name(1))
	assert_true(await wait_until(func() -> bool: return hosts.asleep == 1 and hosts.needed == 2, TIMEOUT_S))
	# quien-fue: with two it is the friend, by name.
	var friend: String = host.player_name(net.peer_id(client))
	assert_eq(hosts.hint_text(), "%s descansa. [R] y el tiempo vuela" % friend)
	assert_eq(RunHud.state_word(host.body(net.peer_id(client)), false), TeammateBlock.RESTING_WORD, "their row says it too")
	var shaded: TerrainQuery = host.body(1).terrain
	var sunny := GridTerrain.new()
	sunny.set_shaded(Rect2i(40, 40, 1, 1))
	host.body(1).terrain = sunny
	assert_eq(hosts.hint_text(), "%s descansa. [R] bajo techo" % friend, "out in the sun: where to join them")
	hosts._states[net.peer_id(client)] = S.DOMINO
	assert_eq(hosts.hint_text(), "1 de 2 descansan. [R] bajo techo", "somebody at the table does not lie down: they are counted")
	hosts._states[net.peer_id(client)] = S.WAIT
	# cinco-dias-despues: with no roof on the island, a friend who lies in the shade lies in the pit they dug.
	var no_roof := GridTerrain.new()
	no_roof.shade_by_structure(Vector2i(40, 40), true)
	host.body(1).terrain = no_roof
	assert_eq(hosts.hint_text(), "%s descansa. [R] en el hueco" % friend)
	host.body(1).terrain = shaded
	await wait_physics_frames(5)
	assert_eq(rates, [] as Array[float], "the host's player is still at work: the day keeps its pace")
	hosts.ask_rest()
	assert_true(await wait_until(func() -> bool: return rates == ([tuning.sleep_rate] as Array[float]), TIMEOUT_S), "both wait: the faster day")
	clients.ask_wake()
	assert_true(await wait_until(func() -> bool: return rates == ([tuning.sleep_rate, 1.0] as Array[float]), TIMEOUT_S), "one up: the ordinary pace")


## mientras-duerme: the client is told what it had slept of this night as it lies down and as it gets up, and while it
## sleeps its own clock counts on from there; and the moment the fast night slows down the host sends everybody its hour.
func test_a_client_knows_what_it_slept_and_takes_the_hosts_hour_when_the_night_slows_down() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var hosts := _keeper(host)
	var clients := _keeper(client)
	hosts._slept_s[peer] = 60.0
	clients.ask_rest()
	assert_true(await wait_until(func() -> bool: return clients.local_state() == S.SLEEP, TIMEOUT_S))
	assert_between(clients.night_slept_s(), 60.0, 65.0, "what it slept before it got up counts")
	client.climate.time_of_day_s += 20.0
	assert_between(clients.night_slept_s(), 80.0, 85.0, "and goes on with its own clock")
	hosts.ask_rest()
	assert_true(await wait_until(func() -> bool: return rates == ([tuning.sleep_rate] as Array[float]), TIMEOUT_S))
	host.sky = WorldSky.from_catalog(GameState.content)
	host._resync_left_s = 1.0
	hosts.ask_wake()
	assert_eq(rates.back(), tuning.sleep_rate)
	assert_true(await wait_until(func() -> bool: return rates.back() == 1.0, TIMEOUT_S))
	assert_gt(host._resync_left_s, 1.0, "the hour went out with it, before its turn")
	clients.ask_wake()
	assert_true(await wait_until(func() -> bool: return clients.local_state() == S.AWAKE, TIMEOUT_S))
	var slept: float = hosts.slept_s(peer)
	assert_almost_eq(clients.night_slept_s(), slept, 0.01)
	client.climate.time_of_day_s += 20.0
	assert_almost_eq(clients.night_slept_s(), slept, 0.01, "awake, no more of it is slept")
