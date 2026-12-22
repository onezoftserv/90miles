extends GutTest
## los-yates: the shipwreck reef's yacht graveyard, the pure rules (island-generation "The yacht flat's
## painter", "The yacht graveyard", "The six yachts", "Three yachts of six"; creatures-ai "El Tigre
## circles the yachts"; content-data "Sunken vault data"). The painter lays one flat of shallows off the
## long coast and draws six berths on it, leaving the land as the reef painter's; the variant is drawn on
## about one shipwreck reef in three and stands six yachts, no freighter and Ramón's son's raft; a dive
## at a hatch opens it, the third buries the rest, and El Tigre is posted over them. The 1-player run
## through the shell is in test_los_yates_solo.gd, the networked one in test_los_yates_net.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"wreck_freighter"
const YATES: StringName = &"yates"
const HULL: StringName = &"casco_carguero"
const SHED: StringName = &"caseta_club"
const YACHTS: Array[StringName] = [&"yate_buzo", &"yate_cocina", &"yate_impuestos", &"yate_tabla", &"yate_taller", &"yate_velas"]
const CONTENTS: Dictionary[StringName, Dictionary] = {
	&"yate_buzo": {&"fins": 1, &"wetsuit_top": 1},
	&"yate_cocina": {&"canned_food": 3, &"azucar": 1, &"cerveza": 2},
	&"yate_impuestos": {&"binoculars": 1, &"flare": 2, &"rum": 1},
	&"yate_tabla": {&"tabla_surf": 1},
	&"yate_taller": {&"nails": 8, &"resin": 2, &"pliers": 1},
	&"yate_velas": {&"tarp": 1, &"rope": 2, &"cloth": 2},
}
const INDEX: int = 5
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]

var catalog: ContentCatalog
var chain: ChainData
var yates: ChainVariantData
var _islands: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	yates = chain.variant(YATES) if chain != null else null


func after_each() -> void:
	ChainVariants.unpin_all()


# Island INDEX for `seed_value` with the yachts pinned (kept for the file's cases); the standard is held
# again after (the test hook's pin).
func _graveyard(seed_value: int) -> GeneratedIsland:
	if not _islands.has(seed_value):
		ChainVariants.pin(CHAIN, YATES)
		_islands[seed_value] = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		ChainVariants.pin(CHAIN, &"")
	return _islands[seed_value]


func _copy() -> ChainData:
	return ChainVariants.generating(IslandGrowth.at_index(chain, INDEX), yates)


static func _ids(island: GeneratedIsland) -> Array[StringName]:
	var ids: Array[StringName] = []
	for poi: Dictionary in island.pois:
		ids.append(poi["id"])
	return ids


# Chebyshev tiles from every cell of `built` to its nearest land.
static func _to_land(grid: IslandGrid, built: IslandLayout) -> PackedInt32Array:
	var land := grid.filled(0)
	for i: int in grid.cell_count():
		land[i] = 0 if TerrainQuery.is_water(built.terrain.terrain_at(grid.cell_of(i))) else 1
	return grid.chebyshev_from(land)


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


# --- the painter -----------------------------------------------------------------------------------

