extends GutTest
## el-mismo-final, one offline player on a short journey's last island: Tomás asks to stay, the player
## lands alone, and the ending counts him as staying, with nothing sent to anyone.

const LAST: StringName = &"coast_cay"
const TOMAS: StringName = &"tomas"
const LAND_S: float = 40.0

var shells: ShellHarness


func before_each() -> void:
	ShortJourney.use()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()


func test_alone_he_stays_and_waves() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	assert_true(await shells.begin_run(), "in the run")
	host.travel.travel(LAST)
	assert_true(await shells.wait(func() -> bool: return host.travel.history.current_id() == LAST and is_instance_valid(host.island), LAND_S), "on the last island")
	CompanionKeeper.of(host.session)._join(TOMAS, host.session.body(1).global_position)
	host.island.beach_raft(100.0)
	assert_eq((host.session.get_node(^"Routes") as IslandRoutes).force_out(), &"raft", "Yuni leaves")
	(host.session.get_node(NodePath(Crossing.node_name_for(0))) as Crossing).plan = CrossingPlan.create(0.5)
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.SUMMARY, LAND_S), "the summary")
	var shown: RunSummary = (host.screen as SummaryScreen).summary
	assert_eq(shown.companion_fates.get(TOMAS), EndingRoleData.NpcEndState.STAYED)
	assert_eq(shown.companions_lost, 0, "nobody lost him")
	assert_eq(shown.ending_id, DataEnums.Ending.SOLO)
