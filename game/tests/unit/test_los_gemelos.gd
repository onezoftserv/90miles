extends GutTest
## los-gemelos: the sandbar's twin bars, the pure rules (island-generation "The twin bars", "Handmade
## sandbar"). Island 1 lists the twin bars as a variant drawn whole, el-caserio's way: two bars with the
## crescent's counts split between them, a channel of shallows between the bars, a ford the low tide
## dries, four stingrays buried in the channel where no tide reaches them, and co-op starts on
## different bars. A standard sandbar keeps the text and hash it always had. The 1-player run through
## the shell is in test_los_gemelos_solo.gd, the networked one in test_los_gemelos_net.gd.
##
## The pre-run hook pins the crescent for every test (tests/hooks/pre_run.gd); this script reads the
## natural draw, so it unpins the sandbar in before_all and before_each.

const T := DataEnums.Terrain
const SANDBAR: StringName = &"sandbar"
const TWINS: StringName = &"gemelos"
const TWINS_PATH: String = "res://resources/islands/variants/sandbar_gemelos.tres"
## The journey index of a run's first island (1-based, as IslandHistory counts): the draw's dice.
const INDEX: int = 1
const LINE_ES: String = "Dos bancos y un canal por el medio... Aquí alguien se va a mojar."
const LINE_EN: String = "Two sandbars and a channel down the middle... Somebody's getting wet here."
const FORD_ES: String = "Por aquí se cruza seco cuando la marea 'tá baja. Si 'tá alta, arrastra los pies, que el canal 'tá lleno de rayas."
## The ford's two rows of shallows between the beach spits (x 73-77, rows 31-32).
const FORD: Rect2i = Rect2i(73, 31, 5, 2)
const LAND_GROUND: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB]

var catalog: ContentCatalog
var sandbar: IslandLayoutData
var twins: ChainVariantData
## The first run seed of 1-40 whose island 1 draws the twin bars, and the first that draws the crescent.
var twins_seed: int = 0
var crescent_seed: int = 0


func before_all() -> void:
	ChainVariants.unpin_all()
	catalog = GameState.content
	sandbar = catalog.get_entry(&"islands", SANDBAR) as IslandLayoutData
	twins = sandbar.variant(TWINS)
	for seed_value: int in range(1, 41):
		var drawn: bool = ChainVariants.pick_layout(sandbar, INDEX, seed_value) != null
		if drawn and twins_seed == 0:
			twins_seed = seed_value
		elif not drawn and crescent_seed == 0:
			crescent_seed = seed_value


func before_each() -> void:
	ChainVariants.unpin_all()


func after_each() -> void:
	ChainVariants.unpin_all()


# The twin bars as they stand in the sandbar's place, undressed.
func _drawn() -> IslandLayoutData:
	return ChainVariants.layout_as(sandbar, twins)


func _built() -> IslandLayout:
	return IslandLayout.build(_drawn())


func _by_item(built: IslandLayout) -> Dictionary:
	var counts: Dictionary = {}
	for pickup: Dictionary in built.pickups:
		counts[pickup["item_id"]] = counts.get(pickup["item_id"], 0) + pickup["count"]
	return counts


func _cells_of(built: IslandLayout, item_id: StringName) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for pickup: Dictionary in built.pickups:
		if pickup["item_id"] == item_id:
			cells.append(pickup["cell"])
	return cells


func _land(built: IslandLayout, cell: Vector2i) -> bool:
	return built.terrain.terrain_at(cell) in LAND_GROUND


