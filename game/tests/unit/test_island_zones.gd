extends GutTest
## island-zones "A deeper reef", "Zones along the island", "The raft's materials are spread",
## "The collect-everything tour", "The reef still travels" and "Generation stays fast", on run
## seeds 1–20 at island indexes 3 and 6 (the first and the last reef of a run). Nothing here reads
## the party: the walks are a lone arrival's, measured from the first landing cell on the
## AStarGrid2D the other walk tests use, at MovementModel.WALK_SPEED (4 tiles a second). The last
## three tests run a real offline session with exactly 1 player (no hosting, no port, no second
## peer): the walk to a mend's materials, the mend and the travel on to the next reef.
## Re-pinned 2026-12-10 (reef-growth): the reef grows along the journey, so island 3 (96×72, four
## or five zones) and island 6 (128×128, five or six) are each checked against their own growth
## row (`island_growth.tres`, read through `ReefSamples.staged(index)`): size, land, far end, zone
## walks and zone count. The tour's floor is per island (40 s of walking on the first reef, 100 s
## on the last; test_reef_growth.gd has the bands with the harvest holds). The raft's materials are
## the same on every reef. The early far-end rejection is shown on the last reef, whose band rejects
## more first attempts. The fallback recorded here is the template's (index 0, before the ramp),
## which this change does not move.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const REEF: StringName = &"reef_traps"
const SEEDS: int = 20
const INDEXES: Array[int] = [3, 6]
const MEND: StringName = &"raft_mend"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## Seconds of walking for the tour, per island index. island-zones pinned 60 s for every reef
## (measured 64–104 s); reef-growth (2026-12-10) measured 48–70 s on the first reef and 114–155 s on
## the last, over these 40 islands.
const TOUR_FLOOR_S: Dictionary[int, float] = {3: 40.0, 6: 100.0}
## The grid of the first and of the last reef (`island_growth.tres`, stages 1 and 4).
## Re-pinned 2026-12-11 (islas-grandes): island 3 is 112x84 (it was 96x72); island 6 is unchanged.
const SIZES: Dictionary[int, Vector2i] = {3: Vector2i(112, 84), 6: Vector2i(128, 128)}
## The reef's fallback island (run seed 9090, index 0), recorded on Linux with Godot 4.7.2 on
## 2026-12-08. Re-record on purpose when the template or the algorithm changes.
## Re-recorded 2026-12-08 (fire-anywhere: 2 dry grass in the scrub); it was d9d43841…db2f.
## Re-recorded 2026-12-10 after merging main (e486200: POI walks are timed to the centre), on Linux
## with Godot 4.7.2; it was 8889f3ae…4f49.
## Re-recorded 2026-12-11 (dolphins, fishing-boat: two more rows in the reef's route table change the
## rolled routes line only); it was 54886367…19f1.
## Re-recorded 2026-12-12 (turtle-route: a fifth row in the reef's route table changes the rolled
## routes line); it was 34c66f49…3cde.
## Re-recorded 2026-12-12 (tarp-sail, wreck-repair, gulf-stream: three more rows in the reef's route
## table change the rolled routes line); it was 61d0a38c…7963.
## Re-recorded 2026-12-12 (el-varadero: the island offers the wreck, so its text gains the start line
## of the launch's haul-out at (40, 71)); it was 6ad2f888…c8bf.
## Re-recorded 2026-12-13 (la-tabla, el-almendron: two more rows in the reef's route table change
## the rolled routes line); it was 3e161121…7b43.
## Re-recorded 2026-12-14 (lo-que-flota: the empty raft's dry lamp and the flotsam line's chance of a
## drum or a flare move the pick-ups); it was a453bbbe…6379.
## Re-recorded 2026-12-22 (la-balsa-encalla: the empty raft is drawn, so its cell is written, and it may
## hold a tube and a jug, laid last); it was 91d61d66…2de8.
## Re-recorded 2026-12-22 (toronjas-y-camaras: bicycle tubes on the flotsam line on this seed, and
## nothing else moves); it was 8f221997…df31.
const FALLBACK_HASH: String = "acc07f32ecbcbe5bac192f8cc3005051412ccaa3d017999d4345167e24a73c71"
## Mean milliseconds per island the generator may take here; measured about 350 ms at first. On
## 2026-12-14 the same islands took 1,000 to 1,500 ms on most CI runners and 1,900 to 2,560 ms on
## slow ones (always 1.95 attempts an island: the runner's speed, not the generator), so the cap
## leaves the slowest runner room and still fails a generator three times slower on a typical one.
const MEAN_MS_CAP: float = 4000.0

