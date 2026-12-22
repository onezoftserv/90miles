extends GutTest
## la-boya: the final approach's buoy, the pure rules (island-generation "A chain variant's generation
## overrides", "The landing terrain", "The steel deck", "The buoy painter", "The buoy"; weather-daynight
## "The last tide on a variant"). A variant's overrides reach the generator's copy of its chain and a
## wrong one is reported; every shipped chain lands on beach and a standard final bar is the island it
## always was; the deck is dry, walkable ground a POI and an NPC stand on; the painter lays a disc of
## deck in a skirt of shallows in deep water; the pinned buoy generates on every seed with the mast in
## the middle, the wrack on the deck and the bar's routes; about one final island in three draws it;
## the last tide climbs the deck's rings and the mast goes last, said in the buoy's own words; Ramón
## waits on the deck; a client builds the host's buoy from its text. The 1-player run through the
## shell is in test_la_boya_solo.gd, the networked one in test_la_boya_net.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const MAST: StringName = &"mastil_de_la_boya"
const WRACK: StringName = &"resaca_de_la_boya"
const INDEX: int = 6
const DIGITS: String = "[0-9]"

var catalog: ContentCatalog
var chain: ChainData
var buoy: ChainVariantData
var _buoys: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	buoy = chain.variant(BUOY) if chain != null else null


func after_each() -> void:
	ChainVariants.unpin_all()


# The final island for `seed_value` with the buoy pinned (kept for the file's cases).
func _buoy(seed_value: int) -> GeneratedIsland:
	if not _buoys.has(seed_value):
		ChainVariants.pin(CHAIN, BUOY)
		_buoys[seed_value] = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		ChainVariants.unpin_all()
	return _buoys[seed_value]


# The generator's copy of the final bar for the buoy.
func _copy() -> ChainData:
	return ChainVariants.generating(IslandGrowth.at_index(chain, INDEX), buoy)


static func _deck_cells(built: IslandLayout) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in built.size.y:
		for x: int in built.size.x:
			if built.terrain.terrain_at(Vector2i(x, y)) == T.STEEL_DECK:
				cells.append(Vector2i(x, y))
	return cells


static func _anchor(island: GeneratedIsland, id: StringName) -> Vector2i:
	for poi: Dictionary in island.pois:
		if poi["id"] == id:
			return poi["anchor"]
	return Vector2i(-1, -1)


static func _beside_water(built: IslandLayout, cell: Vector2i) -> bool:
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if TerrainQuery.is_water(built.terrain.terrain_at(cell + Vector2i(dx, dy))):
				return true
	return false


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# --- the overrides ---------------------------------------------------------------------------------

func test_the_final_bar_lists_the_buoy() -> void:
	assert_not_null(chain, "the final bar loads")
	assert_not_null(buoy, "the buoy is listed")
	if buoy == null:
		return
	assert_eq(chain.variant_weight, 1.0, "the standard keeps weight 1")
	assert_eq(buoy.weight, 0.5)
	assert_eq(buoy.name_es, "La boya")
	assert_eq(buoy.name_en, "The buoy")
	assert_eq(buoy.signature_poi_id, MAST)
	assert_eq(buoy.poi_ids, [WRACK] as Array[StringName])
	assert_true(buoy.changes_generation(), "its overrides change what is generated")
	assert_eq(buoy.override_problems(chain), PackedStringArray(), "its overrides are sound")
	assert_false(buoy.landing_line("es").is_empty())
	assert_false(buoy.landing_line("en").is_empty())


func test_the_overrides_reach_the_copy_and_leave_the_chain() -> void:
	var made: ChainData = _copy()
	assert_ne(made, chain, "a copy")
	assert_eq(made.id, CHAIN, "the chain's id")
	assert_eq(made.family, chain.family, "its family")
	assert_eq(made.layout_rule, ChainData.LayoutRule.BUOY, "painted by the buoy's painter")
	assert_eq(made.land_cells, Vector2i(29, 45))
	assert_eq(made.landing_terrain, T.STEEL_DECK, "landed on the deck")
	assert_eq(made.shallows_width_tiles, Vector2i(1, 1))
	assert_eq(made.poi_count, Vector2i(2, 2), "the mast and the wrack")
	assert_true(made.raft_site_beside_water, "the raft tied alongside")
	assert_false(chain.raft_site_beside_water, "the bar's raft site as it was")
	assert_eq(made.rolled_poi_count, Vector2i(0, 0), "nothing rolled: no piling")
	assert_eq(made.signature_poi_id, MAST)
	assert_eq(made.guaranteed_poi_ids, [WRACK] as Array[StringName])
	assert_eq(made.routes, chain.routes, "the bar's routes")
	assert_eq(made.raftless_kit, chain.raftless_kit, "the bar's kit")
	assert_eq(made.time_limit_s, chain.time_limit_s, "the bar's tide")
	assert_true(made.submerged_at_high_tide)
	assert_eq(chain.layout_rule, ChainData.LayoutRule.TIDAL_SANDBAR, "the chain itself is still the bar")
	assert_eq(chain.landing_terrain, T.BEACH)
	assert_eq(ChainVariants.generating(chain, null), chain, "the standard is the chain as given")


