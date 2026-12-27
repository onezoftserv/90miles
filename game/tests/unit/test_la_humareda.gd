extends GutTest
## la-humareda (island-generation "Someone else's signal fire"; guardacostas-stealth "The guard busy at
## someone else's fire"; content-data "The signal fire's data", "A set piece's place filters"). Its data
## and lines; its fit read by the island's own family (the drawn coast cay holds it, the lighthouse and
## the storm key do not); one stay in five on dice of its own, never at run seed 0 or before island 2;
## once a run; the far point on the drawn coast cay and a reef; the compass point of its line. Then, with
## exactly 1 player, offline, on the real sandbar with its patrol boat (the keeper made by hand there):
## the fire lit at its moment on the far point, waiting while nobody is on the island; the draw that
## brings an away boat to its horizon; put out before any dock, the line that it went unseen and no
## draw; a dock for its smoke opens the window (a launch far from it seen by no boat, one near it seen),
## and the squad back aboard closes it; a dock for anything else opens nothing. The shell and co-op
## cases are in test_la_humareda_solo.gd and test_la_humareda_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const PIECE: StringName = &"others_fire"
const FLAG: StringName = &"set_piece:others_fire:lit"
const F := DataEnums.ChainFamily
const ROLL_SEEDS: int = 2000
const RUN_SEED: int = 7
const TILE: float = 16.0
## Two in the afternoon, by day (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0
const LINES: Array[StringName] = [&"humareda_lit_n", &"humareda_lit_s", &"humareda_lit_e", &"humareda_lit_w", &"humareda_busy", &"humareda_lit_busy", &"humareda_watching", &"humareda_unseen"]

var catalog: ContentCatalog
var piece: SetPieceData
var tuning: HumaredaTuning
var words: HudText = HudText.load_default()
var settings_path: String = UserTmp.path("test_la_humareda_settings.cfg")
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var spawner: CreatureSpawner
var boat: Creature
var brain: PatrolRoute


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DAY_S)
	piece = catalog.get_entry(&"set_pieces", PIECE) as SetPieceData
	tuning = HumaredaTuning.standard()


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the sandbar at 14:00 with its creatures (one patrol boat), the lone player's input and
# frames off, the weather's rolls off.
func _on_the_sandbar() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	await wait_physics_frames(3)
	me.set_physics_process(false)
	spawner = session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	boat = spawner.creatures(&"patrol_boat")[0]
	brain = boat.brain as PatrolRoute


# The signal fire's keeper made by hand on the shell's sandbar as island 2, its frames off (the test
# steps it), its moment now.
func _keeper() -> Humareda:
	var keeper := Humareda.new()
	keeper.name = Humareda.NAME
	session.add_child(keeper)
	keeper.setup(session, shell.island.built.size, shell.island.built.raft_site, 2, RUN_SEED)
	keeper.set_physics_process(false)
	keeper.light_in_s = 0.0
	return keeper


# Every cell the fire may stand on in `built`, from `anchors`: (cell, distance to the nearest anchor).
static func _candidates(built: IslandLayout, sea_tiles: float, anchors: Array[Vector2]) -> Array[Array]:
	var found: Array[Array] = []
	var triggers := PatrolTriggers.build(built.terrain, built.size, PatrolData.new())
	var recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var to_sea: float = triggers.distance_at(cell)
			if to_sea <= 0.0 or to_sea > sea_tiles + 0.001 or built.terrain.is_roofed(cell):
				continue
			if not SitePlacer.ground_fits(cell, recipe, built.terrain, [] as Array[Vector2]):
				continue
			var nearest: float = INF
			for anchor: Vector2 in anchors:
				nearest = minf(nearest, IslandLayout.cell_center(cell).distance_to(anchor))
			found.append([cell, nearest])
	return found


# --- data ----------------------------------------------------------------------------------------