func test_the_painter_leaves_the_land_and_draws_six_berths_on_the_flat() -> void:
	var made: ChainData = _copy()
	var laid: int = 0
	for seed_value: int in range(1, 41):
		var plain: Dictionary = ReefRingPainter.paint(made, _rng(seed_value), _rng(seed_value + 1000))
		var painted: Dictionary = YachtFlatPainter.paint(made, _rng(seed_value), _rng(seed_value + 1000))
		if not (painted["failures"] as PackedStringArray).is_empty():
			assert_true((painted["terrain"] as PackedInt32Array).is_empty(), "seed %d: a failed attempt paints nothing" % seed_value)
			continue
		laid += 1
		var grid: IslandGrid = painted["grid"]
		var before: PackedInt32Array = plain["terrain"]
		var after: PackedInt32Array = painted["terrain"]
		var wrong: int = 0
		for i: int in after.size():
			if after[i] != before[i] and not (before[i] == T.DEEP and after[i] == T.SHALLOWS):
				wrong += 1
		assert_eq(wrong, 0, "seed %d: only deep water became shallows" % seed_value)
		assert_eq(painted["land_count"], plain["land_count"])
		var sites: Array[Vector2i] = painted["sites"]
		assert_eq(sites.size(), YachtFlatPainter.BERTHS, "seed %d: six berths" % seed_value)
		var land := grid.filled(0)
		for i: int in after.size():
			land[i] = 0 if TerrainQuery.is_water(after[i] as DataEnums.Terrain) else 1
		assert_eq(grid.chebyshev_from(land)[grid.index_of(sites[0])], 6, "seed %d: one can be read from the shore" % seed_value)
		for k: int in sites.size():
			assert_eq(after[grid.index_of(sites[k])], T.SHALLOWS, "seed %d: a berth on the flat" % seed_value)
			for j: int in k:
				var off: Vector2i = (sites[k] - sites[j]).abs()
				assert_gte(off.length_squared(), 36, "seed %d: six tiles apart" % seed_value)
				assert_true(off.x <= 28 and off.y <= 20, "seed %d: all off one coast (%s)" % [seed_value, off])
	assert_gte(laid, 30, "most attempts find room for the flat (%d of 40)" % laid)


func test_an_island_with_no_long_coast_paints_nothing() -> void:
	var small := _copy().duplicate() as ChainData
	small.shape_length_tiles = Vector2i(9, 9)
	small.land_cells = Vector2i(400, 420)
	small.land_fraction = Vector2(0.0, 0.1)
	var painted: Dictionary = YachtFlatPainter.paint(small, _rng(7), _rng(8))
	var failures: PackedStringArray = painted["failures"]
	assert_eq(failures.size(), 1, "one reason: %s" % failures)
	assert_true((painted["terrain"] as PackedInt32Array).is_empty(), "nothing painted")


# --- the variant -----------------------------------------------------------------------------------

func test_the_shipwreck_reef_lists_the_yachts() -> void:
	assert_not_null(yates, "the yacht graveyard is listed")
	if yates == null:
		return
	assert_eq(chain.variant_weight, 1.0, "the freighter keeps weight 1")
	assert_eq(yates.weight, 0.5)
	assert_eq(yates.name_es, "El cementerio de yates")
	assert_eq(yates.name_en, "The yacht graveyard")
	assert_eq(yates.override_problems(chain), PackedStringArray(), "its override is sound")
	var digits := RegEx.create_from_string("[0-9]")
	for line: String in [yates.landing_line_es, yates.landing_line_en, yates.description_es, yates.description_en]:
		assert_false(line.is_empty())
		assert_null(digits.search(line), "no digits: %s" % line)
	assert_string_contains(yates.landing_line_es, "pa'", "spoken contractions")
	var made: ChainData = _copy()
	assert_eq(made.id, CHAIN)
	assert_eq(made.layout_rule, ChainData.LayoutRule.YACHT_FLAT)
	assert_eq(made.poi_count, chain.poi_count + Vector2i(5, 5), "five yachts more than the freighter's one hull")
	assert_eq(chain.layout_rule, ChainData.LayoutRule.FREIGHTER, "the chain itself is the freighter")
	assert_eq(chain.signature_poi_id, HULL)


func test_the_yachts_draw_about_one_shipwreck_reef_in_three() -> void:
	ChainVariants.unpin(CHAIN)
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var picked: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		if picked != null:
			assert_eq(picked.id, YATES)
			drawn += 1
	assert_between(drawn, 100, 168, "the yachts on 25%% to 42%% of 400 runs (%d)" % drawn)
	assert_null(ChainVariants.pick(chain, INDEX, 0), "seed 0: the freighter")