var settings_path: String = UserTmp.path("test_island_zones_settings.cfg")
var chain: ChainData
## Each island's chain as its index is generated (the template with its growth row).
var staged: Array[ChainData] = []
var indexes: Array[int] = []
var islands: Array[GeneratedIsland] = []
var names: Array[String] = []


func before_all() -> void:
	chain = ReefSamples.chain()
	for index: int in INDEXES:
		for run_seed: int in range(1, SEEDS + 1):
			islands.append(ReefSamples.island(run_seed) if index == ReefSamples.INDEX else IslandGenerator.generate(run_seed, index, chain))
			staged.append(ReefSamples.shaped(run_seed, index))
			indexes.append(index)
			names.append("island %d, run seed %d" % [index, run_seed])


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _anchor(island: GeneratedIsland, poi_id: StringName) -> Vector2i:
	for placed: Dictionary in island.pois:
		if placed["id"] == poi_id:
			return placed["anchor"]
	return Vector2i(-1, -1)


func _is_land(built: IslandLayout, cell: Vector2i) -> bool:
	return built.terrain.terrain_at(cell) in [T.BEACH, T.SCRUB, T.ROCK]


# Seconds from the first landing cell to the farthest land (the farthest by the chamfer walk map).
func _far_end_s(built: IslandLayout, astar: AStarGrid2D) -> float:
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var terrain: PackedInt32Array = ReefSamples.terrain_of(built)
	var walk: PackedInt32Array = grid.chamfer_walk(grid.mask_of(terrain, IslandLayout.WALKABLE), built.landing_cells()[0])
	var far: int = 0
	for i: int in walk.size():
		if walk[i] > walk[far] and _is_land(built, grid.cell_of(i)):
			far = i
	return ReefSamples.seconds(astar, built.landing_cells()[0], grid.cell_of(far))


func test_a_deeper_reef() -> void:
	var lands: Array[int] = []
	var fars: Array[float] = []
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var built: IslandLayout = island.built
		assert_false(island.fallback, "%s: accepted without the fallback" % names[k])
		var row: ChainData = staged[k]
		assert_eq(built.size, SIZES[indexes[k]], "%s: its stage's grid" % names[k])
		assert_eq(built.size, row.grid_size, "%s: the growth row's grid" % names[k])
		var land: int = 0
		for cell: Vector2i in built.terrain.cells:
			if _is_land(built, cell):
				land += 1
		lands.append(land)
		assert_between(land, row.land_cells.x, row.land_cells.y, "%s land cells" % names[k])
		var far: float = _far_end_s(built, ReefSamples.walk_grid(built))
		fars.append(far)
		assert_between(far, row.far_end_walk_s.x, row.far_end_walk_s.y, "%s: seconds to the far end" % names[k])
	lands.sort()
	fars.sort()
	gut.p("land cells %d-%d (median %d); far end %.1f-%.1f s (median %.1f)" % [lands[0], lands[-1], lands[lands.size() / 2], fars[0], fars[-1], fars[fars.size() / 2]])


