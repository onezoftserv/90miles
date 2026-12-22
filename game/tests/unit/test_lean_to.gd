extends GutTest
## art-pass "Lean-to over the hut" ("Standing in the hut", "Behind the roof"; design.md D15, D18),
## with exactly 1 player, offline, through the game shell: the sandbar's lean-to stands on the
## hut's back edge with its roof over the row north of it; a player on the hut's back row and the
## tarp and driftwood lying there sort in front of it, on the shade decal's cells, and a player one
## tile north of the hut sorts behind the roof; the coast cay's shaded cells get no lean-to. The
## order is read from the tree by Godot's 2D rules (DrawOrder; a headless run renders nothing).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
var settings_path: String = UserTmp.path("test_lean_to_settings.cfg")
const LEAN_TO_PATH: String = "res://scenes/art/lean_to.tscn"
const GARITA_PATH: String = "res://scenes/art/garita.tscn"
## The node SandbarIsland places its shelter as.
const SHELTER: NodePath = ^"Shelter"
const TILE: float = 16.0
const COAST: StringName = &"coast_cay"
const HUT_ITEMS: Array[StringName] = [&"tarp", &"driftwood"]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	# el-caserio: the coast cay's post and its garita stand on the bunker, whatever the run seed.
	ChainVariants.pin(COAST, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(CoopSession.HOST_ID).player_input.enabled = false
	return shell


func _cell_of(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / TILE), floori(at.y / TILE))


# The hut's back row: the northmost row of its cells.
func _back_row(hut: Array[Vector2i]) -> int:
	var row: int = hut[0].y
	for cell: Vector2i in hut:
		row = mini(row, cell.y)
	return row


# The hut's cells on its back row, west to east.
func _back_cells(hut: Array[Vector2i]) -> Array[Vector2i]:
	var row: int = _back_row(hut)
	var cells: Array[Vector2i] = []
	for cell: Vector2i in hut:
		if cell.y == row:
			cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x)
	return cells


# The hut's middle in x, in island pixels: the lean-to is centred on it.
func _hut_centre_x(hut: Array[Vector2i]) -> float:
	var west: int = hut[0].x
	var east: int = hut[0].x
	for cell: Vector2i in hut:
		west = mini(west, cell.x)
		east = maxi(east, cell.x)
	return (west + east + 1) * TILE / 2.0


func _lean_to(island: SandbarIsland) -> Sprite2D:
	return island.get_node_or_null(SHELTER) as Sprite2D


func test_the_lean_to_stands_on_the_hut_back_edge_with_its_roof_over_the_row_north() -> void:
	var shell := _shell()
	var island := shell.island
	var hut := island.built.shelter_cells
	assert_false(hut.is_empty(), "the sandbar has a hut")
	var lean_to := _lean_to(island)
	assert_not_null(lean_to, "the sandbar's shelter is placed as %s" % SHELTER)
	if lean_to == null or hut.is_empty():
		return
	assert_eq(lean_to.scene_file_path, LEAN_TO_PATH, "the shelter shelter_art.tres names for the sandbar")
	assert_true(lean_to.is_in_group(&"art_view"), "drawing only")
	assert_same(lean_to.get_parent(), island, "it sorts with the island's palms and the session")
	var back_edge: float = _back_row(hut) * TILE
	assert_eq(lean_to.position, Vector2(_hut_centre_x(hut), back_edge), "origin on the hut's back edge, centred on the hut")
	var rect: Rect2 = lean_to.get_rect()
	assert_eq(lean_to.position.y + rect.end.y, back_edge, "the frame stands on the back edge")
	assert_lte(lean_to.position.y + rect.position.y, back_edge - TILE, "the roof rises over the row north of the hut")


func test_a_solo_player_in_the_hut_and_its_tarp_and_driftwood_sort_in_front_on_the_shade() -> void:
	var shell := _shell()
	var island := shell.island
	var hut := island.built.shelter_cells
	var lean_to := _lean_to(island)
	assert_not_null(lean_to, "the sandbar's lean-to")
	if lean_to == null:
		return
	var body := shell.session.body(CoopSession.HOST_ID)
	var back_cells := _back_cells(hut)
	var spot: Vector2i = back_cells[back_cells.size() / 2]
	body.global_position = IslandLayout.cell_center(spot)
	assert_true(island.terrain.shaded.has(_cell_of(body.global_position)), "the player stands on the shade")
	assert_true(DrawOrder.drawn_after(body, lean_to), "the player on the back row is drawn in front of the lean-to")
	var found: Dictionary[StringName, int] = {}
	for node: Node in shell.session.get_node(^"Pickups").get_children():
		var item := node as WorldItem
		if item == null or not HUT_ITEMS.has(item.item_id) or not hut.has(_cell_of(item.global_position)):
			continue
		found[item.item_id] = found.get(item.item_id, 0) + 1
		assert_eq(_cell_of(item.global_position).y, _back_row(hut), "%s lies on the back row" % item.item_id)
		assert_true(island.terrain.shaded.has(_cell_of(item.global_position)), "%s on the shade" % item.item_id)
		assert_true(DrawOrder.drawn_after(item, lean_to), "%s is drawn in front of the lean-to" % item.item_id)
	assert_eq(found.get(&"tarp", 0), 1, "the hut's tarp")
	assert_eq(found.get(&"driftwood", 0), 2, "both driftwood")


