extends GutTest
## la-cueva-se-ve with exactly 1 player, offline, through the game shell (art-pass "The reef's cave is seen",
## "Plants keep off the tide's hollow"; island-generation "The hollow is not behind the cave"): the reef's
## limestone cave is drawn over its own shade and no other, blocks nobody, and the hollow that the tide opens
## beside it is in plain sight.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CAVE_SCENE: String = "res://scenes/art/cueva_caliza.tscn"
const REEF: StringName = &"reef_traps"
const ROCKY: StringName = &"rock_colony"
const SHELTER: NodePath = ^"Shelter"
const TILE: float = float(IslandLayout.TILE)
## A run whose reef at island 5 has the car aground, with its own shade, as well as the cave.
const CAR_SEED: int = 802

var settings_path: String = UserTmp.path("test_la_cueva_se_ve_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell(seed_value: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return seed_value
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(CoopSession.HOST_ID).player_input.enabled = false
	return shell


func _caves(shell: GameShell) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for node: Node in shell.island.get_children():
		if node.scene_file_path == CAVE_SCENE:
			found.append(node as Node2D)
	return found


func test_the_reefs_cave_is_drawn_over_the_whole_of_its_shade() -> void:
	ChainVariants.pin(REEF, &"")
	var shell := _shell(CAR_SEED)
	shell.travel.call(&"_relocate", REEF, 5)
	await wait_physics_frames(2)
	var built: IslandLayout = shell.island.built
	var roof: Array[Vector2i] = TideBand.cave_roof(built)
	assert_eq(roof.size(), 9, "three tiles by three")
	assert_gt(built.shelter_cells.size(), roof.size(), "the car aground has its own shade")
	var caves: Array[Node2D] = _caves(shell)
	assert_eq(caves.size(), 1, "one cave, and none over the car")
	if caves.is_empty():
		return
	var cave := caves[0] as Sprite2D
	assert_eq(cave.position, Vector2(roof[0]) * TILE + Vector2(1.5 * TILE, 0.0), "centred on the back edge of the shade")
	var floor_look := cave.get_node(^"Portal") as Sprite2D
	var ground: Rect2 = floor_look.global_transform * floor_look.get_rect()
	for cell: Vector2i in roof:
		assert_true(ground.encloses(Rect2(Vector2(cell) * TILE, Vector2.ONE * TILE)), "its floor lies under %s" % cell)
		assert_false(TerrainQuery.blocks(built.terrain.terrain_at(cell)), "%s can be stood on" % cell)
	# Nobody is lost behind it.
	var player: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	player.global_position = cave.global_position + Vector2(0.0, -2.0 * TILE)
	var through := cave.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_not_null(through, "it turns see-through")
	if through != null:
		assert_eq(through.points_behind().size(), 1, "round the player behind it")


func test_the_blue_hole_has_no_cave() -> void:
	ChainVariants.pin(REEF, &"hoyo")
	var shell := _shell(CAR_SEED)
	shell.travel.call(&"_relocate", REEF, 4)
	await wait_physics_frames(2)
	assert_eq(ChainVariants.variant_id(shell.island.layout), &"hoyo")
	assert_eq(_caves(shell).size(), 0)


func test_the_tides_hollow_is_in_plain_sight() -> void:
	ChainVariants.pin(REEF, &"")
	var seen: int = 0
	for seed_value: int in [782, 801]:
		var shell := _shell(seed_value)
		for stop: Array in [[REEF, 4], [REEF, 5], [ROCKY, 4]]:
			shell.travel.call(&"_relocate", stop[0], stop[1])
			await wait_process_frames(4)
			var built: IslandLayout = shell.island.built
			var keeper := TideKeeper.of(shell.session)
			if TideBand.cave_cells(built).is_empty():
				continue
			var at: String = "seed %d, %s %d" % [seed_value, stop[0], stop[1]]
			assert_false(keeper.chamber.is_empty(), "%s: a cave has its hollow" % at)
			if keeper.chamber.is_empty():
				continue
			seen += 1
			assert_false(TideBand.behind_cave(built).has(keeper.chamber[0]), "%s: the find is not behind the rock" % at)
			var plants := shell.island.find_children("*", "GrowthView", true, false)[0] as GrowthView
			for cell: Vector2i in keeper.chamber:
				assert_eq(plants.get_cell_source_id(cell), -1, "%s: nothing grows in it" % at)
				assert_false(_crown_over(plants, shell, cell), "%s: nor hangs over it" % at)
		shell.free()
	assert_gt(seen, 2, "caves were looked at")


# Whether a tall plant is drawn where its crown covers `cell`.
func _crown_over(plants: GrowthView, shell: GameShell, cell: Vector2i) -> bool:
	var paint: TerrainPaint = (plants.get_node(GrowthView.GROUND) as TerrainView).paint
	for y: int in range(0, GrowthRule.COVER_ROWS + 1):
		for x: int in range(-GrowthRule.COVER_SIDE, GrowthRule.COVER_SIDE + 1):
			var near: Vector2i = cell + Vector2i(x, y)
			if plants.get_cell_source_id(near) >= 0 and (paint.growth.get(near, Vector3i.ZERO) as Vector3i).z > 0:
				return true
	return false
