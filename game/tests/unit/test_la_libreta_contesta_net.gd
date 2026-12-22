extends GutTest
## la-libreta-contesta with a host and a client over ENet on localhost, in real shells: a way off found
## on the island is written in both libretas, and in a friend's who joins after it was found.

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


func test_what_was_found_is_written_for_the_friend_there_and_the_one_who_comes_later() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	assert_true(await shells.begin_run())
	var found: StringName = &""
	for route: RouteData in _routes(host).offered:
		if not route.starts_discovered and not _routes(host).hint_of(route.id).is_empty():
			found = route.id
	assert_ne(found, &"", "the sandbar has another way off")
	_routes(host)._tell_found(found)
	assert_true(await shells.wait(func() -> bool: return _routes(papo).told.has(found)), "the client's libreta has it")
	assert_eq(papo.hud.way_out_lines(), host.hud.way_out_lines(), "both read the same page")
	var late := shells.add_client("Tita")
	assert_true(await shells.wait(func() -> bool: return late.flow == GameShell.Flow.RUN and late.session != null and _routes(late).told.has(found)), "and so has a friend who came after")
