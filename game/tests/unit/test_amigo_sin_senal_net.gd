extends GutTest
## amigo-sin-senal (coop-networking "A silent teammate is said") with three real shells over ENet
## (ShellHarness): Papo's game stops sending while his connection stands; within a few seconds Yuni, who
## hosts, and Dayana read it on the notice row and in his row of the teammate list, and read that he is
## back when he is. A teammate who only lies downed, and so sends no intents, is never taken for a
## silent one; one given up as disconnected reads "Desconectado".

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


# Yuni hosting, Dayana and Papo, all in the run; empty when it did not start.
func _trio() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var dayana := await shells.join_lobby("Dayana")
	var papo := await shells.join_lobby("Papo")
	assert_not_null(dayana)
	assert_not_null(papo)
	if dayana == null or papo == null:
		return []
	dayana.session.sky = null
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	return [host, dayana, papo] as Array[GameShell]


# `shell`'s game sends the host nothing (or sends again), its connection standing.
func _say_nothing(shell: GameShell, quiet: bool) -> void:
	shell.session.set_physics_process(not quiet)
	shell.session.body(shells.peer_id(shell)).net.set_physics_process(not quiet)


func test_a_silent_teammate_is_said_to_everyone_and_so_is_their_return() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var papo := trio[2]
	var peer: int = shells.peer_id(papo)
	await wait_seconds(0.5)
	_say_nothing(papo, true)
	await wait_seconds(PlayerNet.SILENCE_S * 0.5)
	for shell: GameShell in [trio[0], trio[1]]:
		assert_false(shell.session.is_silent(peer), "a short gap says nothing")
	for shell: GameShell in [trio[0], trio[1]]:
		var gone: String = _line(shell, FriendWatch.SILENT, "Papo")
		assert_true(await shells.wait(func() -> bool: return shell.hud.notice.has_line(gone), 4.0), "%s reads it within a few seconds" % shell.name)
		assert_true(await shells.wait(func() -> bool: return _row(shell, "Papo").ends_with("Sin señal"), SYNC_S), _row(shell, "Papo"))
	assert_false(trio[0].session.is_dropped(peer), "his connection still stands")
	assert_false(trio[1].session.is_silent(shells.peer_id(trio[1])), "nobody else is silent")
	_say_nothing(papo, false)
	for shell: GameShell in [trio[0], trio[1]]:
		var back: String = _line(shell, FriendWatch.BACK, "Papo")
		assert_true(await shells.wait(func() -> bool: return shell.hud.notice.has_line(back), SYNC_S), "%s reads that he is back" % shell.name)
		assert_true(await shells.wait(func() -> bool: return not _row(shell, "Papo").ends_with("Sin señal"), SYNC_S))
	assert_false(papo.hud.notice.has_line(_line(papo, FriendWatch.SILENT, "Papo")), "never said of oneself")


func test_a_downed_teammate_is_not_a_silent_one() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var peer: int = shells.peer_id(trio[2])
	await wait_seconds(0.5)
	trio[0].session.body(peer).set_downed(true)
	assert_true(await shells.wait(func() -> bool: return trio[2].session.body(peer).downed, SYNC_S), "down on his own screen too")
	await wait_seconds(PlayerNet.SILENCE_S + 1.0)
	for shell: GameShell in [trio[0], trio[1]]:
		assert_false(shell.session.is_silent(peer))
		assert_true(_row(shell, "Papo").ends_with("Caído"), _row(shell, "Papo"))


func test_a_teammate_given_up_reads_disconnected() -> void:
	var trio := await _trio()
	if trio.is_empty():
		return
	var peer: int = shells.peer_id(trio[2])
	await wait_seconds(0.5)
	_say_nothing(trio[2], true)
	assert_true(await shells.wait(func() -> bool: return trio[1].session.is_silent(peer), SYNC_S))
	shells.drop(trio[2])
	for shell: GameShell in [trio[0], trio[1]]:
		assert_true(await shells.wait(func() -> bool: return _row(shell, "Papo").ends_with("Desconectado"), SYNC_S), _row(shell, "Papo"))
		assert_false(shell.session.is_silent(peer))
		assert_false(shell.hud.notice.has_line(_line(shell, FriendWatch.BACK, "Papo")), "nobody says he is back")


func test_a_crashed_friend_back_before_the_drop_is_said_once_each() -> void:
	var net := NetHarness.new(self)
	var papo_identity := PlayerIdentity.create()
	var spawns: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(40.0, 0.0), Vector2(80.0, 0.0)]
	var as_player := func(identity: PlayerIdentity, player_name: String) -> Callable:
		return func(session: CoopSession) -> void:
			session.spawn_points = spawns.duplicate()
			session.local_identity = identity
			session.local_name = player_name
	var host := net.add_host(func(session: CoopSession) -> void: session.spawn_points = spawns.duplicate())
	var dayana := await net.join(as_player.call(PlayerIdentity.create(), "Dayana"))
	var stale := await net.join(as_player.call(papo_identity, "Papo"))
	assert_not_null(dayana)
	assert_not_null(stale)
	if dayana == null or stale == null:
		net.teardown()
		return
	var huds: Array[RunHud] = []
	var read: Array[PackedStringArray] = []
	for session: CoopSession in [host, dayana]:
		var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
		add_child(hud)
		hud.bind(session, net.peer_id(session), false)
		huds.append(hud)
		read.append(PackedStringArray())
	var watch := func() -> void:
		for i: int in huds.size():
			var text: String = huds[i].notice.shown_text()
			if text.contains("señal") and (read[i].is_empty() or read[i][read[i].size() - 1] != text):
				read[i].append(text)
	get_tree().process_frame.connect(watch)
	var stale_id: int = net.peer_id(stale)
	await wait_seconds(0.5)
	net.freeze(stale)
	assert_true(await wait_until(func() -> bool: return host.is_silent(stale_id) and dayana.is_silent(stale_id), SYNC_S), "both know")
	await wait_seconds(0.5)
	var back := await net.join(as_player.call(papo_identity, "Papo"))
	assert_not_null(back, "Papo joins again while his old connection is open")
	await wait_seconds(1.5)
	get_tree().process_frame.disconnect(watch)
	for lines: PackedStringArray in read:
		assert_eq(lines, PackedStringArray(["Se fue la señal de Papo.", "Volvió la señal de Papo."]))
	for hud: RunHud in huds:
		hud.free()
	net.teardown()
