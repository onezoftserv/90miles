extends GutTest
## el-carguero with exactly 1 player, offline, through the game shell (island-generation "Shipwreck
## reef contents", "Shipwreck reef threats"): on a journey whose second stop is the shipwreck reef, the
## lone player lands there and finds the freighter's hull drawn over its camp, the camp is shade, the
## galley's caldero, the canned food and the captain's binoculars lie aboard and the player picks
## them up alone; at night land crabs come out on the shore and no patrol ever comes.

const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
var settings_path: String = UserTmp.path("test_el_carguero_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(_carguero_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The sandbar, the shipwreck reef, then a reef: a line, so one crossing reaches the wreck.
static func _carguero_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# A solo shell on the shipwreck reef, creatures on or off. Null when the travel did not land there.
func _on_the_wreck(creatures: bool) -> GameShell:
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


func test_a_lone_player_finds_the_hull_over_its_camp() -> void:
	var shell: GameShell = await _on_the_wreck(false)
	assert_not_null(shell, "the lone player lands on the shipwreck reef")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	assert_true(built.poi_cells.has(HULL), "the hull stands")
	if not built.poi_cells.has(HULL):
		return
	var hull: Node2D = shell.island.get_node_or_null(NodePath(String(SandbarIsland.SHELTER_NAME))) as Node2D
	assert_not_null(hull, "the freighter's hull is drawn")
	if hull != null:
		assert_eq(hull.scene_file_path, "res://scenes/art/casco_carguero.tscn")
		var cell: Vector2i = built.poi_cells[HULL]
		assert_eq(hull.position, Vector2((cell.x + 0.5) * IslandLayout.TILE, (cell.y - 1) * IslandLayout.TILE), "on the camp's back edge, centred")
	assert_eq(built.shelter_cells.size(), 9, "a camp of 3x3")
	for cell: Vector2i in built.shelter_cells:
		assert_true(shell.session.terrain.is_shaded(cell), "the camp at %s is shade" % cell)


func test_a_lone_player_picks_up_the_galley_and_the_captains_things() -> void:
	var shell: GameShell = await _on_the_wreck(false)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var hull: Vector2i = shell.island.built.poi_cells[HULL]
	var picked: Dictionary[StringName, int] = {}
	for item: Node in shell.session.pickups.get_children():
		var find := item as WorldItem
		if find == null or not [&"caldero", &"canned_food", &"binoculars"].has(find.item_id):
			continue
		var cell := Vector2i((find.global_position / IslandLayout.TILE).floor())
		if PLAN.room_on(cell, hull).is_empty():
			continue
		picked[find.item_id] = picked.get(find.item_id, 0) + find.count
		body.global_position = find.global_position
		find.interactable.interacted.emit(body)
	assert_gte(picked.get(&"caldero", 0), 1, "the galley's pot lies aboard")
	assert_gte(picked.get(&"canned_food", 0), 3, "and the galley's cans")
	assert_gte(picked.get(&"binoculars", 0), 1, "and the captain's binoculars")
	await wait_process_frames(1)
	for id: StringName in picked:
		assert_eq(body.inventory.count_id(id), picked[id], "%s picked up alone" % id)


func test_night_brings_land_crabs_and_no_patrol() -> void:
	var shell: GameShell = await _on_the_wreck(true)
	assert_not_null(shell)
	if shell == null:
		return
	var spawner := shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner
	assert_not_null(spawner, "the host runs the island's creatures")
	if spawner == null:
		return
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	assert_gt(spawner.creatures(&"land_crab").size(), 0, "land crabs come out on the shore at night")
	for phase: DataEnums.DayPhase in [DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DAY, DataEnums.DayPhase.DUSK, DataEnums.DayPhase.NIGHT]:
		spawner.apply_phase(phase)
		assert_eq(spawner.creatures(&"patrol_boat").size(), 0, "no patrol at %s" % phase)
	assert_eq(spawner.call_patrol().size(), 0, "not even when called")
