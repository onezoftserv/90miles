extends GutTest
## las-plumas: the rocky key's gull feathers (crafting-inventory "Gull feathers"; island-generation "The
## bird colony's feathers"; content-data "A loot row laid last"). The feathers are a material tagged as
## tinder (never fuel) with their own icon; the bird colony lays 4 of them among its nests, laid last
## with the pick-ups' dice, so on run seeds 1 to 40 every rocky key keeps every POI, pick-up, route and
## attempt it had without them; a row laid last that finds no room lays nothing and fails nothing; rows
## laid last move no starter (the mangrove's skiff), and a starter's own goes down round it; the quarry
## lays none; and one feather is the tinder of the fogatica, the bench's fire and the raft's stove. The
## 1-player case through the shell is in test_las_plumas_solo.gd.

const T := DataEnums.Terrain
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const CHAIN: StringName = &"rock_colony"
const COLONY: StringName = &"colonia_de_aves"
const FEATHERS: StringName = &"plumas"
const INDEX: int = 4
const SEEDS: int = 40
const COLONY_KEY: String = "pois/colonia_de_aves"
const MANGROVE: StringName = &"mangrove_maze"
const MANGROVE_INDEX: int = 3
const SKIFF: StringName = &"esquife_varado"
const SKIFF_ROUTE: StringName = &"esquife"
## el-escondite: the mangrove hideout's stash, itself a row laid last.
const HIDEOUT: StringName = &"escondite"
## la-nevera: the tour boat's cooler, laid last too, on its own dice after every shared row.
const COOLER: StringName = &"nevera"
## The later rows on their own dice: the board (la-caseta-caida), the cigars and the skiff's pump (las-rarezas), the ball (la-pelota).
const BOAT_LATE: Array[StringName] = [&"tabla_surf", &"habanos", &"bomba_achique", &"pelota"]

var catalog: ContentCatalog
var chain: ChainData
var shipped: PoiData
var _islands: Dictionary[int, GeneratedIsland] = {}
# Catalog keys a case swapped for a copy -> the shipped entry, put back after each case.
var _swapped: Dictionary[String, Resource] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	shipped = catalog.get_entry(&"pois", COLONY) as PoiData


func after_each() -> void:
	# A case that swapped the colony (or another POI) for a copy puts the shipped one back, whatever
	# happened.
	catalog._cache[COLONY_KEY] = shipped
	for key: String in _swapped:
		catalog._cache[key] = _swapped[key]
	_swapped.clear()
	NetManager.leave()


# The shipped rocky key (the colony) at island 4 for `seed_value`, kept for the file's cases.
func _island(seed_value: int) -> GeneratedIsland:
	if not _islands.has(seed_value):
		_islands[seed_value] = IslandGenerator.generate(seed_value, INDEX, chain)
	return _islands[seed_value]


# The same island with the colony's loot swapped for `loot` (the shipped colony is put back after).
func _island_with(seed_value: int, loot: Array[SpawnEntryData]) -> GeneratedIsland:
	var copy := shipped.duplicate() as PoiData
	copy.loot = loot
	catalog._cache[COLONY_KEY] = copy
	var island: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, chain)
	catalog._cache[COLONY_KEY] = shipped
	return island


static func _of(island: GeneratedIsland, id: StringName) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for spec: Dictionary in island.built.pickups:
		if spec["item_id"] == id:
			found.append(spec)
	return found


static func _others(island: GeneratedIsland, id: StringName) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for spec: Dictionary in island.built.pickups:
		if spec["item_id"] != id:
			found.append({"cell": spec["cell"], "item_id": spec["item_id"], "count": spec["count"], "respawn": spec["respawn"], "group": spec["group"]})
	return found


# The pick-ups laid with the island, before the rows laid last: all but the feathers, the mangrove
# hideout's stash (el-escondite) and the tour boat's cooler (la-nevera), which go down after the
# starters.
static func _early(island: GeneratedIsland) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for spec: Dictionary in _others(island, FEATHERS):
		if spec["group"] != HIDEOUT and spec["item_id"] != COOLER and not BOAT_LATE.has(spec["item_id"]):
			found.append(spec)
	return found


static func _anchor(island: GeneratedIsland, poi_id: StringName) -> Vector2i:
	for poi: Dictionary in island.pois:
		if poi["id"] == poi_id:
			return poi["anchor"]
	return Vector2i(-1, -1)


# Swaps POI `poi_id` for a copy whose loot gains `row` (put back by after_each).
func _with_late_row(poi_id: StringName, row: SpawnEntryData) -> void:
	var key: String = "pois/%s" % poi_id
	var original := catalog.get_entry(&"pois", poi_id) as PoiData
	if not _swapped.has(key):
		_swapped[key] = original
	var copy := original.duplicate() as PoiData
	copy.loot = original.loot.duplicate()
	copy.loot.append(row)
	catalog._cache[key] = copy


