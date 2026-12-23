extends GutTest
## bajo-techo (survival-meters "The inside of a building is data"): on every island with a building, each cell where its
## picture shows a grown person inside is under a roof to whoever stands on it, at high tide and at low, and no
## cell is that the picture barely reaches. The pictures are read as the game stands them, pixel by pixel, so a building
## drawn anew at another size fails here until its `inside` says so. And nothing that places, grows,
## hides or paints reads that ground: every island stands as it stood. Each island is built for 1 player.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TILE: float = 16.0
## A grown person as drawn (docs/ART_RULES.md): how tall, and how wide without their arms.
const PERSON := Vector2(12.0, 28.0)
## Somebody the picture covers this much of is seen inside it.
const SEEN_INSIDE: float = 0.5
## Somebody it covers less of than this is seen standing outside it.
const SEEN_OUTSIDE: float = 0.25
## The dressed roofs, which people also stand under, in front of the picture: a cell round their anchor.
const DRESSED: Array[String] = ["rancho", "parada"]
## The buildings that roof no cell of the layout: their data alone says where a person is under them.
const SHEDS: Array[String] = ["planta_electrica", "escondite"]
## Island id, journey index, run seed and variant: every building the game draws, the seeds chosen so that
## the starters with a roof (the rental shack, the yacht club's shed) and the dressed roofs (the camp's tarp,
## the bus stop, once on sand and once on rock) stand.
const PLACES: Array[Array] = [
	[&"sandbar", 1, 3, &"", ["Shelter", "rancho"]],
	[&"sandbar", 1, 3, &"gemelos", ["Shelter"]],
	[&"cayo_sin_norte", 7, 3, &"", ["Shelter"]],
	[&"coast_cay", 2, 3, &"", ["Shelter", "rancho"]],
	[&"coast_cay", 2, 3, &"caserio", ["Shelter", "Shelter2", "Shelter3"]],
	[&"reef_traps", 3, 2, &"", ["parada"]],
	[&"reef_traps", 3, 7, &"", ["parada"]],
	[&"reef_traps", 3, 10, &"", ["rancho"]],
	[&"mangrove_maze", 3, 5, &"", ["caseta_alquiler", "escondite"]],
	[&"lighthouse_caridad", 4, 3, &"", ["Shelter"]],
	[&"lighthouse_caridad", 4, 3, &"apagado", ["Shelter"]],
	[&"rock_colony", 4, 3, &"", ["cueva_de_la_radio"]],
	[&"storm_family", 5, 3, &"", ["Shelter"]],
	[&"storm_family", 5, 3, &"hotel", ["Shelter", "caseta_alquiler", "planta_electrica"]],
	[&"wreck_freighter", 5, 3, &"", ["Tarp", "Deckhouse"]],
	[&"wreck_freighter", 5, 6, &"yates", ["Shelter"]],
]

# Each picture's pixels, by path.
var _images: Dictionary[String, Image] = {}


func after_each() -> void:
	ChainVariants.unpin_all()


func _layout(place: Array) -> IslandLayoutData:
	ChainVariants.unpin_all()
	ChainVariants.pin(place[0], place[3])
	return IslandSource.resolve(place[0], place[1], place[2])["layout"]


func _name(place: Array) -> String:
	return "%s:%s seed %d" % [place[0], place[3], place[2]]


# The island's buildings as it stands them, by name: its shelters (a ship's pieces) and the upright decor that
# stands over a roofed cell, is dressed as one, or is a shed.
func _buildings(island: SandbarIsland) -> Dictionary[String, Sprite2D]:
	var found: Dictionary[String, Sprite2D] = {}
	for child: Node in island.get_children():
		if not String(child.name).begins_with(SandbarIsland.SHELTER_NAME):
			continue
		if child is Sprite2D:
			found[String(child.name)] = child as Sprite2D
			continue
		for piece: Node in child.get_children():
			if piece is Sprite2D:
				found[String(piece.name)] = piece as Sprite2D
	for piece: Node in island.get_node("Decor/%s" % DecorView.PIECES_NAME).get_children():
		if not piece is Sprite2D or (piece as Sprite2D).texture == null:
			continue
		for entry: Dictionary in island.built.decor:
			var id := String(entry["decor_id"])
			if String(piece.name) == "%s_%d_%d" % [id, entry["cell"].x, entry["cell"].y] and (island.built.hut_cells.has(entry["cell"]) or SHEDS.has(id) or DRESSED.has(id)):
				found[id] = piece as Sprite2D
	return found


