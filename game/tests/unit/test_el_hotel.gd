extends GutTest
## el-hotel: the storm key's half-built hotel, the pure rules (island-generation "A chain variant's own
## POIs and routes", "The half-built hotel", "The resort's pool"; crafting-inventory "Pool water and
## boiled water", "An item names the word its sticks prompt says"; art-pass "A shelter drawn per chain
## variant", "The resort's art"; ui-shell "The pool's prompt"). The storm key lists the hotel; a
## variant that lists POIs and routes adds them to a copy of the chain, required, and a standard storm
## key is the island it always was; the hotel stands in the house's place with its roofed floor, the
## pool and the generator shed besides the chain's POIs, its route table holds the almendrón and the
## board, and the island draws the hotel's shell; the pool is endless and gives the next cup at once;
## pool water quenches but may make the drinker sick and never revives, boiled on a fire's sticks (the
## sticks say "Hervir:") it is safe and revives like the rain cup. The 1-player run through the shell is
## in test_el_hotel_solo.gd, the networked one in test_el_hotel_net.gd.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at
# exit (the two name each other), as test_a_la_brasa.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HOTEL_SHELL_SCENE: String = "res://scenes/art/hotel_shell.tscn"
const T := DataEnums.Terrain
const M := DataEnums.Meter
const ST := DataEnums.Status
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHELL: StringName = &"hotel_a_medio_hacer"
const POOL: StringName = &"piscina"
const SHED: StringName = &"planta_electrica"
const HOUSE: StringName = &"casa_de_la_familia"
const POOL_WATER: StringName = &"agua_de_piscina"
const BOILED: StringName = &"agua_hervida"
const INDEX: int = 5
const LINE_ES: String = "¡Un hotel a medio hacer! Si aguantó tanto ciclón, aguanta otro con nosotros adentro."
const LINE_EN: String = "A half-built hotel! If it's stood this many hurricanes, it'll stand one more with us inside."
## Run seeds whose storm key at island 5 draws the hotel, and the standard (ChainVariants.pick on the
## shipped weights; the tests below check them).
const HOTEL_SEED: int = 2
const STANDARD_SEED: int = 1
## The seeds the generation cases walk.
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]

var catalog: ContentCatalog
var chain: ChainData
var _hotels: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	EffectApplier.roll = Callable()
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


# The storm key at island 5 for `seed_value` with the hotel pinned (kept for the file's cases).
func _hotel(seed_value: int) -> GeneratedIsland:
	if not _hotels.has(seed_value):
		ChainVariants.pin(CHAIN, HOTEL)
		_hotels[seed_value] = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		ChainVariants.unpin_all()
	return _hotels[seed_value]


