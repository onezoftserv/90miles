extends GutTest
## la-red-fantasma (island-generation "Starter POIs", "A starter POI is an extra", "Starts in the
## island text"), with exactly 1 player, offline (no hosting, no port, no second peer): a route the
## island offers whose chain row names a starter POI gets it, after every other step and on its own
## stream, by the rules every POI follows; it is not one of the island's zones, a starter that fits
## nowhere is skipped, and nothing placed before moves. The island text records it as a `start` line.
## The ghost net is the reef turtle's starter POI.

const REEF: StringName = &"reef_traps"
const NET: StringName = &"red_fantasma"
const TURTLE: StringName = &"turtle"
const T := DataEnums.Terrain
## Islands 3 to 6 (ramp stages 1 to 4) for these run seeds, generated once for the file.
const INDEXES: Array[int] = [3, 4, 5, 6]
const SEEDS: int = 2

## "<run seed>/<index>" -> the island from a reef copy that always offers the turtle, with her net,
## and the same from a copy whose turtle row names no starter POI.
var with_net: Dictionary[String, GeneratedIsland] = {}
var without_net: Dictionary[String, GeneratedIsland] = {}


func before_all() -> void:
	var forced: ChainData = _reef(true, NET)
	var bare: ChainData = _reef(true, &"")
	for index: int in INDEXES:
		for run_seed: int in range(1, SEEDS + 1):
			var key: String = "%d/%d" % [run_seed, index]
			with_net[key] = IslandGenerator.generate(run_seed, index, forced)
			without_net[key] = IslandGenerator.generate(run_seed, index, bare)


# A copy of the reef whose turtle row is guaranteed (when `forced`) and names `starter` as its
# starter POI. Its rows are copied one by one, so the shipped chain is never touched. el-varadero
# (2026-12-12): every other row's starter POI is cleared (the wreck's haul-out), so these islands
# hold the net alone; test_el_varadero.gd checks the two on one island.
func _reef(forced: bool, starter: StringName) -> ChainData:
	var chain := (GameState.content.get_entry(&"chains", REEF) as ChainData).duplicate() as ChainData
	var rows: Array[ChainRouteEntryData] = []
	for row: ChainRouteEntryData in chain.routes:
		var copy := row.duplicate() as ChainRouteEntryData
		copy.starter_poi_id = &""
		if copy.route_id == TURTLE:
			if forced:
				copy.guaranteed = true
				copy.chance = 1.0
			copy.starter_poi_id = starter
		else:
			# 2026-12-12 (la-tabla, el-almendron): the board's shack and the car are starters too; a
			# second starter is placed after the net and may move with it, so the copy names the net
			# alone (run seeds 2 on islands 4 and 5 roll another starter beside the turtle).
			copy.starter_poi_id = &""
			copy.starter_required = false
		rows.append(copy)
	chain.routes = rows
	return chain


# A painted island for the placer alone: deep water, two tiles of shallows, then 30x14 tiles of land
# whose coast is beach in the west and rock in the east (all beach when `rock_coast` is false), scrub
# inland.
func _painted(rock_coast: bool) -> Dictionary:
	var grid := IslandGrid.new(40, 24)
	var land: PackedInt32Array = grid.filled(0)
	for y: int in range(5, 19):
		for x: int in range(5, 35):
			land[grid.index_of(Vector2i(x, y))] = 1
	var water: PackedInt32Array = grid.filled(0)
	for i: int in land.size():
		water[i] = 1 - land[i]
	var to_water: PackedInt32Array = grid.chebyshev_from(water)
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	var terrain: PackedInt32Array = grid.filled(T.DEEP)
	for i: int in terrain.size():
		if land[i] == 0:
			terrain[i] = T.SHALLOWS if to_land[i] <= 2 else T.DEEP
		elif to_water[i] <= 2:
			terrain[i] = T.ROCK if rock_coast and grid.cell_of(i).x >= 20 else T.BEACH
		else:
			terrain[i] = T.SCRUB
	return {"grid": grid, "terrain": terrain, "to_water": to_water, "lee_coast": grid.filled(0), "shore_width": 2}


