extends GutTest
## los-parajes: a handmade island with parajes rules (the sandbar, the coast cay) gets its far,
## empty ground dressed from the run seed: the same seed dresses the same island on every peer,
## another seed another island, seed 0 keeps it as drawn, the island's own places stay as drawn,
## everything laid is reached on foot, the far ground is far less empty, and the canonical text a
## client builds from hashes to the host's island. Through the shell with exactly 1 player offline
## (the first island is the run's own), and with a host and a client (the client builds the host's
## dressed island when the run begins and on the next island).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
const T := DataEnums.Terrain
const LAND: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB, T.ROCK]
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8]
## A land cell farther than this many steps of walking from anything standing is empty ground.
const FAR_STEPS: int = 10

var settings_path: String = UserTmp.path("test_los_parajes_settings.cfg")
var shells: ShellHarness
# Each (island, seed) is dressed once for the whole script: dressing is deterministic (the first case
# checks that on fresh dressings) and about 0.3 s each, and the suite runs near CI's time limit.
var _made: Dictionary[String, GeneratedIsland] = {}


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()
	ChainVariants.unpin_all()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _base(id: StringName) -> IslandLayoutData:
	return GameState.content.get_entry(&"islands", id) as IslandLayoutData


func _index(id: StringName) -> int:
	return 1 if id == SANDBAR else 2


func _dressed(id: StringName, seed_value: int) -> GeneratedIsland:
	var key: String = "%s|%d" % [id, seed_value]
	if not _made.has(key):
		_made[key] = _fresh(id, seed_value)
	return _made[key]


func _fresh(id: StringName, seed_value: int) -> GeneratedIsland:
	return ParajeDresser.island(_base(id), seed_value, _index(id), GameState.content)


# The cells of `layout` whose glyph stands for something (not bare ground).
func _marked(layout: IslandLayoutData) -> Dictionary[Vector2i, String]:
	var plain: Dictionary[String, bool] = ParajeDresser._plain_glyphs(layout)
	var marked: Dictionary[Vector2i, String] = {}
	for y: int in layout.rows.size():
		for x: int in layout.rows[y].length():
			var glyph: String = layout.rows[y][x]
			if not plain.has(glyph):
				marked[Vector2i(x, y)] = glyph
	return marked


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


# --- the dressing ------------------------------------------------------------------------


func test_the_same_seed_dresses_the_same_island() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var first: GeneratedIsland = _fresh(id, 5)
		var again: GeneratedIsland = _fresh(id, 5)
		assert_true(IslandSource.is_digest(first.island_hash), "%s is dressed" % id)
		assert_eq(again.island_hash, first.island_hash, "%s: same seed, same island" % id)
		assert_eq(again.layout.rows, first.layout.rows)
		assert_eq(IslandSource.art_key(first.layout), StringName(first.island_hash), "its hash is its art key")


func test_other_seeds_dress_other_islands() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var hashes: Dictionary[String, bool] = {}
		var laid: Dictionary[StringName, int] = {}
		for seed_value: int in SEEDS:
			var made: GeneratedIsland = _dressed(id, seed_value)
			hashes[made.island_hash] = true
			var parajes: Array = made.report["parajes"]
			assert_between(parajes.size(), 3, 4, "%s seed %d lays 3 or 4 parajes" % [id, seed_value])
			for entry: Dictionary in parajes:
				laid[entry["id"]] = laid.get(entry["id"], 0) + 1
		assert_eq(hashes.size(), SEEDS.size(), "%s: every seed dresses another island" % id)
		assert_gte(laid.size(), 4, "%s: at least four kinds of paraje over %d seeds" % [id, SEEDS.size()])


func test_seed_zero_keeps_the_islands_as_drawn() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var resolved: Dictionary = IslandSource.resolve(id, _index(id), 0)
		assert_eq(resolved["layout"], _base(id), "%s as drawn" % id)
		assert_eq(resolved["island_hash"], "")
		assert_false(resolved["dressed"])
	var drawn_once: Dictionary = IslandSource.resolve(&"cayo_sin_norte", 2, 7)
	assert_eq(drawn_once["island_hash"], "", "a layout with no parajes rules is drawn once")


