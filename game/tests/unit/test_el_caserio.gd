extends GutTest
## el-caserio: the coast cay's fishing village, the pure rules (island-generation "A handmade island's
## variants", "A building over each roof", "The fishing village", "Coast cay contents", "Coast cay rocky
## point"; crafting-inventory "The grapefruit and its steak", "The bicycle tube", "An effect's limit";
## art-pass "The village's art"). A handmade island lists variants as a chain does and draws one per
## visit on the chain's raffle, seeded by its own id; the village is drawn whole in the coast cay's place
## under its id and dressed as the standard is, its text names it and a client builds it from that text,
## and a standard coast cay keeps the text and hash it always had. The village holds three houses (one
## building over each roof), the well, the dock and the almendrón's parts, on the coast cay's own coast.
## The grapefruit cooks into the steak, whose morale lands once a day. The 1-player run through the shell
## is in test_el_caserio_solo.gd, the networked one in test_el_caserio_net.gd.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at
# exit (the two name each other), as test_a_la_brasa.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const T := DataEnums.Terrain
const M := DataEnums.Meter
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const VILLAGE_PATH: String = "res://resources/islands/variants/coast_cay_caserio.tres"
const INDEX: int = 2
const LINE_ES: String = "Pa'l este hay un caserío. El que tenía bote ya se fue. El que no, hizo uno."
const LINE_EN: String = "There's a fishing village to the east. Whoever had a boat left. Whoever didn't, made one."
## The rocky point's box, where the village is drawn (x 56-70, rows 20-47).
const POINT: Rect2i = Rect2i(56, 20, 15, 28)
const WALKABLE_LAND: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB, T.ROCK]
const WATER: Array[DataEnums.Terrain] = [T.DEEP, T.SHALLOWS, T.BRACKISH]

var catalog: ContentCatalog
var coast: IslandLayoutData
var village: ChainVariantData
## The first run seed whose coast cay at island 2 draws the village, and the first that draws the
## standard (ChainVariants.pick_layout on the shipped weights).
var village_seed: int = 0
var standard_seed: int = 0


func before_all() -> void:
	catalog = GameState.content
	coast = catalog.get_entry(&"islands", COAST) as IslandLayoutData
	village = coast.variant(VILLAGE)
	for seed_value: int in range(1, 41):
		var drawn: bool = ChainVariants.pick_layout(coast, INDEX, seed_value) != null
		if drawn and village_seed == 0:
			village_seed = seed_value
		elif not drawn and standard_seed == 0:
			standard_seed = seed_value


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


# The village's layout as it stands in the coast cay's place, undressed.
func _drawn() -> IslandLayoutData:
	return ChainVariants.layout_as(coast, village)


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


func _item(id: StringName) -> ItemData:
	return catalog.get_entry(&"items", id) as ItemData


# --- a handmade island's variants ------------------------------------------------------------------


func test_the_coast_cay_lists_the_village() -> void:
	assert_not_null(village, "the coast cay lists the village")
	if village == null:
		return
	assert_eq(coast.variants.size(), 1)
	assert_eq(coast.variant_weight, 1.0, "the standard weighs 1")
	assert_eq(village.weight, 0.5, "the village 0.5: one coast cay in three")
	assert_eq(village.absent_npc_ids, [&"tania"] as Array[StringName], "Tania's story is the post")
	assert_eq(village.landing_line("es"), LINE_ES)
	assert_eq(village.landing_line("en"), LINE_EN)
	assert_not_null(village.layout, "drawn whole")
	assert_eq(village.layout.resource_path, VILLAGE_PATH)
	assert_eq(village.layout.id, &"coast_cay_caserio", "its own id names it in a log")
	assert_null(coast.variant(&""), "the empty id is the standard")
	assert_null(coast.variant(&"nope"))
	assert_false(catalog.list_ids(&"islands").has(&"coast_cay_caserio"), "never a journey stop of its own")
	assert_false(village.changes_generation(), "nothing for a chain's generator")