func test_a_wrong_override_is_reported() -> void:
	var wrong := ChainVariantData.new()
	wrong.id = &"mala"
	wrong.generation_overrides = {&"land_cels": Vector2i(29, 45), &"land_cells": 3.5, &"id": &"otra", &"time_limit_s": 100.0}
	var problems: PackedStringArray = wrong.override_problems(chain)
	assert_eq(problems.size(), 3, "three of four are wrong: %s" % [problems])
	assert_true(problems[0].contains("override id") and problems[0].contains("may not change"), problems[0])
	assert_true(problems[1].contains("override land_cells") and problems[1].contains("float"), problems[1])
	assert_true(problems[2].contains("override land_cels") and problems[2].contains("names no field"), problems[2])
	var doctored := chain.duplicate() as ChainData
	doctored.variants = [wrong] as Array[ChainVariantData]
	var reported: PackedStringArray = ContentValidator._check_variant_overrides("chains/final_sandbar", doctored)
	assert_eq(reported.size(), 3, "the content check reports each")
	for line: String in reported:
		assert_string_starts_with(line, "chains/final_sandbar: variant mala: override ")
	var clean: PackedStringArray = ContentValidator.validate(catalog)
	for line: String in clean:
		assert_false(line.contains(": override "), "the shipped content has no bad override: %s" % line)


func test_a_variant_with_no_overrides_changes_no_generation() -> void:
	var plain := ChainVariantData.new()
	plain.id = &"llana"
	assert_false(plain.changes_generation())
	assert_eq(ChainVariants.generating(chain, plain), chain, "the chain as given")
	assert_eq(plain.override_problems(chain), PackedStringArray())


# --- the landing ground and the deck ---------------------------------------------------------------

func test_every_shipped_chain_lands_on_beach() -> void:
	for id: StringName in catalog.list_ids(&"chains"):
		var listed := catalog.get_entry(&"chains", id) as ChainData
		assert_eq(listed.landing_terrain, T.BEACH, "%s lands on the sand" % id)
		for variant: ChainVariantData in listed.variants:
			if variant.id != BUOY:
				assert_false(variant.generation_overrides.has(&"landing_terrain"), "%s's %s lands where its chain does" % [id, variant.id])


func test_a_standard_final_bar_is_the_island_it_was() -> void:
	var bare := chain.duplicate() as ChainData
	bare.variants = [] as Array[ChainVariantData]
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, bare, catalog)
		assert_eq(island.island_hash, plain.island_hash, "seed %d: the same text as with no variant" % seed_value)
		var text: String = IslandLayoutWriter.write(island.layout)
		assert_false(text.contains("\nvariant "), "seed %d: no variant line" % seed_value)
		assert_false(text.contains("terrain _ "), "seed %d: no deck" % seed_value)
		assert_true(text.contains("terrain 1 %d" % T.BEACH), "seed %d: lands on the sand" % seed_value)


func test_the_deck_is_dry_walkable_ground() -> void:
	assert_false(TerrainQuery.is_water(T.STEEL_DECK), "not water")
	assert_false(TerrainQuery.is_brush(T.STEEL_DECK), "no cover")
	assert_true(IslandLayout.WALKABLE.has(T.STEEL_DECK), "walked")
	assert_true(PoiPlacer.LAND_TERRAIN.has(T.STEEL_DECK), "a POI may stand on it")
	assert_true(IslandValidator.LAND.has(T.STEEL_DECK), "the checks count it as land")
	assert_true(NpcPlacement.DRY.has(T.STEEL_DECK), "an NPC may stand on it")
	assert_eq(IslandLayoutWriter.EXTRA_TERRAIN_GLYPHS[T.STEEL_DECK], "_", "a glyph of its own")
	assert_false(IslandLayoutWriter.POOL.contains("_"), "no other glyph is it")
	assert_true(IslandLayoutWriter.alphabet().contains("_"), "the text may hold it")
	assert_eq(T.STEEL_DECK, T.WRECK_INTERIOR + 1, "appended: every saved terrain number stays")


