extends GutTest
## lo-perdido with real shells over ENet (ShellHarness): however a party's run is cut, a friend whom the patrol had is
## still caught, and nobody who left in trouble finds a safe part waiting. One player's cases: test_lo_perdido_solo.gd.

const SYNC_S: float = 10.0

var shells: ShellHarness
var host: GameShell
var papo: GameShell


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()
	papo = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	assert_true(_keeper().save())


func after_each() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _keeper() -> PartySaveKeeper:
	return RunSaveKeeper.of(host.session) as PartySaveKeeper


func _his() -> PlayerBody:
	return host.session.body(shells.peer_id(papo))


func test_a_friend_who_was_caught_is_caught_on_going_on() -> void:
	_his().set_captive(true)
	assert_true(_keeper().save())
	_keeper()._done = true
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	papo._leave_host_lost()
	shells.go_home(papo)
	host.group_save().tuning.silent_after_s = 0.0
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run(), "in the run again")
	assert_true(await shells.wait(func() -> bool: return _his() != null and (_his().captive or _his().taken or CaptureScene.of(host.session).playing), SYNC_S), "the patrol still has him")
	assert_false(host.session.body(1).captive, "and nobody else")


# Down, dying or rowed away: each time he leaves so, no part of his waits.
func test_nobody_leaves_their_trouble_behind() -> void:
	var troubles: Dictionary[String, Callable] = {
		"down": func(body: PlayerBody) -> void: body.meters.downed = true,
		"dying": func(body: PlayerBody) -> void: body.meters.last_stand = true,
		"rowed away": func(body: PlayerBody) -> void: body.taken = true,
	}
	for trouble: String in troubles:
		var peer: int = shells.peer_id(papo)
		shells.go_home(papo)
		assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S), "he drops")
		troubles[trouble].call(host.session.body(peer))
		host.session._dropped[peer] = 0.01
		assert_true(await shells.wait(func() -> bool: return host.session.body(peer) == null, SYNC_S), "and is out of the run")
		assert_eq(_keeper()._away.size(), 0, trouble)
		assert_true(_keeper().save())
		assert_eq(host.group_save().read()["arrival"]["players"].size(), 1, trouble)
		shells.rejoin(papo)
		assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.RUN and _his() != null, SYNC_S), "he is back")
		await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
		assert_true(_keeper().save())