func test_the_weights_hold_over_400_seeds() -> void:
	var drawn: int = 0
	for seed_value: int in range(1, 401):
		var chosen: ChainVariantData = ChainVariants.pick_layout(coast, INDEX, seed_value)
		if chosen != null:
			assert_eq(chosen, village)
			drawn += 1
		assert_eq(ChainVariants.pick_layout(coast, INDEX, seed_value), chosen, "the same draw every time")
	assert_between(drawn, 100, 168, "the village on 25%-42% of 400 runs")
	assert_gt(village_seed, 0, "a run seed of 1-40 draws the village")
	assert_gt(standard_seed, 0, "a run seed of 1-40 draws the bunker")


func test_run_seed_0_is_the_standard() -> void:
	assert_null(ChainVariants.pick_layout(coast, INDEX, 0))
	var resolved: Dictionary = IslandSource.resolve(COAST, INDEX, 0, catalog)
	assert_eq(resolved["layout"], coast, "the coast cay as drawn")
	assert_eq(resolved["island_hash"], "")
	assert_eq(ChainVariants.variant_id(resolved["layout"]), &"", "no variant")


func test_a_pin_draws_either_face_on_every_seed() -> void:
	ChainVariants.pin(COAST, VILLAGE)
	for seed_value: int in [0, 1, 2, 5]:
		assert_eq(ChainVariants.pick_layout(coast, INDEX, seed_value), village, "seed %d pinned to the village" % seed_value)
	var as_drawn: Dictionary = IslandSource.resolve(COAST, INDEX, 0, catalog)
	assert_eq(ChainVariants.variant_id(as_drawn["layout"]), VILLAGE, "seed 0 pinned: the village as drawn")
	assert_eq(as_drawn["island_hash"], "", "undressed, so no text")
	ChainVariants.pin(COAST, &"")
	assert_null(ChainVariants.pick_layout(coast, INDEX, village_seed), "pinned to the bunker")
	ChainVariants.unpin_all()
	assert_eq(ChainVariants.pick_layout(coast, INDEX, village_seed), village, "the seed's own draw again")


func test_the_drawn_layout_is_one_kept_copy_under_the_islands_id() -> void:
	var drawn: IslandLayoutData = ChainVariants.drawn_layout(coast, INDEX, village_seed)
	assert_eq(drawn, ChainVariants.drawn_layout(coast, INDEX, village_seed), "the same object every time")
	assert_eq(drawn, _drawn())
	assert_ne(drawn, village.layout, "a copy, not the file's own layout")
	assert_eq(drawn.id, COAST, "under the island's id")
	assert_eq(drawn.rows, village.layout.rows, "the village's rows")
	assert_eq(ChainVariants.variant_id(drawn), VILLAGE)
	assert_eq(IslandSource.source_id(drawn), COAST)
	assert_eq(village.layout.id, &"coast_cay_caserio", "the file's layout keeps its own id")
	assert_eq(ChainVariants.drawn_layout(coast, INDEX, standard_seed), coast, "the standard is the island itself")
	var plain := ChainVariantData.new()
	plain.id = &"plain"
	assert_eq(ChainVariants.layout_as(coast, plain), coast, "a variant not drawn whole leaves the island as it is")


func test_the_readers_read_the_village() -> void:
	var drawn: IslandLayoutData = _drawn()
	assert_eq(ChainVariants.variant_of(drawn, catalog), village)
	assert_eq(ChainVariants.absent_npc_ids(drawn, catalog), [&"tania"] as Array[StringName])
	assert_eq(ChainVariants.route_rows(drawn, catalog).size(), 0, "its routes are its own layout's")
	assert_eq(drawn.get_display_name("es"), "El caserío")
	assert_eq(drawn.get_display_name("en"), "The fishing village")
	assert_null(ChainVariants.variant_of(coast, catalog), "the bunker is no variant")
	assert_eq(ChainVariants.absent_npc_ids(coast, catalog).size(), 0)


func test_the_village_is_drawn_and_dressed_on_a_run_seed() -> void:
	var resolved: Dictionary = IslandSource.resolve(COAST, INDEX, village_seed, catalog)
	var layout: IslandLayoutData = resolved["layout"]
	assert_true(resolved["dressed"], "dressed with the coast cay's parajes")
	assert_eq(layout.id, COAST, "under the id coast_cay")
	assert_eq(ChainVariants.variant_id(layout), VILLAGE)
	assert_eq(layout.get_display_name("es"), "El caserío")
	var text: String = IslandSource.text_of(resolved)
	assert_true(text.contains("\nlegend\nbase coast_cay\nvariant caserio\n"), "the text names the variant after its base")
	assert_eq(resolved["island_hash"], text.sha256_text())
	assert_eq(IslandSource.resolve(COAST, INDEX, village_seed, catalog)["island_hash"], resolved["island_hash"], "the same island again")
	# The village's own places stay as drawn under the dressing.
	var built := IslandLayout.build(layout)
	assert_eq(built.problems().size(), 0)
	assert_eq(_cells_of(built, &"toronja").size(), 3, "the houses' grapefruit")
	assert_eq(built.drink_spots.size(), 2, "the lagoon and the well")


