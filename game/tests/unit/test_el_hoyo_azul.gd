extends GutTest
## el-hoyo-azul: the reef's blue hole, the pure rules (island-generation "The hole painter", "The
## blue hole", "Diving for the outboard"; creatures-ai "The lionfish", "Hazards in the water column",
## "Water shut in by land is no one's sea"; crossing "The outboard on the raft"). The painter cuts a
## deep disc, a brackish ring and a rock rim where the reef is widest and the land count holds; the
## variant is drawn on one reef in two and once a run, its hole is its signature with the traps kept and no
## cave on any stage; nothing from the sea is spawned or floated in the hole. The 1-player run through
## the shell is in test_el_hoyo_azul_solo.gd, the networked one in test_el_hoyo_azul_net.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"reef_traps"
const HOLE: StringName = &"hoyo"
const POI: StringName = &"hoyo_azul"
const TRAPS: StringName = &"lobster_traps"
const CAVE: StringName = &"limestone_cave"
const LIONFISH: StringName = &"pez_leon"
const MOTOR_FITTING: StringName = &"raft_fuera_borda"
## The reef's first stage: the smallest reef, and the stage whose growth row rolls the cave.
const INDEX: int = 3
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]
## A seed whose island 3 draws the blue hole, and one whose island 3 draws the standard reef.
const HOLE_SEED: int = 4
const STANDARD_SEED: int = 3

var catalog: ContentCatalog
var chain: ChainData
var hole: ChainVariantData
var _holes: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	hole = chain.variant(HOLE) if chain != null else null


func after_each() -> void:
	ChainVariants.unpin_all()


# Island INDEX for `seed_value` with the blue hole pinned (kept for the file's cases); the reef's
# standard is held again after (the test hook's pin).
func _hole(seed_value: int, index: int = INDEX) -> GeneratedIsland:
	var key: int = seed_value * 10 + index
	if not _holes.has(key):
		ChainVariants.pin(CHAIN, HOLE)
		_holes[key] = IslandSource.reef_island(chain, index, seed_value, catalog)
		ChainVariants.pin(CHAIN, &"")
	return _holes[key]


# The generator's copy of the reef for the blue hole at `index`.
func _copy(index: int = INDEX) -> ChainData:
	return ChainVariants.generating(IslandGrowth.at_index(chain, index), hole)


static func _ids(island: GeneratedIsland) -> Array[StringName]:
	var ids: Array[StringName] = []
	for poi: Dictionary in island.pois:
		ids.append(poi["id"])
	return ids


static func _shut_in(built: IslandLayout) -> Array[Vector2i]:
	var sea: PackedByteArray = TerrainQuery.open_sea(built.terrain, built.size)
	var cells: Array[Vector2i] = []
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if TerrainQuery.is_water(built.terrain.terrain_at(cell)) and sea[y * built.size.x + x] == 0:
				cells.append(cell)
	return cells


static func _bodies(cells: Array[Vector2i]) -> int:
	var left: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		left[cell] = true
	var count: int = 0
	while not left.is_empty():
		count += 1
		var queue: Array[Vector2i] = [left.keys()[0]]
		left.erase(queue[0])
		while not queue.is_empty():
			var cell: Vector2i = queue.pop_back()
			for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
				if left.has(cell + step):
					left.erase(cell + step)
					queue.append(cell + step)
	return count


static func _neighbours(built: IslandLayout, cell: Vector2i) -> Array[DataEnums.Terrain]:
	var kinds: Array[DataEnums.Terrain] = []
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if dx != 0 or dy != 0:
				kinds.append(built.terrain.terrain_at(cell + Vector2i(dx, dy)))
	return kinds


# --- the painter -----------------------------------------------------------------------------------

func test_the_hole_is_a_disc_a_ring_and_a_rim_counted_from_the_rule() -> void:
	assert_eq(BlueHolePainter.disc_reach(), 3, "the disc reaches 3 cells along a row")
	assert_eq(BlueHolePainter.hole_cells(), BlueHolePainter.HOLE_CELLS, "the extra the rank cut takes is the disc and the ring")
	var grid := IslandGrid.new(13, 13)
	var terrain := grid.filled(T.SCRUB)
	var parts: Dictionary = BlueHolePainter.cut(grid, terrain, Vector2i(6, 6))
	assert_eq((parts["disc"] as Array).size(), 37, "a disc of 37 deep cells")
	assert_eq((parts["ring"] as Array).size(), 32, "a ring of 32 brackish cells")
	assert_eq((parts["rim"] as Array).size(), 40, "a rim of 40 rock cells")
	assert_eq(terrain[grid.index_of(Vector2i(6, 6))], T.DEEP)
	assert_eq(terrain[grid.index_of(Vector2i(9, 7))], T.DEEP, "squared distance 10: in the disc")
	assert_eq(terrain[grid.index_of(Vector2i(9, 8))], T.BRACKISH, "squared distance 13: the ring")
	assert_eq(terrain[grid.index_of(Vector2i(10, 6))], T.BRACKISH)
	assert_eq(terrain[grid.index_of(Vector2i(11, 6))], T.ROCK, "the rim beyond the ring")
	assert_eq(terrain[grid.index_of(Vector2i(12, 6))], T.SCRUB, "and the land beyond the rim as it was")


