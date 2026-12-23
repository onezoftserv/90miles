extends GutTest
## oficio-cierto with a host and a client over ENet on localhost (real shells, ShellHarness): each
## player picks their oficio in the lobby, the host hands every player their kit once as the run sets
## their background, the client sees its kit in its own bag, and a client that drops and comes back
## takes its body over with no second kit. The 1-player cases are in test_oficio_cierto_solo.gd.

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _button(screen: OficioScreen, name_es: String) -> Button:
	for button: Button in screen.buttons():
		if button.text.begins_with(name_es):
			return button
	return null


func test_each_player_picks_in_the_lobby_and_the_host_hands_the_kits() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"mecanico"
	var lobby := papo.screen as LobbyScreen
	assert_not_null(lobby)
	if lobby == null:
		return
	assert_true(lobby.oficio_button.visible, "the client's lobby offers the oficio")
	assert_eq(lobby.oficio_button.text, "Tu oficio: Pescadora", "in the words of the second seat's look, a woman (mijo-y-mija)")
	lobby.oficio_button.pressed.emit()
	assert_not_null(lobby.oficio_screen, "the oficio window opens over the lobby")
	_button(lobby.oficio_screen, "Médica").pressed.emit()
	await wait_process_frames(2)
	assert_null(lobby.oficio_screen)
	assert_eq(lobby.oficio_button.text, "Tu oficio: Médica", "the row shows the pick")
	assert_eq(papo.settings.background_id, &"medico", "kept in the install's settings")
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_on_host.background_id == &"medico"), "the client plays its lobby pick")
	assert_eq(papo_on_host.inventory.count_id(&"aloe"), 2, "the host hands the client's kit")
	assert_eq(papo_on_host.inventory.count_id(&"cloth"), 2)
	var papo_own: PlayerBody = papo.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_own.inventory.count_id(&"aloe") == 2), "and the client sees it in its bag")
	var yuni: PlayerBody = host.session.body(1)
	assert_eq(yuni.inventory.count_id(&"pliers"), 1, "the host's own kit")
	assert_eq(yuni.inventory.count_id(&"nails"), 4)
	assert_eq(yuni.inventory.count_id(&"aloe"), 0, "and nobody else's")
	# A second ask hands nothing.
	Oficio.of(papo_own).choose(&"medico")
	await wait_process_frames(6)
	assert_eq(papo_on_host.inventory.count_id(&"aloe"), 2, "one kit a run")


func test_a_client_that_comes_back_gets_no_second_kit() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	papo.settings.background_id = &"ex_militar"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var old_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(old_id)
	assert_true(await shells.wait(func() -> bool: return papo_on_host.inventory.count_id(&"machete") == 1), "his machete")
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		var id: int = shells.peer_id(papo)
		return id != old_id and host.session.body(id) == papo_on_host and not host.session.is_dropped(id)
	assert_true(await shells.wait(back), "Papo takes his body over")
	await wait_process_frames(10)
	assert_eq(papo_on_host.inventory.count_id(&"machete"), 1, "and no second machete")
	assert_eq(papo_on_host.background_id, &"ex_militar")
