extends GutTest
## la-isla-de-nuevo: the ground filled by the place on the island and not by the tile (ground.gdshader,
## fills.png), and the sea's lagoon and drop, drawn by the distance to the land and to the shallows.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const FILLS: String = "res://assets/art/terrain/fills.png"
const KEYS: String = "res://assets/art/terrain/fill_keys.png"
const GROUND_LAYERS: Array[StringName] = [&"Sand", &"Dune", &"Plain", &"Brush"]
const FILL_PX: int = 64
const TILE: int = 16
const T = DataEnums.Terrain


func _view() -> TerrainView:
	var island := ISLAND_SCENE.instantiate() as Node2D
	island.set(&"layout", COAST_CAY)
	add_child_autofree(island)
	return island.find_children("*", "TerrainView", true, false)[0] as TerrainView


func test_every_ground_has_two_looks_and_a_key_of_its_own() -> void:
	var keys: Image = ArtChecks.read_png(KEYS)
	var fills: Image = ArtChecks.read_png(FILLS)
	assert_eq(fills.get_size(), Vector2i(keys.get_width() * FILL_PX, 2 * FILL_PX), "a 64 px piece a ground, two looks")
	assert_eq(keys.get_height(), 1, "one key a ground")
	var seen: Dictionary[int, bool] = {}
	for fill: int in keys.get_width():
		seen[ArtChecks.rgb_key(keys.get_pixel(fill, 0))] = true
		var first: Image = fills.get_region(Rect2i(fill * FILL_PX, 0, FILL_PX, FILL_PX))
		var second: Image = fills.get_region(Rect2i(fill * FILL_PX, FILL_PX, FILL_PX, FILL_PX))
		assert_ne(first.get_data(), second.get_data(), "ground %d: its looks differ" % fill)
		assert_eq(first.detect_alpha(), Image.ALPHA_NONE, "ground %d has no hole" % fill)
	assert_eq(seen.size(), keys.get_width(), "no two grounds share a key")


func test_the_inside_of_every_ground_is_a_key() -> void:
	var keys: Dictionary[int, bool] = {}
	var image: Image = ArtChecks.read_png(KEYS)
	for fill: int in image.get_width():
		keys[ArtChecks.rgb_key(image.get_pixel(fill, 0))] = true
	for path: String in ["sand", "dune", "brush"]:
		var sheet: Image = ArtChecks.read_png("res://assets/art/terrain/%s.png" % path)
		assert_true(keys.has(ArtChecks.rgb_key(sheet.get_pixel(3 * TILE + 8, 3 * TILE + 8))), "%s: its full tile" % path)
	var plain: Image = ArtChecks.read_png("res://assets/art/terrain/plain.png")
	@warning_ignore("integer_division")
	for row: int in plain.get_height() / TILE:
		assert_true(keys.has(ArtChecks.rgb_key(plain.get_pixel(15 * TILE + 8, row * TILE + 8))), "plain row %d" % row)


func test_a_solo_island_fills_its_four_ground_layers_from_where_it_stands() -> void:
	var view: TerrainView = _view()
	await get_tree().process_frame
	var material: Material = null
	for layer: StringName in GROUND_LAYERS:
		var own: Material = (view.get_node(NodePath(layer)) as TileMapLayer).material
		assert_not_null(own, "%s is filled" % layer)
		if material == null:
			material = own
		if layer == &"Brush":
			# la-tierra-viva: the brush has one of its own, which fills the same keys in the wind.
			assert_eq(((own as ShaderMaterial).get_shader_parameter(&"fills") as Texture2D).resource_path, FILLS)
			continue
		assert_eq(own, material, "%s shares the one material" % layer)
	var ground := material as ShaderMaterial
	assert_eq((ground.get_shader_parameter(&"fills") as Texture2D).resource_path, FILLS)
	assert_eq((ground.get_shader_parameter(&"fill_keys") as Texture2D).resource_path, KEYS)
	view.position = Vector2(48.0, -16.0)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(ground.get_shader_parameter(&"origin"), view.global_position, "the fill moves with the island")
	var brush := (view.get_node(^"Brush") as TileMapLayer).material as ShaderMaterial
	assert_eq(brush.get_shader_parameter(&"origin"), view.global_position, "the thicket's too")


