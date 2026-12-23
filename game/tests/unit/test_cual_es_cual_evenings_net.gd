extends GutTest
## cual-es-cual (coop-networking "Each friend keeps their place", "Nobody is dealt a friend's hair") with real shells
## over ENet (ShellHarness): what the host's computer keeps of who played, and what a trip left for another evening
## makes of it.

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


func _kept() -> Dictionary[String, int]:
	return GameSettings.load_from(host.settings.path).crew


func _id(shell: GameShell) -> String:
	return shell.settings.identity.id


func _slot(shell: GameShell) -> int:
	return host.session.body(shells.peer_id(shell)).look_slot


func test_whoever_plays_is_kept_at_once_and_a_visitor_of_the_lobby_is_not() -> void:
	var papo := await shells.join_lobby("Papo")
	var visitor := await shells.join_lobby("Tito")
	shells.go_home(visitor)
	assert_true(await shells.wait(func() -> bool: return host.session.roster.size() == 2, SYNC_S))
	assert_true(await shells.begin_run())
	assert_eq(_kept(), {_id(papo): 1} as Dictionary[String, int], "Tito only looked in")
	var yeny := shells.add_client("Yeny")
	assert_true(await shells.wait(func() -> bool: return yeny.flow == GameShell.Flow.RUN and host.session.peer_ids().size() == 3, SYNC_S))
	# No end of the run, and nothing said to the shell: the window is closed or the phone lets the game go.
	assert_eq(_kept(), {_id(papo): 1, _id(yeny): _slot(yeny)} as Dictionary[String, int])
	assert_ne(_slot(yeny), _slot(papo))


func test_a_trip_gone_on_with_deals_its_own_first_and_knows_the_rest() -> void:
	var papo := await shells.join_lobby("Papo")
	papo.settings.pinta = "body_man:1:hair_0"
	papo.session.change_pinta(papo.settings.pinta)
	assert_true(await shells.wait(func() -> bool: return host.session.pinta_of(shells.peer_id(papo)) == "body_man:1:hair_0", SYNC_S))
	assert_true(await shells.begin_run())
	assert_false(host.session.body(CoopSession.HOST_ID).pinta.is_empty(), "Papo picked the host's usual hair, so the host has another")
	# What Papo starts with is his a moment after he appears, and then he is one of the trip.
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	assert_true((RunSaveKeeper.of(host.session) as PartySaveKeeper).save())
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	papo._leave_host_lost()
	shells.go_home(papo)
	# Two friends of other evenings, one in the third place and one in the last.
	host.settings.remember_seat("somebody", 2)
	shells.go_on_group()
	assert_eq(host.session.looks_before.get("somebody"), 2)
	assert_eq(host.session.looks_away, {_id(papo): 1} as Dictionary[String, int], "the trip's own people")
	assert_eq(host.session.looks_aboard(), {1: [0, ""]} as Dictionary[int, Array], "alone, the look of always: they picked none")
	var yeny := shells.add_client("Yeny")
	host.session.looks_before[_id(yeny)] = 3
	assert_true(await shells.wait(func() -> bool: return host.session.roster.size() == 2, SYNC_S))
	assert_eq(host.session.looks_aboard()[shells.peer_id(yeny)][0], 3, "hers, though the third place is free")
	var dayana := await shells.join_lobby("Dayana")
	assert_eq(host.session.looks_aboard()[shells.peer_id(dayana)][0], 2, "Papo's waits for him, and somebody's does while there is another")
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.roster.size() == 4, SYNC_S))
	assert_eq(host.session.looks_aboard()[shells.peer_id(papo)][0], 1)
	assert_ne(CrewLooks.hair_in(0, host.session.looks_aboard()[1][1]), &"hair_0", "and the host's head is told from his again")
	assert_true(await shells.begin_run())
	assert_eq(host.settings.crew.size(), 4)
	assert_eq(host.settings.crew["somebody"], 2, "whoever did not come keeps theirs")
