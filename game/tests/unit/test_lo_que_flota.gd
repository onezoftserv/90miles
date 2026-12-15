extends GutTest
## lo-que-flota: the fuel drum, the dry blackout lamp and the flare are found on wrecks and in
## flotsam, not only in buried caches (crossing "Flotsam"; island-generation "Wreck and flotsam
## finds"). The crossing's flotsam table keeps its first twelve pieces where they were (the wire names
## pieces by index) and adds the three at the end, each at a quarter of a coconut's weight; the tour
## boat in the mangrove always holds one flare, the empty raft on the reef one dry lamp, and the
## reef's flotsam line sometimes a drum or a flare, never more than one of each. The 1-player crossing
## cases are in test_lo_que_flota_solo.gd.

const NEW: Array[StringName] = [&"bidon", &"chismosa_seca", &"flare"]
const OLD: Array[StringName] = [&"coco", &"driftwood", &"rope", &"plastic_jug", &"cloth", &"inner_tube", &"plank", &"botella", &"hardwood", &"naufrago", &"tortuga_enredada", &"cardumen"]
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]

var catalog: ContentCatalog


func before_all() -> void:
	catalog = GameState.content


# Every pickup of `item` on `island` within `tiles` (Chebyshev) of the anchor of POI `poi`, summed.
func _near(island: GeneratedIsland, poi: StringName, item: StringName, tiles: int) -> int:
	var anchor := Vector2i(-1, -1)
	for entry: Dictionary in island.pois:
		if entry["id"] == poi:
			anchor = entry["anchor"]
	if anchor == Vector2i(-1, -1):
		return -1
	var total: int = 0
	for pickup: Dictionary in island.built.pickups:
		var cell: Vector2i = pickup["cell"]
		if pickup["item_id"] == item and maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)) <= tiles:
			total += int(pickup["count"])
	return total


func test_the_flotsam_table_keeps_its_old_pieces_and_adds_the_three_at_the_end() -> void:
	var tuning := CrossingTuning.standard()
	assert_eq(tuning.flotsam_items.size(), tuning.flotsam_weights.size(), "a weight for every piece")
	for k: int in OLD.size():
		assert_eq(tuning.flotsam_items[k], OLD[k], "piece %d keeps its index" % k)
	var coconut: float = tuning.flotsam_weights[tuning.flotsam_items.find(&"coco")]
	for k: int in NEW.size():
		var index: int = OLD.size() + k
		assert_eq(tuning.flotsam_items[index], NEW[k], "%s is appended at %d" % [NEW[k], index])
		assert_almost_eq(tuning.flotsam_weights[index], coconut * 0.25, 0.0001, "%s drifts a quarter as often as a coconut" % NEW[k])
		assert_not_null(catalog.get_entry(&"items", NEW[k]), "%s is an item" % NEW[k])


func test_rolled_crossings_bring_each_new_piece_now_and_then() -> void:
	var tuning := CrossingTuning.standard()
	var seen: Dictionary[StringName, int] = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for roll: int in 4000:
		var piece: StringName = tuning.flotsam_piece(CrossingPlan._rolled_piece(rng, tuning))
		seen[piece] = seen.get(piece, 0) + 1
	for item: StringName in NEW:
		# 0.25 of 11.25: about 89 in 4000.
		assert_between(seen.get(item, 0), 50, 140, "%s drifts by about 2 times in 100 pieces" % item)
	assert_eq(seen.get(&"botella", 0), 0, "the bottle is still never rolled")


func test_the_tour_boat_always_holds_one_flare() -> void:
	var chain := catalog.get_entry(&"chains", &"mangrove_maze") as ChainData
	for seed_value: int in SEEDS:
		var island := IslandGenerator.generate(seed_value, 3, chain)
		assert_false(island.fallback, "seed %d: generated" % seed_value)
		assert_eq(_near(island, &"lancha_turistica", &"flare", 3), 1, "seed %d: one flare by the tour boat" % seed_value)


func test_the_empty_raft_holds_a_dry_lamp_and_the_flotsam_line_sometimes_a_drum_or_a_flare() -> void:
	var chain := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	var drums: int = 0
	var flares: int = 0
	var islands: int = 0
	for seed_value: int in 24:
		var island := IslandGenerator.generate(seed_value + 1, 4, chain)
		assert_false(island.fallback, "seed %d: generated" % (seed_value + 1))
		var lamp: int = _near(island, &"balsa_vacia", &"chismosa_seca", 4)
		if lamp < 0:
			continue
		islands += 1
		assert_eq(lamp, 1, "seed %d: one dry lamp by the empty raft" % (seed_value + 1))
		var drum: int = _near(island, &"flotsam_line", &"bidon", 6)
		var flare: int = _near(island, &"flotsam_line", &"flare", 6)
		assert_between(drum, 0, 1, "seed %d: at most one drum on the flotsam line" % (seed_value + 1))
		assert_between(flare, 0, 1, "seed %d: at most one flare on the flotsam line" % (seed_value + 1))
		drums += maxi(drum, 0)
		flares += maxi(flare, 0)
	assert_gt(islands, 12, "the empty raft is on most reefs")
	assert_gt(drums, 0, "some reef's flotsam line holds a drum")
	assert_gt(flares, 0, "some reef's flotsam line holds a flare")
	assert_lt(drums, islands, "not every one")
	assert_lt(flares, islands, "not every one")


func test_the_new_finds_do_not_come_back_after_a_squall() -> void:
	for id: StringName in [&"lancha_turistica", &"balsa_vacia", &"flotsam_line"] as Array[StringName]:
		var poi := catalog.get_entry(&"pois", id) as PoiData
		for row: SpawnEntryData in poi.loot:
			if NEW.has(row.ref_id):
				assert_eq(row.respawn, DataEnums.RespawnTrigger.NEVER, "%s's %s is laid once" % [id, row.ref_id])
