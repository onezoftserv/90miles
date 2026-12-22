extends GutTest
## la-desembocadura: the mangrove's river mouth and the bull shark (island-generation "The river
## painter", "Brackish water's edge", "The river mouth"; creatures-ai "Bull shark in the river",
## "Creature navigation", "Shark targeting"). The mangrove chain lists the variant and draws it on
## about one run in three; its overrides hand the generator the river painter, which cuts one river of
## brackish water from the far coast toward the hammock and never closer than its ring, and the island
## generates on every seed with every place reached over land and shallows; the passenger launch lies
## on the river's bank with its loot; the skiff's carrier may float on the river; the text writes the
## river's glyph and a client reads the same island back; the maze and the reef keep their text. Two
## bull sharks stand in the river by the launch and nowhere else; the creature grid swims the river;
## the shark strikes a lone swimmer and not one with company (a second player or a living companion);
## a noise that reaches it sends it off for 20 s while the reef shark pays it no mind; it keeps to its
## home range and to water it can swim to. The 1-player cases through the shell are in
## test_la_desembocadura_solo.gd, the networked ones in test_la_desembocadura_net.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"mangrove_maze"
const RIO: StringName = &"rio"
const LAUNCH: StringName = &"lancha_de_pasaje"
const SHARK: StringName = &"tiburon_toro"
const INDEX: int = 3
## The generated islands checked whole (the painter alone is checked over more seeds).
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
const LAUNCH_LOOT: Dictionary[StringName, int] = {&"life_vest": 3, &"inner_tube": 2, &"rope": 2, &"tarp": 1, &"driftwood": 2}
const SEA_KINDS: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS]

var catalog: ContentCatalog
var chain: ChainData
var rio: ChainVariantData
var _rivers: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	rio = chain.variant(RIO) if chain != null else null


func after_each() -> void:
	ChainVariants.unpin_all()
	NetManager.leave()


# The mangrove island for `seed_value` with the river mouth pinned (kept for the file's cases).
func _river(seed_value: int) -> GeneratedIsland:
	if not _rivers.has(seed_value):
		ChainVariants.pin(CHAIN, RIO)
		_rivers[seed_value] = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		ChainVariants.unpin_all()
	return _rivers[seed_value]


static func _cells_of(built: IslandLayout, kind: DataEnums.Terrain) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in built.size.y:
		for x: int in built.size.x:
			if built.terrain.terrain_at(Vector2i(x, y)) == kind:
				cells.append(Vector2i(x, y))
	return cells


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _nearest(cells: Array[Vector2i], to: Vector2i) -> int:
	var best: int = 1 << 20
	for cell: Vector2i in cells:
		best = mini(best, _chebyshev(cell, to))
	return best


# The 4-connected groups of `cells`.
static func _groups(cells: Array[Vector2i]) -> Array[Array]:
	var left: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		left[cell] = true
	var groups: Array[Array] = []
	for start: Vector2i in cells:
		if not left.has(start):
			continue
		var group: Array[Vector2i] = [start]
		left.erase(start)
		var head: int = 0
		while head < group.size():
			var cell: Vector2i = group[head]
			head += 1
			for step: Vector2i in IslandGrid.ORTHOGONAL:
				if left.has(cell + step):
					left.erase(cell + step)
					group.append(cell + step)
		groups.append(group)
	return groups


# The sea: the deep and shallow water joined to the grid's edge without crossing land or the river.
static func _sea(kinds: PackedInt32Array, grid: IslandGrid) -> Dictionary[Vector2i, bool]:
	var sea: Dictionary[Vector2i, bool] = {}
	var queue: Array[Vector2i] = []
	for y: int in grid.height:
		for x: int in grid.width:
			if x == 0 or y == 0 or x == grid.width - 1 or y == grid.height - 1:
				var cell := Vector2i(x, y)
				if SEA_KINDS.has(kinds[grid.index_of(cell)]):
					sea[cell] = true
					queue.append(cell)
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			var next: Vector2i = cell + step
			if sea.has(next) or not grid.has(next) or not SEA_KINDS.has(kinds[grid.index_of(next)]):
				continue
			sea[next] = true
			queue.append(next)
	return sea


# --- the variant -----------------------------------------------------------------------------------