# A fixture row laid last: `units` feathers, one to a cell, on any land within `reach` tiles.
static func _late_row(units: int, reach: int) -> SpawnEntryData:
	var row := SpawnEntryData.new()
	row.ref_id = FEATHERS
	row.count = Vector2i(units, units)
	row.within_tiles = reach
	row.group = &"fixture"
	row.laid_last = true
	return row


func _eggs_row() -> SpawnEntryData:
	for entry: SpawnEntryData in shipped.loot:
		if entry.ref_id == &"bird_eggs":
			return entry
	return null


func _feathers_row() -> SpawnEntryData:
	for entry: SpawnEntryData in shipped.loot:
		if entry.ref_id == FEATHERS:
			return entry
	return null


# --- the item --------------------------------------------------------------------------------------

func test_the_feathers_are_a_tinder_and_never_a_fuel() -> void:
	var item := catalog.get_entry(&"items", FEATHERS) as ItemData
	assert_not_null(item, "the feathers load")
	if item == null:
		return
	assert_eq(item.name_es, "Plumas de gaviota")
	assert_eq(item.name_en, "Gull feathers")
	assert_eq(item.short_name_es, "plumas")
	assert_eq(item.short_name_en, "feathers")
	assert_eq(item.category, ItemData.Category.MATERIAL)
	assert_true(item.tags.has(DataEnums.ItemTag.TINDER), "one feather is the tinder a fire asks for")
	assert_true(item.tags.has(DataEnums.ItemTag.MATERIAL))
	assert_false(item.tags.has(DataEnums.ItemTag.FUEL), "it flashes and is gone: no fuel (design D2)")
	assert_false(item.tags.has(DataEnums.ItemTag.FOOD), "no gull takes it for food")
	assert_eq(item.stack_size, 10)
	assert_almost_eq(item.weight, 0.1, 0.0001)
	assert_true(item.uses.is_empty(), "no use of its own")
	assert_true(item.pickup_effects.is_empty(), "no risk in taking it")
	assert_true(item.description_es.contains("peste a pluma quemá"), "the stink, in the Cuban voice")
	assert_true(item.description_en.contains("burned-feather stink"))
	assert_not_null(item.sprite, "its icon")
	if item.sprite != null:
		assert_eq(Vector2i(item.sprite.get_width(), item.sprite.get_height()), Vector2i(16, 16))


# --- the colony's row ------------------------------------------------------------------------------

func test_the_colony_lays_four_feathers_last() -> void:
	var row := _feathers_row()
	assert_not_null(row, "the colony has a feathers row")
	if row == null:
		return
	assert_eq(row.kind, SpawnEntryData.Kind.ITEM)
	assert_eq(row.count, Vector2i(4, 4))
	assert_eq(row.per_cell, 1)
	assert_eq(row.on_terrain, [T.CLIFF, T.ROCK] as Array[DataEnums.Terrain])
	assert_eq(row.within_tiles, 4)
	assert_eq(row.apart_tiles, 1)
	assert_eq(row.group, &"plumas", "a group of their own")
	assert_eq(row.respawn, DataEnums.RespawnTrigger.DAILY, "back each dawn, as the eggs")
	assert_true(row.laid_last, "laid after every other pick-up")
	var eggs := _eggs_row()
	assert_not_null(eggs, "the eggs' row stays")
	if eggs != null:
		assert_false(eggs.laid_last, "the eggs are laid where they always were")
		assert_eq(eggs.count, Vector2i(6, 6))
		assert_eq(eggs.group, &"colonia")
	assert_eq(PoiPlacer._reach(shipped), 4, "the row laid last does not widen the colony's reach")


func test_forty_rocky_keys_hold_four_feathers_among_the_nests() -> void:
	for seed_value: int in range(1, SEEDS + 1):
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: not the fallback island" % seed_value)
		var anchor := _anchor(island, COLONY)
		assert_ne(anchor, Vector2i(-1, -1), "seed %d: the colony stands" % seed_value)
		var feathers := _of(island, FEATHERS)
		assert_eq(feathers.size(), 4, "seed %d: four feather pick-ups" % seed_value)
		var cells: Dictionary[Vector2i, int] = {}
		for spec: Dictionary in island.built.pickups:
			cells[spec["cell"]] = int(cells.get(spec["cell"], 0)) + 1
		for spec: Dictionary in feathers:
			var cell: Vector2i = spec["cell"]
			assert_eq(int(spec["count"]), 1, "seed %d: one feather to a pick-up" % seed_value)
			assert_lte(PoiPlacer._squared(cell, anchor), 16, "seed %d: %s within 4 tiles of the colony" % [seed_value, cell])
			assert_true([T.CLIFF, T.ROCK].has(island.built.terrain.terrain_at(cell)), "seed %d: %s on cliff top or rock" % [seed_value, cell])
			assert_eq(cells[cell], 1, "seed %d: %s holds no other pick-up" % [seed_value, cell])
			assert_eq(spec["group"], &"plumas")
			assert_eq(int(spec["respawn"]), DataEnums.RespawnTrigger.DAILY)


