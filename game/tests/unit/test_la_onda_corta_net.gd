extends GutTest
## la-onda-corta over the network (coop-networking "El Loco's radio on every peer"; island-generation
## "The radio cave's battery", "El Loco's radio"): real shells for a host and a client over ENet on
## localhost (ShellHarness), on a line of the sandbar, the rocky key and a reef, the rocky key drawn as its
## bird colony, the island's creatures off and the radio contest held off (the tests' hook). Both peers stand El Loco's radio on the cave's cell and lay
## the truck battery at the same index on the same cell. Papo's player tunes it on the host: dead, only
## Papo reads why; the host carries the battery beside it and both screens show the dial; El Loco's quip
## reaches Papo at the radio and not Yuni 12 tiles off; Papo's tune plays the third broadcast (seed 2) on
## his screen with his 10 Ánimo while Yuni hears nothing; a tune at once reads static to Papo alone, Yuni
## now beside the radio. The radio's frames are off on the host; the test steps it. The 1-player cases are
## in test_la_onda_corta_solo.gd.

const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 2
const CHAIN: StringName = &"rock_colony"
const CAVE: StringName = &"cueva_de_la_radio"
const BATTERY: StringName = &"wreck_battery"
const MORALE := DataEnums.Meter.MORALE
const STEP_S: float = 0.1
const TILE: float = 16.0

var shells: ShellHarness


func before_all() -> void:
	ChainVariants.pin(CHAIN, &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _on_the_rock(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


static func _radio(shell: GameShell) -> RadioSet:
	return shell.session.get_node_or_null(NodePath(RadioSet.NAME_PREFIX + String(CAVE))) as RadioSet


static func _battery_index(shell: GameShell) -> int:
	var heavy := HeavyLoads.of(shell.session)
	if heavy == null:
		return -1
	for index: int in heavy.loads.size():
		if heavy.loads[index].item_id == BATTERY:
			return index
	return -1


# Yuni hosting and Papo, both on the rocky key with the radio on both, the host's radio stepped by hand.
# [] on a timeout.
func _pair_at_the_cave() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _on_the_rock(host) and _on_the_rock(papo) and papo.session.body(shells.peer_id(papo)) != null \
			and _radio(host) != null and _radio(papo) != null and _battery_index(host) >= 0 and _battery_index(papo) >= 0
	assert_true(await shells.wait(landed, LAND_S), "both on the rocky key, the radio and the battery on both")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	_radio(host).set_physics_process(false)
	return [host, papo]


func test_papo_tunes_el_locos_radio_and_only_the_players_near_it_hear() -> void:
	var pair := await _pair_at_the_cave()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var peer: int = shells.peer_id(papo)
	var radio := _radio(host)
	var papos := _radio(papo)
	assert_eq(papos.position, radio.position, "the same radio on both screens")
	var index: int = _battery_index(host)
	assert_eq(_battery_index(papo), index, "the battery at the same index on both peers")
	var heavy := HeavyLoads.of(host.session)
	var battery: HeavyLoad = heavy.loads[index]
	assert_eq(HeavyLoads.of(papo.session).loads[index].position, battery.position, "on the same cell")
	var yuni_body := host.session.body(1)
	var papo_body := host.session.body(peer)
	yuni_body.global_position = radio.global_position + Vector2(12.0 * TILE, 0.0)
	papo_body.global_position = radio.global_position
	yuni_body.meters.set_value(MORALE, 50.0)
	papo_body.meters.set_value(MORALE, 50.0)
	# Dead: only the tuner reads why.
	assert_eq(radio.tune(papo_body), RadioSet.Tune.DEAD)
	assert_true(await shells.wait(func() -> bool: return papos.said.has(RadioSet.DEAD_LINE), SYNC_S), "Papo reads that it is dead")
	assert_false(radio.said.has(RadioSet.DEAD_LINE), "Yuni does not")
	# The host's player carries the battery beside the radio and sets it down; both screens show the dial.
	assert_true(heavy.take(battery, yuni_body))
	battery.position = radio.position + Vector2(TILE * 0.5, 0.0)
	heavy.let_go(battery, yuni_body)
	assert_true(radio.powered(), "powered on the host")
	assert_true(await shells.wait(func() -> bool: return papos.powered(), SYNC_S), "and on Papo's copy of the finds")
	assert_eq(papos.look_state() & RadioSet.DIAL_SHOWN, RadioSet.DIAL_SHOWN, "the dial on his screen")
	# El Loco's quip reaches the listeners: Papo, not Yuni 12 tiles off.
	radio.advance(STEP_S)
	assert_true(await shells.wait(func() -> bool: return papos.said.has(RadioSet.ALIVE_LINE), SYNC_S), "Papo reads El Loco's quip")
	assert_false(radio.said.has(RadioSet.ALIVE_LINE), "Yuni is too far")
	# Papo's tune: the third broadcast on his screen, his Ánimo; Yuni hears nothing.
	assert_eq(radio.tune(papo_body), RadioSet.Tune.PLAYED)
	assert_true(await shells.wait(func() -> bool: return papos.shown == ([&"el_parte_de_pesca"] as Array[StringName]), SYNC_S), "Papo hears the fishing report")
	var report: TextEntryData = radio.data.broadcast(&"el_parte_de_pesca")
	assert_eq(papo.hud.note_label.shown_text(), RadioSet.text_of(report)[0], "on his note label")
	assert_almost_eq(papo_body.meters.value(MORALE), 60.0, 0.01, "Papo's 10 Ánimo")
	assert_almost_eq(yuni_body.meters.value(MORALE), 50.0, 0.01, "Yuni's stays")
	assert_eq(radio.shown, [] as Array[StringName], "Yuni hears nothing")
	# At once: static, to the tuner only, Yuni now beside the radio.
	yuni_body.global_position = radio.global_position + Vector2(2.0 * TILE, 0.0)
	assert_eq(radio.tune(papo_body), RadioSet.Tune.HISS)
	assert_true(await shells.wait(func() -> bool: return papos.said.has(RadioSet.HISS_LINE), SYNC_S), "Papo reads the static")
	assert_false(radio.said.has(RadioSet.HISS_LINE), "a refusal is the tuner's alone")
	assert_eq(papos.played, [] as Array[StringName], "the client keeps none of the host's state")