func test_an_attempt_with_no_land_seven_cells_from_the_sea_paints_nothing() -> void:
	var thin := _copy().duplicate() as ChainData
	thin.shape_half_width_tiles = Vector2i(2, 2)
	thin.shape_min_spine_tiles = 0
	thin.land_cells = Vector2i(150, 160)
	thin.land_fraction = Vector2(0.0, 0.03)
	var land_rng := RandomNumberGenerator.new()
	land_rng.seed = 7
	var bands_rng := RandomNumberGenerator.new()
	bands_rng.seed = 8
	var painted: Dictionary = BlueHolePainter.paint(thin, land_rng, bands_rng)
	var failures: PackedStringArray = painted["failures"]
	assert_eq(failures.size(), 1, "one reason: %s" % failures)
	if failures.size() == 1:
		assert_string_contains(failures[0], "hole: no land 7 cells from the sea")
	assert_true((painted["terrain"] as PackedInt32Array).is_empty(), "nothing painted")


func test_pinned_holes_build_with_one_shut_in_hole_and_the_land_count_in_range() -> void:
	var made: ChainData = _copy()
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _hole(seed_value)
		var built: IslandLayout = island.built
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		var shut: Array[Vector2i] = _shut_in(built)
		var deep: int = 0
		var brackish: int = 0
		for cell: Vector2i in shut:
			match built.terrain.terrain_at(cell):
				T.DEEP:
					deep += 1
					for kind: DataEnums.Terrain in _neighbours(built, cell):
						assert_true(TerrainQuery.is_water(kind), "seed %d: no deep cell beside land (%s)" % [seed_value, cell])
				T.BRACKISH:
					brackish += 1
					for dy: int in range(-1, 2):
						for dx: int in range(-1, 2):
							var next: Vector2i = cell + Vector2i(dx, dy)
							var kind: DataEnums.Terrain = built.terrain.terrain_at(next)
							if not TerrainQuery.is_water(kind):
								assert_eq(kind, T.ROCK, "seed %d: rock beside the ring at %s" % [seed_value, next])
		assert_eq(deep, 37, "seed %d: a deep disc of 37" % seed_value)
		assert_eq(brackish, 32, "seed %d: ringed by 32 brackish" % seed_value)
		assert_eq(_bodies(shut), 1, "seed %d: one body of water shut in by land" % seed_value)
		var land: int = 0
		for y: int in built.size.y:
			for x: int in built.size.x:
				if not TerrainQuery.is_water(built.terrain.terrain_at(Vector2i(x, y))):
					land += 1
		assert_between(land, made.land_cells.x, made.land_cells.y, "seed %d: the land count in range" % seed_value)


func test_the_hole_builds_at_every_reef_stage() -> void:
	for index: int in [4, 5, 6]:
		for seed_value: int in [1, 2]:
			var island: GeneratedIsland = _hole(seed_value, index)
			assert_false(island.fallback, "island %d, seed %d: generated" % [index, seed_value])
			assert_eq(_shut_in(island.built).size(), BlueHolePainter.HOLE_CELLS, "island %d, seed %d: the hole" % [index, seed_value])
			var ids: Array[StringName] = _ids(island)
			assert_true(ids.has(POI) and ids.has(TRAPS), "island %d, seed %d: the hole and the traps (%s)" % [index, seed_value, ids])
			assert_false(ids.has(CAVE), "island %d, seed %d: no cave" % [index, seed_value])


# --- the variant -----------------------------------------------------------------------------------

func test_the_reef_lists_the_blue_hole() -> void:
	assert_not_null(chain, "the reef loads")
	assert_not_null(hole, "the blue hole is listed")
	if hole == null:
		return
	assert_eq(chain.variant_weight, 1.0, "the standard keeps weight 1")
	assert_eq(hole.weight, 1.0, "as often as the standard")
	assert_true(hole.once_per_run, "una-vez-por-viaje: and once a run")
	assert_eq(hole.name_es, "El hoyo azul")
	assert_eq(hole.name_en, "The blue hole")
	assert_eq(hole.signature_poi_id, POI, "the hole is the signature")
	assert_true(hole.changes_generation())
	assert_eq(hole.override_problems(chain), PackedStringArray(), "its overrides are sound")
	assert_string_contains(hole.landing_line_es, "pa' ", "spoken contractions")
	var digits := RegEx.create_from_string("[0-9]")
	for line: String in [hole.landing_line_es, hole.landing_line_en, hole.description_es, hole.description_en]:
		assert_false(line.is_empty())
		assert_null(digits.search(line), "no digits: %s" % line)


