extends GutTest
## a-oscuras-se-carga over ENet on localhost, in whole shells (ShellHarness): while the host waits for the dark, a
## friend's screen stays dark until the island is there, whatever they press, and a newcomer holds nobody.

const TIMEOUT_S: float = 8.0
# Building an island three times over in one process, on a busy machine.
const LANDING_S: float = 30.0

var net: ShellHarness


func before_each() -> void:
	net = ShellHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


# Yuni and Papo at sea on one raft, Yuni's screen taking the whole second to get dark.
func _at_sea() -> Array[GameShell]:
	var host := net.add_host("Yuni", func() -> int: return 21)
	var papo: GameShell = await net.join_lobby("Papo")
	assert_not_null(papo)
	assert_true(await net.begin_run())
	host.travel.is_dimming = func() -> bool: return true
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	var riders: Array[PlayerBody] = [host.session.body(1), host.session.body(net.peer_id(papo))]
	routes._send_off(routes._route(&"raft"), host.session.body(1).position, riders)
	(Crossing.under_way(host.session)[0]).plan = CrossingPlan.create(600.0)
	assert_true(await wait_until(func() -> bool: return Crossing.ridden_by(papo.session, 1) != null and not papo.fade.is_busy(), TIMEOUT_S))
	return [host, papo] as Array[GameShell]


# Ends the crossing and returns how clear Papo's screen got between the first dark and the island.
func _land(pair: Array[GameShell], pressing: bool) -> float:
	var papo: GameShell = pair[1]
	Crossing.ridden_by(pair[0].session, 1).advance(700.0)
	assert_true(await wait_until(func() -> bool: return papo.fade.is_busy(), TIMEOUT_S))
	var darkest: float = 0.0
	var clearest: float = 1.0
	var until: int = Time.get_ticks_msec() + int(LANDING_S * 1000.0)
	while papo.travel.islands_reached < 2 and Time.get_ticks_msec() < until:
		if pressing:
			papo.fade.skip()
		darkest = maxf(darkest, papo.fade.alpha)
		if darkest >= 1.0:
			clearest = minf(clearest, papo.fade.alpha)
		await get_tree().process_frame
	assert_eq(papo.travel.islands_reached, 2, "they land")
	assert_eq(darkest, 1.0)
	return clearest


func test_a_friends_screen_stays_dark_until_the_island_is_there() -> void:
	var pair := await _at_sea()
	assert_eq(await _land(pair, false), 1.0)
	assert_true(await wait_until(func() -> bool: return not pair[1].fade.is_busy(), TIMEOUT_S), "and clears on it")


func test_a_press_does_not_bring_the_old_sea_back() -> void:
	var pair := await _at_sea()
	assert_eq(await _land(pair, true), 1.0)
	assert_true(await wait_until(func() -> bool: return pair[1].fade.skip(), TIMEOUT_S), "on the island a press skips as ever")


func test_a_newcomer_in_that_moment_holds_nobody() -> void:
	var pair := await _at_sea()
	# Held open for as long as Chela takes to come in.
	Crossing.ridden_by(pair[0].session, 1).advance(700.0)
	pair[0].travel._due_ms = Time.get_ticks_msec() + 4000
	var chela := net.add_client("Chela")
	assert_true(await wait_until(func() -> bool: return pair[0].session.roster.size() == 3, TIMEOUT_S))
	assert_eq(pair[0].travel.islands_reached, 1, "she came in before the island")
	for shell: GameShell in [pair[0], pair[1], chela]:
		assert_true(await wait_until(func() -> bool: return shell.travel != null and shell.travel.islands_reached == 2, LANDING_S), "all three land")
	var id: int = net.peer_id(chela)
	for shell: GameShell in [pair[0], pair[1], chela]:
		assert_true(await wait_until(func() -> bool: return shell.session.body(id) != null and not shell.session.body(id).left_island, TIMEOUT_S), "and she is ashore")
