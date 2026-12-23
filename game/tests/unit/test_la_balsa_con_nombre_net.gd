extends GutTest
## la-balsa-con-nombre over the network: the raft has the host's name on every screen, in the lobby and in the
## run, a friend who arrives later reads it too, and what each one flies reaches everybody with their look. Real
## shells for a host and its friends over ENet on localhost (ShellHarness), or bare sessions (NetHarness). The
## 1-player cases are in test_la_balsa_con_nombre.gd.

const WAIT_S: float = 10.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# The profile beside `shell`'s settings has `ids`, all of them on.
func _give(shell: GameShell, ids: Array[StringName]) -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(shell.settings_path))
	for id: StringName in ids:
		perfil.raft_wares.append(String(id))
		if LaBalsa.ware(id).is_name():
			perfil.raft_name = String(id)
		else:
			perfil.raft_flag = String(id)
	perfil.save()


func _heading(shell: GameShell) -> String:
	return (shell.screen as LobbyScreen).heading.text if shell.screen is LobbyScreen else ""


func test_the_hosts_name_is_on_every_screen_and_each_flies_their_own() -> void:
	var names: Array[RaftWare] = LaBalsa.wares().names
	var flags: Array[RaftWare] = LaBalsa.wares().flags
	var host := shells.add_host("Yuni", func() -> int: return 7)
	_give(host, [names[0].id, flags[0].id])
	(host.screen as LobbyScreen).raft_changed.emit()
	assert_string_contains(_heading(host), names[0].name_es, "it changes as the host picks one")
	var papo := await shells.join_lobby("Papo")
	_give(papo, [names[1].id, flags[1].id])
	(papo.screen as LobbyScreen).raft_changed.emit()
	assert_true(await shells.wait(func() -> bool: return names[0].name_es in _heading(papo), WAIT_S), "a friend reads the host's, not their own: %s" % _heading(papo))
	var heard := func() -> bool: return Pinta.flag_of(host.session.pinta_of(shells.peer_id(papo))) == String(flags[1].id)
	assert_true(await shells.wait(heard, WAIT_S), "what they fly reaches the host")
	assert_true(await shells.begin_run(), "both in the run")
	for shell: GameShell in [host, papo]:
		assert_eq(LaBalsa.name_in(shell.session.run_record), names[0].name_es)
		var flown := func() -> bool: return RaftFlagsLook.flown_in(shell.session) == ([flags[0].look, flags[1].look, &"", &""] as Array[StringName])
		assert_true(await shells.wait(flown, WAIT_S), "%s" % [RaftFlagsLook.flown_in(shell.session)])
	assert_eq(RaftShop.painted_by(Perfil.load_from(Perfil.path_beside(papo.settings_path))), String(names[1].id), "the friend's own profile keeps theirs")
	LaBalsa.count_built(host.session.run_record)
	LaBalsa.count_built(host.session.run_record)
	assert_true(await shells.wait(func() -> bool: return LaBalsa.name_in(papo.session.run_record) == names[0].name_es + " II", WAIT_S), "the second raft's number reaches them")
	# A client cannot name it.
	LaBalsa.call_raft(papo.session.run_record, String(names[1].id))
	await wait_seconds(0.3)
	assert_eq(LaBalsa.name_in(host.session.run_record), names[0].name_es + " II")


# `shell`'s player opens Recuerdos where they are and presses the row of `ware` on the raft's page.
func _buy(shell: GameShell, ware: RaftWare) -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(shell.settings_path))
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	perfil.puntos = ware.cost
	perfil.save()
	if shell.screen is LobbyScreen:
		(shell.screen as LobbyScreen).ask_recuerdos()
	else:
		(shell.screen as SummaryScreen).open_recuerdos()
	var page: RecuerdosScreen = shell.screen.get(&"recuerdos")
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	page.raft_page.buttons()[page.raft_page.wares.find(ware)].pressed.emit()
	assert_true(RaftShop.is_on(Perfil.load_from(Perfil.path_beside(shell.settings_path)), ware.id), "bought")


func test_what_a_friend_buys_with_the_page_still_open_flies_in_the_run() -> void:
	var flag: RaftWare = LaBalsa.wares().flags[2]
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	_buy(papo, flag)
	var heard := func() -> bool: return Pinta.flag_of(host.session.pinta_of(shells.peer_id(papo))) == String(flag.id)
	assert_true(await shells.wait(heard, WAIT_S), "the host hears of it at once")
	assert_not_null((papo.screen as LobbyScreen).recuerdos, "the page is still open")
	assert_true(await shells.begin_run(), "and the run starts over it")
	var flown := func() -> bool: return RaftFlagsLook.flown_in(papo.session)[1] == flag.look
	assert_true(await shells.wait(flown, WAIT_S))


func test_what_a_friend_buys_on_the_summary_after_the_call_flies_in_the_next_run() -> void:
	var flag: RaftWare = LaBalsa.wares().flags[3]
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run())
	assert_true(await shells.end_run())
	host._rematch()
	var called := func() -> bool: return papo.session != null and papo.session.local_reading and host.session.roster.has(shells.peer_id(papo))
	assert_true(await shells.wait(called, WAIT_S), "Papo is in the next lobby and still reading")
	assert_true(papo.screen is SummaryScreen)
	await wait_seconds(1.0)
	_buy(papo, flag)
	var heard := func() -> bool: return Pinta.flag_of(host.session.pinta_of(shells.peer_id(papo))) == String(flag.id)
	assert_true(await shells.wait(heard, WAIT_S), "the host hears of it")


func test_the_lobby_of_a_run_gone_on_with_says_the_raft_it_left_on() -> void:
	var names: Array[RaftWare] = LaBalsa.wares().names
	RunSave.enabled = true
	var host := shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()
	_give(host, [names[0].id])
	(host.screen as LobbyScreen).raft_changed.emit()
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run())
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	LaBalsa.count_built(host.session.run_record)
	LaBalsa.count_built(host.session.run_record)
	host.travel.travel(host.travel.next_id())
	await wait_seconds(0.5)
	assert_true((RunSaveKeeper.of(host.session) as PartySaveKeeper).leave())
	assert_true(await shells.wait(func() -> bool: return not host.session.waits_to_be_heard(), WAIT_S))
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, WAIT_S))
	papo._leave_host_lost()
	shells.go_home(papo)
	_give(host, [names[1].id])
	shells.go_on_group()
	assert_string_contains(_heading(host), names[0].name_es + " II (1/4)", "the raft it left on, not the one of now")
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return names[0].name_es + " II" in _heading(papo), WAIT_S), "and on the friend's screen: %s" % _heading(papo))
	host.group_save().forget()
	RunSave.enabled = false
