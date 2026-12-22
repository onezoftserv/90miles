extends GutTest
## el-casco-por-dentro with exactly 1 player, offline, through the game shell on a journey whose second
## stop is the shipwreck reef (player-movement "Bulkheads stop a step", "Rotten deck plates";
## art-pass "The ship drawn"): the ship is drawn from her plan with a rotten plate wherever the
## ground has one, and the warning hangs by the passage; the lone player walks in at the bow and no
## wall lets them through; walking across the passage's three rotten plates drops them into the hold,
## with a cut, ten health gone and one line that says how to cross; crouched, or on a straight run,
## they cross whole; the hole stays drawn and open for the stay, and they wade out of it.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const T := DataEnums.Terrain
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_el_casco_por_dentro_solo_settings.cfg")
var plan: HullPlanData = load("res://resources/hull_carguero.tres") as HullPlanData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO_SOLO._carguero_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _aboard() -> GameShell:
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
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


func _origin(shell: GameShell) -> Vector2i:
	return plan.origin_from(shell.island.built.poi_cells[HULL])


# The body steps `seconds` with one intent, the deck's keeper with it (a hand-stepped body takes no
# physics frame).
func _go(shell: GameShell, direction: Vector2, seconds: float, run: bool = false, crouch: bool = false) -> void:
	var body := shell.session.body(1)
	var keeper := DeckKeeper.of(shell.session)
	for i: int in roundi(seconds / FRAME_S):
		body.meters.energy = 100.0
		body.intent = MoveIntent.create(direction, run, crouch, false)
		body.advance(FRAME_S)
		keeper.advance(FRAME_S)
	body.intent = MoveIntent.new()


func test_the_ship_is_drawn_from_her_plan() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell, "the lone player lands on the reef")
	if shell == null:
		return
	var look := shell.island.get_node_or_null(NodePath(SandbarIsland.SHELTER_NAME)) as HullLook
	assert_not_null(look, "the ship is drawn")
	if look == null:
		return
	assert_same(look.plan, plan)
	assert_eq(look.origin_cell(), _origin(shell), "on the cells the generator stamped")
	assert_same(look.deck, DeckKeeper.of(shell.session), "it reads the deck's keeper")
	var rotten: int = 0
	for cell: Vector2i in shell.island.terrain.cells:
		if shell.island.terrain.cells[cell] == T.ROTTEN_DECK:
			rotten += 1
			assert_between(look.plates.get(cell - look.origin_cell(), -1), 0, HullLook.WHOLE_FRAMES - 1, "a rotten plate is drawn at %s" % cell)
	assert_gte(rotten, 6, "the passage at least")
	assert_eq(look.plates.size(), rotten, "and none where the deck is sound")
	# The drawing follows the plan's walls: a wall cell's middle is painted, an open cell's is not.
	var sheet: Image = look.wall_sheet.get_image()
	assert_eq(sheet.get_size(), plan.size() * HullLook.TILE + Vector2i(0, look.lip))
	assert_eq(Vector2i(look.floor_sheet.get_size()), plan.size() * HullLook.TILE)
	for y: int in plan.size().y:
		for x: int in plan.size().x:
			var painted: bool = sheet.get_pixel(x * HullLook.TILE + 8, look.lip + y * HullLook.TILE + 6).a > 0.0
			assert_eq(painted, plan.rows[y][x] == HullPlanData.WALL, "the wall sheet at %d,%d" % [x, y])


func test_the_warning_hangs_by_the_passage() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var sign := shell.session.get_node_or_null(^"Sign0") as IslandSign
	assert_not_null(sign, "one sign aboard")
	if sign == null:
		return
	assert_eq(Vector2i((sign.position / IslandLayout.TILE).floor()), _origin(shell) + plan.spot(&"aviso"))
	assert_eq(sign.look, &"pintada")
	assert_true(StructureArtData.standard().sign_looks.has(sign.look), "its look is drawn")
	assert_string_contains(sign.line("es"), "EN CUATRO PATAS")
	assert_string_contains(sign.line("en"), "ALL FOURS")
	var look := shell.island.get_node_or_null(NodePath(SandbarIsland.SHELTER_NAME)) as HullLook
	assert_true(DrawOrder.drawn_after(sign, look.strips[plan.spot(&"aviso").y]), "over the wall it hangs on")
	var body := shell.session.body(1)
	body.global_position = IslandLayout.cell_center(_origin(shell) + plan.spot(&"aviso") + Vector2i(0, 1))
	assert_true(DrawOrder.drawn_after(body, look.strips[plan.spot(&"aviso").y]), "whoever reads it stands in front of the wall")
	body.global_position = IslandLayout.cell_center(_origin(shell) + Vector2i(11, 5))
	assert_true(DrawOrder.drawn_after(look.strips[6], body), "a wall covers the feet of whoever stands behind it")


