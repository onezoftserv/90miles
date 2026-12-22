class_name IslandGenerator
extends RefCounted
## island-generator: builds a chain's island from its template (ChainData), the run seed and the
## island index, the same on every peer (design §4–§6). Attempts run 0 to max_attempts − 1, each
## with its own seeds; the last `relaxed_attempts` skip rolled POIs; when none passes, the chain's
## fallback island (the first valid attempt for its fallback seed and index 0) is used.
## reef-growth: `generate` first reads the chain as the journey's ramp stage of `index` grows it
## (IslandGrowth, `island_growth.tres`), so every attempt, check and the fallback use that stage's
## size, land, zones and walk bands. `attempt_island` takes the chain as given.

## Layout rule -> painter (a class with a static `paint`). A new chain with an existing painter is
## data only. el-faro: the lighthouse key is the reef's painter with its own numbers (a short, wide
## spine: a compact oval), so its rule names the same painter. el-carguero: the shipwreck reef is the reef
## painter too, a long rocky key with the freighter hull aground on it; el-casco-por-dentro: her painter
## moves that key west and lays the hull across its east end. el-manglar: the mangrove maze has its own.
## la-piedra: so do the rocky key's bird cliffs. las-noventa-millas: and the final bar its own. la-boya:
## and the buoy (a chain variant's override of the final bar's rule). la-desembocadura: and the river
## mouth (the mangrove's variant). el-hoyo-azul: and the blue hole (the reef's variant: the reef's
## painting with a hole cut where the land is widest). los-yates: and the yacht flat (the shipwreck
## reef's variant: the reef's painting with a flat of shallows and six berths off its long coast).
const PAINTERS: Dictionary[ChainData.LayoutRule, GDScript] = {
	ChainData.LayoutRule.REEF_RING: preload("res://scripts/levels/generation/reef_ring_painter.gd"),
	ChainData.LayoutRule.LIGHTHOUSE_ISLAND: preload("res://scripts/levels/generation/reef_ring_painter.gd"),
	ChainData.LayoutRule.FREIGHTER: preload("res://scripts/levels/generation/freighter_painter.gd"),
	ChainData.LayoutRule.MANGROVE_MAZE: preload("res://scripts/levels/generation/mangrove_maze_painter.gd"),
	ChainData.LayoutRule.BIRD_CLIFFS: preload("res://scripts/levels/generation/rock_colony_painter.gd"),
	ChainData.LayoutRule.TIDAL_SANDBAR: preload("res://scripts/levels/generation/final_bar_painter.gd"),
	ChainData.LayoutRule.DUNE_KEY: preload("res://scripts/levels/generation/dune_key_painter.gd"),
	ChainData.LayoutRule.BUOY: preload("res://scripts/levels/generation/buoy_painter.gd"),
	ChainData.LayoutRule.RIVER_MOUTH: preload("res://scripts/levels/generation/river_mouth_painter.gd"),
	ChainData.LayoutRule.BLUE_HOLE: preload("res://scripts/levels/generation/blue_hole_painter.gd"),
	ChainData.LayoutRule.YACHT_FLAT: preload("res://scripts/levels/generation/yacht_flat_painter.gd"),
}
## la-red-fantasma: `starters` last, so the starter POIs' draws are their own and move no other stage.
const STAGES: Array[StringName] = [&"land", &"bands", &"landing", &"pois", &"pickups", &"routes", &"starters"]

## en-un-dos-por-tres: nobody wants the island under way any more (IslandSource.give_up, while the game closes): the
## try under way is the last one, good or bad.
static var given_up: bool = false


## The island for (`run_seed`, `index`) of `chain`. `extra_check`, for tests only, takes the
## candidate GeneratedIsland and returns failure messages, run after the built-in checks.
## la-cantera: `variant`, the chain variant the island drew (IslandSource.reef_island), places its own
## signature POI in place of the chain's (ChainVariants.generating); null, the standard, as before.
static func generate(run_seed: int, index: int, template: ChainData, catalog: ContentCatalog = null, extra_check: Callable = Callable(), variant: ChainVariantData = null) -> GeneratedIsland:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	# reef-shapes: the stage's size first, then the shape family the run deals this island.
	# la-cantera: the variant's signature after the stage (a growth row cannot drop it) and before the
	# shape, so the family scales its walk band as it scales the chain's.
	var chain: ChainData = IslandShapes.at_index(ChainVariants.generating(IslandGrowth.at_index(template, index), variant), run_seed, index)
	var started: int = Time.get_ticks_usec()
	var result: GeneratedIsland = _search(run_seed, index, chain, content, extra_check)
	if result.fallback:
		var spare: GeneratedIsland = spare_island(chain, content)
		var attempts: Array = result.report["attempts"]
		result = _renamed(spare, chain, index, content)
		result.fallback = true
		result.attempts = attempts.size()
		result.report["attempts"] = attempts
	result.report["generation_ms"] = (Time.get_ticks_usec() - started) / 1000.0
	result.report["stage"] = Journey.stage(index)
	result.report["shape"] = chain.shape_family_id
	return result


## The fallback island of `chain` as it is given (reef-growth: a chain grown to a stage has that
## stage's fallback, the same size as the island it stands in for): the first valid attempt for the
## chain's fallback seed and index 0.
static func spare_island(chain: ChainData, catalog: ContentCatalog = null) -> GeneratedIsland:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var spare: GeneratedIsland = _search(chain.fallback_seed, 0, chain, content, Callable())
	if spare.fallback:
		push_error("island-generator: the fallback island of %s fails its checks" % chain.id)
	return spare


