extends GutTest
## la-avioneta over the network (coop-networking "The patrol plane on every peer"): real shells for a host
## and clients over ENet on localhost (ShellHarness), on the storm key with the plane's set piece pinned
## to stand. The host's plane flies the same pass on both peers; it sees the client's player in the open;
## both read it, both see the drop, and the box's pick-ups lie on both. A joiner during a pass flies it on
## from there and reads no line. The 1-player cases are in test_la_avioneta_solo.gd.

const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const CHAIN: StringName = &"storm_family"
const PIECE: StringName = &"patrol_plane"

var shells: ShellHarness
var words: HudText = HudText.load_default()
var tuning: AvionetaTuning = AvionetaTuning.standard()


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


static func _plane(shell: GameShell) -> AvionetaKeeper:
	return AvionetaKeeper.of(shell.session) if is_instance_valid(shell.session) else null


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and CICLON_SOLO.on_the_key(shell) and _plane(shell) != null


# Yuni hosting and Papo, both on the storm key without creatures, the plane held on the host until its
# first pass is started by hand. [] on a timeout.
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
	assert_true(await shells.wait(landed, LAND_S), "both on the storm key, the plane's keeper on both")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	_plane(host).come_in_s = 100000.0
	return [host, papo]


# Host: a look over `at` starts now; every peer's plane then skips on to `flown` seconds into it.
func _look_at(shell_list: Array[GameShell], at: Vector2, flown: float) -> bool:
	_plane(shell_list[0])._start(AvionetaPass.Kind.LOOK, at, tuning.lead_s)
	var all_flying := func() -> bool: return shell_list.all(func(shell: GameShell) -> bool: return _plane(shell).flying())
	if not await shells.wait(all_flying, SYNC_S):
		return false
	for shell: GameShell in shell_list:
		_plane(shell).flown_s = flown
	return true


func test_it_sees_the_clients_player_and_both_get_the_word_and_the_box() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var roof: Vector2i = CICLON_SOLO._roofed_cell(host)
	var open: Vector2i = CICLON_SOLO._open_scrub(host)
	for shell: GameShell in pair:
		shell.session.body(CoopSession.HOST_ID).position = IslandLayout.cell_center(roof)
		shell.session.body(papo_peer).position = IslandLayout.cell_center(open)
	var at: Vector2 = IslandLayout.cell_center(open)
	var near: float = AvionetaPass.make(AvionetaPass.Kind.LOOK, at, 1, tuning.lead_s).overhead_s() - 2.0
	assert_true(await _look_at(pair, at, near), "the pass on both peers, two seconds short of him")
	var hosts := _plane(host)
	var papos := _plane(papo)
	assert_eq(papos.flight.point, hosts.flight.point, "the same point")
	assert_eq(papos.flight.way, hosts.flight.way, "the same way")
	assert_eq(papos.said, [AvionetaKeeper.CAME_LINE] as Array[StringName], "Papo reads that it came")
	assert_true(await shells.wait(func() -> bool: return hosts.seen and papos.seen, SYNC_S), "it saw Papo, and he knows")
	assert_gte(papos.view.seen_s, 0.0, "its wings rock on his screen")
	var line: String = words.flag_line(tuning.flag, "es")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == line, SYNC_S), "Papo reads it")
	assert_eq(host.hud.note_label.shown_text(), line, "Yuni, under the roof, reads it too")
	hosts.flown_s = hosts.flight.duration_s()
	assert_true(await shells.wait(func() -> bool: return papos.flying() and papos.flight.kind == AvionetaPass.Kind.DROP, SYNC_S), "the drop on both")
	var falling: float = hosts.flight.overhead_s() + 1.0
	hosts.flown_s = falling
	papos.flown_s = falling
	assert_gt(papos.view.box_height(), 0.0, "Papo sees the box come down")
	assert_true(await shells.wait(func() -> bool: return hosts.dropped, SYNC_S), "and it lands")
	assert_eq(hosts.laid.size(), tuning.supplies.size())
	assert_eq(papos.laid.size(), 0, "only the host lays")
	for item: WorldItem in hosts.laid:
		assert_eq(item.count, tuning.drops_for(2)[item.item_id], "%s for two" % item.item_id)
		var path := NodePath(item.name)
		assert_true(await shells.wait(func() -> bool: return papo.session.pickups.has_node(path), SYNC_S), "%s lies on Papo's island" % item.item_id)
	hosts.flown_s = hosts.flight.duration_s()
	assert_true(await shells.wait(func() -> bool: return papos.over, SYNC_S), "gone on both")


func test_a_joiner_during_a_pass_flies_it_on_from_there_and_reads_no_line() -> void:
	var pair := await _pair_on_the_key()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var hosts := _plane(host)
	assert_true(await _look_at(pair, hosts.middle, 5.0), "a pass 5 s along")
	hosts.set_physics_process(false)
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on_the_key(tito) and tito.session.body(shells.peer_id(tito)) != null and _plane(tito).flying()
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the key with the plane flying")
	if not joined.call():
		return
	var titos := _plane(tito)
	assert_eq(titos.flight.point, hosts.flight.point, "the same point")
	assert_eq(titos.flight.way, hosts.flight.way, "the same way")
	assert_gte(titos.flown_s, 5.0, "from 5 s along")
	assert_true(titos.said.is_empty(), "no line for a joiner")
	hosts.set_physics_process(true)
