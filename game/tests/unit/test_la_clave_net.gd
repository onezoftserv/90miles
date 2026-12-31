extends GutTest
## la-clave (coop-networking "The party's clave") over ENet on localhost, whole shells (ShellHarness): the host puts a
## clave in from the lobby and takes it out, everybody reads it and keeps their seat, the three play its islands, and
## only the host can.

const NAMED: String = "guagua mango chancleta bolero"
const NUMBER: int = 1922252571
const SEED: int = 7
const Kind := RunKind.Kind

var shells: ShellHarness = null
var _rolled: int = SEED


func before_each() -> void:
	_rolled = SEED
	RunSave.enabled = false
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	if shells != null:
		if is_instance_valid(shells.shells[0]):
			shells.shells[0].group_save().forget()
		shells.teardown()
	shells = null
	RunSave.enabled = false
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()


func _host() -> GameShell:
	shells = ShellHarness.new(self)
	return shells.add_host("Yuni", func() -> int: return _rolled)


func _lobby(shell: GameShell) -> LobbyScreen:
	return shell.screen as LobbyScreen


# Every shell of `of` in a lobby that lists `count` and reads `line` as the trip's ("" for none).
func _lobbies_read(of: Array[GameShell], count: int, line: String) -> bool:
	var ok: bool = await shells.wait(func() -> bool:
		return of.all(func(shell: GameShell) -> bool:
			var lobby := shell.screen as LobbyScreen
			return lobby != null and lobby.rows().size() == count and lobby.trip_line.visible == not line.is_empty() \
					and lobby.trip_line.text == line), ShellHarness.LOAD_S)
	return ok


func _seats(host: GameShell) -> Dictionary:
	var seats: Dictionary = {}
	for peer_id: int in host.session.roster:
		seats[host.session.roster[peer_id]] = host.session.looks_aboard()[peer_id][0]
	return seats


func _line() -> String:
	return "Viaje con clave: %s. No suma, pero se goza." % NAMED


# The host's button, and its window, as a player presses them.
func _put_in(host: GameShell) -> void:
	var lobby := _lobby(host)
	assert_true(lobby.clave_button.is_visible_in_tree())
	assert_eq(lobby.clave_button.text, OficioScreen.CLAVE_TEXT)
	lobby.clave_button.pressed.emit()
	lobby.clave_screen.field.text = NAMED
	lobby.clave_screen.use()
	await wait_process_frames(2)


func _take_out(host: GameShell) -> void:
	assert_eq(_lobby(host).clave_button.text, OficioScreen.DROP_TEXT)
	_lobby(host).clave_button.pressed.emit()
	await wait_process_frames(2)


func test_two_friends_read_it_keep_their_seats_and_play_it() -> void:
	var host := _host()
	var papo := await shells.join_lobby("Papo")
	var dayana := await shells.join_lobby("Dayana")
	assert_not_null(dayana)
	if dayana == null:
		return
	var all: Array[GameShell] = [host, papo, dayana]
	assert_true(await _lobbies_read(all, 3, ""))
	var seats := _seats(host)
	assert_false(_lobby(papo).clave_button.visible, "a client has no button")
	assert_false(_lobby(dayana).clave_button.visible)
	await _put_in(host)
	assert_true(await _lobbies_read(all, 3, _line()), "the three list the three and read the line")
	assert_eq(_seats(host), seats)
	for shell: GameShell in all:
		assert_false(_lobby(shell).rematch_line.visible, "a party that has not played reads of no other trip")
		assert_eq(_lobby(shell).trip_line.text, _line())
	await _take_out(host)
	_rolled = SEED
	assert_true(await _lobbies_read(all, 3, ""))
	for shell: GameShell in all:
		assert_false(_lobby(shell).rematch_line.visible)
	assert_eq(_seats(host), seats)
	assert_eq(RunKind.of(host.session), Kind.NORMAL)
	await _put_in(host)
	assert_true(await _lobbies_read(all, 3, _line()))
	assert_true(await shells.begin_run())
	for shell: GameShell in all:
		assert_eq(RunDice.number_of(shell.session), NUMBER, shell.settings.player_name)
		assert_eq(RunKind.of(shell.session), Kind.CLAVE)
		assert_eq(shell.island.layout.rows, host.island.layout.rows, "the same island on the three")
		var menu: PauseMenu = shell.hud.pause_menu
		menu.open()
		assert_eq(menu.clave_line.text, "Clave: %s" % NAMED, "the same four words")
		menu.resume()