func test_a_solo_player_one_tile_north_of_the_hut_sorts_behind_the_roof() -> void:
	var shell := _shell()
	var island := shell.island
	var lean_to := _lean_to(island)
	assert_not_null(lean_to, "the sandbar's lean-to")
	if lean_to == null:
		return
	var body := shell.session.body(CoopSession.HOST_ID)
	var back_cells := _back_cells(island.built.shelter_cells)
	var north: Vector2i = back_cells[back_cells.size() / 2] + Vector2i.UP
	assert_false(island.built.shelter_cells.has(north), "north of the hut")
	body.global_position = IslandLayout.cell_center(north)
	assert_true(DrawOrder.drawn_after(lean_to, body), "the roof is drawn over the player")
	assert_true(lean_to.get_rect().has_point(body.global_position - lean_to.global_position), "and covers where they stand")


## art-prop-polish D7 (owner Q12 (a)): the coast cay's watch post gets a ruined garita, standing on
## the post block's back edge as the lean-to stands on the hut's, centred on the block, its roof over
## the row north of it. It is drawing only: nothing in it collides, occludes or navigates, so every
## post cell is as walkable as without it. The post keeps today's corner-set shade.
func test_the_coast_cays_post_gets_the_garita_on_its_back_edge() -> void:
	var shell := _shell()
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	var island := shell.island
	assert_eq(island.layout.id, COAST)
	var post := island.built.shelter_cells
	assert_false(post.is_empty(), "the cay has its watch post")
	assert_not_null(ShelterArtData.standard().shelter_for(COAST), "shelter_art.tres names the garita for the cay")
	assert_false(ShelterArtData.standard().hut_shade.get(COAST, false), "the post keeps today's shade")
	var garita := _lean_to(island)
	assert_not_null(garita, "the cay's shelter is placed as %s" % SHELTER)
	if garita == null:
		return
	assert_eq(garita.scene_file_path, GARITA_PATH, "the garita")
	for node: Node in island.find_children("*", "", true, false):
		assert_ne(node.scene_file_path, LEAN_TO_PATH, "no lean-to on the cay")
	assert_true(garita.is_in_group(&"art_view"), "drawing only")
	assert_same(garita.get_parent(), island, "it sorts with the island's palms and the session")
	var back_edge: float = _back_row(post) * TILE
	assert_eq(garita.position, Vector2(_hut_centre_x(post), back_edge), "origin on the post's back edge, centred on the post")
	var rect: Rect2 = garita.get_rect()
	assert_eq(rect.size, Vector2(96, 80), "a post a sentry fits in (a-la-medida)")
	assert_eq(garita.position.y + rect.end.y, back_edge, "the frame stands on the back edge")
	assert_lte(garita.position.y + rect.position.y, back_edge - TILE, "its roof rises over the row north of the post")
	for node: Node in [garita] + garita.find_children("*", "", true, false):
		assert_false(node is CollisionObject2D or node is LightOccluder2D or node is NavigationRegion2D or node is TileMapLayer,
			"%s: nothing in the garita collides, occludes or navigates" % node.name)
	# Walkable as without it: a still solo player set on each post cell stays there after a step.
	var body := shell.session.body(CoopSession.HOST_ID)
	for cell: Vector2i in post:
		body.global_position = IslandLayout.cell_center(cell)
		body.intent = body.player_input.build_intent()
		body.advance(0.1)
		assert_lt(body.global_position.distance_to(IslandLayout.cell_center(cell)), 0.5, "%s stays walkable" % cell)

# --- art-prop-polish D5: a frond shelter, its post shadows and the hut's shade ------------------

## The roof band (a-la-medida): the frame's top rows, where only the thatch is drawn.
const ROOF_BAND_ROWS: int = 28
## The frame's size: a hut whose eave a grown person stands under.
const FRAME: Vector2i = Vector2i(80, 72)
## A column's eave: the first row from which the hut's dark inside goes on for this many rows.
const INSIDE_ROWS: int = 4
## The structures' dark tones: the back wall and the outline, never the thatch.
const DARK_TONES: PackedStringArray = ["222034", "45283c", "323c39"]
## The hut-shade rows of decals/shade.png (TerrainPaint.HUT_SHADE_ROW): one corner set per depth band.
const HUT_SHADE_ROW: int = 5
const SHADE_SOURCE: int = 1


func _frame() -> Image:
	var lean_to := (load(LEAN_TO_PATH) as PackedScene).instantiate() as Sprite2D
	var image: Image = ArtChecks.read_png(lean_to.texture.resource_path)
	lean_to.free()
	return image


func _opaque(image: Image, x: int, y: int) -> bool:
	return image.get_pixel(x, y).a > 0.0


