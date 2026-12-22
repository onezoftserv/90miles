extends GutTest
## el-faro: the lighthouse key (island-generation "Standing POIs", "POI fittings", "Lighthouse key
## contents", "Lighthouse key threats"; journey "The shipped forks"). The chain generates on every
## seed with its five POIs, each standing POI's anchor written in the island's text and standing as
## scenery, nothing hidden behind its art and the keeper's porch as the island's shelter; the text
## round-trips its `poi` lines and refuses bad ones; a reef's text carries none (its hash stays);
## island 4 of the shipped journey offers the reef and the lighthouse, dealt both ways; land crabs
## come out on it and the patrol never does; the lookout's line names what lies ahead. The 1-player
## cases through the shell are in test_el_faro_solo.gd, the networked ones in test_el_faro_net.gd.

const CHAIN: StringName = &"lighthouse_caridad"
const POIS: Array[StringName] = [&"keepers_house", &"lighthouse_dock", &"lighthouse_tower", &"lighthouse_well", &"old_garden"]
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]

var catalog: ContentCatalog
var chain: ChainData


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func _island(seed_value: int, index: int = 4) -> GeneratedIsland:
	return IslandGenerator.generate(seed_value, index, chain)


func test_the_chain_is_the_lighthouse_family_in_the_mid_band() -> void:
	assert_not_null(chain, "the chain loads")
	if chain == null:
		return
	assert_eq(chain.family, DataEnums.ChainFamily.LIGHTHOUSE)
	assert_eq(chain.layout_rule, ChainData.LayoutRule.LIGHTHOUSE_ISLAND)
	assert_eq(chain.name_es, "El cayo del faro")
	assert_eq(chain.name_en, "The lighthouse key")
	for id: StringName in POIS:
		assert_not_null(catalog.get_entry(&"pois", id), "%s loads" % id)


func test_every_seed_holds_the_five_pois_standing() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_eq(island.report["failures"], PackedStringArray(), "seed %d: no failure" % seed_value)
		var layout: IslandLayoutData = island.layout
		var built: IslandLayout = island.built
		assert_eq(layout.id, StringName("%s_4" % CHAIN))
		var ids: Array[StringName] = layout.poi_cells.keys()
		ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		assert_eq(ids, POIS, "seed %d: every POI stands" % seed_value)
		assert_eq(built.poi_cells, layout.poi_cells, "seed %d: the built island reads them back" % seed_value)
		var decor: Dictionary[Vector2i, StringName] = {}
		for entry: Dictionary in built.decor:
			decor[entry["cell"]] = entry["decor_id"]
		var pickup_cells: Dictionary[Vector2i, bool] = {}
		for pickup: Dictionary in built.pickups:
			pickup_cells[pickup["cell"]] = true
		for id: StringName in POIS:
			var cell: Vector2i = layout.poi_cells[id]
			assert_eq(decor.get(cell, &""), id, "seed %d: %s stands as scenery on its cell" % [seed_value, id])
			assert_false(TerrainQuery.is_water(built.terrain.terrain_at(cell)), "seed %d: %s stands on land" % [seed_value, id])
			assert_false(pickup_cells.has(cell), "seed %d: nothing lies on %s's cell" % [seed_value, id])
			var poi := catalog.get_entry(&"pois", id) as PoiData
			for behind: Vector2i in PoiPlacer.behind_cells(poi, cell):
				assert_false(pickup_cells.has(behind), "seed %d: nothing hides behind %s at %s" % [seed_value, id, behind])
		# The keeper's porch: the shade before the house is the island's shelter.
		var house: Vector2i = layout.poi_cells[&"keepers_house"]
		assert_eq(built.shelter_cells.size(), 9, "seed %d: a porch of 3x3" % seed_value)
		for cell: Vector2i in built.shelter_cells:
			assert_lte(maxi(absi(cell.x - house.x), absi(cell.y - house.y)), 1, "seed %d: the porch is round the house's cell" % seed_value)
		assert_true(layout.route_ids.has(&"raft"), "seed %d: the raft always leaves" % seed_value)
		assert_true(layout.route_ids.has(&"bote_remos"), "seed %d: the keeper's rowboat is always at the dock (los-remos)" % seed_value)
		assert_between(layout.route_ids.size(), 3, 4, "seed %d: the raft, the rowboat and one or two more" % seed_value)


