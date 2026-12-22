extends GutTest
## la-piedra: the rocky key (island-generation "Cliff ground", "Bird cliffs painter", "Rocky key
## contents", "Posts round a POI"; player-movement "Falling off a cliff"; survival-meters "The fall";
## art-pass "The stony beach", "Plain kin"; journey "The shipped forks"). The chain generates on every
## seed with its POIs standing; the ground is bare rock with a stony beach to the lee and a band of
## cliff tops to windward that drops into deep water; the colony lays eggs, the cairn the binoculars
## (so the swim's finds are the island's own) and the pools a squall's rain; the gull colonies roost
## round the bird colony; the text round-trips the cliffs and a reef's text names none; island 4 of
## the shipped journey deals two of the reef, the lighthouse and the rocky key; the beach is drawn as
## shingle and rock, shingle and cliff meet without a seam; a step off a cliff into the sea is a fall.
## The 1-player cases through the shell are in test_la_piedra_solo.gd, the networked ones in
## test_la_piedra_net.gd.

const T := DataEnums.Terrain
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const CHAIN: StringName = &"rock_colony"
const INDEX: int = 4
const STANDING: Array[StringName] = [&"colonia_de_aves", &"cueva_de_la_radio", &"mojon", &"pocetas"]
const POIS: Array[StringName] = [&"colonia_de_aves", &"cueva_de_la_radio", &"flotsam_line", &"mojon", &"pocetas"]
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]
const DT: float = 1.0 / 60.0

var catalog: ContentCatalog
var chain: ChainData
var _islands: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func _island(seed_value: int) -> GeneratedIsland:
	if not _islands.has(seed_value):
		_islands[seed_value] = IslandGenerator.generate(seed_value, INDEX, chain)
	return _islands[seed_value]


func _counts(built: IslandLayout) -> Dictionary[int, int]:
	var counts: Dictionary[int, int] = {}
	for y: int in built.size.y:
		for x: int in built.size.x:
			var kind: int = built.terrain.terrain_at(Vector2i(x, y))
			counts[kind] = counts.get(kind, 0) + 1
	return counts


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# The land kinds round water cell `cell` (8-way), each once.
static func _land_round(built: IslandLayout, cell: Vector2i) -> Array[int]:
	var kinds: Array[int] = []
	for step: Vector2i in IslandGrid.EIGHT:
		var kind: int = built.terrain.terrain_at(cell + step)
		if not TerrainQuery.is_water(kind) and not kinds.has(kind):
			kinds.append(kind)
	return kinds


func test_the_chain_is_the_rock_family_in_the_mid_band() -> void:
	assert_not_null(chain, "the chain loads")
	if chain == null:
		return
	assert_eq(chain.family, DataEnums.ChainFamily.ROCK)
	assert_eq(chain.layout_rule, ChainData.LayoutRule.BIRD_CLIFFS)
	assert_true(chain.terrain_features.has(DataEnums.TerrainFeature.CLIFF_EDGES))
	assert_eq(chain.name_es, "El cayo de piedra")
	assert_eq(chain.name_en, "The rocky key")
	assert_eq(chain.signature_poi_id, &"colonia_de_aves")
	assert_eq(chain.beach_look, T.SHINGLE, "its beach is drawn as stones")
	assert_true(chain.hazards.has(DataEnums.EnvHazard.CLIFF_FALL), "the cliffs are a hazard")
	for id: StringName in POIS:
		assert_not_null(catalog.get_entry(&"pois", id), "%s loads" % id)
	assert_true(IslandGenerator.PAINTERS.has(ChainData.LayoutRule.BIRD_CLIFFS), "the bird cliffs have their painter")
	var loco := catalog.get_entry(&"npcs", &"el_loco") as NpcData
	assert_not_null(loco, "El Loco loads")
	if loco != null:
		assert_not_null(catalog.get_entry(&"dialogue", loco.dialogue_id), "with his talk")
		assert_eq(loco.spawn_rules.size(), 1)
		assert_eq(loco.spawn_rules[0].chain_ids, [CHAIN] as Array[StringName], "on the rocky key only")
		assert_eq(loco.spawn_rules[0].poi_id, &"cueva_de_la_radio", "by his cave")


