extends GutTest
## el-manglar with exactly 1 player, offline, through the game shell (island-generation "Mangrove
## ground", "Mangrove maze contents"; escape-routes "The skiff"; journey "The island 3 fork"): on a
## journey whose second stop is the mangrove key, the lone player lands on its lee beach; walks the
## roots at half speed, hidden, under a canopy that shades but keeps no rain off, and the hammock at
## full speed; can light no fire in the roots but can on the hammock and the beach; and finds the
## skiff's parts laid round the key, bails the skiff alone, nails, caulks and fuels it, and sails it
## to the next island. On the shipped journey the coast cay's post turns to the roots and lands the
## lone player on island 3, where the second act opens.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"mangrove_maze"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
const WALK_S: float = 0.5
var settings_path: String = UserTmp.path("test_el_manglar_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(_manglar_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The sandbar, the mangrove key, then a reef: a line, so one crossing reaches the mangrove.
static func _manglar_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# A solo shell on the mangrove key, creatures off. Null when the travel did not land there.
func _in_the_roots() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


# A cell of `kind` with `run` more cells of it to its east, and its row's neighbours the same kind
# (room to walk a straight line); (-1, -1) when the island has none.
func _stretch(built: IslandLayout, kind: int, run: int) -> Vector2i:
	for y: int in range(1, built.size.y - 1):
		for x: int in range(0, built.size.x - run):
			var fits: bool = true
			for k: int in run + 1:
				for dy: int in [-1, 0, 1]:
					if built.terrain.terrain_at(Vector2i(x + k, y + dy)) != kind:
						fits = false
			if fits:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


# Tiles walked east from the middle of `cell` in WALK_S of walking.
func _walk_east(body: PlayerBody, cell: Vector2i) -> float:
	body.global_position = IslandLayout.cell_center(cell)
	body.meters.energy = 100.0
	var start: Vector2 = body.global_position
	for i: int in roundi(WALK_S / FRAME_S):
		body.intent = MoveIntent.create(Vector2.RIGHT, false, false, false)
		body.advance(FRAME_S)
	body.intent = MoveIntent.new()
	return (body.global_position.x - start.x) / PlayerBody.TILE_SIZE


func test_a_lone_player_lands_on_the_lee_beach_by_the_roots() -> void:
	var shell: GameShell = await _in_the_roots()
	assert_not_null(shell, "the lone player lands on the mangrove key")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	var here: int = built.terrain.terrain_at(CreatureNav.cell_of(body.global_position))
	assert_eq(here, T.BEACH, "ashore on the sand, not in the roots")
	for id: StringName in [&"cangrejal", &"hamaca_dura", &"lancha_turistica"]:
		assert_true(built.poi_cells.has(id), "%s stands" % id)
	assert_true(built.route_starts.has(&"esquife"), "the skiff lies in a channel")


func test_the_roots_halve_the_walk_and_hide_the_player() -> void:
	var shell: GameShell = await _in_the_roots()
	assert_not_null(shell)
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	var roots: Vector2i = _stretch(built, T.MANGROVE, 4)
	var hammock: Vector2i = _stretch(built, T.HAMMOCK, 3)
	assert_ne(roots, Vector2i(-1, -1), "room to walk in the roots")
	assert_ne(hammock, Vector2i(-1, -1), "and on the hammock")
	if roots.x < 0 or hammock.x < 0:
		return
	var in_roots: float = _walk_east(body, roots)
	assert_almost_eq(in_roots, MovementModel.WALK_SPEED * MovementModel.MANGROVE_SPEED_FACTOR * WALK_S, 0.1, "2 tiles a second through the roots")
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "standing in the roots, hidden")
	var on_hammock: float = _walk_east(body, hammock)
	assert_almost_eq(on_hammock, MovementModel.WALK_SPEED * WALK_S, 0.1, "4 a second on the hammock's dry ground")
	assert_eq(body.stealth_state, MovementStep.Stealth.VISIBLE, "and seen there")


