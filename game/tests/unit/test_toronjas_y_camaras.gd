extends GutTest
## toronjas-y-camaras (island-generation), 1 player's islands, offline: the flotsam line sometimes holds
## one or two bicycle tubes, and the lighthouse's old garden a grapefruit that is back each dawn; both
## are laid last on dice of their own, so nothing else the generator lays moves.

const TUBE: StringName = &"camara_bici"
const FRUIT: StringName = &"toronja"
const SEEDS: int = 12


func _row(poi_id: StringName, item_id: StringName) -> SpawnEntryData:
	for row: SpawnEntryData in (GameState.content.get_entry(&"pois", poi_id) as PoiData).loot:
		if row.ref_id == item_id:
			return row
	return null


func _units(built: IslandLayout, item_id: StringName) -> int:
	var units: int = 0
	for pickup: Dictionary in built.pickups:
		if pickup["item_id"] == item_id:
			units += int(pickup["count"])
	return units


func test_the_rows() -> void:
	var tube := _row(&"flotsam_line", TUBE)
	assert_eq(tube.chance, 0.3)
	assert_eq(tube.count, Vector2i(1, 2))
	assert_eq(tube.respawn, DataEnums.RespawnTrigger.SQUALL)
	var fruit := _row(&"old_garden", FRUIT)
	assert_eq(fruit.respawn, DataEnums.RespawnTrigger.DAILY)
	for row: SpawnEntryData in [tube, fruit]:
		assert_true(row.laid_last and row.own_dice, row.ref_id)


func test_solo_some_reefs_have_tubes_and_nothing_else_moves() -> void:
	var line := GameState.content.get_entry(&"pois", &"flotsam_line") as PoiData
	var kept: Array[SpawnEntryData] = line.loot
	var tube := _row(&"flotsam_line", TUBE)
	var with: int = 0
	for run_seed: int in range(1, SEEDS + 1):
		var full: IslandLayout = IslandGenerator.generate(run_seed, 3, ReefSamples.chain()).built
		assert_between(_units(full, TUBE), 0, 2)
		if _units(full, TUBE) > 0:
			with += 1
		if run_seed > 4:
			continue
		line.loot = kept.filter(func(row: SpawnEntryData) -> bool: return row != tube)
		var bare: IslandLayout = IslandGenerator.generate(run_seed, 3, ReefSamples.chain()).built
		line.loot = kept
		assert_eq(full.pickups.filter(func(pickup: Dictionary) -> bool: return pickup["item_id"] != TUBE), bare.pickups, "seed %d" % run_seed)
	assert_between(with, 1, SEEDS - 3)


func test_solo_every_lighthouse_garden_has_its_grapefruit() -> void:
	var chain := GameState.content.get_entry(&"chains", &"lighthouse_caridad") as ChainData
	var garden := GameState.content.get_entry(&"pois", &"old_garden") as PoiData
	var kept: Array[SpawnEntryData] = garden.loot
	var fruit := _row(&"old_garden", FRUIT)
	for run_seed: int in range(1, 6):
		var full: IslandLayout = IslandGenerator.generate(run_seed, 4, chain).built
		assert_eq(_units(full, FRUIT), 1, "seed %d" % run_seed)
		garden.loot = kept.filter(func(row: SpawnEntryData) -> bool: return row != fruit)
		var bare: IslandLayout = IslandGenerator.generate(run_seed, 4, chain).built
		garden.loot = kept
		assert_eq(full.pickups.filter(func(pickup: Dictionary) -> bool: return pickup["item_id"] != FRUIT), bare.pickups, "nothing else moves, seed %d" % run_seed)
