extends GutTest
## monte-adentro (art-pass "Ground that does not repeat", "Trees and plants on the ground", "Nobody is
## lost behind a tree"): the inland sheets join, the growth is the same on every build and stands clear
## of what the island was drawn with, the tide leaves it, and one offline player behind a tree is seen.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const TILE: int = 16
const GROWTH_TILES: String = "res://assets/art/terrain/growth_tiles.tres"
const TERRAIN_TILES: String = "res://assets/art/terrain/terrain_tiles.tres"
const RUN_SEED: int = 5
const NW: int = 1
const NE: int = 2
const SW: int = 4
const SE: int = 8


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _layout(chain: StringName, index: int = 3) -> IslandLayoutData:
	return IslandSource.resolve(chain, index, RUN_SEED)["layout"]


func _paint(layout: IslandLayoutData, built: IslandLayout) -> TerrainPaint:
	var paint := TerrainPaint.of(built.terrain, layout, built)
	paint.work()
	return paint


func _source(path: String, id: int) -> TileSetAtlasSource:
	return (load(path) as TileSet).get_source(id) as TileSetAtlasSource


# --- the data -----------------------------------------------------------------------------------

func test_every_look_names_tiles_that_exist() -> void:
	var art: TerrainArtData = TerrainArt.data()
	assert_eq(art.inland.size(), 6, "scrub, mangrove, hammock, and the three stone grounds (el-farallon)")
	var seen: Dictionary[T, bool] = {}
	for look: InlandLook in art.inland:
		assert_false(seen.has(look.terrain), "one look a ground")
		seen[look.terrain] = true
		var source := _source(TERRAIN_TILES, look.source)
		assert_not_null(source, "source %d" % look.source)
		assert_eq(source.get_atlas_grid_size(), Vector2i(16, look.variants), source.texture.resource_path)
	for look: GrowthLook in art.growth:
		var source := _source(GROWTH_TILES, look.source)
		assert_not_null(source, "growth source %d" % look.source)
		assert_false(look.picks.is_empty(), "it has pieces")
		assert_false(source.use_texture_padding, "growth.gdshader finds a piece's foot by its sheet's height")
		assert_eq(source.texture.get_height(), source.texture_region_size.y, "one row of pieces")
		assert_eq(source.texture_region_size.y > TILE, look.tall, "a piece higher than its cell is tall")
		for piece: int in look.picks:
			assert_true(source.has_tile(Vector2i(piece, 0)), "%s piece %d" % [source.texture.resource_path, piece])


func test_the_growth_tiles_can_not_block() -> void:
	var tiles := load(GROWTH_TILES) as TileSet
	assert_eq(tiles.tile_size, Vector2i(TILE, TILE))
	assert_eq(tiles.get_physics_layers_count(), 0)
	assert_eq(tiles.get_navigation_layers_count(), 0)
	assert_eq(tiles.get_occlusion_layers_count(), 0)


# Whether `sheet`'s tile (mask, row) shows the ground's feature at (x, y): black water, or litter.
func _feature_at(sheet: Image, ground: Color, mask: int, row: int, x: int, y: int) -> bool:
	return sheet.get_pixel(mask * TILE + x, row * TILE + y).is_equal_approx(ground)


func test_black_water_runs_on_from_tile_to_tile() -> void:
	var sheet: Image = ArtChecks.read_png("res://assets/art/terrain/mud.png")
	var water := Color("323c39")
	var worst: int = 0
	for west: int in 16:
		for east: int in 16:
			if ((west & NE) != 0) != ((east & NW) != 0) or ((west & SE) != 0) != ((east & SW) != 0):
				continue
			for row: int in 4:
				var steps: int = 0
				for y: int in TILE:
					if _feature_at(sheet, water, west, row, TILE - 1, y) != _feature_at(sheet, water, east, (row + 1) % 4, 0, y):
						steps += 1
				worst = maxi(worst, steps)
	# A bank is a pixel or two of other colours on either side.
	assert_lt(worst, 5, "no water ends in a straight cut at a tile's side")
	for row: int in 4:
		assert_true(_feature_at(sheet, water, 15, row, 0, 0), "all water at mask 15")
		assert_false(_feature_at(sheet, water, 0, row, 8, 8), "none at mask 0")