# How much of a person standing in the middle of `cell`, behind the picture's foot, `building` covers, 0 to 1.
func _covered(building: Sprite2D, cell: Vector2i) -> float:
	var feet: Vector2 = IslandLayout.cell_center(cell)
	var rect: Rect2 = building.get_rect()
	var corner: Vector2 = building.global_position + rect.position
	if feet.y + SeeThrough.BEHIND_PX > building.global_position.y + rect.end.y or absf(feet.x - corner.x - rect.size.x / 2.0) > rect.size.x:
		return 0.0
	var path: String = building.texture.resource_path
	if not _images.has(path):
		_images[path] = ArtChecks.read_png(path)
	var image: Image = _images[path]
	var hit: int = 0
	for y: int in int(PERSON.y):
		for x: int in int(PERSON.x):
			var at := Vector2i((feet + Vector2(x - PERSON.x / 2.0, -y - 1.0) - corner).floor())
			if at.x >= 0 and at.y >= 0 and at.x < image.get_width() and at.y < image.get_height() and image.get_pixelv(at).a > 0.5:
				hit += 1
	return hit / (PERSON.x * PERSON.y)


func test_whoever_is_seen_inside_a_building_is_under_its_roof() -> void:
	for place: Array in PLACES:
		var island := ISLAND_SCENE.instantiate() as SandbarIsland
		island.layout = _layout(place)
		# The ground's paint is no part of this.
		for view: String in ["Terrain", "Growth", "Wildlife"]:
			island.get_node(view).free()
		add_child(island)
		var ground: GridTerrain = island.built.terrain
		var buildings: Dictionary[String, Sprite2D] = _buildings(island)
		for wanted: String in place[4]:
			assert_true(buildings.has(wanted), "%s stands %s: %s" % [_name(place), wanted, buildings.keys()])
		var under: Array[Vector2i] = []
		for entry: Dictionary in island.built.decor:
			if DRESSED.has(String(entry["decor_id"])):
				under.append(entry["cell"])
		_check(place, "high", ground, buildings, under)
		# The low tide's beach, as TideKeeper paints it: the noon of every day comes with the tide out.
		for cell: Vector2i in TideBand.cells(island.built, TideTuning.standard().band_tiles):
			ground.cells[cell] = DataEnums.Terrain.BEACH
		_check(place, "low", ground, buildings, under)
		remove_child(island)
		island.free()


# Whoever `buildings` show inside is under a roof on `ground` as it is now, and nobody else is. `under` has the
# anchors of the dressed roofs.
func _check(place: Array, tide: String, ground: GridTerrain, buildings: Dictionary[String, Sprite2D], under: Array[Vector2i]) -> void:
	var most: Dictionary[Vector2i, float] = {}
	var open: Array[String] = []
	for id: String in buildings:
		var building: Sprite2D = buildings[id]
		var from := Vector2i(((building.global_position + building.get_rect().position) / TILE).floor())
		var to := Vector2i(((building.global_position + building.get_rect().end) / TILE).ceil())
		for y: int in range(from.y, to.y + 1):
			for x: int in range(from.x - 1, to.x + 2):
				var cell := Vector2i(x, y)
				var share: float = _covered(building, cell)
				most[cell] = maxf(most.get(cell, 0.0), share)
				var kind: DataEnums.Terrain = ground.terrain_at(cell)
				if share >= SEEN_INSIDE and IslandLayout.WALKABLE.has(kind) and not TerrainQuery.is_water(kind) and not ground.is_indoors(cell):
					open.append("%s at %s" % [id, cell])
	assert_eq(open, [] as Array[String], "%s, %s tide: drawn inside, and out in the sun and the rain" % [_name(place), tide])
	var stray: Array[Vector2i] = []
	for cell: Vector2i in ground.indoors:
		if most.get(cell, 0.0) < SEEN_OUTSIDE and not under.any(func(anchor: Vector2i) -> bool: return maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)) <= 1):
			stray.append(cell)
	assert_eq(stray, [] as Array[Vector2i], "%s, %s tide: no roof over who is drawn outside" % [_name(place), tide])