func test_the_canopy_shades_but_keeps_no_rain_off() -> void:
	var shell: GameShell = await _in_the_roots()
	assert_not_null(shell)
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	var roots: Vector2i = _stretch(built, T.MANGROVE, 1)
	body.global_position = IslandLayout.cell_center(roots)
	var under: MeterContext = body._meter_context()
	assert_true(under.shaded, "the canopy is shade")
	assert_true(under.open_to_rain, "but the rain comes through")
	assert_false(shell.session.terrain.is_roofed(roots), "it is no roof")
	# Midday, clear: heat falls at the shade rate in the roots (60 to 30 in 40 s), as under a roof.
	under.phase = DataEnums.DayPhase.DAY
	under.midday = true
	var tuning: SurvivalTuning = body.meters.tuning
	assert_almost_eq(SurvivalRules.next_heat(60.0, under, tuning, 40.0), 60.0 - tuning.heat_fall_per_s * 40.0, 0.001)
	assert_almost_eq(tuning.heat_fall_per_s * 40.0, 30.0, 0.001, "the shipped shade rate")
	# A squall's rain still soaks a player in the roots, as in the open.
	under.raining = true
	var soak: SoakTuning = SoakTuning.standard()
	assert_eq(soak.rate(under), soak.rain_per_s, "rain soaks through the canopy")
	var hammock: Vector2i = _stretch(built, T.HAMMOCK, 1)
	body.global_position = IslandLayout.cell_center(hammock)
	var open: MeterContext = body._meter_context()
	assert_false(open.shaded, "the hammock stands in the sun")
	open.phase = DataEnums.DayPhase.DAY
	open.midday = true
	assert_gt(SurvivalRules.next_heat(60.0, open, tuning, 40.0), 60.0, "where midday heat climbs")


func test_no_fire_in_the_roots_but_on_the_hammock_and_the_sand() -> void:
	var shell: GameShell = await _in_the_roots()
	assert_not_null(shell)
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var terrain: TerrainQuery = shell.session.terrain
	var roots: Vector2i = _stretch(built, T.MANGROVE, 1)
	var hammock: Vector2i = _stretch(built, T.HAMMOCK, 1)
	var sand: Vector2i = _stretch(built, T.BEACH, 1)
	var none: Array[Vector2] = []
	for id: StringName in [&"small_fire", &"destilador", &"rain_catcher_kit", &"tendedero", &"jaba_abierta"]:
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		assert_false(SitePlacer.ground_fits(roots, recipe, terrain, none), "no %s in the wet roots" % id)
		assert_true(SitePlacer.ground_fits(hammock, recipe, terrain, none), "%s on the hammock, the dry campsite" % id)
		assert_true(SitePlacer.ground_fits(sand, recipe, terrain, none), "%s on the beach" % id)
	var fire := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var far := Vector2i(-9, -9)
	assert_eq(SitePlacer.free_cell(IslandLayout.cell_center(roots + Vector2i(2, 0)), far, fire, terrain, none), [] as Array[Vector2i], "a bench places no fire site in the roots")
	assert_eq(SitePlacer.free_cell(IslandLayout.cell_center(hammock), far, fire, terrain, none), [hammock] as Array[Vector2i], "and does on the hammock")


