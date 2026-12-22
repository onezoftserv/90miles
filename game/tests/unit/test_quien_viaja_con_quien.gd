extends GutTest
## quien-viaja-con-quien (core-services "Going on undoes nothing", npcs-dialogue "A broken vessel and a
## companion who cannot swim" and "Yunior follows his first feeder", coop-networking "Coming back to the
## party's run"): who a companion crossed with, and who Yunior follows, hold after the crossing and after
## the party's run is gone on with.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SYNC_S: float = 10.0
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var shells: ShellHarness
var host: GameShell


# The host's shell with the party's run kept, over loopback.
func _setup_net() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()


func _teardown_net() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _add_aboard(companions: CompanionKeeper, id: StringName, riders: Array[int]) -> CompanionKeeper.Member:
	var member := companions._member_of(id)
	member.state = CompanionState.starting(member.npc)
	member.where = CompanionKeeper.Where.ABOARD
	member.route_id = &"raft"
	member.riders = riders.duplicate()
	companions.session().run_record.set_flag(StringName(CompanionKeeper.ALIVE_FLAG % id))
	return member


# The host leaves the run for later and Papo goes back to the title.
func _leave_for_later(papo: GameShell) -> void:
	var keeper := RunSaveKeeper.of(host.session) as PartySaveKeeper
	assert_true(keeper.leave(), "kept")
	assert_true(await shells.wait(func() -> bool: return not host.session.waits_to_be_heard(), SYNC_S))
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	papo._leave_host_lost()
	shells.go_home(papo)


# The host goes on with the kept run, Papo back in the lobby.
func _go_on_with(papo: GameShell) -> void:
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run(), "in the run again, Papo too")
	await wait_seconds(1.0)


# Marisol crosses with Papo only; the host got there another way.
func test_a_companion_who_crossed_without_the_host_is_there_on_going_on() -> void:
	_setup_net()
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	var companions := CompanionKeeper.of(host.session)
	_add_aboard(companions, &"marisol", [shells.peer_id(papo)] as Array[int])
	host.travel.travel(host.travel.next_id())
	await wait_seconds(0.5)
	assert_eq(companions.members[&"marisol"].where, CompanionKeeper.Where.ISLAND, "she landed with Papo")
	await _leave_for_later(papo)
	await _go_on_with(papo)
	var marisol: CompanionKeeper.Member = CompanionKeeper.of(host.session).members[&"marisol"]
	assert_eq(marisol.where, CompanionKeeper.Where.ISLAND, "Marisol is on the shore")
	assert_true(marisol.state.alive, "and alive")
	_teardown_net()


# Exactly 1 player, offline: Marisol rode an earlier crossing and was left there; Dayana, carried, is
# aboard a raft that breaks with one inner tube to spare.
func test_one_player_and_one_tube_after_somebody_was_left() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = UserTmp.path("test_quien_viaja_con_quien_settings.cfg")
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	var companions := CompanionKeeper.of(shell.session)
	var arrivals: Dictionary = {1: ARRIVAL.duplicate()}
	_add_aboard(companions, &"marisol", [1] as Array[int])
	shell.session.travel_to("coast_cay", 2, "", arrivals, 0.0)
	await wait_process_frames(2)
	assert_eq(companions.members[&"marisol"].where, CompanionKeeper.Where.ISLAND, "Marisol landed")
	companions._leave_behind(companions.members[&"marisol"])
	var dayana := _add_aboard(companions, &"dayana", [1] as Array[int])
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.broken = true
	result.tubes_left = 1
	result.riders[1] = {"health": 80.0, "energy": 40.0, "aboard": false, "dead": false}
	shell.travel._results.append(result)
	shell.session.travel_to("coast_cay", 3, "", arrivals, 0.0)
	await wait_process_frames(2)
	assert_true(dayana.state.alive, "the tube is hers")
	assert_eq(dayana.where, CompanionKeeper.Where.ISLAND)
	WeatherManager.stop()
	NetManager.leave()


# Keeps the run for later and leaves; nobody else is aboard to be told.
func _leave_alone() -> void:
	assert_true((RunSaveKeeper.of(host.session) as PartySaveKeeper).leave(), "kept")
	shells.go_home(host)


# Papo fed Yunior first. The host goes on once without Papo, and once more with them.
func test_yunior_still_follows_the_friend_who_fed_him_after_going_on() -> void:
	_setup_net()
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	var companions := CompanionKeeper.of(host.session)
	var yunior := _add_aboard(companions, &"yunior", [1, shells.peer_id(papo)] as Array[int])
	yunior.feeder = host.session.body(shells.peer_id(papo))
	host.travel.travel(host.travel.next_id())
	await wait_seconds(0.5)
	await _leave_for_later(papo)
	shells.go_on_group()
	assert_true(await shells.begin_run(), "in the run alone")
	await wait_seconds(1.0)
	assert_null(CompanionKeeper.of(host.session).members[&"yunior"].feeder, "not the host's: Papo's, who is away")
	_leave_alone()
	await _go_on_with(papo)
	var feeder: PlayerBody = CompanionKeeper.of(host.session).members[&"yunior"].feeder
	assert_eq(feeder, host.session.body(shells.peer_id(papo)), "he walks after Papo")
	_teardown_net()


# Exactly 1 player hosting, with nobody joined: their own feeding holds.
func test_one_player_hosting_is_still_his_feeder_after_going_on() -> void:
	_setup_net()
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	var yunior := _add_aboard(CompanionKeeper.of(host.session), &"yunior", [1] as Array[int])
	yunior.feeder = host.session.body(1)
	host.travel.travel(host.travel.next_id())
	await wait_seconds(0.5)
	_leave_alone()
	shells.go_on_group()
	assert_true(await shells.begin_run(), "in the run again")
	await wait_seconds(1.0)
	assert_eq(CompanionKeeper.of(host.session).members[&"yunior"].feeder, host.session.body(1))
	_teardown_net()
