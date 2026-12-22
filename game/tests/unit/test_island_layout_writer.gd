extends GutTest
## island-generator design §2: the canonical text, the island hash and the guarded parse.

## Island 3 of reef_traps for run seed 1. Re-record only on purpose, when the template or the
## algorithm changes, and say so in the commit; CI on Linux must pass it unchanged.
## Re-recorded 2026-12-08 (island-zones: the 128×96 template, six zones, spread materials and the
## early far-end check), on Linux with Godot 4.7.2; it was cbac9cd5…b9ef. The first Windows run is
## still the cross-platform check.
## Re-recorded 2026-12-08 (fire-anywhere: the template lays 2 dry grass in the scrub, after every
## other pick-up, so only the pick-up list grew); it was 311a66bc…4d14.
## Re-recorded 2026-12-10 after merging main (e486200: POI walks are timed to the centre); it was
## f81c28bd…ba46.
## Re-recorded 2026-12-10 (reef-growth: island 3 is the journey's first reef and is generated from
## its growth row, 96×72 with four or five zones), on Linux with Godot 4.7.2; it was 68121d3d…04be.
## Re-recorded 2026-12-10 (reef-shapes: island 3 is painted in the family and facing its run is
## dealt; run seed 1's is a herradura, mirrored or turned); it was 58d9ca0f…69f3.
## Re-recorded 2026-12-11 (islas-grandes: island 3 is 112×84 with 1,900 to 2,300 land cells), on
## Linux with Godot 4.7.2; it was abe6c8aa…a5e3.
## Re-recorded 2026-12-11 (dolphins, fishing-boat: the reef's route table gains two rows, so the rolled
## routes line of the island text changes; the routes roll on their own stream, so nothing else does);
## it was 6b288995…c7a9.
## Re-recorded 2026-12-12 (turtle-route: a fifth row in the reef's route table changes the rolled
## routes line); it was f4c1db49…0050.
## Re-recorded 2026-12-14 (lo-que-flota: the empty raft's dry lamp and the flotsam line's chance of a
## drum or a flare move the pick-ups); it was c2e27864…6f1c.
## Re-recorded 2026-12-22 (la-pelota: an old baseball lies by the empty raft on this seed, and nothing
## else moves); it was 8af1d45a…1d0b.
## Re-recorded 2026-12-22 (la-balsa-encalla: the empty raft is drawn, so its cell is written, and it may
## hold a tube and a jug, laid last); it was 7bbccfd4…6735.
## Re-recorded 2026-12-22 (toronjas-y-camaras: bicycle tubes on the flotsam line on this seed, and
## nothing else moves); it was b9c94b90…e987.
const RECORDED_HASH: String = "3a0ec0a80dd4cbf341737b09895801d440c245f1709c1e127fc9c75e37c279b7"

var island: GeneratedIsland


func before_all() -> void:
	island = ReefSamples.island(1)


func test_write_parse_write_gives_the_same_text() -> void:
	var text: String = IslandLayoutWriter.write(island.layout)
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, GameState.content)
	assert_not_null(parsed, "the writer's own text parses")
	if parsed == null:
		return
	assert_eq(IslandLayoutWriter.write(parsed), text)
	assert_eq(parsed.id, island.layout.id)
	assert_eq(parsed.rows, island.layout.rows)
	assert_eq(parsed.name_es, island.layout.name_es)
	assert_eq(parsed.climb_effects.size(), island.layout.climb_effects.size())
	assert_eq(IslandLayout.build(parsed).pickups, island.built.pickups)


func test_the_island_hash_is_the_sha256_of_the_text() -> void:
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_eq(island.island_hash, text.sha256_text())
	assert_eq(island.island_hash.length(), 64)
	assert_eq(island.island_hash, island.island_hash.to_lower())


func test_the_same_island_twice() -> void:
	var again: GeneratedIsland = IslandGenerator.generate(1, 3, ReefSamples.chain())
	assert_eq(IslandLayoutWriter.write(again.layout), IslandLayoutWriter.write(island.layout))
	assert_eq(again.island_hash, island.island_hash)


func test_the_recorded_hash() -> void:
	assert_eq(island.island_hash, RECORDED_HASH, "island 3 of reef_traps, run seed 1")


func test_another_run_seed_gives_another_island() -> void:
	assert_ne(ReefSamples.island(2).island_hash, island.island_hash)


func _text_with(rows: PackedStringArray) -> String:
	var lines: PackedStringArray = IslandLayoutWriter.write(island.layout).split("\n")
	var legend: int = lines.find(IslandLayoutWriter.LEGEND)
	var out := PackedStringArray(rows)
	out.append_array(lines.slice(legend))
	return "\n".join(out)


func test_parse_refuses_a_map_over_128_by_128() -> void:
	var rows := PackedStringArray()
	for y: int in 129:
		rows.append("~".repeat(10))
	assert_null(IslandLayoutWriter.parse(_text_with(rows), GameState.content), "129 rows")
	var wide := PackedStringArray(island.layout.rows)
	wide[0] = "~".repeat(129)
	assert_null(IslandLayoutWriter.parse(_text_with(wide), GameState.content), "129 columns")


func test_parse_refuses_a_glyph_outside_the_alphabet() -> void:
	var rows := PackedStringArray(island.layout.rows)
	rows[0] = "Ñ" + rows[0].substr(1)
	assert_null(IslandLayoutWriter.parse(_text_with(rows), GameState.content))


func test_parse_refuses_a_legend_that_reads_with_problems() -> void:
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_null(IslandLayoutWriter.parse(text.replace("\nsolo 1", "\nsolo Z"), GameState.content), "no solo spawn")
	assert_null(IslandLayoutWriter.parse(text.replace("\nterrain ~ 0", ""), GameState.content), "a glyph with no terrain")
	assert_null(IslandLayoutWriter.parse(text + "\nnonsense 1", GameState.content), "an unknown line")
	assert_null(IslandLayoutWriter.parse("", GameState.content), "empty text")
