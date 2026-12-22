extends GutTest
## reef-growth "The growth table", "A reef grows along the journey", "Zones by stage", "One arc and
## a shortest spine", "Zones spread", "The tour grows", "Each stage has its fallback island" and
## "The same reef on every peer". The reefs are islands 3 to 5 of the journey (ramp stages 1 to 3)
## and a reef painted at island 6, the final bar's index (stage 4, as a fixture journey has it);
## each is generated from the template `reef_traps.tres` with the row of `island_growth.tres` its
## stage reads. Nothing here reads the party: walks and tours are a lone arrival's. The last test
## runs a real offline session with exactly 1 player (no hosting, no port, no second peer).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const REEF: StringName = &"reef_traps"
const INDEXES: Array[int] = [3, 4, 5, 6]
const SEEDS: int = 10
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## The grid of each reef of the journey.
## Re-pinned 2026-12-11 (islas-grandes): the reefs grow with the first islands (owner, 2026-12-11):
## island 3 is 112x84 (it was 96x72), island 4 128x104 (128x96), island 5 128x120 (128x112);
## island 6 stays 128x128, the most the island text holds (IslandLayoutWriter.MAX_CELLS).
const SIZES: Dictionary[int, Vector2i] = {3: Vector2i(112, 84), 4: Vector2i(128, 104), 5: Vector2i(128, 120), 6: Vector2i(128, 128)}
## Seconds of the collect-everything tour (walking plus harvest holds) each reef must lie in.
## Measured 2026-12-10 on run seeds 1–10 (Linux, Godot 4.7.2): 112–127, 132–166, 160–182 and
## 177–206 s, medians 120, 150, 173 and 196 (the reef before this change: 131–164 s on every island). The bands leave a seed room on both sides.
## Re-pinned 2026-12-11 (islas-grandes): measured on run seeds 1–10 (Linux, Godot 4.7.2) at
## 105–148, 136–168, 136–159 and 175–207 s, medians 133, 151, 144 and 199 (they were 90–140,
## 115–180, 120–200 and 165–225).
## Re-pinned 2026-12-12 (la-medida): the late reefs' far-arm pick-ups are "monte" pieces with a short
## hold, and island 6 lays more of them closer together; measured on run seeds 1–10 at 154–176 s
## (median 162) on island 5 and 204–236 s (median 225) on island 6.
const TOUR_S: Dictionary[int, Vector2] = {3: Vector2(95.0, 175.0), 4: Vector2(120.0, 200.0), 5: Vector2(130.0, 210.0), 6: Vector2(185.0, 265.0)}
## Island 6 of reef_traps for run seed 1 (the last, largest reef), recorded on Linux with Godot
## 4.7.2 on 2026-12-10. Re-record on purpose when the template, the growth table or the algorithm
## changes. Island 3's hash is in test_island_layout_writer.gd.
## Re-recorded 2026-12-10 (reef-shapes: each reef is painted in the family and facing its run is
## dealt; run seed 1's island 6 is a caracol); it was fd59c7f6…18f4.
## Re-recorded 2026-12-11 (islas-grandes: stage 4 holds 4,100 to 4,900 land cells); it was
## c1bf2537…a0cf.
## Re-recorded 2026-12-11 (islas-grandes, far arms: stage 4 lays 4 hicaco and 7 dry grass out on the far
## half of the island); it was a4f953cb…7376.
## Re-recorded 2026-12-11 (dolphins, fishing-boat: two more rows in the reef's route table change the
## rolled routes line only); it was a7e41d55…255a.
## Re-recorded 2026-12-12 (turtle-route: a fifth row in the reef's route table changes the rolled
## routes line); it was 4f4ca44d…a66b.
## Re-recorded 2026-12-12 (la-medida: stage 4's far arms lay 6 hicaco and 12 dry grass as "monte"
## pieces, closer together and farther out; tarp-sail, wreck-repair, gulf-stream: three more rows in
## the reef's route table change the rolled routes line); it was b04503ef…95ab.
## Re-recorded 2026-12-12 (la-tabla, el-almendron: two more rows in the reef's route table change
## the rolled routes and what they bring); it was ebf6bda7…1866.
## Re-recorded 2026-12-14 (lo-que-flota: the empty raft's dry lamp and the flotsam line's chance of a
## drum or a flare move the pick-ups); it was dd3c34c9…fe28.
## Re-recorded 2026-12-22 (la-pelota: the ball that may lie by the empty raft); it was 91cede0e…b1d7.
## Re-recorded 2026-12-22 (la-balsa-encalla: the empty raft is drawn, so its cell is written, and it may
## hold a tube and a jug, laid last); it was 27250276…5b99.
const LAST_REEF_HASH: String = "122fe7b6b8b2927d5872d26ff211d5a2decb24b33ae2b5cb166e79fe409572e1"

