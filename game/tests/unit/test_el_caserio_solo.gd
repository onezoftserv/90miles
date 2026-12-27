extends GutTest
## el-caserio with exactly 1 player, offline, through the game shell (island-generation "The fishing
## village", "A building over each roof"; npcs-dialogue "An NPC a variant leaves out"; ui-shell "Telling
## the fishing village"). The lone player crosses to the coast cay pinned to the village and lands on
## "El caserío" (the map page names it so), says the village's line once, finds three fishermen's houses
## drawn over their three roofs and no guard post, shelters under a roof, drinks at the rusted well (the
## lagoon's brackish water), reads the cutter's warning under a house's slogan, takes a grapefruit from
## each house and finds them back at dawn, and finds the
## almendrón's parts by its start, its car seen off the point's shore when the run offers it. Tania, whom
## the run's lot stood on the coast cay, is not there. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const INDEX: int = 2
const LINE_ES: String = "Pa'l este hay un caserío. El que tenía bote ya se fue. El que no, hizo uno."
const HOUSE_SCENE: String = "res://scenes/art/casa_pescador.tscn"
const POST_SCENE: String = "res://scenes/art/garita.tscn"
## The three houses' roofs (3x3 each) on the rocky point, in reading order.
const HOUSES: Array[Rect2i] = [Rect2i(59, 23, 3, 3), Rect2i(59, 30, 3, 3), Rect2i(60, 37, 3, 3)]
## The well's drinking cell (the drink glyph's second cell, under the rusted well).
const WELL: Vector2i = Vector2i(64, 34)
const ALMENDRON: StringName = &"almendron"
const ALMENDRON_START: Vector2i = Vector2i(68, 27)
const PARTS: Array[StringName] = [&"pliers", &"propela", &"nails", &"tanque_55", &"rope"]
const GRAPEFRUIT: StringName = &"toronja"
const TANIA: StringName = &"tania"
var settings_path: String = UserTmp.path("test_el_caserio_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ChainVariants.pin(COAST, VILLAGE)


func after_each() -> void:
	_key(KEY_E, false)
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run standing on the village, the lone player's input off and no creatures. Run seed 0 by
# default: the village as drawn, every cell where the layout puts it (a dressed island lays a paraje's
# pick-ups among them).
func _in_the_village(run_seed: int = 0) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	return shell


func _lying(shell: GameShell, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			found.append(item)
	return found


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


# One 0.1 s frame of the lone player's own input, prompt and sign note.
func _frame(shell: GameShell) -> void:
	var body := shell.session.body(1)
	body.intent = body.player_input.build_intent()
	body.advance(0.1)
	shell.hud.prompt.tick(0.1)
	shell.hud.sign_note._process(0.1)


static func _cell_of(node: Node2D) -> Vector2i:
	return Vector2i(floori(node.global_position.x / IslandLayout.TILE), floori(node.global_position.y / IslandLayout.TILE))


static func _in_a_house(cell: Vector2i) -> bool:
	for house: Rect2i in HOUSES:
		if house.has_point(cell):
			return true
	return false


func test_a_lone_player_lands_in_the_fishing_village() -> void:
	var shell: GameShell = await _in_the_village()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(layout.id, COAST, "the coast cay's place")
	assert_eq(ChainVariants.variant_id(layout), VILLAGE, "the village")
	assert_eq(layout.get_display_name("es"), "El caserío")
	assert_eq(layout.get_display_name("en"), "The fishing village")
	var body := shell.session.body(1)
	assert_eq(body.position, IslandLayout.cell_center(shell.island.built.landing_cells()[0]), "on the coast cay's landing")
	# One fishermen's house over each roof, and no guard post anywhere.
	for k: int in HOUSES.size():
		var house_name: String = String(SandbarIsland.SHELTER_NAME) if k == 0 else "%s%d" % [SandbarIsland.SHELTER_NAME, k + 1]
		var art := shell.island.get_node_or_null(NodePath(house_name)) as Node2D
		assert_not_null(art, "%s is drawn" % house_name)
		if art == null:
			continue
		assert_eq(art.scene_file_path, HOUSE_SCENE, "%s is a fishermen's house" % house_name)
		var roof: Rect2i = HOUSES[k]
		assert_eq(art.position, Vector2((roof.position.x * 2 + roof.size.x) * IslandLayout.TILE / 2.0, roof.position.y * IslandLayout.TILE), "%s over its own roof" % house_name)
	assert_null(shell.island.get_node_or_null(NodePath("%s4" % SandbarIsland.SHELTER_NAME)), "three houses, no more")
	for child: Node in shell.island.get_children():
		assert_ne(child.scene_file_path, POST_SCENE, "no guard post: %s" % child.name)
	# Under a roof the lone player is sheltered; out on the beach they are not.
	assert_true(shell.session.terrain.is_sheltered(HOUSES[1].get_center()), "a house's roof shelters")
	assert_false(shell.session.terrain.is_sheltered(shell.island.built.landing_cells()[0]), "the landing does not")
	# The bench is still the coast cay's: one, where the layout puts it.
	var bench := shell.session.get_node_or_null(^"HutWorkbench") as Workbench
	assert_not_null(bench, "the coast cay's bench stands in the village")
	if bench != null:
		assert_eq(bench.position, IslandLayout.cell_center(shell.island.built.workbench), "the village's bench")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_lone_player_says_the_villages_line_once_and_the_map_names_it() -> void:
	var shell: GameShell = await _in_the_village()
	var body := shell.session.body(1)
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [VILLAGE] as Array[StringName], "told once")
	assert_eq(watch.last_line, LINE_ES)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, LINE_ES)
	watch.step(60.0)
	assert_eq(watch.told.size(), 1, "once only")
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("El caserío · "), "the map page names it: %s" % page.where_line())