func test_a_standard_coast_cay_is_unchanged() -> void:
	var bare := coast.duplicate(false) as IslandLayoutData
	bare.variants = [] as Array[ChainVariantData]
	var standards: int = 0
	for seed_value: int in range(1, 41):
		if ChainVariants.pick_layout(coast, INDEX, seed_value) != null:
			continue
		standards += 1
		var resolved: Dictionary = IslandSource.resolve(COAST, INDEX, seed_value, catalog)
		var before: GeneratedIsland = ParajeDresser.island(bare, seed_value, INDEX, catalog)
		assert_eq(IslandSource.text_of(resolved), ParajeText.write(before.layout), "seed %d: the same text" % seed_value)
		assert_eq(resolved["island_hash"], before.island_hash, "seed %d: the same hash" % seed_value)
		assert_false(IslandSource.text_of(resolved).contains("\nvariant "), "seed %d: no variant line" % seed_value)
	assert_gt(standards, 20, "most of 40 runs draw the bunker")


func test_a_client_builds_the_hosts_village_from_its_text() -> void:
	var host: Dictionary = IslandSource.resolve(COAST, INDEX, village_seed, catalog)
	var text: String = IslandSource.text_of(host)
	var built_from_text: IslandLayoutData = IslandSource.layout_from_text(text, catalog)
	assert_not_null(built_from_text, "the text reads")
	if built_from_text == null:
		return
	var layout: IslandLayoutData = host["layout"]
	assert_eq(built_from_text.rows, layout.rows, "the host's rows")
	assert_eq(built_from_text.pickups.size(), layout.pickups.size(), "the host's pick-ups")
	assert_eq(built_from_text.signs.size(), layout.signs.size(), "the host's signs")
	assert_eq(ChainVariants.variant_id(built_from_text), VILLAGE, "the host's variant")
	assert_eq(built_from_text.id, COAST)
	assert_eq(ParajeText.write(built_from_text), text, "the same text")
	assert_eq(IslandSource.hash_of(built_from_text), host["island_hash"], "the host's hash")
	assert_eq(built_from_text.route_rows.size(), 2, "the village's routes, not the bunker's")
	assert_eq(built_from_text.get_display_name("es"), "El caserío")
	# A variant the island does not list does not read.
	assert_null(ParajeText.parse(text.replace("\nvariant caserio\n", "\nvariant nope\n"), catalog))
	# The bunker's text still reads as the bunker.
	var bunker: Dictionary = IslandSource.resolve(COAST, INDEX, standard_seed, catalog)
	var bunker_text: String = IslandSource.text_of(bunker)
	var bunker_read: IslandLayoutData = IslandSource.layout_from_text(bunker_text, catalog)
	assert_not_null(bunker_read)
	if bunker_read != null:
		assert_eq(ChainVariants.variant_id(bunker_read), &"")
		assert_eq(ParajeText.write(bunker_read), bunker_text)


# --- the village as drawn --------------------------------------------------------------------------