func test_nothing_else_on_the_key_moves() -> void:
	var eggs := _eggs_row()
	assert_not_null(eggs)
	if eggs == null:
		return
	for seed_value: int in range(1, SEEDS + 1):
		var with_feathers := _island(seed_value)
		var without := _island_with(seed_value, [eggs] as Array[SpawnEntryData])
		assert_eq(_of(without, FEATHERS).size(), 0, "seed %d: the bare colony lays no feather" % seed_value)
		assert_eq(with_feathers.attempts, without.attempts, "seed %d: the same attempt" % seed_value)
		assert_eq(with_feathers.fallback, without.fallback, "seed %d" % seed_value)
		assert_eq(with_feathers.pois, without.pois, "seed %d: every POI where it was" % seed_value)
		assert_eq(with_feathers.layout.route_ids, without.layout.route_ids, "seed %d: the same routes" % seed_value)
		assert_eq(_others(with_feathers, FEATHERS), _others(without, FEATHERS), "seed %d: every other pick-up where it was" % seed_value)
		assert_eq(with_feathers.report["terrain"], without.report["terrain"], "seed %d: the same ground" % seed_value)


func test_a_row_laid_last_with_no_room_lays_nothing_and_fails_nothing() -> void:
	var eggs := _eggs_row()
	assert_not_null(eggs)
	if eggs == null:
		return
	# A fixture row the rock cannot hold: grass on mangrove, which no rocky key has.
	var nowhere := SpawnEntryData.new()
	nowhere.ref_id = &"dry_grass"
	nowhere.count = Vector2i(3, 3)
	nowhere.on_terrain = [T.MANGROVE] as Array[DataEnums.Terrain]
	nowhere.within_tiles = 4
	nowhere.group = &"fixture"
	nowhere.laid_last = true
	for seed_value: int in range(1, 6):
		var island := _island_with(seed_value, [eggs, nowhere] as Array[SpawnEntryData])
		var bare := _island_with(seed_value, [eggs] as Array[SpawnEntryData])
		assert_false(island.fallback, "seed %d: the island stands" % seed_value)
		assert_eq(island.attempts, bare.attempts, "seed %d: the row cost no attempt" % seed_value)
		assert_eq(_of(island, &"dry_grass").size(), 0, "seed %d: nothing of the row was laid" % seed_value)
		assert_eq(island.pois, bare.pois, "seed %d" % seed_value)


func test_rows_laid_last_move_no_starter() -> void:
	# The mangrove's skiff is a starter: it stands after the island's pick-ups, on the roots. Every
	# POI the mangrove places gains a wide row laid last; the skiff, every POI and every attempt stay
	# where they were, because the late rows go down after the starters.
	var mangrove := catalog.get_entry(&"chains", MANGROVE) as ChainData
	assert_not_null(mangrove)
	if mangrove == null:
		return
	var bare: Dictionary[int, GeneratedIsland] = {}
	for seed_value: int in range(1, 11):
		bare[seed_value] = IslandGenerator.generate(seed_value, MANGROVE_INDEX, mangrove)
	for poi_id: StringName in [&"hamaca_dura", &"cangrejal", &"ostionera", &"palm_grove", &"lancha_turistica"] as Array[StringName]:
		_with_late_row(poi_id, _late_row(60, 16))
	var laid: int = 0
	for seed_value: int in range(1, 11):
		var before: GeneratedIsland = bare[seed_value]
		var island: GeneratedIsland = IslandGenerator.generate(seed_value, MANGROVE_INDEX, mangrove)
		assert_false(island.fallback, "seed %d: the island stands" % seed_value)
		assert_eq(island.attempts, before.attempts, "seed %d: the same attempt" % seed_value)
		assert_eq(island.pois, before.pois, "seed %d: every POI where it was" % seed_value)
		assert_true(island.layout.route_starts.has(SKIFF_ROUTE), "seed %d: the skiff stands" % seed_value)
		assert_eq(island.layout.route_starts, before.layout.route_starts, "seed %d: every starter where it was" % seed_value)
		assert_eq(island.layout.route_start_pois, before.layout.route_start_pois, "seed %d" % seed_value)
		# el-escondite (2026-12-15): the hideout's stash is itself laid last, after these wide rows and
		# with the same dice, so they may push it; la-nevera (2026-12-16): the tour boat's cooler goes
		# down after them on its own dice, so they may push it too. Every pick-up laid with the island
		# stays.
		assert_eq(_early(island), _early(before), "seed %d: every other pick-up where it was" % seed_value)
		laid += _of(island, FEATHERS).size()
	assert_gt(laid, 100, "the late rows were laid (%d pick-ups)" % laid)