# A chain of the raft (guaranteed) and the turtle, whose row names the net, with a band the painted
# island can meet.
func _tiny_chain(starter: StringName = NET) -> ChainData:
	var chain := ChainData.new()
	chain.id = REEF
	var raft := ChainRouteEntryData.new()
	raft.route_id = &"raft"
	raft.guaranteed = true
	var turtle := ChainRouteEntryData.new()
	turtle.route_id = TURTLE
	turtle.starter_poi_id = starter
	chain.routes = [raft, turtle] as Array[ChainRouteEntryData]
	chain.poi_walk_s = {NET: Vector2(0.0, 100.0)} as Dictionary[StringName, Vector2]
	return chain


# A placer over `painted` landed on the west beach, offering `offered`, with every step before the
# starters' done (nothing else placed).
func _placer(chain: ChainData, painted: Dictionary, offered: Array[StringName]) -> PoiPlacer:
	var placer := PoiPlacer.new(chain, GameState.content, painted)
	var landing: Array[Vector2i] = [Vector2i(5, 12)]
	placer.landing = landing
	placer.walk = placer.grid.chamfer_walk(placer.walkable, landing[0])
	placer.routes = offered.duplicate()
	return placer


func _rng(value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = value
	return rng


func _beside(built: IslandLayout, cell: Vector2i, kind: DataEnums.Terrain) -> bool:
	for step: Vector2i in IslandLayout.STEPS:
		if built.terrain.terrain_at(cell + step) == kind:
			return true
	return false


func _lines_but_starts(text: String) -> PackedStringArray:
	var kept := PackedStringArray()
	for line: String in text.split("\n"):
		if not line.begins_with("start "):
			kept.append(line)
	return kept


# The canonical text of `layout` with its start lines replaced by `starts` (put after `routes`).
func _with_starts(layout: IslandLayoutData, starts: PackedStringArray) -> String:
	var out := PackedStringArray()
	for line: String in IslandLayoutWriter.write(layout).split("\n"):
		if line.begins_with("start "):
			continue
		out.append(line)
		if line.begins_with("routes "):
			out.append_array(starts)
	return "\n".join(out)


# --- data ----------------------------------------------------------------------------------------

func test_the_ghost_net_is_data_and_the_reef_turtle_names_it() -> void:
	var net := GameState.content.get_entry(&"pois", NET) as PoiData
	assert_not_null(net, "pois/red_fantasma.tres")
	if net == null:
		return
	assert_eq(net.name_es, "La red fantasma")
	assert_eq(net.name_en, "The ghost net")
	assert_false(net.description_es.is_empty())
	assert_false(net.description_en.is_empty())
	assert_eq(net.placement, DataEnums.Placement.SHORELINE, "on the shore")
	assert_eq(net.anchor_terrain, [T.ROCK] as Array[DataEnums.Terrain], "snagged on the rock")
	assert_true(net.needs_shoreline_access, "beside the shallows, where Vieja is")
	assert_eq(net.min_distance_tiles, 12)
	assert_eq(net.loot.size(), 0, "no loot: the reef's rope budget stays as it was")
	var turtle: ChainRouteEntryData = null
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	for row: ChainRouteEntryData in chain.routes:
		if row.route_id == TURTLE:
			turtle = row
	assert_not_null(turtle)
	if turtle == null:
		return
	assert_eq(turtle.starter_poi_id, NET, "the turtle's starter POI")
	assert_eq(turtle.chance, 0.7, "the net is still there 70% of the time")
	assert_false(turtle.guaranteed)
	assert_true(turtle.hint_es.contains("red fantasma"), "her hint says where she is")
	assert_eq(chain.poi_walk_s.get(NET), Vector2(12.0, 40.0), "the template's band")
	var bands: Dictionary[int, Vector2] = {3: Vector2(12.0, 36.0), 4: Vector2(12.0, 40.0), 5: Vector2(12.0, 50.0), 6: Vector2(14.0, 60.0)}
	for index: int in bands:
		assert_eq(IslandGrowth.at_index(chain, index).poi_walk_s.get(NET), bands[index], "island %d's band" % index)
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


# --- the step on a painted island ----------------------------------------------------------------

func test_the_step_places_the_net_by_the_poi_rules_with_its_own_dice() -> void:
	var painted: Dictionary = _painted(true)
	var offered: Array[StringName] = [&"raft", TURTLE]
	var anchors: Dictionary[Vector2i, bool] = {}
	for value: int in range(1, 21):
		var placer := _placer(_tiny_chain(), painted, offered)
		placer.place_starters(_rng(value))
		assert_true(placer.starters.has(TURTLE), "seed %d: the net is placed" % value)
		if not placer.starters.has(TURTLE):
			continue
		var start: Dictionary = placer.starters[TURTLE]
		var anchor: Vector2i = start["anchor"]
		var i: int = placer.grid.index_of(anchor)
		assert_eq(start["id"], NET)
		assert_eq(placer.terrain[i], T.ROCK, "seed %d: on rock" % value)
		assert_eq(placer.to_water[i], 1, "seed %d: on the shoreline" % value)
		var shallows: bool = false
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			if placer.terrain[placer.grid.index_of(anchor + step)] == T.SHALLOWS:
				shallows = true
		assert_true(shallows, "seed %d: beside the shallows" % value)
		assert_gte(placer.walk[i], 0, "seed %d: walked to from the landing" % value)
		assert_eq(start["centre"], anchor, "no pieces: its centre is its anchor")
		assert_eq(placer.pois.size(), 0, "not one of the island's zones")
		assert_eq(placer.pickups.size(), 0, "no loot")
		assert_eq(placer.failures, PackedStringArray(), "never a failure")
		assert_eq(placer.routes, offered, "the routes are untouched")
		anchors[anchor] = true
		# The same dice give the same cell.
		var again := _placer(_tiny_chain(), painted, offered)
		again.place_starters(_rng(value))
		assert_eq(again.starters.get(TURTLE, {}).get("anchor", Vector2i(-1, -1)), anchor, "seed %d: the same cell again" % value)
	assert_gt(anchors.size(), 1, "its own dice choose among the shore cells that fit")


func test_the_net_keeps_its_distance_from_every_zone() -> void:
	var painted: Dictionary = _painted(true)
	var offered: Array[StringName] = [&"raft", TURTLE]
	for value: int in range(1, 21):
		var placer := _placer(_tiny_chain(), painted, offered)
		# The east shore's middle holds a zone already.
		placer.pois.append({"id": &"balsa_vacia", "anchor": Vector2i(34, 12), "centre": Vector2i(34, 12)})
		placer.place_starters(_rng(value))
		assert_true(placer.starters.has(TURTLE), "seed %d: there is room for it" % value)
		if placer.starters.has(TURTLE):
			var anchor: Vector2i = placer.starters[TURTLE]["anchor"]
			assert_gte((anchor - Vector2i(34, 12)).length_squared(), 12 * 12, "seed %d: 12 tiles from the zone" % value)
		assert_eq(placer.pois.size(), 1, "the zone stays the only zone")


func test_a_starter_comes_only_with_its_route() -> void:
	var raft_only: Array[StringName] = [&"raft"]
	var placer := _placer(_tiny_chain(), _painted(true), raft_only)
	placer.place_starters(_rng(1))
	assert_eq(placer.starters.size(), 0, "no turtle, no net")
	assert_eq(placer.starters_missed.size(), 0)
	var offered: Array[StringName] = [&"raft", TURTLE]
	var unnamed := _placer(_tiny_chain(&""), _painted(true), offered)
	unnamed.place_starters(_rng(1))
	assert_eq(unnamed.starters.size(), 0, "a row that names no starter POI gets none")


func test_a_starter_that_fits_nowhere_is_skipped_and_its_route_stays() -> void:
	var offered: Array[StringName] = [&"raft", TURTLE]
	var placer := _placer(_tiny_chain(), _painted(false), offered)
	placer.place_starters(_rng(1))
	assert_eq(placer.starters.size(), 0, "no shoreline rock, no net")
	assert_eq(placer.starters_missed, [TURTLE] as Array[StringName])
	assert_eq(placer.failures, PackedStringArray(), "never a failure")
	assert_eq(placer.routes, offered, "the turtle is still offered")


# --- real reefs ----------------------------------------------------------------------------------

func test_every_forced_reef_gets_the_net_by_its_rules() -> void:
	for key: String in with_net:
		var island: GeneratedIsland = with_net[key]
		var built: IslandLayout = island.built
		assert_false(island.fallback, "%s: not the fallback" % key)
		assert_true(island.layout.route_ids.has(TURTLE), "%s: offers the turtle" % key)
		assert_true(island.layout.route_starts.has(TURTLE), "%s: holds her net" % key)
		if not island.layout.route_starts.has(TURTLE):
			continue
		var anchor: Vector2i = island.layout.route_starts[TURTLE]
		assert_eq(island.layout.route_start_pois[TURTLE], NET)
		assert_eq(built.route_starts[TURTLE], anchor, "the built island reads it")
		assert_eq(built.terrain.terrain_at(anchor), T.ROCK, "%s: on rock" % key)
		assert_true(_beside(built, anchor, T.SHALLOWS), "%s: beside the shallows" % key)
		for placed: Dictionary in island.pois:
			assert_ne(placed["id"], NET, "%s: not one of the island's zones" % key)
			assert_gte((anchor - (placed["anchor"] as Vector2i)).length_squared(), 12 * 12, "%s: 12 tiles from %s" % [key, placed["id"]])
		for pickup: Dictionary in built.pickups:
			assert_ne(pickup["cell"], anchor, "%s: nothing lies on it" % key)
		var index: int = key.get_slice("/", 1).to_int()
		var run_seed: int = key.get_slice("/", 0).to_int()
		var band: Vector2 = IslandShapes.at_index(IslandGrowth.at_index(_reef(true, NET), index), run_seed, index).poi_walk_s[NET]
		var astar: AStarGrid2D = ReefSamples.walk_grid(built)
		var seconds: float = ReefSamples.seconds(astar, built.landing_cells()[0], anchor)
		assert_between(seconds, band.x, band.y, "%s: a lone walker reaches it inside its band" % key)
		gut.p("%s: the net at %s, %.1f s from the landing (band %.0f-%.0f)" % [key, anchor, seconds, band.x, band.y])


func test_the_net_moves_nothing_else() -> void:
	for key: String in with_net:
		var island: GeneratedIsland = with_net[key]
		var plain: GeneratedIsland = without_net[key]
		assert_eq(island.attempts, plain.attempts, "%s: the same attempt passes" % key)
		assert_eq(island.pois, plain.pois, "%s: the same zones" % key)
		var text: String = IslandLayoutWriter.write(island.layout)
		var plain_text: String = IslandLayoutWriter.write(plain.layout)
		assert_eq(_lines_but_starts(text), _lines_but_starts(plain_text), "%s: the same text but the start" % key)
		assert_false(plain_text.contains("\nstart "), "%s: no start without a starter POI" % key)
		var starts: PackedStringArray = []
		for line: String in text.split("\n"):
			if line.begins_with("start "):
				starts.append(line)
		assert_eq(starts.size(), 1, "%s: one start line" % key)
		if starts.size() == 1:
			var anchor: Vector2i = island.layout.route_starts[TURTLE]
			assert_eq(starts[0], "start turtle red_fantasma %d %d" % [anchor.x, anchor.y])
			var lines: PackedStringArray = text.split("\n")
			assert_eq(lines.find(starts[0]), lines.find("routes %s" % ",".join(PackedStringArray(island.layout.route_ids))) + 1, "%s: right after the routes" % key)
		assert_ne(island.island_hash, plain.island_hash, "%s: the net is part of the island" % key)


# --- the island text -----------------------------------------------------------------------------

func test_the_start_survives_the_island_text() -> void:
	var island: GeneratedIsland = with_net["1/3"]
	var text: String = IslandLayoutWriter.write(island.layout)
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, GameState.content)
	assert_not_null(parsed, "the writer's own text parses")
	if parsed == null:
		return
	assert_eq(parsed.route_starts, island.layout.route_starts)
	assert_eq(parsed.route_start_pois, island.layout.route_start_pois)
	assert_eq(IslandLayoutWriter.write(parsed), text)
	assert_eq(IslandLayoutWriter.digest(parsed), island.island_hash, "a mismatched client ends on the host's island")
	var built := IslandLayout.build(parsed)
	assert_eq(built.route_starts, island.built.route_starts)
	assert_true(built.decor.has({"cell": island.layout.route_starts[TURTLE], "decor_id": NET}), "the net stands there as scenery")


