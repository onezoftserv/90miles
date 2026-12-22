extends GutTest
## el-carguero: the shipwreck reef (island-generation "Shipwreck reef contents", "Shipwreck reef
## threats"; journey "The shipped forks"). The chain generates on every seed with the freighter's hull
## standing as its signature (its text keeps the hull's `poi` line, its 3x3 camp is the island's
## shelter, no drawing hides ground behind it), the flotsam line, the palms and Ramón's son's blue raft
## beside it; a lone player finds a whole raft and the galley, camp and captain's things aboard;
## island 5 of the shipped journey deals two of the reef, the storm key and the shipwreck reef; land
## crabs, morays, the reef sharks and the tiger shark come to it and the patrol never does; Yunior's
## two errands still have a home on it. The 1-player cases through the shell are in
## test_el_carguero_solo.gd.

const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const POIS: Array[StringName] = [&"balsa_del_hijo", HULL, &"flotsam_line", &"palm_grove"]
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]

var catalog: ContentCatalog
var chain: ChainData


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func _island(seed_value: int, index: int = 5) -> GeneratedIsland:
	return IslandGenerator.generate(seed_value, index, chain)


func _ids(island: GeneratedIsland) -> Array[StringName]:
	var ids: Array[StringName] = []
	for poi: Dictionary in island.pois:
		ids.append(poi["id"])
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return ids


func _anchor(island: GeneratedIsland, id: StringName) -> Vector2i:
	for poi: Dictionary in island.pois:
		if poi["id"] == id:
			return poi["anchor"]
	return Vector2i(-1, -1)


func test_the_chain_is_the_shipwreck_family_in_the_far_band() -> void:
	assert_not_null(chain, "the chain loads")
	if chain == null:
		return
	assert_eq(chain.family, DataEnums.ChainFamily.SHIPWRECK)
	assert_eq(chain.distance_band, DataEnums.DistanceBand.FAR)
	assert_eq(chain.layout_rule, ChainData.LayoutRule.FREIGHTER)
	assert_eq(chain.name_es, "El arrecife del naufragio")
	assert_eq(chain.name_en, "The shipwreck reef")
	assert_eq(chain.signature_poi_id, HULL)
	assert_eq(chain.boss_id, &"el_tigre", "the tiger shark hunts here")
	assert_true(IslandGenerator.PAINTERS.has(ChainData.LayoutRule.FREIGHTER), "the freighter rule has a painter")
	for id: StringName in POIS:
		assert_not_null(catalog.get_entry(&"pois", id), "%s loads" % id)


func test_every_seed_holds_the_hull_the_raft_the_flotsam_and_the_palms() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_eq(island.report["failures"], PackedStringArray(), "seed %d: no failure" % seed_value)
		assert_eq(_ids(island), POIS, "seed %d: the four POIs" % seed_value)
		var layout: IslandLayoutData = island.layout
		var built: IslandLayout = island.built
		assert_eq(layout.id, StringName("%s_5" % CHAIN))
		assert_eq(layout.poi_cells.keys(), [HULL, &"balsa_del_hijo"] as Array[StringName], "seed %d: only the hull and the blue raft stand" % seed_value)
		assert_eq(built.poi_cells, layout.poi_cells, "seed %d: the built island reads it back" % seed_value)
		var hull: Vector2i = layout.poi_cells[HULL]
		var pickup_cells: Dictionary[Vector2i, bool] = {}
		for pickup: Dictionary in built.pickups:
			pickup_cells[pickup["cell"]] = true
		assert_false(TerrainQuery.is_water(built.terrain.terrain_at(hull)), "seed %d: the hull stands on land" % seed_value)
		assert_false(pickup_cells.has(hull), "seed %d: nothing lies on the hull's cell" % seed_value)
		var poi := catalog.get_entry(&"pois", HULL) as PoiData
		# el-casco-por-dentro: the ship is ground now, not a drawing with cells behind it.
		assert_eq(PoiPlacer.behind_cells(poi, hull), [] as Array[Vector2i])
		# The camp in the hull's belly: the island's one shelter, 3x3 round the hull's cell.
		assert_eq(built.shelter_cells.size(), 9, "seed %d: a camp of 3x3" % seed_value)
		for cell: Vector2i in built.shelter_cells:
			assert_lte(maxi(absi(cell.x - hull.x), absi(cell.y - hull.y)), 1, "seed %d: the camp is round the hull's cell" % seed_value)
		assert_true(layout.route_ids.has(&"raft"), "seed %d: the raft always leaves" % seed_value)
		assert_between(layout.route_ids.size(), 2, 3, "seed %d: the raft and one or two more" % seed_value)
		# Ramón's son's raft lies on the rock shore at the water (his photo's first home).
		var son: Vector2i = _anchor(island, &"balsa_del_hijo")
		assert_eq(built.terrain.terrain_at(son), DataEnums.Terrain.ROCK, "seed %d: the blue raft lies on the rocks" % seed_value)