func test_zones_along_the_island_for_a_lone_arrival() -> void:
	var seen: Dictionary[StringName, Vector2] = {}
	var rafts := Vector2(99.0, 0.0)
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var built: IslandLayout = island.built
		var row: ChainData = staged[k]
		var bands: Dictionary[StringName, Vector2] = row.poi_walk_s
		var astar: AStarGrid2D = ReefSamples.walk_grid(built)
		var from: Vector2i = built.landing_cells()[0]
		assert_eq(from, built.solo_spawn, "%s: measured from where a lone arrival stands" % names[k])
		var raft_s: float = ReefSamples.seconds(astar, from, built.raft_site)
		rafts = Vector2(minf(rafts.x, raft_s), maxf(rafts.y, raft_s))
		assert_between(raft_s, row.raft_site_walk_s.x, row.raft_site_walk_s.y, "%s: seconds to the raft site" % names[k])
		assert_between(island.pois.size(), row.poi_count.x, row.poi_count.y, "%s: its stage's zone count" % names[k])
		assert_gte(island.pois.size(), 4 if indexes[k] == 3 else 5, "%s: four zones on the first reef, five on the last" % names[k])
		var required: Array[StringName] = row.guaranteed_poi_ids.duplicate()
		required.append(row.signature_poi_id)
		for poi_id: StringName in [&"flotsam_line", &"palm_grove", &"lobster_traps", &"balsa_vacia"]:
			assert_true(required.has(poi_id), "%s: %s is on every reef" % [names[k], poi_id])
		for poi_id: StringName in required:
			assert_true(_anchor(island, poi_id).x >= 0, "%s has %s" % [names[k], poi_id])
		for placed: Dictionary in island.pois:
			var poi_id: StringName = placed["id"]
			assert_true(bands.has(poi_id), "%s: %s has a walk band" % [names[k], poi_id])
			# Re-pinned 2026-12-10: main's island-generator fix (e486200, owner 2026-12-08) times each
			# POI's walk to its centre, not its anchor, so this measures as the placer does.
			var s: float = ReefSamples.seconds(astar, from, placed["centre"])
			var band: Vector2 = bands.get(poi_id, Vector2.ZERO)
			assert_between(s, band.x, band.y, "%s: seconds to %s" % [names[k], poi_id])
			var range_s: Vector2 = seen.get(poi_id, Vector2(99.0, 0.0))
			seen[poi_id] = Vector2(minf(range_s.x, s), maxf(range_s.y, s))
		for a: int in island.pois.size():
			for b: int in range(a + 1, island.pois.size()):
				var apart: float = Vector2(island.pois[a]["anchor"]).distance_to(Vector2(island.pois[b]["anchor"]))
				assert_gte(apart, 16.0, "%s: %s and %s are 16 tiles apart" % [names[k], island.pois[a]["id"], island.pois[b]["id"]])
	gut.p("raft site %.1f-%.1f s" % [rafts.x, rafts.y])
	for poi_id: StringName in seen:
		gut.p("%s %.1f-%.1f s (both islands)" % [poi_id, seen[poi_id].x, seen[poi_id].y])


