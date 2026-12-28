extends GutTest
## el-que-vuelve with real shells over ENet (ShellHarness): a friend who died lands with the others on the
## next island, once a run, weak and with nothing in the bag but their memories; every screen agrees,
## leaving the run is no way round it, and a run gone on with keeps count.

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


func after_each() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _begin() -> void:
	papo = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)


func _on_host() -> PlayerBody:
	return host.session.body(shells.peer_id(papo))


func _own() -> PlayerBody:
	return papo.session.body(shells.peer_id(papo))


func _kill(body: PlayerBody) -> void:
	body.meters.health = 0.0
	body.meters._die(&"thirst")


func _papo_dies() -> void:
	_kill(_on_host())
	assert_true(await shells.wait(func() -> bool: return _own().meters.dead, SYNC_S), "Papo's game knows")


func _onward() -> void:
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == host.travel.history.current_index(), SYNC_S))
	await wait_seconds(0.5)


func test_a_dead_friend_lands_with_the_others_once() -> void:
	await _begin()
	var tuning := PartyTuning.standard()
	_on_host().inventory.add(&"rope", 1)
	_on_host().inventory.add(&"brujula_rota", 1)
	await _papo_dies()
	assert_lt(host.session.body(1).meters.morale_ceiling, 100.0, "the host carries it")
	var line := papo.hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	assert_string_starts_with(line.returns_text(HudText.load_default(), "es"), HudText.load_default().line(&"returns_next", "es"))
	var told: Array = []
	papo.session.friends_back.connect(func(peers: Array[int]) -> void: told.append_array(peers))
	await _onward()
	var body := _on_host()
	assert_false(body.meters.dead)
	assert_false(body.downed)
	assert_almost_eq(body.meters.health, tuning.return_health, 1.0)
	assert_almost_eq(body.meters.thirst, tuning.return_meters, 1.0)
	assert_eq(body.inventory.count_id(&"rope"), 0, "the bag is empty")
	assert_eq(body.inventory.count_id(&"brujula_rota"), 1, "but for the secret, which is the party's")
	assert_eq(host.session.body(1).meters.morale_ceiling, 100.0, "nobody mourns who is back")
	assert_eq(told, [shells.peer_id(papo)])
	assert_true(await shells.wait(func() -> bool: return not _own().meters.dead and not _own().downed and _own().meters.health > 0.0, SYNC_S), "he stands on his own screen")
	assert_true(_own().camera.enabled, "and sees himself")
	var text := HudText.load_default()
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.shown_text() == text.line(&"returned_self", "es"), 8.0), "he reads that he is back")
	assert_true(await shells.wait(func() -> bool: return host.hud.notice.shown_text().begins_with("Volvió Papo"), 2.0), "and so does the host")
	for key: StringName in [&"friend_returns_next", &"friend_returns_no_more", &"returned_self", &"returned_friend", &"returned_friend_down", &"friend_across_down"]:
		for locale: String in ["es", "en"]:
			var line_text: String = text.line(key, locale).replace("%s", "Compañero Lázaro")
			assert_eq(" ".join(HudNotice.rows_of(line_text)), line_text, "said whole")
	# al-caido-lo-suyo: a page that waited while he lay on the ground does not open as he dies.
	var card: LibretaCard = LibretaKeeper.of(papo.session).card
	for page: String in ["Volví.", "Y otra."]:
		card.show_page("Día 2", page)
	# The second death is the last.
	await _papo_dies()
	assert_eq(card.waiting(), 0)
	assert_false(card.is_showing(), "no page of the living")
	assert_string_starts_with(line.returns_text(HudText.load_default(), "es"), HudText.load_default().line(&"returns_no_more", "es"))
	assert_true(await shells.wait(func() -> bool: return host.hud.notice.shown_text().begins_with("Papo ya no vuelve en este viaje"), RunHud.RETURN_WORD_AFTER_S + 6.0), "al-caido-lo-suyo: and so does his friend")
	await _onward()
	assert_true(_on_host().meters.dead)
	assert_true(_own().meters.dead)


