extends GutTest
## vuelve-a-entrar (coop-networking "A silent host is said") with two real shells over ENet
## (ShellHarness): the line stops, so Papo hears nothing from Yuni; his player walks on for
## PlayerNet.SILENCE_S and then stands, his notice row saying why; the line comes back and he walks
## again, told so once. The host's own screen says nothing.

const SYNC_S: float = 10.0

var shells: ShellHarness
var _text: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	get_tree().multiplayer_poll = true
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_a_silent_host_is_said_and_the_player_waits() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	var peer: int = shells.peer_id(papo)
	var mine := papo.session.body(peer)
	var silent: String = _text.line(HostWatch.SILENT, CoopSession.locale_of(papo.session))
	await wait_seconds(0.5)
	assert_false(mine.net.waits_for_host(), "the host is heard")
	mine.intent.direction = Vector2.RIGHT
	get_tree().multiplayer_poll = false
	await wait_seconds(PlayerNet.SILENCE_S * 0.5)
	assert_false(papo.hud.notice.has_line(silent), "a short gap says nothing")
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.shown_text() == silent, SYNC_S), "the row says the host is gone")
	var stood: Vector2 = mine.position
	await wait_seconds(1.5)
	assert_eq(mine.position, stood, "his player stands and waits")
	assert_eq(papo.hud.notice.shown_text(), silent, "said for as long as it lasts")
	assert_false(host.hud.notice.has_line(silent), "the host has no line to lose")
	get_tree().multiplayer_poll = true
	var back: String = _text.line(HostWatch.BACK, CoopSession.locale_of(papo.session))
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.shown_text() == back, SYNC_S), "and that it is back")
	assert_false(mine.net.waits_for_host())
	mine.intent.direction = Vector2.LEFT
	var from: float = host.session.body(peer).position.x
	assert_true(await shells.wait(func() -> bool: return absf(host.session.body(peer).position.x - from) > 4.0, SYNC_S), "he walks again on the host")
