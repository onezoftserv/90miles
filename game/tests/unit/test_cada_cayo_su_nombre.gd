extends GutTest
## cada-cayo-su-nombre (island-generation "A reef's own name"; ui-shell "The way to the place"): each of the
## reef's shapes has a name and a landing line in both languages, said in the island's own voice and
## short enough to read; the name is not in the island's text, so its hash is as it was; a variant keeps
## its own; and the way the line names brings the empty raft into the picture. Landing with exactly
## 1 player, offline, is in test_una_vez_por_viaje_solo.gd.

const REEF: StringName = &"reef_traps"
const PA_DONDE: GDScript = preload("res://tests/unit/test_pa_donde_queda_solo.gd")
## The rows a landing line may take over a player's head.
const MAX_ROWS: int = 5
## Tiles of the picture above and below the player.
const VIEW_UP: float = 11.0


func after_each() -> void:
	ChainVariants.unpin_all()


func _chain() -> ChainData:
	return GameState.content.get_entry(&"chains", REEF) as ChainData


func test_every_shape_has_a_name_and_a_line() -> void:
	var names: Dictionary[String, bool] = {}
	var digits := RegEx.create_from_string("[0-9]")
	for row: IslandShapeRow in IslandShapes.rows_of(REEF):
		assert_false(row.name_es.is_empty() or row.name_en.is_empty(), "%s has a name" % row.id)
		names[row.name_es] = true
		for line: String in [row.landing_line("es"), row.landing_line("en")]:
			assert_string_contains(line, VariantWatch.HEADING, "%s says which way its raft lies" % row.id)
			assert_null(digits.search(line), "no digits in speech")
			assert_lte(SignNote.wrap_count(line), MAX_ROWS, line)
		assert_ne(row.landing_line("es"), row.landing_line("en"))
		assert_not_null(GameState.content.get_entry(&"pois", row.landing_poi_id), "%s points at a place" % row.id)
	assert_eq(names.size(), IslandShapes.rows_of(REEF).size(), "no two shapes share a name")


func test_the_name_leaves_the_islands_text_as_it_was() -> void:
	ChainVariants.pin(REEF, &"")
	var island: GeneratedIsland = IslandSource.reef_island(_chain(), 3, 2, GameState.content)
	assert_eq(island.layout.get_meta(IslandShapes.META, &""), IslandShapes.row(REEF, 2, 3).id)
	assert_eq(IslandLayoutWriter.digest(island.layout), island.island_hash, "its hash is its text's")
	assert_eq(island.layout.get_display_name("en"), IslandShapes.row(REEF, 2, 3).name_en)
	# A client that lands from the host's text names the reef from the run seed.
	var read: IslandLayoutData = IslandSource.layout_from_text(IslandLayoutWriter.write(island.layout), GameState.content)
	assert_eq(ChainVariants.landing_line(read, "es"), "", "the text alone does not say the shape")
	IslandShapes.name_island(read, _chain(), 2, 3)
	assert_eq(read.get_display_name("es"), island.layout.get_display_name("es"))
	assert_eq(ChainVariants.landing_line(read, "es"), ChainVariants.landing_line(island.layout, "es"))


func test_the_hole_and_the_other_chains_keep_theirs() -> void:
	ChainVariants.pin(REEF, &"hoyo")
	var hole: IslandLayoutData = IslandSource.reef_island(_chain(), 3, 2, GameState.content).layout
	assert_eq(hole.get_display_name("es"), "El hoyo azul")
	assert_null(IslandShapes.family_of(hole))
	assert_eq(ChainVariants.landing_line(hole, "es"), _chain().variant(&"hoyo").landing_line_es)
	assert_eq(ChainVariants.landing_poi(hole), &"hoyo_azul")
	assert_eq(Journey.island_name(REEF), "El cayo del arrecife", "the fork calls it what it looks like from afar")


# On the bigger reefs the raft can lie the whole length of the cay away: whoever goes as far as it lies the
# way the line names has less than half of the way left.
func test_the_way_it_names_leads_to_the_raft() -> void:
	ChainVariants.pin(REEF, &"")
	for run_seed: int in [1, 2, 3]:
		for index: int in [3, 5]:
			var island: GeneratedIsland = IslandSource.reef_island(_chain(), index, run_seed, GameState.content)
			assert_eq(ChainVariants.landing_poi(island.layout), &"balsa_vacia")
			var way := Vector2(island.built.poi_cells[&"balsa_vacia"] - island.built.landing_cells()[0])
			var named := Vector2(PA_DONDE.STEPS[VariantWatch.heading_key(Vector2i(way))]).normalized()
			assert_gt(way.length(), VIEW_UP, "run %d island %d: out of the picture" % [run_seed, index])
			assert_lt(way.distance_to(named * way.length()), way.length() * 0.5, "run %d island %d: %s" % [run_seed, index, way])