var settings_path: String = UserTmp.path("test_reef_growth_settings.cfg")
var chain: ChainData
# index -> its islands for run seeds 1 to SEEDS.
var islands: Dictionary[int, Array] = {}


func before_all() -> void:
	chain = ReefSamples.chain()
	for index: int in INDEXES:
		islands[index] = []
		for run_seed: int in range(1, SEEDS + 1):
			islands[index].append(ReefSamples.island(run_seed) if index == ReefSamples.INDEX else IslandGenerator.generate(run_seed, index, chain))


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	Journey.use(null)
	IslandGrowth.use(null)
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _land(built: IslandLayout) -> int:
	var count: int = 0
	for cell: Vector2i in built.terrain.cells:
		if built.terrain.cells[cell] in [T.BEACH, T.SCRUB, T.ROCK]:
			count += 1
	return count


func _median(values: Array[float]) -> float:
	var sorted: Array[float] = values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]


func _has(failures: PackedStringArray, start: String) -> bool:
	for failure: String in failures:
		if failure.begins_with(start):
			return true
	return false


# --- the table ------------------------------------------------------------------------------


func test_the_growth_table_has_a_row_for_each_reef_stage() -> void:
	var rows: Array[IslandGrowthRow] = IslandGrowth.rows_of(REEF)
	assert_eq(rows.size(), 4, "one row per reef of the journey")
	for k: int in rows.size():
		assert_eq(rows[k].from_stage, k + 1, "stages 1 to 4, in order")
		assert_eq(rows[k].grid_size, SIZES[k + 3], "stage %d grid" % (k + 1))
		if k > 0:
			assert_gt(rows[k].grid_size.x * rows[k].grid_size.y, rows[k - 1].grid_size.x * rows[k - 1].grid_size.y, "stage %d: a bigger grid" % (k + 1))
			assert_gt(rows[k].land_cells.x, rows[k - 1].land_cells.y, "stage %d: more land than any island of the stage before" % (k + 1))
			assert_gt(rows[k].shape_length_tiles.x, rows[k - 1].shape_length_tiles.y, "stage %d: a longer spine" % (k + 1))
			assert_gte(rows[k].poi_count.x, rows[k - 1].poi_count.x, "stage %d: no fewer zones" % (k + 1))
	assert_eq(rows[0].poi_count, Vector2i(4, 5), "the first reefs hold four or five zones")
	assert_eq(rows[3].poi_count, Vector2i(5, 6), "the last hold five or six")
	# Re-pinned 2026-12-11 (islas-grandes): the first reef grew past the template's least (1,900 to
	# 2,300 land cells, so it is not smaller than island 2); it stays under the template's most.
	assert_lt(rows[0].land_cells.y, chain.land_cells.y, "the first reef is smaller than the template's largest")
	assert_gt(rows[3].land_cells.x, chain.land_cells.y, "the last is larger")
	for index: int in INDEXES:
		# las-noventa-millas: island 6 is the final bar now; the fourth row stays for a reef painted
		# at that index (a fixture journey, the bands' reef lane).
		if not Journey.is_last(index):
			assert_eq(Journey.island_id(index), REEF, "island %d of the journey is a reef" % index)
		assert_eq(IslandGrowth.row(REEF, Journey.stage(index)), rows[index - 3], "island %d reads row %d" % [index, index - 2])


