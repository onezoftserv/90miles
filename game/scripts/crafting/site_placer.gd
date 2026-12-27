class_name SitePlacer
extends RefCounted
## Where the host puts a build site chosen at a workbench (crafting-inventory "Placing a build
## site", inventory-hud design D8), and the site and structure nodes the session's entity spawner
## builds on every peer from a checked payload. Pure placement: the session supplies the terrain,
## the bench's cell and the spots already taken.

const TILE: float = PlayerBody.TILE_SIZE
## A structure or site this close to a cell's centre takes the cell.
const TAKEN_PX: float = TILE / 2.0
const SITE_SCENE_PATH: String = "res://scenes/structures/build_site.tscn"
const RECIPE_META: StringName = &"recipe_id"
## Nothing built or being built may stand this close to where a ground recipe's structure goes
## (crafting-inventory "Ground craft"): never on the raft's site or beside a raft, a site or a fire.
const GROUND_CLEAR_PX: float = 1.5 * TILE
## Dry ground nothing stands on unless its recipe names it. el-manglar: the roots are wet.
## el-casco-por-dentro: a bulkhead is a wall, and a rotten plate holds no weight.
const NO_FOOTING: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.MANGROVE, DataEnums.Terrain.BULKHEAD, DataEnums.Terrain.ROTTEN_DECK,
]
## The entity spawner's payload kinds built here.
const KIND_SITE: String = "site"
const KIND_STRUCTURE: String = "structure"
## lo-que-el-ciclon-se-lleva: how well what is put on a cell has to be seen: with nothing before it, with nothing of the
## bench before it, or not at all.
enum Shown { CLEAR, PAST_THE_BENCH, ANY }


## Whether the bench places `recipe`'s site: a known build-site recipe whose output is a structure
## (one taught by an NPC, or one only an NPC makes, is not the player's to place).
static func places(recipe: RecipeData) -> bool:
	if recipe == null or recipe.availability != RecipeData.Availability.KNOWN:
		return false
	return recipe.build_site and recipe.output_kind == RecipeData.OutputKind.STRUCTURE


## Whether `recipe` is made on the ground with no bench (crafting-inventory "Ground craft"): a known
## recipe marked for it whose output is a structure and which is not a build site.
static func grounds(recipe: RecipeData) -> bool:
	if recipe == null or recipe.availability != RecipeData.Availability.KNOWN:
		return false
	return recipe.ground_craft and not recipe.build_site and recipe.output_kind == RecipeData.OutputKind.STRUCTURE


## Whether `recipe`'s structure may go on `cell`: ground the recipe allows (any land but the roots
## when it lists none, never water), with nothing of `taken` within GROUND_CLEAR_PX of its centre.
static func ground_fits(cell: Vector2i, recipe: RecipeData, terrain: TerrainQuery, taken: Array[Vector2]) -> bool:
	var ground: DataEnums.Terrain = terrain.terrain_at(cell)
	if TerrainQuery.is_water(ground) or is_tidal(cell, terrain):
		return false
	if recipe.placement_terrain.is_empty() and NO_FOOTING.has(ground):
		return false
	if not recipe.placement_terrain.is_empty() and not recipe.placement_terrain.has(ground):
		return false
	var centre := IslandLayout.cell_center(cell)
	for spot: Vector2 in taken:
		if spot.distance_to(centre) < GROUND_CLEAR_PX:
			return false
	return true


## aqui-no (crafting-inventory "The ground says why not"): why `recipe`'s structure may not go on `cell`, as a
## HudText refusal key, for a cell `ground_fits` refused: water, the tide's sand, a ground it does not take, or
## something else standing too close; `ground_none` where no dry cell of the island takes it (the buoy).
static func ground_refusal(cell: Vector2i, recipe: RecipeData, terrain: TerrainQuery) -> StringName:
	var ground: DataEnums.Terrain = terrain.terrain_at(cell)
	if not _has_ground(recipe, terrain):
		return &"ground_none"
	if TerrainQuery.is_water(ground):
		return &"ground_water"
	if is_tidal(cell, terrain):
		return &"ground_tide"
	if NO_FOOTING.has(ground) if recipe.placement_terrain.is_empty() else not recipe.placement_terrain.has(ground):
		return &"ground_wrong"
	return &"ground_near"


