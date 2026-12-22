extends GutTest
## parajes-del-arrecife: each generated reef (islands 3-6) gets its far, empty ground dressed from the
## run seed once it is generated: the same seed dresses the same reef (on a worker thread too), seed 0
## keeps the reef as generated, everything the generator stood stays, every piece laid is reached on
## foot, a bigger reef gets more parajes, no raft wood is laid, each reef paraje stands its landmark,
## the empty ground is about halved, and the island text carries the dressing and reads back to the
## same hash. With exactly 1 player, offline, a run lands on a dressed reef. A host and a client on
## the same dressed reef: test_island_generator_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REEF: StringName = &"reef_traps"
const T := DataEnums.Terrain
const LAND: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB, T.ROCK]
const SEEDS: Array[int] = [1, 2, 3]
## A land cell farther than this many steps of walking from anything standing is empty ground.
const FAR_STEPS: int = 10
## The parajes no reef may roll: the raft for sale (a reef's driftwood stays exact), the stranded
## boat (the wreck route's launch already lies on the shore), the rookery (the coast cay's own) and
## (una-vez-por-viaje) the camp of the ones who left, which a run meets on islands 1 and 2.
const NOT_ON_REEFS: Array[StringName] = [&"se_vende_balsa", &"bote_varado", &"colonia", &"campamento"]
## una-vez-por-viaje: seeds over which every scene the run deals is laid somewhere.
const LANDMARK_SEEDS: Array[int] = [1, 2, 3, 4]
## Raft wood a reef's generator lays exactly.
const RAFT_WOOD: Array[StringName] = [&"driftwood", &"inner_tube"]
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var settings_path: String = UserTmp.path("test_parajes_del_arrecife_settings.cfg")
var _made: Dictionary[String, GeneratedIsland] = {}


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _chain() -> ChainData:
	return ReefSamples.chain()


# The reef as generated, and as a run builds it: island 3 from ReefSamples (shared by every script
# in the run), the others made once for this script (generating island 6 takes seconds).
func _generated(index: int, seed_value: int) -> GeneratedIsland:
	if index == ReefSamples.INDEX:
		return ReefSamples.island(seed_value)
	var key: String = "%d|%d" % [index, seed_value]
	if not _made.has(key):
		_made[key] = IslandGenerator.generate(seed_value, index, _chain())
	return _made[key]


func _reef(index: int, seed_value: int) -> GeneratedIsland:
	if index == ReefSamples.INDEX:
		return ReefSamples.dressed(seed_value, index)
	var key: String = "dressed|%d|%d" % [index, seed_value]
	if not _made.has(key):
		_made[key] = ParajeDresser.generated(_generated(index, seed_value), _chain().parajes, seed_value, index, GameState.content)
	return _made[key]


func _laid(island: GeneratedIsland) -> Array:
	return island.layout.get_meta(ParajeDresser.PLACED_META, [])


# The cells of every piece `built` stands: markers, pick-ups, signs, decor and creature posts.
func _standing(built: IslandLayout) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.append_array(built.palms)
	cells.append_array(built.tide_pools)
	cells.append_array(built.hut_cells)
	cells.append_array(built.drink_spots)
	cells.append_array(built.coop_spawns)
	for cell: Vector2i in [built.solo_spawn, built.workbench, built.raft_site, built.chest]:
		if cell.x >= 0:
			cells.append(cell)
	for entries: Array in [built.pickups, built.signs, built.decor, built.creature_posts]:
		for entry: Dictionary in entries:
			cells.append(entry["cell"])
	return cells


# The share of land reached on foot that lies farther than FAR_STEPS from anything standing.
func _empty_share(layout: IslandLayoutData) -> float:
	var built: IslandLayout = IslandLayout.build(layout)
	var walked: Dictionary[Vector2i, int] = built.walk_distances_from(built.solo_spawn)
	var dist: Dictionary[Vector2i, int] = {}
	var queue: Array[Vector2i] = []
	for cell: Vector2i in _standing(built):
		if not dist.has(cell):
			dist[cell] = 0
			queue.append(cell)
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in ParajeDresser.STEPS4:
			var next: Vector2i = cell + step
			if walked.has(next) and not dist.has(next):
				dist[next] = dist[cell] + 1
				queue.append(next)
	var land: int = 0
	var empty: int = 0
	for cell: Vector2i in walked:
		if not LAND.has(built.terrain.terrain_at(cell)):
			continue
		land += 1
		if dist.get(cell, FAR_STEPS + 1) > FAR_STEPS:
			empty += 1
	return float(empty) / float(maxi(land, 1))