func test_the_bow_lets_in_and_the_walls_do_not_let_through() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var origin: Vector2i = _origin(shell)
	body.global_position = IslandLayout.cell_center(origin + Vector2i(-1, 4))
	_go(shell, Vector2.RIGHT, 2.0)
	assert_gte(body.cell().x, origin.x + 7, "in at the bow and up the passage")
	# From the galley's corner, against each of its walls in turn.
	body.global_position = IslandLayout.cell_center(origin + Vector2i(7, 1))
	for push: Vector2 in [Vector2.UP, Vector2.LEFT, Vector2(-1, -1).normalized()]:
		_go(shell, push, 1.0, true)
		assert_eq(body.cell(), origin + Vector2i(7, 1), "pushed %s, still in the galley" % push)
	# Along the wall: a slanted push slides to the far corner.
	_go(shell, Vector2(1, -1).normalized(), 2.0)
	assert_eq(body.cell(), origin + Vector2i(10, 1), "slid along the wall")


func test_walking_over_the_rotten_plates_drops_them_in_the_hold() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var origin: Vector2i = _origin(shell)
	var keeper := DeckKeeper.of(shell.session)
	body.meters.set_status(DataEnums.Status.BLEEDING, false)
	var health: float = body.meters.health
	body.global_position = IslandLayout.cell_center(origin + Vector2i(10, 4))
	_go(shell, Vector2.RIGHT, 1.0)
	assert_eq(keeper.falls_of(1), 1, "the plate gave once")
	assert_eq(keeper.broken.size(), 1)
	if keeper.broken.is_empty():
		return
	var hole: Vector2i = keeper.broken.keys()[0]
	assert_eq(hole, origin + Vector2i(13, 4), "the third of the three")
	assert_almost_eq(body.meters.health, health - keeper.tuning.fall_health, 0.5, "ten health gone")
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "and a cut that bleeds")
	assert_eq(shell.island.terrain.terrain_at(hole), keeper.tuning.hole_terrain, "a hole anyone wades")
	assert_eq(keeper.sent_count, 0, "nothing is sent alone")
	shell.hud.refresh()
	assert_eq(shell.hud.notice.shown_text(), HudText.load_default().line(&"deck_fall", "es"), "one line says how to cross")
	var look := shell.island.get_node_or_null(NodePath(SandbarIsland.SHELTER_NAME)) as HullLook
	look.step(0.0)
	assert_eq(look.plates[hole - origin], HullLook.HOLE_FRAME, "the hole is drawn")
	# Out of the hole on the far side, on their own.
	_go(shell, Vector2.RIGHT, 2.0)
	assert_gt(body.cell().x, hole.x, "they wade out of it")


func test_crouched_or_running_they_cross_whole() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var origin: Vector2i = _origin(shell)
	var keeper := DeckKeeper.of(shell.session)
	body.global_position = IslandLayout.cell_center(origin + Vector2i(10, 4))
	_go(shell, Vector2.RIGHT, 4.0, false, true)
	assert_gte(body.cell().x, origin.x + 14, "crouched, across")
	assert_eq(keeper.falls_of(1), 0)
	body.global_position = IslandLayout.cell_center(origin + Vector2i(7, 5))
	_go(shell, Vector2.RIGHT, 1.6, true)
	assert_gte(body.cell().x, origin.x + 14, "on a straight run, across")
	assert_eq(keeper.falls_of(1), 0)
	assert_true(keeper.broken.is_empty())


func test_standing_on_a_rotten_plate_creaks_then_breaks() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var origin: Vector2i = _origin(shell)
	var keeper := DeckKeeper.of(shell.session)
	watch_signals(keeper)
	body.global_position = IslandLayout.cell_center(origin + Vector2i(12, 4))
	_go(shell, Vector2.ZERO, 0.4)
	assert_signal_emitted_with_parameters(keeper, "creaked", [origin + Vector2i(12, 4)])
	assert_true(keeper.loaded.has(origin + Vector2i(12, 4)), "the plate bends")
	assert_true(keeper.broken.is_empty(), "and holds for now")
	_go(shell, Vector2.ZERO, 0.4)
	assert_signal_emitted_with_parameters(keeper, "gave", [origin + Vector2i(12, 4), 1])
	assert_false(keeper.loaded.has(origin + Vector2i(12, 4)))