func test_the_copy_is_painted_as_a_hole_with_the_traps_and_no_cave() -> void:
	for index: int in [3, 4, 5, 6]:
		var made: ChainData = _copy(index)
		assert_ne(made, IslandGrowth.at_index(chain, index), "island %d: a copy" % index)
		assert_eq(made.id, CHAIN, "the chain's id")
		assert_eq(made.layout_rule, ChainData.LayoutRule.BLUE_HOLE, "island %d: the hole's painter" % index)
		assert_eq(made.signature_poi_id, POI)
		assert_eq(made.guaranteed_poi_ids, [TRAPS, &"flotsam_line", &"palm_grove", &"balsa_vacia"] as Array[StringName], "island %d" % index)
		assert_false(made.poi_chances.has(CAVE), "island %d: the cave is never rolled" % index)
		assert_eq(made.poi_count, Vector2i(5, 6), "island %d: room for the hole" % index)
		assert_eq(made.poi_walk_s[POI], Vector2(0, 60))
	assert_eq(chain.layout_rule, ChainData.LayoutRule.REEF_RING, "the chain itself is the reef")
	assert_eq(chain.signature_poi_id, TRAPS)
	assert_true(chain.guaranteed_poi_ids.has(CAVE))


func test_the_blue_hole_draws_about_one_reef_in_two() -> void:
	ChainVariants.unpin(CHAIN)
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var picked: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		if picked != null:
			assert_eq(picked.id, HOLE)
			drawn += 1
	assert_between(drawn, 160, 240, "the blue hole on 40%% to 60%% of 400 runs (%d)" % drawn)
	assert_eq(ChainVariants.pick(chain, INDEX, HOLE_SEED), hole, "seed %d draws the hole" % HOLE_SEED)
	assert_null(ChainVariants.pick(chain, INDEX, STANDARD_SEED), "seed %d draws the standard" % STANDARD_SEED)
	for index: int in range(1, 7):
		assert_null(ChainVariants.pick(chain, index, 0), "seed 0, island %d: as drawn" % index)


func test_the_hole_stands_on_its_rim_with_its_sign_and_the_traps() -> void:
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _hole(seed_value)
		var layout: IslandLayoutData = island.layout
		assert_eq(ChainVariants.variant_id(layout), HOLE, "seed %d: the hole" % seed_value)
		assert_eq(layout.name_es, "El hoyo azul")
		assert_true(layout.poi_cells.has(POI), "seed %d: the hole stands" % seed_value)
		var ids: Array[StringName] = _ids(island)
		assert_true(ids.has(TRAPS), "seed %d: the traps are placed" % seed_value)
		assert_false(ids.has(CAVE), "seed %d: no cave" % seed_value)
		if not layout.poi_cells.has(POI):
			continue
		var at: Vector2i = layout.poi_cells[POI]
		assert_eq(island.built.terrain.terrain_at(at), T.ROCK, "seed %d: on the rim's rock" % seed_value)
		var beside: bool = false
		for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			beside = beside or island.built.terrain.terrain_at(at + step) == T.BRACKISH
		assert_true(beside, "seed %d: beside the ring" % seed_value)


func test_the_hole_line_and_its_sign_read_back_with_the_same_hash() -> void:
	var island: GeneratedIsland = _hole(HOLE_SEED)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_string_contains(text, "\nchain %s\nvariant %s\n" % [CHAIN, HOLE], "the variant line after the chain")
	assert_string_contains(text, "CUIDAO: HOYO AZUL. EL FONDO NO SE VE.".uri_encode(), "the sign's words")
	assert_eq(text.sha256_text(), island.island_hash, "the hash is the text's")
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(parsed, "the text reads")
	if parsed == null:
		return
	assert_eq(parsed.poi_cells.get(POI, Vector2i(-1, -1)), island.layout.poi_cells[POI], "the hole where it stood")
	assert_eq(IslandLayoutWriter.write(parsed), text, "the same text, so the same hash")


func test_the_hole_poi_asks_for_three_dives_for_the_outboard() -> void:
	var poi := catalog.get_entry(&"pois", POI) as PoiData
	assert_not_null(poi)
	if poi == null:
		return
	assert_eq(poi.placement, DataEnums.Placement.LAGOON_EDGE)
	assert_eq(poi.anchor_terrain, [T.ROCK] as Array[DataEnums.Terrain])
	assert_true(poi.stands, "it stands, so its anchor is in the text")
	assert_eq(poi.dive_count, 3)
	assert_eq(poi.dive_s, 3.0)
	assert_eq(poi.dive_reach_tiles, 1.5)
	assert_eq(poi.dive_prize_id, &"wreck_motor")
	assert_true(poi.loot.is_empty(), "the prize is raised, never laid as a pick-up")
	assert_string_contains(poi.sign_es, "'tá", "the sign in Cuban speech")
	var look: DecorLook = DecorArtData.standard().look_for(POI, T.ROCK)
	assert_not_null(look, "a decor look, so no colour square is drawn")
	if look != null:
		assert_false(look.draws(), "and it draws nothing: the sign stands alone")


func test_a_standard_reef_is_the_island_it_was() -> void:
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in range(1, 6):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = ParajeDresser.generated(IslandGenerator.generate(seed_value, INDEX, chain, catalog), chain.parajes, seed_value, INDEX, catalog)
		assert_eq(island.island_hash, plain.island_hash, "seed %d: the same text as with no variant" % seed_value)
		assert_true(_shut_in(island.built).is_empty(), "seed %d: no water shut in by land" % seed_value)
		assert_false(_ids(island).has(POI), "seed %d: no hole" % seed_value)