func test_the_galley_and_the_camps_things_lie_aboard() -> void:
	# el-casco-por-dentro: in the ship's rooms, not by a hull that was one drawing.
	var plan: HullPlanData = chain.hull
	var wanted: Dictionary[StringName, int] = {&"nails": 8, &"canned_food": 3, &"caldero": 1, &"cloth": 2}
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var hull: Vector2i = island.layout.poi_cells[HULL]
		var near: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			var cell: Vector2i = pickup["cell"]
			if not plan.room_on(cell, hull).is_empty():
				near[pickup["item_id"]] = near.get(pickup["item_id"], 0) + int(pickup["count"])
		for id: StringName in wanted:
			assert_gte(near.get(id, 0), wanted[id], "seed %d: %d %s aboard" % [seed_value, wanted[id], id])


func test_a_lone_player_finds_a_whole_raft_on_it() -> void:
	var raft := catalog.get_entry(&"recipes", &"raft") as RecipeData
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var found: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			found[pickup["item_id"]] = found.get(pickup["item_id"], 0) + int(pickup["count"])
		for id: StringName in raft.inputs:
			assert_gte(found.get(id, 0), raft.inputs[id], "seed %d: enough %s for one raft" % [seed_value, id])


func test_the_text_round_trips_the_hull() -> void:
	var island := _island(3)
	var text: String = IslandLayoutWriter.write(island.layout)
	var cell: Vector2i = island.layout.poi_cells[HULL]
	assert_true(text.contains("\npoi casco_carguero %d %d" % [cell.x, cell.y]), "the hull's line")
	var back: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(back, "the text parses")
	if back == null:
		return
	assert_eq(back.poi_cells, island.layout.poi_cells)
	assert_eq(IslandLayoutWriter.write(back), text, "and writes back the same")


func test_the_same_seed_gives_the_same_island() -> void:
	assert_eq(_island(7).island_hash, _island(7).island_hash)
	assert_ne(_island(7).island_hash, _island(14).island_hash, "and another seed another island")


# el-ciclon (2026-12-14) made island 5 the reef or the storm key; the shipwreck reef joins that pool,
# so the run seed deals two of the three, as island 4 does since la-piedra.
func test_island_five_deals_two_of_the_reef_the_storm_key_and_the_shipwreck_reef() -> void:
	assert_eq(Journey.island_count(), 6, "the run stays six islands")
	assert_eq(Journey.island_id(5), &"reef_traps", "the reef is still the main line")
	assert_eq(Journey.pool(5), [&"reef_traps", &"storm_family", CHAIN] as Array[StringName])
	for index: int in [1, 2, 3, 4, 6]:
		assert_false(Journey.holds(index, CHAIN), "the shipwreck reef is island 5's alone (%d)" % index)
	assert_eq(Journey.offers(5, 0), [&"reef_traps", &"storm_family"] as Array[StringName], "seed 0 deals the pool as drawn")
	var wreck_offered: int = 0
	var wreck_first: int = 0
	for seed_value: int in range(1, 301):
		var offers: Array[StringName] = Journey.offers(5, seed_value)
		assert_eq(offers.size(), 2, "seed %d: two offered" % seed_value)
		if offers.has(CHAIN):
			wreck_offered += 1
		if offers[0] == CHAIN:
			wreck_first += 1
	assert_gte(wreck_offered, 150, "the shipwreck reef is dealt often")
	assert_gte(wreck_first, 70, "and comes first often")


func test_the_sea_creatures_come_and_the_patrol_never_lands() -> void:
	var family := DataEnums.ChainFamily.SHIPWRECK
	for id: StringName in [&"land_crab", &"morena", &"reef_shark", &"el_tigre"]:
		var creature := catalog.get_entry(&"creatures", id) as CreatureData
		var rules: int = 0
		for rule: CreatureSpawnRuleData in creature.spawn_rules:
			if rule.chain_families.has(family):
				rules += 1
		assert_eq(rules, 1, "one %s rule holds the shipwreck reef" % id)
	var boat := catalog.get_entry(&"creatures", &"patrol_boat") as CreatureData
	for rule: CreatureSpawnRuleData in boat.spawn_rules:
		assert_false(rule.chain_families.has(family), "no patrol rule names the shipwreck reef")
		assert_false(rule.chain_ids.has(CHAIN))


# los-encargos: Yunior's charger lies beside a flotsam line and his uncle's watch beside an empty raft
# or, here, on the drowned man at the freighter's shore (el-ahogado); every path through island 5 keeps both.
func test_yuniors_errands_have_a_home_on_it() -> void:
	var table := FoundPageTable.standard()
	var homes: Dictionary[StringName, Array] = {}
	for page: FoundPage in table.pages:
		if page.while_flag == &"companion_yunior_alive":
			var list: Array = homes.get(page.item_id, [])
			list.append(page.poi_id)
			homes[page.item_id] = list
	assert_true(homes.get(&"cargador_solar", []).has(&"flotsam_line"), "the charger beside the flotsam")
	var on_him: bool = false
	for piece_id: StringName in chain.hull.shore_pieces:
		for choice: ChoiceData in (GameState.content.get_entry(SetPieceSites.SET_PIECES, piece_id) as SetPieceData).choices:
			for effect: EffectData in choice.effects:
				on_him = on_him or effect.kind == EffectData.Kind.GIVE_ITEM and effect.ref_id == &"reloj_del_tio"
	assert_true(on_him, "the watch is on the drowned man")
	assert_true(homes.get(&"reloj_del_tio", []).has(&"balsa_vacia"), "and still beside an empty raft")
	var island := _island(1)
	assert_true(_ids(island).has(&"flotsam_line"))
	assert_true(_ids(island).has(HULL))