func test_solo_mends_the_skiff_and_sails_it_to_the_next_island() -> void:
	var shell: GameShell = await _in_the_roots()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var parts: Dictionary[StringName, int] = {}
	for item: Node in shell.session.pickups.get_children():
		var find := item as WorldItem
		if find == null or not [&"nails", &"resin", &"bidon"].has(find.item_id):
			continue
		parts[find.item_id] = parts.get(find.item_id, 0) + find.count
		body.global_position = find.global_position
		find.interactable.interacted.emit(body)
	assert_eq(parts, {&"bidon": 1, &"nails": 6, &"resin": 2} as Dictionary[StringName, int], "the key lays the skiff's parts")
	await wait_process_frames(1)
	assert_eq(body.inventory.count_id(&"nails"), 6, "picked up alone")
	assert_eq(body.inventory.count_id(&"resin"), 2)
	assert_eq(body.inventory.count_id(&"bidon"), 1)
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var skiff := trip.sightings.get(&"esquife") as RouteSighting
	assert_not_null(skiff, "the skiff lies in its channel")
	if skiff == null:
		return
	var cell := CreatureNav.cell_of(skiff.global_position)
	assert_eq(shell.island.built.terrain.terrain_at(cell), T.SHALLOWS, "on the channel's water")
	var start: Vector2i = shell.island.built.route_starts[&"esquife"]
	assert_eq(absi(cell.x - start.x) + absi(cell.y - start.y), 1, "beside where it lies drawn")
	body.global_position = skiff.global_position
	trip.discover_check()
	assert_true(trip.is_discovered(&"esquife"))
	assert_eq(skiff.stage(), RouteSighting.Stage.FREE, "full of water")
	assert_eq(skiff.hold_time_for(body), 10.0, "bailing is a long hold")
	var words := HudText.load_default()
	assert_eq(" ".join(InteractPrompt.head_parts(skiff, body, "E", words, "es")), "[E] Achicar el esquife")
	skiff.use(body)
	assert_eq(skiff.stage(), RouteSighting.Stage.FEED, "bailed by one player alone")
	assert_eq(" ".join(InteractPrompt.head_parts(skiff, body, "E", words, "es")), "[E] Clavarle una tabla al esquife")
	assert_eq(" ".join(InteractPrompt.head_parts(skiff, body, "E", words, "en")), "[E] Nail a plank on the skiff")
	for i: int in 6:
		skiff.use(body)
	assert_eq(body.inventory.count_id(&"nails"), 0)
	assert_eq(" ".join(InteractPrompt.head_parts(skiff, body, "E", words, "es")), "[E] Calafatear el esquife")
	for i: int in 2:
		skiff.use(body)
	assert_eq(" ".join(InteractPrompt.head_parts(skiff, body, "E", words, "es")), "[E] Ponerle remo o combustible al esquife")
	skiff.use(body)
	assert_eq(body.inventory.count_id(&"bidon"), 0, "the fuel drum for its little motor")
	assert_eq(skiff.stage(), RouteSighting.Stage.RIDE)
	assert_eq(" ".join(InteractPrompt.head_parts(skiff, body, "E", words, "es")), "[E] Zarpar en el esquife")
	skiff.use(body)
	assert_true(trip.has_left(1), "gone in the skiff")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"esquife")
	assert_eq(crossing.integrity.value, 160.0, "a smaller boat than the launch")
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone sailor lands")
	assert_eq(shell.island.layout.id, &"reef_traps_3")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# The shipped journey: the coast cay's post turned to the mangrove lands a lone player on island 3,
# mile 20, where the row names the second act.
func test_a_lone_player_turns_the_coast_cays_post_into_the_roots() -> void:
	Journey.use(null)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), &"coast_cay", "the sandbar is no fork")
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_index() == 2 and is_instance_valid(shell.island) and shell.island.layout.id == &"coast_cay_2", LAND_S)
	assert_eq(shell.travel.history.current_id(), &"coast_cay")
	var offers: Array[StringName] = shell.travel.next_offers()
	assert_eq(offers, Journey.offers(3, RUN_SEED), "dealt from the run seed")
	assert_true(offers.has(&"reef_traps") and offers.has(CHAIN), "island 3 offers the reef and the roots")
	var post: RumboPost = RumboKeeper.of(shell.session).post()
	assert_not_null(post, "the coast cay's post stands")
	if post == null:
		return
	if shell.travel.heading_for(3) != CHAIN:
		post.use(body)
	assert_eq(shell.travel.heading_for(3), CHAIN, "one turn of the post heads for the roots")
	assert_eq(post.heading, CHAIN)
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_3" % CHAIN), LAND_S)
	assert_eq(shell.travel.history.current_id(), CHAIN, "the lone player lands on the mangrove key")
	assert_eq(shell.travel.history.current_index(), 3)
	assert_eq(shell.island.layout.id, StringName("%s_3" % CHAIN))
	assert_eq(Journey.mile_at(3), 20, "mile 20 whichever cay")
	shell.hud.refresh()
	assert_eq(shell.hud.journey_row.words(), "Los cayos", "the second act opens on the roots")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