func test_every_inland_tile_is_whole() -> void:
	for id: StringName in [&"thicket", &"mud", &"leaf_litter"] as Array[StringName]:
		var sheet: Image = ArtChecks.read_png("res://assets/art/terrain/%s.png" % id)
		assert_eq(sheet.detect_alpha(), Image.ALPHA_NONE, "%s has no hole" % id)


# --- the inside of a ground ---------------------------------------------------------------------

func _block(kind: T, side: int) -> GridTerrain:
	var ground := GridTerrain.new()
	ground.default_terrain = T.BEACH
	for y: int in side + 4:
		for x: int in side + 4:
			ground.cells[Vector2i(x, y)] = T.BEACH
	ground.fill_rect(Rect2i(2, 2, side, side), kind)
	return ground


func test_neighbours_share_their_corners_and_the_edge_keeps_its_rule() -> void:
	var none: Array[Vector2i] = []
	for look: InlandLook in TerrainArt.data().inland:
		if look.of_its_kind:
			continue  # test_el_farallon: the cliff and the pebbles lie whole on a block of their own
		var ground := _block(look.terrain, 14)
		var layer: StringName = TerrainArt.data().layer_of[look.terrain]
		var masks: Dictionary[Vector2i, int] = {}
		var rows: Dictionary[int, bool] = {}
		for y: int in range(3, 15):
			for x: int in range(3, 15):
				var cell := Vector2i(x, y)
				var tile: Dictionary = TerrainArt.tile(layer, cell, &"test", ground, none)
				assert_eq(tile, TerrainArt.tile(layer, cell, &"test", ground, none), "the same on every build")
				if tile[&"source"] == look.source:
					masks[cell] = tile[&"atlas"].x
					rows[tile[&"atlas"].y] = true
				else:
					assert_true(look.full_keeps_own, "only the thick scrub keeps its layer's tile")
					masks[cell] = TerrainArt.FULL
		assert_eq(rows.size(), look.variants, "every variant comes up")
		var kinds: Dictionary[int, bool] = {}
		for cell: Vector2i in masks:
			kinds[masks[cell]] = true
			if masks.has(cell + Vector2i.RIGHT):
				assert_eq((masks[cell] & NE) != 0, (masks[cell + Vector2i.RIGHT] & NW) != 0, "%s and its east neighbour" % cell)
				assert_eq((masks[cell] & SE) != 0, (masks[cell + Vector2i.RIGHT] & SW) != 0, "%s and its east neighbour" % cell)
			if masks.has(cell + Vector2i.DOWN):
				assert_eq((masks[cell] & SW) != 0, (masks[cell + Vector2i.DOWN] & NW) != 0, "%s and its south neighbour" % cell)
		assert_eq((masks[Vector2i(3, 3)] & NW) != 0, look.on_edges, "the feature on the ground's edge")
		assert_gt(kinds.size(), 5, "the inside does not repeat one tile")


# --- the growth ---------------------------------------------------------------------------------

