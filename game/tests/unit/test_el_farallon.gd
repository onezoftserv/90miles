extends GutTest
## el-farallon (art-pass "Stone that is not laid in squares", "The cave's chamber is one hollow"): the
## bare rock, the broken cliff and the pebbles run on from cell to cell and end over the bare rock
## between them, not along the squares of the grid; the cave's chamber has one rim round all its cells
## and shows the water coming; and exactly one player, offline, sees them so on the rocky key while the
## ground under them stays what it was.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"rock_colony"
const TILE: int = 16
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const NW: int = TerrainArt.NW
const NE: int = TerrainArt.NE
const SW: int = TerrainArt.SW
const SE: int = TerrainArt.SE
var settings_path: String = UserTmp.path("test_el_farallon_settings.cfg")


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- the stone grounds ---------------------------------------------------------------------------

# Bare rock to x 3, cliff on x 4 to 6, the sea from x 7.
func _brink() -> GridTerrain:
	var ground := GridTerrain.new()
	ground.default_terrain = T.ROCK
	ground.fill_rect(Rect2i(-4, -4, 24, 24), T.ROCK)
	ground.fill_rect(Rect2i(4, -4, 3, 24), T.CLIFF)
	ground.fill_rect(Rect2i(7, -4, 10, 24), T.DEEP)
	return ground


func test_the_cliff_ends_over_the_rock_and_runs_on_to_the_sea() -> void:
	var ground := _brink()
	assert_eq(TerrainArt.own_kind_mask(Vector2i(4, 5), ground), NE | SE, "beside the rock: teeth on the sea's side only")
	assert_eq(TerrainArt.own_kind_mask(Vector2i(5, 5), ground), TerrainArt.FULL, "teeth all over")
	assert_eq(TerrainArt.own_kind_mask(Vector2i(6, 5), ground), TerrainArt.FULL, "the sea does not wear them off")
	var look: InlandLook = TerrainArt.data().inland_of(T.CLIFF)
	var rows: Dictionary[int, bool] = {}
	for y: int in 12:
		var tile: Dictionary = TerrainArt.tile(TerrainArt.PLAIN, Vector2i(4, y), &"test", ground, [] as Array[Vector2i])
		assert_eq(tile[&"source"], look.source, "the cliff's own sheet")
		assert_eq((tile[&"atlas"] as Vector2i).x, NE | SE)
		assert_eq(tile, TerrainArt.tile(TerrainArt.PLAIN, Vector2i(4, y), &"test", ground, [] as Array[Vector2i]), "the same on every build")
		rows[(tile[&"atlas"] as Vector2i).y] = true
	assert_gt(rows.size(), 2, "and not one tile over and over")


func test_pebbles_beside_the_cliff_leave_bare_rock_between() -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = T.SHINGLE
	ground.fill_rect(Rect2i(-4, -4, 20, 20), T.SHINGLE)
	ground.fill_rect(Rect2i(4, -4, 12, 20), T.CLIFF)
	assert_eq(TerrainArt.own_kind_mask(Vector2i(3, 5), ground), NW | SW)
	assert_eq(TerrainArt.own_kind_mask(Vector2i(4, 5), ground), NE | SE)


func test_the_sheets_are_whole_and_bare_rock_is_the_same_rock_in_all() -> void:
	var rock: Image = ArtChecks.read_png("res://assets/art/terrain/penon.png")
	var bare: Array[PackedByteArray] = []
	for row: int in 6:
		bare.append(rock.get_region(Rect2i(0, row * TILE, TILE, TILE)).get_data())
	for id: StringName in [&"penon", &"farallon", &"chinas"] as Array[StringName]:
		var sheet: Image = ArtChecks.read_png("res://assets/art/terrain/%s.png" % id)
		assert_eq(sheet.detect_alpha(), Image.ALPHA_NONE, "%s has no hole" % id)
		for row: int in 6:
			assert_true(bare.has(sheet.get_region(Rect2i(0, row * TILE, TILE, TILE)).get_data()), "%s row %d: with no corner of its own it is the bare rock" % [id, row])
			assert_false(bare.has(sheet.get_region(Rect2i(15 * TILE, row * TILE, TILE, TILE)).get_data()), "%s row %d: with all four it is not" % [id, row])