func test_a_lone_player_finds_a_whole_raft_on_it() -> void:
	var raft := catalog.get_entry(&"recipes", &"raft") as RecipeData
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var found: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			found[pickup["item_id"]] = found.get(pickup["item_id"], 0) + int(pickup["count"])
		for id: StringName in raft.inputs:
			assert_gte(found.get(id, 0), raft.inputs[id], "seed %d: enough %s for one raft" % [seed_value, id])


func test_the_house_stands_on_land_and_its_back_is_land_too() -> void:
	for seed_value: int in SEEDS:
		var island := _island(seed_value)
		var house: Vector2i = island.layout.poi_cells[&"keepers_house"]
		var poi := catalog.get_entry(&"pois", &"keepers_house") as PoiData
		assert_eq(PoiPlacer.behind_cells(poi, house).size(), 9, "three rows behind the porch, three wide")
		for cell: Vector2i in PoiPlacer.behind_cells(poi, house):
			assert_false(TerrainQuery.is_water(island.built.terrain.terrain_at(cell)), "seed %d: the house's back at %s is on land" % [seed_value, cell])


func test_behind_cells_follow_the_base() -> void:
	var tower := PoiData.new()
	tower.stands = true
	tower.rows_behind = 2
	assert_eq(PoiPlacer.behind_cells(tower, Vector2i(10, 10)), [
		Vector2i(9, 9), Vector2i(10, 9), Vector2i(11, 9), Vector2i(9, 8), Vector2i(10, 8), Vector2i(11, 8),
	] as Array[Vector2i], "no shade: the rows north of the anchor, three wide")
	var house := PoiData.new()
	house.stands = true
	house.shade_tiles = 2
	house.rows_behind = 1
	assert_eq(PoiPlacer.behind_cells(house, Vector2i(10, 10)), [
		Vector2i(8, 7), Vector2i(9, 7), Vector2i(10, 7), Vector2i(11, 7), Vector2i(12, 7),
	] as Array[Vector2i], "shade: the row north of the shade block, as wide as it")
	tower.stands = false
	assert_eq(PoiPlacer.behind_cells(tower, Vector2i(10, 10)), [] as Array[Vector2i], "only a standing POI")


func test_the_text_round_trips_its_standing_pois() -> void:
	var island := _island(3)
	var text: String = IslandLayoutWriter.write(island.layout)
	var lines: PackedStringArray = []
	for line: String in text.split("\n"):
		if line.begins_with("poi "):
			lines.append(line)
	assert_eq(lines.size(), POIS.size(), "one line a standing POI")
	var cell: Vector2i = island.layout.poi_cells[&"keepers_house"]
	assert_eq(lines[0], "poi keepers_house %d %d" % [cell.x, cell.y], "sorted by id")
	var back: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(back, "the text parses")
	if back == null:
		return
	assert_eq(back.poi_cells, island.layout.poi_cells)
	assert_eq(IslandLayoutWriter.write(back), text, "and writes back the same")


func test_bad_poi_lines_are_refused() -> void:
	var text: String = IslandLayoutWriter.write(_island(3).layout)
	var line: String = ""
	for each: String in text.split("\n"):
		if each.begins_with("poi lighthouse_well "):
			line = each
	assert_ne(line, "")
	assert_null(IslandLayoutWriter.parse(text.replace(line, "poi not_a_poi 4 4"), catalog), "a POI the catalog lacks")
	assert_null(IslandLayoutWriter.parse(text.replace(line, "poi lighthouse_well 4"), catalog), "a short line")
	assert_null(IslandLayoutWriter.parse(text.replace(line, "poi lighthouse_well x 4"), catalog), "not a number")
	assert_null(IslandLayoutWriter.parse(text.replace(line, line + "\n" + line), catalog), "the same POI twice")
	assert_null(IslandLayoutWriter.parse(text.replace(line, "poi lighthouse_well 900 900"), catalog), "off the map")
	# The built island names that problem.
	var off := _island(3).layout.duplicate() as IslandLayoutData
	off.poi_cells = {&"lighthouse_well": Vector2i(900, 900)} as Dictionary[StringName, Vector2i]
	assert_true(" ".join(IslandLayout.build(off).problems()).contains("standing POI lighthouse_well at (900, 900) is off the map"))