func test_a_starters_own_row_laid_last_goes_down_round_it() -> void:
	var mangrove := catalog.get_entry(&"chains", MANGROVE) as ChainData
	assert_not_null(mangrove)
	if mangrove == null:
		return
	var bare: Dictionary[int, GeneratedIsland] = {}
	for seed_value: int in range(1, 6):
		bare[seed_value] = IslandGenerator.generate(seed_value, MANGROVE_INDEX, mangrove)
	_with_late_row(SKIFF, _late_row(3, 3))
	for seed_value: int in range(1, 6):
		var island: GeneratedIsland = IslandGenerator.generate(seed_value, MANGROVE_INDEX, mangrove)
		var skiff: Vector2i = island.layout.route_starts.get(SKIFF_ROUTE, Vector2i(-1, -1))
		assert_eq(skiff, bare[seed_value].layout.route_starts.get(SKIFF_ROUTE, Vector2i(-2, -2)), "seed %d: its own row does not move the skiff" % seed_value)
		var feathers := _of(island, FEATHERS)
		assert_gt(feathers.size(), 0, "seed %d: the skiff's row was laid" % seed_value)
		for spec: Dictionary in feathers:
			assert_lte(PoiPlacer._squared(spec["cell"], skiff), 9, "seed %d: %s round the skiff" % [seed_value, spec["cell"]])


func test_the_quarry_lays_no_feathers() -> void:
	var quarry: ChainVariantData = chain.variant(&"cantera")
	assert_not_null(quarry, "the rocky key has its quarry")
	if quarry == null:
		return
	for seed_value: int in range(1, 11):
		var island: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, chain, null, Callable(), quarry)
		assert_eq(_anchor(island, COLONY), Vector2i(-1, -1), "seed %d: no colony on the quarry" % seed_value)
		assert_eq(_of(island, FEATHERS).size(), 0, "seed %d: no feather" % seed_value)


# --- a feather as tinder ---------------------------------------------------------------------------

# A lone body on bare rock, carrying nothing.
func _body_on_rock() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	var grid := GridTerrain.new()
	grid.default_terrain = T.ROCK
	body.terrain = grid
	body.position = IslandLayout.cell_center(Vector2i(4, 4))
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)
	return body


func test_one_feather_lights_a_fogatica() -> void:
	NetManager.start_solo()
	var body := _body_on_rock()
	var recipe := catalog.get_entry(&"recipes", &"small_fire") as RecipeData
	body.inventory.add(&"driftwood", 2)
	assert_false(body.crafter.can_craft(recipe), "no tinder yet")
	body.inventory.add(FEATHERS, 1)
	assert_eq(body.inventory.count_tag(DataEnums.ItemTag.TINDER), 1, "a feather counts as tinder")
	assert_true(body.crafter.can_craft(recipe), "2 driftwood and a feather")
	assert_eq(body.crafter.ground_recipe(body.global_position), recipe, "the fogatica is offered on rock")
	var made := body.crafter.make_on_ground(body.global_position)
	assert_true(made is Fire, "a fogatica stands")
	assert_eq(body.inventory.count_id(FEATHERS), 0, "the feather is spent")
	assert_eq(body.inventory.count_id(&"driftwood"), 0)


func test_a_feather_is_the_bench_fires_tinder() -> void:
	NetManager.start_solo()
	var body := _body_on_rock()
	var recipe := catalog.get_entry(&"recipes", &"fire") as RecipeData
	body.inventory.add(&"driftwood", 3)
	body.inventory.add(FEATHERS, 1)
	# The bench list's tinder line counts the tag (CraftList._detail_lines): "1/1 Yesca", not dimmed.
	for tag: DataEnums.ItemTag in recipe.input_tags:
		assert_eq(tag, DataEnums.ItemTag.TINDER)
		assert_gte(body.inventory.count_tag(tag), recipe.input_tags[tag], "the tinder line is full")
	assert_true(body.crafter.can_craft(recipe), "3 driftwood and a feather make the fogata")


func test_the_stove_lights_with_a_stick_and_a_feather() -> void:
	NetManager.start_solo()
	var body := _body_on_rock()
	var stove := RaftStove.new()
	add_child_autofree(stove)
	body.inventory.add(&"driftwood", 1)
	assert_false(stove.can_light(body), "a stick alone")
	body.inventory.add(FEATHERS, 1)
	assert_true(stove.can_light(body), "a stick and a feather")
	assert_true(stove.light_by(body))
	assert_true(stove.lit)
	assert_eq(body.inventory.count_id(FEATHERS), 0, "the feather is spent")
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