func test_the_mangrove_lists_the_river_mouth() -> void:
	assert_not_null(rio, "the mangrove lists the river mouth")
	if rio == null:
		return
	assert_eq(rio.weight, 0.5, "against the standard's 1")
	assert_eq(rio.name_es, "La desembocadura")
	assert_eq(rio.name_en, "The river mouth")
	assert_false(rio.description_es.is_empty())
	assert_false(rio.description_en.is_empty())
	assert_false(rio.landing_line_es.is_empty(), "the players say so on landing")
	assert_false(rio.landing_line_en.is_empty())
	assert_eq(rio.signature_poi_id, LAUNCH, "the passenger launch in place of the tour boat")
	assert_eq(rio.poi_walk_s.get(LAUNCH, Vector2.ZERO), Vector2(10, 45), "the tour boat's walk band")
	assert_eq(rio.generation_overrides, {&"layout_rule": ChainData.LayoutRule.RIVER_MOUTH} as Dictionary[StringName, Variant], "the painter alone")
	assert_eq(rio.override_problems(chain), PackedStringArray(), "the overrides are the chain's own fields")
	assert_true(rio.poi_ids.is_empty(), "no POI of its own besides the launch")
	assert_true(rio.routes.is_empty(), "the chain's routes")
	var copy: ChainData = ChainVariants.generating(IslandGrowth.at_index(chain, INDEX), rio)
	assert_eq(copy.layout_rule, ChainData.LayoutRule.RIVER_MOUTH, "the generator's copy paints a river")
	assert_eq(copy.signature_poi_id, LAUNCH)
	assert_eq(copy.land_cells, chain.land_cells, "the maze's land")
	assert_eq(chain.layout_rule, ChainData.LayoutRule.MANGROVE_MAZE, "the chain itself is left alone")
	assert_true(IslandGenerator.PAINTERS.has(ChainData.LayoutRule.RIVER_MOUTH), "the river has its painter")
	var launch := catalog.get_entry(&"pois", LAUNCH) as PoiData
	assert_not_null(launch, "the launch loads")
	if launch == null:
		return
	assert_eq(launch.placement, DataEnums.Placement.LAGOON_EDGE, "on the bank of brackish water")
	assert_eq(launch.anchor_terrain, [T.MANGROVE] as Array[DataEnums.Terrain], "in the roots")
	assert_true(launch.stands, "it stands as scenery")
	var loot: Dictionary[StringName, int] = {}
	for entry: SpawnEntryData in launch.loot:
		assert_eq(entry.within_tiles, 3, "%s lies by the launch" % entry.ref_id)
		assert_eq(entry.count.x, entry.count.y, "%s: a fixed count" % entry.ref_id)
		loot[entry.ref_id] = entry.count.x
	assert_eq(loot, LAUNCH_LOOT, "the vests, tubes, rope, tarp and planks aboard")


func test_the_river_mouth_is_drawn_on_about_one_mangrove_in_three() -> void:
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var pick: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		if pick != null:
			assert_eq(pick.id, RIO)
			drawn += 1
	assert_between(drawn, 100, 168, "25%% to 42%% of 400 runs (%d)" % drawn)
	assert_null(ChainVariants.pick(chain, INDEX, 0), "seed 0 is the standard")


# --- the painter -----------------------------------------------------------------------------------

