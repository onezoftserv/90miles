extends GutTest
## el-manglar: the mangrove maze (island-generation "Mangrove ground", "Walk times count the roots",
## "Mangrove maze painter", "Mangrove key contents", "Channel placements", "Mangrove key threats";
## journey "The shipped forks"; escape-routes "The skiff"). The chain generates on every seed with
## its POIs, the standing ones written in the island's text and standing as scenery; the ground is
## roots round a hammock with a beach and a spit on the lee and water carved inside, and no root
## touches deep water; the stranded skiff lies by a channel, its carrier on the water beside it; a lone
## player finds a whole raft; the text round-trips the roots and the hammock and a reef's text
## carries neither (its hash stays); island 3 of the shipped journey offers the reef and the
## mangrove, dealt both ways; land crabs come out on it, the patrol may, and nothing of the sea
## swims into the channels. The 1-player cases through the shell are in test_el_manglar_solo.gd,
## the networked ones in test_el_manglar_net.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"mangrove_maze"
const INDEX: int = 3
# el-escondite (2026-12-15): El Chino's hideout stands too, a tarp in the roots.
const STANDING: Array[StringName] = [&"cangrejal", &"escondite", &"hamaca_dura", &"lancha_turistica"]
const POIS: Array[StringName] = [&"cangrejal", &"esquife_varado", &"hamaca_dura", &"lancha_turistica", &"ostionera"]
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]
## Sea creatures that must not swim into the channels.
const SEA_CREATURES: Array[StringName] = [&"reef_shark", &"morena", &"picua", &"aguaviva", &"erizos"]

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


## Chebyshev tiles from `cell` to the nearest deep water, at most `limit` (limit + 1 when none is nearer).
func _to_deep(built: IslandLayout, cell: Vector2i, limit: int) -> int:
	for d: int in range(0, limit + 1):
		for y: int in range(cell.y - d, cell.y + d + 1):
			for x: int in range(cell.x - d, cell.x + d + 1):
				if maxi(absi(x - cell.x), absi(y - cell.y)) != d:
					continue
				var at := Vector2i(x, y)
				if at.x < 0 or at.y < 0 or at.x >= built.size.x or at.y >= built.size.y:
					continue
				if built.terrain.terrain_at(at) == T.DEEP:
					return d
	return limit + 1


func _counts(built: IslandLayout) -> Dictionary[int, int]:
	var counts: Dictionary[int, int] = {}
	for y: int in built.size.y:
		for x: int in built.size.x:
			var kind: int = built.terrain.terrain_at(Vector2i(x, y))
			counts[kind] = counts.get(kind, 0) + 1
	return counts


func test_the_chain_is_the_mangrove_family_in_the_mid_band() -> void:
	assert_not_null(chain, "the chain loads")
	if chain == null:
		return
	assert_eq(chain.family, DataEnums.ChainFamily.MANGROVE)
	assert_eq(chain.layout_rule, ChainData.LayoutRule.MANGROVE_MAZE)
	assert_true(chain.terrain_features.has(DataEnums.TerrainFeature.CHANNELS))
	assert_true(chain.terrain_features.has(DataEnums.TerrainFeature.SAND_SPIT))
	assert_eq(chain.name_es, "El cayo del manglar")
	assert_eq(chain.name_en, "The mangrove cay")
	assert_eq(chain.signature_poi_id, &"lancha_turistica")
	for id: StringName in POIS:
		assert_not_null(catalog.get_entry(&"pois", id), "%s loads" % id)
	assert_not_null(catalog.get_entry(&"routes", &"esquife"), "the skiff's route loads")
	assert_true(IslandGenerator.PAINTERS.has(ChainData.LayoutRule.MANGROVE_MAZE), "the maze has its painter")


