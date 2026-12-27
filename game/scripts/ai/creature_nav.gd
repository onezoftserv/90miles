class_name CreatureNav
extends RefCounted
## The two navigation grids of an island (creatures-ai "Creature navigation"): `land` (beach 1,
## dune 1.5, mangrove 3, shallows 2, deep water and a ship's bulkheads solid) and `water(margin)` (deep, shallow and
## brackish water only, cells closer to land than `margin` tiles solid). Cells are 16 px.

const TILE: float = 16.0
const FAR: int = 99
const STEPS_8: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]
const STEPS_4: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const LAND_COSTS: Dictionary[DataEnums.Terrain, float] = {
	DataEnums.Terrain.DUNE: 1.5,
	DataEnums.Terrain.MANGROVE: 3.0,
	DataEnums.Terrain.SHALLOWS: 2.0,
}

var land: AStarGrid2D = AStarGrid2D.new()
var size: Vector2i = Vector2i.ZERO

var _terrain: GridTerrain
var _dry: AStarGrid2D = null
# cada-cual-en-su-cubierta: the land grid less some kinds of ground, by the kinds' bits (1 << kind).
var _shunning: Dictionary[int, AStarGrid2D] = {}
var _distance: Dictionary[Vector2i, int] = {}
var _water: Dictionary[int, AStarGrid2D] = {}
# mareas: the cells the tide has changed, and what each is now. Everything else reads `_terrain`.
var _tide: Dictionary[Vector2i, DataEnums.Terrain] = {}
# la-desembocadura: per water grid (by margin), the body of water each cell belongs to (y * size.x +
# x; -1 for a solid cell), built on first ask and dropped whenever the tide changes a cell.
var _bodies: Dictionary[int, PackedInt32Array] = {}
# el-hoyo-azul: TerrainQuery.open_sea of the island as drawn, measured on first ask.
var _sea: PackedByteArray = PackedByteArray()


static func build(terrain: GridTerrain, grid_size: Vector2i) -> CreatureNav:
	var nav := CreatureNav.new()
	nav._terrain = terrain
	nav.size = grid_size
	nav._build_land()
	nav._measure_land_distance()
	return nav


## The cell a pixel position is in.
static func cell_of(position: Vector2) -> Vector2i:
	return Vector2i(floori(position.x / TILE), floori(position.y / TILE))