func _units(built: IslandLayout, items: Array[StringName]) -> int:
	var units: int = 0
	for entry: Dictionary in built.pickups:
		if items.has(entry["item_id"]):
			units += int(entry["count"])
	return units


# --- the dressing ------------------------------------------------------------------------


func test_the_same_seed_dresses_the_same_reef() -> void:
	var first: GeneratedIsland = IslandSource.reef_island(_chain(), 3, 5, GameState.content)
	var again: GeneratedIsland = IslandSource.reef_island(_chain(), 3, 5, GameState.content)
	assert_true(IslandSource.is_digest(first.island_hash), "the reef is dressed")
	assert_eq(again.island_hash, first.island_hash, "same seed, same reef")
	assert_eq(again.layout.rows, first.layout.rows)
	assert_eq(first.island_hash, IslandLayoutWriter.digest(first.layout), "its hash is its text's")
	assert_eq(IslandSource.art_key(first.layout), StringName(first.island_hash), "and its art key")
	assert_false(_laid(first).is_empty(), "parajes were laid")
	assert_eq(first.layout.id, &"reef_traps_3", "the id names the chain and the island")
	assert_eq(first.pois, ReefSamples.island(5).pois, "the generator's POIs are kept")


func test_seed_0_keeps_the_reef_as_generated() -> void:
	var plain: GeneratedIsland = IslandGenerator.generate(0, 3, _chain())
	var resolved: GeneratedIsland = IslandSource.reef_island(_chain(), 3, 0, GameState.content)
	assert_eq(resolved.island_hash, plain.island_hash, "seed 0: the generator's island")
	assert_false(resolved.layout.has_meta(ParajeDresser.PLACED_META), "no paraje")
	var bare := ReefSamples.chain().duplicate() as ChainData
	bare.parajes = null
	assert_eq(IslandSource.reef_island(bare, 3, 1, GameState.content).island_hash, ReefSamples.island(1).island_hash, "a chain with no rules is never dressed")


func test_a_dressed_reef_is_another_island() -> void:
	var hashes: Dictionary[String, bool] = {}
	for seed_value: int in SEEDS:
		var dressed: GeneratedIsland = _reef(3, seed_value)
		assert_ne(dressed.island_hash, _generated(3, seed_value).island_hash, "seed %d: dressed is not as generated" % seed_value)
		hashes[dressed.island_hash] = true
		var count: int = _laid(dressed).size()
		assert_between(count, 2, 3, "seed %d: island 3 gets 2 or 3 parajes" % seed_value)
	assert_eq(hashes.size(), SEEDS.size(), "every seed dresses another reef")


func test_what_the_generator_stood_stays() -> void:
	var rules: ParajeRulesData = _chain().parajes
	for index: int in [3, 4]:
		for seed_value: int in SEEDS:
			var plain: GeneratedIsland = _generated(index, seed_value)
			var dressed: GeneratedIsland = _reef(index, seed_value)
			var base := IslandLayout.build(plain.layout)
			var built := IslandLayout.build(dressed.layout)
			var where: String = "island %d seed %d" % [index, seed_value]
			assert_true(built.problems().is_empty(), "%s reads: %s" % [where, built.problems()])
			assert_eq(built.solo_spawn, base.solo_spawn, "%s: the first landing" % where)
			assert_eq(built.coop_spawns, base.coop_spawns, "%s: the landings" % where)
			assert_eq(built.raft_site, base.raft_site, "%s: the raft site" % where)
			assert_eq(built.palms, base.palms, "%s: the palms" % where)
			assert_eq(dressed.layout.route_ids, plain.layout.route_ids, "%s: the routes" % where)
			assert_eq(dressed.layout.coconut_total, plain.layout.coconut_total)
			assert_eq(dressed.layout.get_meta(IslandLayoutWriter.CHAIN_META, &""), REEF, "%s: the chain" % where)
			assert_eq(dressed.layout.get_meta(IslandLayoutWriter.CLIMB_META, &""), plain.layout.get_meta(IslandLayoutWriter.CLIMB_META, &""))
			var dressed_pickups: Dictionary[Vector2i, Dictionary] = {}
			for entry: Dictionary in built.pickups:
				dressed_pickups[entry["cell"]] = entry
			var kept: int = 0
			for entry: Dictionary in base.pickups:
				var same: Dictionary = dressed_pickups.get(entry["cell"], {})
				if same.get("item_id", &"") == entry["item_id"] and same.get("count", 0) == entry["count"]:
					kept += 1
			assert_eq(kept, base.pickups.size(), "%s: every pick-up the generator laid" % where)
			# The ground round every marker and POI anchor is untouched.
			var plain_glyphs: Dictionary[String, bool] = ParajeDresser._plain_glyphs(plain.layout)
			var marked: Array[Vector2i] = []
			for y: int in plain.layout.rows.size():
				for x: int in plain.layout.rows[y].length():
					if not plain_glyphs.has(plain.layout.rows[y][x]):
						marked.append(Vector2i(x, y))
			for poi: Dictionary in plain.pois:
				marked.append(poi["anchor"])
			# la-red-fantasma: a route's starter POI keeps its anchor and the ground round it.
			assert_eq(built.route_starts, base.route_starts, "%s: the route starters" % where)
			for route_id: StringName in plain.layout.route_starts:
				marked.append(plain.layout.route_starts[route_id])
			var moved: int = 0
			for cell: Vector2i in marked:
				for dy: int in range(-rules.keep_tiles, rules.keep_tiles + 1):
					for dx: int in range(-rules.keep_tiles, rules.keep_tiles + 1):
						var near: Vector2i = cell + Vector2i(dx, dy)
						if base.terrain.cells.has(near) and built.terrain.terrain_at(near) != base.terrain.terrain_at(near):
							moved += 1
			assert_eq(moved, 0, "%s: the ground round every kept cell is as generated" % where)


