extends GutTest
## cual-es-cual (coop-networking "Looks in the lobby", "Each friend keeps their place", art-pass "Player look slots"), a host
## and clients over ENet on localhost (NetHarness): a friend who leaves the lobby changes nobody else, comes back as
## who they were, tonight or another night, and the run spawns everybody as the lobby showed them.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0

var net: NetHarness
var ids: Dictionary[String, PlayerIdentity] = {}


func before_each() -> void:
	NetManager.start_solo()
	net = NetHarness.new(self)
	ids.clear()
	for who: String in ["Yuni", "Papo", "Dayana", "Tito", "Chela"]:
		ids[who] = PlayerIdentity.create()


func after_each() -> void:
	net.teardown()
	NetManager.leave()


func _as(who: String, pinta: String = "") -> Callable:
	return func(session: CoopSession) -> void:
		session.spawn_points = SPAWNS.duplicate()
		session.local_name = who
		session.local_identity = ids[who]
		session.local_pinta = pinta


func _join(who: String, pinta: String = "") -> CoopSession:
	var session := net.add_client(_as(who, pinta))
	var host: CoopSession = net.sessions[0]
	var listed: bool = await wait_until(func() -> bool: return host.roster.values().has(who), TIMEOUT_S)
	assert_true(listed, "%s is in the lobby" % who)
	return session


# Each name aboard and the place its player has, as `session` hears it.
func _places(session: CoopSession) -> Dictionary[String, int]:
	var found: Dictionary[String, int] = {}
	var looks: Dictionary[int, Array] = session.looks_aboard()
	for peer_id: int in session.roster:
		found[session.roster[peer_id]] = looks.get(peer_id, [-1])[0]
	return found


func _settled(places: Dictionary[String, int], what: String) -> void:
	for session: CoopSession in net.sessions:
		if is_instance_valid(session):
			assert_true(await wait_until(func() -> bool: return _places(session) == places, TIMEOUT_S), "%s: %s, not %s" % [what, _places(session), places])


func test_who_leaves_the_lobby_changes_nobody_and_comes_back_as_they_were() -> void:
	var host := net.add_host(_as("Yuni"), true, true)
	var papo := await _join("Papo")
	await _join("Dayana")
	await _join("Tito")
	await _settled({"Yuni": 0, "Papo": 1, "Dayana": 2, "Tito": 3} as Dictionary[String, int], "as they came")
	net.drop(papo)
	await _settled({"Yuni": 0, "Dayana": 2, "Tito": 3} as Dictionary[String, int], "nobody moves up")
	await _join("Papo")
	await _settled({"Yuni": 0, "Papo": 1, "Dayana": 2, "Tito": 3} as Dictionary[String, int], "back in his own clothes")
	assert_true(host.begin_run())
	for peer_id: int in host.peer_ids():
		assert_eq(host.body(peer_id).look_slot, {"Yuni": 0, "Papo": 1, "Dayana": 2, "Tito": 3}[host.player_name(peer_id)], host.player_name(peer_id))


func test_a_newcomer_takes_the_place_of_nobody_who_is_only_away() -> void:
	net.add_host(_as("Yuni"), true, true)
	var papo := await _join("Papo")
	net.drop(papo)
	await _settled({"Yuni": 0} as Dictionary[String, int], "Papo left")
	await _join("Dayana")
	await _settled({"Yuni": 0, "Dayana": 2} as Dictionary[String, int], "his place waits for him")
	await _join("Tito")
	var chela := await _join("Chela")
	await _settled({"Yuni": 0, "Dayana": 2, "Tito": 3, "Chela": 1} as Dictionary[String, int], "until there is no other")
	net.drop(chela)
	await _settled({"Yuni": 0, "Dayana": 2, "Tito": 3} as Dictionary[String, int], "Chela left")
	await _join("Papo")
	await _settled({"Yuni": 0, "Papo": 1, "Dayana": 2, "Tito": 3} as Dictionary[String, int], "and it is free again")


func test_another_night_each_has_the_place_they_had() -> void:
	var before: Dictionary[String, int] = {ids["Papo"].id: 2, ids["Dayana"].id: 1, ids["Tito"].id: 2}
	net.add_host(func(session: CoopSession) -> void:
		_as("Yuni").call(session)
		session.looks_before.assign(before), true, true)
	await _join("Dayana")
	await _join("Papo")
	await _settled({"Yuni": 0, "Papo": 2, "Dayana": 1} as Dictionary[String, int], "whatever the order they come in")
	await _join("Tito")
	await _settled({"Yuni": 0, "Papo": 2, "Dayana": 1, "Tito": 3} as Dictionary[String, int], "of two who had the same, the first one in has it")


# Tito stayed home tonight: his place goes to the new friend before that of Papo, who is only out for a moment.
func test_whoever_stepped_out_is_waited_for_before_whoever_is_not_here_tonight() -> void:
	var before: Dictionary[String, int] = {ids["Papo"].id: 1, ids["Dayana"].id: 2, ids["Tito"].id: 3}
	net.add_host(func(session: CoopSession) -> void:
		_as("Yuni").call(session)
		session.looks_before.assign(before), true, true)
	var papo := await _join("Papo")
	await _join("Dayana")
	net.drop(papo)
	await _settled({"Yuni": 0, "Dayana": 2} as Dictionary[String, int], "Papo stepped out")
	await _join("Chela")
	await _settled({"Yuni": 0, "Dayana": 2, "Chela": 3} as Dictionary[String, int], "she is new")
	await _join("Papo")
	await _settled({"Yuni": 0, "Papo": 1, "Dayana": 2, "Chela": 3} as Dictionary[String, int], "back in his own clothes")


func test_the_run_spawns_the_heads_the_lobby_showed() -> void:
	# The host picked the usual hair of the second place, and the third that of the host's.
	var host := net.add_host(_as("Yuni", "body_woman:1:hair_6"), true, true)
	await _join("Papo")
	var dayana := await _join("Dayana", "body_woman:0:hair_0")
	assert_true(await wait_until(func() -> bool: return dayana.looks_aboard().size() == 3, TIMEOUT_S))
	var shown: Dictionary[int, Array] = dayana.looks_aboard()
	var hairs: Array[StringName] = CrewLooks.hairs(shown)
	assert_eq(hairs.size(), 3)
	for i: int in 3:
		for j: int in i:
			assert_ne(hairs[i], hairs[j], "three heads: %s" % [shown])
	assert_true(host.begin_run())
	assert_true(await wait_until(func() -> bool: return dayana.peer_ids().size() == 3, TIMEOUT_S))
	for peer_id: int in shown:
		assert_eq([dayana.body(peer_id).look_slot, dayana.body(peer_id).pinta], shown[peer_id], "as the lobby showed them")
	# Whoever comes with the run begun is told apart too: the fourth place's usual hair is free, the picked one is not.
	var tito := await net.join(_as("Tito"))
	assert_not_null(tito)
	if tito != null:
		var his: PlayerBody = host.body(net.peer_id(tito))
		assert_eq(his.look_slot, 3)
		assert_false(hairs.has(CrewLooks.hair_in(his.look_slot, his.pinta)))