func test_a_reef_writes_only_its_empty_rafts_line() -> void:
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	var island := IslandGenerator.generate(1, 4, reef)
	# la-balsa-encalla: the empty raft is drawn, so its cell travels; nothing else of the reef stands.
	assert_eq(island.layout.poi_cells.keys(), [&"balsa_vacia"] as Array[StringName], "no other reef POI stands or is drawn")
	assert_eq(IslandLayoutWriter.write(island.layout).count("\npoi "), 1)


func test_island_four_offers_the_reef_and_the_lighthouse() -> void:
	assert_eq(Journey.island_count(), 6, "the run stays six islands")
	assert_eq(Journey.island_id(4), &"reef_traps", "the reef is still the main line")
	assert_true(Journey.holds(4, CHAIN))
	assert_false(Journey.holds(3, CHAIN), "island 3 is the reef or the mangrove")
	assert_false(Journey.holds(5, CHAIN))
	assert_eq(Journey.offers(4, 0), [&"reef_traps", CHAIN] as Array[StringName], "seed 0 deals the main line first")
	# la-piedra: the rocky key joined island 4's pool, so each run is dealt two of the three.
	var lighthouse_offered: int = 0
	var lighthouse_first: int = 0
	for seed_value: int in range(1, 301):
		var offers: Array[StringName] = Journey.offers(4, seed_value)
		assert_eq(offers.size(), 2, "seed %d: two offered" % seed_value)
		if offers.has(CHAIN):
			lighthouse_offered += 1
		if offers[0] == CHAIN:
			lighthouse_first += 1
	assert_gte(lighthouse_offered, 150, "the lighthouse is dealt often")
	assert_gte(lighthouse_first, 70, "and comes first often")
	# el-ciclon and el-carguero: island 5 forks too (two of the reef, the storm key and the shipwreck reef).
	for index: int in [1, 2, 6]:
		assert_false(Journey.is_fork(index, 1), "island %d is a fixed stop" % index)


func test_land_crabs_come_out_and_the_patrol_never_lands() -> void:
	var crab := catalog.get_entry(&"creatures", &"land_crab") as CreatureData
	var boat := catalog.get_entry(&"creatures", &"patrol_boat") as CreatureData
	var crab_rules: int = 0
	for rule: CreatureSpawnRuleData in crab.spawn_rules:
		if rule.chain_families.has(DataEnums.ChainFamily.LIGHTHOUSE):
			crab_rules += 1
	assert_eq(crab_rules, 1, "the land crab's night beach rule holds the lighthouse")
	for rule: CreatureSpawnRuleData in boat.spawn_rules:
		assert_false(rule.chain_families.has(DataEnums.ChainFamily.LIGHTHOUSE), "no patrol rule names the lighthouse")
		assert_false(rule.chain_ids.has(CHAIN))


func test_the_lookout_names_what_lies_ahead() -> void:
	var words := RumboWords.new()
	var ahead: Array[Array] = [[&"reef_traps"], [&"reef_traps", CHAIN], [&"coast_cay"]]
	assert_eq(words.lookout_line(ahead, false, "es"), "Desde arriba se ve lo que queda: El cayo del arrecife, y después El cayo del arrecife o El cayo del faro, y después El cayo de la costa.")
	assert_eq(words.lookout_line(ahead, false, "en"), "From up top you can see what is left: The reef cay, then The reef cay or The lighthouse key, then The coast cay.")
	assert_eq(words.lookout_line(ahead, true, "es"), "Desde arriba se ve el próximo cayo: El cayo del arrecife.")
	assert_eq(words.lookout_line([] as Array[Array], false, "es"), "Desde arriba no se ve na' más que agua... y al norte, un resplandor: la Florida.")
	words.free()