# --- water shut in by land -------------------------------------------------------------------------

func test_the_open_sea_is_the_water_joined_to_the_edge() -> void:
	var terrain := GridTerrain.new()
	terrain.default_terrain = T.DEEP
	for y: int in range(1, 6):
		for x: int in range(1, 6):
			terrain.set_cell(Vector2i(x, y), T.SCRUB)
	terrain.set_cell(Vector2i(3, 3), T.DEEP)
	terrain.set_cell(Vector2i(2, 1), T.SHALLOWS)
	var sea: PackedByteArray = TerrainQuery.open_sea(terrain, Vector2i(7, 7))
	assert_eq(sea[0], 1, "the corner's sea")
	assert_eq(sea[3 * 7 + 3], 0, "a pool inside the land is shut in")
	assert_eq(sea[1 * 7 + 2], 1, "a shallow bite of the coast is the sea's")
	assert_eq(sea[2 * 7 + 2], 0, "land is not sea")
	# The tide runs through mangrove roots: a pond behind them is the sea's (the maze's skiff floats on
	# one beside its starter), and the pool in the scrub is still shut in.
	terrain.set_cell(Vector2i(5, 2), T.MANGROVE)
	terrain.set_cell(Vector2i(4, 2), T.SHALLOWS)
	sea = TerrainQuery.open_sea(terrain, Vector2i(7, 7))
	assert_eq(sea[2 * 7 + 4], 1, "a pond behind mangrove roots is the sea's")
	assert_eq(sea[2 * 7 + 5], 0, "the roots themselves are not water")
	assert_eq(sea[3 * 7 + 3], 0, "the pool in the scrub is still shut in")


func test_nothing_from_the_sea_spawns_in_the_hole() -> void:
	var island: GeneratedIsland = _hole(HOLE_SEED)
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var spawner := CreatureSpawner.new()
	session.add_child(spawner)
	spawner.setup(session, island.layout, catalog)
	var shut: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in _shut_in(island.built):
		shut[cell] = true
	assert_eq(shut.size(), BlueHolePainter.HOLE_CELLS)
	for id: StringName in [&"reef_shark", &"el_tigre", &"picua", &"patrol_boat"]:
		var data := catalog.get_entry(&"creatures", id) as CreatureData
		var dice := RandomNumberGenerator.new()
		for rule: CreatureSpawnRuleData in data.spawn_rules:
			if not rule.terrain.has(T.DEEP) or not rule.chain_families.has(DataEnums.ChainFamily.REEF):
				continue
			var spots: Array[Vector2] = spawner._offshore_spots(data, rule, 100000, dice)
			assert_gt(spots.size(), 0, "%s: spawn cells round the island" % id)
			var inside: int = 0
			for spot: Vector2 in spots:
				if shut.has(CreatureNav.cell_of(spot)):
					inside += 1
			assert_eq(inside, 0, "%s: none in the hole" % id)
	for cell: Vector2i in shut:
		assert_false(spawner.nav.open_sea(cell), "the hole is not the open sea")


func test_a_carrier_never_floats_in_the_hole() -> void:
	var island: GeneratedIsland = _hole(HOLE_SEED)
	var built: IslandLayout = island.built
	var rim: Vector2i = island.layout.poi_cells[POI]
	var sea: PackedByteArray = TerrainQuery.open_sea(built.terrain, built.size)
	for kinds: Array[DataEnums.Terrain] in [IslandRoutes.SEA_WATER, IslandRoutes.STARTER_WATER]:
		var cell: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, rim, [], kinds)
		assert_true(cell.x >= 0, "a shore water cell is found")
		if cell.x >= 0:
			assert_eq(sea[cell.y * built.size.x + cell.x], 1, "on the open sea, not the hole (%s)" % cell)


# --- the lionfish ----------------------------------------------------------------------------------

func _lionfish() -> CreatureData:
	return catalog.get_entry(&"creatures", LIONFISH) as CreatureData


# The lionfish posts the island's table stands on island INDEX of `island` (built for `seed_value`).
func _lionfish_posts(island: GeneratedIsland, seed_value: int) -> Array[Vector2i]:
	var dice := CreaturePosts.stream(seed_value, island.layout.id)
	var cells: Array[Vector2i] = []
	for post: Dictionary in CreaturePosts.pick(island.built, CreaturePostTable.standard(), INDEX, dice, [], IslandSource.source_id(island.layout)):
		if post["id"] == LIONFISH:
			cells.append(post["cell"])
	return cells