func test_the_shader_and_the_mask_count_as_far() -> void:
	var source: String = SeaShaderChecks.source()
	var found := RegEx.create_from_string("uniform\\s+float\\s+shore_reach\\s*=\\s*([\\d.]+)").search(source)
	assert_not_null(found)
	assert_eq(float(found.get_string(1)), SeaMask.SHORE_REACH)
	var fragment: String = source.substr(source.find("void fragment"))
	assert_true(fragment.contains("if (mask.r > cut)"), "the deep edge is the depth mask's alone: nothing else moves it")


func test_the_shore_channels_count_cells_from_the_land_and_into_the_deep() -> void:
	# seven columns of one row: land, shallows, shallows, then deep
	var art: TerrainArtData = TerrainArt.data()
	var deep: int = art.depth_steps[T.DEEP]
	var shallows: int = art.depth_steps[T.SHALLOWS]
	var size := Vector2i(7, 1)
	var depth := PackedByteArray([shallows, shallows, shallows, deep, deep, deep, deep])
	var made: PackedByteArray = SeaMask.shore_channels(depth, size, [Vector2i(0, 0)])
	for x: int in 7:
		assert_eq(made[x * 2], roundi(x / SeaMask.SHORE_REACH * 255.0), "column %d: from the land" % x)
		assert_eq(made[x * 2 + 1], roundi(maxf(x - 2.0, 0.0) / SeaMask.SHORE_REACH * 255.0), "column %d: into the deep" % x)
	var open: PackedByteArray = SeaMask.shore_channels(PackedByteArray([deep, deep]), Vector2i(2, 1))
	assert_eq(open, PackedByteArray([255, 255, 255, 255]), "a sea with no land and no shallows is far from both")


func test_a_diagonal_is_longer_than_a_side_and_the_nearest_land_counts() -> void:
	var size := Vector2i(9, 9)
	var depth: PackedByteArray = PackedByteArray()
	depth.resize(81)
	depth.fill(TerrainArt.data().depth_steps[T.SHALLOWS])
	var land: Array[Vector2i] = [Vector2i(1, 1), Vector2i(8, 8), Vector2i(-3, 4)]
	var made: PackedByteArray = SeaMask.shore_channels(depth, size, land)
	for y: int in 9:
		for x: int in 9:
			var best: float = SeaMask.SHORE_REACH
			for cell: Vector2i in [Vector2i(1, 1), Vector2i(8, 8)] as Array[Vector2i]:
				var off: Vector2i = (Vector2i(x, y) - cell).abs()
				best = minf(best, maxi(off.x, off.y) + mini(off.x, off.y) * (SeaMask.DIAGONAL - 1.0))
			assert_almost_eq(float(made[(y * 9 + x) * 2]), best / SeaMask.SHORE_REACH * 255.0, 1.0, "(%d, %d)" % [x, y])


func test_a_solo_player_in_a_thicket_is_covered_by_the_same_leaves() -> void:
	var view: TerrainView = _view()
	var island := view.get_parent() as Node2D
	var brush := view.get_node(^"Brush") as TileMapLayer
	await get_tree().process_frame
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	island.add_child(body)
	body.set_physics_process(false)
	var cell: Vector2i = brush.get_used_cells()[0]
	body.global_position = brush.to_global(brush.map_to_local(cell))
	await get_tree().process_frame
	await get_tree().process_frame
	var look := body.find_children("*", "PlayerLook", true, false)[0] as PlayerLook
	assert_false(look.bush_tile.is_empty(), "the body is in a bush")
	var front := look.bush_front.material as ShaderMaterial
	assert_not_null(front, "its front is filled too")
	if front != null:
		assert_eq(front.shader, (brush.material as ShaderMaterial).shader)
		assert_eq(front.get_shader_parameter(&"origin"), brush.global_position + Vector2(look.rustle_px(), 0.0), "from the same place, shaken with the bush")
