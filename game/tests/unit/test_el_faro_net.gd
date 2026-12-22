extends GutTest
## el-faro over the network (island-generation "POI fittings", "The lighthouse well", "The lighthouse
## lookout"): real shells for a host and clients over ENet on localhost (ShellHarness), on a journey
## whose second stop is the lighthouse key. Both peers fit the well and the tower on the same cells;
## the client's player draws through the host and the client sees the bucket go down and come up; a
## player who joins while it is down sees it down; the client's player climbs through the host and
## every peer reads what lies ahead. The 1-player cases are in test_el_faro_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"lighthouse_caridad"

var shells: ShellHarness


# el-faro-apagado: these cases need Caridad's lighthouse, so the lighthouse key is pinned to its
# standard variant for the whole file (a run seed's own draw may give the dark lighthouse, which has no Caridad).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(preload("res://tests/unit/test_el_faro_solo.gd")._faro_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_lighthouse(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) \
		and shell.session.get_node_or_null("Well_lighthouse_well") != null


# Yuni hosting and Papo, both on the lighthouse key. [] on a timeout.
func _pair_on_the_lighthouse() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_lighthouse(host) and _on_lighthouse(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the lighthouse key")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func _well(shell: GameShell) -> Well:
	return shell.session.get_node_or_null("Well_lighthouse_well") as Well


func _lookout(shell: GameShell) -> Lookout:
	return shell.session.get_node_or_null("Lookout_lighthouse_tower") as Lookout


func test_a_client_draws_through_the_host_and_sees_the_bucket() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_eq(_well(papo).position, _well(host).position, "the same cell on both")
	assert_eq(_lookout(papo).position, _lookout(host).position)
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	# Papo holds interact at the well: the host's well is used by Papo's body there.
	_well(host).use(papo_body)
	assert_eq(papo_body.inventory.count_id(&"well_cup"), 1, "the cup goes into Papo's inventory on the host")
	assert_false(_well(host).bucket_up)
	var down := func() -> bool: return not _well(papo).bucket_up and _well(papo).wait_s > 0.0
	assert_true(await shells.wait(down, SYNC_S), "Papo sees the bucket go down")
	var mine := papo.session.body(papo_peer)
	var cup_synced := func() -> bool: return mine.inventory.count_id(&"well_cup") == 1
	assert_true(await shells.wait(cup_synced, SYNC_S), "and the cup in his own inventory")
	assert_string_starts_with(InteractPrompt.head_text(_well(papo), mine, "E", HudText.load_default(), "es"), "[E] Esperar el cubo (sube en ")
	# The host's bucket comes up: Papo hears it.
	_well(host).advance(Well.HOLD_S + _well(host).seconds_per_cup)
	assert_true(_well(host).bucket_up)
	assert_true(await shells.wait(func() -> bool: return _well(papo).bucket_up, SYNC_S), "Papo sees it come up")


func test_a_joiner_sees_the_bucket_down() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	_well(host).use(host.session.body(1))
	assert_false(_well(host).bucket_up)
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return _on_lighthouse(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the lighthouse key")
	assert_true(await shells.wait(func() -> bool: return not _well(tito).bucket_up, SYNC_S), "Tito sees the bucket down")
	assert_gt(_well(tito).wait_s, 0.0, "with the wait left")


func test_a_client_climbs_and_every_peer_reads_whats_ahead() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_body := host.session.body(shells.peer_id(papo))
	var energy: float = papo_body.meters.energy
	var heard: Array[int] = []
	_lookout(papo).looked_out.connect(func(peer: int, _found: PackedStringArray) -> void: heard.append(peer))
	_lookout(host).use(papo_body)
	assert_almost_eq(papo_body.meters.energy, energy - 5.0, 0.01, "the host takes the climb's energy")
	var routes := host.session.get_node("Routes") as IslandRoutes
	for route: RouteData in routes.offered:
		assert_true(routes.is_discovered(route.id), "%s found from the top" % route.id)
	var line: String = "Desde arriba se ve lo que queda: el cayo del arrecife."
	assert_eq(host.hud.rumbo_words.last_line, line, "the host reads it")
	assert_true(await shells.wait(func() -> bool: return papo.hud.rumbo_words.last_line == line, SYNC_S), "and so does Papo")
	assert_eq(heard, [shells.peer_id(papo)] as Array[int], "Papo's client hears his own climb once")


# la-neblina: a client goes up in the fog: the host takes nothing and every peer reads that there is
# nothing to see.
func test_a_client_who_climbs_in_the_fog_sees_nothing_on_every_peer() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_body := host.session.body(shells.peer_id(papo))
	WeatherManager.stop()
	WeatherManager.sky.weather.start_weather(&"neblina")
	var energy: float = papo_body.meters.energy
	_lookout(host).use(papo_body)
	assert_eq(papo_body.meters.energy, energy, "no energy spent")
	assert_eq(_lookout(host).climbs, 0)
	var line: String = HudText.load_default().line(&"lookout_fog", "es")
	assert_eq(host.hud.rumbo_words.last_line, line, "the host reads it")
	assert_true(await shells.wait(func() -> bool: return papo.hud.rumbo_words.last_line == line, SYNC_S), "and so does Papo")