func test_the_village_loads() -> void:
	var drawn: IslandLayoutData = _drawn()
	var built := IslandLayout.build(drawn)
	assert_eq(built.problems().size(), 0)
	assert_eq(built.palms.size(), 5)
	var coconuts: int = 0
	for count: int in built.palm_coconuts:
		coconuts += count
	assert_eq(coconuts, 10)
	var expected: Dictionary = {
		&"toronja": 3, &"camara_bici": 2, &"tanque_55": 4, &"mirror": 1, &"bidon": 1, &"pliers": 1,
		&"propela": 1, &"nails": 6, &"rope": 6, &"aloe": 4, &"lighter": 1, &"inner_tube": 2,
		&"plastic_jug": 2, &"driftwood": 8, &"dry_grass": 2,
		# Re-pinned 2026-12-15 (la-botija): the third house's botija.
		&"botija": 1,
		# Re-pinned 2026-12-15 (el-canal-68): the middle house's VHF.
		&"vhf": 1,
	}
	assert_eq(_by_item(built), expected)
	for pickup: Dictionary in built.pickups:
		var squall: bool = pickup["item_id"] in [&"inner_tube", &"plastic_jug", &"driftwood"]
		var daily: bool = pickup["item_id"] == &"toronja"
		var respawn: DataEnums.RespawnTrigger = DataEnums.RespawnTrigger.DAILY if daily else (DataEnums.RespawnTrigger.SQUALL if squall else DataEnums.RespawnTrigger.NEVER)
		assert_eq(pickup["respawn"], respawn, "%s respawn" % pickup["item_id"])
		assert_true(WALKABLE_LAND.has(built.terrain.terrain_at(pickup["cell"])), "%s lies on land" % pickup["item_id"])
	assert_eq(built.signs.size(), 4, "three slogans and the crossed sticks")
	assert_eq(built.drink_spots.size(), 2, "the lagoon and the well")
	assert_ne(built.raft_site, Vector2i(-1, -1))
	assert_eq(built.terrain.shaded.size(), built.hut_cells.size(), "the houses are the only shade")
	assert_eq(built.hut_cells.size(), 27, "three 3x3 roofs")
	assert_eq(drawn.route_ids, [&"raft"] as Array[StringName], "the raft guaranteed")
	var rows: Dictionary = {}
	for row: ChainRouteEntryData in drawn.route_rows:
		rows[row.route_id] = row.chance
	assert_eq(rows, {&"esperanza_ii": 0.4, &"almendron": 0.6}, "Ramón's cove and the almendrón, rolled")
	assert_eq(drawn.route_starts.get(&"esperanza_ii"), coast.route_starts[&"esperanza_ii"], "Ramón's cove keeps its cell")


func test_the_houses_hold_their_things_and_the_parts_lie_behind_them() -> void:
	var built := IslandLayout.build(_drawn())
	for item_id: StringName in [&"toronja", &"camara_bici", &"mirror", &"botija", &"vhf"]:
		for cell: Vector2i in _cells_of(built, item_id):
			assert_true(built.terrain.is_shaded(cell), "%s is in a house" % item_id)
	var drums_inside: int = 0
	for pickup: Dictionary in built.pickups:
		if pickup["item_id"] == &"tanque_55" and built.terrain.is_shaded(pickup["cell"]):
			drums_inside += pickup["count"]
	assert_eq(drums_inside, 2, "2 drums in a house, 2 with the parts")
	var start: Vector2i = _drawn().route_starts[&"almendron"]
	for item_id: StringName in [&"pliers", &"propela", &"nails"]:
		for cell: Vector2i in _cells_of(built, item_id):
			assert_false(built.terrain.is_shaded(cell), "%s lies outside" % item_id)
			assert_lte(Vector2(cell).distance_to(Vector2(start)), 3.0, "%s by the almendrón's start" % item_id)
	var shaded_signs: int = 0
	for entry: Dictionary in built.signs:
		if built.terrain.is_shaded(entry["cell"]):
			shaded_signs += 1
	assert_eq(shaded_signs, 3, "a slogan in each house; the crossed sticks outside")
	# Each slogan has a reply written under it, in both tongues.
	var replied: int = 0
	for sign_data: IslandSignData in _drawn().signs:
		if [&"slogan", &"muro_avanzada", &"muro_plan"].has(sign_data.look):
			replied += 1
			assert_true(sign_data.text_es.contains("y debajo"), "%s: a reply under the slogan" % sign_data.glyph)
			assert_true(sign_data.text_en.contains("under it"), "%s: in English too" % sign_data.glyph)
	assert_eq(replied, 3, "three walls, each with a word of its own")


func test_three_roofs_three_blocks() -> void:
	var built := IslandLayout.build(_drawn())
	var blocks: Array[Array] = SandbarIsland.roof_blocks(SandbarIsland.shelter_block(built))
	assert_eq(blocks.size(), 3, "three houses")
	for block: Array in blocks:
		assert_eq(block.size(), 9, "a 3x3 roof")
	var bunker := IslandLayout.build(coast)
	assert_eq(SandbarIsland.roof_blocks(SandbarIsland.shelter_block(bunker)).size(), 1, "one post")
	# Corner to corner is one block; two apart are two.
	var touching: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 1), Vector2i(5, 5)]
	assert_eq(SandbarIsland.roof_blocks(touching).size(), 2)


