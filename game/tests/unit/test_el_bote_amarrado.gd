extends GutTest
## el-bote-amarrado: the family's boat on the storm key, the pure rules (escape-routes "The family's
## boat", "Tying the family's boat down", "The family's boat's crossing"; island-generation "Storm key
## contents", "A chain variant's own POIs and routes", "What the hotel holds instead of the family").
## The route's numbers are data; the storm key's table holds the boat's row, guaranteed and started at
## the family's house, and its route count rose by that row, so a standard storm key is the island it
## was with the boat's start added; the hotel leaves the boat out (`absent_route_ids`) and is the island
## it was; the tie's and the loss's flags name the route and have their lines. The 1-player run through
## the shell is in test_el_bote_amarrado_solo.gd, the networked one in test_el_bote_amarrado_net.gd.

const CHAIN: StringName = &"storm_family"
const BOAT: StringName = &"bote_familia"
const HOUSE: StringName = &"casa_de_la_familia"
const LAUNCH: StringName = &"wreck_repair"
const HOTEL: StringName = &"hotel"
const TIED_FLAG: StringName = &"bote_familia_amarrado"
const LOST_FLAG: StringName = &"bote_familia_perdido"
const INDEX: int = 5
## The standard storm keys walked (design D4 records the same measure over 200, taken by hand), and
## the hotels; each is generated twice, with the boat's row and without, so the walk stays short.
const SEEDS: int = 100
const HOTEL_SEEDS: int = 20

var catalog: ContentCatalog
var chain: ChainData
var route: RouteData


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	route = catalog.get_entry(&"routes", BOAT) as RouteData


func after_each() -> void:
	ChainVariants.unpin_all()


static func _ids(rows: Array[ChainRouteEntryData]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for row: ChainRouteEntryData in rows:
		ids.append(row.route_id if row != null else &"")
	return ids


func _row(id: StringName) -> ChainRouteEntryData:
	for row: ChainRouteEntryData in chain.routes:
		if row != null and row.route_id == id:
			return row
	return null


# The storm key's chain as it was before this change: the boat's row out, the count back to 2 to 3.
# A copy under the chain's own id, so its seeds, shapes and variant draws are the chain's.
func _before_the_boat() -> ChainData:
	var copy := chain.duplicate() as ChainData
	var rows: Array[ChainRouteEntryData] = []
	for row: ChainRouteEntryData in chain.routes:
		if row == null or row.route_id != BOAT:
			rows.append(row)
	copy.routes = rows
	copy.route_count = chain.route_count - Vector2i(1, 1)
	return copy


# `text` with the boat taken out: its `start` line dropped and its id taken from the `routes` line.
static func _without_the_boat(text: String) -> String:
	var kept: PackedStringArray = PackedStringArray()
	for line: String in text.split("\n"):
		if line.begins_with("start %s " % BOAT):
			continue
		if line.begins_with("routes "):
			var ids: PackedStringArray = line.substr("routes ".length()).split(",", false)
			var left: PackedStringArray = PackedStringArray()
			for id: String in ids:
				if id != String(BOAT):
					left.append(id)
			line = "routes %s" % ",".join(left)
		kept.append(line)
	return "\n".join(kept)


# --- the data ------------------------------------------------------------------------------------

func test_the_boats_numbers_are_data() -> void:
	assert_not_null(route, "routes/bote_familia.tres")
	if route == null:
		return
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING, "a carrier on the water")
	assert_eq(route.starter_id, BOAT)
	assert_eq(route.capacity_mode, RouteData.CapacityMode.ALL, "everyone near it")
	assert_eq(route.board_radius_tiles, 6)
	assert_eq(route.reveal_radius_tiles, 12)
	assert_true(route.seen_at_launch, "a boat leaving is seen, as the launch is")
	assert_eq(route.free_hold_s, 8.0, "an 8 s tie")
	assert_true(route.storm_tie, "freed by a tie against the storm")
	assert_true(route.feed_item_id.is_empty(), "nothing to feed")
	assert_eq(route.care_steps.size(), 0, "no care steps")
	assert_false(route.care_is_repair)
	assert_eq(route.vessel, DataEnums.Vessel.BOAT, "a boat")
	assert_eq(route.vessel_integrity, 160)
	assert_false(route.vessel_kept_on_arrival, "the husband takes it home")
	assert_eq(route.duration_s, Vector2(60, 75))
	assert_eq(route.threat_multiplier, 0.5)
	assert_eq(route.shark_multiplier, 0.5)
	assert_eq(route.squall_damage_multiplier, 0.5)
	assert_eq(route.get_display_name("es"), "El bote de la familia")
	assert_eq(route.get_display_name("en"), "The family's boat")
	# The mangrove skiff's numbers, the other small working boat (design D6).
	var skiff := catalog.get_entry(&"routes", &"esquife") as RouteData
	if skiff != null:
		assert_eq(route.vessel_integrity, skiff.vessel_integrity, "the skiff's integrity")
		assert_eq(route.duration_s, skiff.duration_s, "the skiff's time at sea")