func test_a_graveyard_builds_with_six_yachts_and_no_freighter() -> void:
	var attempts: int = 0
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _graveyard(seed_value)
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		attempts += island.attempts
		var layout: IslandLayoutData = island.layout
		assert_eq(ChainVariants.variant_id(layout), YATES)
		assert_eq(layout.name_es, "El cementerio de yates")
		var ids: Array[StringName] = _ids(island)
		assert_false(ids.has(HULL), "seed %d: no freighter" % seed_value)
		assert_true(ids.has(&"balsa_del_hijo"), "seed %d: Ramón's son's raft" % seed_value)
		var grid := IslandGrid.new(island.built.size.x, island.built.size.y)
		var to_land: PackedInt32Array = _to_land(grid, island.built)
		for yacht: StringName in YACHTS:
			assert_true(ids.has(yacht) and layout.poi_cells.has(yacht), "seed %d: %s stands" % [seed_value, yacht])
			var at: Vector2i = layout.poi_cells.get(yacht, Vector2i.ZERO)
			assert_eq(island.built.terrain.terrain_at(at), T.SHALLOWS, "seed %d: %s in the shallows" % [seed_value, yacht])
			assert_between(to_land[grid.index_of(at)], 6, 10, "seed %d: %s out on the flat" % [seed_value, yacht])
			for landing: Vector2i in island.built.coop_spawns:
				assert_gt(Vector2(at - landing).length(), 14.0, "seed %d: %s out of El Tigre's earshot of the landing" % [seed_value, yacht])
	assert_lt(attempts, SEEDS.size() * 8, "found without many attempts (%d for %d islands)" % [attempts, SEEDS.size()])


func test_a_lone_player_has_a_raft_and_the_board_brings_the_clubs_shed() -> void:
	var boards: int = 0
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _graveyard(seed_value)
		var routes: Array[StringName] = []
		routes.assign(island.layout.route_ids)
		assert_true(routes.has(&"raft"), "seed %d: the raft" % seed_value)
		assert_between(routes.size(), 1, 3, "seed %d: %s" % [seed_value, routes])
		var laid: Dictionary[StringName, int] = {}
		for pickup: Dictionary in island.built.pickups:
			laid[pickup["item_id"]] = laid.get(pickup["item_id"], 0) + int(pickup["count"])
		assert_gte(laid.get(&"driftwood", 0), 6, "seed %d: a raft's wood" % seed_value)
		assert_gte(laid.get(&"inner_tube", 0), 2)
		assert_gte(laid.get(&"rope", 0), 3)
		assert_eq(laid.get(&"tabla_surf", 0), 0, "seed %d: no board lies ashore" % seed_value)
		if routes.has(&"tabla"):
			boards += 1
			assert_true(island.layout.route_starts.has(&"tabla"), "seed %d: the club's shed" % seed_value)
			assert_gte(laid.get(&"tarp", 0), 1, "seed %d: its tarp" % seed_value)
			assert_gte(laid.get(&"hardwood", 0), 1, "seed %d: its hardwood" % seed_value)
	assert_gt(boards, 0, "the board is offered on some")


func test_nothing_of_the_ship_is_among_the_yachts() -> void:
	for seed_value: int in SEEDS.slice(0, 6):
		var island: GeneratedIsland = _graveyard(seed_value)
		assert_true(island.layout.set_piece_cells.is_empty(), "seed %d: no captain's chest" % seed_value)
		assert_true(SetPieceSites.ashore(island.built, seed_value, INDEX, catalog).is_empty(), "seed %d: no drowned man" % seed_value)
		for at: Vector2i in island.built.terrain.cells:
			if island.built.terrain.cells[at] in [T.ROTTEN_DECK, T.BULKHEAD, T.WRECK_INTERIOR]:
				fail_test("seed %d: the ship's deck at %s" % [seed_value, at])
				break
	assert_eq(ChainVariants.signature_poi(_graveyard(1).layout, catalog), &"yate_tabla", "the landing line points at the yachts")
	for locale: String in ["es", "en"]:
		assert_string_contains(ChainVariants.landing_line(_graveyard(1).layout, locale, catalog), VariantWatch.HEADING)


func test_the_same_text_reads_back_and_the_freighter_is_the_island_it_was() -> void:
	var island: GeneratedIsland = _graveyard(1)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_string_contains(text, "\nchain %s\nvariant %s\n" % [CHAIN, YATES])
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(parsed, "the text reads")
	if parsed != null:
		assert_eq(IslandLayoutWriter.write(parsed), text, "the same text, so the same hash")
		assert_eq(parsed.poi_cells, island.layout.poi_cells)
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in range(1, 4):
		var standard: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = IslandGenerator.generate(seed_value, INDEX, chain, catalog)
		assert_true(_ids(standard).has(HULL), "seed %d: the freighter" % seed_value)
		assert_eq(standard.island_hash, plain.island_hash, "seed %d: the same text as with no variant" % seed_value)


