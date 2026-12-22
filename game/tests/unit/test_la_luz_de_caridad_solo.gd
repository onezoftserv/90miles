extends GutTest
## la-luz-de-caridad with exactly 1 player, offline, through the game shell, on a journey whose second stop
## is the lighthouse key: on the dark one the list and the letter lie by the keeper's house, the list reads
## its pages in order, the letter picked up is a found one, the tower's lamp takes a jug in hand and lights
## the beam of the last crossing by day or night, and Alfredo greets with what he found there. On the
## standard one none of it stands. (Rodríguez hearing of it: test_el_trato_solo.gd.)

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FARO_SOLO: GDScript = preload("res://tests/unit/test_el_faro_solo.gd")
const CHAIN: StringName = &"lighthouse_caridad"
const DARK: StringName = &"apagado"
const LIST: StringName = &"lista_de_caridad"
const LETTER: StringName = &"carta_de_caridad"
const FUEL: StringName = &"bidon"
const LAMP_FLAG: StringName = &"faro_prendido"
const FOUND_FLAG: StringName = &"caridad_carta_hallada"
const LAMP_NODE: String = "Generator_lighthouse_tower"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const NEAR_CELLS: int = 4

var settings_path: String = UserTmp.path("test_la_luz_de_caridad_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	Journey.use(FARO_SOLO._faro_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the lighthouse key pinned to `variant_id`, creatures off; null when it did not land.
func _land(variant_id: StringName) -> GameShell:
	ChainVariants.pin(CHAIN, variant_id)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		fail_test("the lone player lands on the lighthouse key")
		return null
	shell.session.body(1).player_input.enabled = false
	await wait_physics_frames(2)
	return shell


static func _lying(shell: GameShell, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var pickup := node as WorldItem
		if pickup != null and pickup.item_id == item_id and not pickup.is_queued_for_deletion():
			found.append(pickup)
	return found


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


static func _pick_up(body: PlayerBody, pickup: WorldItem) -> void:
	body.global_position = pickup.global_position
	pickup.interactable.use(body)


func test_the_list_and_the_letter_lie_by_the_house_and_the_list_is_read() -> void:
	var shell: GameShell = await _land(DARK)
	if shell == null:
		return
	var body := shell.session.body(1)
	var house: Vector2i = shell.island.built.poi_cells[&"keepers_house"]
	for id: StringName in [LIST, LETTER]:
		var lying: Array[WorldItem] = _lying(shell, id)
		assert_eq(lying.size(), 1, "one %s" % id)
		if lying.size() != 1:
			return
		var off: Vector2i = CreatureNav.cell_of(lying[0].global_position) - house
		assert_lte(maxi(absi(off.x), absi(off.y)), NEAR_CELLS, "%s by the house" % id)
		_pick_up(body, lying[0])
		assert_eq(body.inventory.count_id(id), 1, "%s in the bag" % id)
	assert_true(shell.session.run_record.has_flag(FOUND_FLAG), "a letter nobody gave")
	assert_false(shell.session.run_record.has_flag(&"caridad_carta"))
	var before: float = body.meters.morale
	var pages: Array[TextEntryData] = Lectura.of(shell.session).read(body, GameState.content.get_entry(&"items", LIST) as TextData)
	assert_eq(pages.map(func(page: TextEntryData) -> StringName: return page.id), [&"noventa_y_uno", &"noventa_y_cuatro", &"la_pared", &"la_ultima"])
	assert_gte(body.meters.morale, before, "reading takes nothing")


func test_a_jug_lights_the_tower_by_day_and_the_beam_waits_in_the_straits() -> void:
	var shell: GameShell = await _land(DARK)
	if shell == null:
		return
	var body := shell.session.body(1)
	var lamp := shell.session.get_node_or_null(LAMP_NODE) as Generator
	var lookout := shell.session.get_node_or_null("Lookout_lighthouse_tower") as Lookout
	assert_not_null(lamp, "the tower's lamp")
	if lamp == null:
		return
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.global_position = lamp.global_position
	var both: Array[Interactable] = [lookout, lamp]
	assert_same(InteractionPicker.pick(body.global_position, both, body), lookout, "with no jug in hand the tower is climbed")
	body.inventory.add(FUEL, 1)
	body.held_slot = _slot_of(body, FUEL)
	assert_same(InteractionPicker.pick(body.global_position, both, body), lamp, "with one, the lamp is lit")
	assert_eq(InteractPrompt.head_text(lamp, body, "E", HudText.load_default(), "es"), "[E] Prender la lámpara del faro")
	assert_eq(InteractPrompt.head_text(lamp, body, "E", HudText.load_default(), "en"), "[E] Light the lighthouse lamp")
	assert_almost_eq(lamp.hold_time_for(body), 6.0, 0.001)
	assert_false(EstrechoTuning.standard().lit_by(shell.session.run_record))
	lamp.use(body)
	assert_eq(lamp.state, Generator.State.RUNNING, "lit")
	assert_eq(body.inventory.count_id(FUEL), 0, "the jug went in whole")
	assert_true(shell.session.run_record.has_flag(LAMP_FLAG), "at once, by day")
	assert_true(EstrechoTuning.standard().lit_by(shell.session.run_record), "the last crossing has its beam")
	assert_false(shell.session.run_record.has_flag(&"caridad_lamp"), "nobody tends it")
	assert_same(InteractionPicker.pick(body.global_position, both, body), lookout, "lit, the tower is climbed again")


func test_alfredo_tells_what_he_found() -> void:
	var shell: GameShell = await _land(DARK)
	if shell == null:
		return
	var body := shell.session.body(1)
	var npcs := NpcKeeper.of(shell.session)
	var doctor := npcs.body_of(&"alfredo")
	assert_not_null(doctor, "Alfredo stands at the dark house")
	if doctor == null:
		return
	body.global_position = doctor.global_position + Vector2(12.0, 0.0)
	doctor.interactable.use(body)
	await wait_physics_frames(3)
	assert_eq(npcs.last_heard.slice(0, 3), [&"alfredo_greet_dark_1", &"alfredo_greet_dark_2", &"alfredo_greet_dark_3"] as Array[StringName])


func test_the_standard_lighthouse_has_none_of_it() -> void:
	var shell: GameShell = await _land(&"")
	if shell == null:
		return
	assert_eq(_lying(shell, LIST).size() + _lying(shell, LETTER).size(), 0, "nothing lies by her house")
	assert_null(shell.session.get_node_or_null(LAMP_NODE), "the lamp is hers")
	var body := shell.session.body(1)
	var dark := ConditionData.new()
	dark.kind = ConditionData.Kind.CHAIN_VARIANT_IS
	dark.ref_id = DARK
	assert_false(ConditionCheck.holds(dark, body), "not the dark one")
	# The letter she gives, put down and picked up again, is still hers.
	shell.session.run_record.set_flag(&"caridad_carta")
	var pickup := shell.session.spawn_pickup(LETTER, 1, body.global_position)
	_pick_up(body, pickup)
	assert_eq(body.inventory.count_id(LETTER), 1)
	assert_false(shell.session.run_record.has_flag(FOUND_FLAG))