# la-red-fantasma: a route's starter POI (the ghost net) is a `start` line, not a glyph; the dresser
# keeps it and the ground round it like one. Seed 1 puts the net on island 5.
func test_a_route_starter_keeps_its_ground() -> void:
	var rules: ParajeRulesData = _chain().parajes
	for index: int in [3, 4, 5]:
		for seed_value: int in SEEDS:
			var plain: GeneratedIsland = _generated(index, seed_value)
			if plain.layout.route_starts.is_empty():
				continue
			var base := IslandLayout.build(plain.layout)
			var built := IslandLayout.build(_reef(index, seed_value).layout)
			var where: String = "island %d seed %d" % [index, seed_value]
			assert_eq(built.route_starts, base.route_starts, "%s: the starters stand where the generator put them" % where)
			for route_id: StringName in plain.layout.route_starts:
				var start: Vector2i = plain.layout.route_starts[route_id]
				var moved: int = 0
				for dy: int in range(-rules.keep_tiles, rules.keep_tiles + 1):
					for dx: int in range(-rules.keep_tiles, rules.keep_tiles + 1):
						var near: Vector2i = start + Vector2i(dx, dy)
						if base.terrain.cells.has(near) and built.terrain.terrain_at(near) != base.terrain.terrain_at(near):
							moved += 1
				assert_eq(moved, 0, "%s: the ground round the %s start is as generated" % [where, route_id])
			# The dresser marks the start itself, with no POI list to lean on.
			var dresser := ParajeDresser.new()
			dresser.base = plain.layout
			dresser.rules = rules
			dresser.catalog = GameState.content
			dresser._read()
			for route_id: StringName in plain.layout.route_starts:
				var at: int = dresser._at(plain.layout.route_starts[route_id])
				assert_eq(dresser._marked[at], 1, "%s: the dresser keeps the %s start" % [where, route_id])
			return
	fail_test("no reef of seeds %s on islands 3 to 5 has a route starter" % [SEEDS])


func test_everything_laid_is_reached_on_foot() -> void:
	for index: int in [3, 4]:
		for seed_value: int in SEEDS:
			var base := IslandLayout.build(_generated(index, seed_value).layout)
			var built := IslandLayout.build(_reef(index, seed_value).layout)
			var walked: Dictionary[Vector2i, int] = built.walk_distances_from(built.solo_spawn)
			var before: Dictionary[Vector2i, int] = base.walk_distances_from(base.solo_spawn)
			var unreached: Array[Vector2i] = []
			for entries: Array in [built.pickups, built.signs, built.decor, built.creature_posts]:
				for entry: Dictionary in entries:
					if not walked.has(entry["cell"]):
						unreached.append(entry["cell"])
			for cell: Vector2i in _standing(base):
				if before.has(cell) and not walked.has(cell):
					unreached.append(cell)
			assert_eq(unreached, [] as Array[Vector2i], "island %d seed %d: everything is reached from the landing" % [index, seed_value])


