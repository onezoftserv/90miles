extends GutTest
## el-apagon over the network (coop-networking "The generator on every peer"; island-generation "The
## resort's generator", "El apagón"; crafting-inventory "A fixed light"): real shells for a host and
## clients over ENet on localhost (ShellHarness), on a line of the sandbar, the storm key and the final
## bar, pinned to the resort, the apagón pinned to stand. The generator stands at the same path on both
## peers. The client's player, with a jug, reads the start on his own prompt; his hold reaches the host,
## which takes his jug and runs it, and the client hears it running with the same fuel, which his copy
## counts down itself, and reads the line. At night both peers stand the hotel's light on its floor. At
## midnight the host cuts it: the client's copy is cut, his light goes and he reads "¡Se fue la luz!".
## Tito, joining after the cut, finds it cut with its fuel and reads no line. The 1-player cases are in
## test_el_apagon_solo.gd.

const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const TILE: float = 16.0
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHELL: StringName = &"hotel_a_medio_hacer"
const PIECE: StringName = &"el_apagon"
const FUEL: StringName = &"bidon"
const GENERATOR_NODE: String = "Generator_planta_electrica"
const NIGHT := DataEnums.DayPhase.NIGHT
## Seconds after dawn: midnight, 120 s into the night.
const MIDNIGHT_S: float = 540.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, HOTEL)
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


func _at_the_resort(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and CICLON_SOLO.on_the_key(shell) and _generator(shell) != null


static func _generator(shell: GameShell) -> Generator:
	return shell.session.get_node_or_null(GENERATOR_NODE) as Generator if is_instance_valid(shell.session) else null


static func _anchor(shell: GameShell) -> Vector2:
	return IslandLayout.cell_center(shell.island.built.poi_cells[SHELL])


static func _fixed(shell: GameShell) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(shell.session):
		if spot.source == LightSpot.Source.FIXED:
			found.append(spot)
	return found


# Yuni hosting and Papo, both on the resort without creatures, every keeper of lights reading the
# night. [] on a timeout.
func _pair_at_the_resort() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _at_the_resort(host) and _at_the_resort(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the resort")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	for shell: GameShell in [host, papo]:
		LightKeeper.of(shell.session).phase_override = NIGHT
	return [host, papo]


# Host: midnight on the host's clock (the sky is stopped: its climate is written by hand), then one
# step of its generator.
static func _midnight(host: GameShell) -> void:
	host.session.climate.phase = NIGHT
	host.session.climate.time_of_day_s = MIDNIGHT_S
	_generator(host).advance(0.1)


func test_a_client_starts_it_both_see_the_hotel_lit_and_the_apagon_on_both() -> void:
	var pair := await _pair_at_the_resort()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	for shell: GameShell in pair:
		assert_eq(_generator(shell).state, Generator.State.OFF, "found off on every peer")
		assert_not_null(_generator(shell).outage, "the apagón stands on every peer's copy")
	papo_body.inventory.add(FUEL, 1)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(FUEL) == 1, SYNC_S), "the jug in Papo's own bag")
	assert_eq(InteractPrompt.head_text(_generator(papo), mine, "E", HudText.load_default(), "es"), "[E] Arrancar la planta", "his prompt offers the start")
	assert_almost_eq(_generator(papo).hold_time_for(mine), 6.0, 0.0001, "his ring is the start's hold")
	# Papo's hold completes: the host's generator is used by Papo's body there.
	_generator(host).use(papo_body)
	assert_eq(_generator(host).state, Generator.State.RUNNING, "the host runs it")
	assert_eq(papo_body.inventory.count_id(FUEL), 0, "on Papo's jug")
	var running := func() -> bool: return _generator(papo).state == Generator.State.RUNNING
	assert_true(await shells.wait(running, SYNC_S), "Papo hears it running")
	assert_almost_eq(_generator(papo).fuel_s, _generator(host).fuel_s, 1.0, "with the host's fuel")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(FUEL) == 0, SYNC_S), "and his jug gone")
	assert_string_contains(papo.hud.note_label.shown_text(), "¡Arrancó!", "he reads it started")
	var before: float = _generator(papo).fuel_s
	await wait_seconds(0.5)
	assert_lt(_generator(papo).fuel_s, before, "his copy counts its fuel down")
	for shell: GameShell in pair:
		var lit := func() -> bool: return _fixed(shell).size() == 1
		assert_true(await shells.wait(lit, SYNC_S), "the hotel's light on every peer")
		if lit.call():
			assert_eq(_fixed(shell)[0].global_position, _anchor(shell), "on its floor")
	_midnight(host)
	assert_eq(_generator(host).state, Generator.State.CUT, "the host cuts it at midnight")
	var cut := func() -> bool: return _generator(papo).state == Generator.State.CUT
	assert_true(await shells.wait(cut, SYNC_S), "Papo's copy is cut")
	assert_true(await shells.wait(func() -> bool: return _fixed(papo).is_empty(), SYNC_S), "and his light goes")
	assert_string_contains(papo.hud.note_label.shown_text(), "¡Se fue la luz!", "he reads the power went")


func test_a_joiner_after_the_cut_finds_it_cut_with_no_line() -> void:
	var pair := await _pair_at_the_resort()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var yuni := host.session.body(CoopSession.HOST_ID)
	yuni.inventory.add(FUEL, 1)
	_generator(host).use(yuni)
	_midnight(host)
	assert_eq(_generator(host).state, Generator.State.CUT, "cut on the host")
	var fuel: float = _generator(host).fuel_s
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _at_the_resort(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the resort")
	var cut := func() -> bool: return _generator(tito).state == Generator.State.CUT
	assert_true(await shells.wait(cut, SYNC_S), "Tito finds it cut")
	assert_almost_eq(_generator(tito).fuel_s, fuel, 0.001, "with its fuel, which a cut generator does not burn")
	assert_false(tito.hud.note_label.shown_text().contains("¡Se fue la luz!"), "and reads no line on joining")