func test_a_bad_start_is_refused() -> void:
	var island: GeneratedIsland = with_net["1/3"]
	var layout: IslandLayoutData = island.layout
	var anchor: Vector2i = layout.route_starts[TURTLE]
	var other: String = ""
	for route_id: String in ["gulf_stream", "dolphins", "fishing_boat", "tarp_sail", "wreck_repair", "binoculars_swim"]:
		if not layout.route_ids.has(StringName(route_id)):
			other = route_id
			break
	assert_ne(other, "", "a route the island does not offer")
	var good: String = "start turtle red_fantasma %d %d" % [anchor.x, anchor.y]
	assert_not_null(IslandLayoutWriter.parse(_with_starts(layout, PackedStringArray([good])), GameState.content), "the good line parses")
	var bad: Dictionary[String, PackedStringArray] = {
		"three parts": PackedStringArray(["start turtle red_fantasma %d" % anchor.x]),
		"a cell that is not a number": PackedStringArray(["start turtle red_fantasma x %d" % anchor.y]),
		"two starts for the turtle": PackedStringArray([good, "start turtle red_fantasma 1 1"]),
		"a POI that does not exist": PackedStringArray(["start turtle no_such_poi %d %d" % [anchor.x, anchor.y]]),
		"a route not offered": PackedStringArray(["start %s red_fantasma %d %d" % [other, anchor.x, anchor.y]]),
		"a cell off the map": PackedStringArray(["start turtle red_fantasma 999 %d" % anchor.y]),
		"a negative cell": PackedStringArray(["start turtle red_fantasma -1 %d" % anchor.y]),
	}
	for what: String in bad:
		assert_null(IslandLayoutWriter.parse(_with_starts(layout, bad[what]), GameState.content), "refused: %s" % what)