func test_a_plain_tended_carrier_is_no_storm_tie() -> void:
	for id: StringName in catalog.list_ids(&"routes"):
		var other := catalog.get_entry(&"routes", id) as RouteData
		if other != null and other.id != BOAT:
			assert_false(other.storm_tie, "%s: only the family's boat is tied against a storm" % id)


func test_the_flags_name_the_route_and_have_lines() -> void:
	assert_eq(route.storm_tied_flag(), TIED_FLAG)
	assert_eq(route.storm_lost_flag(), LOST_FLAG)
	var words: HudText = HudText.load_default()
	assert_string_contains(words.flag_line(TIED_FLAG, "es"), "El bote de la familia 'tá amarrao")
	assert_string_contains(words.flag_line(TIED_FLAG, "es"), "el dueño te saca de aquí")
	assert_string_contains(words.flag_line(TIED_FLAG, "en"), "The family's boat is tied down")
	assert_eq(words.flag_line(LOST_FLAG, "es"), "Llegó el ciclón, y lo primero que cogió fue el bote de la familia.")
	assert_eq(words.flag_line(LOST_FLAG, "en"), "The hurricane's here, and the first thing it took was the family's boat.")
	for id: StringName in [&"free_bote_familia", &"route_bote_familia"]:
		assert_eq(words.prompt_verbs.get(id, PackedStringArray()).size(), 2, "%s: a verb in both tongues" % id)
		assert_eq(words.prompt_labels.get(id, PackedStringArray()).size(), 2, "%s: a label in both tongues" % id)
	assert_eq(words.prompt_verb(&"free_bote_familia", "es"), "Amarrar")
	assert_eq(words.prompt_verb(&"free_bote_familia", "en"), "Tie down")
	assert_eq(words.prompt_verb(&"route_bote_familia", "es"), "Zarpar en")
	assert_eq(words.prompt_label(&"route_bote_familia", "es"), "el bote")


func test_the_storm_keys_table_holds_the_boat_at_the_house() -> void:
	assert_eq(_ids(chain.routes), [&"raft", &"tarp_sail", LAUNCH, BOAT] as Array[StringName], "the boat's row last")
	assert_eq(chain.route_count, Vector2i(3, 4), "one more at both ends: the boat's row is guaranteed")
	var row: ChainRouteEntryData = _row(BOAT)
	assert_not_null(row)
	if row == null:
		return
	assert_true(row.guaranteed, "always offered on the standard key")
	assert_eq(row.starter_poi_id, HOUSE, "started at the family's house")
	assert_true(row.starter_required, "dropped if the house found no place")
	# la-ultima-lectura: the notice points at the boat, and the deal is Rosita's to tell.
	assert_string_contains(row.hint_es, "Pregunta por él, que puede ser tu salida")
	assert_string_contains(row.hint_en, "Ask about it: it could be your way off")
	assert_eq(row.told_by_npc_id, &"rosita")
	assert_false(row.island_lays_finds, "the boat lays nothing on the key")
	# The launch's row is as it was: rolled at a chance, started at the haul-out.
	var launch: ChainRouteEntryData = _row(LAUNCH)
	assert_false(launch.guaranteed)
	assert_eq(launch.starter_poi_id, &"varadero")


# --- the variant's absent rows --------------------------------------------------------------------

func test_a_variant_leaves_out_the_chain_rows_it_lists() -> void:
	var made := ChainVariantData.new()
	made.id = &"sin_vela"
	made.absent_route_ids = [&"tarp_sail"] as Array[StringName]
	assert_true(made.changes_generation(), "a variant that leaves a row out changes what is generated")
	assert_eq(made.get_reference_fields().get(&"absent_route_ids", &""), &"routes", "the ids are routes")
	var copy: ChainData = ChainVariants.generating(chain, made)
	assert_ne(copy, chain, "a copy")
	assert_eq(_ids(copy.routes), [&"raft", LAUNCH, BOAT] as Array[StringName], "the sail's row out, the others in order")
	assert_eq(copy.route_count, chain.route_count, "no count of its own: the chain's")
	assert_eq(_ids(chain.routes), [&"raft", &"tarp_sail", LAUNCH, BOAT] as Array[StringName], "the chain untouched")
	# The variant's own rows join after the chain's that stay.
	var row := ChainRouteEntryData.new()
	row.route_id = &"almendron"
	row.starter_poi_id = &"almendron_varado"
	made.routes = [row] as Array[ChainRouteEntryData]
	assert_eq(_ids(ChainVariants.generating(chain, made).routes), [&"raft", LAUNCH, BOAT, &"almendron"] as Array[StringName])
	# A variant that names nothing leaves the table whole.
	var none := ChainVariantData.new()
	none.id = &"nada"
	assert_false(none.changes_generation())
	assert_eq(_ids(ChainVariants.generating(chain, none).routes), _ids(chain.routes))


