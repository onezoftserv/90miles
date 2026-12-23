extends GutTest
## el-viejo on the real mangrove key, with exactly 1 player, offline, through the game shell: the
## lone player lands on the mangrove and El Viejo lies in the water beside the stranded skiff, once;
## its boss bar is drawn on this peer. The rules themselves are in test_el_viejo.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"mangrove_maze"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
var settings_path: String = UserTmp.path("test_el_viejo_solo_settings.cfg")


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


# The sandbar, the mangrove key, then a reef: one crossing reaches the mangrove.
static func _manglar_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


func test_el_viejo_lies_beside_the_skiff_on_the_mangrove() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	assert_eq(shell.travel.history.current_id(), CHAIN, "landed on the mangrove")
	if shell.travel.history.current_id() != CHAIN:
		return
	shell.session.body(1).auto_advance = false
	await wait_physics_frames(2)
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var crocs: Array[Creature] = spawner.creatures(&"el_viejo")
	assert_eq(crocs.size(), 1, "El Viejo, once")
	if crocs.is_empty():
		return
	var layout: IslandLayoutData = shell.island.layout
	assert_true(layout.route_starts.has(&"esquife"), "the mangrove has its skiff")
	var skiff: Vector2i = layout.route_starts[&"esquife"]
	var cell: Vector2i = CreatureNav.cell_of(crocs[0].position)
	assert_lte(maxi(absi(cell.x - skiff.x), absi(cell.y - skiff.y)), CreatureSpawner.POI_REACH_TILES, "beside the skiff")
	var ground: int = spawner.built.terrain.terrain_at(cell)
	assert_true(ground == DataEnums.Terrain.BRACKISH or ground == DataEnums.Terrain.SHALLOWS, "in the water")
	assert_eq(crocs[0].brain.state_name(), &"GUARD")
	var bar: Node = null
	for child: Node in crocs[0].get_children():
		if child is BossBar:
			bar = child
	assert_not_null(bar, "a boss bar")
	# que-le-falta: his bar is for whoever is near him, and not for whoever left with the dolphins.
	var me: PlayerBody = shell.session.body(1)
	me.player_input.enabled = true
	me.global_position = crocs[0].global_position + Vector2(160.0, 0.0)
	var plate := bar as BossBar
	plate.step()
	assert_true(plate.shown, "near him")
	me.left_island = true
	# With nobody ashore he is at rest, and his bar reads on.
	crocs[0].process_mode = Node.PROCESS_MODE_DISABLED
	await wait_process_frames(3)
	assert_false(plate.shown, "at sea his bar would cover the crossing's")
	me.left_island = false
	crocs[0].process_mode = Node.PROCESS_MODE_INHERIT