# --- the yachts ------------------------------------------------------------------------------------

func test_each_yacht_is_a_sunken_vault_with_its_own_goods() -> void:
	for yacht: StringName in YACHTS:
		var poi := catalog.get_entry(&"pois", yacht) as PoiData
		assert_not_null(poi, yacht)
		if poi == null or poi.sunken_vault == null:
			fail_test("%s is no sunken vault" % yacht)
			continue
		assert_eq(poi.placement, DataEnums.Placement.BERTH)
		assert_eq(poi.sunken_vault.picks, 3)
		assert_eq(poi.sunken_vault.dive_s, 3.0)
		assert_lt(poi.sunken_vault.dive_s, MovementModel.DIVE_MAX_S, "one breath is enough")
		var held: Dictionary = {}
		for row: SpawnEntryData in poi.sunken_vault.contents:
			held[row.ref_id] = row.count.x
		assert_eq(held, CONTENTS[yacht], "%s holds" % yacht)
		assert_true(poi.loot.is_empty(), "nothing of it lies outside")
		assert_eq(ContentValidator.check_sunken_vault(yacht, poi), PackedStringArray())
		var look: DecorLook = DecorArtData.standard().look_for(yacht, T.SHALLOWS)
		assert_not_null(look, "%s: a decor look, so no colour square is drawn" % yacht)
		if look != null:
			assert_false(look.draws(), "%s: its keeper draws it" % yacht)
	assert_eq(ContentValidator.validate(catalog), PackedStringArray())


func test_an_unsound_vault_is_reported() -> void:
	var poi := (catalog.get_entry(&"pois", &"yate_tabla") as PoiData).duplicate() as PoiData
	poi.stands = false
	var vault := poi.sunken_vault.duplicate() as SunkenVaultData
	vault.picks = 0
	vault.contents = [] as Array[SpawnEntryData]
	vault.peek_en = ""
	vault.sheet = null
	poi.sunken_vault = vault
	assert_eq(ContentValidator.check_sunken_vault("pois/x", poi).size(), 5, "each fault is named")


# The keeper of the yachts of seed 1's graveyard, in a session of its own (with no session: the host's
# rules alone).
func _keeper() -> SunkenVaults:
	var island: GeneratedIsland = _graveyard(1)
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	return SunkenVaults.furnish(session, island.built, null, catalog)


func _diver(at: Vector2) -> PlayerBody:
	var body := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.global_position = at
	return body


# `seconds` of `bodies` diving where they are, in 0.1 s steps, then a step at the surface.
static func _dive(keeper: SunkenVaults, bodies: Array[PlayerBody], seconds: float) -> void:
	for body: PlayerBody in bodies:
		body.movement_state = MovementStep.Move.DIVE
	for i: int in roundi(seconds / 0.1):
		keeper.watch(bodies, 0.1)
	for body: PlayerBody in bodies:
		body.movement_state = MovementStep.Move.SWIM
	keeper.watch(bodies, 0.1)


func test_the_keeper_stands_only_where_there_are_yachts() -> void:
	var keeper: SunkenVaults = _keeper()
	assert_not_null(keeper)
	if keeper == null:
		return
	keeper.set_physics_process(false)
	assert_eq(keeper.ids, YACHTS, "in the order of their ids")
	assert_eq(keeper.picks, 3)
	assert_eq(keeper.left(), 3)
	assert_eq(keeper.get_child_count(), 6, "a look over each")
	ChainVariants.pin(CHAIN, &"")
	var freighter: GeneratedIsland = IslandSource.reef_island(chain, INDEX, 1, catalog)
	assert_null(SunkenVaults.furnish(keeper.get_parent() as CoopSession, freighter.built, null, catalog), "none on the freighter")