func test_every_seed_holds_its_pois_standing() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_eq(island.report["failures"], PackedStringArray(), "seed %d: no failure" % seed_value)
		var layout: IslandLayoutData = island.layout
		var built: IslandLayout = island.built
		assert_eq(layout.id, StringName("%s_%d" % [CHAIN, INDEX]))
		assert_eq(layout.chain_family, DataEnums.ChainFamily.ROCK)
		var ids: Array[StringName] = layout.poi_cells.keys()
		ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		assert_eq(ids, STANDING, "seed %d: the colony, the cave, the cairn and the pools stand" % seed_value)
		var decor: Dictionary[Vector2i, StringName] = {}
		for entry: Dictionary in built.decor:
			decor[entry["cell"]] = entry["decor_id"]
		var pickup_cells: Dictionary[Vector2i, bool] = {}
		for pickup: Dictionary in built.pickups:
			pickup_cells[pickup["cell"]] = true
		for id: StringName in STANDING:
			var cell: Vector2i = layout.poi_cells[id]
			assert_eq(decor.get(cell, &""), id, "seed %d: %s stands as scenery on its cell" % [seed_value, id])
			assert_false(pickup_cells.has(cell), "seed %d: nothing lies on %s's cell" % [seed_value, id])
			var poi := catalog.get_entry(&"pois", id) as PoiData
			for behind: Vector2i in PoiPlacer.behind_cells(poi, cell):
				assert_false(pickup_cells.has(behind), "seed %d: nothing hides behind %s at %s" % [seed_value, id, behind])
		assert_eq(built.terrain.terrain_at(layout.poi_cells[&"colonia_de_aves"]), T.CLIFF, "seed %d: the colony nests on the cliff tops" % seed_value)
		assert_eq(built.terrain.terrain_at(layout.poi_cells[&"mojon"]), T.CLIFF, "seed %d: the cairn stands on them too" % seed_value)
		assert_eq(built.terrain.terrain_at(layout.poi_cells[&"cueva_de_la_radio"]), T.ROCK, "seed %d: the cave opens in the rock" % seed_value)
		assert_eq(built.terrain.terrain_at(layout.poi_cells[&"pocetas"]), T.ROCK, "seed %d: the pools lie in it" % seed_value)
		assert_true(layout.route_ids.has(&"raft"), "seed %d: the raft always leaves" % seed_value)
		assert_true(layout.route_ids.has(&"binoculars_swim"), "seed %d: so does the swim the cairn shows" % seed_value)
		assert_between(layout.route_ids.size(), 2, 3, "seed %d: the raft, the swim and maybe the fishing boat" % seed_value)


func test_the_ground_is_rock_with_cliffs_to_windward_and_a_beach_to_the_lee() -> void:
	for seed_value: int in SEEDS:
		var built: IslandLayout = _island(seed_value).built
		var counts: Dictionary[int, int] = _counts(built)
		for kind: int in counts:
			assert_true([T.DEEP, T.SHALLOWS, T.BEACH, T.ROCK, T.CLIFF].has(kind), "seed %d: no other ground (%d)" % [seed_value, kind])
		var land: int = counts.get(T.ROCK, 0) + counts.get(T.CLIFF, 0) + counts.get(T.BEACH, 0)
		assert_between(land, chain.land_cells.x, chain.land_cells.y, "seed %d: the land count is the chain's" % seed_value)
		assert_gt(counts.get(T.ROCK, 0) * 2, land, "seed %d: most of it is bare rock" % seed_value)
		assert_gt(counts.get(T.CLIFF, 0), 0, "seed %d: cliffs" % seed_value)
		assert_gt(counts.get(T.BEACH, 0), 0, "seed %d: a beach" % seed_value)
		var cliff_x: int = 0
		var beach_x: int = 0
		var under_cliffs: int = 0
		var wrong: PackedStringArray = []
		for y: int in built.size.y:
			for x: int in built.size.x:
				var cell := Vector2i(x, y)
				var kind: int = built.terrain.terrain_at(cell)
				if kind == T.CLIFF:
					cliff_x += x
					var near_water: bool = false
					for dy: int in range(-RockColonyPainter.CLIFF_WIDTH, RockColonyPainter.CLIFF_WIDTH + 1):
						for dx: int in range(-RockColonyPainter.CLIFF_WIDTH, RockColonyPainter.CLIFF_WIDTH + 1):
							near_water = near_water or TerrainQuery.is_water(built.terrain.terrain_at(cell + Vector2i(dx, dy)))
					if not near_water:
						wrong.append("cliff %s is inland" % cell)
				elif kind == T.BEACH:
					beach_x += x
				elif TerrainQuery.is_water(kind):
					var round: Array[int] = _land_round(built, cell)
					if round == [T.CLIFF]:
						under_cliffs += 1
						if kind != T.DEEP:
							wrong.append("water %s under the cliffs is %d" % [cell, kind])
					elif round == [T.BEACH] and kind != T.SHALLOWS:
						wrong.append("water %s off the beach is %d" % [cell, kind])
		assert_eq(wrong, PackedStringArray(), "seed %d: the cliffs fall straight into deep water and the beach wades out" % seed_value)
		assert_gt(under_cliffs, 10, "seed %d: deep water right under the cliffs" % seed_value)
		# The lee faces west: the beach lies west of the cliffs.
		var cliff_mean: float = float(cliff_x) / counts[T.CLIFF]
		var beach_mean: float = float(beach_x) / counts[T.BEACH]
		assert_lt(beach_mean + 5.0, cliff_mean, "seed %d: the beach to the lee, the cliffs to windward" % seed_value)


