extends GutTest
## el-faro with exactly 1 player, offline, through the game shell (island-generation "POI fittings",
## "The lighthouse well", "The lighthouse lookout", "Lighthouse key contents"): on a journey whose
## second stop is the lighthouse key, the lone player lands there and finds the well and the tower
## fitted on their cells and the keeper's house over the porch; draws a cup from the well, waits out
## the bucket and draws again; climbs the tower for 5 energy and reads what lies ahead with every route
## found; and comes back out at night to land crabs on the beach with no patrol.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"lighthouse_caridad"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
var settings_path: String = UserTmp.path("test_el_faro_solo_settings.cfg")


# el-faro-apagado: these cases need Caridad's lighthouse, so the lighthouse key is pinned to its
# standard variant for the whole file (a run seed's own draw may give the dark lighthouse, which has no Caridad).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(_faro_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The sandbar, the lighthouse key, then a reef: a line, so one crossing reaches the lighthouse.
static func _faro_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# A solo shell on the lighthouse key, creatures on or off. Null when the travel did not land there.
func _on_the_lighthouse(creatures: bool) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = creatures
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	shell.session.body(1).player_input.enabled = false
	return shell


func test_a_lone_player_finds_the_well_the_tower_and_the_house() -> void:
	var shell: GameShell = await _on_the_lighthouse(false)
	assert_not_null(shell, "the lone player lands on the lighthouse key")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var well := shell.session.get_node_or_null("Well_lighthouse_well") as Well
	var lookout := shell.session.get_node_or_null("Lookout_lighthouse_tower") as Lookout
	assert_not_null(well, "the well is fitted")
	assert_not_null(lookout, "the tower is climbable")
	if well == null or lookout == null:
		return
	assert_eq(well.position, IslandLayout.cell_center(built.poi_cells[&"lighthouse_well"]), "on the well's cell")
	assert_eq(lookout.position, IslandLayout.cell_center(built.poi_cells[&"lighthouse_tower"]), "at the tower's foot")
	for id: String in ["keepers_house", "lighthouse_dock", "old_garden"]:
		assert_null(shell.session.get_node_or_null("Well_" + id), "%s has no well" % id)
		assert_null(shell.session.get_node_or_null("Lookout_" + id), "nor a climb")
	# The keeper's house stands behind its porch: the island's shelter, by its chain.
	var house := shell.island.get_node_or_null(NodePath(String(SandbarIsland.SHELTER_NAME))) as Node2D
	assert_not_null(house, "the keeper's house stands")
	if house != null:
		assert_eq(house.scene_file_path, "res://scenes/art/casa_farero.tscn")
		var porch: Vector2i = built.poi_cells[&"keepers_house"]
		assert_eq(house.position, Vector2((porch.x + 0.5) * IslandLayout.TILE, (porch.y - 1) * IslandLayout.TILE), "on the porch's back edge, centred")
	for cell: Vector2i in built.shelter_cells:
		assert_true(shell.session.terrain.is_shaded(cell), "the porch at %s is shade" % cell)


func test_a_lone_player_draws_water_and_waits_for_the_bucket() -> void:
	var shell: GameShell = await _on_the_lighthouse(false)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var well := shell.session.get_node("Well_lighthouse_well") as Well
	var words := HudText.load_default()
	body.global_position = well.global_position
	assert_eq(well.hold_time_s, Well.HOLD_S, "a short hold")
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "es"), "[E] Sacar agua del pozo")
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "en"), "[E] Draw water from the well")
	well.use(body)
	assert_eq(body.inventory.count_id(&"well_cup"), 1, "one cup drawn")
	assert_false(well.bucket_up, "the bucket goes down")
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "es"), "[E] Esperar el cubo (sube en 20 s)")
	well.use(body)
	assert_eq(body.inventory.count_id(&"well_cup"), 1, "nothing while the bucket is down")
	well.advance(12.5)
	assert_eq(InteractPrompt.head_text(well, body, "E", words, "es"), "[E] Esperar el cubo (sube en 8 s)", "the wait counts down")
	well.advance(7.5)
	assert_true(well.bucket_up, "up again after 20 s")
	assert_eq(well.look(), Well.LOOK_UP)
	well.use(body)
	assert_eq(body.inventory.count_id(&"well_cup"), 2, "and it never runs dry")
	assert_eq(well.drawn, 2)
	# The cup is the well's water: 30 thirst.
	var cup := GameState.content.get_entry(&"items", &"well_cup") as ItemData
	assert_eq(well.item_name("es"), cup.get_display_name("es"))
	body.meters.thirst = 40.0
	var slot: int = -1
	for k: int in body.inventory.slots.size():
		if body.inventory.slots[k].item_id == &"well_cup":
			slot = k
	assert_gte(slot, 0)
	assert_true(shell.session.use_for(1, slot, 0, 0), "the lone player drinks it")
	assert_almost_eq(body.meters.thirst, 70.0, 0.01)


