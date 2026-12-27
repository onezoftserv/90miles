class_name GridTerrain
extends TerrainQuery
## TerrainQuery backed by a dictionary of cells, for tests and the movement playground.

var cells: Dictionary[Vector2i, DataEnums.Terrain] = {}
## Terrain of every cell not in `cells`.
var default_terrain: DataEnums.Terrain = DataEnums.Terrain.BEACH
var current: Vector2 = DEFAULT_CURRENT
## Raised by whoever rewrites cells in place (the tide), so a view of this grid draws it again.
var revision: int = 0
## Cells with a roof over them (a hut, a post, a canopy, the raft's toldo): shade that keeps the rain
## off too, but for `open_shade`.
var shaded: Dictionary[Vector2i, bool] = {}
## bajo-techo: the ground behind a building's roofed cells that its picture stands over, where a person is
## drawn inside the house, the shallows among it that a low tide may dry. It is shade, dry and shelter to
## whoever stands on it while it is no water (`is_indoors`), and nothing else: it takes no shade decal, hides
## no fire's smoke, and nothing is placed or grown by it (`is_roofed`).
var indoors: Dictionary[Vector2i, bool] = {}
## techo-que-tape: cells of `shaded` with nothing over them that keeps the weather off (the beached car's chassis):
## shade to the sun's rules, and neither dry nor shelter (`is_indoors`). For everything that is placed or
## smokes by a roof they stay roofed (`is_roofed`), so nothing on an island moves.
var open_shade: Dictionary[Vector2i, bool] = {}
## la-pala: cells a structure shades from the sun but leaves open to the sky (a dug pit), counted per
## structure. They are shade to the sun's rules and hide a player (`is_shaded`), but they keep no
## rain off and hide no fire's smoke (`is_roofed`), and the structure draws itself, so the terrain
## view leaves them alone.
var structure_shade: Dictionary[Vector2i, int] = {}
## la-marea-baja: land the sea takes back at times (the tide band, and a king tide's ground on a run
## that has one). It is land to every rule while dry, but nothing is built on it.
var tidal: Dictionary[Vector2i, bool] = {}
## lo-mismo-pa-todos: the ground as built when this is a copy with the tide on it (TideKeeper.live),
## null when this is the built ground. What every peer must work out alike, whatever the tide was when it
## arrived, reads this one (the patrol boats' lap).
var built: GridTerrain = null
## la-balsa-de-verdad: the cells of the built ground where something stands for good (a palm, a place, a sign, the
## bench, the chest), for what lies on it (RaftBed, the only one that reads it).
var standing: Dictionary[Vector2i, bool] = {}
## lo-que-el-ciclon-se-lleva: the cells of the built ground that something tall is drawn on or before (CoveredGround),
## for where a build site goes (SitePlacer, the only one that reads it).
var covered: Dictionary[Vector2i, bool] = {}

func set_cell(cell: Vector2i, terrain: DataEnums.Terrain) -> void:
	cells[cell] = terrain


func set_shaded(rect: Rect2i) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			shaded[Vector2i(x, y)] = true


func fill_rect(rect: Rect2i, terrain: DataEnums.Terrain) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			cells[Vector2i(x, y)] = terrain


func terrain_at(cell: Vector2i) -> DataEnums.Terrain:
	return cells.get(cell, default_terrain)


func current_at(_cell: Vector2i) -> Vector2:
	return current


## el-manglar: a mangrove cell is shade too, under its canopy (no direct sun), though not a roof.
func is_shaded(cell: Vector2i) -> bool:
	return is_indoors(cell) or open_shade.has(cell) or structure_shade.has(cell) or terrain_at(cell) == DataEnums.Terrain.MANGROVE


func has_shade() -> bool:
	if not shaded.is_empty() or not structure_shade.is_empty():
		return true
	for cell: Vector2i in cells:
		if is_shaded(cell):
			return true
	return false


func shade_kind() -> Shade:
	if shaded.keys().any(func(cell: Vector2i) -> bool: return not open_shade.has(cell)):
		return Shade.ROOF
	var roots: bool = false
	for cell: Vector2i in cells:
		if under_deck(cells[cell]):
			return Shade.ROOF
		roots = roots or cells[cell] == DataEnums.Terrain.MANGROVE
	if roots:
		return Shade.ROOTS
	# A roof dressed on rock (the bus stop) leaves its cells out of `shaded` (IslandLayout). It is asked after the
	# roots, for the tarp of the mangroves' hideout hangs among them.
	if indoors.keys().any(is_indoors):
		return Shade.ROOF
	if not open_shade.is_empty():
		return Shade.CAR
	return Shade.PIT if has_pit() else Shade.NONE


func has_pit() -> bool:
	return structure_shade.keys().any(func(cell: Vector2i) -> bool: return not TerrainQuery.is_water(terrain_at(cell)))


## bajo-cubierta: a ship's rooms have a roof with no cell of `shaded`: the ship draws herself.
func is_roofed(cell: Vector2i) -> bool:
	return shaded.has(cell) or under_deck(terrain_at(cell))


## The ground as it is now: the sea takes a kiosk's back at high tide and a house's in the surge.
func is_indoors(cell: Vector2i) -> bool:
	if open_shade.has(cell):
		return false
	return is_roofed(cell) or (indoors.has(cell) and not TerrainQuery.is_water(terrain_at(cell)))


## el-ciclon (weather-daynight "Hurricane boss"): under a roof or inside a house, or a cell a pit shades
## whose ground is not water now (the surge takes a pit on the beach and shelters no one in it).
func is_sheltered(cell: Vector2i) -> bool:
	return is_indoors(cell) or (structure_shade.has(cell) and not TerrainQuery.is_water(terrain_at(cell)))


## The roofs, the houses and the dry pits, as the crow flies; the first in reading order of two as near.
func nearest_shelter(from: Vector2i, but_not: Callable = Callable()) -> Vector2i:
	if is_sheltered(from) and not (but_not.is_valid() and but_not.call(from)):
		return from
	var best: Vector2i = NO_CELL
	var best_far: int = 0
	for cells: Dictionary in [shaded, indoors, structure_shade]:
		for cell: Vector2i in cells:
			var far: int = (cell - from).length_squared()
			if not is_sheltered(cell) or (best != NO_CELL and (far > best_far or (far == best_far and (cell.y > best.y or (cell.y == best.y and cell.x > best.x))))):
				continue
			if but_not.is_valid() and but_not.call(cell):
				continue
			best = cell
			best_far = far
	return best


## la-pala: a structure on `cell` starts (`on`) or stops shading it.
func shade_by_structure(cell: Vector2i, on: bool) -> void:
	var count: int = structure_shade.get(cell, 0) + (1 if on else -1)
	if count > 0:
		structure_shade[cell] = count
	else:
		structure_shade.erase(cell)
