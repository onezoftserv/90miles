extends GutTest
## las-noventa-millas: the final approach (island-generation "Tidal sandbar painter", "Final bar
## contents", "Offshore POIs", "A POI's sign", "A landing with no raft"; weather-daynight "The last
## tide"; journey "The final bar"). The bar generates on every seed: a low crescent of sand ringed by
## its flats, nothing else; it holds its wrack line, the raft's three ways and nothing more; the piling,
## when it stands, is six tiles off the sand with its board; the text round-trips the board; the
## tide's rings, steps and times are pure and the shipped tuning is sound; island 6 of the shipped
## journey is the bar on every run, at mile 70; the raftless kit tops any party's raft up to what the
## bar's driftwood finishes. The 1-player cases through the shell are in
## test_las_noventa_millas_solo.gd, the networked ones in test_las_noventa_millas_net.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"final_sandbar"
const INDEX: int = 6
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]
## Seeds whose bar (island 6) has the piling, and one whose bar has not.
const PILING_SEED: int = 1
const BARE_SEED: int = 2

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


static func _is_land(kind: int) -> bool:
	return not TerrainQuery.is_water(kind)


# The Chebyshev distance from `cell` to the nearest land of `built`, up to `reach` (reach + 1: none).
static func _to_land(built: IslandLayout, cell: Vector2i, reach: int) -> int:
	for r: int in range(0, reach + 1):
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) == r and _is_land(built.terrain.terrain_at(cell + Vector2i(dx, dy))):
					return r
	return reach + 1


func test_the_chain_is_the_final_family_with_one_tide() -> void:
	assert_not_null(chain, "the final bar's chain is in the catalog")
	if chain == null:
		return
	assert_eq(chain.family, DataEnums.ChainFamily.FINAL)
	assert_eq(chain.layout_rule, ChainData.LayoutRule.TIDAL_SANDBAR)
	assert_true(chain.submerged_at_high_tide, "the bar goes under")
	assert_eq(chain.time_limit_s, 360.0, "one tide: six minutes")
	assert_eq(chain.creature_types_per_island, Vector2i.ZERO, "nothing lives on it")
	assert_true(IslandGenerator.PAINTERS[ChainData.LayoutRule.TIDAL_SANDBAR] == FinalBarPainter, "the bar has its own painter")


func test_the_bar_generates_on_every_seed_a_crescent_of_sand_in_its_flats() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: no fallback" % seed_value)
		var built: IslandLayout = island.built
		var land: int = 0
		for y: int in built.size.y:
			for x: int in built.size.x:
				var cell := Vector2i(x, y)
				var kind: int = built.terrain.terrain_at(cell)
				assert_true([T.BEACH, T.SHALLOWS, T.DEEP].has(kind), "seed %d: sand and sea only (%d at %s)" % [seed_value, kind, cell])
				if kind == T.BEACH:
					land += 1
		assert_between(land, chain.land_cells.x, chain.land_cells.y, "seed %d: a bar of %d to %d cells of sand" % [seed_value, chain.land_cells.x, chain.land_cells.y])
		var deepest: int = 0
		var rings: Dictionary[Vector2i, int] = TideKeeper.rings_of(built)
		for cell: Vector2i in rings:
			deepest = maxi(deepest, rings[cell])
		assert_between(deepest, 2, chain.max_inland_distance_tiles, "seed %d: low and narrow, a ridge 2 to %d deep" % [seed_value, chain.max_inland_distance_tiles])
		assert_eq(rings.size(), land, "seed %d: every grain of sand has its ring" % seed_value)


func test_the_flats_ring_the_sand_and_the_deep_starts_past_them() -> void:
	for seed_value: int in [1, 7, 13]:
		var built: IslandLayout = _island(seed_value).built
		for y: int in built.size.y:
			for x: int in built.size.x:
				var cell := Vector2i(x, y)
				var kind: int = built.terrain.terrain_at(cell)
				if kind == T.BEACH:
					continue
				var away: int = _to_land(built, cell, chain.shallows_width_tiles.y + 1)
				if away <= chain.shallows_width_tiles.x:
					assert_eq(kind, T.SHALLOWS, "seed %d: %s, %d off the sand, is the flats" % [seed_value, cell, away])
				elif away > chain.shallows_width_tiles.y:
					assert_eq(kind, T.DEEP, "seed %d: %s, past the flats, is deep" % [seed_value, cell])


func test_the_bar_holds_its_wrack_line_a_raft_and_nothing_more() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var ids: Array[StringName] = []
		for poi: Dictionary in island.pois:
			ids.append(poi["id"])
		assert_true(ids.has(&"resaca_del_banco"), "seed %d: the wrack line" % seed_value)
		for id: StringName in ids:
			assert_true([&"resaca_del_banco", &"el_pilote"].has(id), "seed %d: nothing else stands (%s)" % [seed_value, id])
		var found: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			found[pickup["item_id"]] = found.get(pickup["item_id"], 0) + int(pickup["count"])
		assert_eq(found, {&"driftwood": 6} as Dictionary[StringName, int], "seed %d: six sticks the tide left, more na'" % seed_value)
		assert_eq(island.layout.route_ids, [&"raft", &"tarp_sail", &"gulf_stream"] as Array[StringName], "seed %d: the raft, under sail or on the current" % seed_value)
		assert_true(island.built.raft_site.x >= 0, "seed %d: a raft site" % seed_value)
		assert_eq(island.built.terrain.terrain_at(island.built.raft_site), T.BEACH, "seed %d: on the sand" % seed_value)