func test_the_painter_lays_the_coasts_it_names() -> void:
	var painted_any: int = 0
	for seed_value: int in SEEDS:
		var land_rng := RandomNumberGenerator.new()
		land_rng.seed = seed_value * 7919
		var bands_rng := RandomNumberGenerator.new()
		bands_rng.seed = seed_value * 104729
		var painted: Dictionary = RockColonyPainter.paint(chain, land_rng, bands_rng)
		if not (painted["failures"] as PackedStringArray).is_empty():
			continue
		painted_any += 1
		var grid: IslandGrid = painted["grid"]
		var terrain: PackedInt32Array = painted["terrain"]
		var windward: PackedInt32Array = painted["windward"]
		var lee: PackedInt32Array = painted["lee_coast"]
		var to_water: PackedInt32Array = painted["to_water"]
		var wrong: PackedStringArray = []
		var windward_count: int = 0
		for i: int in terrain.size():
			if lee[i] != 0 and terrain[i] != T.BEACH:
				wrong.append("lee coast %s is %d" % [grid.cell_of(i), terrain[i]])
			if windward[i] != 0:
				windward_count += 1
				if terrain[i] != T.CLIFF and terrain[i] != T.BEACH:
					wrong.append("windward coast %s is %d" % [grid.cell_of(i), terrain[i]])
			if terrain[i] == T.CLIFF and to_water[i] > RockColonyPainter.CLIFF_WIDTH:
				wrong.append("cliff %s is %d from the water" % [grid.cell_of(i), to_water[i]])
		assert_eq(wrong, PackedStringArray(), "seed %d: sand on the lee coast, cliffs on the windward one, two cells deep" % seed_value)
		assert_gt(windward_count, 0, "seed %d: a windward coast" % seed_value)
	assert_gt(painted_any, 0, "some attempts paint")