# --- the painter -----------------------------------------------------------------------------------

func test_the_painter_lays_a_disc_of_deck_in_its_skirt() -> void:
	var made: ChainData = _copy()
	var sizes: Dictionary[int, int] = {}
	for seed_value: int in range(1, 201):
		var land := IslandSeeds.rng_for(seed_value, INDEX, made.id, 0, &"land")
		var bands := IslandSeeds.rng_for(seed_value, INDEX, made.id, 0, &"bands")
		var painted: Dictionary = BuoyPainter.paint(made, land, bands)
		assert_eq(painted["failures"], PackedStringArray(), "seed %d paints" % seed_value)
		var grid: IslandGrid = painted["grid"]
		var terrain: PackedInt32Array = painted["terrain"]
		var centre: Vector2i = painted["centre"]
		assert_lte(absi(centre.x - grid.width / 2), BuoyPainter.CENTRE_JITTER, "seed %d: near the middle" % seed_value)
		assert_lte(absi(centre.y - grid.height / 2), BuoyPainter.CENTRE_JITTER, "seed %d: near the middle" % seed_value)
		var deck: Array[Vector2i] = []
		for i: int in terrain.size():
			if terrain[i] == T.STEEL_DECK:
				deck.append(grid.cell_of(i))
		sizes[deck.size()] = sizes.get(deck.size(), 0) + 1
		assert_true([29, 37, 45].has(deck.size()), "seed %d: a disc of 29, 37 or 45 cells (%d)" % [seed_value, deck.size()])
		assert_eq(int(painted["land_count"]), deck.size())
		for cell: Vector2i in deck:
			var offset: Vector2i = cell - centre
			assert_lte(offset.x * offset.x + offset.y * offset.y, int(painted["disc_squared"]), "seed %d: %s in the disc" % [seed_value, cell])
		var to_water: PackedInt32Array = painted["to_water"]
		assert_gte(to_water[grid.index_of(centre)], 3, "seed %d: the middle is 3 tiles from the water" % seed_value)
		for i: int in terrain.size():
			if terrain[i] == T.STEEL_DECK:
				continue
			var cell: Vector2i = grid.cell_of(i)
			var near: int = 99
			for d: Vector2i in deck:
				near = mini(near, _chebyshev(cell, d))
			var expected: int = T.SHALLOWS if near <= 1 else T.DEEP
			if terrain[i] != expected:
				assert_eq(terrain[i], expected, "seed %d: %s, %d off the deck" % [seed_value, cell, near])
				break
		var lee: PackedInt32Array = painted["lee_coast"]
		var lee_count: int = 0
		for value: int in lee:
			lee_count += value
		assert_gt(lee_count, 0, "seed %d: a coast to land on" % seed_value)
	assert_eq(sizes.size(), 3, "every disc comes up: %s" % [sizes])


func test_a_disc_that_fits_no_land_band_fails_cleanly() -> void:
	var made := _copy().duplicate() as ChainData
	made.land_cells = Vector2i(100, 200)
	var painted: Dictionary = BuoyPainter.paint(made, IslandSeeds.rng_for(1, INDEX, made.id, 0, &"land"), IslandSeeds.rng_for(1, INDEX, made.id, 0, &"bands"))
	assert_eq((painted["failures"] as PackedStringArray).size(), 1, "one failure")
	assert_eq(BuoyPainter.disc_cells(9).size(), 29)
	assert_eq(BuoyPainter.disc_cells(10).size(), 37)
	assert_eq(BuoyPainter.disc_cells(13).size(), 45)


# --- the buoy --------------------------------------------------------------------------------------