# "Otra vez" keeps the clave; taken out in that lobby, everybody keeps their seat and reads of another trip again.
func test_once_more_is_the_same_trip_until_the_host_takes_it_out() -> void:
	var host := _host()
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	var all: Array[GameShell] = [host, papo]
	await _put_in(host)
	assert_true(await _lobbies_read(all, 2, _line()))
	var seats := _seats(host)
	assert_true(await shells.begin_run())
	assert_true(await shells.land_run())
	host._rematch()
	# The friend reads how it went first, and then goes aboard.
	assert_true(await shells.wait(func() -> bool: return papo.session != null and papo.session.local_reading, ShellHarness.LOAD_S))
	papo._to_the_boat()
	assert_true(await _lobbies_read(all, 2, _line()))
	assert_eq(RunDice.number_of(host.session), NUMBER)
	assert_eq(_seats(host), seats)
	for shell: GameShell in all:
		assert_false(_lobby(shell).rematch_line.visible, "the trip's line takes its place")
	await _take_out(host)
	assert_true(await _lobbies_read(all, 2, ""))
	for shell: GameShell in all:
		assert_true(_lobby(shell).rematch_line.visible, "after a run it says so again")
	assert_eq(_seats(host), seats)
	assert_eq(RunKind.of(host.session), Kind.NORMAL)


func test_the_seats_stay_when_the_requests_come_in_the_other_order() -> void:
	var host := _host()
	var papo := await shells.join_lobby("Papo")
	var dayana := await shells.join_lobby("Dayana")
	assert_not_null(dayana)
	if dayana == null:
		return
	var seats := _seats(host)
	# Papo's game hears the call only once Dayana is back in.
	papo.rematch.called.disconnect(papo._on_rematch_called)
	await _put_in(host)
	assert_true(await shells.wait(func() -> bool: return host.session.roster.size() == 2))
	papo._on_rematch_called(false)
	assert_true(await _lobbies_read([host, papo, dayana] as Array[GameShell], 3, _line()))
	assert_eq(_seats(host), seats)


func test_whoever_comes_in_after_reads_it_before_and_during_the_run() -> void:
	var host := _host()
	await _put_in(host)
	var nico := await shells.join_lobby("Ñico")
	assert_not_null(nico)
	if nico == null:
		return
	assert_true(await _lobbies_read([nico] as Array[GameShell], 2, _line()), "before the trip starts")
	assert_true(await shells.begin_run())
	var late := shells.add_client("Papo")
	assert_true(await shells.wait(func() -> bool:
		return late.flow == GameShell.Flow.RUN and late.session != null and late.session.body(shells.peer_id(late)) != null, ShellHarness.LOAD_S))
	var menu: PauseMenu = late.hud.pause_menu
	menu.open()
	assert_eq(menu.clave_line.text, "Clave: %s" % NAMED)


func test_a_host_alone_hosting_starts_the_clave_and_a_kept_trip_has_no_button() -> void:
	RunSave.enabled = true
	var host := _host()
	await _put_in(host)
	assert_true(await shells.begin_run())
	assert_eq(RunDice.number_of(host.session), NUMBER)
	assert_false(RunKind.counts(host.session))
	host.travel.travel(Journey.island_id(2))
	await wait_process_frames(2)
	host._leave_for_later()
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.TITLE))
	shells.go_on_group()
	var lobby := _lobby(host)
	assert_false(lobby.clave_button.visible, "a kept trip's number is its own")
	assert_eq(lobby.trip_line.text, _line())
	assert_true(lobby.rematch_line.visible, "the kept trip's line stays under it")


func test_only_the_host_says_which_trip_it_is() -> void:
	var host := _host()
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	var heard: Dictionary = papo.session.trip.duplicate()
	assert_eq(heard.get("number"), SEED)
	papo.session.receive_trip(Kind.CLAVE, 0, NUMBER)
	assert_eq(papo.session.trip, heard, "not from itself")
	for bad: Array in [[-1, 0, NUMBER], [99, 0, NUMBER], [Kind.CLAVE, -1, NUMBER], [Kind.CLAVE, 100000000, NUMBER],
			[Kind.CLAVE, 0, 0], [Kind.CLAVE, 0, 0x100000000]]:
		host.session.receive_trip(bad[0], bad[1], bad[2])
		assert_eq(host.session.trip, {}, str(bad))
	host.session.receive_trip(Kind.CLAVE, 0, NUMBER)
	assert_eq(host.session.trip.get("number"), NUMBER)
