extends GutTest
## las-noventa-millas over the network (weather-daynight "The last tide"; escape-routes "The tide
## takes the bar"): real shells for a host and a client over ENet on localhost (ShellHarness), on a
## journey whose second and last stop is the final bar. Both peers build the same bar and the same
## board; the client's ground floods with the host's steps and its tide mark follows; at the last step
## the raft leaves with both players, each wherever they stand; a client that drops and joins again
## after a step finds the bar as far under as the host's. The 1-player cases are in
## test_las_noventa_millas_solo.gd.

const T := DataEnums.Terrain
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const SOLO := preload("res://tests/unit/test_las_noventa_millas_solo.gd")

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.final_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_bar(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_bar(shell) and SOLO.tide_of(shell) != null


# Yuni hosting and Papo, both on the final bar. [] on a timeout.
func _pair_on_the_bar() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_bar(host) and _on_the_bar(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the final bar")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func test_both_peers_build_the_same_bar_and_board() -> void:
	var pair := await _pair_on_the_bar()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var built: IslandLayout = host.island.built
	assert_eq(papo.island.built.size, built.size)
	var differ: int = 0
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if papo.session.terrain.terrain_at(cell) != host.session.terrain.terrain_at(cell):
				differ += 1
	assert_eq(differ, 0, "the same sand and flats on every cell")
	assert_eq(papo.island.built.poi_cells, built.poi_cells, "the same wrack line and piling")
	assert_eq(papo.island.built.signs.size(), built.signs.size(), "the same board")
	assert_eq(SOLO.tide_of(papo).bar_rings, SOLO.tide_of(host).bar_rings, "the same rings for the tide to climb")


func test_the_clients_ground_floods_with_the_hosts_steps() -> void:
	var pair := await _pair_on_the_bar()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var tide := SOLO.tide_of(host)
	var own := SOLO.tide_of(papo)
	var edge: Vector2i = SOLO.ring_cell(tide, 1)
	var middle: Vector2i = SOLO.middle_of(tide)
	assert_eq(papo.session.terrain.terrain_at(edge), T.BEACH)
	tide.advance_bar(180.0 - tide.bar_clock_s)
	assert_eq(tide.bar_step, 1)
	assert_true(await shells.wait(func() -> bool: return own.bar_step == 1, SYNC_S), "Papo hears the first step")
	assert_eq(papo.session.terrain.terrain_at(edge), T.SHALLOWS, "Papo's edge is under water too")
	assert_eq(papo.session.terrain.terrain_at(middle), T.BEACH, "and his middle dry")
	assert_almost_eq(own.bar_clock_s, 180.0, 1.0, "his clock set by the host's")
	papo.hud.refresh()
	var mark := papo.hud.get_node_or_null(NodePath(TideMark.NAME)) as TideMark
	assert_not_null(mark)
	if mark != null:
		assert_true(mark.flooding)
		assert_eq(mark.pips_lit, 2, "Papo's tide mark: two steps to come")
	var sent: int = tide.sent_count
	await wait_seconds(0.5)
	assert_eq(own.bar_step, 1, "a client never takes a step of its own")
	assert_eq(tide.sent_count, sent, "nothing more is sent between steps")


func test_at_the_last_step_the_raft_leaves_with_both() -> void:
	var pair := await _pair_on_the_bar()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	host.island.beach_raft(60.0)
	papo.island.beach_raft(60.0)
	var papo_peer: int = shells.peer_id(papo)
	var routes := SOLO.routes_of(host)
	var own_routes := SOLO.routes_of(papo)
	var tide := SOLO.tide_of(host)
	tide.advance_bar(360.0 - tide.bar_clock_s)
	assert_true(routes.has_left(1), "Yuni leaves with the tide")
	assert_true(routes.has_left(papo_peer), "and Papo, wherever he stood")
	assert_true(await shells.wait(func() -> bool: return own_routes.has_left(papo_peer) and own_routes.has_left(1), SYNC_S), "Papo's screen sees both go")
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(papo.session, papo_peer) != null, SYNC_S), "Papo rides the last crossing")


func test_a_client_back_after_a_step_finds_the_bar_as_far_under() -> void:
	var pair := await _pair_on_the_bar()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var tide := SOLO.tide_of(host)
	tide.advance_bar(270.0 - tide.bar_clock_s)
	assert_eq(tide.bar_step, 2)
	var old_id: int = shells.peer_id(papo)
	assert_true(await shells.wait(func() -> bool: return SOLO.tide_of(papo).bar_step == 2, SYNC_S), "Papo hears both steps")
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		return shells.peer_id(papo) != old_id and _on_the_bar(papo) and SOLO.tide_of(papo).bar_step == 2
	assert_true(await shells.wait(back, LAND_S), "back on the bar, Papo finds two steps taken")
	if not back.call():
		return
	var differ: int = 0
	for cell: Vector2i in tide.bar_rings:
		if papo.session.terrain.terrain_at(cell) != host.session.terrain.terrain_at(cell):
			differ += 1
	assert_eq(differ, 0, "his ground as far under as the host's")
	assert_almost_eq(SOLO.tide_of(papo).bar_clock_s, tide.bar_clock_s, 2.0, "and his clock with it")