func test_a_stage_reads_the_highest_row_not_above_it() -> void:
	assert_null(IslandGrowth.row(REEF, 0), "before the ramp: no row")
	assert_eq(IslandGrowth.at_stage(chain, 0), chain, "so the template itself")
	assert_eq(IslandGrowth.row(REEF, 9).from_stage, 4, "past the last row: the last row")
	assert_null(IslandGrowth.row(&"no_such_chain", 2), "a chain with no row")
	var other := chain.duplicate() as ChainData
	other.id = &"no_such_chain"
	assert_eq(IslandGrowth.at_stage(other, 2), other, "is generated from its template alone")
	var grown: ChainData = IslandGrowth.at_stage(chain, 4)
	assert_ne(grown, chain, "a grown chain is a copy")
	assert_eq(grown.id, chain.id, "with the chain's id, so the seeds do not move")
	assert_eq(grown.grid_size, Vector2i(128, 128))
	assert_eq(chain.grid_size, Vector2i(128, 96), "the template is not written to")
	assert_eq(grown.fallback_seed, chain.fallback_seed)
	assert_eq(grown.ambient_resources.slice(0, chain.ambient_resources.size()), chain.ambient_resources, "what the row does not name stays the template's")
	# islas-grandes: a row's extra ambient pick-ups come after the template's, never instead of them.
	var row4: IslandGrowthRow = IslandGrowth.row(REEF, 4)
	assert_eq(grown.ambient_resources.size(), chain.ambient_resources.size() + row4.extra_ambient_resources.size())
	assert_eq(IslandGrowth.at_stage(chain, 1).ambient_resources, chain.ambient_resources, "the first reef lays no extras")


func test_every_row_is_sound_data() -> void:
	for row: IslandGrowthRow in IslandGrowth.rows_of(REEF):
		var what: String = "stage %d" % row.from_stage
		assert_lte(row.grid_size.x, IslandLayoutWriter.MAX_CELLS, "%s columns fit the island text" % what)
		assert_lte(row.grid_size.y, IslandLayoutWriter.MAX_CELLS, "%s rows fit the island text" % what)
		var cells: float = float(row.grid_size.x * row.grid_size.y)
		assert_gte(row.land_cells.x / cells, row.land_fraction.x - 0.005, "%s: the land band lies inside the land share" % what)
		assert_lte(row.land_cells.y / cells, row.land_fraction.y + 0.005, "%s: the land band lies inside the land share" % what)
		var zones: Array[StringName] = row.guaranteed_poi_ids.duplicate()
		zones.append(chain.signature_poi_id)
		assert_gte(zones.size(), row.poi_count.x, "%s: the guaranteed zones reach the least count" % what)
		var rolled: int = row.poi_chances.size() if row.rolled_poi_count.y < 0 else row.rolled_poi_count.y
		assert_lte(zones.size() + rolled, row.poi_count.y, "%s: guaranteed and rolled zones never pass the most" % what)
		for poi_id: StringName in row.poi_chances:
			assert_false(zones.has(poi_id), "%s: %s is rolled or guaranteed, not both" % [what, poi_id])
			zones.append(poi_id)
		for poi_id: StringName in zones:
			assert_not_null(GameState.content.get_entry(&"pois", poi_id), "%s: %s is a POI" % [what, poi_id])
			assert_true(row.poi_walk_s.has(poi_id), "%s: %s has a walk band" % [what, poi_id])
		# The raft's materials (la-travesia "The ramp") and the coconuts are on every reef.
		for poi_id: StringName in [&"flotsam_line", &"balsa_vacia", &"palm_grove"]:
			assert_true(row.guaranteed_poi_ids.has(poi_id), "%s: %s is guaranteed" % [what, poi_id])
		assert_lte(row.shape_min_spine_tiles, row.shape_length_tiles.x, "%s: the shortest spine kept is no longer than the shortest drawn" % what)