static func _has_ground(recipe: RecipeData, terrain: TerrainQuery) -> bool:
	var grid := terrain as GridTerrain
	if grid == null or grid.cells.is_empty() or recipe.placement_terrain.is_empty() or recipe.placement_terrain.has(grid.default_terrain):
		return true
	return grid.cells.keys().any(func(cell: Vector2i) -> bool: return recipe.placement_terrain.has(grid.cells[cell]) and not grid.tidal.has(cell))


## la-marea-baja: whether the sea takes `cell` back at times (sand the low tide or the king tide
## uncovers): nothing is placed there, so no structure ends up standing in the shallows.
static func is_tidal(cell: Vector2i, terrain: TerrainQuery) -> bool:
	var grid := terrain as GridTerrain
	return grid != null and grid.tidal.has(cell)


## The site (KIND_SITE) or finished structure (KIND_STRUCTURE) a spawn payload asks for, named
## `node_name` at `at`, both already checked by the session; null unless the payload's recipe is
## one the bench places. A built structure is lit on every peer when the payload says so, the host's
## too, so the spawn its synchronizer sends says lit (the host's on_built then gives the morale).
static func from_payload(kind: String, info: Dictionary, node_name: String, at: Vector2, climate: ClimateState) -> Node2D:
	var recipe := payload_recipe(info.get("recipe_id"))
	if recipe == null:
		return null
	if kind == KIND_SITE:
		if not places(recipe):
			return null
		return make_site(recipe, node_name, at, climate)
	return make_structure(recipe, node_name, at, climate, info.get("lit") == true)


## The content's recipe named `id` when the bench places it or it is made on the ground, else null.
static func payload_recipe(id: Variant) -> RecipeData:
	if not id is StringName or not GameState.content.has_entry(&"recipes", id):
		return null
	var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
	return recipe if places(recipe) or grounds(recipe) else null


## The cell under `at`.
static func cell_at(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / TILE), floori(at.y / TILE))


## The free cell nearest `at` among the cell under it and its neighbours: land the recipe allows
## (any land but the roots when it lists none), not `bench_cell`, with nothing of `taken` within
## half a tile of its centre. Empty when there is none; a tie goes to the first in reading order.
## a-la-primera: a cell the bench's own picture hides (`hidden_by`) is the last choice, after the ones a step
## farther: a fire laid there burned, and called the patrol, with nothing to see. lo-que-el-ciclon-se-lleva: so is one that
## anything else hides (`is_covered`), before those the bench does.
static func free_cell(at: Vector2, bench_cell: Vector2i, recipe: RecipeData, terrain: TerrainQuery, taken: Array[Vector2]) -> Array[Vector2i]:
	for sight: Shown in [Shown.CLEAR, Shown.PAST_THE_BENCH]:
		for reach: int in [1, 2]:
			var seen := _nearest(at, reach, bench_cell, recipe, terrain, taken, sight)
			if not seen.is_empty():
				return seen
	return _nearest(at, 1, bench_cell, recipe, terrain, taken, Shown.ANY)


## a-la-primera: whether what stands on `cell` is behind the bench on `bench_cell`: the table is drawn wider
## than its cell and a tile and more tall.
static func hidden_by(bench_cell: Vector2i, cell: Vector2i) -> bool:
	var off: Vector2i = cell - bench_cell
	return absi(off.x) <= 1 and (off.y == 0 or off.y == -1)


## lo-que-el-ciclon-se-lleva: whether something other than the bench is drawn on `cell` or before it: what the island stands
## there (CoveredGround), and what was built right before it, or right behind it, where this would hide that.
static func is_covered(cell: Vector2i, terrain: TerrainQuery, taken: Array[Vector2]) -> bool:
	var ground := RaftBed.built(terrain) as GridTerrain
	if ground != null and ground.covered.has(cell):
		return true
	var centre := IslandLayout.cell_center(cell)
	return taken.any(func(spot: Vector2) -> bool: return absf(spot.x - centre.x) < TILE and absf(spot.y - centre.y) < 1.5 * TILE)