## One offline player reaches every pick-up, palm, the cave and the raft site over land and
## shallows, the island holds a raft and a mend for them, and no raft can be built from what lies
## within 10 s of the landing.
func test_the_rafts_materials_are_spread_and_all_in_reach() -> void:
	var raft := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	var mend := GameState.content.get_entry(&"recipes", MEND) as RecipeData
	assert_not_null(mend, "the mend recipe")
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var built: IslandLayout = island.built
		var astar: AStarGrid2D = ReefSamples.walk_grid(built)
		var from: Vector2i = built.landing_cells()[0]
		var stops: Array[Vector2i] = [built.raft_site]
		if _anchor(island, &"limestone_cave").x >= 0:
			stops.append(_anchor(island, &"limestone_cave"))
		stops.append_array(built.palms)
		var units: Dictionary[StringName, int] = {}
		var near: Dictionary[StringName, int] = {}
		var places: Dictionary[StringName, bool] = {}
		# 2026-12-12 (la-tabla, el-almendron): the rental shack's and the beached car's pieces are their
		# route's own kit, laid only with it by the starter stage; they must be reached, but the budgets
		# below are the island's own pieces (island 3 seed 4 and island 6 seed 12 lay the shack's or the
		# car's 2 rope within 10 s of the landing).
		var kit: Dictionary[StringName, bool] = ReefSamples.starter_groups(island.layout)
		for pickup: Dictionary in built.pickups:
			stops.append(pickup["cell"])
			if kit.has(pickup["group"]):
				continue
			var item_id: StringName = pickup["item_id"]
			units[item_id] = units.get(item_id, 0) + pickup["count"]
			if ReefSamples.seconds(astar, from, pickup["cell"]) <= 10.0 and not astar.get_id_path(from, pickup["cell"]).is_empty():
				near[item_id] = near.get(item_id, 0) + pickup["count"]
			if item_id == &"driftwood":
				places[pickup["group"]] = true
		for cell: Vector2i in stops:
			assert_false(astar.get_id_path(from, cell).is_empty(), "%s: %s is reached on foot" % [names[k], cell])
		for item_id: StringName in raft.inputs:
			var mended: int = mend.inputs.get(item_id, 0) if mend != null else 0
			assert_gte(units.get(item_id, 0), raft.inputs[item_id] + mended, "%s: %s for one player's raft and a mend" % [names[k], item_id])
		assert_eq(units.get(&"driftwood", 0), 8, "%s: 8 driftwood" % names[k])
		assert_eq(places.size(), 3, "%s: the driftwood lies in three places (beach, rock shore, empty raft)" % names[k])
		assert_lt(near.get(&"driftwood", 0), raft.inputs[&"driftwood"], "%s: under a raft's driftwood within 10 s of the landing" % names[k])
		assert_lt(near.get(&"rope", 0), raft.inputs[&"rope"], "%s: under a raft's rope within 10 s of the landing" % names[k])
		assert_eq(units.get(&"lobster", 0), 2, "%s: two traps hold a lobster" % names[k])


func test_the_collect_everything_tour() -> void:
	var tours: Dictionary[int, Array] = {}
	for k: int in islands.size():
		var tour: float = ReefSamples.tour_seconds(islands[k].built)
		if not tours.has(indexes[k]):
			tours[indexes[k]] = []
		tours[indexes[k]].append(tour)
		assert_gte(tour, TOUR_FLOOR_S[indexes[k]], "%s: seconds to collect everything and reach the raft site" % names[k])
	for index: int in tours:
		var sorted: Array = tours[index]
		sorted.sort()
		gut.p("island %d: tour %.0f-%.0f s of walking (median %.0f)" % [index, sorted[0], sorted[-1], sorted[sorted.size() / 2]])
	var first: Array = tours[3]
	var last: Array = tours[6]
	assert_gt(float(last[last.size() / 2]), float(first[first.size() / 2]) * 1.5, "the last reef's tour is well over the first's")


func test_generation_stays_fast() -> void:
	var total: float = 0.0
	var attempts: int = 0
	var worst: float = 0.0
	for island: GeneratedIsland in islands:
		total += island.report["generation_ms"]
		worst = maxf(worst, island.report["generation_ms"])
		attempts += island.attempts
	var mean: float = total / islands.size()
	gut.p("generation: mean %.0f ms per island, worst %.0f ms, %.2f attempts per island, %.0f ms per attempt" % [mean, worst, float(attempts) / islands.size(), total / attempts])
	assert_lt(mean, MEAN_MS_CAP, "mean milliseconds per island")
	assert_lte(float(attempts) / islands.size(), 3.0, "mean attempts per island")


## The canonical text a mismatched client is sent fits the session's limits, and the text parses
## back to the same island.
func test_the_reef_still_travels() -> void:
	var longest: int = 0
	for k: int in islands.size():
		var island: GeneratedIsland = islands[k]
		var text: String = IslandLayoutWriter.write(island.layout)
		longest = maxi(longest, text.to_utf8_buffer().size())
		assert_lte(island.layout.rows.size(), IslandLayoutWriter.MAX_CELLS, "%s rows" % names[k])
		assert_lte(island.layout.rows[0].length(), IslandLayoutWriter.MAX_CELLS, "%s columns" % names[k])
		assert_true(CoopSession.is_travel(REEF, INDEXES[k / SEEDS], island.island_hash), "%s is a travel the session accepts" % names[k])
		if k % SEEDS < 3:
			var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, GameState.content)
			assert_not_null(parsed, "%s: the text parses" % names[k])
			if parsed != null:
				assert_eq(IslandLayoutWriter.digest(parsed), island.island_hash, "%s: the parsed island has the host's hash" % names[k])
	gut.p("longest canonical text: %d bytes of %d" % [longest, CoopSession.MAX_ISLAND_TEXT])
	assert_lt(longest, CoopSession.MAX_ISLAND_TEXT, "the island text fits receive_island's limit")