# --- the islands ----------------------------------------------------------------------------


func test_a_reef_grows_along_the_journey() -> void:
	var medians: Array[float] = []
	for index: int in INDEXES:
		var row: ChainData = ReefSamples.staged(index)
		var lands: Array[float] = []
		var zones := Vector2i(99, 0)
		var attempts: int = 0
		var ms: float = 0.0
		for k: int in SEEDS:
			var island: GeneratedIsland = islands[index][k]
			var what: String = "island %d, run seed %d" % [index, k + 1]
			assert_false(island.fallback, "%s: accepted without the fallback" % what)
			assert_eq(island.report["stage"], index - 2, "%s: its ramp stage" % what)
			assert_eq(island.built.size, SIZES[index], "%s: its stage's grid" % what)
			var land: int = _land(island.built)
			assert_between(land, row.land_cells.x, row.land_cells.y, "%s land cells" % what)
			lands.append(float(land))
			assert_between(island.pois.size(), row.poi_count.x, row.poi_count.y, "%s zones" % what)
			zones = Vector2i(mini(zones.x, island.pois.size()), maxi(zones.y, island.pois.size()))
			# reef-shapes: the spine and the walk bands are those of the family this run seed deals.
			var shaped: ChainData = ReefSamples.shaped(k + 1, index)
			assert_gte(int(island.report["spine_tiles"]), shaped.shape_min_spine_tiles, "%s: its spine was not cut short" % what)
			assert_eq(IslandValidator.check(shaped, island.built, island.pois, GameState.content), PackedStringArray(), "%s passes its stage's checks" % what)
			attempts += island.attempts
			ms += island.report["generation_ms"]
		medians.append(_median(lands))
		lands.sort()
		gut.p("GROWTH island %d (stage %d): grid %s, land %d-%d (median %d), zones %d-%d, %.2f attempts and %.0f ms per island" % [
			index, index - 2, SIZES[index], lands[0], lands[-1], _median(lands), zones.x, zones.y, float(attempts) / SEEDS, ms / SEEDS])
	for k: int in range(1, medians.size()):
		assert_gt(medians[k], medians[k - 1], "island %d has more land than island %d" % [k + 3, k + 2])


func test_the_tour_grows() -> void:
	var medians: Array[float] = []
	for index: int in INDEXES:
		var walks: Array[float] = []
		var tours: Array[float] = []
		for k: int in SEEDS:
			var built: IslandLayout = (islands[index][k] as GeneratedIsland).built
			var walk: float = ReefSamples.tour_seconds(built)
			var tour: float = walk + ReefSamples.tour_hold_seconds(built)
			walks.append(walk)
			tours.append(tour)
			assert_between(tour, TOUR_S[index].x, TOUR_S[index].y, "island %d, run seed %d: seconds to collect everything (walking and holds)" % [index, k + 1])
		medians.append(_median(tours))
		walks.sort()
		tours.sort()
		gut.p("GROWTH island %d tour: %.0f-%.0f s (median %.0f) with holds; %.0f-%.0f s (median %.0f) of walking" % [
			index, tours[0], tours[-1], _median(tours), walks[0], walks[-1], _median(walks)])
	# Re-pinned 2026-12-10 (reef-shapes): island 5 is an S or a bar, which fits a shorter spine in
	# its grid than the curled arc it replaced, so its tour is no longer above island 4's. The tour
	# still grows from the early reefs to the last one.
	assert_gt(medians[1], medians[0] + 10.0, "island 4's tour is longer than island 3's")
	assert_gt(medians[2], medians[0] + 10.0, "island 5's tour is longer than island 3's")
	assert_gt(medians[3], medians[1] + 10.0, "island 6's tour is longer than island 4's")
	assert_gt(medians[3], medians[2] + 10.0, "island 6's tour is longer than island 5's")
	# Re-pinned 2026-12-11 (islas-grandes): the first reef grew; its tour is now 130 to 170 s (it was
	# under 130 s).
	assert_between(medians[0], 130.0, 170.0, "the first reef's tour is about two and a half minutes")
	# islas-grandes, far arms (2026-12-11): stages 3 and 4 lay extra hicaco and dry grass on the far half
	# of the island; island 6's median went from about 198 to 210 s on these seeds.
	# la-medida (2026-12-12): the monte holds and island 6's wider far arms bring its median to about
	# 225 s, inside the review's 220–280 s target.
	assert_between(medians[3], 220.0, 280.0, "the last reef's tour is 220 to 280 s")


