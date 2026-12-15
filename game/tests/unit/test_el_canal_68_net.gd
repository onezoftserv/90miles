extends GutTest
## el-canal-68 over the network (coop-networking "A flag's line on every peer", "The buoy's lamp and the
## fisherman on every peer"; crafting-inventory "The VHF handset"; island-generation "The buoy's lamp";
## crossing "The Miami fisherman on the Strait"): real shells for a host and clients over ENet on
## localhost (ShellHarness). On the storm key Papo calls on the radio in his own bag: the host sets the
## flag and spends the handset, and both read the fisherman's answer once; Tito, joining after, holds
## the flag and reads no line. On the buoy at night Papo, the jug in hand, reads the lamp's start on his
## own prompt; his hold lights the host's lamp on his jug, both see it burning and its light on the mast,
## the host sets the lamp's flag and both read the boat's line; Tito, joining after, finds it burning and
## reads no line. A run that met him leaves the buoy: Papo's last crossing holds the host's plan, his
## beat and no last cutter. The 1-player cases are in test_el_canal_68_solo.gd.

const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const BOYA_SOLO: GDScript = preload("res://tests/unit/test_la_boya_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const NIGHT := DataEnums.DayPhase.NIGHT
const RADIO: StringName = &"vhf"
const FUEL: StringName = &"bidon"
const RADIO_FLAG: StringName = &"pescador_radio"
const LAMP_FLAG: StringName = &"pescador_farol"
const FINAL: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const LAMP_NODE: String = "Generator_mastil_de_la_boya"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


static func _lamp(shell: GameShell) -> Generator:
	return shell.session.get_node_or_null(LAMP_NODE) as Generator if is_instance_valid(shell.session) else null


static func _fixed(shell: GameShell) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(shell.session):
		if spot.source == LightSpot.Source.FIXED:
			found.append(spot)
	return found


static func _line(flag: StringName) -> String:
	return HudText.load_default().flag_line(flag, "es")


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and CICLON_SOLO.on_the_key(shell)


func _on_the_buoy(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and BOYA_SOLO.on_the_buoy(shell) and _lamp(shell) != null


# Yuni hosting and Papo, both landed where `there` holds, the island's creatures off. [] on a timeout.
func _pair(there: Callable) -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return there.call(host) and there.call(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both landed")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


func test_a_client_calls_from_the_storm_key_both_read_his_answer_and_a_joiner_none() -> void:
	Journey.use(CICLON_SOLO.storm_journey())
	var pair := await _pair(_on_the_key)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	papo_body.inventory.add(RADIO, 1)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(RADIO) == 1, SYNC_S), "the radio in Papo's own bag")
	assert_eq(ItemUser.check(mine, _slot_of(mine, RADIO), 0), ItemUser.Reason.OK, "his own screen offers the call")
	papo.session.use_item(_slot_of(mine, RADIO), 0)
	assert_true(await shells.wait(func() -> bool: return host.session.run_record.has_flag(RADIO_FLAG), SYNC_S), "the host hears the call")
	assert_eq(papo_body.inventory.count_id(RADIO), 0, "on Papo's handset, spent")
	assert_eq(host.hud.note_label.shown_text(), _line(RADIO_FLAG), "Yuni reads his answer")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(RADIO_FLAG), SYNC_S), "Papo holds the flag")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == _line(RADIO_FLAG), SYNC_S), "and reads it too")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(RADIO) == 0, SYNC_S), "the handset gone from his own bag")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on_the_key(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the storm key")
	assert_true(await shells.wait(func() -> bool: return tito.session.run_record.has_flag(RADIO_FLAG), SYNC_S), "Tito holds the run's flag")
	await wait_physics_frames(10)
	assert_ne(tito.hud.note_label.shown_text(), _line(RADIO_FLAG), "and reads no line on joining")


func test_a_client_lights_the_lamp_on_the_buoy_and_a_joiner_finds_it_burning() -> void:
	Journey.use(BOYA_SOLO.final_journey())
	ChainVariants.pin(FINAL, BUOY)
	var pair := await _pair(_on_the_buoy)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	for shell: GameShell in pair:
		LightKeeper.of(shell.session).phase_override = NIGHT
		assert_eq(_lamp(shell).state, Generator.State.OFF, "found dark on every peer")
	papo_body.inventory.add(FUEL, 1)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(FUEL) == 1, SYNC_S), "the jug in Papo's own bag")
	var slot: int = _slot_of(mine, FUEL)
	# What is in hand is the strip's selected slot (tool-verbs): another slot first, then the jug's.
	var other: int = (slot + 1) % papo.hud.strip.slot_count()
	papo.hud.strip.select(other)
	assert_true(await shells.wait(func() -> bool: return mine.held_slot == other and papo_body.held_slot == other, SYNC_S), "something else in hand")
	assert_false(_lamp(papo).usable_by(mine), "the jug in the bag, not offered")
	papo.hud.strip.select(slot)
	assert_true(await shells.wait(func() -> bool: return mine.held_slot == slot and papo_body.held_slot == slot, SYNC_S), "the jug in his hand, and the host knows it")
	assert_true(_lamp(papo).usable_by(mine), "in hand, offered on his own screen")
	assert_eq(InteractPrompt.head_text(_lamp(papo), mine, "E", HudText.load_default(), "es"), "[E] Prender el farol", "his prompt")
	assert_almost_eq(_lamp(papo).hold_time_for(mine), 6.0, 0.0001, "his ring is the start's hold")
	# Papo's hold completes: the host's lamp is used by Papo's body there.
	_lamp(host).use(papo_body)
	assert_eq(_lamp(host).state, Generator.State.RUNNING, "the host lights it")
	assert_eq(papo_body.inventory.count_id(FUEL), 0, "on Papo's jug")
	assert_true(await shells.wait(func() -> bool: return host.session.run_record.has_flag(LAMP_FLAG), SYNC_S), "burning at night: the host sets the flag")
	assert_true(await shells.wait(func() -> bool: return _lamp(papo).state == Generator.State.RUNNING, SYNC_S), "Papo sees it burning")
	assert_almost_eq(_lamp(papo).fuel_s, _lamp(host).fuel_s, 1.0, "with the host's fuel")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(LAMP_FLAG), SYNC_S), "Papo holds the flag")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == _line(LAMP_FLAG), SYNC_S), "and reads the boat's line")
	assert_eq(host.hud.note_label.shown_text(), _line(LAMP_FLAG), "so does Yuni")
	for shell: GameShell in pair:
		var lit := func() -> bool: return _fixed(shell).size() == 1
		assert_true(await shells.wait(lit, SYNC_S), "the lamp's light on every peer")
		if lit.call():
			assert_eq(_fixed(shell)[0].global_position, _lamp(shell).global_position, "on the mast")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on_the_buoy(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the buoy")
	assert_true(await shells.wait(func() -> bool: return _lamp(tito).state == Generator.State.RUNNING, SYNC_S), "Tito finds it burning")
	assert_true(await shells.wait(func() -> bool: return tito.session.run_record.has_flag(LAMP_FLAG), SYNC_S), "and holds the flag")
	await wait_physics_frames(10)
	assert_ne(tito.hud.note_label.shown_text(), _line(LAMP_FLAG), "reading no line on joining")


func test_the_clients_last_crossing_has_him() -> void:
	Journey.use(BOYA_SOLO.final_journey())
	ChainVariants.pin(FINAL, BUOY)
	var pair := await _pair(_on_the_buoy)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	host.session.run_record.set_flag(RADIO_FLAG)
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(RADIO_FLAG), SYNC_S), "Papo knows they met him")
	host.island.beach_raft(100.0)
	papo.island.beach_raft(100.0)
	var tide := TideKeeper.of(host.session)
	tide.advance_bar(360.0 - tide.bar_clock_s)
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(host.session, 1) != null, SYNC_S), "Yuni rides the last crossing")
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(papo.session, papo_peer) != null, SYNC_S), "and so does Papo")
	var mine := Crossing.ridden_by(host.session, 1)
	var theirs := Crossing.ridden_by(papo.session, papo_peer)
	if mine == null or theirs == null:
		return
	assert_not_null(EstrechoPass.fisherman_of(mine.plan), "the host's Strait has him")
	assert_null(CutterPass.beat_of(mine.plan), "and no last cutter")
	assert_not_null(EstrechoPass.fisherman_of(theirs.plan), "Papo's plan holds his beat")
	assert_null(CutterPass.beat_of(theirs.plan), "and no cutter beat")
	assert_eq(theirs.plan.to_array(), mine.plan.to_array(), "the host's plan, whole")