func test_the_well_and_the_dock() -> void:
	var drawn: IslandLayoutData = _drawn()
	var built := IslandLayout.build(drawn)
	var well: Vector2i = built.drink_spots[1]
	assert_true(POINT.has_point(well), "the second drinking spot is on the point")
	var decor: Dictionary = {}
	for entry: Dictionary in built.decor:
		decor[entry["decor_id"]] = entry["cell"]
	assert_eq(decor.get(&"pozo_oxidado"), well + Vector2i.UP, "the rusted well stands over its drinking cell")
	assert_true(decor.has(&"muelle"), "the dock")
	assert_true(POINT.has_point(decor.get(&"muelle", Vector2i(-1, -1))), "on the bay by the houses")
	assert_lte(Vector2(_cells_of(built, &"bidon")[0]).distance_to(Vector2(decor[&"muelle"])), 1.5, "the fuel jug on the dock")
	assert_eq(drawn.drink_effects.size(), coast.drink_effects.size(), "the lagoon's brackish water")
	for k: int in coast.drink_effects.size():
		var ours: EffectData = drawn.drink_effects[k]
		var theirs: EffectData = coast.drink_effects[k]
		assert_eq([ours.meter, ours.amount, ours.delay_s], [theirs.meter, theirs.amount, theirs.delay_s], "drink effect %d as the lagoon's" % k)
	var looks := DecorArtData.standard()
	for id: StringName in [&"pozo_oxidado", &"muelle"]:
		var look: DecorLook = looks.look_for(id, built.terrain.terrain_at(decor[id]))
		assert_true(look != null and look.texture != null, "%s is drawn" % id)
		# barcos-de-verdad: the dock stands on its piles over the water, its land end flat on the ground (Pier).
		assert_true(look.upright, "%s stands" % id)


func test_the_coast_matches_the_standards() -> void:
	var standard := IslandLayout.build(coast)
	var built := IslandLayout.build(_drawn())
	assert_eq(built.size, standard.size)
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var ours: DataEnums.Terrain = built.terrain.terrain_at(cell)
			var theirs: DataEnums.Terrain = standard.terrain.terrain_at(cell)
			if ours == theirs:
				continue
			assert_true(POINT.has_point(cell), "%s differs only on the point" % cell)
			assert_false(WATER.has(ours) or WATER.has(theirs), "%s: water is water in both" % cell)
	assert_eq(built.palms, standard.palms, "the same palms")
	assert_eq(built.drink_spots[0], standard.drink_spots[0], "the same lagoon")
	assert_eq(built.raft_site, standard.raft_site)
	assert_eq(built.workbench, standard.workbench)
	assert_eq(built.landing_cells(), standard.landing_cells(), "the same landing")


func test_the_rocky_point_still_narrows() -> void:
	var built := IslandLayout.build(_drawn())
	var widths: Dictionary[int, int] = {}
	for cell: Vector2i in built.terrain.cells:
		if built.terrain.terrain_at(cell) == T.ROCK:
			widths[cell.y] = widths.get(cell.y, 0) + 1
	var rows: Array = widths.keys()
	rows.sort()
	var widest: int = 0
	for row: int in rows:
		widest = maxi(widest, widths[row])
	for row: int in rows.slice(rows.size() - 3):
		assert_lte(widths[row] * 2, widest, "rock row %d is %d wide, at most half of %d" % [row, widths[row], widest])


func test_everything_is_in_reach_of_a_lone_arrival() -> void:
	var built := IslandLayout.build(_drawn())
	var goals: Array[Vector2i] = [built.raft_site, built.workbench]
	goals.append_array(built.palms)
	goals.append_array(built.drink_spots)
	for entry: Dictionary in built.signs:
		goals.append(entry["cell"])
	for pickup: Dictionary in built.pickups:
		goals.append(pickup["cell"])
	for route_id: StringName in built.route_starts:
		goals.append(built.route_starts[route_id])
	for start: Vector2i in built.landing_cells():
		var reach: Dictionary[Vector2i, bool] = built.reachable_from(start)
		for goal: Vector2i in goals:
			assert_true(reach.has(goal), "%s reaches %s" % [start, goal])