func test_the_pieces_data_loads() -> void:
	assert_not_null(piece, "the set piece is content")
	if piece == null:
		return
	assert_eq(piece.chain_families, [F.SANDBAR, F.COAST, F.MANGROVE, F.REEF, F.ROCK] as Array[DataEnums.ChainFamily])
	assert_true(piece.chain_ids.is_empty(), "no chain ids")
	assert_true(piece.distance_bands.is_empty(), "no bands")
	assert_eq(piece.min_island, 2)
	assert_almost_eq(piece.chance, 0.2, 0.0001)
	assert_true(piece.once_per_run, "once a run")
	assert_eq(piece.placement, DataEnums.Placement.POINT)
	assert_eq(piece.context, DataEnums.SceneContext.ISLAND)
	assert_true(piece.spawns.is_empty() and piece.contents.is_empty() and piece.choices.is_empty(), "nothing it brings or lays, no choices")
	assert_eq(piece.animo_aura_id, &"")
	for text: String in [piece.name_es, piece.name_en, piece.description_es, piece.description_en]:
		assert_false(text.strip_edges().is_empty(), "named and described in both languages")


func test_the_tunings_data_loads() -> void:
	assert_eq(tuning.piece_id, PIECE)
	assert_eq(tuning.flag, FLAG)
	assert_eq(tuning.light_after_s, Vector2(30.0, 90.0))
	assert_eq(tuning.draw_after_s, 45.0)
	assert_eq(tuning.burn_s, 420.0)
	assert_eq(tuning.sea_tiles, 2.0)
	assert_eq(tuning.unseen_beyond_tiles, 12.0)
	assert_same(Humareda.piece_of(tuning), piece, "the tuning names the piece")
	assert_eq(LaunchSight.HUMAREDA_NAME, Humareda.NAME, "the launch watch reads the keeper by its name")
	assert_eq(SetPieceSites.flag_of(PIECE, &"lit"), FLAG, "a set piece's flag")


func test_its_lines_are_in_the_hud_text() -> void:
	for key: StringName in LINES:
		assert_false(words.line(key, "es").strip_edges().is_empty(), "%s in Spanish" % key)
		assert_false(words.line(key, "en").strip_edges().is_empty(), "%s in English" % key)
	assert_string_contains(words.line(&"humareda_lit_n", "es"), "norte")
	assert_string_contains(words.line(&"humareda_lit_s", "es"), "sur")
	assert_string_contains(words.line(&"humareda_lit_e", "es"), "este")
	assert_string_contains(words.line(&"humareda_lit_w", "es"), "oeste")
	assert_string_contains(words.line(&"humareda_lit_w", "en"), "west")


# --- where and how often -------------------------------------------------------------------------

func test_it_fits_by_the_islands_own_family() -> void:
	for family: DataEnums.ChainFamily in [F.SANDBAR, F.COAST, F.MANGROVE, F.REEF, F.ROCK]:
		assert_true(SetPieceSites.fits_family(piece, family), "fits family %d" % family)
	for family: DataEnums.ChainFamily in [F.LIGHTHOUSE, F.STORM, F.SHIPWRECK, F.FINAL]:
		assert_false(SetPieceSites.fits_family(piece, family), "not family %d: no squad to draw" % family)
	assert_eq(COAST_CAY.chain_family, F.COAST, "the drawn coast cay has its family")
	assert_true(SetPieceSites.fits_family(piece, COAST_CAY.chain_family), "so it holds the piece")
	assert_false(SetPieceSites.fits(piece, null), "the chain reading is unchanged: a drawn island fits no filtered piece")
	var open := SetPieceData.new()
	assert_true(SetPieceSites.fits_family(open, F.STORM), "an empty list fits any family")
	assert_false(SetPieceSites.fits_family(null, F.COAST))


func test_one_stay_in_five_never_at_seed_0_nor_on_island_1() -> void:
	SetPieceSites.unpin_all()
	var held: int = 0
	for run_seed: int in range(1, ROLL_SEEDS + 1):
		if Humareda.stands(piece, F.REEF, run_seed, 3):
			held += 1
		assert_false(SetPieceSites.rolled(piece, run_seed, 1), "never on island 1 (seed %d)" % run_seed)
	var share: float = float(held) / float(ROLL_SEEDS)
	assert_between(share, 0.17, 0.23, "about one stay in five (%.3f)" % share)
	assert_false(Humareda.stands(piece, F.REEF, 0, 3), "never at run seed 0")
	assert_false(Humareda.stands(piece, F.LIGHTHOUSE, 1, 3) and not SetPieceSites.fits_family(piece, F.LIGHTHOUSE), "the family first")