func test_the_colony_lays_eggs_the_cairn_the_binoculars_and_the_pools_rain() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var built: IslandLayout = island.built
		var colony: Vector2i = island.layout.poi_cells[&"colonia_de_aves"]
		var cairn: Vector2i = island.layout.poi_cells[&"mojon"]
		var pools: Vector2i = island.layout.poi_cells[&"pocetas"]
		var cave: Vector2i = island.layout.poi_cells[&"cueva_de_la_radio"]
		var found: Dictionary[StringName, int] = {}
		var cup_stacks: int = 0
		var wrong: PackedStringArray = []
		for pickup: Dictionary in built.pickups:
			var id: StringName = pickup["item_id"]
			var cell: Vector2i = pickup["cell"]
			found[id] = found.get(id, 0) + int(pickup["count"])
			match id:
				&"bird_eggs":
					if _chebyshev(cell, colony) > 4 or not [T.CLIFF, T.ROCK].has(built.terrain.terrain_at(cell)):
						wrong.append("eggs at %s" % cell)
					if pickup["respawn"] != DataEnums.RespawnTrigger.DAILY:
						wrong.append("eggs that never come back")
				&"binoculars":
					if _chebyshev(cell, cairn) > 1:
						wrong.append("binoculars at %s, the cairn at %s" % [cell, cairn])
				&"rain_cup":
					cup_stacks += 1
					if _chebyshev(cell, pools) > 3 or built.terrain.terrain_at(cell) != T.ROCK:
						wrong.append("rain at %s" % cell)
					if pickup["respawn"] != DataEnums.RespawnTrigger.SQUALL or int(pickup["count"]) != 3:
						wrong.append("a pool of %d that fills on %d" % [pickup["count"], pickup["respawn"]])
				&"rope", &"cloth":
					if _chebyshev(cell, cave) <= 2:
						found[StringName("%s_in_cave" % id)] = 1
		assert_eq(wrong, PackedStringArray(), "seed %d: each find by its POI" % seed_value)
		assert_eq(found.get(&"bird_eggs", 0), 6, "seed %d: six eggs in the colony" % seed_value)
		assert_eq(found.get(&"binoculars", 0), 1, "seed %d: one pair of binoculars, by the cairn" % seed_value)
		assert_eq(found.get(&"rain_cup", 0), 9, "seed %d: nine cups of rain in the pools" % seed_value)
		assert_eq(cup_stacks, 3, "seed %d: in three pools" % seed_value)
		assert_true(found.has(&"rope_in_cave") and found.has(&"cloth_in_cave"), "seed %d: rope and cloth in the cave" % seed_value)


func test_the_only_shade_is_the_cave_and_nothing_grows() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var cave: Vector2i = island.layout.poi_cells[&"cueva_de_la_radio"]
		var shaded: int = 0
		for cell: Vector2i in island.built.terrain.shaded:
			shaded += 1
			assert_lte(_chebyshev(cell, cave), 1, "seed %d: the shade at %s is the cave's" % [seed_value, cell])
		assert_eq(shaded, 9, "seed %d: a 3x3 shade round the cave mouth" % seed_value)
		assert_eq(island.built.palms.size(), 0, "seed %d: no palm on the rock" % seed_value)


func test_a_lone_player_finds_a_whole_raft_on_it() -> void:
	var raft := catalog.get_entry(&"recipes", &"raft") as RecipeData
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var found: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			found[pickup["item_id"]] = found.get(pickup["item_id"], 0) + int(pickup["count"])
		for id: StringName in raft.inputs:
			assert_gte(found.get(id, 0), raft.inputs[id], "seed %d: enough %s for one raft" % [seed_value, id])


func test_the_swims_binoculars_are_the_islands_own() -> void:
	var rock := _island(1).layout
	assert_eq(RouteFinds.laid_by_island(rock), {&"binoculars_swim": true} as Dictionary[StringName, bool], "the cairn lays them")
	var reef := IslandGenerator.generate(1, INDEX, catalog.get_entry(&"chains", &"reef_traps") as ChainData).layout
	assert_eq(RouteFinds.laid_by_island(reef), {} as Dictionary[StringName, bool], "a reef's are laid by the route")
	assert_eq(RouteFinds.laid_by_island(null), {} as Dictionary[StringName, bool])


func test_the_gulls_roost_round_the_colony() -> void:
	var table: CreaturePostTable = CreaturePostTable.standard()
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var built: IslandLayout = island.built
		var colony: Vector2i = island.layout.poi_cells[&"colonia_de_aves"]
		var mine: Array[Dictionary] = CreaturePosts.pick(built, table, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		var other: Array[Dictionary] = CreaturePosts.pick(built, table, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], &"reef_traps")
		assert_eq(mine.slice(0, other.size()), other, "seed %d: the other rules roll the same" % seed_value)
		var roost: Array[Dictionary] = []
		for post: Dictionary in mine.slice(other.size()):
			if post["id"] != &"iguana":
				roost.append(post)
		assert_between(roost.size(), 3, 4, "seed %d: three or four colonies on the rocky key alone" % seed_value)
		for k: int in roost.size():
			var cell: Vector2i = roost[k]["cell"]
			assert_eq(roost[k]["id"], &"gull_colony")
			assert_lte(_chebyshev(cell, colony), 6, "seed %d: %s round the bird colony at %s" % [seed_value, cell, colony])
			assert_true([T.ROCK, T.CLIFF].has(built.terrain.terrain_at(cell)), "seed %d: on the rock" % seed_value)
			assert_ne(cell, colony, "seed %d: not on its cell" % seed_value)
			for j: int in k:
				assert_gt(_chebyshev(cell, roost[j]["cell"]), 1, "seed %d: each clear of the others" % seed_value)