func test_three_dives_open_three_yachts_and_bury_the_rest() -> void:
	var keeper: SunkenVaults = _keeper()
	keeper.set_physics_process(false)
	watch_signals(keeper)
	var body := _diver(keeper.spot(0))
	var bodies: Array[PlayerBody] = [body]
	_dive(keeper, bodies, 3.2)
	assert_eq(keeper.states[0], SunkenVaults.State.OPENED, "one dive at the hatch")
	assert_eq(keeper.left(), 2)
	assert_signal_emitted_with_parameters(keeper, "vault_opened", [YACHTS[0], 2])
	assert_eq(body.inventory.count_id(&"fins"), 1, "its goods in the diver's bag")
	assert_eq(body.inventory.count_id(&"wetsuit_top"), 1)
	_dive(keeper, bodies, 4.8)
	assert_eq(keeper.left(), 2, "an open yacht has nothing more")
	body.global_position = keeper.spot(1)
	_dive(keeper, bodies, 3.2)
	assert_eq(keeper.left(), 1)
	assert_eq(body.inventory.count_id(&"canned_food"), 3)
	assert_signal_not_emitted(keeper, "rest_buried")
	body.global_position = keeper.spot(4)
	_dive(keeper, bodies, 3.2)
	assert_eq(keeper.left(), 0)
	assert_signal_emit_count(keeper, "rest_buried", 1)
	for k: int in [2, 3, 5]:
		assert_eq(keeper.states[k], SunkenVaults.State.BURIED, "%s is under the sand" % keeper.ids[k])
	body.global_position = keeper.spot(3)
	_dive(keeper, bodies, 4.8)
	assert_eq(keeper.states[3], SunkenVaults.State.BURIED, "and nobody opens it")
	assert_eq(body.inventory.count_id(&"tabla_surf"), 0)


func test_a_dive_by_the_bow_or_the_stern_works_at_the_hatch() -> void:
	var keeper: SunkenVaults = _keeper()
	keeper.set_physics_process(false)
	for side: float in [-1.0, 1.0]:
		assert_eq(keeper.in_reach(keeper.spot(0) + Vector2(side * 2.4 * CreatureNav.TILE, 0.0)), 0, "beside the hull they see")
	assert_eq(keeper.in_reach(keeper.spot(0) + Vector2(3.0 * CreatureNav.TILE, 0.0)), -1, "clear of it")


func test_a_short_dive_a_far_one_and_a_swim_open_nothing() -> void:
	var keeper: SunkenVaults = _keeper()
	keeper.set_physics_process(false)
	var body := _diver(keeper.spot(0))
	var bodies: Array[PlayerBody] = [body]
	_dive(keeper, bodies, 2.0)
	assert_eq(keeper.spent_s(body), 0.0, "coming up starts the next from nothing")
	_dive(keeper, bodies, 2.0)
	body.global_position = keeper.spot(0) + Vector2(3.0 * CreatureNav.TILE, 0.0)
	_dive(keeper, bodies, 4.8)
	body.global_position = keeper.spot(0)
	body.movement_state = MovementStep.Move.SWIM
	for i: int in 50:
		keeper.watch(bodies, 0.1)
	assert_eq(keeper.opened_count(), 0)


func test_the_partys_dives_add_up_and_never_pass_three() -> void:
	var keeper: SunkenVaults = _keeper()
	keeper.set_physics_process(false)
	var bodies: Array[PlayerBody] = []
	for k: int in 4:
		bodies.append(_diver(keeper.spot(k)))
	_dive(keeper, bodies, 3.2)
	assert_eq(keeper.opened_count(), 3, "four divers at once: three yachts")
	assert_eq(keeper.states.count(SunkenVaults.State.BURIED), 3)


func test_what_does_not_fit_floats_up_beside_the_diver() -> void:
	var keeper: SunkenVaults = _keeper()
	keeper.set_physics_process(false)
	var session := keeper.get_parent() as CoopSession
	var body := _diver(keeper.spot(3))
	while body.inventory.add(&"hardwood", 1) > 0:
		pass
	var held: int = body.inventory.count_id(&"tabla_surf")
	_dive(keeper, [body] as Array[PlayerBody], 3.2)
	assert_eq(body.inventory.count_id(&"tabla_surf"), held, "no room for the board")
	var floating: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"tabla_surf":
			floating += item.count
	assert_eq(floating, 1, "so it floats up")


