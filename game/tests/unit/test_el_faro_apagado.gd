extends GutTest
## el-faro-apagado: chain variants and the dark lighthouse, the pure rules (island-generation "Chain
## variants", "Every peer reads the same variant", "What a chain variant changes", "The dark
## lighthouse"). The lighthouse key lists its dark variant; the draw is the same every time, seed 0 is
## the standard, the weights hold over many seeds, a weight of 0 is never drawn and a test pin wins; a
## variant island keeps its ground and names its variant in one text line that reads back with the
## same hash, while a standard island's text has none; a variant the chain does not list does not
## read. The broken well is in test_el_faro_apagado_well.gd, the 1-player cases through the shell in
## test_el_faro_apagado_solo.gd and the networked ones in test_el_faro_apagado_net.gd.

const CHAIN: StringName = &"lighthouse_caridad"
const DARK: StringName = &"apagado"
## Run seeds whose lighthouse key at island 4 draws the dark variant, and the standard (computed with
## ChainVariants.pick on the shipped weights; the tests below check them).
const DARK_SEED: int = 5
const STANDARD_SEED: int = 1
const INDEX: int = 4

var catalog: ContentCatalog
var chain: ChainData


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func after_each() -> void:
	ChainVariants.unpin_all()


func test_the_lighthouse_lists_the_dark_lighthouse() -> void:
	assert_not_null(chain, "the chain loads")
	if chain == null:
		return
	assert_eq(chain.variant_weight, 1.0, "the standard keeps weight 1")
	assert_eq(chain.variants.size(), 1, "one variant")
	var dark: ChainVariantData = chain.variant(DARK)
	assert_not_null(dark, "the dark lighthouse is listed")
	if dark == null:
		return
	assert_almost_eq(dark.weight, 0.35, 0.0001)
	assert_eq(dark.name_es, "El faro a oscuras")
	assert_eq(dark.name_en, "The dark lighthouse")
	assert_false(dark.description_es.is_empty(), "its own lore")
	assert_false(dark.description_en.is_empty(), "and in English")
	assert_eq(dark.absent_npc_ids, [&"caridad"] as Array[StringName], "Caridad is not there")
	assert_eq(dark.broken_poi_ids, [&"lighthouse_well"] as Array[StringName], "the well is broken")
	assert_null(chain.variant(&""), "the empty id is the standard")
	assert_null(chain.variant(&"inventado"), "no such variant")


func test_the_landing_line_is_cuban_speech_in_both_languages() -> void:
	var dark: ChainVariantData = chain.variant(DARK)
	assert_eq(dark.landing_line("es"), "La casa del farero, allá pa'l {rumbo}, 'tá a oscuras... Ahí no queda nadie.")
	assert_eq(dark.landing_line("en"), "The lighthouse keeper's house, off to the {rumbo}, is dark... Nobody's left there.")
	for line: String in [dark.landing_line_es, dark.landing_line_en, dark.description_es]:
		assert_false(line.is_empty())
	var digits := RegEx.create_from_string("[0-9]")
	assert_null(digits.search(dark.landing_line_es), "no digits in speech")
	assert_null(digits.search(dark.landing_line_en), "no digits in speech")
	assert_string_contains(dark.landing_line_es, "'tá", "spoken contractions")


func test_the_draw_is_the_same_every_time() -> void:
	for seed_value: int in [DARK_SEED, STANDARD_SEED, 10, 15, 33]:
		var first: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		for again: int in 3:
			assert_eq(ChainVariants.pick(chain, INDEX, seed_value), first, "seed %d: the same draw" % seed_value)
	assert_eq(ChainVariants.pick(chain, INDEX, DARK_SEED), chain.variant(DARK), "seed %d draws the dark lighthouse" % DARK_SEED)
	assert_null(ChainVariants.pick(chain, INDEX, STANDARD_SEED), "seed %d draws the standard" % STANDARD_SEED)


func test_seed_zero_is_the_standard() -> void:
	for index: int in range(1, 7):
		assert_null(ChainVariants.pick(chain, index, 0), "island %d as drawn" % index)


func test_the_weights_hold_over_many_runs() -> void:
	var dark: int = 0
	for seed_value: int in range(1, 401):
		var drawn: ChainVariantData = ChainVariants.pick(chain, INDEX, seed_value)
		if drawn != null:
			assert_eq(drawn.id, DARK)
			dark += 1
	assert_between(dark, 80, 128, "the dark lighthouse on 20%% to 32%% of 400 runs (%d)" % dark)


