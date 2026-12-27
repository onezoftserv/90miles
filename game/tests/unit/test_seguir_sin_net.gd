extends GutTest
## seguir-sin (escape-routes "Going on without waiting"), three friends in real shells over ENet (ShellHarness): two
## wait on the next shore and Papo has left the keyboard on the island. Any of the two may ask to go on; Papo's own
## screen calls him, a key of his stops it, and with no answer he lands with them, alive and with his bag.

const LAND_S: float = 40.0
const SYNC_S: float = 10.0

var shells: ShellHarness
var host: GameShell
var papo: GameShell
var chela: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _keeper(shell: GameShell) -> SeguirSin:
	return SeguirSin.of(shell.session)


func _moon(shell: GameShell) -> LunaCall:
	return shell.hud.get_node(NodePath(LunaCall.NODE_NAME)) as LunaCall


# Yuni and chela across, Papo ashore and, with `away`, long gone from the keyboard.
func _two_wait(away: bool = true) -> bool:
	host = shells.add_host("Yuni", func() -> int: return 7)
	papo = await shells.join_lobby("Papo")
	chela = await shells.join_lobby("chela")
	for shell: GameShell in [papo, chela]:
		shell.session.sky = null
	if not await shells.begin_run():
		return false
	for shell: GameShell in shells.shells:
		for peer: int in [shells.peer_id(host), shells.peer_id(chela)]:
			IslandArrival.hold(shell.session.body(peer))
	# What he had in his hands as the run began has come through by then.
	await wait_physics_frames(60)
	host.session._idle._still_s[shells.peer_id(papo)] = 500.0 if away else 0.0
	return await shells.wait(func() -> bool: return chela.session.body(shells.peer_id(papo)).net.net_idle == away, SYNC_S)


# The whole call goes by on Papo's screen.
func _time_goes_by() -> void:
	_keeper(host)._rung_s = SeguirSin.CALL_S
	_keeper(papo).left_s = 0.05


func test_nobody_answers_and_he_lands_with_the_rest() -> void:
	assert_true(await _two_wait())
	var id: int = shells.peer_id(papo)
	var mine: PlayerBody = host.session.body(id)
	mine.inventory.add(&"rope", 2)
	mine.meters.thirst = 41.0
	assert_false(_keeper(papo).may_ask(id), "whoever is ashore does not ask")
	assert_true(LunaCall.offer(_keeper(chela), shells.peer_id(chela), HudText.load_default(), "es", InputLabels.Device.KEYBOARD).ends_with("Seguir sin esperar a Papo"))
	var hands := chela.hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	assert_true(hands.offers_go_on(), "the phone's button is there for it")
	_keeper(chela).ask()
	assert_true(await shells.wait(func() -> bool: return _moon(papo).shows == LunaCall.Shows.CALL, SYNC_S), "his screen calls him")
	assert_false(hands.offers_go_on(), "one call at a time")
	assert_eq(_moon(chela).shows, LunaCall.Shows.NOTHING)
	assert_true(_moon(papo).words.text.contains("Yuni y chela"))
	_time_goes_by()
	var first: int = host.island.get_instance_id()
	assert_true(await shells.wait(func() -> bool: return is_instance_valid(papo.island) and is_instance_valid(host.island) and host.island.get_instance_id() != first and not papo.session.body(id).left_island, LAND_S), "all on the next island")
	assert_false(mine.meters.dead)
	assert_false(mine.taken)
	assert_eq(mine.inventory.count_id(&"rope"), 2, "with what he carried")
	assert_almost_eq(mine.meters.thirst, 41.0, 3.0, "neither worse nor better off")
	assert_eq(_moon(papo).shows, LunaCall.Shows.BROUGHT, "and he reads what happened when he comes back")
	_moon(papo)._process(60.0)
	assert_eq(_moon(papo).shows, LunaCall.Shows.BROUGHT, "however long that takes")
	var key := InputEventKey.new()
	key.pressed = true
	_moon(papo)._heard(key)
	_moon(papo)._process(1.0)
	assert_eq(_moon(papo).shows, LunaCall.Shows.BROUGHT, "the key that wakes the screen does not take it away")
	_moon(papo)._process(LunaCall.READ_S)
	assert_eq(_moon(papo).shows, LunaCall.Shows.NOTHING)


func test_any_key_of_his_stops_it() -> void:
	assert_true(await _two_wait())
	_keeper(host).ask()
	assert_true(await shells.wait(func() -> bool: return _moon(papo).shows == LunaCall.Shows.CALL, SYNC_S))
	_keeper(papo)._said_s = INF
	var key := InputEventKey.new()
	key.pressed = true
	_moon(papo)._heard(key)
	assert_true(await shells.wait(func() -> bool: return _keeper(papo).calling.is_empty() and _keeper(chela).calling.is_empty(), SYNC_S))
	assert_eq(_moon(papo).shows, LunaCall.Shows.NOTHING)
	assert_false(_keeper(host).may_ask(shells.peer_id(host)), "he is here: no more offer")
	assert_eq(chela.hud.notice.shown_text(), "¡Apareció Papo!")