func _item(id: StringName) -> ItemData:
	return catalog.get_entry(&"items", id) as ItemData


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _ids(list: Array[ChainRouteEntryData]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for row: ChainRouteEntryData in list:
		ids.append(row.route_id)
	return ids


static func _effect(item: ItemData, kind: EffectData.Kind) -> EffectData:
	for use: ItemUseData in item.uses:
		for effect: EffectData in use.effects:
			if effect.kind == kind:
				return effect
	return null


# --- the variant ---------------------------------------------------------------------------------

func test_the_storm_key_lists_the_hotel() -> void:
	assert_not_null(chain, "the chain loads")
	if chain == null:
		return
	assert_eq(chain.variant_weight, 1.0, "the standard keeps weight 1")
	assert_eq(chain.variants.size(), 1, "one variant")
	var hotel: ChainVariantData = chain.variant(HOTEL)
	assert_not_null(hotel, "the hotel is listed")
	if hotel == null:
		return
	assert_almost_eq(hotel.weight, 0.5, 0.0001)
	assert_eq(hotel.name_es, "El hotel a medio hacer")
	assert_eq(hotel.name_en, "The half-built hotel")
	assert_false(hotel.description_es.is_empty() or hotel.description_en.is_empty(), "its own lore")
	assert_eq(hotel.signature_poi_id, SHELL, "the shell in the house's place")
	assert_eq(hotel.poi_ids, [POOL, SHED] as Array[StringName], "the pool and the generator shed")
	assert_eq(_ids(hotel.routes), [&"almendron", &"tabla"] as Array[StringName], "the almendrón and the board")
	for row: ChainRouteEntryData in hotel.routes:
		assert_true(row.starter_required, "%s: dropped when its starter finds no place" % row.route_id)
		assert_false(row.hint_es.is_empty() or row.hint_en.is_empty(), "%s: its hint at the hotel" % row.route_id)
		# rutas-claras: a found route's hint shows two rows at a time, two pages at most.
		for each: String in [row.hint_es, row.hint_en]:
			assert_lte(RouteWords.pages_of(each).size(), 2, "%s: its hint takes at most two pages: %s" % [row.route_id, " / ".join(RouteWords.pages_of(each))])
	assert_almost_eq(hotel.routes[0].weight, 0.8, 0.0001, "the almendrón at 0.8")
	assert_almost_eq(hotel.routes[1].weight, 1.0, 0.0001, "the board at 1.0")
	assert_eq(hotel.routes[0].starter_poi_id, &"almendron_varado")
	assert_eq(hotel.routes[1].starter_poi_id, &"caseta_alquiler")
	assert_eq(hotel.route_count, Vector2i(3, 4), "one more route than the standard")
	for id: StringName in [SHELL, POOL, SHED, &"almendron_varado", &"caseta_alquiler"]:
		assert_true(hotel.poi_walk_s.has(id), "a walk band for %s" % id)
	assert_eq(hotel.poi_walk_s[SHELL], chain.poi_walk_s[HOUSE], "the shell is as far as the house")
	assert_eq(hotel.absent_npc_ids, [&"rosita"] as Array[StringName], "nobody calls the party in")
	assert_eq(hotel.broken_poi_ids, [] as Array[StringName], "nothing is broken")
	assert_true(hotel.changes_generation())
	assert_eq(ContentValidator.validate(catalog), PackedStringArray(), "every name it gives is known")


func test_a_variant_built_in_code_reads_its_own_pois_and_routes() -> void:
	var made := ChainVariantData.new()
	made.id = &"prueba"
	assert_false(made.changes_generation(), "nothing listed: the chain's generation")
	made.route_count = Vector2i(1, 1)
	assert_true(made.changes_generation(), "a route count of its own")
	made.route_count = Vector2i.ZERO
	made.poi_ids = [&"uvero"] as Array[StringName]
	assert_true(made.changes_generation(), "a POI of its own")
	made.poi_ids = [] as Array[StringName]
	var row := ChainRouteEntryData.new()
	row.route_id = &"almendron"
	row.starter_poi_id = &"almendron_varado"
	made.routes = [row] as Array[ChainRouteEntryData]
	assert_true(made.changes_generation(), "a route of its own")
	assert_eq(made.get_reference_fields().get(&"poi_ids", &""), &"pois", "its POIs are checked against the catalog")


func test_the_hotel_draws_about_one_storm_key_in_three() -> void:
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var picked: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		if picked != null:
			assert_eq(picked.id, HOTEL)
			drawn += 1
	assert_between(drawn, 100, 168, "the hotel on 25%% to 42%% of 400 runs (%d)" % drawn)
	assert_eq(ChainVariants.pick(chain, INDEX, HOTEL_SEED), chain.variant(HOTEL), "seed %d draws the hotel" % HOTEL_SEED)
	assert_null(ChainVariants.pick(chain, INDEX, STANDARD_SEED), "seed %d draws the standard" % STANDARD_SEED)
	# The storm tests that land at island 2 on seed 1 meet the hotel, so those that need the family pin
	# the standard.
	assert_eq(ChainVariants.pick(chain, 2, STANDARD_SEED), chain.variant(HOTEL), "seed %d at island 2 draws the hotel" % STANDARD_SEED)
	for index: int in range(1, 7):
		assert_null(ChainVariants.pick(chain, index, 0), "seed 0, island %d: as drawn" % index)


func test_generating_adds_the_variants_pois_and_routes_to_a_copy() -> void:
	var hotel: ChainVariantData = chain.variant(HOTEL)
	var made: ChainData = ChainVariants.generating(chain, hotel)
	assert_ne(made, chain, "a copy")
	assert_eq(made.id, CHAIN, "with the chain's id")
	assert_eq(made.signature_poi_id, SHELL)
	var guaranteed: Array[StringName] = [POOL, SHED]
	guaranteed.append_array(chain.guaranteed_poi_ids)
	assert_eq(made.guaranteed_poi_ids, guaranteed, "the variant's POIs, then the chain's")
	assert_eq(made.poi_count, chain.poi_count + Vector2i(2, 2), "two more POIs at both ends")
	assert_eq(_ids(made.routes), [&"raft", &"tarp_sail", &"wreck_repair", &"almendron", &"tabla"] as Array[StringName], "the chain's routes, then the variant's")
	assert_eq(made.route_count, Vector2i(3, 4))
	assert_eq(made.poi_walk_s[POOL], hotel.poi_walk_s[POOL], "the variant's bands")
	assert_eq(made.poi_walk_s[&"casuarinas"], chain.poi_walk_s[&"casuarinas"], "and the chain's others")
	# The chain itself is untouched.
	assert_eq(chain.signature_poi_id, HOUSE)
	assert_eq(chain.guaranteed_poi_ids, [&"casuarinas", &"campo_de_restos", &"flotsam_line"] as Array[StringName])
	assert_eq(chain.poi_count, Vector2i(4, 5))
	# el-bote-amarrado (2026-12-15): the chain's table holds the family's boat too, and its count rose by
	# that guaranteed row; the hotel's copy leaves the boat out (its list above is the one it had).
	assert_eq(_ids(chain.routes), [&"raft", &"tarp_sail", &"wreck_repair", &"bote_familia"] as Array[StringName])
	assert_eq(chain.route_count, Vector2i(3, 4))
	assert_eq(hotel.absent_route_ids, [&"bote_familia"] as Array[StringName], "the family is not there")
	assert_eq(ChainVariants.generating(chain, null), chain, "the standard: the chain itself")
	# A variant that adds nothing keeps the chain's tables as they were: the quarry.
	var rock := catalog.get_entry(&"chains", &"rock_colony") as ChainData
	var quarry: ChainData = ChainVariants.generating(rock, rock.variant(&"cantera"))
	assert_eq(quarry.guaranteed_poi_ids, rock.guaranteed_poi_ids, "the quarry's guaranteed POIs are the rock's")
	assert_eq(quarry.poi_count, rock.poi_count)
	assert_eq(quarry.routes, rock.routes, "and its routes")
	assert_eq(quarry.route_count, rock.route_count)


func test_a_variant_adds_no_poi_twice() -> void:
	var twice := ChainVariantData.new()
	twice.id = &"dos_veces"
	twice.signature_poi_id = SHELL
	twice.poi_ids = [&"casuarinas", SHELL, POOL, POOL, &""] as Array[StringName]
	var made: ChainData = ChainVariants.generating(chain, twice)
	assert_eq(made.guaranteed_poi_ids, [POOL, &"casuarinas", &"campo_de_restos", &"flotsam_line"] as Array[StringName], "the pool once; the grove and the signature are there already")
	assert_eq(made.poi_count, chain.poi_count + Vector2i(1, 1), "one POI more")


func test_the_hotel_stands_in_the_houses_place_with_the_pool_and_the_shed() -> void:
	var made: ChainData = ChainVariants.generating(chain, chain.variant(HOTEL))
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _hotel(seed_value)
		var layout: IslandLayoutData = island.layout
		var built: IslandLayout = island.built
		assert_false(island.fallback, "seed %d: generated, not the fallback" % seed_value)
		assert_eq(IslandValidator.check(made, built, island.pois, catalog), PackedStringArray(), "seed %d: every POI in its band" % seed_value)
		assert_eq(ChainVariants.variant_id(layout), HOTEL, "seed %d: the hotel" % seed_value)
		assert_eq(IslandSource.source_id(layout), CHAIN, "seed %d: it keeps its chain id" % seed_value)
		assert_eq(layout.get_display_name("es"), "El hotel a medio hacer")
		for id: StringName in [SHELL, POOL, SHED]:
			assert_true(layout.poi_cells.has(id), "seed %d: %s stands" % [seed_value, id])
		assert_false(layout.poi_cells.has(HOUSE), "seed %d: no family's house" % seed_value)
		for id: StringName in [&"casuarinas", &"campo_de_restos"]:
			assert_true(layout.poi_cells.has(id), "seed %d: %s stays" % [seed_value, id])
		var placed: Array[StringName] = []
		for poi: Dictionary in island.pois:
			placed.append(poi["id"])
		assert_has(placed, &"flotsam_line", "seed %d: the flotsam line stays" % seed_value)
		assert_has(layout.route_ids, &"raft", "seed %d: the raft" % seed_value)
		assert_has(layout.route_ids, &"tarp_sail", "seed %d: the tarp sail" % seed_value)
		assert_between(layout.route_ids.size(), 2, 4, "seed %d: three or four routes, two if a starter finds no place" % seed_value)
		if not layout.poi_cells.has(SHELL) or not layout.poi_cells.has(POOL):
			continue
		var shell: Vector2i = layout.poi_cells[SHELL]
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				assert_true(built.shelter_cells.has(shell + Vector2i(dx, dy)), "seed %d: the shell's floor is roofed at %s" % [seed_value, shell + Vector2i(dx, dy)])
		assert_eq(built.terrain.terrain_at(layout.poi_cells[POOL]), T.SCRUB, "seed %d: the pool on the scrub" % seed_value)
		var cups: int = 0
		var drums: int = 0
		var jugs: int = 0
		for pickup: Dictionary in built.pickups:
			if pickup["item_id"] == POOL_WATER:
				cups += int(pickup["count"])
			if pickup["group"] == SHED:
				assert_lte(_chebyshev(pickup["cell"], layout.poi_cells[SHED]), 2, "seed %d: the shed's loot by the shed" % seed_value)
				if pickup["item_id"] == &"tanque_55":
					drums += int(pickup["count"])
				elif pickup["item_id"] == &"bidon":
					jugs += int(pickup["count"])
			assert_ne(pickup["group"], SHELL, "seed %d: the shell lays nothing" % seed_value)
		assert_eq(cups, 0, "seed %d: the pool's water is drawn, not laid" % seed_value)
		assert_between(drums, 2, 4, "seed %d: two to four drums" % seed_value)
		assert_between(jugs, 1, 2, "seed %d: one or two fuel jugs" % seed_value)


func test_forty_hotels_generate_without_the_fallback() -> void:
	var made: ChainData = ChainVariants.generating(chain, chain.variant(HOTEL))
	var attempts: int = 0
	var offered: Dictionary[StringName, int] = {}
	ChainVariants.pin(CHAIN, HOTEL)
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		attempts += island.attempts
		assert_false(island.fallback, "seed %d: no fallback" % seed_value)
		assert_eq(IslandValidator.check(made, island.built, island.pois, catalog), PackedStringArray(), "seed %d: inside the bands" % seed_value)
		for id: StringName in island.layout.route_ids:
			offered[id] = offered.get(id, 0) + 1
	ChainVariants.unpin_all()
	assert_lt(attempts, 80, "under two attempts an island (%d for 40)" % attempts)
	assert_gt(offered.get(&"almendron", 0), 0, "the almendrón comes up")
	assert_gt(offered.get(&"tabla", 0), 0, "and the board")
	gut.p("40 hotels: %d attempts, routes %s" % [attempts, offered])


func test_the_hotel_line_and_its_pois_read_back_with_the_same_hash() -> void:
	var island: GeneratedIsland = _hotel(HOTEL_SEED)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_string_contains(text, "\nchain %s\nvariant %s\n" % [CHAIN, HOTEL], "the variant line after the chain")
	assert_eq(text.sha256_text(), island.island_hash, "the hash is the text's")
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(parsed, "the text reads")
	if parsed == null:
		return
	assert_eq(ChainVariants.variant_id(parsed), HOTEL)
	for id: StringName in [SHELL, POOL, SHED]:
		assert_eq(parsed.poi_cells.get(id, Vector2i(-1, -1)), island.layout.poi_cells[id], "%s where it stood" % id)
	assert_eq(IslandLayoutWriter.write(parsed), text, "the same text, so the same hash")


func test_a_standard_storm_key_is_the_island_it_was() -> void:
	ChainVariants.pin(CHAIN, &"")
	for seed_value: int in range(1, 41):
		var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
		var plain: GeneratedIsland = ParajeDresser.generated(IslandGenerator.generate(seed_value, INDEX, chain, catalog), chain.parajes, seed_value, INDEX, catalog)
		assert_eq(island.island_hash, plain.island_hash, "seed %d: the same text as with no variant" % seed_value)
		assert_true(island.layout.poi_cells.has(HOUSE), "seed %d: the family's house stands" % seed_value)
		assert_false(IslandLayoutWriter.write(island.layout).contains("\nvariant "), "seed %d: no variant line" % seed_value)
	ChainVariants.unpin_all()
	# Unpinned, a seed that draws the standard is that island too.
	var drawn: GeneratedIsland = IslandSource.reef_island(chain, INDEX, STANDARD_SEED, catalog)
	assert_true(drawn.layout.poi_cells.has(HOUSE), "seed %d draws the family's key" % STANDARD_SEED)


# --- the shelter ---------------------------------------------------------------------------------

func test_the_shells_roof_shelters_and_the_island_draws_the_hotel() -> void:
	var island: GeneratedIsland = _hotel(HOTEL_SEED)
	var layout: IslandLayoutData = island.layout
	var built: IslandLayout = island.built
	var shell_poi := catalog.get_entry(&"pois", SHELL) as PoiData
	assert_eq(shell_poi.category, PoiData.Category.SHELTER)
	assert_eq(shell_poi.shade_tiles, 1, "a roofed floor of three by three")
	assert_true(shell_poi.features.has(PoiData.Feature.STORM_SHELTER), "it shelters from the hurricane")
	assert_false(shell_poi.features.has(PoiData.Feature.BED), "no bed")
	assert_eq(shell_poi.loot.size(), 0, "no cups, no coconuts")
	assert_true(shell_poi.stands)
	assert_eq(shell_poi.rows_behind, 4, "two floors drawn behind the roofed floor")
	var house := catalog.get_entry(&"pois", HOUSE) as PoiData
	assert_eq(shell_poi.anchor_terrain, house.anchor_terrain, "the house's ground")
	assert_eq(shell_poi.anchor_min_water_tiles, house.anchor_min_water_tiles, "as far back from the water")
	var shell: Vector2i = layout.poi_cells.get(SHELL, Vector2i(-1, -1))
	assert_gte(shell.x, 0, "the shell stands")
	var block: Array[Vector2i] = SandbarIsland.shelter_block(built, catalog)
	assert_eq(block.size(), 9, "the shell's floor")
	for cell: Vector2i in block:
		assert_lte(_chebyshev(cell, shell), 1, "%s under the shell" % cell)
	var art: PackedScene = ShelterArtData.standard().shelter_of(layout)
	assert_not_null(art, "the island draws a shelter")
	if art != null:
		assert_eq(art.resource_path, HOTEL_SHELL_SCENE, "the hotel's shell, not the family's house")
	assert_true(ShelterArtData.standard().hut_shade_for(layout.id, CHAIN), "its roofed floor takes the hut's shade")
	ChainVariants.pin(CHAIN, &"")
	var standard: GeneratedIsland = IslandSource.reef_island(chain, INDEX, HOTEL_SEED, catalog)
	ChainVariants.unpin_all()
	assert_eq(ShelterArtData.standard().shelter_of(standard.layout).resource_path, "res://scenes/art/casa_familia.tscn", "the standard draws the family's house")
	var lighthouse := catalog.get_entry(&"chains", &"lighthouse_caridad") as ChainData
	ChainVariants.pin(&"lighthouse_caridad", &"apagado")
	var dark: GeneratedIsland = IslandSource.reef_island(lighthouse, 4, 1, catalog)
	ChainVariants.unpin_all()
	assert_eq(ChainVariants.variant_id(dark.layout), &"apagado", "the dark lighthouse")
	assert_eq(ShelterArtData.standard().shelter_of(dark.layout).resource_path, "res://scenes/art/casa_farero_cerrada.tscn", "its own building: the keeper's house shut up")
	dark.layout.set_meta(ChainVariants.META, &"sin_casa")
	assert_eq(ShelterArtData.standard().shelter_of(dark.layout).resource_path, "res://scenes/art/casa_farero.tscn", "a variant with no building of its own: its chain's")
	assert_eq(ShelterArtData.variant_key(CHAIN, HOTEL), &"storm_family:hotel")


func test_the_shell_draws_on_its_own_floor_when_a_car_roofs_cells_too() -> void:
	var seen: bool = false
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _hotel(seed_value)
		var built: IslandLayout = island.built
		if built.shelter_cells.size() <= 9:
			continue
		seen = true
		var shell: Vector2i = island.layout.poi_cells[SHELL]
		var block: Array[Vector2i] = SandbarIsland.shelter_block(built, catalog)
		assert_eq(block.size(), 9, "seed %d: the shell's floor alone" % seed_value)
		for cell: Vector2i in block:
			assert_lte(_chebyshev(cell, shell), 1, "seed %d: %s under the shell" % [seed_value, cell])
	assert_true(seen, "a seed whose beached car or rental shack roofs cells of its own")
	# A handmade island with no standing shelter POI: every shelter cell, as before.
	var sandbar := IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	assert_eq(SandbarIsland.shelter_block(sandbar, catalog), sandbar.shelter_cells, "the sandbar's lean-to")


func test_the_resorts_art_is_listed() -> void:
	var shell_scene := load(HOTEL_SHELL_SCENE) as PackedScene
	assert_not_null(shell_scene)
	if shell_scene != null:
		var node := shell_scene.instantiate() as Sprite2D
		assert_not_null(node, "a sprite")
		if node != null:
			assert_true(node.is_in_group(&"art_view"), "drawing only")
			assert_eq(node.texture.get_size(), Vector2(128, 144), "its floors at a person's size")
			assert_eq(node.offset, Vector2(-64, -144), "standing on the roofed floor's north edge")
			node.free()
	var pool := catalog.get_entry(&"pois", POOL) as PoiData
	assert_not_null(pool.fitting_frames, "the pool draws its own frames")
	for look: StringName in [Well.LOOK_UP, Well.LOOK_DOWN]:
		assert_true(pool.fitting_frames.has_animation(look), "the pool's %s look" % look)
	var shed_look: DecorLook = DecorArtData.standard().look_for(SHED, T.SCRUB)
	assert_not_null(shed_look, "the shed's decor")
	if shed_look != null:
		assert_true(shed_look.upright, "it stands among the actors")
	for id: StringName in [POOL_WATER, BOILED]:
		assert_not_null(_item(id).sprite, "%s has its icon" % id)


# --- the pool ------------------------------------------------------------------------------------

# The pool's fitting set up with no session, as the host keeps it.
func _pool() -> Well:
	var well: Well = autofree(Well.new())
	well.setup(null, catalog.get_entry(&"pois", POOL) as PoiData)
	return well


func test_the_pool_is_endless_and_gives_the_next_cup_at_once() -> void:
	var pool := catalog.get_entry(&"pois", POOL) as PoiData
	assert_eq(pool.water_item_id, POOL_WATER)
	assert_eq(pool.water_capacity_cups, 0, "endless")
	assert_eq(pool.seconds_per_cup, 0.0, "no wait")
	assert_true(pool.stands)
	assert_true(pool.is_drawn_water(), "drawn at the pool")
	assert_true(PoiFittings.is_well(pool))
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(3, 10))
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)
	var well := _pool()
	var words := HudText.load_default()
	assert_eq(well.prompt_id_for(body), Well.PROMPT_DRAW)
	assert_eq(words.prompt_verb(Well.PROMPT_DRAW, "es"), "Sacar agua")
	assert_eq(well.prompt_target(body, "es"), "de la piscina")
	assert_eq(words.prompt_verb(Well.PROMPT_DRAW, "en"), "Draw water")
	assert_eq(well.prompt_target(body, "en"), "from the pool")
	assert_eq(well.hold_time_for(body), Well.HOLD_S, "a 1 s hold a cup")
	assert_eq(well.frames(), pool.fitting_frames, "drawn as the pool")
	for cup: int in 40:
		well.interacted.emit(body)
		assert_eq(body.inventory.count_id(POOL_WATER), 1, "cup %d taken" % (cup + 1))
		for index: int in body.inventory.slots.size():
			body.inventory.take_stack(index)
		assert_true(well.bucket_up, "cup %d: the next at once" % (cup + 1))
	assert_eq(well.drawn, 40)
	assert_false(well.is_dry(), "never dry")
	assert_eq(well.look(), Well.LOOK_UP)
	assert_eq(well.prompt_id_for(body), Well.PROMPT_DRAW, "still offered")