# The cells joined to `from` (8 ways, a diagonal only past two open sides) over the cells `open` takes.
func _reach(built: IslandLayout, from: Vector2i, open: Callable) -> Dictionary:
	var seen: Dictionary = {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var next := cell + Vector2i(dx, dy)
				if (dx == 0 and dy == 0) or seen.has(next) or not Rect2i(Vector2i.ZERO, built.size).has_point(next):
					continue
				if not open.call(next):
					continue
				if dx != 0 and dy != 0 and not (open.call(cell + Vector2i(dx, 0)) and open.call(cell + Vector2i(0, dy))):
					continue
				seen[next] = true
				queue.append(next)
	return seen


func _band(built: IslandLayout) -> Array[Vector2i]:
	return TideBand.cells(built, TideTuning.standard().band_tiles)


func _chebyshev_to_land(built: IslandLayout, cell: Vector2i) -> int:
	var best: int = 99
	for dy: int in range(-6, 7):
		for dx: int in range(-6, 7):
			if built.terrain.terrain_at(cell + Vector2i(dx, dy)) in LAND_GROUND:
				best = mini(best, maxi(absi(dx), absi(dy)))
	return best


# --- the variant ----------------------------------------------------------------------------------


func test_the_sandbar_lists_the_twin_bars() -> void:
	assert_not_null(twins, "the sandbar lists the twin bars")
	if twins == null:
		return
	assert_eq(sandbar.variants.size(), 1)
	assert_eq(sandbar.variant_weight, 1.0, "the crescent weighs 1")
	assert_eq(twins.weight, 0.5, "the twin bars 0.5: about one run in three")
	assert_eq(twins.absent_npc_ids.size(), 0, "nobody is kept away")
	assert_eq(twins.landing_line("es"), LINE_ES)
	assert_eq(twins.landing_line("en"), LINE_EN)
	assert_not_null(twins.layout, "drawn whole")
	assert_eq(twins.layout.resource_path, TWINS_PATH)
	assert_eq(twins.layout.id, &"sandbar_gemelos", "its own id names it in a log")
	assert_false(catalog.list_ids(&"islands").has(&"sandbar_gemelos"), "never a journey stop of its own")
	assert_false(twins.changes_generation(), "nothing for a chain's generator")


func test_the_weights_hold_over_400_seeds() -> void:
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var chosen: ChainVariantData = ChainVariants.pick_layout(sandbar, INDEX, seed_value)
		if chosen != null:
			assert_eq(chosen, twins)
			drawn += 1
	assert_between(drawn, 100, 168, "the twin bars on 25%-42% of 400 runs")
	assert_gt(twins_seed, 0, "a run seed of 1-40 draws the twin bars")
	assert_gt(crescent_seed, 0, "a run seed of 1-40 draws the crescent")


func test_run_seed_0_and_the_hooks_pin_are_the_crescent() -> void:
	assert_null(ChainVariants.pick_layout(sandbar, INDEX, 0), "seed 0 is the crescent")
	var resolved: Dictionary = IslandSource.resolve(SANDBAR, INDEX, 0, catalog)
	assert_eq(resolved["layout"], sandbar, "the sandbar as drawn")
	ChainVariants.pin(SANDBAR, &"")
	assert_null(ChainVariants.pick_layout(sandbar, INDEX, twins_seed), "the pin every test starts with holds the crescent")
	ChainVariants.pin(SANDBAR, TWINS)
	assert_eq(ChainVariants.pick_layout(sandbar, INDEX, crescent_seed), twins, "a test pins the twin bars")


## A copy of the sandbar under another id (the 39 suites that offer a route on island 3 build one)
## draws as the sandbar on every seed, and the hook's pin of the sandbar holds the copy too.
func test_a_copy_of_the_sandbar_draws_and_is_pinned_as_the_sandbar() -> void:
	var copy := sandbar.duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_copy"
	assert_eq(copy.variants_owner(), SANDBAR)
	for seed_value: int in range(1, 41):
		assert_eq(ChainVariants.pick_layout(copy, INDEX, seed_value), ChainVariants.pick_layout(sandbar, INDEX, seed_value), "seed %d" % seed_value)
	ChainVariants.pin(SANDBAR, &"")
	assert_null(ChainVariants.pick_layout(copy, INDEX, twins_seed), "the crescent's pin holds the copy")
	assert_eq(ChainVariants.drawn_layout(copy, INDEX, twins_seed), copy, "the copy stands as itself")
	ChainVariants.pin(SANDBAR, TWINS)
	assert_eq(ChainVariants.pick_layout(copy, INDEX, crescent_seed), twins)
	var island := (catalog.get_entry(&"islands", &"coast_cay") as IslandLayoutData)
	assert_eq(island.variants_owner(), island.id, "an island that names no owner keys its draw by its own id")


func test_the_drawn_layout_is_one_kept_copy_under_the_islands_id() -> void:
	var drawn: IslandLayoutData = ChainVariants.drawn_layout(sandbar, INDEX, twins_seed)
	assert_eq(drawn, ChainVariants.drawn_layout(sandbar, INDEX, twins_seed), "the same object every time")
	assert_eq(drawn, _drawn())
	assert_eq(drawn.id, SANDBAR, "under the island's id")
	assert_eq(drawn.next_island, &"coast_cay", "the sandbar's next island")
	assert_eq(ChainVariants.variant_id(drawn), TWINS)
	assert_eq(drawn.get_display_name("es"), "Los bancos gemelos")
	assert_eq(drawn.get_display_name("en"), "The twin sandbars")
	assert_eq(ChainVariants.variant_of(drawn, catalog), twins)
	assert_eq(ChainVariants.drawn_layout(sandbar, INDEX, crescent_seed), sandbar, "the crescent is the island itself")


# --- the twin bars as drawn -----------------------------------------------------------------------


func test_the_twin_bars_load() -> void:
	var drawn: IslandLayoutData = _drawn()
	var built := IslandLayout.build(drawn)
	assert_eq(built.problems().size(), 0, "%s" % [built.problems()])
	var land: int = 0
	for cell: Vector2i in built.terrain.cells:
		if _land(built, cell):
			land += 1
	assert_between(land, 1650, 1800, "the crescent's size")
	assert_eq(built.palms.size(), 6)
	var coconuts: Array[int] = built.palm_coconuts.duplicate()
	assert_eq(coconuts, [2, 1, 1, 1, 1, 1] as Array[int], "7 coconuts, the first palm in reading order holds 2")
	assert_ne(built.workbench, Vector2i(-1, -1), "one workbench")
	assert_eq(built.terrain.shaded.size(), built.hut_cells.size(), "the hut is the only shade")
	assert_eq(built.hut_cells.size(), 12, "the crescent's 4x3 hut")
	var expected: Dictionary = {
		&"tarp": 1, &"driftwood": 8, &"knife": 1, &"rope": 3, &"inner_tube": 2, &"plastic_jug": 3, &"dry_grass": 3,
	}
	assert_eq(_by_item(built), expected, "the crescent's pick-ups")
	assert_eq(_by_item(built), _by_item(IslandLayout.build(sandbar)), "exactly what the crescent holds")
	assert_eq(built.signs.size(), 2, "the hut note and the ford's sign")
	assert_eq(built.tide_pools.size(), 3)
	assert_ne(built.raft_site, Vector2i(-1, -1))
	assert_eq(built.creature_posts.size(), 4, "four stingrays")
	for post: Dictionary in built.creature_posts:
		assert_eq(post["creature_id"], &"raya")
	assert_eq(drawn.route_ids, sandbar.route_ids, "the crescent's routes")
	assert_eq(drawn.route_rows.size(), 1)
	assert_eq(drawn.route_rows[0].route_id, &"fishing_boat")
	assert_eq(drawn.route_rows[0].chance, 0.3, "Ramón's boat at 0.3")
	assert_eq(drawn.parajes.zones, sandbar.parajes.zones, "the crescent's parajes rules")


func test_four_brush_patches_break_sight() -> void:
	var built := _built()
	var seen: Dictionary = {}
	var sizes: Array[int] = []
	for cell: Vector2i in built.terrain.cells:
		if seen.has(cell) or built.terrain.terrain_at(cell) != T.SCRUB:
			continue
		var patch: Dictionary = _reach(built, cell, func(next: Vector2i) -> bool: return built.terrain.terrain_at(next) == T.SCRUB)
		for member: Vector2i in patch:
			seen[member] = true
		sizes.append(patch.size())
	var fitting: int = 0
	for size: int in sizes:
		if size >= 8 and size <= 15:
			fitting += 1
	assert_gte(fitting, 4, "brush patches of 8-15 cells: %s" % [sizes])


func test_two_bars_with_the_hut_north_and_the_flotsam_south() -> void:
	var built := _built()
	var north: Dictionary = _reach(built, built.workbench, func(next: Vector2i) -> bool: return _land(built, next) or built.terrain.is_shaded(next))
	var south: Dictionary = _reach(built, built.raft_site, func(next: Vector2i) -> bool: return _land(built, next))
	assert_false(north.has(built.raft_site), "two bars: the raft site is not on the hut's bar")
	assert_false(south.has(built.workbench))
	for cell: Vector2i in built.hut_cells:
		assert_true(north.has(cell), "the hut on the north bar")
	for item_id: StringName in [&"inner_tube", &"plastic_jug"]:
		for cell: Vector2i in _cells_of(built, item_id):
			assert_true(south.has(cell), "%s on the south bar" % item_id)
	for cell: Vector2i in built.tide_pools:
		var by_south: bool = false
		for step: Vector2i in IslandLayout.STEPS:
			by_south = by_south or south.has(cell + step)
		assert_true(by_south, "the tide pools on the south bar")
	var palms_north: int = 0
	for cell: Vector2i in built.palms:
		if north.has(cell):
			palms_north += 1
	assert_eq(palms_north, 3, "three palms on each bar")
	assert_true(north.has(built.solo_spawn), "the solo start on the north bar")
	for cell: Vector2i in built.terrain.cells:
		if _land(built, cell):
			assert_true(north.has(cell) or south.has(cell), "land cell %s is on one bar or the other" % cell)


func test_everything_is_in_reach_from_every_spawn() -> void:
	var built := _built()
	var targets: Array[Vector2i] = built.palms.duplicate()
	targets.append_array(built.tide_pools)
	targets.append(built.workbench)
	targets.append(built.raft_site)
	for pickup: Dictionary in built.pickups:
		targets.append(pickup["cell"])
	var starts: Array[Vector2i] = [built.solo_spawn]
	starts.append_array(built.coop_spawns)
	for start: Vector2i in starts:
		var wading: Dictionary = _reach(built, start, func(next: Vector2i) -> bool: return IslandLayout.WALKABLE.has(built.terrain.terrain_at(next)))
		for target: Vector2i in targets:
			assert_true(wading.has(target), "%s reaches %s over land and shallows" % [start, target])
		for cell: Vector2i in built.terrain.cells:
			if _land(built, cell):
				assert_true(wading.has(cell), "%s reaches land cell %s" % [start, cell])


func test_the_starts_lie_apart_on_different_bars() -> void:
	var built := _built()
	assert_eq(built.coop_spawns.size(), 4)
	var north: Dictionary = _reach(built, built.workbench, func(next: Vector2i) -> bool: return _land(built, next) or built.terrain.is_shaded(next))
	var bars: Array[bool] = []
	for cell: Vector2i in built.coop_spawns:
		assert_true(_land(built, cell), "%s on sand" % cell)
		bars.append(north.has(cell))
	assert_eq(bars, [true, false, true, false], "1 and 3 north, 2 and 4 south: a duo starts one on each bar")
	for a: int in 3:
		assert_between(Vector2(built.coop_spawns[a]).distance_to(Vector2(built.coop_spawns[a + 1])), 20.0, 30.0, "starts %d and %d" % [a + 1, a + 2])
	assert_gt(Vector2(built.coop_spawns[0]).distance_to(Vector2(built.coop_spawns[3])), 30.0, "1 and 4 far apart")
	var nearest: float = 99.0
	for cell: Vector2i in built.hut_cells:
		nearest = minf(nearest, Vector2(cell).distance_to(Vector2(built.solo_spawn)))
	assert_lte(nearest, 4.0, "the solo start within 4 tiles of the hut")
	assert_false(built.terrain.is_shaded(built.solo_spawn))


func test_the_channel_runs_4_to_6_wide_and_narrows_to_2_at_the_ford() -> void:
	var built := _built()
	var fords: Array[int] = []
	for x: int in built.size.x:
		var north_shore: int = -1
		var south_shore: int = -1
		for y: int in range(15, 32):
			if _land(built, Vector2i(x, y)) or built.terrain.is_shaded(Vector2i(x, y)):
				north_shore = y
		for y: int in range(41, 30, -1):
			if _land(built, Vector2i(x, y)):
				south_shore = y
		if north_shore < 0 or south_shore < 0 or south_shore <= north_shore:
			continue
		var width: int = south_shore - north_shore - 1
		if width == 2:
			fords.append(x)
			continue
		assert_between(width, 4, 6, "column %d: the channel's width" % x)
		for y: int in range(north_shore + 1, south_shore):
			assert_eq(built.terrain.terrain_at(Vector2i(x, y)), T.SHALLOWS, "column %d row %d: the channel is shallows" % [x, y])
	assert_eq(fords, [73, 74, 75, 76, 77] as Array[int], "the ford's columns")
	for cell: Vector2i in [Vector2i(73, 31), Vector2i(77, 32)]:
		assert_true(FORD.has_point(cell))
		assert_eq(built.terrain.terrain_at(cell), T.SHALLOWS)


func test_the_ford_dries_at_low_tide() -> void:
	var built := _built()
	var band: Array[Vector2i] = _band(built)
	for y: int in range(FORD.position.y, FORD.end.y):
		for x: int in range(FORD.position.x, FORD.end.x):
			assert_true(band.has(Vector2i(x, y)), "ford cell %s is in the tide's band" % Vector2i(x, y))
	var low: Dictionary = {}
	for cell: Vector2i in band:
		low[cell] = true
	var dry_low: Dictionary = _reach(built, built.solo_spawn, func(next: Vector2i) -> bool: return _land(built, next) or built.terrain.is_shaded(next) or low.has(next))
	var dry_high: Dictionary = _reach(built, built.solo_spawn, func(next: Vector2i) -> bool: return _land(built, next) or built.terrain.is_shaded(next))
	assert_true(dry_low.has(built.raft_site), "at low tide the bars join by dry ground")
	assert_false(dry_high.has(built.raft_site), "at high tide the channel is a swim")


func test_the_stingrays_keep_their_cells() -> void:
	var built := _built()
	var band: Array[Vector2i] = _band(built)
	for post: Dictionary in built.creature_posts:
		var cell: Vector2i = post["cell"]
		assert_eq(built.terrain.terrain_at(cell), T.SHALLOWS, "%s in the shallows" % cell)
		assert_gte(_chebyshev_to_land(built, cell), 2, "%s two cells from any land" % cell)
		assert_false(band.has(cell), "%s never uncovered" % cell)
		var to_ford: int = 99
		for y: int in range(FORD.position.y, FORD.end.y):
			for x: int in range(FORD.position.x, FORD.end.x):
				to_ford = mini(to_ford, maxi(absi(cell.x - x), absi(cell.y - y)))
		assert_gte(to_ford, 4, "%s away from the ford" % cell)
		assert_lt(cell.x, FORD.position.x, "%s west of the ford, on the ways from the hut" % cell)
	var ray: CreatureData = GameState.content.get_entry(&"creatures", &"raya") as CreatureData
	assert_not_null(ray, "the stingray exists")


func test_the_fords_sign_tells_it() -> void:
	var drawn: IslandLayoutData = _drawn()
	var built := IslandLayout.build(drawn)
	var by_glyph: Dictionary = {}
	for sign_data: IslandSignData in drawn.signs:
		by_glyph[sign_data.glyph] = sign_data
	assert_true(by_glyph.has("n"), "the crescent's hut note")
	assert_eq((by_glyph["n"] as IslandSignData).text_es, (sandbar.signs[0] as IslandSignData).text_es, "the same note")
	assert_true(by_glyph.has("m"), "the ford's sign")
	var ford_sign: IslandSignData = by_glyph.get("m")
	if ford_sign != null:
		assert_eq(ford_sign.text_es, FORD_ES)
		assert_true(ford_sign.text_en.contains("stingrays"))
	for entry: Dictionary in built.signs:
		if (entry["sign"] as IslandSignData).glyph == "m":
			assert_lte(Vector2(entry["cell"]).distance_to(Vector2(75, 31)), 3.0, "on the ford's north bank")


# --- drawn on a run seed ----------------------------------------------------------------------------


func test_the_twin_bars_are_drawn_and_dressed_on_a_run_seed() -> void:
	var resolved: Dictionary = IslandSource.resolve(SANDBAR, INDEX, twins_seed, catalog)
	var layout: IslandLayoutData = resolved["layout"]
	assert_true(resolved["dressed"], "dressed with the sandbar's parajes")
	assert_eq(layout.id, SANDBAR)
	assert_eq(ChainVariants.variant_id(layout), TWINS)
	var text: String = IslandSource.text_of(resolved)
	assert_true(text.contains("\nlegend\nbase sandbar\nvariant gemelos\n"), "the text names the variant after its base")
	assert_eq(resolved["island_hash"], text.sha256_text())
	var built := IslandLayout.build(layout)
	assert_eq(built.problems().size(), 0)
	# The twin bars' own places stay as drawn under the dressing (which may add its own set pieces).
	var undressed := _built()
	var rays: Array[Vector2i] = []
	for post: Dictionary in built.creature_posts:
		if post["creature_id"] == &"raya":
			rays.append(post["cell"])
	for post: Dictionary in undressed.creature_posts:
		assert_true(rays.has(post["cell"]), "the stingray at %s stays" % post["cell"])
	for cell: Vector2i in undressed.hut_cells:
		assert_true(built.hut_cells.has(cell), "hut cell %s stays" % cell)
	for cell: Vector2i in _cells_of(undressed, &"inner_tube"):
		assert_true(_cells_of(built, &"inner_tube").has(cell), "the inner tube at %s stays" % cell)
	assert_eq(built.raft_site, undressed.raft_site)
	assert_eq(built.coop_spawns, undressed.coop_spawns)


func test_a_standard_sandbar_is_unchanged() -> void:
	var bare := sandbar.duplicate(false) as IslandLayoutData
	bare.variants = [] as Array[ChainVariantData]
	var standards: int = 0
	for seed_value: int in range(1, 41):
		if ChainVariants.pick_layout(sandbar, INDEX, seed_value) != null:
			continue
		standards += 1
		var resolved: Dictionary = IslandSource.resolve(SANDBAR, INDEX, seed_value, catalog)
		var before: GeneratedIsland = ParajeDresser.island(bare, seed_value, INDEX, catalog)
		assert_eq(IslandSource.text_of(resolved), ParajeText.write(before.layout), "seed %d: the same text" % seed_value)
		assert_eq(resolved["island_hash"], before.island_hash, "seed %d: the same hash" % seed_value)
	assert_gt(standards, 20, "most of 40 runs draw the crescent")


func test_a_client_builds_the_hosts_twin_bars_from_its_text() -> void:
	var host: Dictionary = IslandSource.resolve(SANDBAR, INDEX, twins_seed, catalog)
	var text: String = IslandSource.text_of(host)
	var read: IslandLayoutData = IslandSource.layout_from_text(text, catalog)
	assert_not_null(read, "the text reads")
	if read == null:
		return
	var layout: IslandLayoutData = host["layout"]
	assert_eq(read.rows, layout.rows, "the host's rows")
	assert_eq(read.creature_glyphs, layout.creature_glyphs, "the host's stingrays")
	assert_eq(ChainVariants.variant_id(read), TWINS)
	assert_eq(ParajeText.write(read), text, "the same text")
	assert_eq(IslandSource.hash_of(read), host["island_hash"], "the host's hash")
	assert_eq(read.get_display_name("es"), "Los bancos gemelos")
