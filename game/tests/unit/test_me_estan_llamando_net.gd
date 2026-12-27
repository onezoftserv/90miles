extends GutTest
## me-estan-llamando (coop-networking "A phone that leaves says so") with real shells over ENet
## (ShellHarness): Papo's phone takes him out of the run and he is back on the same line, or on a new one;
## then the host's phone leaves, and everybody waits under a window until it is back or for good.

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
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _line(shell: GameShell, id: StringName, who: String) -> String:
	return _text.line(id, CoopSession.locale_of(shell.session)) % who


func _row(shell: GameShell, player_name: String) -> String:
	for row: String in shell.hud.teammate_rows():
		if row.begins_with(player_name + " "):
			return row
	return ""


# Yuni hosting, Dayana and Papo, all in the run (or in the lobby); empty when it did not start.
func _trio(in_run: bool = true) -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var dayana := await shells.join_lobby("Dayana")
	var papo := await shells.join_lobby("Papo")
	assert_not_null(dayana)
	assert_not_null(papo)
	if dayana == null or papo == null:
		return []
	dayana.session.sky = null
	papo.session.sky = null
	if in_run:
		assert_true(await shells.begin_run(), "in the run")
		await wait_seconds(0.5)
	return [host, dayana, papo] as Array[GameShell]


# Walks `shell`'s player on its own screen until the host has seen it move.
func _walks(shell: GameShell) -> bool:
	var peer: int = shells.peer_id(shell)
	var there: PlayerBody = shells.shells[0].session.body(peer)
	var from: float = there.position.x
	var mine: PlayerBody = shell.session.body(peer)
	mine.intent.direction = Vector2.LEFT
	var moved: bool = await shells.wait(func() -> bool: return absf(there.position.x - from) > 4.0, SYNC_S)
	mine.intent.direction = Vector2.ZERO
	return moved


func test_a_friend_on_the_phone_is_said_and_waited_for() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var host: CoopSession = trio[0].session
	var papo := trio[2]
	var peer: int = shells.peer_id(papo)
	papo.session.say_away(true)
	for shell: GameShell in [trio[0], trio[1]]:
		assert_true(await shells.wait(func() -> bool: return shell.session.is_away(peer), 2.0), "at once, not after a silence")
		assert_true(await shells.wait(func() -> bool: return _row(shell, "Papo").ends_with(TeammateBlock.AWAY_WORD), SYNC_S), _row(shell, "Papo"))
		assert_true(shell.hud.notice.has_line(_line(shell, FriendWatch.AWAY, "Papo")))
		assert_true(shell.session.is_dropped(peer), "whatever leaves a dropped player alone leaves him alone")
	assert_true(host.body(peer).downed)
	assert_gt(host.disconnect_time_left(peer), CoopSession.AWAY_S - 5.0, "for longer than a line that dropped")
	papo.session.say_away(false)
	for shell: GameShell in [trio[0], trio[1]]:
		assert_true(await shells.wait(func() -> bool: return not shell.session.is_dropped(peer), SYNC_S))
		assert_true(await shells.wait(func() -> bool: return shell.hud.notice.has_line(_line(shell, FriendWatch.HOME, "Papo")), SYNC_S))
		assert_false(_row(shell, "Papo").ends_with(TeammateBlock.AWAY_WORD))
	assert_false(host.body(peer).downed)
	assert_true(await shells.wait(func() -> bool: return not papo.session.body(peer).downed, SYNC_S), "up on his own screen")
	assert_true(await _walks(papo), "and he walks")


func test_back_on_a_new_line_the_same_body_waits() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var host: CoopSession = trio[0].session
	var old: int = shells.peer_id(trio[2])
	var body: PlayerBody = host.body(old)
	trio[2].session.say_away(true)
	assert_true(await shells.wait(func() -> bool: return host.is_away(old), SYNC_S))
	shells.drop(trio[2])
	await wait_seconds(0.5)
	assert_gt(host.disconnect_time_left(old), CoopSession.AWAY_S - 10.0, "the line going does not shorten the wait")
	shells.rejoin(trio[2])
	assert_true(await shells.wait(func() -> bool: return trio[2].session != null and host.body(shells.peer_id(trio[2])) == body, SYNC_S), "the same body")
	assert_false(body.downed)
	assert_false(body.net.net_away)
	for shell: GameShell in [trio[0], trio[1]]:
		assert_true(await shells.wait(func() -> bool: return shell.hud.notice.has_line(_line(shell, FriendWatch.HOME, "Papo")), SYNC_S), "said on both")


func test_somebody_who_never_hangs_up_leaves_the_run() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var host: CoopSession = trio[0].session
	var peer: int = shells.peer_id(trio[2])
	trio[2].session.say_away(true)
	assert_true(await shells.wait(func() -> bool: return host.is_away(peer), SYNC_S))
	host.shorten_drop(peer, 0.1)
	assert_true(await shells.wait(func() -> bool: return host.body(peer) == null, SYNC_S))
	assert_false(host.multiplayer.get_peers().has(peer), "and the line with nobody on it is closed")
	assert_true(await shells.wait(func() -> bool: return trio[2].host_lost_screen != null, SYNC_S), "which that game finds out")