## The one house rule on both sides: what a hand-drawn island's hut covers, and what a place's house does. A
## roof wider than a house's is as wide as its picture: nobody beside it is inside.
func test_a_house_is_one_size_everywhere() -> void:
	var ours: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in IslandLayout.cells_inside(_roof(3)):
		ours[cell] = true
	var theirs: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in IslandLayout._cells_in(PoiData.INSIDE_A_HOUSE, Vector2i.ZERO):
		theirs[cell] = true
	for cell: Vector2i in theirs:
		assert_true(ours.has(cell), "%s" % cell)
	assert_eq(ours.size(), theirs.size())
	for width: int in [4, 5]:
		var wide: Array[Vector2i] = IslandLayout.cells_inside(_roof(width))
		assert_eq(wide.size(), width * IslandLayout.HOUSE_ROWS, "%d cells wide" % width)
		assert_true(wide.all(func(cell: Vector2i) -> bool: return cell.x >= -1 and cell.x < width - 1), "%d cells wide" % width)


# Three rows of roof, `width` cells wide, with their second cell at the origin.
func _roof(width: int) -> Array[Vector2i]:
	var roof: Array[Vector2i] = []
	for y: int in range(-1, 2):
		for x: int in range(-1, width - 1):
			roof.append(Vector2i(x, y))
	return roof


## No place, person, growth, tide, hideout or paint looks at it, so a seed's island is the one it was.
func test_nothing_is_placed_by_the_ground_inside_a_building() -> void:
	for place: Array in [PLACES[0], PLACES[4], PLACES[8], PLACES[13]]:
		var layout: IslandLayoutData = _layout(place)
		var with_it: IslandLayout = IslandLayout.build(layout)
		var without: IslandLayout = IslandLayout.build(layout)
		assert_false(with_it.terrain.indoors.is_empty(), "%s has a building" % _name(place))
		without.terrain.indoors.clear()
		for cell: Vector2i in with_it.terrain.indoors:
			assert_false(with_it.hut_cells.has(cell) or with_it.terrain.is_roofed(cell), "%s: %s is no cell of the roof" % [_name(place), cell])
		var facts: Array[Array] = []
		for built: IslandLayout in [with_it, without]:
			var paint := TerrainPaint.of(built.terrain, layout, built)
			paint.work()
			facts.append([
				built.pickups, built.decor, built.hut_cells, built.shelter_cells, built.terrain.shaded, built.taken_cells(),
				NpcPlacement.free_cells(built), NpcPlacement.hidden_cells(built), built.hiding_spots(SecretTuning.standard()),
				TideBand.cells(built, TideTuning.standard().band_tiles), TideBand.cave_cells(built),
				BuriedCaches.pick_cells(built, BuriedCacheTable.standard(), 7),
				paint.growth, paint.tiles,
			])
		assert_eq(facts[0], facts[1], "%s stands the same" % _name(place))


## The peers build an island from its text, so they agree on who is under a roof.
func test_the_text_of_an_island_brings_the_same_roofs() -> void:
	for place: Array in [PLACES[7], PLACES[13]]:
		ChainVariants.unpin_all()
		ChainVariants.pin(place[0], place[3])
		var resolved: Dictionary = IslandSource.resolve(place[0], place[1], place[2])
		var read: IslandLayoutData = IslandSource.layout_from_text(IslandSource.text_of(resolved))
		assert_not_null(read, _name(place))
		if read != null:
			assert_eq(IslandLayout.build(read).terrain.indoors, IslandLayout.build(resolved["layout"]).terrain.indoors, _name(place))