func test_the_painter_cuts_one_river_from_the_far_coast_short_of_the_hammock() -> void:
	var copy: ChainData = ChainVariants.generating(IslandGrowth.at_index(chain, INDEX), rio)
	var painted_count: int = 0
	for seed_value: int in range(1, 201):
		var land_rng := RandomNumberGenerator.new()
		land_rng.seed = seed_value * 7919
		var bands_rng := RandomNumberGenerator.new()
		bands_rng.seed = seed_value * 104729
		var painted: Dictionary = RiverMouthPainter.paint(copy, land_rng, bands_rng)
		if not (painted["failures"] as PackedStringArray).is_empty():
			continue
		painted_count += 1
		var grid: IslandGrid = painted["grid"]
		var kinds: PackedInt32Array = painted["terrain"]
		var river: PackedInt32Array = painted["river"]
		var hammock: PackedInt32Array = painted["hammock"]
		assert_eq(painted["land_count"], painted["land_target"], "seed %d: the ponds take the rest" % seed_value)
		var river_cells: Array[Vector2i] = []
		var hammock_cells: Array[Vector2i] = []
		var land_x: int = 0
		var land_n: int = 0
		var beach_x: int = 0
		var beach_n: int = 0
		var wrong: PackedStringArray = []
		for i: int in kinds.size():
			var cell: Vector2i = grid.cell_of(i)
			if river[i] != 0:
				river_cells.append(cell)
				if kinds[i] != T.BRACKISH:
					wrong.append("river %s is %d" % [cell, kinds[i]])
			elif kinds[i] == T.BRACKISH:
				wrong.append("brackish %s off the river" % cell)
			if hammock[i] != 0:
				hammock_cells.append(cell)
			if not TerrainQuery.is_water(kinds[i]):
				land_x += cell.x
				land_n += 1
			if kinds[i] == T.BEACH:
				beach_x += cell.x
				beach_n += 1
		assert_eq(wrong, PackedStringArray(), "seed %d: the river is brackish water, and only the river" % seed_value)
		assert_gt(river_cells.size(), 0, "seed %d: a river" % seed_value)
		assert_eq(_groups(river_cells).size(), 1, "seed %d: one river" % seed_value)
		var near_hammock: int = 1 << 20
		for cell: Vector2i in river_cells:
			near_hammock = mini(near_hammock, _nearest(hammock_cells, cell))
		assert_between(near_hammock, MangroveMazePainter.HAMMOCK_FROM_WATER, RiverMouthPainter.HEAD_FROM_HAMMOCK, "seed %d: it ends by the hammock, short of its ring" % seed_value)
		# One mouth: the river cells beside the sea lie together, east of the lee's beach.
		var sea: Dictionary[Vector2i, bool] = _sea(kinds, grid)
		var mouth: Array[Vector2i] = []
		for cell: Vector2i in river_cells:
			for step: Vector2i in IslandGrid.ORTHOGONAL:
				if sea.has(cell + step):
					mouth.append(cell)
					break
		assert_gt(mouth.size(), 0, "seed %d: it opens on the sea" % seed_value)
		for cell: Vector2i in mouth:
			assert_lte(_chebyshev(cell, mouth[0]), RiverMouthPainter.MOUTH_WIDTH + RiverMouthPainter.MOUTH_STEPS, "seed %d: one mouth (%s and %s)" % [seed_value, mouth[0], cell])
		if beach_n > 0 and not mouth.is_empty():
			var mouth_x: int = 0
			for cell: Vector2i in mouth:
				mouth_x += cell.x
			assert_gt(mouth_x * beach_n, beach_x * mouth.size(), "seed %d: the mouth lies away from the lee's beach" % seed_value)
	assert_gte(painted_count, 170, "nearly every attempt paints (%d of 200); the generator rerolls the rest" % painted_count)