func test_every_seed_holds_its_pois_and_the_skiff() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_eq(island.report["failures"], PackedStringArray(), "seed %d: no failure" % seed_value)
		var layout: IslandLayoutData = island.layout
		var built: IslandLayout = island.built
		assert_eq(layout.id, StringName("%s_%d" % [CHAIN, INDEX]))
		assert_eq(layout.chain_family, DataEnums.ChainFamily.MANGROVE)
		var ids: Array[StringName] = layout.poi_cells.keys()
		ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		assert_eq(ids, STANDING, "seed %d: the tour boat, the hammock, the crab mounds and the hideout stand" % seed_value)
		var decor: Dictionary[Vector2i, StringName] = {}
		for entry: Dictionary in built.decor:
			decor[entry["cell"]] = entry["decor_id"]
		var pickup_cells: Dictionary[Vector2i, bool] = {}
		for pickup: Dictionary in built.pickups:
			pickup_cells[pickup["cell"]] = true
		for id: StringName in STANDING:
			var cell: Vector2i = layout.poi_cells[id]
			assert_eq(decor.get(cell, &""), id, "seed %d: %s stands as scenery on its cell" % [seed_value, id])
			assert_false(TerrainQuery.is_water(built.terrain.terrain_at(cell)), "seed %d: %s stands on land" % [seed_value, id])
			assert_false(pickup_cells.has(cell), "seed %d: nothing lies on %s's cell" % [seed_value, id])
			var poi := catalog.get_entry(&"pois", id) as PoiData
			for behind: Vector2i in PoiPlacer.behind_cells(poi, cell):
				assert_false(pickup_cells.has(behind), "seed %d: nothing hides behind %s at %s" % [seed_value, id, behind])
		assert_eq(built.terrain.terrain_at(layout.poi_cells[&"hamaca_dura"]), T.HAMMOCK, "seed %d: the hardwood stands on the hammock" % seed_value)
		assert_eq(built.terrain.terrain_at(layout.poi_cells[&"lancha_turistica"]), T.MANGROVE, "seed %d: the tour boat lies in the roots" % seed_value)
		assert_true(layout.route_ids.has(&"raft"), "seed %d: the raft always leaves" % seed_value)
		assert_true(layout.route_ids.has(&"esquife"), "seed %d: so does the skiff" % seed_value)
		assert_between(layout.route_ids.size(), 3, 4, "seed %d: the raft, the skiff and one or two more" % seed_value)
		assert_true(layout.route_starts.has(&"esquife"), "seed %d: the skiff has its place" % seed_value)
		assert_eq(layout.route_start_pois.get(&"esquife", &""), &"esquife_varado")


func test_the_ground_is_roots_round_a_hammock_with_a_beach_on_the_lee() -> void:
	for seed_value: int in SEEDS:
		var built: IslandLayout = _island(seed_value).built
		var counts: Dictionary[int, int] = _counts(built)
		var land: int = counts.get(T.MANGROVE, 0) + counts.get(T.HAMMOCK, 0) + counts.get(T.BEACH, 0)
		assert_between(land, chain.land_cells.x, chain.land_cells.y, "seed %d: the land count is the chain's" % seed_value)
		assert_gt(counts.get(T.MANGROVE, 0) * 10, land * 7, "seed %d: most of it is roots" % seed_value)
		assert_between(counts.get(T.HAMMOCK, 0), MangroveMazePainter.HAMMOCK_CELLS.x, MangroveMazePainter.HAMMOCK_CELLS.y, "seed %d: one hammock" % seed_value)
		assert_gt(counts.get(T.BEACH, 0), 0, "seed %d: a beach" % seed_value)
		for kind: int in counts:
			assert_true([T.DEEP, T.SHALLOWS, T.BEACH, T.MANGROVE, T.HAMMOCK].has(kind), "seed %d: no other ground (%d)" % [seed_value, kind])
		var westmost := Vector2i(built.size.x, 0)
		var inner_water: int = 0
		for y: int in built.size.y:
			for x: int in built.size.x:
				var cell := Vector2i(x, y)
				var kind: int = built.terrain.terrain_at(cell)
				if kind == T.MANGROVE:
					for step: Vector2i in IslandGrid.EIGHT:
						var side: Vector2i = cell + step
						assert_ne(built.terrain.terrain_at(side), T.DEEP, "seed %d: no root at %s touches deep water" % [seed_value, cell])
				if kind != T.DEEP and kind != T.SHALLOWS and x < westmost.x:
					westmost = cell
				if kind == T.SHALLOWS and _to_deep(built, cell, PoiPlacer.CHANNEL_FROM_SEA) > PoiPlacer.CHANNEL_FROM_SEA:
					inner_water += 1
		assert_eq(built.terrain.terrain_at(westmost), T.BEACH, "seed %d: the spit's sand reaches furthest to the lee" % seed_value)
		assert_gte(inner_water, MangroveMazePainter.POND_MIN_CELLS, "seed %d: water carved inside the roots" % seed_value)


