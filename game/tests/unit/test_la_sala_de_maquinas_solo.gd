extends GutTest
## la-sala-de-maquinas with exactly 1 player, offline, through the game shell on a journey whose second
## stop is the shipwreck reef (island-generation "The flooded engine room"; art-pass "The drowned
## engine"): the warning reads by the catwalk; the lone player's three dives over the engine raise the
## outboard onto the catwalk, the notice row telling each and the engine drawn without it from then on;
## the reef's tiger hears the first; and the lone player drags the outboard forward over the rotten
## passage on all fours and out at the bow, with no plate gone.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const T := DataEnums.Terrain
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const MOTOR: StringName = &"wreck_motor"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_la_sala_de_maquinas_solo_settings.cfg")
var shell: GameShell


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


# The lone player on the reef, stepped by the test; null when it was not reached.
func _aboard() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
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
	body.set_physics_process(false)
	return body


func _cell(at: Vector2i) -> Vector2i:
	return PLAN.origin_from(shell.island.built.poi_cells[HULL]) + at


# The lone player over the engine holding crouch (a dive) for `seconds`, then a breath.
func _dive(body: PlayerBody, dive: HoleDive, seconds: float) -> void:
	var bodies: Array[PlayerBody] = [body]
	body.meters.energy = 100.0
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.velocity = Vector2.ZERO
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	for i: int in roundi(seconds / STEP_S):
		body.advance(STEP_S)
		dive.watch(bodies, STEP_S)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	dive.watch(bodies, STEP_S)


func test_the_warning_is_painted_by_the_catwalk() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body, "the lone player lands on the reef")
	if body == null:
		return
	var at: Vector2i = _cell(PLAN.spot(&"maquinas"))
	var found: IslandSign = null
	for node: Node in shell.session.get_children():
		if node is IslandSign and CreatureNav.cell_of((node as IslandSign).position) == at:
			found = node as IslandSign
	assert_not_null(found, "on the bulkhead over the aft passage")
	if found == null:
		return
	assert_eq(found.look, &"pintada")
	assert_string_contains(found.line("es"), "PÉGATE A LA PARED")
	assert_string_contains(found.line("en"), "HUG THE WALL")


func test_three_dives_raise_the_outboard_and_the_lone_player_drags_it_ashore() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body)
	if body == null:
		return
	var dive := HoleDive.of(shell.session)
	assert_not_null(dive, "the engine room keeps its dives")
	if dive == null:
		return
	dive.set_physics_process(false)
	var look := shell.island.get_node_or_null(NodePath(SandbarIsland.SHELTER_NAME)) as HullLook
	look.step(0.0)
	assert_eq(look.sunk_frame, 0, "the outboard shows through the water, chained on the engine")
	var lines: DiveWatch = shell.hud.dive_watch
	lines.step()
	var keeper := HeavyLoads.of(shell.session)
	var before: int = keeper.loads.size()
	var sounds := shell.find_child("WorldSounds", true, false) as WorldSounds
	assert_not_null(sounds)
	sounds.step()
	_dive(body, dive, 3.5)
	assert_eq(dive.count, 1)
	assert_true(sounds.played.has(&"deck_creak"), "the iron rings")
	assert_eq(lines.last_line, "Un tirón más al motor (1/3). El hierro suena, y afuera alguien lo oye.")
	_dive(body, dive, 3.5)
	_dive(body, dive, 3.5)
	assert_true(dive.raised)
	assert_eq(lines.last_line, "¡Salió el motor! Quedó en la pasarela. Sal del agua, que ahí viene la Jefa.")
	look.step(0.0)
	assert_eq(look.sunk_frame, 1, "and the engine is drawn without it")
	assert_eq(keeper.loads.size(), before + 1)
	if keeper.loads.size() != before + 1:
		return
	var outboard: HeavyLoad = keeper.loads[before]
	assert_eq(outboard.item_id, MOTOR)
	assert_eq(PLAN.room_at(CreatureNav.cell_of(outboard.position) - _cell(Vector2i.ZERO)), &"pasarela", "on the catwalk")
	# Forward to the bow, on all fours, alone.
	var deck := DeckKeeper.of(shell.session)
	body.global_position = outboard.global_position + Vector2.LEFT * 6.0
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	keeper.advance(STEP_S)
	body.intent = MoveIntent.create(Vector2.LEFT, false, true, true)
	var steps: int = 0
	while CreatureNav.cell_of(outboard.global_position).x > _cell(Vector2i(4, 0)).x and steps < 3000:
		body.meters.energy = 100.0
		body.advance(STEP_S)
		keeper.advance(STEP_S)
		deck.advance(STEP_S)
		steps += 1
	assert_lte(CreatureNav.cell_of(outboard.global_position).x, _cell(Vector2i(4, 0)).x, "through the passage and into the camp")
	assert_eq(deck.broken.size(), 0, "no plate gave under them")
	gut.p("dragged in %.0f s" % (steps * STEP_S))


