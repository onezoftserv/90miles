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


# donde-ibas: the way there is dead and the way back is not. The player stands still all the same, and it is said.
func test_a_player_nobody_hears_is_told_too() -> void:
	shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	var mine := papo.session.body(shells.peer_id(papo))
	var silent: String = _text.line(HostWatch.SILENT, CoopSession.locale_of(papo.session))
	await wait_seconds(0.5)
	var send: Callable = mine.net._send
	mine.net._send = func(_intents: Array[PendingIntent]) -> void: pass
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.shown_text() == silent, SYNC_S), "the row says so")
	assert_false(mine.net.waits_for_host(), "though the host is heard all along")
	mine.net._send = send
	var back: String = _text.line(HostWatch.BACK, CoopSession.locale_of(papo.session))
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.shown_text() == back, SYNC_S))


# suelta-al-caer: ENet asks a silent host again after twice as long each time and can take over a minute to
# give it up; the client's own game does after HOST_GIVEN_UP_S, and offers the way back.
func test_a_host_silent_for_too_long_is_given_up() -> void:
	shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	assert_true(await shells.begin_run(), "in the run")
	var mine := papo.session.body(shells.peer_id(papo))
	await wait_seconds(0.5)
	get_tree().multiplayer_poll = false
	mine.net.silent_s = CoopSession.HOST_GIVEN_UP_S - 1.0
	await wait_physics_frames(3)
	assert_eq(papo.session.multiplayer.multiplayer_peer.get_connection_status(), MultiplayerPeer.CONNECTION_CONNECTED, "not a moment sooner")
	mine.net.silent_s = CoopSession.HOST_GIVEN_UP_S
	await wait_physics_frames(3)
	get_tree().multiplayer_poll = true
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, 2.0), "the lost-connection screen")