func test_the_painter_lays_a_spit_channels_ponds_and_a_hammock() -> void:
	for seed_value: int in SEEDS:
		var land_rng := RandomNumberGenerator.new()
		land_rng.seed = seed_value * 7919
		var bands_rng := RandomNumberGenerator.new()
		bands_rng.seed = seed_value * 104729
		var painted: Dictionary = MangroveMazePainter.paint(chain, land_rng, bands_rng)
		if not (painted["failures"] as PackedStringArray).is_empty():
			continue
		var grid: IslandGrid = painted["grid"]
		var terrain: PackedInt32Array = painted["terrain"]
		assert_eq(painted["land_count"], painted["land_target"], "seed %d: the ponds take the rest of the tenth" % seed_value)
		var spit: PackedInt32Array = painted["spit"]
		var channels: PackedInt32Array = painted["channels"]
		var ponds: PackedInt32Array = painted["ponds"]
		var hammock: PackedInt32Array = painted["hammock"]
		# The spit runs 8 to 12 cells out, stopping short of the margin where the island lies near it.
		assert_gte(MangroveMazePainter._count(spit), MangroveMazePainter.SPIT_WIDTH * 4, "seed %d: a spit" % seed_value)
		assert_gt(MangroveMazePainter._count(channels), 0, "seed %d: channels" % seed_value)
		assert_gte(MangroveMazePainter._count(ponds), MangroveMazePainter.POND_MIN_CELLS, "seed %d: ponds" % seed_value)
		var to_water: PackedInt32Array = grid.chebyshev_from(_water_of(terrain))
		var wrong: PackedStringArray = []
		for i: int in terrain.size():
			if spit[i] != 0 and terrain[i] != T.BEACH:
				wrong.append("spit %s is %d" % [grid.cell_of(i), terrain[i]])
			if (channels[i] != 0 or ponds[i] != 0) and terrain[i] != T.SHALLOWS:
				wrong.append("water %s is %d" % [grid.cell_of(i), terrain[i]])
			if hammock[i] != 0 and (terrain[i] != T.HAMMOCK or to_water[i] < MangroveMazePainter.HAMMOCK_FROM_WATER):
				wrong.append("hammock %s is %d, %d from water" % [grid.cell_of(i), terrain[i], to_water[i]])
		assert_eq(wrong, PackedStringArray(), "seed %d: sand spit, wading channels and ponds, a dry hammock 3 tiles from water" % seed_value)


func _water_of(terrain: PackedInt32Array) -> PackedInt32Array:
	var water := PackedInt32Array()
	water.resize(terrain.size())
	for i: int in terrain.size():
		water[i] = 1 if terrain[i] == T.DEEP or terrain[i] == T.SHALLOWS else 0
	return water


func test_the_skiff_lies_by_a_channel_its_carrier_beside_it() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var built: IslandLayout = island.built
		var start: Vector2i = island.layout.route_starts[&"esquife"]
		assert_eq(built.terrain.terrain_at(start), T.MANGROVE, "seed %d: the skiff lies in the roots" % seed_value)
		var inner: int = 0
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			var side: Vector2i = start + step
			if built.terrain.terrain_at(side) == T.SHALLOWS and _to_deep(built, side, PoiPlacer.CHANNEL_FROM_SEA) > PoiPlacer.CHANNEL_FROM_SEA:
				inner += 1
		assert_gt(inner, 0, "seed %d: beside a channel or a pond, not the outer sea" % seed_value)
		var carrier: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, start, [] as Array[Vector2i])
		assert_eq(built.terrain.terrain_at(carrier), T.SHALLOWS, "seed %d: its carrier floats on wading water" % seed_value)
		assert_eq(absi(carrier.x - start.x) + absi(carrier.y - start.y), 1, "seed %d: beside its starter" % seed_value)


func test_a_lone_player_finds_a_whole_raft_on_it() -> void:
	var raft := catalog.get_entry(&"recipes", &"raft") as RecipeData
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var found: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			found[pickup["item_id"]] = found.get(pickup["item_id"], 0) + int(pickup["count"])
		for id: StringName in raft.inputs:
			assert_gte(found.get(id, 0), raft.inputs[id], "seed %d: enough %s for one raft" % [seed_value, id])
		assert_gte(island.built.palms.size(), 3, "seed %d: the palm grove's palms" % seed_value)
		var coconuts: int = 0
		for each: int in island.built.palm_coconuts:
			coconuts += each
		assert_gt(coconuts, 0, "seed %d: with coconuts to drink" % seed_value)
		assert_gte(found.get(&"oysters", 0), 4, "seed %d: oysters on the roots" % seed_value)
		assert_gte(found.get(&"hardwood", 0), 2, "seed %d: hardwood on the hammock" % seed_value)