func test_zones_by_stage() -> void:
	for index: int in INDEXES:
		var row: ChainData = ReefSamples.staged(index)
		for k: int in SEEDS:
			var island: GeneratedIsland = islands[index][k]
			var kinds: Array[StringName] = []
			for placed: Dictionary in island.pois:
				kinds.append(placed["id"])
			var what: String = "island %d, run seed %d" % [index, k + 1]
			for poi_id: StringName in [&"lobster_traps", &"flotsam_line", &"palm_grove", &"balsa_vacia"]:
				assert_true(kinds.has(poi_id), "%s has %s" % [what, poi_id])
			if index >= 5:
				assert_true(kinds.has(&"limestone_cave"), "%s: the cave is on every late reef" % what)
			else:
				assert_false(kinds.has(&"limestone_cave") and kinds.has(&"uvero"), "%s: an early reef draws one extra zone at most" % what)
			var units: Dictionary[StringName, int] = {}
			# 2026-12-12 (la-tabla, el-almendron): the rental shack's and the beached car's pieces (2 rope
			# each) are their route's own kit, laid only with it by the starter stage, so they are counted
			# apart from the reef's budget.
			var kit: Dictionary[StringName, bool] = ReefSamples.starter_groups(island.layout)
			for pickup: Dictionary in island.built.pickups:
				if kit.has(pickup["group"]):
					continue
				units[pickup["item_id"]] = int(units.get(pickup["item_id"], 0)) + int(pickup["count"])
			assert_eq(units.get(&"driftwood", 0), 8, "%s: a raft's and a mend's driftwood" % what)
			assert_eq(units.get(&"rope", 0), 9, "%s: its rope" % what)
			# la-balsa-encalla: the flotsam's two, and sometimes one left on the empty raft.
			assert_between(int(units.get(&"inner_tube", 0)), 2, 3, "%s: its inner tubes" % what)
			assert_eq(island.built.palms.size(), 3, "%s: the grove's palms" % what)
			assert_eq(row.rolled_poi_count.y >= 0, index <= 4, "%s: early reefs draw a number of zones, late ones roll the thicket" % what)


func test_a_relaxed_attempt_draws_no_zone() -> void:
	var early: ChainData = ReefSamples.staged(4)
	assert_eq(early.rolled_poi_count, Vector2i(1, 1), "island 4 draws one of the cave and the thicket")
	var placed: int = 0
	for run_seed: int in range(1, 9):
		var relaxed: GeneratedIsland = IslandGenerator.attempt_island(run_seed, 4, early, GameState.content, 0, true)
		var usual: GeneratedIsland = IslandGenerator.attempt_island(run_seed, 4, early, GameState.content, 0, false)
		assert_eq(relaxed.report["terrain"], usual.report["terrain"], "run seed %d: the same land" % run_seed)
		if not (relaxed.report["failures"] as PackedStringArray).is_empty():
			continue
		placed += 1
		assert_eq(relaxed.pois.size(), 4, "run seed %d: the four guaranteed zones and no drawn one" % run_seed)
		for poi: Dictionary in relaxed.pois:
			assert_false(early.poi_chances.has(poi["id"]), "run seed %d: %s is not a rolled zone" % [run_seed, poi["id"]])
	assert_gt(placed, 0, "some relaxed attempts pass")


