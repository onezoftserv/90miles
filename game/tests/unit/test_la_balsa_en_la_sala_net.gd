extends GutTest
## la-balsa-en-la-sala over the network (island-generation "Set pieces on a drawn island", "The
## living-room raft"; coop-networking "Set pieces on every peer"; ui-shell "The set-piece panel";
## escape-routes "A vessel laid whole by a set piece"): real shells for a host and clients over ENet on
## localhost (ShellHarness), the village and the living-room raft pinned. The site stands at the same
## path on both peers, the raft drawn in the middle house's door on each. Papo alone at the window sees
## the row dimmed on his own panel, and an ask he sends anyway is refused by the host: nothing changes
## anywhere. With Yuni beside him the row is lit and his ask is taken by the host: the raft stands whole
## at the raft site on both peers, 115 of 115 with its padding, both gain 5 morale, the house is as drawn
## and both read the line. Papo asking from 4 tiles off changes nothing; his ask sent in the frame Yuni
## knocks the wall down comes second and changes nothing either. After the wall, Tito joins under way
## and finds the piece closed, the wall down and the raft whole, with no line. The 1-player cases are
## in test_la_balsa_en_la_sala_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const PIECE: StringName = &"balsa_en_la_sala"
const SITE: NodePath = ^"SetPiece_balsa_en_la_sala"
const MIDDLE_HOUSE: NodePath = ^"Shelter2"
const BALSA_ART: String = "res://assets/art/structures/casa_pescador_balsa.png"
const TUMBADA_ART: String = "res://assets/art/structures/casa_pescador_tumbada.png"
const HOUSE_ART: String = "res://assets/art/structures/casa_pescador.png"
const TILE: float = 16.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)
	ChainVariants.pin(COAST, VILLAGE)
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	EffectApplier.roll = Callable()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _site(shell: GameShell) -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite if is_instance_valid(shell.session) else null


static func _house(shell: GameShell) -> Sprite2D:
	return shell.island.get_node_or_null(MIDDLE_HOUSE) as Sprite2D if is_instance_valid(shell.island) else null


static func _raft(shell: GameShell) -> Raft:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft if is_instance_valid(shell.session) else null


static func _art(shell: GameShell) -> String:
	var house := _house(shell)
	return house.texture.resource_path if house != null and house.texture != null else ""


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


# Units of `item_id` lying on the host within 3 tiles of the site.
static func _lying(host: GameShell, item_id: StringName) -> int:
	var units: int = 0
	for node: Node in host.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion() and item.global_position.distance_to(_site(host).global_position) <= 3.0 * TILE:
			units += item.count
	return units


static func _index_of(panel: SetPiecePanel, id: StringName) -> int:
	for index: int in panel.shown.size():
		if panel.shown[index].id == id:
			return index
	return -1


