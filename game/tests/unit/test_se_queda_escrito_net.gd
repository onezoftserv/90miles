extends GutTest
## se-queda-escrito with a host and a client over ENet on localhost, in real shells: somebody who knows every
## way off names them all (Tomás as he lands, the lookout), and both libretas keep them, and that of a friend
## who joins later.

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node(WayOut.ROUTES_PATH) as IslandRoutes


func test_what_he_names_is_written_in_both_libretas_and_in_a_later_friends() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	assert_true(await shells.begin_run())
	assert_true(_routes(papo).has_untold(), "there is a way off to look for")
	var found: Array[StringName] = _routes(host).reveal_all()
	assert_gt(found.size(), 0)
	assert_eq(_routes(host).told, found, "the host's libreta has them")
	assert_true(await shells.wait(func() -> bool: return _routes(papo).told == found), "and the friend's: %s" % [_routes(papo).told])
	assert_eq(papo.hud.way_out_lines(), host.hud.way_out_lines(), "both read the same page")
	assert_false(_routes(papo).has_untold(), "nothing left to look for")
	var late := shells.add_client("Tita")
	assert_true(await shells.wait(func() -> bool: return late.flow == GameShell.Flow.RUN and late.session != null and _routes(late).told == found), "and so has a friend who came after")