## The pixel position of the middle of `cell`.
static func center_of(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


## Whether `cell` is on `grid` and walkable.
static func is_open(grid: AStarGrid2D, cell: Vector2i) -> bool:
	return grid.region.has_point(cell) and not grid.is_point_solid(cell)


## The cell of `grid` one can walk on nearest to `from`, at most `reach` tiles off, or NO_CELL.
static func nearest_open(grid: AStarGrid2D, from: Vector2i, reach: int) -> Vector2i:
	var best: Vector2i = TerrainQuery.NO_CELL
	var best_sq: int = 0
	for y: int in range(-reach, reach + 1):
		for x: int in range(-reach, reach + 1):
			var off := Vector2i(x, y)
			if (best == TerrainQuery.NO_CELL or off.length_squared() < best_sq) and is_open(grid, from + off):
				best = from + off
				best_sq = off.length_squared()
	return best


## Chebyshev distance in tiles from `cell` to the nearest land cell (0 on land, FAR when none).
func land_distance(cell: Vector2i) -> int:
	return _distance.get(cell, FAR)


## el-hoyo-azul (creatures-ai "Open-sea creatures keep to the open sea"): whether `cell` is water
## joined to the grid's edge on the island as drawn (TerrainQuery.open_sea). A blue hole's water is not.
func open_sea(cell: Vector2i) -> bool:
	if _sea.is_empty():
		_sea = TerrainQuery.open_sea(_terrain, size)
	if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return false
	return _sea[cell.y * size.x + cell.x] == 1


## mareas (creatures-ai "Navigation follows the tide"): the tide made `cell` a cell of `kind`. The
## land grid, the dry grid and every water grid built so far follow at once, and those built later
## read it too. The distance to land stays as the island was generated (the tide band is the
## shore's first cells, so a margin still means the same water).
func set_tide_cell(cell: Vector2i, kind: DataEnums.Terrain) -> void:
	if not Rect2i(Vector2i.ZERO, size).has_point(cell):
		return
	_tide[cell] = kind
	land.set_point_solid(cell, not _land_open(kind))
	land.set_point_weight_scale(cell, LAND_COSTS.get(kind, 1.0))
	if _dry != null:
		_dry.set_point_solid(cell, not _land_open(kind) or TerrainQuery.is_water(kind))
		_dry.set_point_weight_scale(cell, LAND_COSTS.get(kind, 1.0))
	for bits: int in _shunning:
		_shunning[bits].set_point_solid(cell, not _land_open(kind) or bits & (1 << kind) != 0)
		_shunning[bits].set_point_weight_scale(cell, LAND_COSTS.get(kind, 1.0))
	for margin: int in _water:
		_water[margin].set_point_solid(cell, not _water_open(cell, kind, margin))
	_bodies.clear()


## What `cell` is now: what the tide made it, else the island's terrain.
func kind_at(cell: Vector2i) -> DataEnums.Terrain:
	return _tide.get(cell, _terrain.terrain_at(cell))


# What a creature on foot can stand on: anything but deep water and (el-casco-por-dentro) a bulkhead.
static func _land_open(kind: DataEnums.Terrain) -> bool:
	return kind != DataEnums.Terrain.DEEP and not TerrainQuery.blocks(kind)


# la-desembocadura: brackish water (a river, a lagoon) is water as deep and shallow water are.
func _water_open(cell: Vector2i, kind: DataEnums.Terrain, margin: int) -> bool:
	return TerrainQuery.is_water(kind) and land_distance(cell) >= margin


## The water grid for creatures that keep `margin` tiles off the shore (cached per margin).
func water(margin: int) -> AStarGrid2D:
	if _water.has(margin):
		return _water[margin]
	var grid := _new_grid()
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			grid.set_point_solid(cell, not _water_open(cell, kind_at(cell), margin))
	_water[margin] = grid
	return grid


## la-desembocadura: whether one body of water of the `margin` water grid joins `from` to `to` (both
## open): a creature that keeps that margin can swim from one to the other. A flood fill of the grid
## answers every ask until the tide changes a cell, so a cell it cannot reach (a pond, the sea
## across a bank) costs no failed path search.
func joined(margin: int, from: Vector2i, to: Vector2i) -> bool:
	var grid := water(margin)
	if not is_open(grid, from) or not is_open(grid, to):
		return false
	if from == to:
		return true
	var bodies := _bodies_of(margin)
	return bodies[from.y * size.x + from.x] == bodies[to.y * size.x + to.x]


func _bodies_of(margin: int) -> PackedInt32Array:
	if _bodies.has(margin):
		return _bodies[margin]
	var grid := water(margin)
	var bodies := PackedInt32Array()
	bodies.resize(size.x * size.y)
	bodies.fill(-1)
	var count: int = 0
	var queue: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			var start := Vector2i(x, y)
			if bodies[y * size.x + x] >= 0 or grid.is_point_solid(start):
				continue
			bodies[y * size.x + x] = count
			queue.clear()
			queue.append(start)
			var head: int = 0
			while head < queue.size():
				var cell: Vector2i = queue[head]
				head += 1
				for step: Vector2i in STEPS_4:
					var next := cell + step
					if not grid.region.has_point(next) or bodies[next.y * size.x + next.x] >= 0 or grid.is_point_solid(next):
						continue
					bodies[next.y * size.x + next.x] = count
					queue.append(next)
			count += 1
	_bodies[margin] = bodies
	return bodies


## The land grid without any water (island-threats: raid crabs never enter the shallows), built on
## first use.
func dry() -> AStarGrid2D:
	if _dry == null:
		_dry = _new_grid()
		for y: int in size.y:
			for x: int in size.x:
				var cell := Vector2i(x, y)
				var kind := kind_at(cell)
				_dry.set_point_solid(cell, not _land_open(kind) or TerrainQuery.is_water(kind))
				_dry.set_point_weight_scale(cell, LAND_COSTS.get(kind, 1.0))
	return _dry


## cada-cual-en-su-cubierta: the land grid without any cell of `kinds` (a land crab never climbs a ship's
## plates), built on first use; the land grid itself when there are none.
func land_without(kinds: Array[DataEnums.Terrain]) -> AStarGrid2D:
	if kinds.is_empty():
		return land
	var bits: int = 0
	for kind: DataEnums.Terrain in kinds:
		bits |= 1 << kind
	if not _shunning.has(bits):
		var grid := _new_grid()
		for y: int in size.y:
			for x: int in size.x:
				var cell := Vector2i(x, y)
				var kind := kind_at(cell)
				grid.set_point_solid(cell, not _land_open(kind) or kinds.has(kind))
				grid.set_point_weight_scale(cell, LAND_COSTS.get(kind, 1.0))
		_shunning[bits] = grid
	return _shunning[bits]


## Every 4-connected group of at least `min_cells` beach cells, as arrays of cells.
func beach_groups(min_cells: int = 8) -> Array[PackedVector2Array]:
	var groups: Array[PackedVector2Array] = []
	var seen: Dictionary[Vector2i, bool] = {}
	var bounds := Rect2i(Vector2i.ZERO, size)
	for y: int in size.y:
		for x: int in size.x:
			var start := Vector2i(x, y)
			if seen.has(start) or _terrain.terrain_at(start) != DataEnums.Terrain.BEACH:
				continue
			var group := PackedVector2Array()
			var queue: Array[Vector2i] = [start]
			seen[start] = true
			while not queue.is_empty():
				var cell: Vector2i = queue.pop_back()
				group.append(Vector2(cell))
				for step: Vector2i in STEPS_4:
					var next := cell + step
					if seen.has(next) or not bounds.has_point(next) or _terrain.terrain_at(next) != DataEnums.Terrain.BEACH:
						continue
					seen[next] = true
					queue.append(next)
			if group.size() >= min_cells:
				groups.append(group)
	return groups


func _new_grid() -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(Vector2i.ZERO, size)
	grid.cell_size = Vector2.ONE
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	return grid


func _build_land() -> void:
	land = _new_grid()
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			var kind := _terrain.terrain_at(cell)
			land.set_point_solid(cell, not _land_open(kind))
			land.set_point_weight_scale(cell, LAND_COSTS.get(kind, 1.0))


func _measure_land_distance() -> void:
	var queue: Array[Vector2i] = []
	var bounds := Rect2i(Vector2i.ZERO, size)
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if not TerrainQuery.is_water(_terrain.terrain_at(cell)):
				_distance[cell] = 0
				queue.append(cell)
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in STEPS_8:
			var next := cell + step
			if _distance.has(next) or not bounds.has_point(next):
				continue
			_distance[next] = _distance[cell] + 1
			queue.append(next)