func test_resolve_dresses_a_handmade_island_from_the_run_seed() -> void:
	# el-caserio: the coast cay's standard, whatever a run seed's variant draw (this reads the dressing).
	ChainVariants.pin(COAST, &"")
	var resolved: Dictionary = IslandSource.resolve(COAST, 2, 7)
	assert_true(resolved["dressed"])
	assert_false(resolved["chain"])
	assert_eq(resolved["island_hash"], _dressed(COAST, 7).island_hash)
	assert_eq(IslandSource.source_id(resolved["layout"]), COAST, "it is still the coast cay")
	assert_eq(IslandSource.hash_of(resolved["layout"]), resolved["island_hash"])
	assert_true(CoopSession.is_travel(COAST, 2, resolved["island_hash"]), "a travel there carries its hash")


func test_the_islands_own_places_stay_as_drawn() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var base: IslandLayoutData = _base(id)
		var marked: Dictionary[Vector2i, String] = _marked(base)
		var drawn: IslandLayout = IslandLayout.build(base)
		var keep: int = base.parajes.keep_tiles
		for seed_value: int in [2, 7]:
			var layout: IslandLayoutData = _dressed(id, seed_value).layout
			var built: IslandLayout = IslandLayout.build(layout)
			var moved: PackedStringArray = PackedStringArray()
			for cell: Vector2i in marked:
				if layout.rows[cell.y][cell.x] != marked[cell]:
					moved.append(str(cell))
			assert_eq(moved, PackedStringArray(), "%s seed %d: every place drawn keeps its glyph" % [id, seed_value])
			var repainted: int = 0
			for cell: Vector2i in marked:
				for dy: int in range(-keep, keep + 1):
					for dx: int in range(-keep, keep + 1):
						var near: Vector2i = cell + Vector2i(dx, dy)
						if drawn.terrain.cells.has(near) and built.terrain.terrain_at(near) != drawn.terrain.terrain_at(near):
							repainted += 1
			assert_eq(repainted, 0, "%s seed %d: the ground round them is as drawn" % [id, seed_value])
			assert_eq(built.shelter_cells, drawn.hut_cells, "%s: the shelter art stands over the drawn roof only" % id)
			assert_eq(built.problems(), PackedStringArray(), "%s seed %d reads clean" % [id, seed_value])


func test_everything_laid_is_reached_on_foot() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var before: Dictionary[Vector2i, int] = IslandLayout.build(_base(id)).walk_distances_from(IslandLayout.build(_base(id)).solo_spawn)
		var drawn_places: Array[Vector2i] = []
		for cell: Vector2i in _standing(IslandLayout.build(_base(id))):
			if before.has(cell):
				drawn_places.append(cell)
		for seed_value: int in SEEDS:
			var built: IslandLayout = IslandLayout.build(_dressed(id, seed_value).layout)
			var walked: Dictionary[Vector2i, int] = built.walk_distances_from(built.solo_spawn)
			var cut_off: PackedStringArray = PackedStringArray()
			for cell: Vector2i in _standing(built):
				if not walked.has(cell) and not drawn_places.has(cell) and not before.has(cell):
					cut_off.append(str(cell))
			for cell: Vector2i in drawn_places:
				if not walked.has(cell):
					cut_off.append("drawn %s" % cell)
			assert_eq(cut_off, PackedStringArray(), "%s seed %d: nothing laid or drawn is cut off" % [id, seed_value])


func test_new_land_keeps_its_ring_of_shallows() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var drawn: IslandLayout = IslandLayout.build(_base(id))
		for seed_value: int in SEEDS:
			var built: IslandLayout = IslandLayout.build(_dressed(id, seed_value).layout)
			var bare: int = 0
			for cell: Vector2i in built.terrain.cells:
				var ground: int = built.terrain.terrain_at(cell)
				if not LAND.has(ground) or LAND.has(drawn.terrain.terrain_at(cell)):
					continue
				for step: Vector2i in ParajeDresser.STEPS8:
					if built.terrain.cells.has(cell + step) and built.terrain.terrain_at(cell + step) == T.DEEP:
						bare += 1
			assert_eq(bare, 0, "%s seed %d: new land never touches deep water" % [id, seed_value])


func test_the_far_ground_is_far_less_empty() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var drawn: float = _empty_share(_base(id))
		var dressed: float = 0.0
		for seed_value: int in SEEDS:
			dressed += _empty_share(_dressed(id, seed_value).layout)
		dressed /= float(SEEDS.size())
		gut.p("los-parajes: %s empty ground %.3f as drawn, %.3f dressed" % [id, drawn, dressed])
		assert_gt(drawn, 0.35, "%s as drawn has its empty far side" % id)
		assert_lt(dressed, 0.25, "%s dressed: at most a quarter of its land is empty ground" % id)
		assert_lt(dressed, drawn * 0.55, "%s dressed: under 55%% of the empty ground left" % id)