func test_the_lionfish_is_data_on_the_static_hazard() -> void:
	var data := _lionfish()
	assert_not_null(data, "the lionfish loads")
	if data == null:
		return
	assert_eq(data.behavior, CreatureData.Behavior.STATIC_HAZARD)
	assert_eq(data.domains.size(), 2)
	assert_true(data.domains.has(CreatureData.Domain.SHALLOW) and data.domains.has(CreatureData.Domain.DEEP), "the shallows and the deep")
	assert_true(StaticHazard.in_the_water_column(data), "it hangs in the water column")
	var urchins := catalog.get_entry(&"creatures", &"erizos") as CreatureData
	assert_false(StaticHazard.in_the_water_column(urchins), "the urchins keep the shallows' rule")
	assert_eq(data.visibility, CreatureData.Visibility.VISIBLE, "seen before it is touched")
	assert_eq(data.speed_tiles_s, 0.0, "it never moves")
	assert_eq(data.health, 6)
	assert_eq(data.damage, 15.0)
	assert_eq(data.attack_range_tiles, 0.55)
	assert_eq(data.retreat_time_s, 4.0)
	assert_eq(data.codex_order, 19, "the bestiary's row")
	assert_eq(data.contact_effects.size(), 1, "the venom")
	if data.contact_effects.size() == 1:
		var venom: EffectData = data.contact_effects[0]
		assert_eq(venom.kind, EffectData.Kind.DRAIN_MULTIPLIER)
		assert_eq(venom.meter, DataEnums.Meter.THIRST)
		assert_eq(venom.multiplier, 1.5)
		assert_eq(venom.duration_s, 60.0)
	assert_eq(data.loot.size(), 1)
	assert_eq(data.loot.get(&"fish_raw", 0), 1, "a raw fish")
	assert_true(data.spawn_rules.is_empty(), "it stands only at the hole's posts")
	assert_eq(CreatureArt.frames_problems(data), PackedStringArray())
	assert_true(data.sprite_frames.has_animation(&"bristle"), "spines up after a sting")
	assert_string_contains(data.sight_line_es, "na'", "spoken contractions")
	assert_lt(data.sight_line_es.length(), 70, "short enough for the album's bubble (test_el_album)")
	for line: String in [data.name_es, data.name_en, data.description_es, data.description_en, data.hint_es, data.hint_en, data.sight_line_en]:
		assert_false(line.is_empty())
	var row: Apunte = ApuntesTable.standard().row_for(LIONFISH)
	assert_not_null(row, "a libreta row")
	if row != null:
		assert_eq(row.mark_states, [&"SET", &"BRISTLE"] as Array[StringName])
	assert_eq(ContentValidator.validate(catalog), PackedStringArray())


func test_a_lionfish_stings_a_swimmer_in_deep_water_and_drives_thirst() -> void:
	NetManager.start_solo()
	var rig := CreatureRig.make(self)
	var fish := rig.creature(LIONFISH, Vector2i(14, 10))
	var body := rig.player(Vector2i(14, 10))
	body.movement_state = MovementStep.Move.SWIM
	var health: float = body.meters.health
	rig.run(0.1)
	var brain := fish.brain as StaticHazard
	assert_eq(brain.pricks, 1, "a swimmer on deep water is stung")
	assert_almost_eq(body.meters.health, health - 15.0, 0.001)
	assert_eq(body.meters.drain_boost(DataEnums.Meter.THIRST), 1.5, "the venom: thirst drains faster")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "the venom, not the urchins' bleeding")
	assert_eq(brain.state_name(), &"BRISTLE")
	body.meters.tick(59.0, MeterContext.new())
	assert_eq(body.meters.drain_boost(DataEnums.Meter.THIRST), 1.5, "for a minute")
	body.meters.tick(1.5, MeterContext.new())
	assert_eq(body.meters.drain_boost(DataEnums.Meter.THIRST), 1.0, "then it goes")
	body.movement_state = MovementStep.Move.DIVE
	rig.run(4.1)
	assert_eq(brain.pricks, 2, "a diver within its reach is stung too, after its bristle")
	NetManager.leave()


func test_urchins_on_deep_water_and_a_lionfish_beside_the_bank_sting_nobody() -> void:
	NetManager.start_solo()
	var rig := CreatureRig.make(self)
	var urchins := rig.creature(&"erizos", Vector2i(20, 10))
	var swimmer := rig.player(Vector2i(20, 10))
	swimmer.movement_state = MovementStep.Move.SWIM
	var fish := rig.creature(LIONFISH, Vector2i(CreatureRig.BEACH_COLUMNS, 20))
	var walker := rig.player(Vector2i(CreatureRig.BEACH_COLUMNS - 1, 20))
	walker.global_position = fish.position + Vector2(-8.5, 0.0)
	assert_false(rig.world.in_water(walker.global_position), "on the beach, at the water's edge")
	rig.run(1.0)
	assert_eq((urchins.brain as StaticHazard).pricks, 0, "a swimmer passes over the urchins")
	assert_eq((fish.brain as StaticHazard).pricks, 0, "the lionfish reaches nobody on land")
	NetManager.leave()