func test_a_bigger_reef_gets_more_parajes() -> void:
	var rules: ParajeRulesData = _chain().parajes
	var totals: Dictionary[int, int] = {3: 0, 6: 0}
	for index: int in totals:
		for seed_value: int in SEEDS:
			var count: int = _laid(_reef(index, seed_value)).size()
			assert_between(count, rules.zones.x, rules.zones.y, "island %d seed %d" % [index, seed_value])
			totals[index] += count
	gut.p("parajes-del-arrecife: parajes laid over %d seeds: island 3 %d, island 6 %d" % [SEEDS.size(), totals[3], totals[6]])
	assert_gt(totals[6], totals[3], "island 6 gets more parajes than island 3")


func test_no_raft_wood_is_laid_on_a_reef() -> void:
	for paraje_id: StringName in GameState.content.list_ids(ParajeDresser.CATALOG_TYPE):
		var paraje := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, paraje_id) as ParajeData
		if not paraje.chain_ids.has(REEF):
			continue
		for entry: SpawnEntryData in paraje.loot:
			assert_false(RAFT_WOOD.has(entry.ref_id), "%s lays no %s" % [paraje_id, entry.ref_id])
	for index: int in [3, 4]:
		for seed_value: int in SEEDS:
			var base := IslandLayout.build(_generated(index, seed_value).layout)
			var built := IslandLayout.build(_reef(index, seed_value).layout)
			assert_eq(_units(built, RAFT_WOOD), _units(base, RAFT_WOOD), "island %d seed %d: the raft wood as generated" % [index, seed_value])


func test_each_reef_paraje_stands_its_landmark() -> void:
	var on_reefs: Dictionary[StringName, StringName] = {}
	for paraje_id: StringName in GameState.content.list_ids(ParajeDresser.CATALOG_TYPE):
		var paraje := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, paraje_id) as ParajeData
		if paraje.chain_ids.has(REEF):
			on_reefs[paraje_id] = paraje.landmark_id
	assert_eq(on_reefs.size(), 11, "eleven parajes may stand on a reef")
	var seen: Dictionary[StringName, bool] = {}
	for index: int in [3, 4, 5]:
		for seed_value: int in LANDMARK_SEEDS:
			var dressed: GeneratedIsland = _reef(index, seed_value)
			var built := IslandLayout.build(dressed.layout)
			var decor: Dictionary[Vector2i, StringName] = {}
			for entry: Dictionary in built.decor:
				decor[entry["cell"]] = entry["decor_id"]
			for laid: Dictionary in _laid(dressed):
				var id: StringName = laid["id"]
				seen[id] = true
				assert_false(NOT_ON_REEFS.has(id), "%s never stands on a reef" % id)
				assert_true(on_reefs.has(id), "%s names the reef" % id)
				if not on_reefs.get(id, &"").is_empty():
					assert_eq(decor.get(laid["site"], &""), on_reefs[id], "island %d seed %d: %s stands its landmark on its site" % [index, seed_value, id])
	for id: StringName in on_reefs:
		assert_true(seen.has(id), "%s is laid on some reef" % id)


func test_the_empty_ground_is_about_halved() -> void:
	for index: int in [3, 6]:
		var before: float = 0.0
		var after: float = 0.0
		for seed_value: int in SEEDS:
			before += _empty_share(_generated(index, seed_value).layout)
			after += _empty_share(_reef(index, seed_value).layout)
		before /= float(SEEDS.size())
		after /= float(SEEDS.size())
		gut.p("parajes-del-arrecife: island %d empty ground %.3f as generated, %.3f dressed" % [index, before, after])
		assert_lt(after, 0.30, "island %d dressed: under 30%% of its land is empty ground" % index)
		assert_lt(after, before * 0.70, "island %d dressed: under 70%% of the empty ground left" % index)


# --- the island text ---------------------------------------------------------------------


