class_name LifeGround
extends RefCounted
## la-tierra-viva: where the small life of an island can be, read once from the ground as it was drawn and
## what grows on it: the open shallows, the flowers, the edges of the sweet water and the pools, and the
## thicket. Pure: the same island gives the same cells on every peer. Drawing only: it writes nothing.

const TILE: float = 16.0
## The growth pieces with flowers (growth_tiles.tres: source, piece): the white flowers and the pink bush.
const FLOWERS: Array[Vector2i] = [Vector2i(2, 7), Vector2i(1, 2)]
## With fewer flowers than this the green ones do too: the other bushes and the low plants.
const FEW_FLOWERS: int = 16
const GREENS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 3), Vector2i(2, 5), Vector2i(2, 6), Vector2i(2, 8), Vector2i(2, 11)]
const WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.DEEP, DataEnums.Terrain.REEF_FLAT]
## The mangrove's black water in the terrain's tiles: its sheet, and the column of a cell all under it.
const BLACK_SOURCE: int = 8
const BLACK_WHOLE: int = 15
## The trees' source in growth_tiles.tres.
const TREES: int = 0
## The mangrove's roots and spikes in it, that the high water finds standing.
const LOW: int = 2
const ROOTS: Array[int] = [0, 1, 2, 4]

## Shallows with water on every side.
var shallows: Array[Vector2i] = []
var flowers: Array[Vector2i] = []
## Sweet water and tide pools.
var pools: Array[Vector2i] = []
## Where cocuyos come out: beside what grows.
var thicket: Array[Vector2i] = []
var tide_pools: Array[Vector2i] = []
var black_water: Array[Vector2i] = []
var trees: Array[Vector2i] = []
var roots: Array[Vector2i] = []
var decor: Array[Dictionary] = []
## What the blocks are picked by.
var key: int = 0

var _open: Dictionary[Vector2i, bool] = {}


static func of(built: IslandLayout, paint: TerrainPaint) -> LifeGround:
	var ground := LifeGround.new()
	var growth: Dictionary[Vector2i, Vector3i] = paint.growth
	ground.key = hash(["small life", String(paint.art_key)])
	ground.decor = built.decor
	var grid: GridTerrain = built.terrain
	var taken: Dictionary[Vector2i, bool] = {}
	for entry: Dictionary in built.decor:
		taken[entry["cell"]] = true
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			match grid.terrain_at(cell):
				DataEnums.Terrain.SHALLOWS:
					if not taken.has(cell) and _open_water(grid, cell):
						ground.shallows.append(cell)
						ground._open[cell] = true
				DataEnums.Terrain.BRACKISH:
					ground.pools.append(cell)
	ground.tide_pools = built.tide_pools
	ground.pools.append_array(built.tide_pools)
	var plain: Dictionary = paint.tiles.get(TerrainArt.PLAIN, {})
	for cell: Vector2i in plain:
		var tile: Vector3i = plain[cell]
		if tile.x == BLACK_SOURCE and tile.y == BLACK_WHOLE:
			ground.black_water.append(cell)
	for cell: Vector2i in growth:
		if growth[cell].x == TREES and growth[cell].z == 1:
			ground.trees.append(cell)
		elif growth[cell].x == LOW and ROOTS.has(growth[cell].y):
			ground.roots.append(cell)
	var plants: Array[Vector2i] = []
	for cell: Vector2i in growth:
		var piece: Vector3i = growth[cell]
		if FLOWERS.has(Vector2i(piece.x, piece.y)):
			ground.flowers.append(cell)
		elif GREENS.has(Vector2i(piece.x, piece.y)):
			plants.append(cell)
	if ground.flowers.size() < FEW_FLOWERS:
		ground.flowers.append_array(plants)
	ground.thicket.assign(growth.keys())
	ground.thicket.append_array(built.palms)
	return ground


func is_shallow(cell: Vector2i) -> bool:
	return _open.has(cell)


## At most one of `cells` in each block of `block` tiles, in `share` of the blocks, picked by hash (`salt`
## tells one kind of life from another).
func scatter(cells: Array[Vector2i], block: int, share: float, salt: int) -> Array[Vector2i]:
	var best: Dictionary[Vector2i, Vector2i] = {}
	var least: Dictionary[Vector2i, int] = {}
	for cell: Vector2i in cells:
		var at := Vector2i(floori(float(cell.x) / float(block)), floori(float(cell.y) / float(block)))
		var roll: int = TerrainArt.mix32(key ^ (cell.x * 73856093) ^ (cell.y * 19349663) ^ salt)
		if not least.has(at) or roll < least[at]:
			least[at] = roll
			best[at] = cell
	var found: Array[Vector2i] = []
	for at: Vector2i in best:
		if float(posmod(TerrainArt.mix32(key ^ (at.x * 83492791) ^ (at.y * 41729693) ^ salt), 1000)) < share * 1000.0:
			found.append(best[at])
	return found


static func centre(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


static func _open_water(grid: GridTerrain, cell: Vector2i) -> bool:
	for step: Vector2i in IslandLayout.STEPS:
		if not WATER.has(grid.terrain_at(cell + step)):
			return false
	return true