func test_it_is_furnished_where_it_stands_and_never_lit_twice_a_run() -> void:
	await _on_the_sandbar()
	var size: Vector2i = shell.island.built.size
	var site: Vector2i = shell.island.built.raft_site
	SetPieceSites.pin(PIECE, false)
	assert_null(Humareda.furnish(session, F.COAST, size, site, 2), "its roll does not hold")
	SetPieceSites.pin(PIECE, true)
	assert_null(Humareda.furnish(session, F.LIGHTHOUSE, size, site, 4), "not on the lighthouse")
	assert_null(Humareda.furnish(session, F.STORM, size, site, 5), "nor the storm key")
	var keeper := Humareda.furnish(session, F.COAST, size, site, 2)
	assert_not_null(keeper, "it stands on the coast cay")
	if keeper == null:
		return
	assert_same(Humareda.of(session), keeper, "a session child by its name")
	assert_between(keeper.light_in_s, 30.0, 90.0, "its moment within its window")
	assert_eq(keeper.light_in_s, Humareda.light_after(tuning, RUN_SEED, 2), "on its own dice")
	assert_false(keeper.was_lit())
	keeper.free()
	# Lit on an earlier island: the keeper still stands on every peer (a joiner's flags may come after
	# its island is built), and the host lights nothing at the moment.
	session.run_record.set_flag(FLAG)
	var later := Humareda.furnish(session, F.REEF, size, site, 3)
	assert_not_null(later, "the keeper stands whatever the flag")
	if later == null:
		return
	later.set_physics_process(false)
	var fires_before: int = _fires()
	later.step(later.light_in_s + 1.0)
	assert_true(later.done, "its moment came")
	assert_false(later.was_lit(), "lit this run: never again")
	assert_null(later.fire, "no fire")
	assert_true(later.said.is_empty(), "no line")
	assert_eq(_fires(), fires_before, "no fire on the island")
	later.free()


func test_the_compass_point_of_its_line() -> void:
	assert_eq(Humareda.lit_line(Vector2(5.0, -30.0) * TILE), &"humareda_lit_n", "30 north, 5 east: north")
	assert_eq(Humareda.lit_line(Vector2(-3.0, 20.0) * TILE), &"humareda_lit_s")
	assert_eq(Humareda.lit_line(Vector2(40.0, 10.0) * TILE), &"humareda_lit_e")
	assert_eq(Humareda.lit_line(Vector2(-40.0, -39.0) * TILE), &"humareda_lit_w")
	assert_eq(Humareda.lit_line(Vector2(10.0, 10.0) * TILE), &"humareda_lit_e", "a tie reads east or west")


func test_the_far_point_on_the_drawn_coast_cay_and_a_reef() -> void:
	var islands: Array[IslandLayout] = [IslandLayout.build(COAST_CAY)]
	ChainVariants.pin(&"reef_traps", &"")
	var reef: GeneratedIsland = IslandGenerator.generate(3, 3, catalog.get_entry(&"chains", &"reef_traps") as ChainData, catalog)
	islands.append(reef.built)
	var recipe := catalog.get_entry(&"recipes", &"fire") as RecipeData
	var labels: Array[String] = ["the coast cay", "a reef"]
	for i: int in islands.size():
		var built: IslandLayout = islands[i]
		var label: String = labels[i]
		var anchors: Array[Vector2] = [IslandLayout.cell_center(built.raft_site), IslandLayout.cell_center(built.raft_site) + Vector2(3.0, 0.0) * TILE]
		var triggers := PatrolTriggers.build(built.terrain, built.size, PatrolData.new())
		var cell: Vector2i = Humareda.far_point(built.terrain, built.size, triggers, recipe, [] as Array[Vector2], anchors, tuning.sea_tiles)
		assert_ne(cell, Humareda.NO_CELL, "%s: a far point" % label)
		if cell == Humareda.NO_CELL:
			continue
		assert_between(triggers.distance_at(cell), 0.5, tuning.sea_tiles + 0.001, "on land within 2 tiles of the open sea")
		assert_false(built.terrain.is_roofed(cell), "under no roof")
		assert_true(SitePlacer.ground_fits(cell, recipe, built.terrain, [] as Array[Vector2]), "where a fire may stand")
		var chosen: float = INF
		for anchor: Vector2 in anchors:
			chosen = minf(chosen, IslandLayout.cell_center(cell).distance_to(anchor))
		var farther: int = 0
		for entry: Array in _candidates(built, tuning.sea_tiles, anchors):
			if float(entry[1]) > chosen + 0.001:
				farther += 1
		assert_eq(farther, 0, "%s: no candidate lies farther from the raft and the players" % label)
		assert_gt(chosen, 20.0 * TILE, "%s: far from the raft site" % label)