func test_a_full_bag_takes_nothing_from_the_pool() -> void:
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(3, 10))
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)
	while body.inventory.add(&"driftwood", 1) > 0:
		pass
	assert_ne(body.inventory.room_for(POOL_WATER), Inventory.Room.ROOM_OK, "no room for a cup")
	var well := _pool()
	well.interacted.emit(body)
	assert_eq(body.inventory.count_id(POOL_WATER), 0)
	assert_eq(well.drawn, 0, "nothing drawn")
	assert_true(well.bucket_up, "the pool is as it was")


# --- pool water and boiled water -----------------------------------------------------------------

func test_the_cups_numbers_are_data() -> void:
	var raw := _item(POOL_WATER)
	var boiled := _item(BOILED)
	assert_not_null(raw)
	assert_not_null(boiled)
	if raw == null or boiled == null:
		return
	assert_eq(raw.name_es, "Vaso de agua de piscina")
	assert_eq(raw.name_en, "Pool water cup")
	assert_eq(boiled.name_es, "Vaso de agua hervida")
	assert_eq(boiled.name_en, "Boiled water cup")
	for item: ItemData in [raw, boiled]:
		assert_eq(item.stack_size, 4, "%s: 4 to a slot" % item.id)
		assert_almost_eq(item.weight, 0.5, 0.0001, "%s weighs half a kilo" % item.id)
		assert_true(item.tags.has(DataEnums.ItemTag.WATER), "%s is water" % item.id)
		var drink: EffectData = _effect(item, EffectData.Kind.METER_ADD)
		assert_not_null(drink, "%s quenches" % item.id)
		if drink != null:
			assert_eq(drink.meter, M.THIRST)
			assert_eq(drink.amount, 25.0, "%s: the rain cup's 25" % item.id)
	assert_eq(raw.cooks_into, BOILED, "boiled on the sticks")
	assert_eq(raw.cook_time_s, 20.0)
	assert_eq(raw.cook_prompt_id, &"boil_put")
	assert_true(boiled.cooks_into.is_empty(), "boiled once")
	var sick: EffectData = _effect(raw, EffectData.Kind.APPLY_STATUS)
	assert_not_null(sick, "it may make you sick")
	if sick != null:
		assert_eq(sick.status, ST.POISON, "the raw meat's sickness")
		assert_eq(sick.amount, -20.0)
		assert_eq(sick.duration_s, 30.0)
		assert_almost_eq(sick.chance, 0.5, 0.0001, "half the time")
	assert_null(_effect(raw, EffectData.Kind.REVIVE), "pool water never stands anyone up")
	assert_null(_effect(boiled, EffectData.Kind.APPLY_STATUS), "boiled water is safe")
	assert_not_null(_effect(boiled, EffectData.Kind.REVIVE), "boiled water revives like the rain cup")
	var card := ItemCardText.build(raw, null, CrossingRig.make_session(self, 1).body(1), (load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning), HudText.load_default(), "es")
	assert_string_contains(card.text(), "A veces veneno", "the card says the risk")