func test_a_layout_reports_a_bad_start() -> void:
	var layout := (with_net["1/3"].layout).duplicate() as IslandLayoutData
	layout.route_starts = {&"dolphins": Vector2i(1, 1)} as Dictionary[StringName, Vector2i]
	layout.route_start_pois = {&"dolphins": NET} as Dictionary[StringName, StringName]
	if not layout.route_ids.has(&"dolphins"):
		assert_gt(IslandLayout.build(layout).problems().size(), 0, "a start of a route the island does not offer")
	layout.route_starts = {TURTLE: Vector2i(1, 1)} as Dictionary[StringName, Vector2i]
	layout.route_start_pois = {} as Dictionary[StringName, StringName]
	assert_gt(IslandLayout.build(layout).problems().size(), 0, "a start that names no POI")
	layout.route_starts = {} as Dictionary[StringName, Vector2i]
	layout.route_start_pois = {TURTLE: NET} as Dictionary[StringName, StringName]
	assert_gt(IslandLayout.build(layout).problems().size(), 0, "a POI with no cell")
	layout.route_starts = {TURTLE: Vector2i(1, 1)} as Dictionary[StringName, Vector2i]
	assert_eq(IslandLayout.build(layout).problems(), PackedStringArray(), "a whole start on the map is sound")


func test_an_island_without_the_turtle_keeps_its_text() -> void:
	# The shipped reef rolls its routes as before; an island that does not offer the turtle has no start.
	# el-varadero (2026-12-12): nor the wreck, whose haul-out is a starter POI too.
	for run_seed: int in range(1, 4):
		var island: GeneratedIsland = ReefSamples.island(run_seed)
		var text: String = IslandLayoutWriter.write(island.layout)
		if island.layout.route_ids.has(TURTLE) or island.layout.route_ids.has(&"wreck_repair"):
			continue
		assert_eq(island.layout.route_starts.size(), 0, "seed %d: no start" % run_seed)
		assert_false(text.contains("\nstart "), "seed %d: no start line" % run_seed)
		assert_eq(island.built.decor.size(), 1, "seed %d: no scenery on a generated reef but its empty raft" % run_seed)