func test_the_pinned_river_mouth_generates_on_every_seed() -> void:
	for seed_value: int in SEEDS:
		var island := _river(seed_value)
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_eq(island.report.get("failures", PackedStringArray()), PackedStringArray(), "seed %d: no failure" % seed_value)
		if island.fallback:
			continue
		var layout: IslandLayoutData = island.layout
		var built: IslandLayout = island.built
		assert_eq(ChainVariants.variant_id(layout), RIO, "seed %d: the river mouth" % seed_value)
		assert_eq(layout.get_display_name("es"), "La desembocadura")
		var ids: Array[StringName] = layout.poi_cells.keys()
		assert_true(ids.has(LAUNCH), "seed %d: the launch stands" % seed_value)
		assert_false(ids.has(&"lancha_turistica"), "seed %d: in place of the tour boat" % seed_value)
		for id: StringName in [&"cangrejal", &"hamaca_dura"]:
			assert_true(ids.has(id), "seed %d: %s, as on the maze" % [seed_value, id])
		var counts: Dictionary[int, int] = {}
		for y: int in built.size.y:
			for x: int in built.size.x:
				var kind: int = built.terrain.terrain_at(Vector2i(x, y))
				counts[kind] = counts.get(kind, 0) + 1
		for kind: int in counts:
			assert_true([T.DEEP, T.SHALLOWS, T.BRACKISH, T.BEACH, T.MANGROVE, T.HAMMOCK].has(kind), "seed %d: no other ground (%d)" % [seed_value, kind])
		var land: int = counts.get(T.MANGROVE, 0) + counts.get(T.HAMMOCK, 0) + counts.get(T.BEACH, 0)
		assert_between(land, chain.land_cells.x, chain.land_cells.y, "seed %d: the maze's land count" % seed_value)
		assert_gt(counts.get(T.BRACKISH, 0), 0, "seed %d: a river" % seed_value)
		# The launch on the bank, in the roots, beside the river.
		var anchor: Vector2i = layout.poi_cells.get(LAUNCH, Vector2i(-1, -1))
		assert_eq(built.terrain.terrain_at(anchor), T.MANGROVE, "seed %d: the launch lies in the roots" % seed_value)
		var by_river: bool = false
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			by_river = by_river or built.terrain.terrain_at(anchor + step) == T.BRACKISH
		assert_true(by_river, "seed %d: on the river's bank" % seed_value)
		# Everything is reached on foot or wading, never by swimming the river.
		var walked: Dictionary[Vector2i, int] = built.walk_distances_from(built.solo_spawn)
		var cut_off: Array[Vector2i] = []
		for y: int in built.size.y:
			for x: int in built.size.x:
				var cell := Vector2i(x, y)
				if not TerrainQuery.is_water(built.terrain.terrain_at(cell)) and not walked.has(cell):
					cut_off.append(cell)
		assert_eq(cut_off, [] as Array[Vector2i], "seed %d: every bit of land is reached over land and shallows" % seed_value)
		for pickup: Dictionary in built.pickups:
			assert_true(walked.has(pickup["cell"]), "seed %d: %s at %s is reached" % [seed_value, pickup["item_id"], pickup["cell"]])
		for id: StringName in layout.poi_cells:
			assert_true(walked.has(layout.poi_cells[id]), "seed %d: %s is reached" % [seed_value, id])
		# The roots never touch deep water; the spit's sand reaches furthest to the lee.
		var westmost := Vector2i(built.size.x, 0)
		for y: int in built.size.y:
			for x: int in built.size.x:
				var cell := Vector2i(x, y)
				var kind: int = built.terrain.terrain_at(cell)
				if kind == T.MANGROVE:
					for step: Vector2i in IslandGrid.EIGHT:
						assert_ne(built.terrain.terrain_at(cell + step), T.DEEP, "seed %d: no root at %s touches deep water" % [seed_value, cell])
				if not TerrainQuery.is_water(kind) and x < westmost.x:
					westmost = cell
		assert_eq(built.terrain.terrain_at(westmost), T.BEACH, "seed %d: the spit to the lee" % seed_value)
		# The launch's loot within 3 tiles of it.
		var loot: Dictionary[StringName, int] = {}
		for pickup: Dictionary in built.pickups:
			if pickup.get("group", &"") == &"pasaje":
				loot[pickup["item_id"]] = loot.get(pickup["item_id"], 0) + int(pickup["count"])
				assert_lte(_chebyshev(pickup["cell"], anchor), 3, "seed %d: %s by the launch" % [seed_value, pickup["item_id"]])
		assert_eq(loot, LAUNCH_LOOT, "seed %d: the launch's loot" % seed_value)
		assert_true(layout.route_ids.has(&"raft"), "seed %d: the raft leaves" % seed_value)
		assert_true(layout.route_ids.has(&"esquife"), "seed %d: so does the skiff" % seed_value)
		assert_eq(built.problems(), PackedStringArray(), "seed %d: builds clean" % seed_value)


func test_a_lone_player_finds_a_whole_raft_by_the_river() -> void:
	var raft := catalog.get_entry(&"recipes", &"raft") as RecipeData
	for seed_value: int in SEEDS.slice(0, 6):
		var island := _river(seed_value)
		var found: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			found[pickup["item_id"]] = found.get(pickup["item_id"], 0) + int(pickup["count"])
		for id: StringName in raft.inputs:
			assert_gte(found.get(id, 0), raft.inputs[id], "seed %d: enough %s for one raft" % [seed_value, id])


func test_the_skiff_lies_by_water_its_carrier_beside_it_on_the_river_or_the_shallows() -> void:
	for seed_value: int in SEEDS.slice(0, 6):
		var island := _river(seed_value)
		var built: IslandLayout = island.built
		var start: Vector2i = island.layout.route_starts.get(&"esquife", Vector2i(-1, -1))
		assert_gte(start.x, 0, "seed %d: the skiff has its place" % seed_value)
		if start.x < 0:
			continue
		var carrier: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, start, [] as Array[Vector2i], IslandRoutes.STARTER_WATER)
		assert_true([T.SHALLOWS, T.BRACKISH].has(built.terrain.terrain_at(carrier)), "seed %d: its carrier floats on the river or wading water" % seed_value)
		assert_eq(absi(carrier.x - start.x) + absi(carrier.y - start.y), 1, "seed %d: beside its starter" % seed_value)
	# The sea's water is still the default: a lagoon's brackish cell is never a dolphin's.
	var sea_only: Vector2i = IslandRoutes.shore_water_cell(_river(1).built.terrain, _river(1).built.size, _river(1).built.solo_spawn, [] as Array[Vector2i])
	assert_true(SEA_KINDS.has(_river(1).built.terrain.terrain_at(sea_only)), "a carrier with no starter floats on the sea")