func test_the_almendrons_car_waits_on_the_water_beside_its_parts() -> void:
	var built := IslandLayout.build(_drawn())
	var start: Vector2i = built.route_starts.get(&"almendron", Vector2i(-1, -1))
	assert_true(POINT.has_point(start), "on the point")
	assert_eq(built.terrain.terrain_at(start), T.ROCK)
	var water: Vector2i = IslandRoutes.shore_water_cell(built.terrain, built.size, start, [] as Array[Vector2i])
	assert_ne(water, Vector2i(-1, -1))
	assert_lte(Vector2(water).distance_to(Vector2(start)), 1.5, "the car floats right beside its start")
	assert_gt(water.x, start.x, "on the point's east shore")


func test_the_almendron_rolls_in_the_village() -> void:
	ChainVariants.pin(COAST, VILLAGE)
	var offered: int = 0
	var runs: int = 0
	for seed_value: int in range(1, 201):
		var layout: IslandLayoutData = IslandSource.resolve(COAST, INDEX, seed_value, catalog)["layout"]
		var ids: Array[StringName] = IslandRoutes.offered_ids(layout)
		assert_true(ids.has(&"raft"), "seed %d offers the raft" % seed_value)
		runs += 1
		if ids.has(&"almendron"):
			offered += 1
	assert_eq(runs, 200)
	assert_between(offered, 90, 150, "the almendrón on 45%-75% of 200 villages")


func test_the_village_content_passes_the_check() -> void:
	assert_eq(ContentValidator.validate(catalog).size(), 0)
	for glyph: IslandGlyphData in village.layout.pickups:
		assert_true(catalog.has_entry(&"items", glyph.item_id), "%s resolves" % glyph.item_id)
	for sign_data: IslandSignData in village.layout.signs:
		assert_false(sign_data.text_es.is_empty())
		assert_false(sign_data.text_en.is_empty())


# --- a building over each roof ----------------------------------------------------------------------


func test_three_houses_stand_in_the_village_and_one_post_on_the_bunker() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = _drawn()
	add_child_autofree(island)
	var blocks: Array[Array] = SandbarIsland.roof_blocks(SandbarIsland.shelter_block(island.built))
	var names: Array[String] = ["Shelter", "Shelter2", "Shelter3"]
	for k: int in names.size():
		var house := island.get_node_or_null(NodePath(names[k])) as Node2D
		assert_not_null(house, "%s stands" % names[k])
		if house == null:
			continue
		assert_eq(house.scene_file_path, "res://scenes/art/casa_pescador.tscn", "a fisherman's house")
		var block: Array = blocks[k]
		var west: int = 999
		var east: int = -1
		var back: int = 999
		for cell: Vector2i in block:
			west = mini(west, cell.x)
			east = maxi(east, cell.x)
			back = mini(back, cell.y)
		assert_eq(house.position, Vector2((west + east + 1) * IslandLayout.TILE / 2.0, back * IslandLayout.TILE), "%s centred on its roof's back edge" % names[k])
	assert_null(island.get_node_or_null(^"Shelter4"))
	var bunker := ISLAND_SCENE.instantiate() as SandbarIsland
	bunker.layout = coast
	add_child_autofree(bunker)
	var post := bunker.get_node_or_null(^"Shelter") as Node2D
	assert_not_null(post)
	if post != null:
		assert_eq(post.scene_file_path, "res://scenes/art/garita.tscn", "the watch post")
		assert_eq(post.position, Vector2((63 + 67 + 1) * IslandLayout.TILE / 2.0, 38 * IslandLayout.TILE), "where it always stood")
	assert_null(bunker.get_node_or_null(^"Shelter2"), "one post")


func test_the_village_art_is_named_per_variant() -> void:
	var art := ShelterArtData.standard()
	assert_eq(art.shelter_of(_drawn()).resource_path, "res://scenes/art/casa_pescador.tscn")
	assert_eq(art.shelter_of(coast).resource_path, "res://scenes/art/garita.tscn")
	assert_true(art.hut_shade_for(COAST, COAST, VILLAGE), "the houses take the hut shade")
	assert_false(art.hut_shade_for(COAST, COAST), "the post keeps its own")
	assert_true(art.hut_shade_for(&"sandbar", &"sandbar", &"nope"), "a variant with no entry reads its island's")


