extends GutTest
## el-casco-por-dentro (island-generation "The freighter's hull", "Loot in a ship's rooms"; player-movement
## "Bulkheads stop a step", "Rotten deck plates"; creatures-ai "Creatures and bulkheads"): the ship lies
## on every seed as her plan draws her, both ends open and every room reached on foot, her loot in its
## rooms; a bulkhead stops a step and lets it slide, and nothing else does; no grid, no building and
## nothing dropped goes through or into one; the plan and the deck's tuning refuse what cannot work.
## The 1-player cases through the shell are in test_el_casco_por_dentro_solo.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]
const ROOMS: Array[StringName] = [&"campamento", &"cocina", &"camarote", &"pasillo", &"bodega", &"pasarela"]
const TILE: float = 16.0
const FRAME_S: float = 1.0 / 60.0

var chain: ChainData
var plan: HullPlanData
var _made: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	chain = GameState.content.get_entry(&"chains", CHAIN) as ChainData
	plan = chain.hull


func _island(seed_value: int) -> GeneratedIsland:
	if not _made.has(seed_value):
		_made[seed_value] = IslandGenerator.generate(seed_value, 5, chain)
	return _made[seed_value]


func _origin(island: GeneratedIsland) -> Vector2i:
	return plan.origin_from(island.layout.poi_cells[HULL])


# A room of beach 6×6 cells (1..6), a wall round it, and a wall cell at (4, 3).
func _walled() -> GridTerrain:
	var ground := GridTerrain.new()
	for y: int in 8:
		for x: int in 8:
			var rim: bool = x == 0 or y == 0 or x == 7 or y == 7
			ground.cells[Vector2i(x, y)] = T.BULKHEAD if rim or Vector2i(x, y) == Vector2i(4, 3) else T.BEACH
	return ground


func test_the_plan_is_sound() -> void:
	assert_not_null(plan, "the chain has its ship")
	assert_eq(plan.problems(), PackedStringArray())
	assert_eq(plan.size(), Vector2i(24, 11))
	for room: StringName in ROOMS:
		assert_gt(plan.cells_of(room).size(), 0, "%s has cells" % room)
	for x: int in [11, 12, 13]:
		for y: int in [4, 5]:
			assert_eq(plan.glyph_at(Vector2i(x, y)), HullPlanData.ROTTEN, "the passage is rotten across at %d,%d" % [x, y])


func test_a_broken_plan_says_so() -> void:
	var bad := HullPlanData.new()
	assert_eq(bad.problems().size(), 1, "no rows")
	bad.rows = PackedStringArray(["##x", "##"])
	bad.spots = {&"sign": Vector2i(9, 9)}
	bad.ground_rooms = [&"nowhere"] as Array[StringName]
	var said: String = "\n".join(bad.problems())
	for word: String in ["row 1", "no room", "nowhere", "no anchor", "not on the ship"]:
		assert_string_contains(said, word)


func test_the_ship_lies_as_drawn_on_every_seed() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: generated" % seed_value)
		var ground: GridTerrain = island.built.terrain
		var origin: Vector2i = _origin(island)
		var wrong: PackedStringArray = []
		for y: int in plan.size().y:
			for x: int in plan.size().x:
				var kind: int = ground.terrain_at(origin + Vector2i(x, y))
				var fits: bool = true
				match plan.rows[y][x]:
					HullPlanData.OUTSIDE:
						fits = kind != T.BULKHEAD and kind != T.WRECK_INTERIOR and kind != T.ROTTEN_DECK
					HullPlanData.WALL:
						fits = kind == T.BULKHEAD
					HullPlanData.ROTTEN:
						fits = kind == T.ROTTEN_DECK
					HullPlanData.MAYBE_ROTTEN:
						fits = kind == T.ROTTEN_DECK or kind == T.WRECK_INTERIOR
					HullPlanData.FLOODED:
						fits = kind == T.DEEP
					"p":
						fits = kind == T.ROCK
					_:
						fits = kind == T.WRECK_INTERIOR
				if not fits:
					wrong.append("%d,%d is %d" % [x, y, kind])
		assert_eq(wrong, PackedStringArray(), "seed %d: the cells are the plan's" % seed_value)
		for y: int in [4, 5]:
			assert_false(TerrainQuery.is_water(ground.terrain_at(origin + Vector2i(-1, y))), "seed %d: the bow opens on land" % seed_value)
		for y: int in [4, 5, 6]:
			assert_eq(ground.terrain_at(origin + Vector2i(24, y)), T.DEEP, "seed %d: the stern opens on the sea" % seed_value)