func test_only_his_own_copy_can_say_that_nobody_answered() -> void:
	assert_true(await _two_wait())
	var id: int = shells.peer_id(papo)
	_keeper(host).ask()
	assert_true(await shells.wait(func() -> bool: return _keeper(papo).calling.has(id), SYNC_S))
	# His line is bad: his copy got the call and nothing it says comes through.
	_keeper(papo).set_process(false)
	_keeper(host)._rung_s = SeguirSin.CALL_S + 1.0
	_keeper(host).left_s = 0.0
	_keeper(chela).left_s = 0.0
	_keeper(chela).request_nobody.rpc_id(CoopSession.HOST_ID)
	await wait_physics_frames(30)
	assert_false(host.session.body(id).left_island, "the time of the others decides nothing")
	assert_true(_keeper(host).calling.has(id))
	_keeper(host)._rung_s = SeguirSin.CALL_S + SeguirSin.LATE_S
	assert_true(await shells.wait(func() -> bool: return _keeper(chela).calling.is_empty(), SYNC_S), "with no word at all the call ends")
	assert_false(host.session.body(id).left_island)


func test_too_early_is_not_believed() -> void:
	assert_true(await _two_wait())
	var id: int = shells.peer_id(papo)
	_keeper(host).ask()
	assert_true(await shells.wait(func() -> bool: return _keeper(papo).calling.has(id), SYNC_S))
	_keeper(papo).request_nobody.rpc_id(CoopSession.HOST_ID)
	await wait_physics_frames(30)
	assert_false(host.session.body(id).left_island)


func test_nobody_is_called_who_is_at_the_keys_or_without_signal() -> void:
	assert_true(await _two_wait(false))
	var id: int = shells.peer_id(papo)
	assert_false(_keeper(host).may_ask(shells.peer_id(host)), "he plays")
	host.session._idle._still_s[id] = 500.0
	assert_true(await shells.wait(func() -> bool: return _keeper(host).may_ask(shells.peer_id(host)), SYNC_S))
	host.session.body(id).net.net_silent = true
	host.session.set_physics_process(false)
	assert_false(_keeper(host).may_ask(shells.peer_id(host)), "no signal: he may well be at the keys")
	host.session.set_physics_process(true)
	host.session.body(id).meters.dead = true
	assert_false(_keeper(host).may_ask(shells.peer_id(host)), "nobody left to wait for")


func test_the_key_that_answers_does_nothing_else() -> void:
	assert_true(await _two_wait())
	var own: PlayerBody = papo.session.body(shells.peer_id(papo))
	_keeper(host).ask()
	assert_true(await shells.wait(func() -> bool: return _moon(papo).shows == LunaCall.Shows.CALL, SYNC_S))
	assert_true(own.menu_holds_input, "no step and no blow")
	assert_false(papo.hud.input_open(), "nothing used and nothing given")
	_keeper(papo)._said_s = INF
	Input.action_press(&"attack")
	var key := InputEventKey.new()
	key.pressed = true
	_moon(papo)._heard(key)
	assert_true(await shells.wait(func() -> bool: return _moon(papo).shows == LunaCall.Shows.NOTHING, SYNC_S))
	assert_true(own.menu_holds_input, "not while the key is still down")
	Input.action_release(&"attack")
	await wait_process_frames(2)
	assert_false(own.menu_holds_input)
	assert_true(papo.hud.input_open())


func test_a_word_nobody_read_waits_behind_the_next_call() -> void:
	assert_true(await _two_wait())
	var id: int = shells.peer_id(papo)
	_moon(papo)._on_brought([id] as Array[int])
	_moon(papo)._on_called([id] as Array[int], 1)
	assert_eq(_moon(papo).shows, LunaCall.Shows.CALL)
	_moon(papo)._on_called_off(id)
	assert_eq(_moon(papo).shows, LunaCall.Shows.BROUGHT, "he reads that he was carried over")
	assert_true(_moon(papo).words.text.contains("saco de arroz"))
	papo.session.body(id).meters.dead = true
	_moon(papo)._process(0.1)
	assert_false(_moon(papo).words.text.contains("saco de arroz"), "no joke over his own body")
	_moon(papo)._process(LunaCall.READ_S)
	assert_eq(_moon(papo).shows, LunaCall.Shows.NOTHING)


func test_the_chat_key_that_answers_neither_points_nor_opens_the_wheel() -> void:
	assert_true(await _two_wait())
	_keeper(host).ask()
	assert_true(await shells.wait(func() -> bool: return _moon(papo).shows == LunaCall.Shows.CALL, SYNC_S))
	var wheel: QuickChatWheel = papo.hud.wheel
	watch_signals(wheel)
	_moon(papo).set_process(false)
	Input.action_press(QuickChatWheel.ACTION)
	wheel._process(0.05)
	wheel._process(QuickChatWheel.TAP_S + 0.1)
	assert_false(wheel.visible, "no wheel under the call")
	Input.action_release(QuickChatWheel.ACTION)
	wheel._process(0.05)
	assert_signal_not_emitted(wheel, "pointed")
	_moon(papo).set_process(true)


func test_a_menu_that_closes_by_itself_under_the_call_holds_nobody_after() -> void:
	assert_true(await _two_wait())
	var own: PlayerBody = papo.session.body(shells.peer_id(papo))
	papo.hud.pause_menu.open()
	_keeper(host).ask()
	assert_true(await shells.wait(func() -> bool: return _moon(papo).shows == LunaCall.Shows.CALL, SYNC_S))
	papo.hud.pause_menu.resume()
	await wait_process_frames(2)
	assert_true(own.menu_holds_input, "the call still holds him")
	_keeper(papo)._said_s = INF
	_keeper(papo).here()
	assert_true(await shells.wait(func() -> bool: return _moon(papo).shows == LunaCall.Shows.NOTHING, SYNC_S))
	await wait_process_frames(2)
	assert_false(own.menu_holds_input, "and he walks again")