func test_the_reefs_tiger_hears_the_first_pull() -> void:
	# The fifth island of the run, where the reef's boss lives.
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var session: CoopSession = shell.session
	session.world_state["run_seed"] = RUN_SEED
	var reef: GeneratedIsland = IslandSource.generated_island(GameState.content.get_entry(&"chains", CHAIN) as ChainData, 5, RUN_SEED, GameState.content)
	session.travel_to(CHAIN, 5, reef.island_hash, {1: {"health": 100.0, "energy": 100.0}}, 0.0)
	await wait_process_frames(2)
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var tigers: Array[Creature] = spawner.creatures(&"el_tigre")
	assert_eq(tigers.size(), 1, "the reef's boss is out there")
	var dive := HoleDive.of(session)
	assert_not_null(dive)
	if tigers.is_empty() or dive == null:
		return
	var tiger: Creature = tigers[0]
	dive.set_physics_process(false)
	tiger.set_physics_process(false)
	_dive(body, dive, 2.0)
	assert_eq(tiger.prowl_range(), 0.0, "a dive too short to pull makes no noise")
	_dive(body, dive, 3.5)
	assert_eq(dive.count, 1)
	assert_eq(CreatureNav.cell_of(tiger.nest), dive.middle_cell, "the engine room is hers now")
	assert_eq(tiger.prowl_range(), dive.poi.dive_calls_range_tiles)
	assert_true(tiger.world.nav.joined(tiger.data.keep_off_shore_tiles, CreatureNav.cell_of(tiger.position), dive.middle_cell), "and she can get there")


func test_the_lone_player_over_the_engine_is_told_how_to_go_down_and_when_they_come_up_too_soon() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body)
	if body == null:
		return
	var dive := HoleDive.of(shell.session)
	dive.set_physics_process(false)
	var lines: DiveWatch = shell.hud.dive_watch
	lines.set_process(false)
	lines.step()
	lines.guide(STEP_S)
	assert_eq(lines.last_line, "", "ashore nothing is said")
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	lines.guide(STEP_S)
	assert_eq(lines.last_line, "Aquí abajo hay algo. Mantén [Ctrl] y aguanta abajo.")
	lines.last_line = ""
	lines.guide(STEP_S)
	assert_eq(lines.last_line, "", "once, not every frame")
	# A tap: down and up again before the engine gives.
	_told_dive(body, dive, lines, 0.5)
	assert_eq(dive.count, 0)
	assert_eq(lines.last_line, "Subiste antes de tiempo. Mantén [Ctrl] hasta que ceda.")
	_told_dive(body, dive, lines, 3.5)
	assert_eq(dive.count, 1)
	assert_string_starts_with(lines.last_line, "Un tirón más al motor (1/3).", "a dive that counted is no short one")


# sin-soga-pero-zarpa: whoever crouches with one press is told to press once (holding would let go).
func test_the_lone_player_who_dives_with_one_press_is_told_to_press_once() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body)
	if body == null:
		return
	var dive := HoleDive.of(shell.session)
	dive.set_physics_process(false)
	var lines: DiveWatch = shell.hud.dive_watch
	lines.set_process(false)
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	PlayerInput.toggles_pace = true
	lines.guide(STEP_S)
	var how: String = lines.last_line
	_told_dive(body, dive, lines, 0.5)
	var short: String = lines.last_line
	PlayerInput.toggles_pace = false
	assert_eq(how, "Aquí abajo hay algo. Dale una vez a [Ctrl] y aguanta abajo.")
	assert_eq(short, "Subiste antes de tiempo. Dale una sola vez a [Ctrl] y espera abajo hasta que ceda.")