func test_the_piling_stands_six_tiles_off_the_sand_with_its_board() -> void:
	var standing: int = 0
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var built: IslandLayout = island.built
		var anchor := Vector2i(-1, -1)
		for poi: Dictionary in island.pois:
			if poi["id"] == &"el_pilote":
				anchor = poi["anchor"]
		if anchor.x < 0:
			assert_eq(built.signs.size(), 0, "seed %d: no piling, no board" % seed_value)
			continue
		standing += 1
		assert_eq(built.terrain.terrain_at(anchor), T.SHALLOWS, "seed %d: in the flats" % seed_value)
		assert_eq(_to_land(built, anchor, 8), 6, "seed %d: six tiles off the sand, a swim, not a wade" % seed_value)
		assert_eq(built.signs.size(), 1, "seed %d: one board" % seed_value)
		if built.signs.size() != 1:
			continue
		assert_eq(built.signs[0]["cell"], anchor, "seed %d: on the piling" % seed_value)
		var board := built.signs[0]["sign"] as IslandSignData
		assert_eq(board.look, &"pilote")
		assert_string_starts_with(board.text_es, "AVISO OFICIAL.")
		assert_string_starts_with(board.text_en, "OFFICIAL NOTICE.")
	assert_between(standing, 5, 15, "the piling stands on about half the bars")
	assert_true(_island(PILING_SEED).pois.any(func(poi: Dictionary) -> bool: return poi["id"] == &"el_pilote"), "seed %d has it" % PILING_SEED)
	assert_false(_island(BARE_SEED).pois.any(func(poi: Dictionary) -> bool: return poi["id"] == &"el_pilote"), "seed %d has not" % BARE_SEED)


func test_the_text_round_trips_the_board() -> void:
	var island := _island(PILING_SEED)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_true(text.contains("sign "), "the board is a sign line")
	var back: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(back, "the text parses")
	if back == null:
		return
	assert_eq(back.rows, island.layout.rows)
	assert_eq(back.poi_cells, island.layout.poi_cells)
	assert_eq(IslandLayoutWriter.write(back), text, "and writes back the same")
	var rebuilt := IslandLayout.build(back)
	assert_eq(rebuilt.problems(), PackedStringArray(), "the text builds clean")
	assert_eq(rebuilt.signs.size(), 1)
	if rebuilt.signs.size() == 1:
		assert_eq(rebuilt.signs[0]["cell"], island.built.signs[0]["cell"], "the board where it stood")
		assert_eq((rebuilt.signs[0]["sign"] as IslandSignData).text_es, (island.built.signs[0]["sign"] as IslandSignData).text_es)
		assert_eq(rebuilt.terrain.terrain_at(rebuilt.signs[0]["cell"]), T.SHALLOWS, "still in the water")


func test_a_reef_writes_no_board() -> void:
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	var island := IslandGenerator.generate(1, 5, reef)
	assert_eq(island.built.signs.size(), 0, "a reef's POIs carry no board, so its text and hash are as before")


func test_the_fallback_island_passes() -> void:
	var spare: GeneratedIsland = IslandGenerator.spare_island(chain)
	assert_false(spare.fallback, "the fallback island is found within the cap")
	assert_eq(IslandValidator.check(chain, spare.built, spare.pois, catalog), PackedStringArray(), "and passes the checks")


func test_rings_count_inward_from_the_water() -> void:
	# A 7x5 block of sand in the sea: rings 1 on its edge, 2 inside, 3 on its middle row.
	var built := IslandLayout.new()
	built.size = Vector2i(11, 9)
	built.terrain = GridTerrain.new()
	built.terrain.default_terrain = T.DEEP
	for y: int in built.size.y:
		for x: int in built.size.x:
			var sand: bool = x >= 2 and x <= 8 and y >= 2 and y <= 6
			built.terrain.cells[Vector2i(x, y)] = T.BEACH if sand else T.SHALLOWS
	var rings: Dictionary[Vector2i, int] = TideKeeper.rings_of(built)
	assert_eq(rings.size(), 35, "every sand cell")
	assert_eq(rings[Vector2i(2, 2)], 1, "a corner is the edge")
	assert_eq(rings[Vector2i(5, 2)], 1, "so is the top row")
	assert_eq(rings[Vector2i(3, 3)], 2)
	assert_eq(rings[Vector2i(5, 4)], 3, "the middle")
	assert_false(rings.has(Vector2i(1, 1)), "water has no ring")