# --- the cave's chamber --------------------------------------------------------------------------

func test_a_chambers_cell_knows_where_the_hollow_goes_on() -> void:
	var cells: Array[Vector2i] = [Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(5, 4)]
	assert_eq(TideKeeper.chamber_sides(Vector2i(3, 3), cells), 2, "east")
	assert_eq(TideKeeper.chamber_sides(Vector2i(4, 3), cells), 2 | 8, "east and west")
	assert_eq(TideKeeper.chamber_sides(Vector2i(5, 3), cells), 4 | 8, "south and west")
	assert_eq(TideKeeper.chamber_sides(Vector2i(5, 4), cells), 1, "north")
	assert_eq(TideKeeper.chamber_sides(Vector2i(9, 9), [Vector2i(9, 9)] as Array[Vector2i]), 0, "alone")


func test_the_hollow_is_open_where_it_goes_on_and_rounded_where_it_ends() -> void:
	var sheet: Image = StructureArtData.standard().tide_chamber.get_image()
	for sides: int in 16:
		for row: int in 2:
			var tile: Image = sheet.get_region(Rect2i(sides * TILE, row * TILE, TILE, TILE))
			var ends: Dictionary[int, Vector2i] = {1: Vector2i(8, 0), 2: Vector2i(15, 8), 4: Vector2i(8, 15), 8: Vector2i(0, 8)}
			for side: int in ends:
				var there: Color = tile.get_pixelv(ends[side])
				if sides & side:
					assert_true(there.a == 1.0 and there != Color("9badb7"), "sides %d row %d: no rim across the hollow at side %d" % [sides, row, side])
				else:
					assert_true(there.a == 0.0 or there == Color("9badb7"), "sides %d row %d: the rock's rim at side %d" % [sides, row, side])
			if sides & 9 == 0:
				assert_eq(tile.get_pixel(0, 0).a, 0.0, "sides %d: the corner is the rock's" % sides)


# --- one player, offline -------------------------------------------------------------------------

func test_alone_and_offline_the_rocky_key_shows_its_stone_and_keeps_its_ground() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	ChainVariants.pin(CHAIN, &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	assert_eq(shell.travel.history.current_id(), CHAIN)
	if shell.travel.history.current_id() != CHAIN:
		return
	assert_eq(multiplayer.get_peers().size(), 0, "nobody else")
	var view := shell.island.find_children("*", "TerrainView", true, false)[0] as TerrainView
	view.settle()
	var plain := view.find_child("Plain", true, false) as TileMapLayer
	var built: IslandLayout = shell.island.built
	var seen: Dictionary[int, int] = {}
	var fades: int = 0
	for cell: Vector2i in plain.get_used_cells():
		var source: int = plain.get_cell_source_id(cell)
		seen[source] = seen.get(source, 0) + 1
		if source == TerrainArt.data().inland_of(T.CLIFF).source:
			assert_eq(built.terrain.terrain_at(cell), T.CLIFF, "%s: teeth are drawn on the cliff alone" % cell)
			fades += 1 if plain.get_cell_atlas_coords(cell).x != TerrainArt.FULL else 0
	for kind: T in [T.ROCK, T.CLIFF, T.SHINGLE] as Array[T]:
		assert_gt(seen.get(TerrainArt.data().inland_of(kind).source, 0), 10, "%s is on the island" % kind)
	assert_gt(fades, 10, "the brink ends over the rock")
	assert_eq(shell.island.built.terrain.cells, IslandLayout.build(shell.island.layout).terrain.cells, "drawing only: the ground is as generated")
