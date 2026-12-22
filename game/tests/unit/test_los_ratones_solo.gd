extends GutTest
## los-ratones with exactly 1 player, offline, through the game shell (creatures-ai "Rats in the
## freighter's hull"). On a journey whose second stop is the shipwreck reef, the lone player lands
## with the island's creatures on and finds three or four rats by the freighter's hull. By day and by
## night a rat takes a coconut lying by its nest and leaves the galley's tins; with bare hands the
## player catches nothing, and with the galley's caldero in hand claps a rat under it.
## The rats are stepped by hand from landing (their own ticks off), so a minute of theirs takes no
## time and nothing else on the island moves meanwhile.

const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO := preload("res://tests/unit/test_el_carguero_solo.gd")
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const RAT: StringName = &"rata"
const POT: StringName = &"caldero"
const TIN: StringName = &"canned_food"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
const PHASE := DataEnums.DayPhase
var settings_path: String = UserTmp.path("test_los_ratones_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO._carguero_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the shipwreck reef with its rats, stepped by hand from here. Null when it did not land.
func _on_the_wreck() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	var landed := func() -> bool:
		return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) \
			and shell.island.layout.id == StringName("%s_2" % CHAIN) and _spawner(shell) != null and _rats(shell).size() >= 3
	await wait_until(landed, LAND_S)
	if not landed.call():
		return null
	shell.session.body(1).player_input.enabled = false
	for rat: Creature in _rats(shell):
		rat.set_physics_process(false)
	return shell


func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


func _rats(shell: GameShell) -> Array[Creature]:
	var spawner := _spawner(shell)
	return spawner.creatures(RAT) if spawner != null else ([] as Array[Creature])


func _hull_px(shell: GameShell) -> Vector2:
	return IslandLayout.cell_center(shell.island.built.poi_cells[HULL])


func _tins_by_the_hull(shell: GameShell) -> int:
	var count: int = 0
	for item: WorldItem in _spawner(shell).world.food_pickups():
		if item.item_id == TIN and item.global_position.distance_to(_hull_px(shell)) <= 12.0 * TILE:
			count += item.count
	return count


# Clears every food but the tins within the rats' reach, then lays one coconut on the first rat's nest.
func _one_coconut(shell: GameShell) -> WorldItem:
	for item: WorldItem in _spawner(shell).world.food_pickups():
		if item.item_id != TIN and item.global_position.distance_to(_hull_px(shell)) <= 16.0 * TILE:
			item.queue_free()
	return shell.session.spawn_pickup(&"coco", 1, _rats(shell)[0].nest)


# Puts the player on the land cell farthest from the hull, out of every rat's reach.
func _far_off(shell: GameShell) -> PlayerBody:
	var body := shell.session.body(1)
	var built: IslandLayout = shell.island.built
	var hull: Vector2i = built.poi_cells[HULL]
	var best := Vector2i(-1, -1)
	var best_d: int = -1
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if not IslandLayout.WALKABLE.has(built.terrain.terrain_at(cell)) or TerrainQuery.is_water(built.terrain.terrain_at(cell)):
				continue
			var d: int = maxi(absi(cell.x - hull.x), absi(cell.y - hull.y))
			if d > best_d:
				best_d = d
				best = cell
	body.global_position = IslandLayout.cell_center(best)
	return body


func _step(shell: GameShell, seconds: float) -> void:
	var t: float = 0.0
	while t < seconds - 0.0001:
		for rat: Creature in _rats(shell):
			if is_instance_valid(rat):
				rat.advance(STEP_S)
		t += STEP_S


func test_three_or_four_rats_live_aboard() -> void:
	var shell: GameShell = await _on_the_wreck()
	assert_not_null(shell, "the lone player lands on the shipwreck reef with its rats")
	if shell == null:
		return
	var rats := _rats(shell)
	assert_between(rats.size(), 3, 4)
	var hull: Vector2i = shell.island.built.poi_cells[HULL]
	for rat: Creature in rats:
		var cell := Vector2i((rat.nest / TILE).floor())
		assert_ne(PLAN.glyph_at(cell - PLAN.origin_from(hull)), HullPlanData.OUTSIDE, "posted aboard")
	assert_gte(_tins_by_the_hull(shell), 3, "the galley's tins lie by the hull")


func test_by_day_and_by_night_a_rat_takes_food_and_leaves_the_tins() -> void:
	var shell: GameShell = await _on_the_wreck()
	assert_not_null(shell)
	if shell == null:
		return
	_far_off(shell)
	var tins: int = _tins_by_the_hull(shell)
	for phase: PHASE in [PHASE.DAY, PHASE.NIGHT]:
		_spawner(shell).world.phase = phase
		var coco: WorldItem = _one_coconut(shell)
		await wait_process_frames(1)
		assert_not_null(coco)
		if coco == null:
			return
		_step(shell, 32.0)
		await wait_process_frames(1)
		assert_true(not is_instance_valid(coco) or coco.count == 0, "phase %d: a rat took the coconut" % phase)
		var carried: int = 0
		for rat: Creature in _rats(shell):
			carried += rat.carried.get(&"coco", 0)
		assert_gte(carried, 1, "phase %d: a rat carries it" % phase)
		assert_eq(_tins_by_the_hull(shell), tins, "phase %d: the tins stay sealed and where they were" % phase)


func test_the_galley_pot_catches_a_rat_and_bare_hands_do_not() -> void:
	var shell: GameShell = await _on_the_wreck()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var rats := _rats(shell)
	var rat: Creature = rats[0]
	body.global_position = rat.position
	assert_false(rat.interactable.usable_by(body), "with nothing in hand there is no catch to offer")
	rat.interactable.interacted.emit(body)
	await wait_process_frames(1)
	assert_true(is_instance_valid(rat), "bare hands catch nothing")
	var pot: WorldItem = null
	for item: Node in shell.session.pickups.get_children():
		var find := item as WorldItem
		if find != null and find.item_id == POT and find.global_position.distance_to(_hull_px(shell)) <= 4.0 * TILE * 1.5:
			pot = find
	assert_not_null(pot, "the galley's caldero lies by the hull")
	if pot == null:
		return
	body.global_position = pot.global_position
	pot.interactable.interacted.emit(body)
	await wait_process_frames(1)
	assert_eq(body.inventory.count_id(POT), 1, "picked up alone")
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == POT:
			body.held_slot = index
	body.global_position = rat.position
	assert_true(rat.interactable.usable_by(body), "with the pot in hand")
	assert_eq(rat.interactable.prompt_id_for(body), &"trap_rat")
	rat.interactable.interacted.emit(body)
	await wait_process_frames(2)
	assert_false(is_instance_valid(rat), "clapped under the pot")
	assert_eq(_rats(shell).size(), rats.size() - 1, "one rat fewer")
	assert_eq(body.inventory.count_id(POT), 1, "the pot stays in hand")
