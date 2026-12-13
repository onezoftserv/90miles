class_name ReefSamples
extends RefCounted
## island-generator tests: generated reefs shared by every test script in the run, so the 200-seed
## loops generate each island once. Run seeds are 1–200 and the island index is 3 (reef-growth:
## the first and smallest reef of the journey, ramp stage 1).

const CHAIN_PATH: String = "res://resources/chains/reef_traps.tres"
const INDEX: int = 3
const SEEDS: int = 200

static var _cache: Dictionary[int, GeneratedIsland] = {}
static var _dressed: Dictionary[String, GeneratedIsland] = {}


static func chain() -> ChainData:
	return load(CHAIN_PATH) as ChainData


## reef-growth: the reef as island `index` of the journey is generated (the template with its
## growth row's size, land, zones and walk bands). What `island` obeys is `staged()`, not `chain()`.
static func staged(index: int = INDEX) -> ChainData:
	return IslandGrowth.at_index(chain(), index)


## reef-shapes: the staged reef as `run_seed` shapes it (the family and facing dealt to this
## island, with the family's walk bands). What a generated island obeys is `shaped()`.
static func shaped(run_seed: int, index: int = INDEX) -> ChainData:
	return IslandShapes.at_index(staged(index), run_seed, index)


## Island 3 of the reef for `run_seed`, generated once per run.
static func island(run_seed: int) -> GeneratedIsland:
	if not _cache.has(run_seed):
		_cache[run_seed] = IslandGenerator.generate(run_seed, INDEX, chain())
	return _cache[run_seed]


## parajes-del-arrecife: island `index` of the reef for `run_seed` as a run builds it: generated,
## then dressed with the chain's parajes (as IslandSource.reef_island does), once per run.
static func dressed(run_seed: int, index: int = INDEX) -> GeneratedIsland:
	var key: String = "%d|%d" % [run_seed, index]
	if not _dressed.has(key):
		var generated: GeneratedIsland = island(run_seed) if index == INDEX else IslandGenerator.generate(run_seed, index, chain())
		_dressed[key] = ParajeDresser.generated(generated, chain().parajes, run_seed, index, GameState.content)
	return _dressed[key]


## la-tabla, el-almendron (2026-12-12): the pick-up groups laid by the island's starter POIs (the
## rental shack's "caseta", the beached car's "almendron_varado"): a route's own kit, laid only with
## it, which the reef's budgets count apart (la-red-fantasma: "its own change must count").
static func starter_groups(layout: IslandLayoutData) -> Dictionary[StringName, bool]:
	var found: Dictionary[StringName, bool] = {}
	for route_id: StringName in layout.route_start_pois:
		var poi := GameState.content.get_entry(&"pois", layout.route_start_pois[route_id]) as PoiData
		if poi == null:
			continue
		for entry: SpawnEntryData in poi.loot:
			found[entry.group if not entry.group.is_empty() else poi.id] = true
	return found


## Islands for run seeds 1 to `count`.
static func islands(count: int = SEEDS) -> Array[GeneratedIsland]:
	var found: Array[GeneratedIsland] = []
	for run_seed: int in range(1, count + 1):
		found.append(island(run_seed))
	return found


## The island's terrain as an IslandGrid-indexed array.
static func terrain_of(built: IslandLayout) -> PackedInt32Array:
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var terrain := grid.filled(DataEnums.Terrain.DEEP)
	for cell: Vector2i in built.terrain.cells:
		terrain[grid.index_of(cell)] = built.terrain.cells[cell]
	return terrain


## An AStarGrid2D over the island's walkable cells, as test_coast_cay_layout.gd builds it.
static func walk_grid(built: IslandLayout) -> AStarGrid2D:
	var astar := AStarGrid2D.new()
	astar.region = Rect2i(Vector2i.ZERO, built.size)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	astar.update()
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			astar.set_point_solid(cell, not IslandLayout.WALKABLE.has(built.terrain.terrain_at(cell)))
	return astar


## Seconds a lone walker needs from `from` to `to` (Euclidean step lengths).
static func seconds(astar: AStarGrid2D, from: Vector2i, to: Vector2i) -> float:
	var path: PackedVector2Array = astar.get_point_path(from, to)
	var total: float = 0.0
	for i: int in range(1, path.size()):
		total += path[i - 1].distance_to(path[i])
	return total / MovementModel.WALK_SPEED


static func by_text(a: StringName, b: StringName) -> bool:
	return String(a) < String(b)


## island-zones: the "collect everything" tour of a lone arrival, in seconds of walking: from the
## first landing cell to the nearest pick-up not yet taken (palms count: their coconuts are
## collected), again and again, then to the raft site. The next stop is chosen by the chamfer walk
## map; each leg is timed on the AStarGrid2D, the measure the other walk tests use.
static func tour_seconds(built: IslandLayout) -> float:
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var walkable: PackedInt32Array = grid.mask_of(terrain_of(built), IslandLayout.WALKABLE)
	var astar: AStarGrid2D = walk_grid(built)
	var left: Array[Vector2i] = []
	for pickup: Dictionary in built.pickups:
		left.append(pickup["cell"])
	left.append_array(built.palms)
	var at: Vector2i = built.landing_cells()[0]
	var total: float = 0.0
	while not left.is_empty():
		var walk: PackedInt32Array = grid.chamfer_walk(walkable, at)
		var best: int = 0
		for k: int in range(1, left.size()):
			var a: int = walk[grid.index_of(left[k])]
			var b: int = walk[grid.index_of(left[best])]
			if a < b or a == b and (left[k].y < left[best].y or left[k].y == left[best].y and left[k].x < left[best].x):
				best = k
		var next: Vector2i = left.pop_at(best)
		total += seconds(astar, at, next)
		at = next
	return total + seconds(astar, at, built.raft_site)


## tuning-pass-1 "Harvest holds": the seconds of holding interact the collect-everything tour of a
## lone arrival adds to its walking, on an island nothing has thinned: every pick-up's harvest hold
## (CraftingTuning.harvest_hold) and one climb (`climb_hold_s`) per coconut on the palms.
static func tour_hold_seconds(built: IslandLayout, climb_hold_s: float = 2.0, tuning: CraftingTuning = null) -> float:
	var holds: CraftingTuning = tuning if tuning != null else (load("res://resources/crafting_tuning.tres") as CraftingTuning)
	var total: float = 0.0
	for pickup: Dictionary in built.pickups:
		total += holds.harvest_hold(pickup.get("group", &""), pickup["item_id"])
	for coconuts: int in built.palm_coconuts:
		total += climb_hold_s * coconuts
	return total