func test_each_paraje_lays_its_landmark_and_holdings() -> void:
	var landmarks: Dictionary[StringName, StringName] = {}
	for paraje_id: StringName in GameState.content.list_ids(ParajeDresser.CATALOG_TYPE):
		var paraje := GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, paraje_id) as ParajeData
		assert_not_null(paraje, "%s reads" % paraje_id)
		assert_false(paraje.layout_ids.is_empty() and paraje.chain_ids.is_empty(), "%s names its islands" % paraje_id)
		if not paraje.landmark_id.is_empty():
			assert_true(_has_look(paraje.landmark_id), "%s's landmark is drawn" % paraje_id)
		# parajes-del-arrecife: a reef-only paraje is laid on the reefs (test_parajes_del_arrecife.gd).
		if not paraje.layout_ids.is_empty():
			landmarks[paraje_id] = paraje.landmark_id
	var seen: Dictionary[StringName, bool] = {}
	for id: StringName in [SANDBAR, COAST]:
		for seed_value: int in SEEDS:
			var made: GeneratedIsland = _dressed(id, seed_value)
			var built: IslandLayout = IslandLayout.build(made.layout)
			for entry: Dictionary in made.report["parajes"]:
				seen[entry["id"]] = true
				var landmark: StringName = landmarks[entry["id"]]
				if landmark.is_empty():
					continue
				var found: bool = false
				for decor: Dictionary in built.decor:
					if decor["cell"] == entry["site"] and decor["decor_id"] == landmark:
						found = true
				assert_true(found, "%s seed %d: %s stands at its site" % [id, seed_value, landmark])
	for paraje_id: StringName in landmarks:
		assert_true(seen.has(paraje_id), "%s is laid on some seed" % paraje_id)


func _has_look(decor_id: StringName) -> bool:
	for look: DecorLook in DecorArtData.standard().looks:
		if look.decor_id == decor_id and look.draws():
			return true
	return false


func test_a_thicket_stands_its_hutia_as_a_creature_post() -> void:
	var found: bool = false
	for seed_value: int in range(1, 30):
		var built: IslandLayout = IslandLayout.build(_dressed(SANDBAR, seed_value).layout)
		for post: Dictionary in built.creature_posts:
			if post["creature_id"] == &"hutia":
				found = true
				assert_eq(built.terrain.terrain_at(post["cell"]), T.SCRUB, "in the thicket's scrub")
		if found:
			break
	assert_true(found, "some seed's thicket has its hutía")


# --- the canonical text ------------------------------------------------------------------


func test_the_text_hashes_to_the_island_and_reads_back() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var made: GeneratedIsland = _dressed(id, 3)
		var text: String = IslandSource.text_of({"layout": made.layout, "chain": false, "dressed": true})
		assert_true(ParajeText.is_dressed_text(text))
		assert_false(ParajeText.is_dressed_text(IslandLayoutWriter.write(ReefSamples.island(20).layout)), "a reef's text is not a dressed one")
		assert_eq(text.sha256_text(), made.island_hash, "%s: the text's SHA-256 is the island hash" % id)
		assert_lt(text.length(), CoopSession.MAX_ISLAND_TEXT, "it fits one message")
		var back: IslandLayoutData = IslandSource.layout_from_text(text)
		assert_not_null(back, "%s reads back" % id)
		assert_eq(ParajeText.digest(back), made.island_hash, "the same island")
		assert_eq(IslandSource.hash_of(back), made.island_hash, "its art key is its hash")
		assert_eq(IslandSource.source_id(back), id)
		assert_eq(IslandLayout.build(back).shelter_cells, IslandLayout.build(_base(id)).hut_cells)


func test_a_bad_text_is_refused() -> void:
	var text: String = ParajeText.write(_dressed(SANDBAR, 3).layout)
	assert_null(ParajeText.parse(text.replace("\nbase sandbar\n", "\nbase cayo_sin_norte\n"), GameState.content), "a base drawn once")
	assert_null(ParajeText.parse(text.replace("\nbase sandbar\n", "\nbase nowhere\n"), GameState.content), "no such base")
	assert_null(ParajeText.parse(text.replace("\nlegend\n", "\nlegend\nwhatever 1\n"), GameState.content), "an unknown line")
	var rows: PackedStringArray = text.split("\n")
	rows[3] = rows[3].substr(1)
	assert_null(ParajeText.parse("\n".join(rows), GameState.content), "a short row")
	rows = text.split("\n")
	rows[3] = "\"" + rows[3].substr(1)
	assert_null(ParajeText.parse("\n".join(rows), GameState.content), "a quote is no glyph")


