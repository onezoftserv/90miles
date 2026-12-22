extends GutTest
## la-cola over the network (coop-networking "A wait at a set piece on every peer"): real shells for a host
## and clients over ENet on localhost (ShellHarness), the village and the queue pinned. Papo asks who is
## last: both peers show the same turn. Tito joins while he waits and sees it too, with no line. When it is
## due the host pays it to whoever stands at the well, and the queue goes on every screen. The 1-player
## cases are in test_la_cola.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const PIECE: StringName = &"la_cola"
const SITE: NodePath = ^"SetPiece_la_cola"
const TILE: float = 16.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	ChainVariants.pin(COAST, VILLAGE)
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _site(shell: GameShell) -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite if is_instance_valid(shell.session) else null


func _in_the_village(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == COAST \
		and is_instance_valid(shell.island) and ChainVariants.variant_id(shell.island.layout) == VILLAGE \
		and _site(shell) != null


# Yuni hosting and Papo, both in the village with the piece standing. [] on a timeout.
func _pair_in_the_village() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(COAST)
	var landed := func() -> bool: return _in_the_village(host) and _in_the_village(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both in the village")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


# Stands `peer`'s player at `at` on the host and on its own peer (the owner predicts it).
func _stand(host: GameShell, own: GameShell, peer: int, at: Vector2) -> void:
	host.session.body(peer).global_position = at
	if own != host:
		own.session.body(peer).global_position = at


func test_a_turn_at_the_well_is_the_same_on_every_peer() -> void:
	var pair := await _pair_in_the_village()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_id: int = shells.peer_id(papo)
	var beside: Vector2 = _site(host).global_position + Vector2(-TILE, 0.0)
	_stand(host, papo, papo_id, beside)
	_stand(host, host, CoopSession.HOST_ID, beside + Vector2(-12.0 * TILE, 0.0))
	_site(papo).send_ask(&"pedir_el_ultimo")
	var waits := func() -> bool: return _site(papo).waiting_id == &"pedir_el_ultimo" and _site(host).waiting_id == &"pedir_el_ultimo"
	assert_true(await shells.wait(waits, SYNC_S), "his turn on both peers")
	assert_almost_eq(_site(papo).due_s, _site(host).due_s, 0.01)
	var line: String = _site(host).choice(&"pedir_el_ultimo").waiting_es
	for shell: GameShell in pair:
		assert_string_contains(shell.hud.note_label.shown_text(), line, "every player reads it")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _in_the_village(tito) and _site(tito).waiting_id == &"pedir_el_ultimo"
	assert_true(await shells.wait(joined, LAND_S), "Tito finds the wait under way")
	if not joined.call():
		return
	assert_almost_eq(_site(tito).due_s, _site(host).due_s, 0.01)
	assert_false(tito.hud.note_label.shown_text().contains(line), "with no line")
	WeatherManager.stop()
	_stand(host, papo, papo_id, beside)
	WeatherManager.sky.advance(151.0)
	var paid := func() -> bool: return [host, papo, tito].all(func(shell: GameShell) -> bool: return _site(shell).choice_id == &"pedir_el_ultimo" and not (_site(shell).look as SetPiecePeople).visible)
	assert_true(await shells.wait(paid, SYNC_S), "paid, and the queue gone on every screen")
	assert_eq(_site(tito).waiting_id, &"")