func test_the_window_takes_two_and_every_peer_sees_the_raft_whole() -> void:
	var pair := await _pair_in_the_village()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_id: int = shells.peer_id(papo)
	for shell: GameShell in pair:
		assert_true(_site(shell).is_open(), "open on every peer")
		assert_eq(_art(shell), BALSA_ART, "the raft jammed in the door on every screen")
	# The door: nearer the site than the bicycle tube below it or the slogan beside it.
	var door: Vector2 = _site(host).global_position + Vector2(0.0, -4.0)
	_stand(host, papo, papo_id, door)
	_stand(host, host, CoopSession.HOST_ID, door + Vector2(12.0 * TILE, 0.0))
	var yuni_far := func() -> bool: return papo.session.body(CoopSession.HOST_ID).global_position.distance_to(door) > 8.0 * TILE
	assert_true(await shells.wait(yuni_far, SYNC_S), "Papo sees Yuni far off")
	var panel := papo.hud.set_piece_panel
	assert_true(panel.show_for(_site(papo)), "Papo's own panel")
	var window: int = _index_of(panel, &"por_la_ventana")
	assert_true(panel.is_dimmed(window), "alone, the window is dimmed")
	assert_false(panel.choose(window), "and asking it sends nothing")
	# An ask sent anyway: the host reads its own world and refuses it.
	_site(papo).send_ask(&"por_la_ventana")
	await wait_seconds(1.0)
	assert_true(_site(host).is_open(), "refused on the host")
	assert_true(_site(papo).is_open(), "nothing on Papo's screen")
	assert_null(_raft(host))
	# Yuni comes to lend a hand.
	_stand(host, host, CoopSession.HOST_ID, door + Vector2(TILE, 0.0))
	var yuni_near := func() -> bool: return papo.session.body(CoopSession.HOST_ID).global_position.distance_to(door) < 2.0 * TILE
	assert_true(await shells.wait(yuni_near, SYNC_S), "Papo sees Yuni beside him")
	assert_false(panel.is_dimmed(window), "two hands: the row is lit")
	var papo_morale: float = host.session.body(papo_id).meters.morale
	var yuni_morale: float = host.session.body(CoopSession.HOST_ID).meters.morale
	assert_true(panel.choose(window), "Papo asks")
	var out := func() -> bool: return _raft(host) != null and _raft(papo) != null and not _site(papo).is_open() and not _site(host).is_open()
	assert_true(await shells.wait(out, SYNC_S), "the raft whole on both peers")
	if not out.call():
		return
	assert_almost_eq(_raft(host).integrity, 115.0, 0.01, "115 on the host")
	assert_true(await shells.wait(func() -> bool: return absf(_raft(papo).integrity - 115.0) < 0.01 and _raft(papo).fittings.has(&"raft_relleno"), SYNC_S), "Papo sees 115 and the padding")
	assert_almost_eq(host.session.body(papo_id).meters.morale, minf(papo_morale + 5.0, 100.0), 0.01, "Papo's morale")
	assert_almost_eq(host.session.body(CoopSession.HOST_ID).meters.morale, minf(yuni_morale + 5.0, 100.0), 0.01, "and Yuni's")
	var outcome: String = _site(host).choice(&"por_la_ventana").outcome_es
	for shell: GameShell in pair:
		assert_eq(_site(shell).choice_id, &"por_la_ventana")
		assert_eq(_art(shell), HOUSE_ART, "not a scratch on the house")
		assert_string_contains(shell.hud.note_label.shown_text(), outcome, "every player reads it")
	assert_true(host.session.run_record.has_flag(&"set_piece:balsa_en_la_sala:por_la_ventana"))


func test_a_joiner_after_the_wall_finds_it_closed_with_no_line() -> void:
	var pair := await _pair_in_the_village()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_id: int = shells.peer_id(papo)
	var door: Vector2 = _site(host).global_position + Vector2(0.0, -4.0)
	_stand(host, host, CoopSession.HOST_ID, door)
	# Out of reach: Papo 4 tiles up the street asks to take it apart.
	_stand(host, papo, papo_id, door + Vector2(0.0, -4.0 * TILE))
	_site(papo).send_ask(&"desarmarla")
	await wait_seconds(1.0)
	assert_true(_site(host).is_open(), "4 tiles off: refused")
	assert_eq(_lying(host, &"inner_tube"), 0, "nothing laid")
	# Two asks in one frame: Yuni's wall on the host and Papo's from the door; the first taken holds.
	_stand(host, papo, papo_id, door + Vector2(TILE, 0.0))
	EffectApplier.roll = func() -> float: return 0.99
	_site(papo).send_ask(&"desarmarla")
	assert_true(_site(host).decide(CoopSession.HOST_ID, &"tumbar_la_pared"), "Yuni knocks the wall down")
	var down := func() -> bool: return not _site(papo).is_open() and _art(papo) == TUMBADA_ART and _raft(papo) != null
	assert_true(await shells.wait(down, SYNC_S), "Papo sees the wall down and the raft")
	await wait_seconds(1.0)
	assert_eq(_site(host).choice_id, &"tumbar_la_pared", "the wall holds")
	assert_eq(_lying(host, &"inner_tube"), 0, "and Papo's ask, second, took nothing apart")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _in_the_village(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is in the village")
	if not joined.call():
		return
	var seen := func() -> bool: return not _site(tito).is_open() and _site(tito).choice_id == &"tumbar_la_pared" and _art(tito) == TUMBADA_ART and _raft(tito) != null
	assert_true(await shells.wait(seen, SYNC_S), "Tito finds it closed, the wall down and the raft whole")
	assert_true(await shells.wait(func() -> bool: return absf(_raft(tito).integrity - 115.0) < 0.01, SYNC_S), "115 of 115")
	assert_false(tito.hud.note_label.shown_text().contains(_site(host).choice(&"tumbar_la_pared").outcome_es), "with no line")