func test_a_weight_of_zero_is_never_drawn() -> void:
	var never: ChainData = _made_chain(1.0, 0.0)
	var only: ChainData = _made_chain(0.0, 1.0)
	for seed_value: int in range(1, 101):
		assert_null(ChainVariants.pick(never, INDEX, seed_value), "seed %d: a variant of weight 0" % seed_value)
		var drawn: ChainVariantData = ChainVariants.pick(only, INDEX, seed_value)
		assert_true(drawn != null and drawn.id == &"otro", "seed %d: a standard of weight 0" % seed_value)
	var none: ChainData = _made_chain(1.0, 1.0)
	none.variants.clear()
	assert_null(ChainVariants.pick(none, INDEX, DARK_SEED), "no variants: the standard")
	assert_null(ChainVariants.pick(_made_chain(0.0, 0.0), INDEX, DARK_SEED), "no weight at all: the standard")


# A chain of the test's own (never the catalog's): the standard at `standard`, one variant `otro` at
# `weight`.
func _made_chain(standard: float, weight: float) -> ChainData:
	var made := ChainData.new()
	made.id = &"cayo_de_prueba"
	made.variant_weight = standard
	var listed := ChainVariantData.new()
	listed.id = &"otro"
	listed.weight = weight
	made.variants = [listed] as Array[ChainVariantData]
	return made


func test_a_pin_wins_and_unpinning_gives_the_seed_back() -> void:
	ChainVariants.pin(CHAIN, DARK)
	assert_true(ChainVariants.pinned())
	assert_eq(ChainVariants.pick(chain, INDEX, STANDARD_SEED), chain.variant(DARK), "pinned dark")
	assert_eq(ChainVariants.pick(chain, INDEX, 0), chain.variant(DARK), "even on seed 0")
	ChainVariants.pin(CHAIN, &"")
	assert_null(ChainVariants.pick(chain, INDEX, DARK_SEED), "pinned standard")
	ChainVariants.unpin_all()
	assert_false(ChainVariants.pinned())
	assert_eq(ChainVariants.pick(chain, INDEX, DARK_SEED), chain.variant(DARK), "the seed's own draw again")


func test_the_same_variant_after_the_cache_is_cleared() -> void:
	var first: IslandLayoutData = IslandSource.resolve(CHAIN, INDEX, DARK_SEED)["layout"]
	var again: IslandLayoutData = IslandSource.resolve(CHAIN, INDEX, DARK_SEED)["layout"]
	IslandSource.clear_cache()
	var fresh: IslandLayoutData = IslandSource.resolve(CHAIN, INDEX, DARK_SEED)["layout"]
	assert_eq(ChainVariants.variant_id(first), DARK)
	assert_eq(ChainVariants.variant_id(again), DARK)
	assert_eq(ChainVariants.variant_id(fresh), DARK, "the draw does not depend on the cache")
	assert_eq(IslandLayoutWriter.write(fresh), IslandLayoutWriter.write(first), "the same island")


func test_the_dark_island_keeps_the_ground_of_its_standard_twin() -> void:
	var dark: GeneratedIsland = IslandSource.reef_island(chain, INDEX, DARK_SEED, catalog)
	ChainVariants.pin(CHAIN, &"")
	var standard: GeneratedIsland = IslandSource.reef_island(chain, INDEX, DARK_SEED, catalog)
	assert_eq(ChainVariants.variant_id(dark.layout), DARK, "the seed draws it")
	assert_eq(ChainVariants.variant_id(standard.layout), &"", "pinned to the standard")
	assert_eq(dark.layout.rows, standard.layout.rows, "every row")
	assert_eq(dark.layout.poi_cells, standard.layout.poi_cells, "every standing POI")
	assert_eq(dark.layout.route_ids, standard.layout.route_ids, "every route")
	assert_eq(dark.layout.solo_spawn_glyph, standard.layout.solo_spawn_glyph, "the landing")
	assert_eq(dark.layout.coop_spawn_glyphs, standard.layout.coop_spawn_glyphs, "the landings")
	assert_eq(dark.built.pickups, standard.built.pickups, "every pick-up")
	assert_eq(dark.built.coop_spawns, standard.built.coop_spawns, "every landing cell")
	assert_eq(IslandSource.source_id(dark.layout), CHAIN, "it keeps its chain id")
	assert_eq(dark.layout.id, standard.layout.id, "and its island id")
	assert_eq(dark.layout.name_es, "El faro a oscuras", "the variant's name")
	assert_eq(dark.layout.name_en, "The dark lighthouse")
	assert_eq(standard.layout.name_es, "El cayo del faro", "the standard's name")
	assert_ne(dark.island_hash, standard.island_hash, "the text differs by its variant line")
	assert_eq(String(dark.layout.get_meta(IslandSource.ART_KEY_META, &"")), dark.island_hash, "the art key is the text's hash")


