extends GutTest
## aunque-se-vaya-la-luz with real shells over ENet (ShellHarness): the furthest mile is the party's. Whoever comes in
## late, or back after a drop, or on another day, hears it from the host.

const SYNC_S: float = 10.0

var shells: ShellHarness
var host: GameShell


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()


func after_each() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# The host sails halfway through the first crossing and is back on the island: how far that was.
func _sail_and_come_back() -> int:
	(host.session.get_node(^"Routes") as IslandRoutes).route_started.emit(&"raft", [CoopSession.HOST_ID] as Array[int])
	var crossing := host.crossings[0] as Crossing
	crossing.set_physics_process(false)
	crossing.elapsed_s = crossing.plan.length_s * 0.5
	crossing.ended.emit(CrossingResult.new())
	assert_eq(host.flow, GameShell.Flow.RUN)
	return Journey.mile_between(1, 0.5)


func test_a_guest_hears_the_partys_furthest_mile() -> void:
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run())
	assert_eq(papo.sea_mile, 0)
	var peer: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S))
	var mile: int = _sail_and_come_back()
	assert_gt(mile, Journey.mile_at(1))
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.RUN and papo.sea_mile == mile, SYNC_S), "back in the run")
	# And on another day.
	assert_true((RunSaveKeeper.of(host.session) as PartySaveKeeper).save())
	assert_eq(host.group_save().read()["now"]["mile"], mile)
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	papo._leave_host_lost()
	shells.go_home(papo)
	assert_eq(papo.sea_mile, 0)
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run())
	assert_eq(host.sea_mile, mile)
	assert_true(await shells.wait(func() -> bool: return papo.sea_mile == mile, SYNC_S))
	assert_true(await shells.end_run())
	assert_eq((papo.screen as SummaryScreen).summary.mile, mile, "the same summary for both")
	assert_eq((host.screen as SummaryScreen).summary.mile, mile)