# de-cangrejo-con-el-dedo: on a phone's glass one press dives; with a gamepad in hand there it is held.
func test_the_lone_player_on_a_phone_is_told_what_their_hands_do() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body)
	if body == null:
		return
	var dive := HoleDive.of(shell.session)
	dive.set_physics_process(false)
	var lines: DiveWatch = shell.hud.dive_watch
	lines.set_process(false)
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	TouchNames.on = true
	TouchNames.away = true
	lines.guide(STEP_S)
	var with_a_gamepad: String = lines.last_line
	TouchNames.away = false
	_told_dive(body, dive, lines, 0.5)
	var with_a_finger: String = lines.last_line
	TouchNames.on = false
	assert_string_starts_with(with_a_gamepad, "Aquí abajo hay algo. Mantén [")
	assert_string_contains(with_a_finger, "Dale una sola vez a [")


# sin-soga-pero-zarpa: the button does nothing to whoever is worn out, so it is not what they are told of.
func test_the_lone_player_too_worn_out_to_dive_is_told_to_float() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body)
	if body == null:
		return
	var dive := HoleDive.of(shell.session)
	dive.set_physics_process(false)
	var lines: DiveWatch = shell.hud.dive_watch
	lines.set_process(false)
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.intent = MoveIntent.create()
	body.meters.energy = MovementModel.DIVE_ENERGY_COST
	body.advance(STEP_S)
	lines.guide(STEP_S)
	assert_eq(lines.last_line, "Sin fuerzas no se baja. Flota sin nadar hasta coger aire.")
	_told_dive(body, dive, lines, 0.5)
	assert_ne(body.movement_state, MovementStep.Move.DIVE, "it is so: the button does nothing")
	# With a little more they go down, and the dive takes it.
	body.meters.energy = MovementModel.DIVE_ENERGY_COST + 5.0
	lines.last_line = ""
	_told_dive(body, dive, lines, 0.5)
	assert_eq(lines.last_line, "Sin fuerzas no se baja. Flota sin nadar hasta coger aire.", "up too soon, and with nothing left for another")


# sin-soga-pero-zarpa: a dive begun a little to one side ends with the air, not with the player's hand.
func test_the_lone_player_whose_air_ran_out_is_told_to_go_down_right_over_it() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body)
	if body == null:
		return
	var dive := HoleDive.of(shell.session)
	dive.set_physics_process(false)
	var lines: DiveWatch = shell.hud.dive_watch
	lines.set_process(false)
	var over: Vector2 = IslandLayout.cell_center(dive.middle_cell)
	var beside: Vector2 = _water_out_of_reach(dive)
	assert_ne(beside, Vector2.ZERO, "water beside it too")
	body.global_position = beside
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	var bodies: Array[PlayerBody] = [body]
	for i: int in roundi((MovementModel.DIVE_MAX_S + 1.0) / STEP_S):
		if i == roundi((MovementModel.DIVE_MAX_S - 1.0) / STEP_S):
			body.global_position = over
		body.advance(STEP_S)
		dive.watch(bodies, STEP_S)
		lines.guide(STEP_S)
	assert_eq(dive.count, 0, "only the last second was over it")
	assert_eq(lines.last_line, "Se te acabó el aire. Suelta [Ctrl] y vuelve a bajar justo encima.")


# The middle of the nearest water a player swims in from which a dive does not count.
func _water_out_of_reach(dive: HoleDive) -> Vector2:
	var best: Vector2 = Vector2.ZERO
	var over: Vector2 = IslandLayout.cell_center(dive.middle_cell)
	for y: int in range(-12, 13):
		for x: int in range(-12, 13):
			var cell: Vector2i = dive.middle_cell + Vector2i(x, y)
			var at: Vector2 = IslandLayout.cell_center(cell)
			if TerrainQuery.is_water(shell.session.terrain.terrain_at(cell)) and not dive.in_reach(at):
				if best == Vector2.ZERO or at.distance_to(over) < best.distance_to(over):
					best = at
	return best


func _told_dive(body: PlayerBody, dive: HoleDive, lines: DiveWatch, seconds: float) -> void:
	var bodies: Array[PlayerBody] = [body]
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	for i: int in roundi(seconds / STEP_S):
		body.advance(STEP_S)
		dive.watch(bodies, STEP_S)
		lines.guide(STEP_S)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	dive.watch(bodies, STEP_S)
	lines.guide(STEP_S)
