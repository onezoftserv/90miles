extends GutTest
## el-concurso over the network (coop-networking "The radio contest on every peer"; island-generation
## "The radio contest at El Loco's cave"; content-data "Flag lines"): real shells for a host and clients
## over ENet on localhost (ShellHarness), on a line of the sandbar, the rocky key and a reef, the rocky
## key drawn as its bird colony and the contest's set piece pinned to stand. The contest's keeper stands
## at the same path on both peers. At 21:00 the host puts the show on the air; Papo reads that the Miami
## station is on and, carrying the VHF, sees "Llamar a la emisora" on his own screen; his call held at
## the host's radio wins it there: the VHF leaves his bag, the run flag is set, both radios go quiet and
## both players read the flag's line. Tito, joining 40 s into a show, hears it with 110 s left and reads
## no line. The 1-player cases are in test_el_concurso_solo.gd.

const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CONCURSO_SOLO: GDScript = preload("res://tests/unit/test_el_concurso_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const CHAIN: StringName = &"rock_colony"
const PIECE: StringName = &"radio_contest"
const FLAG: StringName = &"pescador_concurso"
const VHF: StringName = &"vhf"

var shells: ShellHarness
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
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


static func _keeper(shell: GameShell) -> ConcursoKeeper:
	return ConcursoKeeper.of(shell.session) if is_instance_valid(shell.session) else null


func _on_the_rock(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and CONCURSO_SOLO._on_the_rock_now(shell) and _keeper(shell) != null


# Yuni hosting and Papo, both on the rocky key without creatures, the contest's keeper standing on both.
# [] on a timeout.
func _pair_on_the_rock() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_rock(host) and _on_the_rock(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the rocky key, the contest's keeper on both")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


# Host: night falls at 21:00; true once every peer's show is on the air.
func _on_the_air(shell_list: Array[GameShell]) -> bool:
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 30.0)
	return await shells.wait(func() -> bool:
		for shell: GameShell in shell_list:
			if not _keeper(shell).on_air():
				return false
		return true, SYNC_S)


func test_a_client_calls_the_host_hears_it_and_both_read_the_flags_line() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	assert_eq(papo.session.get_path_to(papos), host.session.get_path_to(hosts), "at the same path in both sessions")
	assert_eq(papos.cell, hosts.cell, "the radio in the same cave mouth")
	assert_eq(hosts.state, ConcursoKeeper.State.WAITING, "nothing on the air by day")
	assert_true(await _on_the_air(pair), "the show on the air on both peers")
	assert_eq(hosts.sent_count, 1, "the host told Papo")
	assert_almost_eq(papos.left_s, hosts.left_s, 1.0, "the same seconds left")
	assert_eq(papos.said, [ConcursoKeeper.ON_AIR_LINE] as Array[StringName], "Papo reads that the station is on")
	assert_eq(papo.hud.note_label.shown_text(), words.line(ConcursoKeeper.ON_AIR_LINE, "es"), "on his own screen")
	var mine := papo.session.body(papo_peer)
	var papo_on_host := host.session.body(papo_peer)
	assert_false(papos.can_call(mine), "no call without the VHF")
	papo_on_host.inventory.add(VHF, 1)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(VHF) == 1, SYNC_S), "the VHF in Papo's own bag")
	assert_true(papos.can_call(mine), "Papo may call on his own screen")
	assert_eq(InteractPrompt.head_text(papos.radio, mine, "E", words, "es"), "[E] Llamar a la emisora (gastas el radio de mano)", "his prompt offers the call")
	# Papo's hold completes: the host's radio is used by his body there.
	assert_true(hosts.can_call(papo_on_host), "the host lets him call")
	hosts.radio.use(papo_on_host)
	assert_eq(hosts.state, ConcursoKeeper.State.WON, "the host hears the call")
	assert_eq(papo_on_host.inventory.count_id(VHF), 0, "on Papo's VHF, spent")
	assert_true(host.session.run_record.has_flag(FLAG), "the run flag on the host")
	assert_true(await shells.wait(func() -> bool: return papos.state == ConcursoKeeper.State.WON, SYNC_S), "Papo's show is won")
	assert_false(papos.radio.enabled, "Papo's radio goes quiet")
	assert_false(hosts.radio.enabled, "and the host's")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(VHF) == 0, SYNC_S), "the VHF gone from his own bag")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "the flag reaches Papo")
	var line: String = words.flag_line(FLAG, "es")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == line, SYNC_S), "Papo reads the flag's line")
	assert_eq(host.hud.note_label.shown_text(), line, "Yuni reads it too")
	assert_false(papos.said.has(ConcursoKeeper.LOST_LINE), "nobody reads that somebody else won")
	hosts.called(host.session.body(CoopSession.HOST_ID))
	assert_eq(hosts.calls_won, 1, "a later call does nothing")


func test_a_joiner_during_a_show_hears_it_with_the_seconds_left_and_reads_no_line() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var hosts := _keeper(host)
	assert_true(await _on_the_air(pair), "the show on the air on both peers")
	# The host's show holds 40 s along while Tito joins, so his has 110 s left.
	hosts.set_physics_process(false)
	hosts.left_s = hosts.piece.duration_s - 40.0
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on_the_rock(tito) and tito.session.body(shells.peer_id(tito)) != null and _keeper(tito).on_air()
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the rocky key with the show on the air")
	if not joined.call():
		return
	var titos := _keeper(tito)
	assert_lte(titos.left_s, 110.0, "110 s left")
	assert_gt(titos.left_s, 110.0 - LAND_S, "and on from there")
	assert_true(titos.said.is_empty(), "no line for a joiner")
	assert_ne(tito.hud.note_label.shown_text(), words.line(ConcursoKeeper.ON_AIR_LINE, "es"), "he reads no line on joining")
	assert_eq(titos.shows, 1, "one show")
	assert_true(titos.radio.enabled, "his radio is on the air too")
	hosts.set_physics_process(true)
