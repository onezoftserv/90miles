extends GutTest
## seguir-juntos with real shells over ENet (ShellHarness): the host leaves a co-op run for later and goes
## on with it; each friend takes back their own part when they come in, at the start or later, the dead
## stay dead, and nothing lost comes back.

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


# A run with `names` in it, everything each one starts with in place.
func _begin(names: Array[String]) -> Array[GameShell]:
	var friends: Array[GameShell] = []
	for named: String in names:
		friends.append(await shells.join_lobby(named))
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	assert_true(_keeper().save())
	assert_eq(host.group_save().read()["arrival"]["players"].size(), names.size() + 1)
	return friends


func _keeper() -> PartySaveKeeper:
	return RunSaveKeeper.of(host.session) as PartySaveKeeper


func _on_host(friend: GameShell) -> PlayerBody:
	return host.session.body(shells.peer_id(friend))


func _to_island_two() -> void:
	host.travel.travel(host.travel.next_id())
	await wait_seconds(0.5)


# Everybody out: the host leaves the run for later, or its game dies.
func _leave(friends: Array[GameShell], killed: bool = false) -> void:
	if killed:
		assert_true(_keeper().save())
		_keeper()._done = true
	else:
		assert_eq(_keeper().why_not(), "")
		assert_true(_keeper().leave())
		assert_true(await shells.wait(func() -> bool: return not host.session.waits_to_be_heard(), SYNC_S), "everybody has heard")
	shells.go_home(host)
	for friend: GameShell in friends:
		assert_true(await shells.wait(func() -> bool: return friend.host_lost_screen != null, SYNC_S), "a friend sees the host go")
		assert_eq(friend.host_lost_screen.message.text == HostLostScreen.PUT_AWAY, not killed, "%s read: %s" % [friend.settings.player_name, friend.host_lost_screen.message.text])
		friend._leave_host_lost()
		shells.go_home(friend)


func _back(friend: GameShell) -> bool:
	shells.rejoin(friend)
	return await shells.wait(func() -> bool: return friend.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(friend)), SYNC_S)


func test_everybody_takes_their_own_part_back() -> void:
	var friends := await _begin(["Papo", "Yeny"])
	var papo: GameShell = friends[0]
	var yeny: GameShell = friends[1]
	_on_host(papo).inventory.add(&"rope", 3)
	host.session.body(1).inventory.add(&"coco", 2)
	NpcKeeper.of(host.session).talk_of(&"ramon")._met[_on_host(papo).get_instance_id()] = true
	host.session.run_record.set_flag(&"pescador_radio")
	await _to_island_two()
	var ropes: int = _on_host(papo).inventory.count_id(&"rope")
	var nuts: int = host.session.body(1).inventory.count_id(&"coco")
	var oficio: StringName = _on_host(papo).background_id
	assert_gt(ropes, 1)
	# Papo hands a rope over, and Yuni eats a coconut.
	_on_host(papo).inventory.remove_id(&"rope", 1)
	_on_host(yeny).inventory.add(&"rope", 1)
	host.session.body(1).inventory.remove_id(&"coco", 1)
	_on_host(papo).meters.health = 31.0
	_on_host(yeny).meters.health = 77.0
	await _leave(friends)
	assert_false(host.group_save().read()["open"])
	shells.go_on_group()
	var lobby := host.screen as LobbyScreen
	assert_string_contains(lobby.rematch_line.text, "Papo")
	assert_true(await _back(papo))
	assert_false(lobby.rematch_line.text.contains("Papo"), "he is not missing any more")
	assert_string_contains(lobby.rematch_line.text, "Yeny")
	assert_string_contains((papo.screen as LobbyScreen).rematch_line.text, "2")
	assert_eq(KeptIsland.of(papo.session.kept_run["arrival"]), KeptIsland.of(host.session.kept_run["arrival"]), "his computer has the same islands made meanwhile")
	assert_true(await shells.begin_run(), "in the run again")
	assert_eq(host.travel.history.current_index(), 2)
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == 2, SYNC_S), "Papo is on the same island")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout))
	await wait_seconds(1.0)
	var his := _on_host(papo)
	assert_eq(his.inventory.count_id(&"rope"), ropes, "what he gave away was not lost")
	assert_eq(his.background_id, oficio)
	assert_almost_eq(his.meters.health, 31.0, 1.0)
	assert_eq(host.session.body(1).inventory.count_id(&"coco"), nuts - 1, "what was eaten was")
	assert_true(NpcKeeper.of(host.session).talk_of(&"ramon").has_met(his.get_instance_id()), "Ramón knows him")
	assert_true(papo.session.run_record.has_flag(&"pescador_radio"), "the client has the run's flags")
	var on_his: PlayerBody = papo.session.body(shells.peer_id(papo))
	assert_eq(on_his.inventory.count_id(&"rope"), ropes, "and sees his own bag")
	assert_eq(on_his.background_id, oficio)
	# Yeny comes in later, and nothing of hers was lost meanwhile.
	assert_true(_keeper().save())
	assert_true(host.group_save().read()["arrival"]["players"].size() == 3)
	shells.rejoin(yeny)
	assert_true(await shells.wait(func() -> bool: return yeny.flow == GameShell.Flow.RUN and _on_host(yeny) != null, SYNC_S))
	await wait_seconds(0.5)
	assert_almost_eq(_on_host(yeny).meters.health, 77.0, 1.0)
	assert_eq(_on_host(yeny).inventory.count_id(&"rope"), 0, "the rope went back to who brought it")