func test_a_rule_round_a_missing_poi_posts_nothing() -> void:
	var rule := CreaturePostRule.new()
	rule.creature_id = &"gull_colony"
	rule.chance = 1.0
	rule.first_island_index = 1
	rule.terrain = [T.ROCK, T.CLIFF, T.BEACH] as Array[DataEnums.Terrain]
	rule.min_landing_tiles = 0
	rule.clear_tiles = 1
	rule.count = Vector2i(2, 2)
	rule.near_poi_id = &"not_a_poi"
	rule.near_tiles = 6
	var table := CreaturePostTable.new()
	table.rules = [rule] as Array[CreaturePostRule]
	var island := _island(3)
	assert_eq(CreaturePosts.pick(island.built, table, INDEX, CreaturePosts.stream(3, island.layout.id), [], CHAIN), [] as Array[Dictionary], "no POI, no posts")
	rule.near_poi_id = &""
	assert_eq(CreaturePosts.pick(island.built, table, INDEX, CreaturePosts.stream(3, island.layout.id), [], CHAIN).size(), 2, "anywhere: its count")
	rule.chain_ids = [&"reef_traps"] as Array[StringName]
	assert_eq(CreaturePosts.pick(island.built, table, INDEX, CreaturePosts.stream(3, island.layout.id), [], CHAIN), [] as Array[Dictionary], "a rule of other chains posts nothing")


func test_the_fallback_island_passes() -> void:
	var spare: GeneratedIsland = IslandGenerator.spare_island(chain)
	assert_false(spare.fallback, "the fallback island is found within the cap")
	assert_eq(IslandValidator.check(chain, spare.built, spare.pois, catalog), PackedStringArray(), "and passes the checks")


func test_the_text_round_trips_the_cliffs() -> void:
	var island := _island(3)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_true(text.contains("|"), "the cliff tops have their glyph")
	var back: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(back, "the text parses")
	if back == null:
		return
	assert_eq(back.rows, island.layout.rows)
	assert_eq(back.terrain_glyphs, island.layout.terrain_glyphs)
	assert_eq(back.poi_cells, island.layout.poi_cells)
	assert_eq(IslandLayoutWriter.write(back), text, "and writes back the same")
	var rebuilt := IslandLayout.build(back)
	assert_eq(rebuilt.problems(), PackedStringArray(), "the text builds clean")
	for y: int in rebuilt.size.y:
		for x: int in rebuilt.size.x:
			var cell := Vector2i(x, y)
			if rebuilt.terrain.terrain_at(cell) != island.built.terrain.terrain_at(cell):
				fail_test("the ground at %s reads back the same" % cell)
				return


func test_a_reef_writes_no_cliff_glyph() -> void:
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	var island := IslandGenerator.generate(1, INDEX, reef)
	for glyph: String in island.layout.terrain_glyphs:
		assert_ne(island.layout.terrain_glyphs[glyph], T.CLIFF, "a reef names no cliff, so its text and hash are as before")