func test_the_pinned_buoy_generates_on_every_seed() -> void:
	for seed_value: int in range(1, 201):
		var island: GeneratedIsland = _buoy(seed_value)
		assert_false(island.fallback, "seed %d: no fallback" % seed_value)
		if island.fallback:
			continue
		var built: IslandLayout = island.built
		assert_eq(ChainVariants.variant_id(island.layout), BUOY, "seed %d: the buoy" % seed_value)
		var deck: Array[Vector2i] = _deck_cells(built)
		assert_true([29, 37, 45].has(deck.size()), "seed %d: the deck (%d)" % [seed_value, deck.size()])
		var ids: Array[StringName] = []
		for poi: Dictionary in island.pois:
			ids.append(poi["id"])
		ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		assert_eq(ids, [MAST, WRACK] as Array[StringName], "seed %d: the mast and the wrack, no piling" % seed_value)
		var middle := Vector2i.ZERO
		for cell: Vector2i in deck:
			middle += cell
		middle /= deck.size()
		# 3 tiles from the water: the middle cell, or on the widest disc one beside it.
		var mast: Vector2i = _anchor(island, MAST)
		assert_lte(_chebyshev(mast, middle), 0 if deck.size() < 45 else 1, "seed %d: the mast in the middle of the deck" % seed_value)
		var sticks: int = 0
		for pickup: Dictionary in built.pickups:
			assert_eq(pickup["item_id"], &"driftwood", "seed %d: only the wrack's sticks" % seed_value)
			assert_eq(built.terrain.terrain_at(pickup["cell"]), T.STEEL_DECK, "seed %d: caught on the deck" % seed_value)
			sticks += int(pickup["count"])
		assert_eq(sticks, 6, "seed %d: six sticks" % seed_value)
		assert_eq(island.layout.route_ids, [&"raft", &"tarp_sail", &"gulf_stream"] as Array[StringName], "seed %d: the bar's ways" % seed_value)
		assert_eq(built.terrain.terrain_at(built.raft_site), T.STEEL_DECK, "seed %d: the raft's site on the deck" % seed_value)
		assert_true(_beside_water(built, built.raft_site), "seed %d: tied alongside, on the rim" % seed_value)
		assert_gte(_chebyshev(built.raft_site, mast), 2, "seed %d: the raft's landward side clear of the mast" % seed_value)
		# el-palo-a-la-vista: and the raft, four tiles long, is not drawn over it.
		assert_false(IslandLayout.raft_ground(built.raft_site, StructureArt.land_side(built.terrain, built.raft_site)).has(mast), "seed %d: the raft never hides the mast" % seed_value)
		for cell: Vector2i in built.landing_cells():
			assert_eq(built.terrain.terrain_at(cell), T.STEEL_DECK, "seed %d: landed on the deck" % seed_value)
		assert_eq(built.signs.size(), 1, "seed %d: one sign, the mast's" % seed_value)
		if built.signs.size() == 1:
			assert_eq(built.signs[0]["cell"], _anchor(island, MAST))
			var painted := built.signs[0]["sign"] as IslandSignData
			assert_eq(painted.look, &"boya")
			assert_true(painted.text_es.contains("CANAL 68"), "the fisherman's channel")
		assert_eq(built.problems(), PackedStringArray(), "seed %d: builds clean" % seed_value)


func test_the_buoy_is_drawn_on_about_one_final_island_in_three() -> void:
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var pick: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		if pick != null:
			assert_eq(pick.id, BUOY)
			drawn += 1
	assert_between(drawn, 100, 168, "25%% to 42%% of 400 runs (%d)" % drawn)
	assert_null(ChainVariants.pick(chain, INDEX, 0), "seed 0 is the standard")


# --- the last tide ---------------------------------------------------------------------------------

func test_the_tide_climbs_the_deck_and_the_mast_goes_last() -> void:
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = _buoy(seed_value)
		var rings: Dictionary[Vector2i, int] = TideKeeper.rings_of(island.built)
		var deck: Array[Vector2i] = _deck_cells(island.built)
		assert_eq(rings.size(), deck.size(), "seed %d: every deck cell has its ring" % seed_value)
		var deepest: int = 0
		for cell: Vector2i in rings:
			deepest = maxi(deepest, rings[cell])
		var mast: Vector2i = _anchor(island, MAST)
		assert_eq(rings.get(mast, 0), deepest, "seed %d: the mast stands on the last ring" % seed_value)
		assert_eq(deepest, 3, "seed %d: three rings, one a step" % seed_value)
		var dry: Array[int] = []
		for step: int in range(0, 4):
			var cut: int = TideKeeper.ring_cut(step, 3, deepest)
			var left: int = 0
			for cell: Vector2i in rings:
				if rings[cell] > cut:
					left += 1
			dry.append(left)
		assert_eq(dry[0], deck.size(), "seed %d: all dry before the tide" % seed_value)
		assert_lt(dry[1], dry[0], "seed %d: the rim goes first" % seed_value)
		assert_lt(dry[2], dry[1], "seed %d: then the next ring" % seed_value)
		assert_gt(dry[2], 0, "seed %d: the mast's ground until the last step" % seed_value)
		assert_eq(dry[3], 0, "seed %d: then the whole buoy" % seed_value)


