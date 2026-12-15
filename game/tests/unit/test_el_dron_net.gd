extends GutTest
## el-dron over the network (coop-networking "The drone on every peer"; island-generation "The drone over
## the far islands"; content-data "Flag lines"): real shells for a host and clients over ENet on localhost
## (ShellHarness), on a line of the sandbar, the storm key and the final bar, the storm key drawn as
## standard and the drone's set piece pinned to stand. The drone's keeper stands at the same path on
## both peers. The host starts the pass over its players, both out in the open on one cell; Papo reads
## that it came and, on his own screen, "Saludar al dron"; his hold reaches the host, which sees the wave:
## the run flag is set, both drones blink and both players read its line. Tito, joining 10 s into a pass,
## flies it on from there on the same path and reads no line. The 1-player cases are in
## test_el_dron_solo.gd.

const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const TILE: float = 16.0
const CHAIN: StringName = &"storm_family"
const PIECE: StringName = &"the_drone"
const FLAG: StringName = &"pescador_dron"
const T := DataEnums.Terrain

var shells: ShellHarness
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, &"")
	SetPieceSites.pin(PIECE, true)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _keeper(shell: GameShell) -> DroneKeeper:
	return DroneKeeper.of(shell.session) if is_instance_valid(shell.session) else null


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and CICLON_SOLO.on_the_key(shell) and _keeper(shell) != null


# Yuni hosting and Papo, both on the storm key without creatures, the drone's keeper standing on both.
# [] on a timeout.
func _pair_on_the_key() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_key(host) and _on_the_key(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the storm key, the drone's keeper on both")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


# Puts player `peer` on `cell` on the host and on every screen.
static func _put(shell_list: Array[GameShell], peer: int, cell: Vector2i) -> void:
	for shell: GameShell in shell_list:
		var body := shell.session.body(peer)
		if body != null:
			body.position = IslandLayout.cell_center(cell)


# An open scrub cell of the host's key, or (-1, -1).
static func _open(host: GameShell) -> Vector2i:
	var terrain: TerrainQuery = host.session.terrain
	return CICLON_SOLO._find(host, func(cell: Vector2i) -> bool:
		for dx: int in range(-1, 2):
			for dy: int in range(-1, 2):
				var near: Vector2i = cell + Vector2i(dx, dy)
				if terrain.terrain_at(near) != T.SCRUB or terrain.is_sheltered(near):
					return false
		return true)


# Host: the pass starts now; every peer's drone then skips on to `flown` seconds into it.
func _pass_at(shell_list: Array[GameShell], flown: float) -> bool:
	_keeper(shell_list[0]).start_pass()
	var all_flying := func() -> bool:
		for shell: GameShell in shell_list:
			if not _keeper(shell).flying():
				return false
		return true
	if not await shells.wait(all_flying, SYNC_S):
		return false
	for shell: GameShell in shell_list:
		_keeper(shell).flown_s = flown
	return true


func test_a_client_waves_the_host_sees_it_and_both_read_the_flags_line() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	assert_eq(papo.session.get_path_to(_keeper(papo)), host.session.get_path_to(_keeper(host)), "at the same path in both sessions")
	var cell: Vector2i = _open(host)
	assert_gte(cell.x, 0, "an open cell")
	_put(pair, CoopSession.HOST_ID, cell)
	_put(pair, papo_peer, cell)
	var into_the_circle: float = DroneFlight.make(Vector2.ZERO, 0.0, 1, DroneTuning.standard()).in_s() + 1.0
	assert_true(await _pass_at(pair, into_the_circle), "the pass on both peers, a second into its circle")
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	assert_eq(papos.flight.point, hosts.flight.point, "the same point")
	assert_eq(papos.flight.heading, hosts.flight.heading, "the same heading")
	assert_eq(papos.flight.turn, hosts.flight.turn, "the same turn")
	assert_eq(papos.said, [DroneKeeper.CAME_LINE] as Array[StringName], "Papo reads that it came")
	assert_eq(hosts.sent_count, 1, "the host told Papo")
	var mine := papo.session.body(papo_peer)
	var wave := papos.wave_of(papo_peer)
	assert_not_null(wave, "a wave point on Papo's own player")
	if wave == null:
		return
	assert_true(await shells.wait(func() -> bool: return papos.can_wave(mine), SYNC_S), "Papo may wave on his own screen")
	assert_eq(InteractPrompt.head_text(wave, mine, "E", words, "es"), "[E] Saludar al dron", "his prompt offers the wave")
	assert_false(papos.wave_of(CoopSession.HOST_ID) != null and papos.wave_of(CoopSession.HOST_ID).usable_by(mine), "not Yuni's wave")
	# Papo's hold completes: the host's wave point on Papo's body there is used by that body.
	var papo_on_host := host.session.body(papo_peer)
	assert_true(hosts.can_wave(papo_on_host), "the host lets him wave")
	hosts.wave_of(papo_peer).use(papo_on_host)
	assert_true(hosts.answered, "the host sees it")
	assert_true(host.session.run_record.has_flag(FLAG), "the run flag on the host")
	assert_true(await shells.wait(func() -> bool: return papos.answered, SYNC_S), "Papo's drone hears it was seen")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "the flag reaches Papo")
	for shell: GameShell in pair:
		assert_eq(_keeper(shell).waves_seen, 1, "one wave seen on every peer")
		assert_gte(_keeper(shell).view.seen_s, 0.0, "every peer's drone blinks green and dips")
	var line: String = words.flag_line(FLAG, "es")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == line, SYNC_S), "Papo reads the flag's line")
	assert_eq(host.hud.note_label.shown_text(), line, "Yuni reads it too")
	hosts.waved(host.session.body(CoopSession.HOST_ID))
	assert_eq(hosts.waves_seen, 1, "a later wave does nothing")


func test_a_joiner_during_a_pass_flies_it_on_from_there_and_reads_no_line() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var hosts := _keeper(host)
	assert_true(await _pass_at(pair, 10.0), "a pass 10 s along")
	# The host's drone holds at 10 s while Tito joins, so his starts from there.
	hosts.set_physics_process(false)
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on_the_key(tito) and tito.session.body(shells.peer_id(tito)) != null and _keeper(tito).flying()
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the key with the drone flying")
	if not joined.call():
		return
	var titos := _keeper(tito)
	assert_eq(titos.flight.point, hosts.flight.point, "the same point")
	assert_eq(titos.flight.heading, hosts.flight.heading, "the same heading")
	assert_eq(titos.flight.turn, hosts.flight.turn, "the same turn")
	assert_gte(titos.flown_s, 10.0, "from 10 s along")
	assert_lt(titos.flown_s, 10.0 + LAND_S, "and on from there")
	assert_true(titos.said.is_empty(), "no line for a joiner")
	assert_ne(tito.hud.note_label.shown_text(), words.line(DroneKeeper.CAME_LINE, "es"), "he reads no line on joining")
	assert_eq(titos.passes, 1, "one pass")
	hosts.set_physics_process(true)