func test_the_mangrove_has_trees_and_they_keep_clear_of_what_it_was_drawn_with() -> void:
	for chain: StringName in [&"mangrove_maze", &"lighthouse_caridad", &"storm_family", &"reef_traps"] as Array[StringName]:
		var layout := _layout(chain, 4)
		var built := IslandLayout.build(layout)
		var paint := _paint(layout, built)
		assert_eq(paint.growth, _paint(layout, IslandLayout.build(layout)).growth, "%s: the same on every peer" % chain)
		var looks: Dictionary[Vector2i, bool] = {}
		for look: GrowthLook in TerrainArt.data().growth:
			for piece: int in look.picks:
				looks[Vector2i(look.terrain * 100 + look.source, piece)] = true
		var taken: Dictionary[Vector2i, bool] = built.taken_cells()
		var tall: int = 0
		var on_taken: int = 0
		var hides: int = 0
		var strays: int = 0
		for cell: Vector2i in paint.growth:
			var piece: Vector3i = paint.growth[cell]
			on_taken += 1 if taken.has(cell) else 0
			strays += 0 if looks.has(Vector2i(built.terrain.terrain_at(cell) * 100 + piece.x, piece.y)) else 1
			if piece.z == 0:
				continue
			tall += 1
			for y: int in range(-GrowthRule.COVER_ROWS, 1):
				for x: int in range(-GrowthRule.COVER_SIDE, GrowthRule.COVER_SIDE + 1):
					hides += 1 if taken.has(cell + Vector2i(x, y)) else 0
		assert_eq(on_taken, 0, "%s: nothing grows where something lies" % chain)
		assert_eq(hides, 0, "%s: no tree stands before what it was drawn with" % chain)
		assert_eq(strays, 0, "%s: each piece on its own ground" % chain)
		var green: int = 0
		for cell: Vector2i in built.terrain.cells:
			green += 1 if built.terrain.cells[cell] in [T.MANGROVE, T.HAMMOCK, T.SCRUB] else 0
		assert_between(float(tall) / green, 0.02, 0.10, "%s: %d trees and shrubs on %d green cells" % [chain, tall, green])


func test_the_tide_and_a_bare_grid() -> void:
	var layout := _layout(&"mangrove_maze")
	var built := IslandLayout.build(layout)
	var first := _paint(layout, built)
	assert_false(first.growth.is_empty())
	var live := GridTerrain.new()
	live.cells = built.terrain.cells.duplicate()
	live.default_terrain = built.terrain.default_terrain
	live.shaded = built.terrain.shaded.duplicate()
	var flooded: int = 0
	for cell: Vector2i in first.growth:
		live.cells[cell] = T.SHALLOWS
		flooded += 1
		if flooded == 12:
			break
	var next := TerrainPaint.of(live, layout, built, &"", first)
	next.work()
	assert_true(is_same(next.growth, first.growth), "the trees stand in the tide")
	var late := TerrainPaint.of(live, layout, built)
	late.work()
	assert_eq(late.growth, first.growth, "and for whoever comes at high tide")
	var bare := TerrainPaint.of(live, null, null, &"bare")
	bare.work()
	assert_true(bare.growth.is_empty(), "a bare grid grows nothing")


# --- the view: one player, offline --------------------------------------------------------------

func _island(layout: IslandLayoutData) -> SandbarIsland:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
	island.with_creatures = false
	add_child_autofree(island)
	return island


func test_a_solo_player_behind_a_tree_is_seen_and_a_cut_trail_clears_it() -> void:
	var island := _island(_layout(&"mangrove_maze"))
	var view := island.get_node(^"Growth") as GrowthView
	var paint: TerrainPaint = (island.get_node(^"Terrain") as TerrainView).paint
	assert_eq(view.get_used_cells().size(), paint.growth.size(), "every piece is drawn")
	assert_true(view.y_sort_enabled, "sorted with the players and the palms")
	var tree := Vector2i(-1, -1)
	for cell: Vector2i in paint.growth:
		if paint.growth[cell].z > 0:
			tree = cell
			break
	assert_eq(view.get_cell_source_id(tree), paint.growth[tree].x)
	assert_true(view.is_covered(tree + Vector2i.UP), "one cell behind the tree")
	assert_false(view.is_covered(island.built.solo_spawn), "nobody comes ashore behind one")
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	session.start()
	var body := session.body(1)
	assert_not_null(body, "one player, offline")
	body.player_input.enabled = false
	body.global_position = IslandLayout.cell_center(tree + Vector2i.UP)
	view._process(0.2)
	var points: PackedVector3Array = view.seen_points()
	assert_eq(points.size(), GrowthView.POINTS)
	assert_eq(points[0], Vector3(body.global_position.x, body.global_position.y, GrowthView.PLAYER_RADIUS), "the player's own feet")
	assert_eq((view.material as ShaderMaterial).get_shader_parameter(&"seen"), points, "handed to the shader")
	# la-trocha-y-el-alicate: the machete's trail takes the tree with it.
	var keeper := TrochaKeeper.furnish(session, island.terrain)
	keeper.cut_cells[tree] = true
	view._process(0.2)
	assert_eq(view.get_cell_source_id(tree), -1, "a cut cell holds no tree")
	assert_eq(view.get_used_cells().size(), paint.growth.size() - 1, "and only that one is gone")