func test_the_text_round_trips_the_roots_and_the_hammock() -> void:
	var island := _island(3)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_true(text.contains(";"), "the roots have their glyph")
	assert_true(text.contains(":"), "and the hammock its own")
	var back: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(back, "the text parses")
	if back == null:
		return
	assert_eq(back.rows, island.layout.rows)
	assert_eq(back.terrain_glyphs, island.layout.terrain_glyphs)
	assert_eq(back.poi_cells, island.layout.poi_cells)
	assert_eq(back.route_starts, island.layout.route_starts)
	assert_eq(IslandLayoutWriter.write(back), text, "and writes back the same")
	var rebuilt := IslandLayout.build(back)
	assert_eq(rebuilt.problems(), PackedStringArray(), "the text builds clean")
	for y: int in rebuilt.size.y:
		for x: int in rebuilt.size.x:
			var cell := Vector2i(x, y)
			if rebuilt.terrain.terrain_at(cell) != island.built.terrain.terrain_at(cell):
				fail_test("the ground at %s reads back the same" % cell)
				return


func test_a_reef_writes_no_root_or_hammock_glyph() -> void:
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	var island := IslandGenerator.generate(1, INDEX, reef)
	for glyph: String in island.layout.terrain_glyphs:
		assert_false([T.MANGROVE, T.HAMMOCK].has(island.layout.terrain_glyphs[glyph]), "a reef names neither, so its text and hash are as before")


func test_island_three_offers_the_reef_and_the_mangrove() -> void:
	assert_eq(Journey.island_count(), 6, "the run stays six islands")
	assert_eq(Journey.island_id(INDEX), &"reef_traps", "the reef is still the main line")
	assert_true(Journey.holds(INDEX, CHAIN))
	# Re-pinned 2026-12-15 (el-reparto): the mangrove may come at island 4 too, on a run whose island 3
	# did not offer it (test_el_reparto.gd).
	for index: int in [1, 2, 5, 6]:
		assert_false(Journey.holds(index, CHAIN), "the mangrove is islands 3 and 4's alone (%d)" % index)
	assert_true(Journey.holds(4, CHAIN), "el-reparto: island 4 may deal the mangrove")
	assert_eq(Journey.offers(INDEX, 0), [&"reef_traps", CHAIN] as Array[StringName], "seed 0 deals the main line first")
	var mangrove_first: int = 0
	for seed_value: int in range(1, 201):
		var offers: Array[StringName] = Journey.offers(INDEX, seed_value)
		assert_eq(offers.size(), 2, "seed %d: two offered" % seed_value)
		if offers[0] == CHAIN:
			mangrove_first += 1
	assert_gte(mangrove_first, 70, "the mangrove comes first often")
	assert_lte(mangrove_first, 130, "and so does the reef")
	assert_true(Journey.holds(4, &"lighthouse_caridad"), "island 4 still forks to the lighthouse")
	assert_true(Journey.holds(INDEX, &"rock_colony"), "el-reparto: island 3 may deal the rocky key")
	# el-ciclon and el-carguero: island 5 forks too (two of the reef, the storm key and the shipwreck reef).
	for index: int in [1, 2, 6]:
		assert_false(Journey.is_fork(index, 1), "island %d is a fixed stop" % index)


func test_land_crabs_come_out_the_patrol_may_and_the_sea_stays_out() -> void:
	var crab := catalog.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab_rules: int = 0
	for rule: CreatureSpawnRuleData in crab.spawn_rules:
		if rule.chain_families.has(DataEnums.ChainFamily.MANGROVE):
			crab_rules += 1
	assert_eq(crab_rules, 1, "the land crab's night beach rule holds the mangrove")
	var boat := catalog.get_entry(&"creatures", &"patrol_boat") as CreatureData
	var patrol_rules: int = 0
	for rule: CreatureSpawnRuleData in boat.spawn_rules:
		if rule.chain_families.has(DataEnums.ChainFamily.MANGROVE):
			patrol_rules += 1
			assert_lt(rule.chance, 1.0, "the patrol comes on some runs only")
	assert_eq(patrol_rules, 1, "the mid band's patrol rule names the mangrove")
	for id: StringName in SEA_CREATURES:
		var data := catalog.get_entry(&"creatures", id) as CreatureData
		if data == null:
			continue
		for rule: CreatureSpawnRuleData in data.spawn_rules:
			assert_false(rule.chain_families.has(DataEnums.ChainFamily.MANGROVE), "%s never swims into the channels" % id)
			assert_false(rule.chain_ids.has(CHAIN), "%s names no mangrove" % id)