func test_the_hotel_leaves_the_boat_out() -> void:
	var hotel: ChainVariantData = chain.variant(HOTEL)
	assert_eq(hotel.absent_route_ids, [BOAT] as Array[StringName], "the family is not there")
	var made: ChainData = ChainVariants.generating(chain, hotel)
	assert_eq(_ids(made.routes), [&"raft", &"tarp_sail", LAUNCH, &"almendron", &"tabla"] as Array[StringName], "the table the hotel had")
	assert_eq(made.route_count, Vector2i(3, 4), "its own count, as before")
	var before: ChainData = ChainVariants.generating(_before_the_boat(), hotel)
	assert_eq(made.routes, before.routes, "the same rows as with no boat on the chain")


# --- generated islands ------------------------------------------------------------------------------

func test_a_hundred_storm_keys_offer_the_boat_and_are_the_islands_they_were() -> void:
	ChainVariants.pin(CHAIN, &"")
	var before: ChainData = _before_the_boat()
	var launches: int = 0
	var moved: int = 0
	var farthest: int = 0
	var walk_total: int = 0
	var started: int = 0
	for seed_value: int in range(1, SEEDS + 1):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = IslandSource.reef_island(before, INDEX, seed_value, catalog)
		var layout: IslandLayoutData = island.layout
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_true(layout.poi_cells.has(HOUSE), "seed %d: the family's house stands" % seed_value)
		assert_eq(layout.route_ids.slice(0, 3), [&"raft", &"tarp_sail", BOAT] as Array[StringName], "seed %d: the raft, the sail and the boat, always" % seed_value)
		assert_eq(layout.route_starts.get(BOAT, Vector2i(-1, -1)), layout.poi_cells.get(HOUSE, Vector2i(-2, -2)), "seed %d: the boat starts at the house's anchor" % seed_value)
		assert_eq(layout.route_start_pois.get(BOAT, &""), HOUSE, "seed %d: and names the house" % seed_value)
		var text: String = IslandLayoutWriter.write(layout)
		assert_eq(_without_the_boat(text), IslandLayoutWriter.write(plain.layout), "seed %d: the same island but for the boat's start" % seed_value)
		# Where the carriers float (IslandRoutes.place_sightings: the started carriers first, in offer
		# order, so the boat before Papo's launch).
		var built: IslandLayout = island.built
		var house: Vector2i = built.route_starts.get(BOAT, Vector2i(-1, -1))
		var none: Array[Vector2i] = []
		var boat: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, house, none, IslandRoutes.STARTER_WATER)
		assert_gte(boat.x, 0, "seed %d: the boat floats off the house" % seed_value)
		if boat.x >= 0:
			started += 1
			var walk: int = maxi(absi(boat.x - house.x), absi(boat.y - house.y))
			walk_total += walk
			farthest = maxi(farthest, walk)
		if not built.route_starts.has(LAUNCH) or boat.x < 0:
			continue
		launches += 1
		var taken: Array[Vector2i] = [boat]
		var from: Vector2i = built.route_starts[LAUNCH]
		if IslandRoutes.shore_water_cell(built.terrain, built.size, from, taken, IslandRoutes.STARTER_WATER) != IslandRoutes.shore_water_cell(built.terrain, built.size, from, none, IslandRoutes.STARTER_WATER):
			moved += 1
	gut.p("%d storm keys: boat off the house %.1f tiles on average, %d at most; Papo's launch offered on %d, moved by the boat on %d" % [SEEDS, float(walk_total) / maxf(1.0, float(started)), farthest, launches, moved])
	assert_gt(launches, 0, "Papo's launch still comes up")


func test_twenty_hotels_never_offer_the_boat_and_are_the_islands_they_were() -> void:
	ChainVariants.pin(CHAIN, HOTEL)
	var before: ChainData = _before_the_boat()
	for seed_value: int in range(1, HOTEL_SEEDS + 1):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = IslandSource.reef_island(before, INDEX, seed_value, catalog)
		assert_eq(ChainVariants.variant_id(island.layout), HOTEL, "seed %d: the hotel" % seed_value)
		assert_false(island.layout.route_ids.has(BOAT), "seed %d: no family, no boat" % seed_value)
		assert_false(island.layout.route_starts.has(BOAT), "seed %d: and no start for it" % seed_value)
		assert_eq(island.island_hash, plain.island_hash, "seed %d: the same text as before the boat" % seed_value)