func test_nothing_of_the_island_moves_when_it_stands() -> void:
	# It is furnished after the build and lit later: the island is generated the same either way.
	ChainVariants.pin(&"reef_traps", &"")
	for seed_value: int in range(1, 4):
		SetPieceSites.pin(PIECE, false)
		var off: GeneratedIsland = IslandGenerator.generate(seed_value, 3, catalog.get_entry(&"chains", &"reef_traps") as ChainData, catalog)
		SetPieceSites.pin(PIECE, true)
		var on: GeneratedIsland = IslandGenerator.generate(seed_value, 3, catalog.get_entry(&"chains", &"reef_traps") as ChainData, catalog)
		assert_eq(on.island_hash, off.island_hash, "seed %d: the same island" % seed_value)
		assert_eq(on.layout.rows, off.layout.rows, "seed %d: the same text" % seed_value)


# --- the fire, with 1 player on the real sandbar --------------------------------------------------

func test_solo_it_is_lit_at_its_moment_on_the_far_point() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	keeper.light_in_s = 1.0
	keeper.step(0.5)
	assert_false(keeper.was_lit(), "not before its moment")
	keeper.step(0.6)
	assert_true(keeper.was_lit(), "lit at its moment")
	assert_not_null(keeper.fire, "the host's fire")
	if keeper.fire == null:
		return
	assert_true(keeper.fire.lit, "burning")
	assert_true(keeper.fire.is_in_group(PlayerBody.FIRE_GROUP), "one of the lit fires: smoke to the patrol")
	assert_eq(keeper.fire.burn_left_s, 420.0, "it burns 420 s")
	assert_eq(keeper.fire.position, keeper.fire_px, "where the keeper says")
	assert_true(session.run_record.has_flag(FLAG), "the run flag")
	var triggers := PatrolTriggers.build(session.terrain, shell.island.built.size, PatrolData.new())
	var cell := Vector2i(floori(keeper.fire_px.x / TILE), floori(keeper.fire_px.y / TILE))
	assert_lt(triggers.distance_at(cell), tuning.sea_tiles + 0.001, "by the open sea")
	assert_gt(keeper.fire_px.distance_to(me.position), 12.0 * TILE, "away from the lone player")
	assert_eq(keeper.said, [Humareda.lit_line(keeper.fire_px - me.position)] as Array[StringName], "the player reads where the smoke rose")
	assert_eq(keeper.sent_count, 0, "solo: nothing sent")


func test_solo_its_moment_waits_while_nobody_is_on_the_island() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	me.left_island = true
	keeper.step(1.0)
	assert_false(keeper.was_lit(), "the party gone: not lit")
	assert_false(session.run_record.has_flag(FLAG), "and no flag")
	me.left_island = false
	keeper.step(0.1)
	assert_true(keeper.was_lit(), "lit once somebody is back on the island")


func test_solo_its_moment_waits_out_a_squall() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	session.climate.weather_id = &"squall"
	assert_true(keeper.weather_douses(), "a squall puts fires out")
	keeper.step(1.0)
	assert_false(keeper.was_lit(), "nobody lights it in the squall")
	assert_false(keeper.done, "its moment waits")
	session.climate.weather_id = &"calm"
	assert_false(keeper.weather_douses())
	keeper.step(0.1)
	assert_true(keeper.was_lit(), "lit once the squall has passed")


func test_solo_the_draw_brings_an_away_boat_to_its_horizon() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	keeper.step(0.1)
	assert_true(keeper.was_lit())
	# The boat away and staying away: its clock deep in its away stretch, its own frames off.
	boat.set_physics_process(false)
	brain.enter(PatrolRoute.State.AWAY)
	brain.set_clock(150.0)
	keeper.step(tuning.draw_after_s - 1.0)
	assert_eq(keeper.hurried, 0, "not before 45 s")
	keeper.step(1.0)
	assert_eq(keeper.hurried, 1, "the away boat is brought sooner")
	assert_eq(brain.clock_s, 0.0, "to the start of its approach")
	assert_true(keeper.drawn)
	keeper.step(1.0)
	assert_eq(keeper.hurried, 1, "once")