func test_the_coast_cay_is_dressed_on_a_thread_before_the_party_sails() -> void:
	IslandSource.clear_cache()
	IslandSource.prepare(COAST, 2, 91)
	IslandSource.settle()
	var resolved: Dictionary = IslandSource.resolve(COAST, 2, 91)
	# el-caserio: whichever coast cay the run seed draws there (the bunker or the fishing village), the
	# main thread dresses that same drawn layout.
	var drawn: IslandLayoutData = ChainVariants.drawn_layout(_base(COAST), 2, 91)
	assert_eq(resolved["island_hash"], ParajeDresser.island(drawn, 91, 2, GameState.content).island_hash, "the thread's island is the main thread's")
	assert_false(IslandSource.is_preparing(COAST, 2, 91))
	IslandSource.clear_cache()


# --- runs --------------------------------------------------------------------------------


func _solo_shell(seed_value: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return seed_value
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func test_a_solo_run_starts_on_its_own_sandbar() -> void:
	var shell := _solo_shell(9)
	var expected: Dictionary = IslandSource.resolve(SANDBAR, 1, 9)
	assert_eq(IslandSource.hash_of(shell.island.layout), expected["island_hash"], "the run's sandbar is dressed from its seed")
	assert_true(IslandSource.is_digest(IslandSource.hash_of(shell.island.layout)))
	assert_eq(shell.travel.history.current_id(), SANDBAR, "it is still the sandbar")
	assert_eq(shell.travel.history.current_index(), 1)
	assert_eq(shell.island.built.shelter_cells, IslandLayout.build(_base(SANDBAR)).hut_cells, "the hut stands where it is drawn")
	var join: Dictionary = shell.session.join_state()
	assert_eq(join["island_hash"], StringName(expected["island_hash"]), "a joiner is told the island's hash")


func test_seed_zero_starts_a_solo_run_on_the_sandbar_as_drawn() -> void:
	var shell := _solo_shell(0)
	assert_eq(shell.island.layout, _base(SANDBAR), "seed 0: the sandbar as drawn")
	assert_eq(shell.session.join_state()["island_hash"], &"", "and a joiner is told so")


func test_otra_vez_starts_on_another_sandbar() -> void:
	var seeds: Array[int] = [21, 22]
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return seeds.pop_front()
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var first: String = IslandSource.hash_of(shell.island.layout)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.meters.solo = true
	body.meters.thirst = 0.0
	body.meters.health = 2.0
	body.meters.tick(1.0, MeterContext.new())
	body.meters.tick(12.0, MeterContext.new())
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the run is over")
	(shell.screen as SummaryScreen).shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	(shell.screen as SummaryScreen).restart_button.pressed.emit()
	assert_eq(shell.flow, GameShell.Flow.RUN, "Otra vez")
	var second: String = IslandSource.hash_of(shell.island.layout)
	assert_true(IslandSource.is_digest(first) and IslandSource.is_digest(second))
	assert_ne(second, first, "the new run's sandbar is another one")
	assert_eq(second, IslandSource.resolve(SANDBAR, 1, 22)["island_hash"], "dressed from the new run's seed")


func test_the_shell_never_rolls_seed_zero() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	for k: int in 200:
		assert_ne(shell._roll_seed(), 0)


func test_a_client_builds_the_hosts_dressed_islands() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	var host_hash: String = IslandSource.hash_of(host.island.layout)
	assert_true(IslandSource.is_digest(host_hash), "the host's sandbar is dressed")
	assert_true(await shells.wait(func() -> bool: return IslandSource.hash_of(papo.island.layout) == host_hash), "the client builds the host's sandbar")
	assert_eq(papo.travel.history.current_index(), 1, "still island 1")
	host.island.with_creatures = false
	host.travel.travel(COAST)
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == 2), "both on the coast cay")
	var cay_hash: String = IslandSource.hash_of(host.island.layout)
	assert_true(IslandSource.is_digest(cay_hash), "the host's coast cay is dressed")
	assert_eq(IslandSource.hash_of(papo.island.layout), cay_hash, "the client's coast cay is the host's")