func test_a_lone_player_reads_the_cutters_warning_on_a_houses_wall() -> void:
	# la-garita: the coast cay's leaving crossing meets the cutter, so the village warns of it too,
	# scratched under the second house's slogan instead of the post's.
	var shell: GameShell = await _in_the_village()
	var slogan: IslandSign = null
	for node: Node in shell.session.get_children():
		var sign_node := node as IslandSign
		if sign_node != null and sign_node.line_es.contains("guardacostas"):
			slogan = sign_node
	assert_not_null(slogan, "a house's slogan warns of the cutter")
	if slogan == null:
		return
	assert_true(_in_a_house(_cell_of(slogan)), "on a house's wall: %s" % _cell_of(slogan))
	for word: String in ["guardacostas", "amárrate", "fuera de la luz"]:
		assert_string_contains(slogan.line_es, word, false)
	for word: String in ["cutter", "tie yourself down", "paddle out of it"]:
		assert_string_contains(slogan.line_en, word, false)
	var body := shell.session.body(1)
	body.global_position = slogan.global_position
	_frame(shell)
	assert_same(shell.hud.prompt.target, slogan, "the slogan is the candidate")
	_key(KEY_E, true)
	_frame(shell)
	_key(KEY_E, false)
	_frame(shell)
	var note := shell.hud.sign_note
	assert_true(note.is_open(), "E opens the note")
	assert_eq(note.text_shown(), slogan.line_es, "the whole warning, in Spanish")
	assert_lte(note.card_rect().size.y, 2.0 * SignNote.PADDING.y + SignNote.MAX_LINES * SignNote.LINE_HEIGHT + SignNote.GAP + SignNote.LINE_HEIGHT, "within the note's eight lines")


func test_the_lone_player_drinks_the_lagoons_water_at_the_rusted_well() -> void:
	var shell: GameShell = await _in_the_village()
	var body := shell.session.body(1)
	var well: DrinkSpot = null
	for k: int in 4:
		var spot := shell.session.get_node_or_null(NodePath("DrinkSpot%d" % k)) as DrinkSpot
		if spot != null and _cell_of(spot) == WELL:
			well = spot
	assert_not_null(well, "a drinking spot at the well")
	if well == null:
		return
	assert_not_null(shell.session.get_node_or_null(^"DrinkSpot0"), "and the lagoon is still there")
	var tuning := body.meters.tuning.duplicate() as SurvivalTuning
	tuning.thirst_per_s = 0.0
	body.meters.tuning = tuning
	body.meters.thirst = 50.0
	body.global_position = well.global_position
	assert_eq(well.hold_time_s, 2.0, "a 2 s drink, as at the lagoon")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 19:
		body.advance(0.1)
	assert_eq(body.meters.thirst, 50.0, "not yet at 1.9 s")
	for i: int in 3:
		body.advance(0.1)
	assert_eq(body.meters.thirst, 60.0, "thirst 60 at once")
	body.intent = MoveIntent.new()
	for i: int in 300:
		body.meters.tick(0.1, MeterContext.new())
	assert_almost_eq(body.meters.thirst, 55.0, 0.001, "55 after 30 s: the lagoon's brackish water")
	# Like the lagoon, the well never runs dry.
	body.meters.thirst = 10.0
	for i: int in 5:
		well.use(body)
	assert_eq(body.meters.thirst, 60.0, "every drink counts, however many")