func test_what_this_peer_is_not_shown_opens_no_tree() -> void:
	var secret := Creature.new()
	autofree(secret)
	var look := CreatureLook.new()
	look.name = GrowthView.CREATURE_LOOK.get_concatenated_names()
	look.sprite = AnimatedSprite2D.new()
	look.add_child(look.sprite)
	secret.add_child(look)
	assert_same(GrowthView.thing_of(secret), secret, "a creature that is drawn")
	look.sprite.visible = false
	assert_null(GrowthView.thing_of(secret), "a hidden one gives nothing away")
	var place := Interactable.new()
	autofree(place)
	assert_null(GrowthView.thing_of(place), "nor does a place that can be used, only the pick-ups")


func test_a_solo_player_in_the_undergrowth_is_covered_by_grass_not_by_ground() -> void:
	var thicket: InlandLook = TerrainArt.data().inland_of(T.SCRUB)
	assert_not_null(thicket.front, "the ground that hides has a front")
	var ground: Image = ArtChecks.read_png("res://assets/art/terrain/thicket.png")
	var front: Image = ArtChecks.read_png("res://assets/art/terrain/thicket_front.png")
	assert_eq(front.get_size(), ground.get_size(), "a front for each tile")
	for mask: int in 16:
		for row: int in thicket.variants:
			var clear: int = 0
			var drawn: int = 0
			for x: int in TILE:
				clear += 1 if front.get_pixel(mask * TILE + x, row * TILE + 4).a == 0.0 else 0
				drawn += 1 if front.get_pixel(mask * TILE + x, row * TILE + 13).a > 0.0 else 0
			assert_eq(drawn, TILE, "mask %d row %d: grass from side to side" % [mask, row])
			if mask & (NW | NE) == 0:
				assert_eq(clear, TILE, "mask %d row %d: the body shows over it" % [mask, row])
	var island := _island(_layout(&"lighthouse_caridad", 4))
	var brush := island.get_node(^"Terrain/Brush") as TileMapLayer
	var inside := Vector2i(-1, -1)
	for cell: Vector2i in brush.get_used_cells():
		if brush.get_cell_source_id(cell) == thicket.source:
			inside = cell
			break
	assert_ne(inside, Vector2i(-1, -1), "the lighthouse key has undergrowth")
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	session.start()
	var body := session.body(1)
	body.player_input.enabled = false
	body.global_position = IslandLayout.cell_center(inside)
	var look := body.get_node(^"Look") as PlayerLook
	look.step(0.0)
	var cover := body.get_node(^"Look/BushFront") as Sprite2D
	assert_true(cover.visible, "one player, offline, in the undergrowth")
	assert_eq(cover.texture, thicket.front)
	assert_eq(cover.region_rect.position.x, float(brush.get_cell_atlas_coords(inside).x * TILE), "that cell's own tile")


func test_the_shader_and_the_view_take_as_many_points() -> void:
	var code: String = FileAccess.get_file_as_string("res://scenes/art/see_through.gdshaderinc")
	assert_true(code.contains("const int POINTS = %d;" % GrowthView.POINTS))