func test_the_hosts_phone_stops_the_run_for_everybody() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var clients: Array[GameShell] = [trio[1], trio[2]]
	trio[0].session.say_away(true)
	for shell: GameShell in clients:
		assert_true(await shells.wait(func() -> bool: return shell.away_screen != null, 2.0), "at once")
		assert_eq(shell.away_screen.message.text, HostLostScreen.AWAY)
		assert_true(shell.hud.screen_shown, "nothing under it can be asked of the host")
		assert_false(shell.hud.input_open())
		assert_eq(shell.flow, GameShell.Flow.RUN, "the run is not lost")
		assert_false(shell.away_screen.back_button.visible, "the way out is not offered for a short look")
	assert_null(trio[0].away_screen, "the host has nobody to wait for")
	# This test's host has not stopped: its states go on, and the window stays for as long as it has not said it is back.
	await wait_seconds(1.0)
	assert_not_null(clients[0].away_screen)
	trio[0].session.say_away(false)
	for shell: GameShell in clients:
		assert_true(await shells.wait(func() -> bool: return shell.away_screen == null, SYNC_S))
		assert_false(shell.hud.screen_shown)
		assert_false(shell.hud.notice.has_line(_text.line(HostWatch.SILENT, CoopSession.locale_of(shell.session))), "no word of a lost signal")
		assert_true(await _walks(shell), "and the run goes on")


# al-alcance-del-dedo: the host writes to somebody, Papo looks at the message, and is back first.
func test_two_phones_away_at_once_leave_nobody_out() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var host: CoopSession = trio[0].session
	var papo := trio[2]
	var body: PlayerBody = host.body(shells.peer_id(papo))
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	var now: Array[float] = [1000.0]
	var call := PhoneCall.new()
	call.clock = func() -> float: return now[0]
	host.say_away(true)
	assert_true(await shells.wait(func() -> bool: return papo.away_screen != null, SYNC_S))
	call.leave(papo)
	now[0] += 60.0
	call.come_back(papo)
	await wait_seconds(0.5)
	assert_eq(papo.flow, GameShell.Flow.RUN, "still in the run, with nobody there to join")
	assert_not_null(papo.away_screen)
	assert_false(host.is_dropped(shells.peer_id(papo)), "the host reads that he is back when it is")
	host.say_away(false)
	assert_true(await shells.wait(func() -> bool: return papo.screen is JoinScreen, SYNC_S), "a new line, now that somebody answers")
	shells._close(shells.apis[2])
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.session != null and host.body(shells.peer_id(papo)) == body, SYNC_S), "to the same body")
	assert_false(body.downed)


# al-alcance-del-dedo: the line went while the phone was away, and it finds that out as it reads what was waiting.
func test_a_line_found_dead_on_waking_is_joined_again_once_the_old_run_is_gone() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var host: CoopSession = trio[0].session
	var papo := trio[2]
	var peer: int = shells.peer_id(papo)
	var body: PlayerBody = host.body(peer)
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	var now: Array[float] = [1000.0]
	var call := PhoneCall.new()
	call.clock = func() -> float: return now[0]
	call.leave(papo)
	assert_true(await shells.wait(func() -> bool: return host.is_away(peer), SYNC_S))
	now[0] += 60.0
	var before: CoopSession = papo.session
	# At once: nothing more is sent to a line that is closing.
	(host.multiplayer.multiplayer_peer as ENetMultiplayerPeer).get_peer(peer).peer_disconnect_now()
	host.multiplayer.poll()
	OS.delay_msec(50)
	call.come_back(papo)
	assert_true(papo.session == before, "the old run goes first")
	# The new line, which NetManager gives a shell that has the game to itself.
	shells.apis[2].multiplayer_peer = NetPeers.create_client("127.0.0.1", shells.port)
	NetHarness.wait_for_a_busy_machine(shells.peer_of(papo))
	await wait_process_frames(3)
	assert_not_null(papo.session, "and then there is a run to come back to")
	assert_null(papo.host_lost_screen)
	assert_true(await shells.wait(func() -> bool: return papo.session != null and host.body(shells.peer_id(papo)) == body, SYNC_S), "the same body")


func test_a_host_who_never_hangs_up_is_given_up() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var dayana := trio[1]
	trio[0].session.say_away(true)
	assert_true(await shells.wait(func() -> bool: return dayana.away_screen != null, SYNC_S))
	dayana.session._patience.waited_s = CoopSession.HOST_GIVEN_UP_S + 5.0
	await wait_seconds(0.5)
	assert_null(dayana.host_lost_screen, "longer than for a line that went quiet")
	dayana.session._patience.waited_s = CoopSession.AWAY_S
	assert_true(await shells.wait(func() -> bool: return dayana.host_lost_screen != null, SYNC_S))
	assert_null(dayana.away_screen, "one window, not two")


func test_in_the_lobby_too() -> void:
	var trio := await _trio(false)
	if trio.is_empty():
		return
	var dayana := trio[1]
	trio[0].session.say_away(true)
	assert_true(await shells.wait(func() -> bool: return dayana.away_screen != null, SYNC_S))
	trio[2].session.say_away(true)
	await wait_seconds(0.5)
	assert_eq(trio[0].session.roster.size(), 3, "in a lobby a friend's name just stays while the line does")
	trio[0].session.say_away(false)
	assert_true(await shells.wait(func() -> bool: return dayana.away_screen == null, SYNC_S))
	assert_eq(dayana.flow, GameShell.Flow.LOBBY)
	assert_true(await shells.begin_run(), "and the run can start")