static func _nearest(at: Vector2, reach: int, bench_cell: Vector2i, recipe: RecipeData, terrain: TerrainQuery, taken: Array[Vector2], sight: Shown) -> Array[Vector2i]:
	var here := cell_at(at)
	var best: Array[Vector2i] = []
	var best_distance: float = INF
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell := here + Vector2i(dx, dy)
			if sight != Shown.ANY and hidden_by(bench_cell, cell):
				continue
			if not _fits(cell, bench_cell, recipe, terrain, taken):
				continue
			if sight == Shown.CLEAR and is_covered(cell, terrain, taken):
				continue
			var distance: float = at.distance_squared_to(IslandLayout.cell_center(cell))
			if distance < best_distance:
				best_distance = distance
				best = [cell]
	return best


static func _fits(cell: Vector2i, bench_cell: Vector2i, recipe: RecipeData, terrain: TerrainQuery, taken: Array[Vector2]) -> bool:
	if cell == bench_cell or is_tidal(cell, terrain):
		return false
	var ground: DataEnums.Terrain = terrain.terrain_at(cell)
	var allowed: bool = recipe.placement_terrain.has(ground)
	if recipe.placement_terrain.is_empty():
		allowed = not TerrainQuery.is_water(ground) and not NO_FOOTING.has(ground)
	if not allowed:
		return false
	var centre := IslandLayout.cell_center(cell)
	for spot: Vector2 in taken:
		if spot.distance_to(centre) < TAKEN_PX:
			return false
	return true


## An empty site of `recipe` named `site_name` at `at`, synced with the host and spawned (its
## completion goes through the session).
static func make_site(recipe: RecipeData, site_name: String, at: Vector2, climate: ClimateState) -> BuildSite:
	var site := (load(SITE_SCENE_PATH) as PackedScene).instantiate() as BuildSite
	site.name = site_name
	site.recipe = recipe
	site.position = at
	site.climate = climate
	site.synced = true
	site.spawned = true
	return site


## The finished structure of `recipe` named `structure_name` at `at`, a member of the finished
## structures by its recipe id, with its synchronizer when it has one (`attach_sync`: a fire's
## `lit`, a rain catcher's `cups`). `lit` makes a fire lit before it enters the tree. Null when the
## recipe has no structure scene.
static func make_structure(recipe: RecipeData, structure_name: String, at: Vector2, climate: ClimateState, lit: bool) -> Node2D:
	var path: String = BuildSite.STRUCTURE_PATH % recipe.id
	var scene: PackedScene = load(path) as PackedScene if ResourceLoader.exists(path) else null
	var made: Node2D = scene.instantiate() as Node2D if scene != null else null
	if made == null:
		return null
	made.name = structure_name
	made.position = at
	made.set(&"climate", climate)
	made.set_meta(RECIPE_META, recipe.id)
	made.add_to_group(PlayerBody.STRUCTURE_GROUP)
	if lit:
		made.set(&"lit", true)
	if made.has_method(&"attach_sync"):
		made.call(&"attach_sync")
	return made


## A synchronizer named `sync_name` that sends `properties` (paths from its parent, ".:cups") from
## the host to every client, with the spawn and reliably on each change (structure-state-sync design
## D3). The host is its authority, so a client's own change to its copy is never sent.
static func state_sync(sync_name: StringName, properties: PackedStringArray) -> MultiplayerSynchronizer:
	var config := SceneReplicationConfig.new()
	for property: String in properties:
		var path := NodePath(property)
		config.add_property(path)
		config.property_set_spawn(path, true)
		config.property_set_replication_mode(path, SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	var sync := MultiplayerSynchronizer.new()
	sync.name = sync_name
	sync.replication_config = config
	return sync