func test_a_full_player_takes_nothing_and_the_cup_stays() -> void:
	var shell: GameShell = await _on_the_lighthouse(false)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var well := shell.session.get_node("Well_lighthouse_well") as Well
	body.global_position = well.global_position
	var guard: int = 0
	for id: StringName in [&"driftwood", &"rope", &"inner_tube", &"dry_grass", &"aloe", &"sea_grapes"]:
		while body.inventory.room_for(&"well_cup") == Inventory.Room.ROOM_OK and body.inventory.add(id, 1) > 0 and guard < 400:
			guard += 1
	assert_ne(body.inventory.room_for(&"well_cup"), Inventory.Room.ROOM_OK, "the player's hands are full")
	well.use(body)
	assert_eq(body.inventory.count_id(&"well_cup"), 0, "no cup taken")
	assert_true(well.bucket_up, "and the bucket stays up with its cup")
	assert_eq(well.drawn, 0)


func test_a_lone_player_climbs_the_tower_and_sees_whats_ahead() -> void:
	var shell: GameShell = await _on_the_lighthouse(false)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var lookout := shell.session.get_node("Lookout_lighthouse_tower") as Lookout
	var routes := shell.session.get_node("Routes") as IslandRoutes
	body.global_position = lookout.global_position
	assert_eq(lookout.hold_time_s, Lookout.HOLD_S, "a 3 s climb")
	assert_eq(InteractPrompt.head_text(lookout, body, "E", HudText.load_default(), "es"), "[E] Subir a mirar")
	var undiscovered: int = 0
	for route: RouteData in routes.offered:
		if not routes.is_discovered(route.id):
			undiscovered += 1
	assert_gt(undiscovered, 0, "some way off is still unknown")
	body.meters.energy = 50.0
	lookout.use(body)
	assert_almost_eq(body.meters.energy, 45.0, 0.01, "the climb costs 5 energy")
	for route: RouteData in routes.offered:
		assert_true(routes.is_discovered(route.id), "%s is seen from the top" % route.id)
	var line: String = shell.hud.rumbo_words.last_line
	assert_eq(line, "Desde arriba se ve lo que queda: El cayo del arrecife.", "the lone player reads what lies ahead")
	assert_eq(shell.hud.notice.shown_text(), line, "on the notice row")
	# A second climb costs the same and finds nothing new.
	var found: Array = []
	lookout.looked_out.connect(func(_peer: int, ids: PackedStringArray) -> void: found.append(ids))
	lookout.use(body)
	assert_almost_eq(body.meters.energy, 40.0, 0.01)
	assert_eq(found, [PackedStringArray()], "every route was already found")
	assert_eq(lookout.climbs, 2)


func test_night_brings_land_crabs_and_no_patrol() -> void:
	var shell: GameShell = await _on_the_lighthouse(true)
	assert_not_null(shell)
	if shell == null:
		return
	var spawner := shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner
	assert_not_null(spawner, "the host runs the island's creatures")
	if spawner == null:
		return
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	assert_gt(spawner.creatures(&"land_crab").size(), 0, "land crabs come out on the beach at night")
	for phase: DataEnums.DayPhase in [DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DAY, DataEnums.DayPhase.DUSK, DataEnums.DayPhase.NIGHT]:
		spawner.apply_phase(phase)
		assert_eq(spawner.creatures(&"patrol_boat").size(), 0, "no patrol at %s" % phase)
	assert_eq(spawner.call_patrol().size(), 0, "not even when called")