# A solo session at rest, its lone player's bag empty.
func _solo() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var me := session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	return session


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


func test_raw_pool_water_quenches_and_may_make_the_drinker_sick() -> void:
	var session := _solo()
	var me := session.body(CoopSession.HOST_ID)
	me.meters.thirst = 50.0
	me.inventory.add(POOL_WATER, 2)
	EffectApplier.roll = func() -> float: return 0.0
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(me, POOL_WATER), 0, 0), "drunk")
	assert_almost_eq(me.meters.thirst, 75.0, 0.001, "25 thirst")
	assert_true(me.meters.has_status(ST.POISON), "the roll came up: sick")
	assert_almost_eq(me.meters.status_drain_per_s(ST.POISON), 20.0 / 30.0, 0.0001, "20 health over 30 s")
	me.meters.set_status(ST.POISON, false)
	EffectApplier.roll = func() -> float: return 0.95
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(me, POOL_WATER), 0, 0))
	assert_false(me.meters.has_status(ST.POISON), "this time it went down fine")
	assert_eq(me.inventory.count_id(POOL_WATER), 0)


func test_a_solo_last_stand_rises_on_boiled_water_not_on_pool_water() -> void:
	var session := _solo()
	var me := session.body(CoopSession.HOST_ID)
	me.meters.thirst = 30.0
	me.inventory.add(POOL_WATER, 1)
	me.inventory.add(BOILED, 1)
	me.meters.solo = true
	me.meters.downed_bonus_s = 30.0
	me.meters.add(M.HEALTH, -me.meters.health)
	assert_true(me.meters.last_stand, "a solo player at 0 health is in a last stand")
	var raw_plan := UsePlan.choose(me, _slot_of(me, POOL_WATER), session)
	assert_ne(raw_plan.reason, ItemUser.Reason.OK, "pool water has no reviving use")
	assert_false(session.use_for(CoopSession.HOST_ID, _slot_of(me, POOL_WATER), 0, 0), "refused in a last stand")
	assert_true(me.meters.last_stand, "still down")
	assert_eq(me.inventory.count_id(POOL_WATER), 1, "and it stays in the bag")
	var plan := UsePlan.choose(me, _slot_of(me, BOILED), session)
	assert_eq(plan.reason, ItemUser.Reason.OK)
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(me, BOILED), plan.use_index, 0))
	assert_false(me.meters.last_stand, "stood up")
	assert_almost_eq(me.meters.health, 30.0, 0.001, "at 30 health")
	assert_almost_eq(me.meters.thirst, 55.0, 0.001, "then the drink")
	assert_eq(me.inventory.count_id(BOILED), 0)