# la-pagina-de-hoy: nobody reads the first day's promise again.
## a-las-claras: a run left for later is still one of the group's, with what they had behind them that evening.
func test_the_group_goes_on_counting_its_trips() -> void:
	host.session.group = Vector3i(2, 35, 0)
	var papo: GameShell = (await _begin(["Papo"]))[0]
	await _to_island_two()
	await _leave([papo] as Array[GameShell])
	assert_eq(host._party_runs, 0, "the title knows of no group")
	shells.go_on_group()
	assert_string_contains((host.screen as LobbyScreen).rematch_line.text, "Falta: Papo. Puede entrar después.")
	assert_true(await _back(papo))
	assert_true(await shells.begin_run(), "in the run again")
	assert_true(await shells.end_run())
	(host.screen as SummaryScreen).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	(host.screen as SummaryScreen).restart_button.pressed.emit()
	assert_string_contains((host.screen as LobbyScreen).rematch_line.text, "Viaje 4 de este grupo. Lo más lejos: milla 35.")


# en-la-cosa: whoever was met in a kept run counts as met when another run takes its place, once, and not each time a
# lobby is opened over it and left again.
func test_a_lobby_opened_and_left_counts_nobody_twice() -> void:
	const RAMON: StringName = &"ramon"
	var met := func() -> int: return Perfil.load_from(Perfil.path_beside(host.settings_path)).count_of(Conocidos.COUNT_KEY % RAMON)
	var papo: GameShell = (await _begin(["Papo"]))[0]
	var before: int = met.call()
	RecuerdosKeeper.of(host.session).met(RAMON)
	await _leave([papo] as Array[GameShell])
	for i: int in 2:
		shells.host_again()
		assert_eq(met.call(), before, "the kept run may still go on")
		shells.go_home(host)
		await wait_process_frames(2)
	shells.host_again()
	assert_true(await _back(papo))
	assert_true(await shells.begin_run(), "another run takes its place")
	assert_eq(met.call(), before + 1)
	assert_eq(host.session.body(1).known_by, {RAMON: before + 1} as Dictionary[StringName, int], "and he knows the face")


## no-ha-pasado: who comes in first is not who came in first the other day.
func test_everybody_is_drawn_as_the_person_they_were() -> void:
	var friends := await _begin(["Papo", "Yeny"])
	var papo: GameShell = friends[0]
	var yeny: GameShell = friends[1]
	var his: int = _on_host(papo).look_slot
	var hers: int = _on_host(yeny).look_slot
	assert_ne(his, hers)
	await _to_island_two()
	await _leave(friends)
	shells.go_on_group()
	assert_true(await _back(yeny))
	assert_true(await _back(papo))
	var aboard: Dictionary[int, Array] = host.session.looks_aboard()
	assert_eq(aboard[shells.peer_id(yeny)][0], hers, "on the lobby's raft already")
	assert_eq(aboard[shells.peer_id(papo)][0], his)
	assert_eq(aboard[CoopSession.HOST_ID][0], 0)
	assert_true(await shells.begin_run())
	assert_eq(_on_host(yeny).look_slot, hers)
	assert_eq(_on_host(papo).look_slot, his)
	assert_eq(papo.session.body(shells.peer_id(papo)).look_slot, his, "and on his own screen")


func test_each_libreta_opens_on_its_own_page_of_the_island() -> void:
	var friends := await _begin(["Papo"])
	await _to_island_two()
	var pages: Array[Dictionary] = []
	for shell: GameShell in [host, friends[0]] as Array[GameShell]:
		assert_true(await shells.wait(func() -> bool: return LibretaKeeper.of(shell.session).book().has_entry(2), SYNC_S))
		pages.append(LibretaKeeper.of(shell.session).book().last_entry().duplicate())
	await _leave(friends)
	shells.go_on_group()
	assert_true(await _back(friends[0]))
	assert_true(await shells.begin_run())
	assert_true(await shells.wait(func() -> bool: return friends[0].travel.history.current_index() == 2, SYNC_S))
	await wait_seconds(0.3)
	for i: int in 2:
		var card: LibretaCard = LibretaKeeper.of(([host, friends[0]] as Array[GameShell])[i].session).card
		assert_eq(card.header_shown(), Libreta.header(pages[i]))
		assert_eq(card.text_shown(), Libreta.text(pages[i]))
		assert_lte(card.waiting(), 1, "the keys, and nothing twice")