## Validation "An island whose far end is too near is rerolled": the attempt stops at its far end.
func test_an_attempt_with_a_near_far_end_stops_before_its_pois() -> void:
	var stopped: int = 0
	# reef-growth: the grown reefs bend as one arc and rarely miss their far-end band, so the band
	# is moved out of reach on a copy of the last reef's chain: every painted attempt must stop there.
	var near := ReefSamples.staged(6).duplicate() as ChainData
	near.far_end_walk_s = Vector2(200.0, 300.0)
	for run_seed: int in range(1, SEEDS + 1):
		var attempt: GeneratedIsland = IslandGenerator.attempt_island(run_seed, 6, near, GameState.content, 0, false)
		var failures: PackedStringArray = attempt.report["failures"]
		if failures.is_empty() or not failures[0].begins_with("walk: far end"):
			assert_true(not failures.is_empty() and failures[0].begins_with("spine:"), "run seed %d: only a spine cut too short stops earlier" % run_seed)
			continue
		stopped += 1
		assert_eq(failures.size(), 1, "run seed %d: rejected for its far end alone" % run_seed)
		assert_eq(attempt.pois.size(), 0, "run seed %d: no POI was tried" % run_seed)
		assert_null(attempt.layout, "run seed %d: the attempt was not written" % run_seed)
	assert_gt(stopped, 0, "some first attempts are painted and stop at their far end")


func test_the_fallback_island_is_valid_and_recorded() -> void:
	var spare: GeneratedIsland = IslandGenerator.generate(chain.fallback_seed, 0, chain)
	assert_false(spare.fallback, "the fallback island is found within the cap")
	assert_eq(IslandValidator.check(chain, spare.built, spare.pois, GameState.content), PackedStringArray(), "it passes the new bands")
	assert_eq(spare.island_hash, FALLBACK_HASH, "the fallback island of reef_traps (run seed 9090, index 0)")
	assert_eq(spare.built.size, chain.grid_size, "index 0 is before the ramp: the template's own grid")


func _shell(run_seed: int) -> GameShell:
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = run_seed
	shell.island.with_creatures = false
	return shell


# The pick-up of `item_id` lying nearest `from` by walking, or null.
func _nearest(shell: GameShell, astar: AStarGrid2D, from: Vector2i, item_id: StringName) -> WorldItem:
	var best: WorldItem = null
	var best_s: float = INF
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.item_id != item_id or item.is_queued_for_deletion():
			continue
		var cell: Vector2i = CreatureNav.cell_of(item.global_position)
		if astar.get_id_path(from, cell).is_empty():
			continue
		var s: float = ReefSamples.seconds(astar, from, cell)
		if s < best_s:
			best_s = s
			best = item
	return best