# --- the items ----------------------------------------------------------------------------------------


func test_the_grapefruit_its_steak_and_the_bicycle_tube_are_data() -> void:
	var grapefruit: ItemData = _item(&"toronja")
	assert_not_null(grapefruit)
	if grapefruit == null:
		return
	assert_eq(grapefruit.category, ItemData.Category.FOOD)
	assert_eq(grapefruit.cooks_into, &"bistec_toronja")
	assert_eq(grapefruit.cook_time_s, 20.0)
	var gains: Dictionary = {}
	for effect: EffectData in grapefruit.uses[0].effects:
		gains[effect.meter] = effect.amount
	assert_eq(gains, {M.HUNGER: 5.0, M.THIRST: -2.0}, "+5 hunger, thirst -2")
	var steak: ItemData = _item(&"bistec_toronja")
	assert_not_null(steak)
	if steak != null:
		var limited: Array[EffectData] = []
		for effect: EffectData in steak.uses[0].effects:
			if effect.meter == M.HUNGER:
				assert_eq(effect.amount, 8.0, "+8 hunger")
				assert_eq(effect.limit, EffectData.Limit.NONE, "the food every time")
			elif effect.meter == M.MORALE:
				assert_eq(effect.amount, 5.0, "+5 morale")
				limited.append(effect)
		assert_eq(limited.size(), 1)
		assert_eq(limited[0].limit, EffectData.Limit.ONCE_PER_DAY, "once a day")
	var tube: ItemData = _item(&"camara_bici")
	assert_not_null(tube)
	if tube != null:
		assert_eq(tube.weight, 1.0)
		assert_eq(tube.stack_size, 4)
		assert_true(tube.tags.has(DataEnums.ItemTag.MATERIAL))
	for id: StringName in [&"toronja", &"bistec_toronja", &"camara_bici"]:
		var item: ItemData = _item(id)
		assert_true(item != null and item.sprite != null, "%s has its icon" % id)


func test_one_player_eats_a_grapefruit() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.local_player = false
	add_child_autofree(body)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"toronja", 1)
	body.meters.hunger = 40.0
	body.meters.thirst = 60.0
	var slot_index: int = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"toronja":
			slot_index = index
	assert_true(ItemUser.use(body, slot_index, 0))
	assert_eq(body.meters.hunger, 45.0, "+5 hunger")
	assert_eq(body.meters.thirst, 58.0, "and the bitterness dries the mouth")
	assert_eq(body.inventory.count_id(&"toronja"), 0, "eaten")


func test_one_player_roasts_a_grapefruit_into_its_steak() -> void:
	var session: CoopSession = CrossingRig.make_session(self, 1)
	var body: PlayerBody = session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position
	fire.roast.set_physics_process(false)
	fire.light()
	body.inventory.add(&"toronja", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"toronja":
			body.held_slot = index
	var sticks: Asador = fire.roast
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_PUT, "a grapefruit goes on the sticks")
	(sticks.get(&"interactable") as Interactable).interacted.emit(body)
	assert_eq(sticks.count, 1)
	body.held_slot = -1
	sticks.advance(19.9)
	assert_false(sticks.cooked, "not before 20 s")
	sticks.advance(0.2)
	assert_true(sticks.cooked, "roasted in 20 s")
	(sticks.get(&"interactable") as Interactable).interacted.emit(body)
	assert_eq(body.inventory.count_id(&"bistec_toronja"), 1, "a grapefruit steak in the bag")