func test_a_standard_mangrove_is_the_maze_it_was() -> void:
	var bare := chain.duplicate() as ChainData
	bare.variants = [] as Array[ChainVariantData]
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in [1, 2, 3, 4]:
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, bare, catalog)
		assert_eq(island.island_hash, plain.island_hash, "seed %d: the same text as with no variant" % seed_value)
		var text: String = IslandLayoutWriter.write(island.layout)
		assert_false(text.contains("\nvariant "), "seed %d: no variant line" % seed_value)
		assert_false(text.contains("terrain ( "), "seed %d: no river glyph" % seed_value)
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	var reef_island := IslandGenerator.generate(1, INDEX, reef)
	for glyph: String in reef_island.layout.terrain_glyphs:
		assert_ne(reef_island.layout.terrain_glyphs[glyph], T.BRACKISH, "a reef writes no river, so its text and hash are as before")


func test_a_client_builds_the_hosts_river_mouth_from_its_text() -> void:
	ChainVariants.pin(CHAIN, RIO)
	var host: Dictionary = IslandSource.resolve(CHAIN, INDEX, 3, catalog)
	var text: String = IslandSource.text_of(host)
	ChainVariants.unpin_all()
	assert_true(text.contains("\nvariant rio"), "the text names the river mouth")
	assert_true(text.contains("terrain ( %d" % T.BRACKISH), "the river's glyph")
	var read: IslandLayoutData = IslandSource.layout_from_text(text, catalog)
	assert_not_null(read, "the text reads")
	if read == null:
		return
	var layout: IslandLayoutData = host["layout"]
	assert_eq(read.rows, layout.rows, "the host's rows")
	assert_eq(ChainVariants.variant_id(read), RIO)
	assert_eq(IslandSource.hash_of(read), host["island_hash"], "the host's hash")
	assert_eq(read.get_display_name("es"), "La desembocadura")
	assert_eq(read.get_display_name("en"), "The river mouth")
	var rebuilt := IslandLayout.build(read)
	assert_eq(rebuilt.problems(), PackedStringArray(), "builds clean")
	assert_eq(_cells_of(rebuilt, T.BRACKISH), _cells_of(IslandLayout.build(layout), T.BRACKISH), "the same river")
	assert_eq(read.poi_cells.get(LAUNCH, Vector2i(-1, -1)), layout.poi_cells.get(LAUNCH, Vector2i(-2, -2)), "the same launch")


# --- the bull sharks' posts ------------------------------------------------------------------------

