extends GutTest
## quien-viaja-con-quien (coop-networking "Names aboard are told apart"): over loopback, a friend removed
## from the run leaves the names aboard, and joins again under their own.

const SYNC_S: float = 10.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	get_tree().paused = false
	NetManager.leave()


func test_a_removed_friend_joins_again_under_their_own_name() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	var yeny := await shells.join_lobby("Yeny")
	assert_true(await shells.begin_run(), "in the run")
	var old: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old), SYNC_S))
	host.session._remove_player(old)
	assert_true(await shells.wait(func() -> bool: return not yeny.session.roster.has(old), SYNC_S), "off the others' list too")
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.body(shells.peer_id(papo)) != null, SYNC_S))
	var now: int = shells.peer_id(papo)
	assert_eq(host.session.player_name(now), "Papo")
	assert_false(host.session.roster.has(old), "off the host's list")
	assert_true(await shells.wait(func() -> bool: return yeny.session.player_name(now) == "Papo", SYNC_S), "and Yeny reads Papo")