func test_two_bicycle_tubes_and_a_rag_make_an_inner_tube() -> void:
	var recipe := catalog.get_entry(&"recipes", &"camaras_de_bici") as RecipeData
	assert_not_null(recipe)
	if recipe == null:
		return
	assert_eq(recipe.station, RecipeData.Station.WORKBENCH)
	assert_eq(recipe.inputs, {&"camara_bici": 2, &"cloth": 1} as Dictionary[StringName, int])
	assert_eq(recipe.time_s, 30.0)
	assert_eq(recipe.output_item_id, &"inner_tube")
	assert_eq(recipe.output_count, 1)
	assert_eq(recipe.availability, RecipeData.Availability.KNOWN, "known to every player from the start")
	# One player alone at a bench makes it.
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.local_player = false
	add_child_autofree(body)
	var bench := Workbench.new()
	add_child_autofree(bench)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"camara_bici", 1)
	body.inventory.add(&"cloth", 1)
	assert_false(body.crafter.start(recipe, bench), "one tube is not enough")
	body.inventory.add(&"camara_bici", 1)
	assert_true(body.crafter.start(recipe, bench))
	var held: float = 0.0
	while body.crafter.is_crafting() and held < 200.0:
		body.crafter.advance(0.5)
		held += 0.5
	assert_eq(body.inventory.count_id(&"inner_tube"), 1, "one inner tube")
	assert_eq(body.inventory.count_id(&"camara_bici"), 0)
	assert_eq(body.inventory.count_id(&"cloth"), 0)
	assert_between(held, 30.0, 130.0, "30 s of work, longer when tired")


# The host's player in a session of its own, as a run keeps one.
func _player_in_a_session() -> PlayerBody:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	return body


func _morale_of_the_steak() -> EffectData:
	for effect: EffectData in _item(&"bistec_toronja").uses[0].effects:
		if effect.meter == M.MORALE:
			return effect
	return null


func test_the_steaks_morale_lands_once_a_day() -> void:
	var body := _player_in_a_session()
	var morale: EffectData = _morale_of_the_steak()
	var hunger: EffectData = null
	for effect: EffectData in _item(&"bistec_toronja").uses[0].effects:
		if effect.meter == M.HUNGER:
			hunger = effect
	body.meters.morale = 50.0
	body.meters.hunger = 20.0
	EffectApplier.apply(morale, body, body)
	EffectApplier.apply(hunger, body, body)
	assert_eq(body.meters.morale, 55.0, "the first steak of the day lifts morale")
	assert_eq(body.meters.hunger, 28.0)
	EffectApplier.apply(morale, body, body)
	EffectApplier.apply(hunger, body, body)
	assert_eq(body.meters.morale, 55.0, "the second steak that day does not")
	assert_eq(body.meters.hunger, 36.0, "but it still feeds")
	WeatherManager.sky.clock.day += 1
	EffectApplier.apply(morale, body, body)
	assert_eq(body.meters.morale, 60.0, "the next day it lifts morale again")


func test_each_player_has_their_own_steak_a_day() -> void:
	var body := _player_in_a_session()
	var other := PLAYER_SCENE.instantiate() as PlayerBody
	other.local_player = false
	body.get_parent().add_child(other)
	var morale: EffectData = _morale_of_the_steak()
	body.meters.morale = 50.0
	other.meters.morale = 50.0
	EffectApplier.apply(morale, body, body)
	EffectApplier.apply(morale, other, other)
	assert_eq(body.meters.morale, 55.0)
	assert_eq(other.meters.morale, 55.0, "a teammate's steak is their own")


func test_an_effect_with_no_limit_or_no_session_always_lands() -> void:
	var bare := PLAYER_SCENE.instantiate() as PlayerBody
	bare.local_player = false
	add_child_autofree(bare)
	var morale: EffectData = _morale_of_the_steak()
	bare.meters.morale = 50.0
	EffectApplier.apply(morale, bare, bare)
	EffectApplier.apply(morale, bare, bare)
	assert_eq(bare.meters.morale, 60.0, "a bare body has no record to claim from")
	var body := _player_in_a_session()
	var free := EffectData.new()
	free.meter = M.MORALE
	free.amount = 1.0
	body.meters.morale = 50.0
	for i: int in 3:
		EffectApplier.apply(free, body, body)
	assert_eq(body.meters.morale, 53.0, "no limit: every time")
	var once := EffectData.new()
	once.meter = M.MORALE
	once.amount = 1.0
	once.limit = EffectData.Limit.ONCE_PER_RUN
	EffectApplier.apply(once, body, body)
	WeatherManager.sky.clock.day += 1
	EffectApplier.apply(once, body, body)
	assert_eq(body.meters.morale, 54.0, "once a run: once, whatever the day")
	assert_ne(EffectApplier.limit_key(once, body), EffectApplier.limit_key(free, body), "an unsaved effect is keyed by itself")