func test_the_dead_stay_dead_and_a_crash_is_no_better() -> void:
	var friends := await _begin(["Papo"])
	await _to_island_two()
	_on_host(friends[0]).meters.death_cause = &"thirst"
	_on_host(friends[0]).meters.dead = true
	await _leave(friends, true)
	host.group_save().tuning.silent_after_s = 9.0
	shells.go_on_group()
	assert_false((host.screen as LobbyScreen).rematch_line.text.contains("Papo"), "nobody waits for the dead")
	assert_true(await _back(friends[0]))
	assert_true(await shells.begin_run())
	await wait_seconds(0.5)
	assert_true(_on_host(friends[0]).meters.dead)
	assert_eq(_on_host(friends[0]).meters.death_cause, &"thirst")
	assert_true(await shells.wait(func() -> bool: return friends[0].session.body(shells.peer_id(friends[0])).meters.dead, SYNC_S), "he watches")
	assert_eq(host.session.removed_names(), [] as Array[String], "counted once")
	assert_eq(host.flow, GameShell.Flow.RUN)
	# He drops, is taken out, and comes back no more alive.
	var peer: int = shells.peer_id(friends[0])
	shells.drop(friends[0])
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S))
	host.session._remove_player(peer)
	shells.rejoin(friends[0])
	assert_true(await shells.wait(func() -> bool: return _on_host(friends[0]) != null, SYNC_S))
	assert_true(_on_host(friends[0]).meters.dead)


## quien-ya-no-viene: Marta left the run for good before it was put away. Everybody who goes on with it knows, and
## reads her name at the end.
func test_everybody_knows_who_had_left_the_run() -> void:
	var friends := await _begin(["Papo", "Marta"])
	var peer: int = shells.peer_id(friends[1])
	shells.drop(friends[1])
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S))
	host.session._remove_player(peer)
	assert_true(await shells.wait(func() -> bool: return friends[0].session.removed_names() == ["Marta"], SYNC_S))
	await _leave([friends[0]])
	shells.go_on_group()
	assert_true(await _back(friends[0]))
	assert_true(await shells.begin_run())
	assert_eq(host.session.removed_names(), ["Marta"] as Array[String])
	assert_true(await shells.wait(func() -> bool: return friends[0].session.removed_names() == ["Marta"], SYNC_S), "Papo knows too")
	assert_eq(friends[0].session.removed_causes(), host.session.removed_causes())
	assert_true(await shells.end_run())
	for shell: GameShell in [host, friends[0]] as Array[GameShell]:
		var names: Array = (shell.screen as SummaryScreen).summary.entries.map(func(entry: Dictionary) -> String: return entry["name"])
		assert_eq(names, ["Yuni", "Papo", "Marta"])


## otro-nombrete: what each had been up to before goes with the run, to every screen.
func test_what_they_had_done_names_them_the_same_on_every_screen() -> void:
	var friends := await _begin(["Papo"])
	var papo: GameShell = friends[0]
	for _i: int in 20:
		Fechorias.tally(host.session.body(1), Fechorias.Deed.CLIMBED)
	for _i: int in 9:
		Fechorias.tally(_on_host(papo), Fechorias.Deed.BUILT)
	await _to_island_two()
	await _leave(friends)
	shells.go_on_group()
	assert_true(await _back(papo))
	assert_true(await shells.begin_run(), "in the run again")
	await wait_seconds(0.5)
	var on_his: CoopSession = papo.session
	assert_eq(Fechorias.of(on_his.body(1)).count(Fechorias.Deed.CLIMBED), 20)
	assert_eq(Fechorias.of(on_his.body(shells.peer_id(papo))).count(Fechorias.Deed.BUILT), 9)
	host.island.with_creatures = false
	assert_true(await shells.end_run())
	var called: Array = []
	for shell: GameShell in [host, papo] as Array[GameShell]:
		called.append((shell.screen as SummaryScreen).summary.entries.map(func(entry: Dictionary) -> StringName: return entry["nickname_id"]))
	assert_eq(called[0], [&"nick_susto_coco", &"nick_por_si_acaso"])
	assert_eq(called[1], called[0], "the same on Papo's")