func test_every_room_is_reached_on_foot_and_no_wall_is() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var reached: Dictionary[Vector2i, bool] = island.built.reachable_from(island.built.solo_spawn)
		var origin: Vector2i = _origin(island)
		for y: int in plan.size().y:
			for x: int in plan.size().x:
				var at := origin + Vector2i(x, y)
				var glyph: String = plan.rows[y][x]
				if glyph == HullPlanData.WALL:
					assert_false(reached.has(at), "seed %d: nobody stands in the wall at %d,%d" % [seed_value, x, y])
				elif glyph != HullPlanData.OUTSIDE and glyph != HullPlanData.FLOODED and not reached.has(at):
					fail_test("seed %d: %d,%d cannot be reached" % [seed_value, x, y])


func test_the_loot_lies_in_its_rooms_and_nothing_else_aboard() -> void:
	var home: Dictionary[StringName, StringName] = {
		&"nails": &"cocina", &"canned_food": &"cocina", &"caldero": &"cocina", &"azucar": &"cocina",
		&"cloth": &"campamento",
		# las-rarezas: found on some seeds, on top of what she always pays.
		&"habanos": &"camarote", &"periodico": &"campamento", &"bomba_achique": &"pasillo",
	}
	var oddities: Dictionary[StringName, bool] = {}
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var origin: Vector2i = _origin(island)
		var aboard: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			var glyph: String = plan.glyph_at(pickup["cell"] - origin)
			if glyph == HullPlanData.OUTSIDE:
				continue
			var id: StringName = pickup["item_id"]
			aboard[id] = aboard.get(id, 0) + int(pickup["count"])
			assert_eq(plan.room_at(pickup["cell"] - origin), &"campamento" if id == &"rope" else home.get(id, &"none"), "seed %d: the %s's room" % [seed_value, id])
		assert_between(aboard.get(&"azucar", 0), 1, 2, "seed %d: the sugar" % seed_value)
		aboard.erase(&"azucar")
		for id: StringName in [&"habanos", &"periodico", &"bomba_achique"]:
			if aboard.erase(id):
				oddities[id] = true
		assert_eq(aboard, {&"nails": 8, &"canned_food": 3, &"caldero": 1, &"cloth": 2, &"rope": 1} as Dictionary[StringName, int], "seed %d: what the ship pays" % seed_value)
	assert_gt(oddities.size(), 0, "some seed holds an oddity")


func test_a_row_for_a_room_the_island_lacks_fits_nowhere() -> void:
	var poi := (GameState.content.get_entry(&"pois", HULL) as PoiData).duplicate(true) as PoiData
	poi.loot[0].room = &"capilla"
	var catalog := GameState.content
	var rngs := func(stage: StringName) -> RandomNumberGenerator: return IslandSeeds.rng_for(1, 5, CHAIN, 0, stage)
	var painted: Dictionary = FreighterPainter.paint(chain, rngs.call(&"land"), rngs.call(&"bands"))
	var placer := PoiPlacer.new(chain, catalog, painted)
	placer.walk = placer.grid.filled(1)
	assert_eq(placer._pieces(poi, painted["anchors"][HULL], rngs.call(&"pois")), {}, "no such room, no POI")


func test_the_warning_is_written_by_the_passage_and_the_text_keeps_it() -> void:
	var island := _island(3)
	var origin: Vector2i = _origin(island)
	var written: Dictionary = {}
	for sign: Dictionary in island.built.signs:
		if sign["cell"] == origin + plan.spot(&"aviso"):
			written = sign
	assert_false(written.is_empty(), "the warning is aboard")
	if written.is_empty():
		return
	assert_string_contains((written["sign"] as IslandSignData).text_es, "EN CUATRO PATAS")
	var back: IslandLayoutData = IslandLayoutWriter.parse(IslandLayoutWriter.write(island.layout), GameState.content)
	assert_not_null(back, "the text parses")
	if back != null:
		assert_eq(IslandLayoutWriter.write(back), IslandLayoutWriter.write(island.layout))


func test_the_rats_nest_on_sound_deck() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var dice := CreaturePosts.stream(seed_value, island.layout.id)
		var rats: int = 0
		for post: Dictionary in CreaturePosts.pick(island.built, CreaturePostTable.standard(), 5, dice, [], CHAIN):
			if post["id"] != &"rata":
				continue
			rats += 1
			assert_eq(island.built.terrain.terrain_at(post["cell"]), T.WRECK_INTERIOR, "seed %d: a rat on sound deck" % seed_value)
		assert_between(rats, 3, 4, "seed %d: three or four rats" % seed_value)


# --- walls ---