## A closed roof (the spec's "A closed roof"): every column of the frame is opaque from its top down
## through the roof band, so nothing shows through the thatch or its corners.
func test_the_lean_to_is_a_huts_size_with_a_closed_roof() -> void:
	var image := _frame()
	assert_eq(image.get_size(), FRAME, "an 80x72 frame")
	var spanned: int = 0
	var holes: Array[String] = []
	for x: int in image.get_width():
		var top: int = -1
		for y: int in ROOF_BAND_ROWS:
			if top < 0 and _opaque(image, x, y):
				top = y
				spanned += 1
			elif top >= 0 and not _opaque(image, x, y):
				holes.append("(%d, %d)" % [x, y])
	assert_gt(spanned, 72, "the roof spans the frame")
	assert_eq(holes, [] as Array[String], "no transparent pixel inside the roof")


## A ragged eave: between the posts the thatch ends on no one row; tips hang 2 to 8 px below the
## shortest of it.
func test_the_lean_to_eave_is_ragged() -> void:
	var image := _frame()
	var lows: Array[int] = []
	for x: int in range(14, image.get_width() - 14):
		for y: int in range(ROOF_BAND_ROWS - 4, image.get_height() - INSIDE_ROWS):
			var inside: bool = true
			for down: int in INSIDE_ROWS:
				inside = inside and DARK_TONES.has(image.get_pixel(x, y + down).to_html(false))
			if inside:
				lows.append(y)
				break
	assert_gt(lows.size(), 40, "the dark inside shows under the eave")
	if lows.is_empty():
		return
	assert_between(lows.max() - lows.min(), 2, 8, "the tips hang below the eave: %s" % [lows])
	var tips: int = 0
	for index: int in range(1, lows.size()):
		if lows[index] >= lows.min() + 2 and lows[index - 1] < lows.min() + 2:
			tips += 1
	assert_gte(tips, 3, "at least three separate tips: %s" % [lows])


## a-la-medida: one shadow lies along the hut's whole foot, under it.
func test_the_lean_to_has_a_shadow_along_its_foot() -> void:
	var lean_to := (load(LEAN_TO_PATH) as PackedScene).instantiate() as Sprite2D
	add_child_autofree(lean_to)
	var shadows: Array[DropShadow] = []
	for child: Node in lean_to.get_children():
		if child is DropShadow:
			shadows.append(child as DropShadow)
	assert_eq(shadows.size(), 1, "one shadow")
	if shadows.is_empty():
		return
	assert_gte(shadows[0].texture.get_width(), FRAME.x - 16, "as wide as the hut's walls")
	assert_between(shadows[0].position.y, -4.0, 0.0, "at its foot, on the back edge")
	assert_true(shadows[0].show_behind_parent, "drawn under the hut, not over its foot")
	assert_true(shadows[0].visible)


## The 1-player test of art-prop-polish 5.1: on the sandbar built for one offline player, all 12
## shaded cells have a shade decal whose alpha is highest on its north rows; walked down each of the
## hut's columns the shade never darkens going south, and its first row under the roof is darkest.
func test_on_the_solo_sandbar_the_hut_shade_is_darkest_under_the_roof_and_fades_south() -> void:
	var shell := _shell()
	await wait_physics_frames(2)
	var island := shell.island
	var hut := island.built.shelter_cells
	assert_eq(hut.size(), 12, "the sandbar's 12 shaded hut cells")
	var decals := island.get_node_or_null(^"Terrain/Decals") as TileMapLayer
	assert_not_null(decals, "the decal layer")
	if decals == null:
		return
	var source := decals.tile_set.get_source(SHADE_SOURCE) as TileSetAtlasSource
	var sheet: Image = ArtChecks.read_png(source.texture.resource_path)
	var west: int = hut[0].x
	var east: int = hut[0].x
	for cell: Vector2i in hut:
		west = mini(west, cell.x)
		east = maxi(east, cell.x)
	for x: int in range(west, east + 1):
		var walk: Array[int] = []
		for y: int in range(_back_row(hut), _back_row(hut) + 3):
			var cell := Vector2i(x, y)
			assert_eq(decals.get_cell_source_id(cell), SHADE_SOURCE, "%s has a shade decal" % cell)
			var atlas: Vector2i = decals.get_cell_atlas_coords(cell)
			assert_true(source.has_tile(atlas), "%s: its tile %s exists" % [cell, atlas])
			assert_gte(atlas.y, HUT_SHADE_ROW, "%s takes the hut shade" % cell)
			if not source.has_tile(atlas):
				continue
			var tile: Image = sheet.get_region(Rect2i(atlas * 16, Vector2i(16, 16)))
			var rows: Array[int] = []
			for row: int in 16:
				rows.append(tile.get_pixel(8, row).a8)
			assert_eq(rows.max(), rows[0], "%s: highest on its north row" % cell)
			walk.append_array(rows)
		var sorted_walk: Array[int] = walk.duplicate()
		sorted_walk.sort()
		sorted_walk.reverse()
		assert_eq(walk, sorted_walk, "column %d: never darker going south" % x)
		assert_eq(walk.max(), walk[0], "column %d: darkest on the hut's north edge" % x)
