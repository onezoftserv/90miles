extends GutTest
## el-mismo-final (endings-progression "Every peer reads the same ending"), a host, a client and a player
## who joined late, in real shells over ENet (ShellHarness) on a short journey's last island: Tomás has
## asked to stay there. Yuni and Papo leave on the raft; Tito stays with him and dies on the sand, which
## ends the run with Tomás still on the island. He stayed of his own will, so all three read his wave.
## Before, the clients counted him lost and left it out. The host has read this ending in an earlier run
## (cada-llegada-su-cuento): all three read its second telling, the late joiner too.

const LAST: StringName = &"coast_cay"
const TOMAS: StringName = &"tomas"
const LANDED: String = "ending_los_que_llegamos"
const LAND_S: float = 40.0
const SYNC_S: float = 10.0

var shells: ShellHarness


func before_each() -> void:
	ShortJourney.use()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ShortJourney.restore()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func test_everybody_reads_that_tomas_stayed() -> void:
	# The host's profile, as the harness is about to open it.
	Perfil.load_from(Perfil.path_beside(UserTmp.path("test_shell_harness_host.cfg"))).keep_ending(LANDED)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	host.travel.travel(LAST)
	var here := func(s: GameShell) -> bool:
		return s.flow == GameShell.Flow.RUN and s.travel != null and s.travel.history.current_id() == LAST and is_instance_valid(s.island) and s.session.body(shells.peer_id(s)) != null
	assert_true(await shells.wait(func() -> bool: return here.call(host) and here.call(papo), LAND_S), "both on the last island")
	CompanionKeeper.of(host.session)._join(TOMAS, host.session.body(1).global_position)
	var tito := shells.add_client("Tito")
	tito.session.sky = null
	assert_true(await shells.wait(func() -> bool: return here.call(tito), LAND_S), "Tito joins there")
	shells.silence_input()
	var three: Array[GameShell] = [host, papo, tito]
	var told := func() -> bool: return three.all(func(s: GameShell) -> bool: return CompanionKeeper.of(s.session).has_joined(TOMAS))
	assert_true(await shells.wait(told, SYNC_S), "all three know he is with the party")
	for shell: GameShell in three:
		shell.island.beach_raft(100.0)
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var tito_peer: int = shells.peer_id(tito)
	routes._send_off(raft, host.session.body(1).global_position, [host.session.body(1), host.session.body(shells.peer_id(papo))] as Array[PlayerBody])
	var path := NodePath(Crossing.node_name_for(0))
	var sailing := func() -> bool: return three.all(func(s: GameShell) -> bool: return s.session.has_node(path) and (s.session.get_node(path) as Crossing).plan != null)
	assert_true(await shells.wait(sailing, SYNC_S), "at sea")
	(host.session.get_node(path) as Crossing).plan = CrossingPlan.create(0.5)
	assert_true(await shells.wait(func() -> bool: return host.session.body(1).left_island, SYNC_S), "the two wait on the far shore")
	host.session.body(tito_peer).meters._die(DeathCause.THIRST)
	var over := func() -> bool: return three.all(func(s: GameShell) -> bool: return s.flow == GameShell.Flow.SUMMARY)
	assert_true(await shells.wait(over, LAND_S), "all three read the summary")
	if not over.call():
		return
	for shell: GameShell in three:
		var shown: RunSummary = (shell.screen as SummaryScreen).summary
		assert_eq(shown.companion_fates.get(TOMAS), EndingRoleData.NpcEndState.STAYED, "%s: he stayed" % shell.session.local_name)
		assert_eq(shown.companions_lost, 0)
		assert_eq(shown.ending_telling, 1, "%s: the host's next telling" % shell.session.local_name)
		var read: int = 0 if shell == tito else 1
		assert_eq(Perfil.load_from(Perfil.path_beside(shell.settings_path)).times_read(LANDED, 1), read, "%s: kept by whoever read it" % shell.session.local_name)
	assert_eq(_pages(papo), _pages(host), "the same pages for Papo")
	assert_eq(_pages(tito), _pages(host), "and for Tito")


# seguir-sin: past the last island there is no travel to wait for, so the friend who is carried over ends the run, on
# every screen; and Tomás, who asked to stay, stays.
func test_going_on_without_a_friend_from_the_last_island_ends_the_run() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	host.travel.travel(LAST)
	var both: Array[GameShell] = [host, papo]
	var id: int = shells.peer_id(papo)
	var here := func() -> bool: return both.all(func(s: GameShell) -> bool: return s.travel != null and s.travel.history.current_id() == LAST and is_instance_valid(s.island) and s.session.body(id) != null)
	assert_true(await shells.wait(here, LAND_S), "both on the last island")
	shells.silence_input()
	CompanionKeeper.of(host.session)._join(TOMAS, host.session.body(1).global_position)
	assert_true(await shells.wait(func() -> bool: return CompanionKeeper.of(papo.session).has_joined(TOMAS), SYNC_S))
	for shell: GameShell in both:
		(shell.session.get_node(^"Routes") as IslandRoutes).join_departed(1, &"raft")
		IslandArrival.hold(shell.session.body(1))
	await wait_physics_frames(60)
	host.session._idle._still_s[id] = 500.0
	var keeper := SeguirSin.of(host.session)
	assert_true(await shells.wait(func() -> bool: return keeper.may_ask(1), SYNC_S), "he is on the moon")
	keeper.ask()
	assert_true(await shells.wait(func() -> bool: return SeguirSin.of(papo.session).calling.has(id), SYNC_S))
	keeper._rung_s = SeguirSin.CALL_S
	SeguirSin.of(papo.session).left_s = 0.05
	var over := func() -> bool: return both.all(func(s: GameShell) -> bool: return s.flow == GameShell.Flow.SUMMARY)
	assert_true(await shells.wait(over, LAND_S), "both read the summary")
	if not over.call():
		return
	for shell: GameShell in both:
		var shown: RunSummary = (shell.screen as SummaryScreen).summary
		assert_eq(shown.companion_fates.get(TOMAS), EndingRoleData.NpcEndState.STAYED, "%s: he stayed" % shell.session.local_name)
		assert_true(shell.travel.landed, "%s: at mile 90" % shell.session.local_name)
		assert_eq(SummaryScreen.heading_for(shown, shells.peer_id(shell)), SummaryScreen.ARRIVED_HEADING, "whoever was carried over arrived too")
	assert_eq(_pages(papo), _pages(host), "the same ending")


func _pages(shell: GameShell) -> Array:
	return (shell.screen as SummaryScreen).summary.ending_pages.map(func(page: Dictionary) -> String: return page["text"])