func test_solo_put_out_before_any_dock_it_went_unseen() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	keeper.step(0.1)
	keeper.fire.interactable.use(me)
	assert_false(keeper.fire.lit, "put out with the fire's own hold")
	keeper.step(0.1)
	assert_true(keeper.went_unseen, "out before any boat docked for it")
	assert_true(keeper.said.has(Humareda.UNSEEN_LINE), "the line that it went unseen")
	keeper.step(tuning.draw_after_s)
	assert_eq(keeper.hurried, 0, "a fire that is out brings nobody")
	assert_false(keeper.busy)
	keeper.step(1.0)
	assert_eq(keeper.said.count(Humareda.UNSEEN_LINE), 1, "once")


func test_solo_a_dock_for_its_smoke_opens_the_window_and_the_squad_back_closes_it() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	keeper.step(0.1)
	var fire_at: Vector2 = keeper.fire.global_position
	var away_px: Vector2 = me.global_position
	assert_gt(away_px.distance_to(keeper.fire.global_position), 12.0 * TILE, "the player far from the fire")
	assert_same(LaunchSight.seen_in(session, away_px), boat, "by day the boat sees every launch")
	# The boat raises its smoke alert on the fire: it docks and lands its squad.
	boat.set_physics_process(false)
	brain._raise(&"smoke", keeper.fire.global_position, null)
	assert_true(brain.squad_ashore(), "docked, the dinghy rowing in")
	assert_eq(brain.dock_cause(), &"smoke")
	assert_eq(brain.dock_point_px(), keeper.fire.global_position, "for the fire")
	keeper.step(0.1)
	assert_true(keeper.busy, "the guard is busy with the fire")
	assert_true(keeper.said.has(Humareda.BUSY_LINE), "the player reads it")
	assert_null(LaunchSight.seen_in(session, away_px), "a launch far from it is seen by no boat")
	assert_true(LaunchSight.busy_elsewhere(session, away_px))
	var near_px: Vector2 = fire_at + Vector2(5.0, 0.0) * TILE
	assert_same(LaunchSight.seen_in(session, near_px), boat, "one within 12 tiles is seen")
	assert_false(LaunchSight.waits_for_dark(session, away_px), "the objective and the stay clock read it too")
	keeper.fire.put_out()
	keeper.step(0.1)
	assert_true(keeper.busy, "docked, it holds whatever the fire")
	assert_false(keeper.went_unseen, "it was seen")
	# The squad back aboard.
	brain._squad_gone()
	keeper.step(0.1)
	assert_true(keeper.busy, "back aboard, but not yet watching")
	keeper.step(keeper.tuning.back_after_s)
	assert_false(keeper.busy, "the window closes once the dinghy has been aboard a while")
	assert_true(keeper.said.has(Humareda.WATCHING_LINE), "the player reads the guard watches the sea again")
	assert_same(LaunchSight.seen_in(session, away_px), boat, "seen again")


func test_solo_a_dock_for_anything_else_opens_nothing() -> void:
	await _on_the_sandbar()
	var keeper := _keeper()
	keeper.step(0.1)
	var away_px: Vector2 = me.global_position
	boat.set_physics_process(false)
	brain._raise(&"launch", away_px, me)
	assert_true(brain.squad_ashore(), "docked for a seen launch")
	keeper.step(0.1)
	assert_false(keeper.busy, "a squad out for another cause opens no window")
	assert_same(LaunchSight.seen_in(session, away_px), boat, "the launch is seen")
	brain._squad_gone()
	brain._raise(&"smoke", away_px + Vector2(1.0, 0.0) * TILE, null)
	keeper.step(0.1)
	assert_false(keeper.busy, "nor one out for another fire's smoke")


# The lit fires of the session's island.
func _fires() -> int:
	var count: int = 0
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		if session.is_ancestor_of(node) and not node.is_queued_for_deletion():
			count += 1
	return count