func test_a_wall_stops_a_step_and_open_ground_does_not() -> void:
	var ground := _walled()
	var beside := Vector2(1.5, 1.5) * TILE
	var stopped: Vector2 = beside + Bulkheads.clip(ground, beside, Vector2(0.0, -40.0))
	assert_almost_eq(stopped.y, TILE + Bulkheads.FEET.y, 0.1, "the feet stop at the wall's face")
	assert_almost_eq(stopped.x, beside.x, 0.001)
	var open := Vector2(2.5, 5.5) * TILE
	assert_eq(Bulkheads.clip(ground, open, Vector2(16.0, 3.0)), Vector2(16.0, 3.0), "open ground gives the step back")
	var beach := GridTerrain.new()
	assert_eq(Bulkheads.clip(beach, open, Vector2(-300.0, 7.0)), Vector2(-300.0, 7.0), "and so does ground without walls")


func test_no_step_is_long_enough_to_jump_a_wall() -> void:
	var ground := _walled()
	var from := Vector2(2.5, 3.5) * TILE
	var to: Vector2 = from + Bulkheads.clip(ground, from, Vector2(200.0, 0.0))
	assert_almost_eq(to.x, 4.0 * TILE - Bulkheads.FEET.x, 0.1, "the wall cell in the middle stops it")


func test_a_slanted_step_slides_along() -> void:
	var ground := _walled()
	var from := Vector2(1.5, 1.5) * TILE
	var to: Vector2 = from + Bulkheads.clip(ground, from, Vector2(20.0, -20.0))
	assert_almost_eq(to.x, from.x + 20.0, 0.001, "along the wall as far as the step goes")
	assert_almost_eq(to.y, TILE + Bulkheads.FEET.y, 0.1, "and no further into it")


func test_a_body_in_a_wall_walks_out() -> void:
	var ground := _walled()
	var inside := Vector2(4.5, 3.5) * TILE
	assert_eq(Bulkheads.clip(ground, inside, Vector2(0.0, 12.0)), Vector2(0.0, 12.0))


func test_nothing_comes_to_rest_in_a_wall() -> void:
	var ground := _walled()
	var open := Vector2(20.0, 20.0)
	assert_eq(Bulkheads.clear_of(ground, open), open, "off the wall it stays where it fell")
	var moved: Vector2 = Bulkheads.clear_of(ground, Vector2(4.5, 3.9) * TILE)
	assert_eq(moved, Vector2(4.5, 4.5) * TILE, "in one it lies in the nearest open cell")


func test_the_grids_go_round_by_the_door() -> void:
	var island := _island(3)
	var nav := CreatureNav.build(island.built.terrain, island.built.size)
	var origin: Vector2i = _origin(island)
	var galley: Vector2i = origin + plan.cells_of(&"cocina")[0]
	var hold: Vector2i = origin + plan.cells_of(&"bodega")[0]
	for grid: AStarGrid2D in [nav.land, nav.dry()]:
		var path: Array[Vector2i] = grid.get_id_path(galley, hold)
		assert_gt(path.size(), 0, "there is a way")
		for cell: Vector2i in path:
			assert_ne(island.built.terrain.terrain_at(cell), T.BULKHEAD, "never through a wall")
	assert_false(TideKeeper.suits([CreatureData.Domain.LAND], T.BULKHEAD), "nor is a stranded creature put in one")


func test_nothing_is_built_on_a_wall_or_a_rotten_plate() -> void:
	var ground := GridTerrain.new()
	var fire := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	assert_not_null(fire)
	if fire == null:
		return
	for kind: DataEnums.Terrain in [T.BULKHEAD, T.ROTTEN_DECK]:
		ground.cells[Vector2i(1, 1)] = kind
		assert_false(SitePlacer.ground_fits(Vector2i(1, 1), fire, ground, []), "%d holds no fire" % kind)


# --- the deck's tuning ---


func test_the_decks_tuning_is_sound() -> void:
	var tuning := DeckTuning.standard()
	assert_eq(tuning.problems(), PackedStringArray())
	assert_gt(tuning.hold_s, 2.0 / MovementModel.WALK_SPEED, "two plates can be walked over")
	assert_lt(tuning.hold_s, 3.0 / MovementModel.WALK_SPEED, "three cannot")
	assert_gt(tuning.hold_s, 3.0 / MovementModel.RUN_SPEED, "a straight run gets over three")
	var bad := DeckTuning.new()
	bad.hold_s = 0.0
	bad.fall_health = -1.0
	bad.hole_terrain = T.DEEP
	assert_eq(bad.problems().size(), 3)
	bad.hole_terrain = bad.rotten_terrain
	assert_eq(bad.problems().size(), 3)