func test_a_spine_cut_too_short_is_rerolled_before_it_is_painted() -> void:
	var long := ReefSamples.staged(6).duplicate() as ChainData
	long.shape_min_spine_tiles = 999
	var attempt: GeneratedIsland = IslandGenerator.attempt_island(1, 6, long, GameState.content, 0, false)
	var failures: PackedStringArray = attempt.report["failures"]
	assert_eq(failures.size(), 1, str(failures))
	assert_true(_has(failures, "spine:"), "rejected for its spine")
	assert_eq((attempt.report["terrain"] as PackedInt32Array).size(), 0, "nothing was painted")
	assert_eq(attempt.pois.size(), 0, "no POI was tried")
	assert_null(attempt.layout, "the attempt was not written")
	# The template asks no shortest spine and draws its turns anywhere: its islands do not move.
	assert_eq(chain.shape_min_spine_tiles, 0)
	assert_false(chain.shape_even_turns)
	assert_true(ReefSamples.staged(3).shape_even_turns, "the grown reefs bend as one arc")


func test_zones_bunched_together_are_rerolled() -> void:
	var last: ChainData = ReefSamples.staged(6)
	assert_gt(last.poi_spread_walk_s, 0.0, "the last reef asks its zones to lie apart")
	for k: int in SEEDS:
		var island: GeneratedIsland = islands[6][k]
		var built: IslandLayout = island.built
		var grid := IslandGrid.new(built.size.x, built.size.y)
		var walkable: PackedInt32Array = grid.mask_of(ReefSamples.terrain_of(built), IslandLayout.WALKABLE)
		var walk: PackedInt32Array = grid.chamfer_walk(walkable, built.landing_cells()[0])
		var spread: int = PoiPlacer.zone_spread(grid, walkable, island.pois, walk)
		assert_gte(spread, PoiPlacer.spread_floor(last.poi_spread_walk_s), "island 6, run seed %d: %.0f s between its two farthest zones" % [k + 1, spread / PoiPlacer.HALF_TILES_PER_S])
	var wide := last.duplicate() as ChainData
	wide.poi_spread_walk_s = 500.0
	var accepted: GeneratedIsland = islands[6][0]
	assert_true(_has(IslandValidator.check(wide, accepted.built, accepted.pois, GameState.content), "walk: zones spread"), "the validator rejects an island whose zones lie nearer than asked")
	var stopped: int = 0
	for run_seed: int in range(1, 9):
		var attempt: GeneratedIsland = IslandGenerator.attempt_island(run_seed, 6, wide, GameState.content, 0, false)
		if _has(attempt.report["failures"], "walk: zones spread"):
			stopped += 1
			assert_null(attempt.layout, "run seed %d: the attempt was not written" % run_seed)
	assert_gt(stopped, 0, "and the placer stops such an attempt before its pick-ups")
	assert_eq(chain.poi_spread_walk_s, 0.0, "the template asks no spread")


