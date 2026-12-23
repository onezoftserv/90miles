extends GutTest
## de-una-pantalla-a-otra (ui-shell "A run begins and ends on a page turned") with two real shells over ENet
## on localhost (ShellHarness): each peer turns its own page, and nobody waits for another's. With the
## host's fade standing still over a dark screen, the client's run starts, its page clears, its run ends on
## its own summary, and after the host's "Otra vez" it goes to the new lobby when it is done reading.

const SEEDS: Array[int] = [101, 202, 303]

var shells: ShellHarness
var _seeds: Array[int] = []


func before_each() -> void:
	_seeds = SEEDS.duplicate()
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_nobody_waits_for_a_teammates_page() -> void:
	var host := shells.add_host("Yuni", func() -> int: return _seeds.pop_front())
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	host.with_pages = true
	papo.with_pages = true
	# de-una-pantalla-a-otra: the client's fade believes it is on a screen.
	papo.fade.draws = true
	# The host's page never moves: its screen stays as it was when each one began.
	host.fade.set_process(false)
	assert_true(await shells.begin_run(), "both are in the run")
	assert_true(host.fade.opening, "the host's page is up")
	assert_true(papo.fade.opening or not papo.fade.is_busy(), "and the client's own")
	assert_true(await shells.wait(func() -> bool: return not papo.fade.is_busy()), "the client's clears by itself")
	assert_eq(host.fade.phase, ScreenFade.Phase.OUT, "while the host's still covers")
	assert_eq(papo.flow, GameShell.Flow.RUN)
	assert_true(await shells.end_run(), "each has its summary at once, whatever its fade does")
	assert_true(papo.fade.is_busy(), "the client's own breath")
	assert_eq(papo.fade.phase, ScreenFade.Phase.CLOSE, "its dark closes on whoever fell last")
	assert_true(await shells.wait(func() -> bool: return not papo.fade.is_busy()))
	var old_session: int = papo.session.get_instance_id()
	host.fade._finish()
	(host.screen as SummaryScreen).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	(host.screen as SummaryScreen).restart_button.pressed.emit()
	assert_eq(host.flow, GameShell.Flow.LOBBY, "the host's new lobby is there at once")
	assert_eq(host.fade.phase, ScreenFade.Phase.OUT, "under its page, which stands still")
	var there := func() -> bool:
		return papo.flow == GameShell.Flow.LOBBY and papo.session != null and papo.session.get_instance_id() != old_session
	var reading := papo.screen as SummaryScreen
	assert_true(await shells.wait(func() -> bool: return reading.restart_button.visible), "the client is called")
	assert_eq(papo.screen, reading, "and reads on")
	assert_false(papo.fade.is_busy(), "with no page turned under them")
	reading.shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	reading.restart_button.pressed.emit()
	assert_true(there.call(), "in the new lobby when they say so")
	assert_true(papo.fade.is_busy(), "on a page of their own")
	assert_true(await shells.wait(func() -> bool: return not papo.fade.is_busy()), "that clears")