func test_the_lines_name_the_yacht_and_count_what_is_left() -> void:
	var keeper: SunkenVaults = _keeper()
	keeper.set_physics_process(false)
	keeper.states[3] = SunkenVaults.State.OPENED
	assert_eq(keeper.opened_line(3, "es"), "¡Cedió la escotilla del «Miss Hialeah»! Al banco le quedan 2.")
	keeper.states[2] = SunkenVaults.State.OPENED
	assert_string_contains(keeper.opened_line(2, "es"), "uno más")
	assert_string_contains(keeper.opened_line(2, "en"), "\"Zero Taxes\"")
	keeper.states[1] = SunkenVaults.State.OPENED
	keeper.states[0] = SunkenVaults.State.BURIED
	assert_string_contains(keeper.opened_line(1, "es"), "tapó los otros yates")


func test_each_state_has_its_frame() -> void:
	var seen: Array[int] = []
	for yacht: StringName in YACHTS:
		var vault: SunkenVaultData = (catalog.get_entry(&"pois", yacht) as PoiData).sunken_vault
		var shut: int = SunkenVaultLook.frame_for(vault, SunkenVaults.State.SHUT)
		var opened: int = SunkenVaultLook.frame_for(vault, SunkenVaults.State.OPENED)
		assert_eq(opened, shut + 6, "%s: the same hull, forced" % yacht)
		assert_false(seen.has(shut), "%s: a hull of its own" % yacht)
		seen.append(shut)
		assert_eq(SunkenVaultLook.frame_for(vault, SunkenVaults.State.BURIED), 12)
		assert_eq(vault.sheet.get_size(), Vector2(SunkenVaultLook.FRAME.x * 13.0, SunkenVaultLook.FRAME.y))


func test_each_yacht_is_as_long_as_the_people_who_dive_to_it_need() -> void:
	var sheet: Image = (catalog.get_entry(&"pois", YACHTS[0]) as PoiData).sunken_vault.sheet.get_image()
	var size := Vector2i(SunkenVaultLook.FRAME)
	for k: int in 12:
		var used: Rect2i = sheet.get_region(Rect2i(Vector2i(size.x * k, 0), size)).get_used_rect()
		assert_gte(used.size.x, 5 * 16, "frame %d: five people side by side" % k)
		assert_between(float(used.end.y), SunkenVaultLook.WATER_ROW + 4.0, SunkenVaultLook.FRAME.y, "frame %d: hull under its water line, for the water to fade" % k)
		if k < 6:
			assert_ne(sheet.get_region(Rect2i(Vector2i(size.x * k, 0), size)).get_data(), sheet.get_region(Rect2i(Vector2i(size.x * (k + 6), 0), size)).get_data(), "frame %d: opened it looks another" % k)


func test_a_solo_player_behind_a_yacht_is_seen_through_it() -> void:
	var keeper: SunkenVaults = _keeper()
	keeper.set_physics_process(false)
	var look := SunkenVaultLook.new()
	look.position = keeper.spot(0)
	add_child_autofree(look)
	look.bind(keeper, 0)
	assert_eq(look.hull.hframes, 13)
	assert_eq((look.hull.material as ShaderMaterial).get_shader_parameter(&"water_line_y"), SunkenVaultLook.WATER_Y)
	var through := look.hull.get_node(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_eq(through.points_behind().size(), 0, "nobody there: whole")
	var body := _diver(keeper.spot(0) + Vector2(0.0, -20.0))
	assert_eq(through.points_behind().size(), 1, "a swimmer on its far side")
	body.global_position = keeper.spot(0) + Vector2(0.0, 12.0)
	assert_eq(through.points_behind().size(), 0, "in front of it")


# --- the watch and the errands ---------------------------------------------------------------------

func test_yuniors_watch_lies_by_the_blue_raft_only_among_the_yachts() -> void:
	var found: bool = false
	for page: FoundPage in FoundPageTable.standard().pages:
		if page.item_id == &"reloj_del_tio" and page.poi_id == &"balsa_del_hijo":
			found = true
			assert_eq(page.variant_id, YATES, "on the freighter the drowned man has it")
			assert_eq(page.while_flag, &"companion_yunior_alive")
	assert_true(found)