func test_each_stage_has_its_fallback_island() -> void:
	var hashes: Array[String] = []
	for index: int in INDEXES:
		var row: ChainData = ReefSamples.staged(index)
		var spare: GeneratedIsland = IslandGenerator.spare_island(row)
		assert_false(spare.fallback, "island %d: the fallback island is found within the cap" % index)
		assert_eq(spare.built.size, SIZES[index], "island %d: the fallback is its stage's size" % index)
		assert_eq(IslandValidator.check(row, spare.built, spare.pois, GameState.content), PackedStringArray(), "island %d: and passes its stage's checks" % index)
		assert_false(hashes.has(spare.island_hash), "island %d: its own island" % index)
		hashes.append(spare.island_hash)
	var never := func(_candidate: GeneratedIsland) -> PackedStringArray:
		return PackedStringArray(["test: rejected"])
	var capped: GeneratedIsland = IslandGenerator.generate(1, 6, chain, GameState.content, never)
	assert_true(capped.fallback, "the cap gives the fallback")
	assert_eq(capped.layout.id, &"reef_traps_6", "under the requested island's id")
	assert_eq(capped.built.size, SIZES[6], "at the last reef's size")
	assert_eq(capped.layout.rows, IslandGenerator.spare_island(ReefSamples.shaped(1, 6)).layout.rows, "the fallback of the shape this run was dealt")


# --- every peer the same --------------------------------------------------------------------


func test_the_same_reef_on_every_peer() -> void:
	# A client holds its own copy of the template and of the table: the same files, other objects.
	var theirs := chain.duplicate() as ChainData
	for index: int in INDEXES:
		var host: GeneratedIsland = islands[index][0]
		var client: GeneratedIsland = IslandGenerator.generate(1, index, theirs)
		assert_eq(client.island_hash, host.island_hash, "island %d, run seed 1: the same hash from another copy of the template" % index)
		assert_eq(IslandLayoutWriter.write(client.layout), IslandLayoutWriter.write(host.layout), "island %d: the same text" % index)
		# parajes-del-arrecife: a run's island is the generated one dressed with its parajes, and its
		# text (the dressing written after the rest) still fits receive_island.
		var resolved: Dictionary = IslandSource.resolve(REEF, index, 1)
		var dressed: GeneratedIsland = ReefSamples.dressed(1, index)
		assert_eq(resolved["island_hash"], dressed.island_hash, "island %d: IslandSource names the same island, dressed" % index)
		assert_lt(IslandLayoutWriter.write(dressed.layout).to_utf8_buffer().size(), CoopSession.MAX_ISLAND_TEXT, "island %d: the dressed text fits receive_island" % index)
		assert_true(CoopSession.is_travel(REEF, index, host.island_hash), "island %d is a travel the session accepts" % index)
		var text: String = IslandLayoutWriter.write(host.layout)
		assert_lt(text.to_utf8_buffer().size(), CoopSession.MAX_ISLAND_TEXT, "island %d: its text fits receive_island" % index)
		var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, GameState.content)
		assert_not_null(parsed, "island %d: the text parses" % index)
		if parsed != null:
			assert_eq(IslandLayoutWriter.digest(parsed), host.island_hash, "island %d: the parsed island has the host's hash" % index)
	assert_eq((islands[6][0] as GeneratedIsland).island_hash, LAST_REEF_HASH, "island 6 of reef_traps, run seed 1")
	var hashes: Array[String] = []
	for index: int in INDEXES:
		assert_false(hashes.has((islands[index][0] as GeneratedIsland).island_hash), "island %d is another island" % index)
		hashes.append((islands[index][0] as GeneratedIsland).island_hash)


func test_a_peer_with_another_growth_table_builds_another_island() -> void:
	var host: Dictionary = IslandSource.resolve(REEF, 6, 1)
	IslandGrowth.use(IslandGrowthData.new())
	var tampered := chain.duplicate() as ChainData
	var other: Dictionary = IslandSource.resolve(REEF, 6, 1, null, {REEF: tampered})
	IslandGrowth.use(null)
	assert_ne(other["island_hash"], host["island_hash"], "the hash tells the two apart, so the host sends its island's text")
	assert_eq((other["layout"] as IslandLayoutData).rows.size(), 96, "with no table the reef is the template's size")