func test_two_bull_sharks_stand_in_the_river_by_the_launch_and_none_on_a_maze() -> void:
	var standard: CreaturePostTable = CreaturePostTable.standard()
	# el-hoyo-azul re-pin (2026-12-15): the blue hole's lionfish are appended after the bull sharks, so
	# their row is no longer the last one. The table here ends at the bull sharks' row.
	var at: int = -1
	for k: int in standard.rules.size():
		if standard.rules[k].creature_id == SHARK:
			at = k
	var later_ids: Array[StringName] = []
	for later: CreaturePostRule in standard.rules.slice(at + 1):
		later_ids.append(later.creature_id)
	# las-gaviotas re-pin (2026-12-15): the lighthouse garden's gulls are appended after the lionfish.
	# los-ratones re-pin (2026-12-16): the freighter's hull rats are appended after the gulls.
	# los-bobos-de-la-boya re-pin (2026-12-22): then the buoy's boobies.
	assert_eq(later_ids, [&"pez_leon", &"seagull", &"rata", &"pajaro_bobo"] as Array[StringName], "only the lionfish's rule (el-hoyo-azul), the garden gulls' (las-gaviotas) and the hull rats' (los-ratones) come after it")
	var table := CreaturePostTable.new()
	table.rules = standard.rules.slice(0, at + 1)
	var rule: CreaturePostRule = table.rules[-1]
	assert_eq(rule.creature_id, SHARK, "after every older rule, so no other rule's roll moves")
	assert_eq(rule.terrain, [T.BRACKISH] as Array[DataEnums.Terrain], "in the river")
	assert_eq(rule.near_poi_id, LAUNCH)
	var before := CreaturePostTable.new()
	before.rules = table.rules.slice(0, table.rules.size() - 1)
	for seed_value: int in SEEDS.slice(0, 8):
		var island := _river(seed_value)
		var built: IslandLayout = island.built
		var posts: Array[Dictionary] = CreaturePosts.pick(built, table, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		var others: Array[Dictionary] = CreaturePosts.pick(built, before, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		assert_eq(posts.slice(0, others.size()), others, "seed %d: every other post stands where it stood" % seed_value)
		var mine: Array[Dictionary] = posts.slice(others.size())
		assert_eq(mine.size(), 2, "seed %d: two bull sharks" % seed_value)
		var launch: Vector2i = built.poi_cells.get(LAUNCH, Vector2i(-1, -1))
		for k: int in mine.size():
			var cell: Vector2i = mine[k]["cell"]
			assert_eq(mine[k]["id"], SHARK)
			assert_eq(built.terrain.terrain_at(cell), T.BRACKISH, "seed %d: in the river" % seed_value)
			assert_lte(_chebyshev(cell, launch), rule.near_tiles, "seed %d: by the launch" % seed_value)
			assert_gte(_chebyshev(cell, built.solo_spawn), rule.min_landing_tiles, "seed %d: away from the landing" % seed_value)
			for j: int in k:
				assert_gt(_chebyshev(cell, mine[j]["cell"]), rule.clear_tiles, "seed %d: clear of each other" % seed_value)
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in [1, 2, 3]:
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var posts: Array[Dictionary] = CreaturePosts.pick(island.built, table, INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
		for post: Dictionary in posts:
			assert_ne(post["id"], SHARK, "seed %d: the maze has no bull shark" % seed_value)


func test_the_bull_shark_is_data_on_the_reef_sharks_brain() -> void:
	var data := catalog.get_entry(&"creatures", SHARK) as CreatureData
	assert_not_null(data, "the bull shark loads")
	if data == null:
		return
	assert_eq(data.behavior, CreatureData.Behavior.PATROL_CIRCLE_STRIKE, "the reef shark's machine")
	assert_true(CreatureBrain.for_behavior(data.behavior) is PatrolCircleStrike)
	assert_eq(data.health, 70)
	assert_eq(data.speed_tiles_s, 4.0)
	assert_eq(data.damage, 30.0)
	assert_eq(data.keep_off_shore_tiles, 0, "up to the bank")
	assert_true(data.strike_conditions.has(CreatureData.TargetCondition.ALONE), "a lone swimmer")
	assert_eq(data.alone_radius_tiles, 5.0)
	assert_eq(data.prowl_tiles, 14.0, "its home range")
	assert_true(data.spawn_rules.is_empty(), "only at its posts")
	assert_true(data.creature_tags.has(DataEnums.CreatureTag.SHARK))
	var noise := PatrolCircleStrike.noise_counter(data)
	assert_not_null(noise, "a noise sends it off")
	if noise != null:
		assert_eq(noise.duration_s, 20.0)
	var reef := catalog.get_entry(&"creatures", &"reef_shark") as CreatureData
	assert_null(PatrolCircleStrike.noise_counter(reef), "the reef shark keeps no ear for noise")
	assert_false(reef.strike_conditions.has(CreatureData.TargetCondition.ALONE), "nor strikes a lone swimmer as such")
	assert_eq(reef.prowl_tiles, 0.0, "nor keeps a home range")
	assert_eq(data.codex_order, 16, "the bestiary's row")
	assert_false(data.sight_line_es.is_empty(), "the album's line")
	assert_false(data.hint_es.is_empty())
	var row: Apunte = ApuntesTable.standard().row_for(SHARK)
	assert_not_null(row, "its libreta note")
	if row != null:
		assert_eq(row.mark_states, [&"CIRCLE"] as Array[StringName], "marked while it circles")
		for name: StringName in row.aware_states + row.mark_states:
			assert_true(PatrolCircleStrike.new().names().has(name), "%s is a state of its brain" % name)


# --- the river's water -----------------------------------------------------------------------------

# A 30x20 mangrove key: roots everywhere, deep sea along the east edge, a river of brackish water 3
# wide from the sea at x = 26 west to x = 6, and a pond of shallows north of it, cut off by roots.
func _river_rig() -> CreatureRig:
	var rig := CreatureRig.make(self)
	rig.terrain.fill_rect(Rect2i(0, 0, CreatureRig.SIZE.x, CreatureRig.SIZE.y), T.MANGROVE)
	rig.terrain.fill_rect(Rect2i(27, 0, 3, CreatureRig.SIZE.y), T.DEEP)
	rig.terrain.fill_rect(Rect2i(6, 14, 21, 3), T.BRACKISH)
	rig.terrain.fill_rect(Rect2i(10, 8, 3, 3), T.SHALLOWS)
	rig.world.nav = CreatureNav.build(rig.terrain, CreatureRig.SIZE)
	return rig


# A companion body as the party's are to the creatures: a node of the group with `alive`.
func _companion(cell: Vector2i) -> Node2D:
	var script := GDScript.new()
	script.source_code = "extends Node2D\nvar alive: bool = true\n"
	script.reload()
	var companion := Node2D.new()
	companion.set_script(script)
	add_child_autofree(companion)
	companion.add_to_group(CompanionState.GROUP)
	companion.global_position = CreatureRig.center(cell)
	return companion


func _bull(rig: CreatureRig, cell: Vector2i, circle_s: float = 5.0) -> Creature:
	var data := (catalog.get_entry(&"creatures", SHARK) as CreatureData).duplicate() as CreatureData
	data.circle_time_s = Vector2(circle_s, circle_s)
	return rig.creature(SHARK, cell, data)


func test_the_creature_grid_swims_up_the_river() -> void:
	NetManager.start_solo()
	var rig := _river_rig()
	var water: AStarGrid2D = rig.world.nav.water(0)
	assert_true(CreatureNav.is_open(water, Vector2i(15, 15)), "the river is water")
	assert_false(water.get_id_path(Vector2i(28, 15), Vector2i(7, 15)).is_empty(), "from the sea up the river to its head")
	assert_true(water.get_id_path(Vector2i(28, 15), Vector2i(11, 9)).is_empty(), "the pond is not joined to it")
	assert_false(CreatureNav.is_open(water, Vector2i(15, 12)), "the bank is not")
	assert_false(CreatureNav.is_open(rig.world.nav.water(2), Vector2i(15, 14)), "a shark that keeps off the shore stays off the river's edges")


func test_one_body_of_water_joins_the_sea_to_the_river_until_the_tide_joins_the_pond() -> void:
	NetManager.start_solo()
	var nav: CreatureNav = _river_rig().world.nav
	assert_true(nav.joined(0, Vector2i(28, 15), Vector2i(7, 15)), "the sea and the river's head are one water")
	assert_false(nav.joined(0, Vector2i(28, 15), Vector2i(11, 9)), "the pond is water of its own")
	assert_false(nav.joined(0, Vector2i(28, 15), Vector2i(15, 12)), "a bank joins nothing")
	assert_true(nav.joined(0, Vector2i(11, 9), Vector2i(11, 9)), "a water cell is joined to itself")
	for y: int in range(11, 14):
		nav.set_tide_cell(Vector2i(11, y), T.SHALLOWS)
	assert_true(nav.joined(0, Vector2i(28, 15), Vector2i(11, 9)), "once the tide floods the roots between them, the pond joins the river")
	nav.set_tide_cell(Vector2i(11, 12), T.MANGROVE)
	assert_false(nav.joined(0, Vector2i(28, 15), Vector2i(11, 9)), "and parts again when it ebbs")


func test_the_bull_shark_strikes_a_lone_swimmer() -> void:
	NetManager.start_solo()
	var rig := _river_rig()
	var body := rig.player(Vector2i(12, 15))
	var shark := _bull(rig, Vector2i(16, 15))
	var health: float = body.meters.health
	rig.run(9.0)
	assert_eq(body.meters.health, health - 30.0, "one strike for 30, though it did not bleed")
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "and now it bleeds")
	assert_eq(shark.data.id, SHARK)


func test_company_keeps_the_bull_shark_off() -> void:
	NetManager.start_solo()
	var rig := _river_rig()
	var body := rig.player(Vector2i(12, 15))
	var friend := rig.player(Vector2i(13, 16))
	_bull(rig, Vector2i(16, 15))
	var health: float = body.meters.health
	var friend_health: float = friend.meters.health
	rig.run(12.0)
	assert_eq(body.meters.health, health, "two swimmers together are left alone")
	assert_eq(friend.meters.health, friend_health)
	assert_eq(rig.world.company_near(body, 5.0), 1, "each keeps the other company")
	friend.global_position = CreatureRig.center(Vector2i(25, 15))
	assert_eq(rig.world.company_near(body, 5.0), 0, "past five tiles a friend is no company")


func test_a_living_companion_is_company_and_a_dead_one_is_not() -> void:
	NetManager.start_solo()
	var rig := _river_rig()
	var body := rig.player(Vector2i(12, 15))
	var companion := _companion(Vector2i(12, 13))
	assert_eq(rig.world.company_near(body, 5.0), 1, "a companion on the bank keeps you company")
	companion.set(&"alive", false)
	assert_eq(rig.world.company_near(body, 5.0), 0, "a dead one does not")
	assert_true(PatrolCircleStrike.qualifies(body, catalog.get_entry(&"creatures", SHARK) as CreatureData, rig.world), "alone again")
	assert_false(PatrolCircleStrike.qualifies(body, catalog.get_entry(&"creatures", SHARK) as CreatureData), "without a world ALONE never holds (the crossing)")


func test_a_noise_sends_it_off_for_twenty_seconds_and_the_reef_shark_pays_no_mind() -> void:
	NetManager.start_solo()
	var rig := _river_rig()
	var events := WorldEvents.new()
	add_child_autofree(events)
	rig.world.events = events
	var body := rig.player(Vector2i(12, 15))
	var bull := _bull(rig, Vector2i(16, 15), 5.0)
	var reef := rig.shark(Vector2i(28, 5), 5.0)
	rig.run(2.0)
	assert_eq(bull.state_name(), &"CIRCLE", "it circles the lone swimmer")
	events.make_noise(body.global_position, 15.0, &"conch_horn")
	rig.run(0.1)
	var brain := bull.brain as PatrolCircleStrike
	assert_eq(brain.scares, 1, "the guamo reached it")
	assert_eq(bull.state_name(), &"LEAVE", "it swims off")
	assert_eq(bull.windup, 0.0, "its fin goes down")
	assert_eq((reef.brain as PatrolCircleStrike).scares, 0, "the reef shark pays it no mind")
	var health: float = body.meters.health
	rig.run(19.8)
	assert_eq(body.meters.health, health, "nothing for twenty seconds")
	var back_s: float = 0.0
	while back_s < 90.0 and body.meters.health >= health:
		rig.run(1.0)
		back_s += 1.0
	assert_lt(body.meters.health, health, "then it comes back for the lone swimmer (%.0f s later)" % back_s)


func test_a_noise_that_does_not_reach_it_changes_nothing() -> void:
	NetManager.start_solo()
	var rig := _river_rig()
	var events := WorldEvents.new()
	add_child_autofree(events)
	rig.world.events = events
	rig.player(Vector2i(12, 15))
	var bull := _bull(rig, Vector2i(16, 15), 8.0)
	rig.run(2.0)
	events.make_noise(CreatureRig.center(Vector2i(2, 2)), 2.0, &"swing")
	rig.run(0.1)
	assert_eq((bull.brain as PatrolCircleStrike).scares, 0, "a swing far off is not heard")
	assert_eq(bull.state_name(), &"CIRCLE")


func test_it_keeps_to_its_home_range_and_to_water_it_can_swim() -> void:
	NetManager.start_solo()
	var rig := _river_rig()
	var bull := _bull(rig, Vector2i(10, 15))
	var wader := rig.player(Vector2i(11, 9))
	var health: float = wader.meters.health
	var farthest: int = 0
	for i: int in 120:
		rig.run(1.0)
		var cell: Vector2i = CreatureNav.cell_of(bull.position)
		farthest = maxi(farthest, _chebyshev(cell, Vector2i(10, 15)))
		assert_true(CreatureNav.is_open(rig.world.nav.water(0), cell), "it stays in the water (%s)" % cell)
	assert_lte(farthest, 15, "within its home range of 14 (and a step)")
	assert_eq(wader.meters.health, health, "a wader in a pond it cannot swim to is out of its reach")
