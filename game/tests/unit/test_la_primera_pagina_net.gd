extends GutTest
## la-primera-pagina with a host and a client, real shells over ENet on localhost (ShellHarness): the run menu
## and the map stop nothing in co-op, so on the client's screen a page of the libreta waits behind them, and
## the button that picks "Seguir" turns no page.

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


# Papo's shell, in Yuni's run, on his own first run. Null on a timeout.
func _papo() -> GameShell:
	shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null or not await shells.begin_run():
		fail_test("both in the run")
		return null
	return papo


func _joypad_a(pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_A
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func test_a_page_waits_behind_a_clients_menu_and_map() -> void:
	var papo := await _papo()
	if papo == null:
		return
	var card: LibretaCard = LibretaKeeper.of(papo.session).card
	var menu: PauseMenu = papo.hud.pause_menu
	card.set_process(false)
	card.dismiss()
	assert_eq(card.header_shown(), "Cómo se juega")
	for open: Callable in [menu.open, menu.toggle_map]:
		card._process(0.1)
		assert_true(card.visible)
		var left: float = card.time_left()
		assert_true(open.call())
		assert_false(get_tree().paused, "nothing pauses")
		card._process(3.0)
		assert_eq(card.time_left(), left, "its time stands still")
		assert_false(card.visible)
		menu.resume()
		card._process(0.1)
		assert_true(card.visible, "and it comes back")
		assert_almost_eq(card.time_left(), left - 0.1, 0.001)


func test_the_button_that_closes_a_clients_menu_turns_no_page() -> void:
	var papo := await _papo()
	if papo == null:
		return
	var card: LibretaCard = LibretaKeeper.of(papo.session).card
	card.set_process(false)
	# Nothing to press it on where he stands.
	var body: PlayerBody = papo.session.body(shells.peer_id(papo))
	body.set_physics_process(false)
	body.global_position = Vector2(-400.0, -400.0)
	papo.hud.prompt.set_physics_process(false)
	papo.hud.prompt.tick(0.1)
	card._process(LibretaCard.DISMISS_AFTER_S + 0.1)
	var promise: String = card.header_shown()
	assert_ne(promise, "Cómo se juega")
	papo.hud.pause_menu.open()
	_joypad_a(true)
	_joypad_a(false)
	assert_false(papo.hud.pause_menu.visible, "A picked \"Seguir\"")
	assert_eq(card.header_shown(), promise, "and the promise is still on show")
	card._process(0.1)
	_joypad_a(true)
	_joypad_a(false)
	assert_eq(card.header_shown(), "Cómo se juega", "with the menu gone, the same button turns it")