func test_island_four_deals_two_of_the_reef_the_lighthouse_and_the_rocky_key() -> void:
	assert_eq(Journey.island_count(), 6, "the run stays six islands")
	assert_eq(Journey.island_id(INDEX), &"reef_traps", "the reef is still the main line")
	assert_true(Journey.holds(INDEX, CHAIN))
	# Re-pinned 2026-12-15 (el-reparto): the rocky key may come at island 3 too, at a quarter weight,
	# and a run offers it at one stop at most (test_el_reparto.gd). Island 4 then deals it on about
	# half the runs, and a run meets it at island 3 or 4 on about three in four.
	for index: int in [1, 2, 5, 6]:
		assert_false(Journey.holds(index, CHAIN), "the rocky key is islands 3 and 4's alone (%d)" % index)
	assert_true(Journey.holds(3, CHAIN), "el-reparto: island 3 may deal the rocky key")
	assert_eq(Journey.offers(INDEX, 0).slice(0, 1), [&"reef_traps"] as Array[StringName], "seed 0 deals the main line first")
	var offered: int = 0
	var first: int = 0
	var on_the_run: int = 0
	for seed_value: int in range(1, 301):
		var offers: Array[StringName] = Journey.offers(INDEX, seed_value)
		assert_eq(offers.size(), 2, "seed %d: two offered" % seed_value)
		assert_ne(offers[0], offers[1], "seed %d: two different keys" % seed_value)
		if offers.has(CHAIN):
			offered += 1
		if offers[0] == CHAIN:
			first += 1
		if offers.has(CHAIN) or Journey.offers(3, seed_value).has(CHAIN):
			on_the_run += 1
	assert_gte(offered, 120, "the rocky key is dealt often at island 4")
	assert_gte(first, 50, "and comes first often")
	assert_gte(on_the_run, 200, "a run meets it at island 3 or 4 on most seeds")


func test_the_stony_beach_is_drawn_as_shingle() -> void:
	var built: IslandLayout = _island(3).built
	var drawn: GridTerrain = TerrainPaint.drawn_grid(built.terrain, CHAIN)
	assert_ne(drawn, built.terrain, "a drawing of its own")
	var beach: int = 0
	for cell: Vector2i in built.terrain.cells:
		var kind: int = built.terrain.cells[cell]
		if kind == T.BEACH:
			beach += 1
			assert_eq(drawn.terrain_at(cell), T.SHINGLE, "the beach at %s is drawn as stones" % cell)
		else:
			assert_eq(drawn.terrain_at(cell), kind, "%s is drawn as it is" % cell)
	assert_gt(beach, 0)
	assert_eq(built.terrain.terrain_at(built.landing_cells()[0]), T.BEACH, "the simulation still lands on beach")
	var reef: IslandLayout = IslandGenerator.generate(1, INDEX, catalog.get_entry(&"chains", &"reef_traps") as ChainData).built
	assert_eq(TerrainPaint.drawn_grid(reef.terrain, &"reef_traps"), reef.terrain, "a reef's sand stays sand")
	assert_eq(TerrainPaint.drawn_grid(reef.terrain, &"no_such_chain"), reef.terrain, "and a handmade island's")


func test_rock_shingle_and_cliff_meet_without_a_seam() -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = T.ROCK
	grid.fill_rect(Rect2i(1, 0, 1, 3), T.CLIFF)
	grid.fill_rect(Rect2i(0, 2, 1, 1), T.SHINGLE)
	var none: Array[Vector2i] = []
	assert_eq(TerrainArt.corner_mask(TerrainArt.PLAIN, Vector2i(0, 1), grid, none), TerrainArt.FULL, "rock beside cliff and stones: whole corners")
	assert_eq(TerrainArt.corner_mask(TerrainArt.PLAIN, Vector2i(1, 1), grid, none), TerrainArt.FULL, "the cliff's own corners too")
	var mangrove := GridTerrain.new()
	mangrove.default_terrain = T.HAMMOCK
	mangrove.fill_rect(Rect2i(1, 0, 1, 3), T.MANGROVE)
	assert_eq(TerrainArt.corner_mask(TerrainArt.PLAIN, Vector2i(0, 1), mangrove, none), TerrainArt.NW | TerrainArt.SW, "the hammock still edges against the roots (K39)")
	mangrove.fill_rect(Rect2i(1, 0, 1, 3), T.ROCK)
	assert_eq(TerrainArt.corner_mask(TerrainArt.PLAIN, Vector2i(0, 1), mangrove, none), TerrainArt.NW | TerrainArt.SW, "and against rock, which is no kin of it")


# --- The fall -------------------------------------------------------------------------------------

# A body on a strip: rock at x <= 0, cliff tops at x 1 and 2, deep water from x 3 on.
func _on_the_cliff() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	var grid := GridTerrain.new()
	grid.default_terrain = T.ROCK
	grid.fill_rect(Rect2i(1, -10, 2, 20), T.CLIFF)
	grid.fill_rect(Rect2i(3, -10, 10, 20), T.DEEP)
	body.terrain = grid
	body.position = IslandLayout.cell_center(Vector2i(2, 0))
	return body


