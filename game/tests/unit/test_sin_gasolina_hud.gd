extends GutTest
## sin-gasolina on screen, in whole shells (ShellHarness): who was rowed away reads how long is left, and
## both read a joke when they are set ashore again.

const TIMEOUT_S: float = 8.0

var net: ShellHarness


func before_each() -> void:
	net = ShellHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _lines(shell: GameShell) -> String:
	return "|".join(shell.hud._return_lines) + "|" + shell.hud.notice.shown_text()


func test_they_read_the_wait_and_both_read_that_they_are_back() -> void:
	var host := net.add_host("Yuni", func() -> int: return 21)
	var papo: GameShell = await net.join_lobby("Papo")
	assert_true(await net.begin_run())
	net.silence_input()
	var id: int = net.peer_id(papo)
	var body := host.session.body(id)
	var keeper := SinGasolina.of(host.session)
	keeper.tuning = keeper.tuning.duplicate() as SinGasolinaTuning
	keeper.tuning.wait_s = 2.0
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	CaptureScene.of(host.session).on_rowed_out([body] as Array[PlayerBody], body.position)
	var gone: bool = await wait_until(func() -> bool: return _lines(host).contains(SinGasolinaTuning.standard().of_gone(1, "Papo", "es")), TIMEOUT_S)
	var wait := papo.hud.find_child(String(TakenWait.NODE_NAME), true, false) as TakenWait
	assert_true(await wait_until(func() -> bool: return wait.visible and wait.text.contains("gasolina"), TIMEOUT_S), "Papo reads how long")
	assert_lte(wait.get_rect().end.y, papo.hud.watching_panel.position.y - 1.0, "in its own window, over the watching line")
	assert_true(papo.hud.panel_rects().has(wait.get_global_rect()), "which marks of the world keep off")
	assert_eq(GameShell.waiting_text(papo.session), "", "and not that he is ahead of anybody")
	var own := host.hud.find_child(String(TakenWait.NODE_NAME), true, false) as TakenWait
	assert_false(own.visible, "Yuni has nothing to wait for")
	var words := SinGasolinaTuning.standard()
	assert_true(gone, "Yuni reads that they took him, and that he comes back")
	assert_true(await wait_until(func() -> bool: return _lines(host).contains(words.of_them(1, "Papo", "es")), TIMEOUT_S), "Yuni reads who is back")
	assert_true(await wait_until(func() -> bool: return _lines(papo).contains(words.of_self(1, "es")), TIMEOUT_S), "and Papo why")
	assert_true(await wait_until(func() -> bool: return not wait.visible, TIMEOUT_S))