func test_one_spear_blow_from_a_tile_and_a_half_kills_it() -> void:
	NetManager.start_solo()
	var rig := CreatureRig.make(self)
	var fish := rig.creature(LIONFISH, Vector2i(14, 10))
	var body := rig.player(Vector2i(14, 10))
	body.global_position = fish.position + Vector2(24.0, 0.0)
	body.movement_state = MovementStep.Move.SWIM
	body.inventory.add(&"spear", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"spear":
			body.held_slot = index
	var candidates: Array[Node] = [fish]
	assert_eq(Pelea.new().swing(body, candidates, 0.0), Pelea.Outcome.KILLED, "one blow")
	rig.run(0.5)
	assert_eq((fish.brain as StaticHazard).pricks, 0, "a tile and a half off: out of its reach")
	NetManager.leave()


func test_a_pinned_hole_has_five_to_seven_lionfish_round_its_ring() -> void:
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _hole(seed_value)
		var cells: Array[Vector2i] = _lionfish_posts(island, seed_value)
		assert_between(cells.size(), 5, 7, "seed %d: 5-7 lionfish (%d)" % [seed_value, cells.size()])
		var sign_at: Vector2i = island.layout.poi_cells.get(POI, Vector2i(-100, -100))
		for k: int in cells.size():
			var cell: Vector2i = cells[k]
			assert_eq(island.built.terrain.terrain_at(cell), T.BRACKISH, "seed %d: on the ring (%s)" % [seed_value, cell])
			assert_gt(maxi(absi(cell.x - sign_at.x), absi(cell.y - sign_at.y)), 1, "seed %d: clear of the sign" % seed_value)
			for j: int in k:
				var other: Vector2i = cells[j]
				assert_gt(maxi(absi(cell.x - other.x), absi(cell.y - other.y)), 1, "seed %d: 2 or more apart" % seed_value)


func test_a_standard_reef_has_no_lionfish() -> void:
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in range(1, 6):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		assert_eq(_lionfish_posts(island, seed_value).size(), 0, "seed %d: no hole, no lionfish" % seed_value)


# --- diving for the outboard -----------------------------------------------------------------------

# The keeper of the hole on the blue hole of HOLE_SEED, furnished in a session of its own with the
# island's heavy finds keeper.
func _furnished_dive() -> HoleDive:
	var island: GeneratedIsland = _hole(HOLE_SEED)
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	HeavyLoads.furnish(session, island.built, island.layout, INDEX)
	for node: Node in PoiFittings.furnish(session, island.built, catalog):
		if node is HoleDive:
			return node as HoleDive
	return null


func _diver(at: Vector2) -> PlayerBody:
	var body := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.global_position = at
	body.movement_state = MovementStep.Move.DIVE
	return body


# `seconds` of `bodies` as they are, in 0.1 s steps, then a step of each back at the surface.
func _dive(dive: HoleDive, bodies: Array[PlayerBody], seconds: float) -> void:
	for body: PlayerBody in bodies:
		body.movement_state = MovementStep.Move.DIVE
	for i: int in roundi(seconds / 0.1):
		dive.watch(bodies, 0.1)
	for body: PlayerBody in bodies:
		body.movement_state = MovementStep.Move.SWIM
	dive.watch(bodies, 0.1)


func test_the_hole_keeps_its_middle_and_its_rim() -> void:
	var dive: HoleDive = _furnished_dive()
	assert_not_null(dive, "the hole's POI stands a dive keeper")
	if dive == null:
		return
	var island: GeneratedIsland = _hole(HOLE_SEED)
	var built: IslandLayout = island.built
	assert_eq(dive.name, StringName(HoleDive.NAME_PREFIX + String(POI)), "the same name on every peer")
	assert_eq(dive.needed, 3)
	for dy: int in range(-3, 4):
		for dx: int in range(-3, 4):
			if dx * dx + dy * dy <= BlueHolePainter.DISC_SQUARED:
				assert_eq(built.terrain.terrain_at(dive.middle_cell + Vector2i(dx, dy)), T.DEEP, "the disc round the middle")
	assert_eq(built.terrain.terrain_at(dive.prize_cell), T.ROCK, "the prize goes on the rim")
	assert_ne(dive.prize_cell, island.layout.poi_cells[POI], "beside the sign, not on it")
	assert_lt((dive.prize_cell - dive.middle_cell).length_squared(), 26, "on the rim nearest the middle")


func test_three_dives_at_the_middle_raise_the_outboard_on_the_rim() -> void:
	var dive: HoleDive = _furnished_dive()
	assert_not_null(dive)
	if dive == null:
		return
	watch_signals(dive)
	var body := _diver(IslandLayout.cell_center(dive.middle_cell))
	var bodies: Array[PlayerBody] = [body]
	var keeper: HeavyLoads = HeavyLoads.of(dive.get_parent())
	var before: int = keeper.loads.size()
	_dive(dive, bodies, 3.5)
	assert_eq(dive.count, 1, "one dive")
	assert_signal_emitted_with_parameters(dive, "dive_counted", [1, 3])
	_dive(dive, bodies, 3.5)
	assert_eq(dive.count, 2)
	assert_false(dive.raised)
	assert_eq(keeper.loads.size(), before, "nothing up yet")
	_dive(dive, bodies, 3.5)
	assert_eq(dive.count, 3)
	assert_true(dive.raised, "the third raises it")
	assert_signal_emit_count(dive, "prize_raised", 1)
	assert_eq(keeper.loads.size(), before + 1, "a heavy find laid")
	if keeper.loads.size() == before + 1:
		var outboard: HeavyLoad = keeper.loads[before]
		assert_eq(outboard.item_id, &"wreck_motor", "the outboard")
		assert_eq(CreatureNav.cell_of(outboard.position), dive.prize_cell, "on the rim")
	_dive(dive, bodies, 3.5)
	assert_eq(dive.count, 3, "nothing more to raise")
	assert_eq(keeper.loads.size(), before + 1)


func test_a_short_dive_and_a_dive_out_of_reach_count_nothing() -> void:
	var dive: HoleDive = _furnished_dive()
	assert_not_null(dive)
	if dive == null:
		return
	var middle: Vector2 = IslandLayout.cell_center(dive.middle_cell)
	var body := _diver(middle)
	var bodies: Array[PlayerBody] = [body]
	_dive(dive, bodies, 2.0)
	assert_eq(dive.count, 0, "two seconds is not a dive that counts")
	assert_eq(dive.spent_s(body), 0.0, "coming up starts the next dive from nothing")
	body.global_position = middle + Vector2(2.5 * CreatureNav.TILE, 0.0)
	assert_true(TerrainQuery.is_water(_hole(HOLE_SEED).built.terrain.terrain_at(CreatureNav.cell_of(body.global_position))), "still over the hole")
	_dive(dive, bodies, 5.0)
	assert_eq(dive.count, 0, "two and a half tiles out: too far from the bottom")
	body.global_position = middle
	body.movement_state = MovementStep.Move.SWIM
	for i: int in 40:
		dive.watch(bodies, 0.1)
	assert_eq(dive.count, 0, "swimming on top does nothing")


func test_a_dive_counts_once_and_the_party_adds_up() -> void:
	var dive: HoleDive = _furnished_dive()
	assert_not_null(dive)
	if dive == null:
		return
	var middle: Vector2 = IslandLayout.cell_center(dive.middle_cell)
	var one := _diver(middle)
	_dive(dive, [one] as Array[PlayerBody], 5.0)
	assert_eq(dive.count, 1, "a long dive counts once")
	var two := _diver(middle + Vector2(8.0, 0.0))
	_dive(dive, [one, two] as Array[PlayerBody], 3.5)
	assert_eq(dive.count, 3, "two divers at once: two more")
	assert_true(dive.raised)


func test_the_dive_lines_name_the_motor() -> void:
	var dive := HoleDive.new()
	dive.poi = catalog.get_entry(&"pois", POI) as PoiData
	var watcher := DiveWatch.new()
	assert_eq(watcher.dive_line(dive, 1, 3, "es"), "Un tirón más al motor de Chicho (1/3).")
	assert_eq(watcher.dive_line(dive, 2, 3, "en"), "One more pull at Chicho's motor (2/3).")
	assert_eq(watcher.raised_line(dive, "es"), "¡Salió el motor! Quedó en el borde del hoyo.")
	dive.poi = PoiData.new()
	assert_eq(watcher.dive_line(dive, 1, 3, "es"), "Un tirón más a lo que hay en el fondo (1/3).", "another hole's general line")
	dive.free()
	watcher.free()


# --- the outboard on the raft ----------------------------------------------------------------------

func _motor_plan() -> CrossingPlan:
	var beats: Array[RefCounted] = [
		CrossingBeat.create(40.0, CrossingBeat.Kind.DEBRIS, 1),
		CrossingBeat.create(100.0, CrossingBeat.Kind.FLOTSAM, -2, 0),
		CrossingBeat.create(160.0, CrossingBeat.Kind.ROCK, 2),
	]
	return CrossingPlan.create(200.0, beats)


static func _times(plan: CrossingPlan) -> Array[float]:
	var times: Array[float] = []
	for item: RefCounted in plan.events:
		times.append((item as CrossingBeat).time_s)
	return times


func test_the_outboard_fitting_is_data() -> void:
	var recipe := catalog.get_entry(&"recipes", MOTOR_FITTING) as RecipeData
	assert_not_null(recipe, "the fitting loads")
	if recipe == null:
		return
	assert_eq(recipe.output_kind, RecipeData.OutputKind.VESSEL_UPGRADE, "a raft fitting")
	assert_eq(recipe.inputs, {&"rope": 2, &"wreck_motor": 1} as Dictionary[StringName, int], "the outboard and two ropes")
	assert_eq(recipe.time_s, 20.0)
	assert_eq(recipe.integrity_delta, 0.0, "it adds no integrity")
	var fitted: Array[StringName] = [MOTOR_FITTING]
	assert_eq(MotorPush.share(fitted), 0.35, "a third of the crossing, as the boatman's tow")
	assert_eq(MotorPush.share([&"raft_tanque"] as Array[StringName]), 0.0, "no motor, no push")
	assert_true(HeavyLoads.is_heavy(&"wreck_motor"), "the outboard is carried in both hands")
	assert_eq(CrossingTuning.standard().motor_min_left_s, 20.0, "the floor of every tow")
	assert_eq(ContentValidator.validate(catalog), PackedStringArray())


func test_the_outboard_cuts_the_start_of_the_crossing() -> void:
	var tuning := CrossingTuning.standard()
	var fitted: Array[StringName] = [&"raft_tanque", MOTOR_FITTING]
	var pushed: CrossingPlan = MotorPush.applied(_motor_plan(), fitted, tuning)
	assert_almost_eq(pushed.length_s, 130.0, 0.001, "200 s less a third and a bit")
	assert_eq(_times(pushed), [30.0, 90.0] as Array[float], "the beat under power never comes; the rest come sooner")
	var plain: CrossingPlan = MotorPush.applied(_motor_plan(), [&"raft_tanque"] as Array[StringName], tuning)
	assert_eq(plain.length_s, 200.0, "a raft without it keeps its plan")
	assert_eq(_times(plain), [40.0, 100.0, 160.0] as Array[float])
	var towed: CrossingPlan = LancheroTow.towed(_motor_plan(), 0.35, 20.0, tuning.min_gap_s, tuning.squall_blow_s)
	assert_almost_eq(MotorPush.applied(towed, fitted, tuning).length_s, 84.5, 0.001, "the tow, then the motor")
	# lo-que-dice-la-mar: every crossing the game rolls gets its stretch under power, the sail's too.
	assert_almost_eq(MotorPush.applied(CrossingPlan.create(45.0), fitted, tuning).length_s, 29.25, 0.001, "45 s: a third and a bit less")
	assert_almost_eq(MotorPush.applied(CrossingPlan.create(24.0), fitted, tuning).length_s, 20.0, 0.001, "never under the floor")
	var short := CrossingPlan.create(20.0, [CrossingBeat.create(8.0, CrossingBeat.Kind.SHARK_PASS, 0, 1), CrossingBeat.create(14.0, CrossingBeat.Kind.FLOTSAM, 1, 0)] as Array[RefCounted])
	var kept: CrossingPlan = MotorPush.applied(short, fitted, tuning)
	assert_eq(kept.length_s, 20.0, "already at the floor: it keeps its length")
	assert_eq(kept.events.size(), 1, "and loses its worst beat, the shark")
	assert_eq(MotorPush.spent(fitted), [&"raft_tanque"] as Array[StringName], "the motor is spent; the drum stays")


func test_a_launch_spends_the_outboard_and_cuts_the_hosts_plan() -> void:
	NetManager.start_solo()
	var route := catalog.get_entry(&"routes", &"raft") as RouteData
	var peers: Array[int] = [1]
	var lengths: Array[float] = []
	var fittings: Array[Array] = []
	for fitted: Array[StringName] in [[&"raft_tanque"] as Array[StringName], [&"raft_tanque", MOTOR_FITTING] as Array[StringName]]:
		var session := CrossingRig.make_session(self, 1)
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		var crossing := Crossing.launch(session, route, peers, 130.0, DataEnums.DistanceBand.COAST, rng, fitted)
		lengths.append(crossing.plan.length_s)
		fittings.append(crossing.fittings)
	assert_eq(fittings[0], [&"raft_tanque"], "no motor: the fittings as they were")
	assert_eq(fittings[1], [&"raft_tanque"], "the motor is spent as the crossing starts")
	assert_almost_eq(lengths[1], lengths[0] * 0.65, 0.01, "the same roll, cut by the motor's share")
	NetManager.leave()


func test_an_outboard_carried_to_the_fitting_job_goes_in() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := CrossingRig.make_session(self, 1)
	var me := session.body(CoopSession.HOST_ID)
	me.auto_advance = false
	me.set_physics_process(false)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	var keeper := HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, null, 0, false)
	var raft := (load("res://scenes/structures/raft.tscn") as PackedScene).instantiate() as Raft
	raft.position = Vector2(400, 200)
	session.add_child(raft)
	raft.on_built(catalog.get_entry(&"recipes", &"raft") as RecipeData)
	var recipe := catalog.get_entry(&"recipes", MOTOR_FITTING) as RecipeData
	me.global_position = raft.work_point.global_position
	me.inventory.add(&"rope", 2)
	assert_true(raft.open_job_for(me, recipe), "a lone player opens the fitting")
	raft.job.deposit(me)
	assert_eq(raft.job.missing_items(), {&"wreck_motor": 1} as Dictionary[StringName, int], "the ropes are in; the outboard has to be brought")
	var motor := keeper.lay(&"wreck_motor", keeper.to_local(raft.job.global_position) + Vector2(-80.0, 0.0))
	me.position = motor.position + Vector2(6.0, 0.0)
	me.intent = MoveIntent.create()
	for i: int in 1:
		me.advance(0.1)
		keeper.advance(0.1)
	me.intent = MoveIntent.create(Vector2.RIGHT, false, false, true)
	for i: int in 120:
		me.advance(0.1)
		keeper.advance(0.1)
		if motor.consumed:
			break
	assert_true(motor.consumed, "rolled to the job, the outboard goes in")
	assert_true(raft.job.inputs_complete())
	me.intent = MoveIntent.create()
	me.advance(0.1)
	me.global_position = raft.work_point.global_position
	assert_true(me.crafter.start_work(raft.job))
	me.crafter.advance(recipe.time_s + 1.0)
	assert_true(raft.fittings.has(MOTOR_FITTING), "on the stern")
	assert_eq(MotorPush.share(raft.fittings), 0.35)
	WeatherManager.stop()
	NetManager.leave()