func _walk(body: PlayerBody, direction: Vector2, seconds: float) -> void:
	for i: int in roundi(seconds / DT):
		body.intent = MoveIntent.create(direction, false, false, false)
		body.advance(DT)
	body.intent = MoveIntent.new()


func test_a_step_off_the_cliff_into_the_sea_is_a_fall() -> void:
	var body := _on_the_cliff()
	watch_signals(body)
	_walk(body, Vector2.RIGHT, 1.0)
	assert_eq(body.cell().x >= 3, true, "out over the water")
	assert_eq(body.falls, 1, "one fall")
	assert_signal_emit_count(body, "fell", 1)
	assert_almost_eq(body.meters.health, 100.0 - body.meters.tuning.cliff_fall_health, 0.001, "10 health")
	assert_eq(body.meters.tuning.cliff_fall_health, 10.0, "the shipped fall")
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "and swimming")
	_walk(body, Vector2.RIGHT, 1.0)
	assert_eq(body.falls, 1, "swimming on is no second fall")


func test_walking_along_the_cliff_or_back_onto_the_rock_is_no_fall() -> void:
	var body := _on_the_cliff()
	_walk(body, Vector2.DOWN, 1.0)
	_walk(body, Vector2.UP, 2.0)
	_walk(body, Vector2.LEFT, 1.0)
	assert_lt(body.cell().x, 1, "back on the rock")
	assert_eq(body.falls, 0, "no fall along the cliff tops or inland")
	assert_eq(body.meters.health, 100.0)


func test_wading_off_a_beach_or_climbing_out_is_no_fall() -> void:
	var body := _on_the_cliff()
	var grid := body.terrain as GridTerrain
	grid.fill_rect(Rect2i(-10, -10, 11, 20), T.BEACH)
	grid.fill_rect(Rect2i(-12, -10, 2, 20), T.SHALLOWS)
	body.position = IslandLayout.cell_center(Vector2i(-8, 0))
	_walk(body, Vector2.LEFT, 1.0)
	assert_eq(body.falls, 0, "sand into the shallows is a wade")
	body.position = IslandLayout.cell_center(Vector2i(4, 0))
	_walk(body, Vector2.LEFT, 1.5)
	assert_lte(body.cell().x, 2, "climbed out onto the cliff tops")
	assert_eq(body.falls, 0, "out of the sea is no fall")


func test_a_body_dragged_off_the_cliff_does_not_fall() -> void:
	var body := _on_the_cliff()
	body.set_downed(true)
	var dragger := Node2D.new()
	add_child_autofree(dragger)
	dragger.global_position = IslandLayout.cell_center(Vector2i(8, 0))
	body.drag_handle.dragger = dragger
	for i: int in roundi(2.0 / DT):
		body.advance(DT)
	assert_gte(body.cell().x, 3, "dragged out over the water")
	assert_eq(body.falls, 0, "only a step of its own falls")


func test_a_fall_at_low_health_kills_with_the_fall_as_cause() -> void:
	var body := _on_the_cliff()
	body.meters.health = 5.0
	_walk(body, Vector2.RIGHT, 1.0)
	assert_true(body.meters.downed, "the fall downs a player of a party")
	body.meters.tick(body.meters.tuning.downed_s + 0.5, body._meter_context())
	assert_true(body.meters.dead, "and nobody came")
	assert_eq(DeathCause.of(body.meters), DeathCause.FALL, "the fall is the cause")
	var line: DialogueLineData = DeathLines.from_catalog(catalog).line_for(DeathCause.FALL, 1, 0)
	assert_not_null(line)
	if line != null:
		assert_string_starts_with(String(line.id), "death_fall_", "and the death line is the fall's")
	assert_eq(DeathCause.label(DeathCause.FALL, catalog), "la caída")
	Habla.set_locale("en")
	assert_eq(DeathCause.label(DeathCause.FALL, catalog), "the fall")
	Habla.set_locale("es")
	var words := HudText.load_default()
	assert_eq(words.line(&"cliff_fall", "es"), "¡Te fuiste del risco! Al agua, y con golpe.")
	assert_eq(words.line(&"cliff_fall", "en"), "Off the cliff! Into the sea, and it hurt.")
