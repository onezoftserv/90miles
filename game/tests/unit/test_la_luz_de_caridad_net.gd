extends GutTest
## la-luz-de-caridad over the network: a host and a client in real shells on the dark lighthouse. The client
## finds the letter and lights the tower's lamp through the host; both peers hold both flags and see the lamp
## lit, and both would sail the last crossing under its beam.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"lighthouse_caridad"
const LETTER: StringName = &"carta_de_caridad"
const FUEL: StringName = &"bidon"
const LAMP_NODE: String = "Generator_lighthouse_tower"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(preload("res://tests/unit/test_el_faro_solo.gd")._faro_journey())
	ChainVariants.pin(CHAIN, &"apagado")
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _landed(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) \
		and shell.session.get_node_or_null(LAMP_NODE) != null


func test_a_client_finds_the_letter_and_lights_the_lamp_for_both() -> void:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	assert_true(await shells.begin_run())
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _landed(host) and _landed(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the dark lighthouse, its lamp on both")
	if not landed.call():
		return
	shells.silence_input()
	var peer: int = shells.peer_id(papo)
	var body := host.session.body(peer)
	var letter: WorldItem = null
	for node: Node in host.session.pickups.get_children():
		if node is WorldItem and (node as WorldItem).item_id == LETTER:
			letter = node
	assert_not_null(letter)
	if letter == null:
		return
	body.global_position = letter.global_position
	letter.interactable.use(body)
	body.inventory.add(FUEL, 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == FUEL:
			body.held_slot = i
	var lamp := host.session.get_node(LAMP_NODE) as Generator
	body.global_position = lamp.global_position
	lamp.use(body)
	assert_eq(lamp.state, Generator.State.RUNNING)
	var told := func() -> bool:
		var record: RunRecord = papo.session.run_record
		return record.has_flag(&"faro_prendido") and record.has_flag(&"caridad_carta_hallada") and (papo.session.get_node(LAMP_NODE) as Generator).state == Generator.State.RUNNING
	assert_true(await shells.wait(told, SYNC_S), "the client holds both flags and sees it lit")
	for shell: GameShell in [host, papo]:
		assert_true(EstrechoTuning.standard().lit_by(shell.session.run_record), "the beam on both")