func test_the_buoy_says_its_own_tide() -> void:
	var tuning := TideTuning.standard()
	var keeper := TideKeeper.new()
	keeper.tuning = tuning
	keeper.variant = buoy
	var plain := TideKeeper.new()
	plain.tuning = tuning
	for step: int in range(1, tuning.flood_at.size() + 1):
		for locale: String in ["es", "en"]:
			var line: String = keeper.flood_line(step, locale)
			assert_false(line.is_empty(), "step %d, %s" % [step, locale])
			assert_ne(line, tuning.flood_line(step, locale), "the buoy's own words")
			assert_null(RegEx.create_from_string(DIGITS).search(line), "no digits in speech: %s" % line)
			assert_lte(line.length(), 80, "a short bubble: %s" % line)
			var hint: String = keeper.flood_hint(step, locale)
			assert_false(hint.is_empty())
			assert_lte(hint.length(), 24, "a weather-window word: %s" % hint)
			assert_eq(plain.flood_line(step, locale), tuning.flood_line(step, locale), "a bar says the tuning's")
			assert_eq(plain.flood_hint(step, locale), tuning.flood_hint(step, locale))
	assert_eq(keeper.flood_line(0), "", "nothing before the first step")
	assert_eq(keeper.flood_hint(3, "es"), "Boya tapada")
	assert_eq(buoy.flood_lines_es.size(), tuning.flood_at.size())
	assert_eq(buoy.flood_hints_en.size(), tuning.flood_at.size())
	keeper.free()
	plain.free()


# --- who waits there -------------------------------------------------------------------------------

func test_ramon_waits_on_the_deck() -> void:
	var ramon := catalog.get_entry(&"npcs", &"ramon") as NpcData
	var rule: NpcSpawnRuleData = NpcPlacement.rule_for(ramon, CHAIN, INDEX, [&"raft", &"tarp_sail", &"gulf_stream"])
	assert_not_null(rule, "his last-island rule holds on the buoy")
	if rule == null:
		return
	for seed_value: int in range(1, 21):
		var built: IslandLayout = _buoy(seed_value).built
		var cell: Vector2i = NpcPlacement.cell_for(built, NpcPlacement.anchor_of(_buoy(seed_value).pois, rule.poi_id), [], rule.stand_terrains)
		assert_ne(cell, NpcPlacement.NO_CELL, "seed %d: room for him" % seed_value)
		assert_eq(built.terrain.terrain_at(cell), T.STEEL_DECK, "seed %d: on the deck" % seed_value)


func test_a_client_builds_the_hosts_buoy_from_its_text() -> void:
	ChainVariants.pin(CHAIN, BUOY)
	var host: Dictionary = IslandSource.resolve(CHAIN, INDEX, 3, catalog)
	var text: String = IslandSource.text_of(host)
	ChainVariants.unpin_all()
	assert_true(text.contains("\nvariant boya"), "the text names the buoy")
	assert_true(text.contains("terrain _ %d" % T.STEEL_DECK), "the deck's glyph")
	assert_true(text.contains("terrain 1 %d" % T.STEEL_DECK), "landed on the deck")
	assert_true(text.contains("terrain B %d" % T.STEEL_DECK), "the raft's site on the deck")
	var read: IslandLayoutData = IslandSource.layout_from_text(text, catalog)
	assert_not_null(read, "the text reads")
	if read == null:
		return
	var layout: IslandLayoutData = host["layout"]
	assert_eq(read.rows, layout.rows, "the host's rows")
	assert_eq(ChainVariants.variant_id(read), BUOY)
	assert_eq(IslandSource.hash_of(read), host["island_hash"], "the host's hash")
	assert_eq(read.get_display_name("es"), "La boya")
	assert_eq(read.get_display_name("en"), "The buoy")
	var rebuilt := IslandLayout.build(read)
	assert_eq(rebuilt.problems(), PackedStringArray(), "builds clean")
	assert_eq(_deck_cells(rebuilt), _deck_cells(IslandLayout.build(layout)), "the same deck")
	assert_eq(rebuilt.signs.size(), 1, "the mast's sign")