# --- the sticks ----------------------------------------------------------------------------------

func test_the_sticks_boil_pool_water_and_say_so() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position
	fire.roast.set_physics_process(false)
	fire.light()
	var sticks: Asador = fire.roast
	var words := HudText.load_default()
	body.inventory.add(POOL_WATER, 2)
	body.held_slot = _slot_of(body, POOL_WATER)
	assert_eq(sticks.point_prompt(body), &"boil_put", "the cup's own word")
	assert_eq(InteractPrompt.head_text(sticks.interactable, body, "E", words, "es"), "[E] Hervir: Vaso de agua de piscina")
	assert_eq(InteractPrompt.head_text(sticks.interactable, body, "E", words, "en"), "[E] Boil: Pool water cup")
	sticks.interactable.interacted.emit(body)
	assert_eq(sticks.count, 2, "both cups on the sticks")
	assert_eq(body.inventory.count_id(POOL_WATER), 0)
	sticks.advance(19.9)
	assert_false(sticks.cooked, "not yet")
	sticks.advance(0.2)
	assert_true(sticks.cooked, "boiled in 20 s")
	body.held_slot = -1
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_TAKE)
	assert_eq(InteractPrompt.head_text(sticks.interactable, body, "E", words, "es"), "[E] Quitar del fuego: Vaso de agua hervida")
	sticks.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(BOILED), 2, "two cups of boiled water")
	assert_eq(body.inventory.count_id(POOL_WATER), 0, "and no pool water")
	body.inventory.add(&"fish_raw", 1)
	body.held_slot = _slot_of(body, &"fish_raw")
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_PUT, "raw fish still roasts")
	assert_string_starts_with(InteractPrompt.head_text(sticks.interactable, body, "E", words, "es"), "[E] Asar: ")
	assert_eq(Asador.put_prompt_of(_item(&"fish_raw")), Asador.PROMPT_PUT)
	assert_eq(Asador.put_prompt_of(null), Asador.PROMPT_PUT)
