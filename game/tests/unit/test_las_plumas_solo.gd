extends GutTest
## las-plumas with exactly 1 player, offline (no hosting, no port, no second peer), through the game
## shell (crafting-inventory "Gull feathers"; island-generation "The bird colony's feathers"). On a line
## of the sandbar, the rocky key and a reef, the rocky key drawn as its bird colony on run seed 2: four
## gull feathers lie among the colony's nests and no grass grows on the rock; the lone player, carrying
## 2 driftwood and nothing else (no grass, no lighter), takes one feather, holds interact on bare rock
## for the fogatica's friction time and has a lit fogatica, the feather and the sticks spent; at dawn
## the feather they took lies there again. The player and the ground craft are stepped by hand.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const T := DataEnums.Terrain
const CHAIN: StringName = &"rock_colony"
const COLONY: StringName = &"colonia_de_aves"
const FEATHERS: StringName = &"plumas"
## Island 2 of the test's line is the rocky key on this seed (as in test_la_onda_corta_solo.gd).
const RUN_SEED: int = 2
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_las_plumas_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the rocky key, creatures off, the sky's clock stopped and the lone player stepped by
# the test. Null when the travel did not land there.
func _on_the_rock() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_the_rock_now(shell), LAND_S)
	if not _on_the_rock_now(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	return shell


static func _on_the_rock_now(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


static func _lying(shell: GameShell, id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and not item.is_queued_for_deletion():
			found.append(item)
	return found


static func _fires(shell: GameShell) -> Array[Fire]:
	var found: Array[Fire] = []
	for node: Node in shell.session.entities.get_children():
		if node is Fire and not node.is_queued_for_deletion():
			found.append(node as Fire)
	return found


# What a press would reach where the body stands, as the host's hold and the HUD's prompt pick it.
func _pick(body: PlayerBody) -> Interactable:
	var nearby: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		nearby.append(node as Interactable)
	return InteractionPicker.pick(body.global_position, nearby, body)


# One step with interact up: the ground craft point comes to the body.
static func _let_go(body: PlayerBody) -> void:
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	body.crafter.ground_point._physics_process(STEP_S)


# Interact held for `seconds`, the body standing still.
static func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(STEP_S)
		body.crafter.ground_point._physics_process(STEP_S)


# A bare rock cell nearest the colony where a press reaches the ground craft alone (nothing else in
# reach) and the fogatica fits.
func _bare_rock(shell: GameShell, body: PlayerBody, recipe: RecipeData) -> Vector2i:
	var built: IslandLayout = shell.island.built
	var colony: Vector2i = built.poi_cells[COLONY]
	var cells: Array[Vector2i] = []
	for cell: Vector2i in built.terrain.cells:
		if built.terrain.cells[cell] == T.ROCK:
			cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da: int = (a - colony).length_squared()
		var db: int = (b - colony).length_squared()
		return da < db or da == db and (a.y < b.y or a.y == b.y and a.x < b.x))
	for cell: Vector2i in cells:
		body.global_position = shell.session.to_global(IslandLayout.cell_center(cell))
		_let_go(body)
		if _pick(body) == body.crafter.ground_point and body.crafter.ground_recipe(body.crafter.ground_point.spot) == recipe:
			return cell
	return Vector2i(-1, -1)


func test_the_lone_player_lights_a_fire_on_the_bare_rock_with_a_feather() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	assert_true(built.poi_cells.has(COLONY), "the bird colony stands")
	if not built.poi_cells.has(COLONY):
		return
	var colony: Vector2i = built.poi_cells[COLONY]
	# Four feathers among the nests, and no grass anywhere on the rock.
	var feathers: Array[WorldItem] = _lying(shell, FEATHERS)
	assert_eq(feathers.size(), 4, "four feathers by the colony")
	for item: WorldItem in feathers:
		var cell: Vector2i = CreatureNav.cell_of(shell.session.to_local(item.global_position))
		assert_lte((cell - colony).length_squared(), 16, "%s within 4 tiles of the colony" % cell)
		assert_eq(item.count, 1, "one to a pick-up")
	assert_true(_lying(shell, &"dry_grass").is_empty(), "no grass grows on the rock")
	# Nothing in the bag but 2 sticks: no grass, no lighter.
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)
	body.inventory.add(&"driftwood", 2)
	body.meters.set_value(DataEnums.Meter.ENERGY, 100.0)
	_let_go(body)
	assert_null(body.crafter.ground_recipe(body.crafter.ground_point.spot), "no tinder, no fogatica")
	if feathers.is_empty():
		return
	# One feather taken among the nests.
	body.global_position = feathers[0].global_position
	feathers[0].interactable.interacted.emit(body)
	await wait_process_frames(1)
	assert_eq(body.inventory.count_id(FEATHERS), 1, "a feather in the bag")
	assert_eq(_lying(shell, FEATHERS).size(), 3)
	# The fogatica on bare rock by friction: 12 s and 10 energy.
	var cell := _bare_rock(shell, body, recipe)
	assert_ne(cell, Vector2i(-1, -1), "bare rock to light it on")
	if cell == Vector2i(-1, -1):
		return
	assert_true(_fires(shell).is_empty(), "no fire yet")
	_hold(body, recipe.time_s)
	_let_go(body)
	var fires: Array[Fire] = _fires(shell)
	assert_eq(fires.size(), 1, "a fogatica stands")
	if fires.size() == 1:
		assert_true(fires[0].lit, "lit")
		assert_eq(CreatureNav.cell_of(shell.session.to_local(fires[0].global_position)), cell, "where the lone player stood")
	assert_eq(body.inventory.count_id(FEATHERS), 0, "the feather is spent")
	assert_eq(body.inventory.count_id(&"driftwood"), 0, "and the sticks")
	assert_almost_eq(body.meters.energy, 90.0, 0.5, "friction's 10 energy")
	# At dawn the colony's feathers are all there again.
	WeatherManager.phase_changed.emit(DataEnums.DayPhase.DAWN)
	await wait_process_frames(1)
	assert_eq(_lying(shell, FEATHERS).size(), 4, "the taken feather is back at dawn")
