extends GutTest
## coop-networking "Looks in the lobby" (openspec change cuatro-en-la-balsa), a host and clients over ENet on
## localhost (NetHarness): everybody aboard hears how the others look, hears it again when one picks another
## look, and the run spawns them so. The 1-player case is in test_cuatro_en_la_balsa.gd.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const WOMAN: String = "body_woman:1:hair_3"
const MAN: String = "body_man:2:hair_5"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func _host() -> CoopSession:
	return net.add_host(func(session: CoopSession) -> void:
		session.spawn_points = SPAWNS.duplicate()
		session.local_name = "Yuni"
		session.local_pinta = MAN, true, true)


func test_everybody_hears_the_looks_and_the_run_keeps_them() -> void:
	var host := _host()
	var papo := await net.join_lobby("Papo")
	var dayana := await net.join_lobby("Dayana")
	assert_not_null(papo)
	assert_not_null(dayana)
	if papo == null or dayana == null:
		return
	dayana.change_pinta(WOMAN)
	var her: int = net.peer_id(dayana)
	var expected: Dictionary[int, Array] = {1: [0, MAN], net.peer_id(papo): [1, ""], her: [2, WOMAN]}
	for session: CoopSession in [host, papo, dayana]:
		assert_true(await wait_until(func() -> bool: return session.looks_aboard() == expected, TIMEOUT_S), "%s" % session.looks_aboard())
	assert_true(host.begin_run())
	assert_true(await wait_until(func() -> bool: return papo.peer_ids().size() == 3, TIMEOUT_S))
	for peer_id: int in expected:
		assert_eq(papo.body(peer_id).look_slot, expected[peer_id][0], "spawned in the slot the lobby showed")
	assert_eq(host.looks_aboard(), {} as Dictionary[int, Array], "the bodies carry them now")


func test_running_through_the_looks_does_not_flood_the_others() -> void:
	var host := _host()
	var papo := await net.join_lobby("Papo")
	var dayana := await net.join_lobby("Dayana")
	assert_not_null(papo)
	assert_not_null(dayana)
	if papo == null or dayana == null:
		return
	assert_true(await wait_until(func() -> bool: return papo.roster.size() == 3, TIMEOUT_S))
	watch_signals(papo)
	for i: int in 40:
		dayana.change_pinta(WOMAN if i % 2 == 0 else MAN)
	assert_true(await wait_until(func() -> bool: return papo.looks_aboard().get(net.peer_id(dayana), []) == [2, MAN], TIMEOUT_S))
	await wait_seconds(0.4)
	assert_lte(get_signal_emit_count(papo, "roster_updated"), 3, "forty picks, a few messages")
	assert_eq(host.pinta_of(net.peer_id(dayana)), MAN)