func test_a_release_brings_him_and_a_restart_does_not() -> void:
	await _begin()
	await _onward()
	await _papo_dies()
	host.travel.restart()
	await wait_seconds(0.5)
	assert_true(_on_host().meters.dead, "back on the previous island, nobody returns")
	var back: Array[int] = []
	host.session.friends_back.connect(func(peers: Array[int]) -> void: back.append_array(peers))
	host.travel.release()
	assert_true(await shells.wait(func() -> bool: return not _own().meters.dead, SYNC_S))
	assert_eq(host.travel.history.current_index(), 2)
	assert_eq(back, [shells.peer_id(papo)] as Array[int], "and the others are told who came back")


func test_the_host_comes_back_too() -> void:
	await _begin()
	_kill(host.session.body(1))
	await _onward()
	assert_false(host.session.body(1).meters.dead)
	assert_false(papo.session.body(1).meters.dead)


func test_leaving_is_no_way_round_it() -> void:
	await _begin()
	await _papo_dies()
	var peer: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S))
	host.session._remove_player(peer)
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return _on_host() != null, SYNC_S))
	assert_true(_on_host().meters.dead, "still dead")
	assert_eq(host.session.removed_names(), [] as Array[String], "and counted once")
	assert_true(await shells.wait(func() -> bool: return _own() != null and _own().meters.dead, SYNC_S))
	await _onward()
	assert_false(_on_host().meters.dead, "back with the landing like anybody")


func test_who_is_disconnected_waits_for_a_later_landing() -> void:
	await _begin()
	await _papo_dies()
	var peer: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S))
	host.travel.travel(host.travel.next_id())
	assert_true(host.session.body(peer).meters.dead)
	assert_false(host.session.body(peer).meters.came_back)


func test_a_run_gone_on_with_keeps_count() -> void:
	await _begin()
	await _papo_dies()
	await _onward()
	await _papo_dies()
	assert_true((RunSaveKeeper.of(host.session) as PartySaveKeeper).leave())
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	papo._leave_host_lost()
	shells.go_home(papo)
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run())
	await wait_seconds(0.5)
	assert_true(_on_host().meters.dead)
	assert_true(_on_host().meters.came_back)
	await _onward()
	assert_true(_on_host().meters.dead)


func test_dead_in_the_file_and_back_at_the_next_landing() -> void:
	await _begin()
	await _papo_dies()
	assert_true((RunSaveKeeper.of(host.session) as PartySaveKeeper).leave())
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	papo._leave_host_lost()
	shells.go_home(papo)
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S))
	assert_true(await shells.begin_run())
	await wait_seconds(0.5)
	assert_true(_on_host().meters.dead)
	await _onward()
	assert_false(_on_host().meters.dead)


# de-cangrejo: the crab outlives the island, so whoever comes back no more has it again on the next one.
func test_a_crab_goes_on_to_the_next_island() -> void:
	await _begin()
	_on_host().meters.came_back = true
	await _papo_dies()
	var id: int = shells.peer_id(papo)
	Cangrejos.of(papo.session).ask(Cangrejos.Ask.COME, 1)
	assert_true(await shells.wait(func() -> bool: return Cangrejos.of(papo.session).has(id), SYNC_S), "a crab")
	host.session.spawn_pickup(&"coco", 1, Cangrejos.of(host.session)._crabs[id].at)
	assert_true(Cangrejos.of(host.session).answer(id, Cangrejos.Ask.CARRY))
	await _onward()
	assert_true(await shells.wait(func() -> bool: return Cangrejos.of(papo.session).has(id), SYNC_S), "still one")
	assert_false(Cangrejos.of(host.session).carries(id), "the coconut stayed behind")
	var crab: Vector2 = Cangrejos.of(papo.session).looks[id].target
	assert_lt(crab.distance_to(host.session.body(1).position), 20.0 * 16.0, "with the others")