func test_the_variant_line_round_trips_with_the_same_hash() -> void:
	var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, DARK_SEED, catalog)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_eq(text.count("\nvariant "), 1, "one variant line")
	assert_string_contains(text, "\nchain %s\nvariant %s\n" % [CHAIN, DARK], "after the chain line")
	assert_eq(text.sha256_text(), island.island_hash, "the hash is the text's")
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	assert_not_null(parsed, "the text reads")
	if parsed == null:
		return
	assert_eq(ChainVariants.variant_id(parsed), DARK, "the variant reads back")
	assert_eq(parsed.name_es, "El faro a oscuras", "with its name")
	assert_eq(parsed.description_en, chain.variant(DARK).description_en, "and its lore")
	assert_eq(IslandLayoutWriter.write(parsed), text, "the same text, so the same hash")
	var from_text: IslandLayoutData = IslandSource.layout_from_text(text, catalog)
	assert_eq(ChainVariants.variant_id(from_text), DARK, "a client reads it from the host's text")
	assert_eq(ChainVariants.absent_npc_ids(from_text, catalog), [&"caridad"] as Array[StringName])
	assert_eq(ChainVariants.broken_poi_ids(from_text, catalog), [&"lighthouse_well"] as Array[StringName])


func test_a_standard_island_keeps_its_text_and_hash() -> void:
	var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, STANDARD_SEED, catalog)
	var plain: GeneratedIsland = ParajeDresser.generated(IslandGenerator.generate(STANDARD_SEED, INDEX, chain, catalog), chain.parajes, STANDARD_SEED, INDEX, catalog)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_false(text.contains("\nvariant "), "no variant line")
	assert_eq(island.island_hash, plain.island_hash, "the hash it had before variants")
	assert_eq(ChainVariants.variant_id(island.layout), &"")
	assert_null(ChainVariants.variant_of(island.layout, catalog))
	assert_eq(ChainVariants.absent_npc_ids(island.layout, catalog), [] as Array[StringName])
	assert_eq(ChainVariants.broken_poi_ids(island.layout, catalog), [] as Array[StringName])


func test_a_variant_the_chain_does_not_list_does_not_read() -> void:
	var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, DARK_SEED, catalog)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_null(IslandLayoutWriter.parse(text.replace("\nvariant apagado\n", "\nvariant inventado\n"), catalog), "a made-up variant")
	assert_null(IslandLayoutWriter.parse(text.replace("\nvariant apagado\n", "\nvariant apagado\nvariant apagado\n"), catalog), "two variant lines")
	assert_null(IslandLayoutWriter.parse(text.replace("\nvariant apagado\n", "\nvariant \n"), catalog), "an empty variant")
	assert_null(IslandLayoutWriter.parse(text.replace("\nvariant apagado\n", "\nvariant apagado otro\n"), catalog), "two words")


func test_the_well_has_a_broken_frame() -> void:
	var up: Texture2D = PropLook.frame_of(Well.ART, Well.LOOK_UP)
	var broken := PropLook.frame_of(Well.ART, Well.LOOK_BROKEN) as AtlasTexture
	assert_not_null(broken, "the well's frames draw it broken")
	if broken == null or up == null:
		return
	assert_eq(broken.get_size(), up.get_size(), "the same size as the bucket's frames")
	assert_eq(broken.region, Rect2(Vector2(up.get_width() * 2.0, 0.0), up.get_size()), "the sheet's third frame")
	var image: Image = broken.get_image()
	assert_false(image.is_invisible(), "something is drawn there")