func test_a_grapefruit_waits_in_each_house_and_comes_back_at_dawn() -> void:
	var shell: GameShell = await _in_the_village()
	var body := shell.session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var fruit: Array[WorldItem] = _lying(shell, GRAPEFRUIT)
	assert_eq(fruit.size(), 3, "one grapefruit in each house")
	var cells: Array[Vector2i] = []
	for item: WorldItem in fruit:
		var cell: Vector2i = _cell_of(item)
		cells.append(cell)
		assert_true(_in_a_house(cell), "under a house's roof: %s" % cell)
		body.global_position = item.global_position
		item.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(GRAPEFRUIT), 3, "the lone player takes all three")
	await wait_process_frames(1)
	assert_eq(_lying(shell, GRAPEFRUIT).size(), 0, "none left")
	WeatherManager.phase_changed.emit(DataEnums.DayPhase.DAWN)
	await wait_process_frames(1)
	var back: Array[WorldItem] = _lying(shell, GRAPEFRUIT)
	assert_eq(back.size(), 3, "at dawn each house has its grapefruit again")
	for item: WorldItem in back:
		assert_true(cells.has(_cell_of(item)), "where it was")
	# A grapefruit is eaten raw too.
	body.meters.hunger = 40.0
	var slot_index: int = -1
	for k: int in body.inventory.slots.size():
		if body.inventory.slots[k].item_id == GRAPEFRUIT:
			slot_index = k
	assert_true(shell.session.use_for(CoopSession.HOST_ID, slot_index, 0, 0), "eaten")
	assert_almost_eq(body.meters.hunger, 45.0, 0.001, "5 hunger")


func test_the_almendrons_parts_lie_by_its_start_and_its_hint_is_the_villages() -> void:
	var shell: GameShell = await _in_the_village()
	var built: IslandLayout = shell.island.built
	for part: StringName in PARTS:
		var near: bool = false
		for pickup: Dictionary in built.pickups:
			var cell: Vector2i = pickup["cell"]
			var off: Vector2i = (cell - ALMENDRON_START).abs()
			if pickup["item_id"] == part and maxi(off.x, off.y) <= 2:
				near = true
		assert_true(near, "%s lies by the almendrón's start" % part)
	var routes := shell.session.get_node("Routes") as IslandRoutes
	assert_true(routes.hint_of(ALMENDRON, "es").begins_with("Los pescadores desarmaron un almendrón"), "the village's almendrón")
	assert_true(routes.hint_of(ALMENDRON, "en").begins_with("The fishermen stripped an old American car, an almendrón"))
	assert_false(routes.sightings.has(ALMENDRON), "the village as drawn offers its rows nowhere: no car")


func test_on_a_run_that_offers_the_almendron_its_car_is_seen_off_the_point() -> void:
	var run_seed: int = 0
	for value: int in range(1, 41):
		var resolved: Dictionary = IslandSource.resolve(COAST, INDEX, value)
		if IslandRoutes.offered_ids(resolved.get("layout") as IslandLayoutData).has(ALMENDRON):
			run_seed = value
			break
	assert_gt(run_seed, 0, "some run offers the almendrón")
	if run_seed == 0:
		return
	var shell: GameShell = await _in_the_village(run_seed)
	assert_eq(ChainVariants.variant_id(shell.island.layout), VILLAGE)
	var routes := shell.session.get_node("Routes") as IslandRoutes
	var offered: Array[StringName] = []
	for route: RouteData in routes.offered:
		offered.append(route.id)
	assert_true(offered.has(ALMENDRON), "offered: %s" % [offered])
	var sighting := routes.sightings.get(ALMENDRON) as Node2D
	assert_not_null(sighting, "the car is seen")
	if sighting == null:
		return
	var off: Vector2i = (_cell_of(sighting) - ALMENDRON_START).abs()
	assert_lte(maxi(off.x, off.y), 4, "off the point's shore, by its start: %s" % _cell_of(sighting))


func test_tania_whom_the_lot_stood_on_the_coast_cay_is_not_in_the_village() -> void:
	var run_seed: int = 0
	for value: int in range(1, 200):
		if CompanionLot.plan_for(value, GameState.content).get(TANIA, -1) == INDEX:
			run_seed = value
			break
	assert_gt(run_seed, 0, "a run whose lot stands Tania on the coast cay")
	if run_seed == 0:
		return
	var shell: GameShell = await _in_the_village(run_seed)
	assert_eq(ChainVariants.variant_id(shell.island.layout), VILLAGE, "the village")
	assert_eq(ChainVariants.absent_npc_ids(shell.island.layout), [TANIA] as Array[StringName])
	assert_null(NpcKeeper.of(shell.session).body_of(TANIA), "Tania is not there")