# Every attempt in turn; the first that passes, or the last one marked as the fallback.
static func _search(run_seed: int, index: int, chain: ChainData, catalog: ContentCatalog, extra_check: Callable) -> GeneratedIsland:
	var attempts: Array[Dictionary] = []
	var last: GeneratedIsland = null
	var count: int = maxi(1, chain.max_attempts)
	for attempt: int in count:
		var relaxed: bool = attempt >= count - chain.relaxed_attempts
		var island: GeneratedIsland = attempt_island(run_seed, index, chain, catalog, attempt, relaxed)
		var failures: PackedStringArray = island.report["failures"]
		if failures.is_empty() and extra_check.is_valid():
			failures.append_array(extra_check.call(island))
		attempts.append({
			"failures": failures, "pois": island.pois, "terrain": island.report["terrain"],
			"land_count": island.report["land_count"], "shore_width": island.report["shore_width"],
			"relaxed": relaxed,
		})
		last = island
		if failures.is_empty() or given_up:
			island.attempts = attempt + 1
			island.report["attempts"] = attempts
			return island
	last.fallback = true
	last.attempts = count
	last.report["attempts"] = attempts
	return last


## One attempt, checked: report has failures (empty when it passes), terrain, land_count and
## shore_width.
static func attempt_island(run_seed: int, index: int, chain: ChainData, catalog: ContentCatalog, attempt: int, relaxed: bool) -> GeneratedIsland:
	var rngs: Dictionary[StringName, RandomNumberGenerator] = {}
	for stage: StringName in STAGES:
		rngs[stage] = IslandSeeds.rng_for(run_seed, index, chain.id, attempt, stage)
	var island := GeneratedIsland.new()
	var painter: GDScript = PAINTERS.get(chain.layout_rule)
	if painter == null:
		island.report = {"failures": PackedStringArray(["painter: no painter for rule %d" % chain.layout_rule]), "terrain": PackedInt32Array(), "land_count": 0, "shore_width": 0}
		return island
	var painted: Dictionary = painter.call(&"paint", chain, rngs[&"land"], rngs[&"bands"])
	# reef-growth: a painter that gave up (a spine cut too short) painted nothing to place on.
	if not (painted["failures"] as PackedStringArray).is_empty():
		island.report = {
			"failures": PackedStringArray(painted["failures"]), "terrain": painted["terrain"], "land_count": 0, "shore_width": 0,
			"land_target": 0, "relaxed": relaxed, "spine_tiles": painted["spine_tiles"], "rolled_tiles": painted["rolled_tiles"],
		}
		return island
	var placer := PoiPlacer.new(chain, catalog, painted)
	placer.place(rngs[&"landing"], rngs[&"pois"], rngs[&"pickups"], rngs[&"routes"], relaxed)
	# la-red-fantasma: the rolled routes' starter POIs (Vieja's ghost net), after everything else and
	# only on an attempt still standing; one that fits nowhere is skipped, so it never fails one
	# (el-manglar: unless its route is guaranteed and needs it: the mangrove's skiff).
	if placer.failures.is_empty():
		placer.place_starters(rngs[&"starters"])
		# el-escondite: the POIs placed last (El Chino's hideout), after the starters, with the POI
		# dice where they stopped (nothing draws from them after the POIs), so they move nothing the
		# island already had.
		placer.place_last_pois(rngs[&"pois"])
		# las-plumas: the POI loot rows laid last, after every pick-up and starter, with the
		# pick-ups' dice, so they move nothing the island already had.
		placer.place_last(rngs[&"pickups"])
	var failures := PackedStringArray(painted["failures"])
	failures.append_array(placer.failures)
	island.pois = placer.pois
	island.report = {
		"failures": failures, "terrain": painted["terrain"], "land_count": painted["land_count"],
		"shore_width": painted["shore_width"], "land_target": painted["land_target"], "relaxed": relaxed, "spine_tiles": painted["spine_tiles"], "rolled_tiles": painted["rolled_tiles"],
	}
	# island-zones: an attempt whose placement already failed is not written, built or checked
	# again; its failures are the placer's.
	if not placer.landing.is_empty() and failures.is_empty():
		island.layout = IslandLayoutWriter.emit(chain, index, placer, catalog)
		island.built = IslandLayout.build(island.layout, catalog)
		island.island_hash = IslandLayoutWriter.digest(island.layout)
		island.layout.set_meta(IslandSource.ART_KEY_META, StringName(island.island_hash))
		failures.append_array(IslandValidator.check(chain, island.built, island.pois, catalog))
	island.report["failures"] = failures
	return island


# The fallback island under the requested island's id.
static func _renamed(spare: GeneratedIsland, chain: ChainData, index: int, catalog: ContentCatalog) -> GeneratedIsland:
	var island := GeneratedIsland.new()
	island.pois = spare.pois
	island.report = spare.report
	if spare.layout == null:
		return island
	var text: String = IslandLayoutWriter.write(spare.layout)
	var renamed: IslandLayoutData = IslandLayoutWriter.parse(text, catalog)
	if renamed == null:
		renamed = spare.layout
	renamed.id = StringName("%s_%d" % [chain.id, index])
	island.layout = renamed
	island.built = IslandLayout.build(renamed, catalog)
	island.island_hash = IslandLayoutWriter.digest(renamed)
	renamed.set_meta(IslandSource.ART_KEY_META, StringName(island.island_hash))
	return island