func test_the_tide_climbs_the_rings_and_the_middle_goes_last() -> void:
	# step, steps, deepest -> the deepest ring under water.
	var table: Array[Array] = [
		[0, 3, 3, 0], [1, 3, 3, 1], [2, 3, 3, 2], [3, 3, 3, 3],
		[1, 3, 2, 1], [2, 3, 2, 1], [3, 3, 2, 2],
		[1, 3, 4, 1], [2, 3, 4, 2], [3, 3, 4, 4],
	]
	for row: Array in table:
		assert_eq(TideKeeper.ring_cut(row[0], row[1], row[2]), row[3], "step %d of %d on a bar %d deep" % [row[0], row[1], row[2]])
	for deepest: int in range(2, 6):
		for step: int in range(1, 3):
			assert_lt(TideKeeper.ring_cut(step, 3, deepest), deepest, "a bar %d deep keeps its middle until the last step" % deepest)


func test_the_steps_come_at_half_three_quarters_and_the_whole_tide() -> void:
	var tuning := TideTuning.standard()
	assert_eq(tuning.flood_at, [0.5, 0.75, 1.0] as Array[float])
	assert_eq(tuning.problems(), PackedStringArray(), "the shipped tides are sound")
	var at: Array[float] = tuning.flood_at
	assert_eq(TideKeeper.step_at(at, 360.0, 0.0), 0)
	assert_eq(TideKeeper.step_at(at, 360.0, 179.9), 0)
	assert_eq(TideKeeper.step_at(at, 360.0, 180.0), 1, "three minutes in")
	assert_eq(TideKeeper.step_at(at, 360.0, 269.9), 1)
	assert_eq(TideKeeper.step_at(at, 360.0, 270.0), 2)
	assert_eq(TideKeeper.step_at(at, 360.0, 360.0), 3, "six minutes: gone")
	assert_eq(TideKeeper.step_at(at, 360.0, 9999.0), 3)
	var bad := tuning.duplicate() as TideTuning
	bad.flood_at = [0.75, 0.5, 1.0] as Array[float]
	assert_false(bad.problems().is_empty(), "steps out of order are a problem")
	bad.flood_at = [0.5, 0.75] as Array[float]
	assert_false(bad.problems().is_empty(), "a tide that never ends is a problem")


func test_each_step_has_its_line_and_hint_in_both_languages() -> void:
	var tuning := TideTuning.standard()
	assert_eq(tuning.flood_lines_es.size(), tuning.flood_at.size())
	assert_eq(tuning.flood_lines_en.size(), tuning.flood_at.size())
	assert_eq(tuning.flood_hints_es.size(), tuning.flood_at.size())
	assert_eq(tuning.flood_hints_en.size(), tuning.flood_at.size())
	assert_eq(tuning.flood_line(0), "", "nothing before the first step")
	assert_eq(tuning.flood_hint(1, "es"), "Sube la marea")
	assert_eq(tuning.flood_hint(1, "en"), "Tide rising")
	assert_eq(tuning.flood_hint(3, "es"), "Se fue el banco")
	for step: int in range(1, tuning.flood_at.size() + 1):
		for locale: String in ["es", "en"]:
			var line: String = tuning.flood_line(step, locale)
			assert_false(line.is_empty())
			assert_false(RegEx.create_from_string("[0-9]").search(line) != null, "no digits in speech: %s" % line)
			assert_lte(line.length(), 80, "a short bubble: %s" % line)


func test_island_six_is_the_bar_on_every_run_at_mile_seventy() -> void:
	assert_eq(Journey.island_count(), 6, "the journey is still six islands")
	assert_eq(Journey.island_id(6), CHAIN)
	assert_true(Journey.is_last(6))
	assert_eq(Journey.mile_at(6), 70)
	for seed_value: int in range(0, 12):
		assert_eq(Journey.offers(6, seed_value), [CHAIN] as Array[StringName], "seed %d: the bar is the only way on" % seed_value)
	for index: int in range(1, 6):
		assert_false(Journey.pool(index).has(CHAIN), "island %d never deals the bar" % index)


func test_the_raftless_kit_tops_any_party_up_to_what_the_bar_finishes() -> void:
	for id: StringName in catalog.list_ids(&"chains"):
		var other_chain := catalog.get_entry(&"chains", id) as ChainData
		if other_chain != null and other_chain.id != CHAIN:
			assert_true(other_chain.raftless_kit.is_empty(), "%s lays no kit" % other_chain.id)
	var raft := catalog.get_entry(&"recipes", &"raft") as RecipeData
	var wood: int = 6
	for players: int in range(1, NetPeers.MAX_PLAYERS + 1):
		var needs: Dictionary[StringName, int] = DifficultyScaling.for_players(players).crewed(raft).inputs
		for id: StringName in needs:
			var laid: int = mini(chain.raftless_kit.get(id, 0), needs[id])
			var short: int = needs[id] - laid
			if id == &"driftwood":
				assert_lte(short, wood, "%d players: the bar's six sticks finish the deck" % players)
			else:
				assert_eq(short, 0, "%d players: the kit holds every %s the raft needs" % [players, id])
		if players == 1:
			for id: StringName in needs:
				assert_gte(chain.raftless_kit.get(id, 0), needs[id], "a lone player's raft is all in the kit: only the work is left")