func test_the_island_text_carries_the_dressing() -> void:
	var reef: GeneratedIsland = _reef(3, 1)
	var text: String = IslandLayoutWriter.write(reef.layout)
	assert_true(text.contains("\ndecor "), "the decor is written")
	assert_true(text.contains("\nsign "), "the signs are written")
	assert_true(text.contains("\nshelter "), "the shelter's shade is written")
	assert_false(ParajeText.is_dressed_text(text), "a reef's text, not a handmade island's")
	var parsed: IslandLayoutData = IslandLayoutWriter.parse(text, GameState.content)
	assert_not_null(parsed, "the text reads back")
	if parsed != null:
		assert_eq(IslandLayoutWriter.digest(parsed), reef.island_hash, "to the same hash")
		assert_eq(parsed.rows, reef.layout.rows)
		assert_eq(parsed.decor_glyphs, reef.layout.decor_glyphs)
		assert_eq(parsed.creature_glyphs, reef.layout.creature_glyphs)
		assert_eq(parsed.signs.size(), reef.layout.signs.size())
		assert_eq(IslandLayout.build(parsed).decor, IslandLayout.build(reef.layout).decor, "the same decor stands")
	var read: IslandLayoutData = IslandSource.layout_from_text(text, GameState.content)
	assert_eq(IslandSource.hash_of(read), reef.island_hash, "a client builds the host's dressed reef from it")
	var plain: String = IslandLayoutWriter.write(ReefSamples.island(1).layout)
	for line: String in ["\ntidepool ", "\ndecor ", "\nsign ", "\ncreature ", "\nshelter "]:
		assert_false(plain.contains(line), "the reef as generated writes no%s line" % line.strip_edges())


func test_the_text_refuses_bad_dressing_lines() -> void:
	var text: String = IslandLayoutWriter.write(_reef(3, 1).layout)
	var decor_line: String = ""
	for line: String in text.split("\n"):
		if line.begins_with("decor "):
			decor_line = line
			break
	assert_ne(decor_line, "", "the reef has decor")
	var content := GameState.content
	assert_null(IslandLayoutWriter.parse(text + "\n" + decor_line, content), "a decor glyph given twice")
	assert_null(IslandLayoutWriter.parse(text + "\ndecor ab faro_muerto", content), "a glyph of two characters")
	assert_null(IslandLayoutWriter.parse(text + "\ncreature Ñ hutia", content), "a glyph outside the alphabet")
	assert_null(IslandLayoutWriter.parse(text + "\ncreature [ no_such_creature", content), "a creature the catalog does not have")
	assert_null(IslandLayoutWriter.parse(text + "\nshelter a", content), "a second shelter line")


func test_a_reef_dressed_on_a_thread_is_the_same() -> void:
	IslandSource.clear_cache()
	IslandSource.prepare(REEF, 3, 7)
	assert_true(IslandSource.is_preparing(REEF, 3, 7), "the reef is under way on a thread")
	IslandSource.settle()
	var resolved: Dictionary = IslandSource.resolve(REEF, 3, 7)
	var fresh: GeneratedIsland = IslandSource.reef_island(_chain(), 3, 7, GameState.content)
	assert_eq(resolved["island_hash"], fresh.island_hash, "the thread's reef is the main thread's")
	assert_true((resolved["layout"] as IslandLayoutData).has_meta(ParajeDresser.PLACED_META), "and it is dressed")
	assert_eq(IslandSource.text_of(resolved), IslandLayoutWriter.write(fresh.layout), "the text a host would send")


# --- solo ----------------------------------------------------------------------------------


func test_a_solo_run_lands_on_a_dressed_reef() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = 1
	shell.session.travel_to("coast_cay", 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 70.0
	result.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	shell.travel.crossing_ended(result)
	assert_true(await wait_until(func() -> bool: return shell.travel.island.layout.id == &"reef_traps_3", 3.0), "the reef loads")
	var expected: GeneratedIsland = ReefSamples.dressed(1)
	assert_eq(IslandSource.hash_of(shell.travel.island.layout), expected.island_hash, "the reef dressed for run seed 1")
	var built: IslandLayout = shell.travel.island.built
	var standing: Dictionary[StringName, bool] = {}
	for entry: Dictionary in built.decor:
		standing[entry["decor_id"]] = true
	for laid: Dictionary in _laid(expected):
		var paraje := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, laid["id"]) as ParajeData
		if not paraje.landmark_id.is_empty():
			assert_true(standing.has(paraje.landmark_id), "%s's landmark stands on the reef" % laid["id"])
	var reached: Dictionary[Vector2i, int] = built.walk_distances_from(CreatureNav.cell_of(shell.session.body(1).global_position))
	for entry: Dictionary in built.signs:
		assert_true(reached.has(entry["cell"]), "the lone player reaches the sign at %s" % entry["cell"])
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