func test_a_dead_host_needs_somebody_alive() -> void:
	var friends := await _begin(["Papo"])
	host.session.body(1).meters.dead = true
	assert_eq(host.flow, GameShell.Flow.RUN)
	await _leave(friends)
	shells.go_on_group()
	host._begin_party_run()
	assert_eq(host.flow, GameShell.Flow.LOBBY)
	assert_eq((host.screen as LobbyScreen).rematch_line.text, LobbyScreen.NOBODY_ALIVE)
	assert_true(await _back(friends[0]))
	host._begin_party_run()
	assert_true(await shells.wait(func() -> bool: return friends[0].flow == GameShell.Flow.RUN, SYNC_S))
	assert_true(host.session.body(1).meters.dead)
	assert_false(_on_host(friends[0]).meters.dead)
	assert_eq(host.flow, GameShell.Flow.RUN)


func test_the_host_goes_on_alone() -> void:
	var friends := await _begin(["Papo"])
	await _to_island_two()
	_on_host(friends[0]).inventory.add(&"rope", 1)
	await _leave(friends)
	shells.go_on_group()
	assert_true(await shells.begin_run())
	assert_eq(host.travel.history.current_index(), 2)
	assert_eq(host.session.removed_names(), [] as Array[String], "who has not come back is not dead")
	assert_false(host.session.body(CoopSession.HOST_ID)._meter_context().lone, "el-que-quedo: nor was the host ever alone")
	# On to the next island and out again: Papo's part is still there.
	host.travel.travel(host.travel.next_id())
	await wait_process_frames(3)
	assert_true(_keeper().leave())
	var run: Dictionary = host.group_save().worst(host.group_save().read())
	assert_eq(PartySave.companions_of(run).values(), ["Papo"])
	assert_eq(run["island"], 3)


func test_the_end_leaves_nothing_and_solo_is_apart() -> void:
	await _begin(["Papo"])
	assert_true(host.run_save().read().is_empty(), "a solo run's file is another")
	assert_true(await shells.end_run())
	shells.go_home(host)
	assert_true(host.group_save().read().is_empty())


func test_nobody_leaves_with_a_friend_down() -> void:
	var friends := await _begin(["Papo"])
	_on_host(friends[0]).meters.last_stand = true
	assert_eq(_keeper().why_not(), PartySaveKeeper.SOMEONE_FALLEN)
	_on_host(friends[0]).meters.last_stand = false
	_on_host(friends[0]).set_captive(true)
	assert_eq(_keeper().why_not(), PartySaveKeeper.SOMEONE_CAUGHT)
	# con-la-patrulla-encima: nobody holds the dead, though the mark stays on them till the next landing.
	_on_host(friends[0]).meters.dead = true
	assert_eq(_keeper().why_not(), "", "the host may keep the run")
	_on_host(friends[0]).meters.dead = false
	assert_null(RunSaveKeeper.of(friends[0].session), "a friend keeps nothing")


func test_a_stranger_does_not_take_a_players_part() -> void:
	var friends := await _begin(["Papo"])
	await _leave(friends)
	shells.go_on_group()
	friends[0].settings.identity.key = PlayerIdentity.create().key
	assert_true(await _back(friends[0]))
	assert_true(await shells.begin_run())
	assert_eq(_keeper()._away.size(), 1, "the part still waits for its owner")


## la-firma: a run kept before anybody could prove who they were opens, and each friend's part is still theirs.
func test_a_run_kept_before_la_firma_gives_everybody_their_part() -> void:
	var friends := await _begin(["Papo", "Yeny"])
	var papo: GameShell = friends[0]
	_on_host(papo).inventory.add(&"rope", 3)
	await _to_island_two()
	var ropes: int = _on_host(papo).inventory.count_id(&"rope")
	await _leave(friends)
	var kept: Dictionary = host.group_save().read()
	for row: Dictionary in kept["arrival"]["players"].values():
		row.erase("proof")
		row["hash"] = "ab".repeat(32).sha256_buffer()
	assert_true(host.group_save().write(kept["arrival"], kept["now"], false))
	shells.go_on_group()
	assert_true(await _back(papo))
	assert_true(await shells.begin_run())
	await wait_seconds(1.0)
	assert_eq(_on_host(papo).inventory.count_id(&"rope"), ropes, "his part")
	assert_eq(host.travel.history.current_index(), 2)
	await _leave([papo] as Array[GameShell])
	# Now it is known whose it is, and nobody else takes it.
	assert_eq(host.group_save().read()["arrival"]["players"][papo.settings.identity.id]["proof"], papo.settings.identity.proof())
	shells.go_on_group()
	papo.settings.identity.key = PlayerIdentity.create().key
	assert_true(await _back(papo))
	assert_true(await shells.begin_run())
	assert_eq(_keeper()._away.size(), 2, "Papo's and Yeny's wait")