func test_the_stage_follows_the_journey() -> void:
	# A journey whose ramp starts later: island 3 is before the ramp and reads no row.
	var late := Journey.data().duplicate() as JourneyData
	late.ramp_from_index = 5
	Journey.use(late)
	assert_eq(IslandGrowth.at_index(chain, 3), chain, "stage 0: the template")
	assert_eq(IslandGrowth.at_index(chain, 6).grid_size, SIZES[3], "stage 1: the first row")
	var template_sized: Dictionary = IslandSource.resolve(REEF, 3, 2)
	assert_eq((template_sized["layout"] as IslandLayoutData).rows.size(), 96, "island 3 of that journey is the template's size")
	Journey.use(null)
	var first_reef: Dictionary = IslandSource.resolve(REEF, 3, 2)
	# Re-pinned 2026-12-11 (islas-grandes): island 3 is 84 rows high (it was 72).
	assert_eq((first_reef["layout"] as IslandLayoutData).rows.size(), SIZES[3].y, "the cache keeps the two journeys' islands apart")


# --- solo -----------------------------------------------------------------------------------


## Exactly 1 player, offline: a lone run lands on each reef of the journey in turn. Each is bigger
## than the one before, the player stands on its first landing cell, the raft is beached on its
## site, and a mend's driftwood and rope lie where one player walks to them.
func test_one_player_lands_on_four_growing_reefs() -> void:
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = 1
	shell.island.with_creatures = false
	var cells: int = 0
	for index: int in INDEXES:
		# parajes-del-arrecife: the reef the run lands on is the generated one dressed with its parajes.
		var expected: GeneratedIsland = ReefSamples.dressed(1, index)
		shell.session.travel_to(String(REEF), index, expected.island_hash, {1: ARRIVAL}, 40.0)
		await wait_process_frames(2)
		assert_eq(shell.session.island_difficulty().players, 1, "island %d: exactly one player" % index)
		assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "island %d: no port opened" % index)
		var built: IslandLayout = shell.travel.island.built
		assert_eq(IslandSource.hash_of(shell.travel.island.layout), expected.island_hash, "island %d: the reef the run seed names" % index)
		assert_eq(built.size, SIZES[index], "island %d: its stage's size" % index)
		assert_gt(built.size.x * built.size.y, cells, "island %d is bigger than the reef before" % index)
		cells = built.size.x * built.size.y
		var body := shell.session.body(1)
		assert_eq(CreatureNav.cell_of(body.global_position), built.landing_cells()[0], "island %d: on the first landing cell" % index)
		var raft := shell.session.get_node_or_null("Raft") as Raft
		assert_not_null(raft, "island %d: the raft is beached" % index)
		if raft != null:
			assert_eq(CreatureNav.cell_of(raft.global_position), built.raft_site, "island %d: on its site" % index)
		var astar: AStarGrid2D = ReefSamples.walk_grid(built)
		var lying: Dictionary[StringName, int] = {}
		for node: Node in shell.session.pickups.get_children():
			var item := node as WorldItem
			if item == null or item.is_queued_for_deletion():
				continue
			assert_false(astar.get_id_path(built.landing_cells()[0], CreatureNav.cell_of(item.global_position)).is_empty(), "island %d: %s is reached on foot" % [index, item.item_id])
			lying[item.item_id] = int(lying.get(item.item_id, 0)) + item.count
		assert_eq(lying.get(&"driftwood", 0), 8, "island %d: one player's raft and mends" % index)
		# parajes-del-arrecife: the generator's 9 rope, and any a paraje laid (the dead light, the pole of names).
		var rope_laid: int = 0
		for pickup: Dictionary in expected.built.pickups:
			if pickup["item_id"] == &"rope":
				rope_laid += int(pickup["count"])
		assert_gte(rope_laid, 9, "island %d: the generator's rope at least" % index)
		assert_eq(lying.get(&"rope", 0), rope_laid, "island %d: its rope" % index)
		assert_between(int(lying.get(&"inner_tube", 0)), 2, 3, "island %d: its inner tubes, and the empty raft's when it has one" % index)
		assert_eq(shell.island.palms.size(), 3, "island %d: the grove" % index)