## Exactly 1 player, offline: a lone arrival on the first and on the last reef walks to the nearest
## driftwood and rope, back to the beached raft, and mends it alone.
func test_one_player_walks_to_a_mends_materials_and_mends() -> void:
	for index: int in INDEXES:
		var shell := _shell(1)
		var expected: Dictionary = IslandSource.resolve(REEF, index, 1)
		shell.session.travel_to(String(REEF), index, expected["island_hash"], {1: ARRIVAL}, 40.0)
		await wait_process_frames(2)
		assert_eq(shell.session.island_difficulty().players, 1, "exactly one player")
		assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
		var built: IslandLayout = shell.travel.island.built
		assert_eq(built.size, SIZES[index], "island %d is its stage's size" % index)
		var body := shell.session.body(1)
		var from: Vector2i = built.landing_cells()[0]
		assert_eq(CreatureNav.cell_of(body.global_position), from, "island %d: on the first landing cell" % index)
		var raft := shell.session.get_node_or_null("Raft") as Raft
		assert_not_null(raft, "island %d: the raft is beached" % index)
		if raft == null:
			continue
		assert_eq(CreatureNav.cell_of(raft.global_position), built.raft_site)
		var before: float = raft.integrity
		var astar: AStarGrid2D = ReefSamples.walk_grid(built)
		var walked: float = 0.0
		var at: Vector2i = from
		for item_id: StringName in [&"driftwood", &"rope"]:
			var item: WorldItem = _nearest(shell, astar, at, item_id)
			assert_not_null(item, "island %d: %s lies in reach" % [index, item_id])
			if item == null:
				continue
			var cell: Vector2i = CreatureNav.cell_of(item.global_position)
			walked += ReefSamples.seconds(astar, at, cell)
			at = cell
			body.global_position = item.global_position
			item.interactable.interacted.emit(body)
			assert_gte(body.inventory.count_id(item_id), 1, "island %d: %s picked up" % [index, item_id])
		walked += ReefSamples.seconds(astar, at, built.raft_site)
		gut.p("island %d: %.0f s of walking for one mend" % [index, walked])
		assert_lte(walked, 90.0, "island %d: a mend's walk is a short stop, not the whole tour" % index)
		body.global_position = raft.work_point.global_position
		assert_true(shell.session.craft_for(CoopSession.HOST_ID, MEND, shell.session.get_path_to(raft)), "island %d: a mend opens" % index)
		raft.job.deposit(body)
		assert_true(body.crafter.start_work(raft.job), "island %d: one player works the mend" % index)
		body.crafter.advance(10.0)
		assert_gt(raft.integrity, before, "island %d: the lashings are tighter" % index)
		NetManager.leave()
		shell.queue_free()
		await wait_process_frames(2)


## Exactly 1 player, offline: a solo crossing from the first reef lands on the second, the bigger
## island the run seed names, with the raft beached on its site.
func test_one_player_travels_from_reef_to_reef() -> void:
	var shell := _shell(1)
	shell.session.travel_to(String(REEF), 3, ReefSamples.dressed(1).island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3)
	# el-faro: island 4 is a fork (la-piedra: two of the reef, the lighthouse and the rocky key), so the
	# lone player turns the heading to the reef if the seed did not deal it first.
	var turns: int = 0
	while shell.travel.next_heading() != REEF and turns < shell.travel.next_offers().size():
		assert_true(shell.travel.turn_heading(CoopSession.HOST_ID), "the lone player turns the heading")
		turns += 1
	assert_eq(shell.travel.next_heading(), REEF, "heading for the reef")
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 100.0
	result.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	shell.travel.crossing_ended(result)
	assert_true(await wait_until(func() -> bool: return shell.travel.island.layout.id == &"reef_traps_4", 5.0), "the second reef loads")
	var expected: Dictionary = IslandSource.resolve(REEF, 4, 1)
	assert_eq(IslandSource.hash_of(shell.travel.island.layout), expected["island_hash"], "island 4 of the reef for run seed 1")
	assert_ne(expected["island_hash"], ReefSamples.dressed(1).island_hash, "another island than the first reef")
	# Re-pinned 2026-12-11 (islas-grandes): island 4 is 128x104 (it was 128x96), island 3 112x84 (96x72).
	assert_eq(shell.travel.island.built.size, Vector2i(128, 104), "the second reef is bigger than the first")
	assert_eq(ReefSamples.island(1).built.size, SIZES[3])
	assert_eq(shell.travel.history.current_index(), 4)
	assert_eq(shell.session.island_difficulty().players, 1, "exactly one player")
	assert_eq(CreatureNav.cell_of(shell.session.body(1).global_position), shell.travel.island.built.landing_cells()[0], "on the first landing cell")
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "the raft is beached on its site")
	if raft != null:
		assert_eq(CreatureNav.cell_of(raft.global_position), shell.travel.island.built.raft_site)
	assert_ne(shell.travel.check(), IslandTravel.Outcome.OVER, "the run goes on")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
