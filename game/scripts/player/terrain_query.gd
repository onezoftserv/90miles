class_name TerrainQuery
extends RefCounted
## What the player body asks about the ground under it. GridTerrain implements it from a
## dictionary; island-generation will add a TileMapLayer-backed one. This base class is a
## featureless beach.

## cinco-dias-despues: what gives an island its shade, for the words that send somebody to it: a roof somewhere
## (a ship's deck too), only the mangroves' roots, only the beached car's side, only a pit somebody dug, or nothing.
enum Shade { ROOF, ROOTS, CAR, PIT, NONE }

## No cell at all.
const NO_CELL: Vector2i = Vector2i(-1, -1)

## Water current in tiles/s when the island does not say otherwise: the trade wind, east.
const DEFAULT_CURRENT: Vector2 = Vector2(1.0, 0.0)


func terrain_at(_cell: Vector2i) -> DataEnums.Terrain:
	return DataEnums.Terrain.BEACH


## Current in tiles/s at `_cell`.
func current_at(_cell: Vector2i) -> Vector2:
	return DEFAULT_CURRENT


## True under a roof, a tarp, a palm canopy or a ship's deck: no direct sun (survival-meters). A dug
## pit is shade too (la-pala).
func is_shaded(_cell: Vector2i) -> bool:
	return false


## al-agua: whether any cell of the island gives shade (`is_shaded`).
func has_shade() -> bool:
	return false


## What gives this island its shade; the roof first, wherever there is one.
func shade_kind() -> Shade:
	return Shade.ROOF if has_shade() else Shade.NONE


## Whether somebody has a pit dug on the island that the sea has not taken.
func has_pit() -> bool:
	return false


## True under a roof, a tarp or a canopy; the shade of a pit open to the sky is not a roof (la-pala). Whether it
## keeps the rain and the wind off is `is_indoors` and `is_sheltered` (a car's bare chassis does not).
func is_roofed(_cell: Vector2i) -> bool:
	return false


## bajo-techo: true where a player is seen under a roof: a roofed cell, or the ground behind it that the
## building's picture stands over, where they are drawn inside, while the sea is not on it. No sun and no
## rain reach them there.
func is_indoors(_cell: Vector2i) -> bool:
	return false


## el-ciclon: true where the hurricane cannot reach a player: under a roof, or down in a dug pit
## whose ground the sea has not taken.
func is_sheltered(_cell: Vector2i) -> bool:
	return false


## lo-que-hace-el-jefe: the nearest cell to `from` that shelters from the hurricane (`from` itself when it
## does), or NO_CELL when nothing on the island does. techo-que-tape: none that `but_not` (a cell) says yes to.
func nearest_shelter(_from: Vector2i, _but_not: Callable = Callable()) -> Vector2i:
	return NO_CELL


static func is_water(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.DEEP or terrain == DataEnums.Terrain.SHALLOWS or terrain == DataEnums.Terrain.BRACKISH


## donde-da-pie: whether a person stands on the bottom in this water: the shallows.
static func stands_in(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.SHALLOWS


## el-casco-por-dentro: whether `terrain` stops a step: a bulkhead, and nothing else.
static func blocks(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.BULKHEAD


## bajo-cubierta: whether `terrain` is the floor of a ship's rooms, sound or rotten: there is a deck
## overhead, which keeps the sun and the rain off. A steel deck open to the sky (the buoy's) is not.
static func under_deck(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.WRECK_INTERIOR or terrain == DataEnums.Terrain.ROTTEN_DECK


## el-hoyo-azul (creatures-ai "Open-sea creatures keep to the open sea"): 1 for each cell (y * size.x
## + x) of `terrain`'s `size` grid that is water joined to the grid's edge through water, 4 ways: the
## sea round the island and every inlet, channel and river open to it. The tide also runs through
## mangrove roots, so water behind them (the maze's ponds and channels) is the sea's too. Water shut in
## by dry land (a blue hole inside its rim, a pool in the scrub) is 0, and so is every land cell.
static func open_sea(terrain: TerrainQuery, size: Vector2i) -> PackedByteArray:
	var sea := PackedByteArray()
	sea.resize(maxi(size.x * size.y, 0))
	sea.fill(0)
	var reached := PackedByteArray()
	reached.resize(sea.size())
	reached.fill(0)
	var queue: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			var kind: DataEnums.Terrain = terrain.terrain_at(Vector2i(x, y))
			if (x == 0 or y == 0 or x == size.x - 1 or y == size.y - 1) and _tide_reaches(kind):
				reached[y * size.x + x] = 1
				sea[y * size.x + x] = 1 if is_water(kind) else 0
				queue.append(Vector2i(x, y))
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if next.x < 0 or next.y < 0 or next.x >= size.x or next.y >= size.y or reached[next.y * size.x + next.x] == 1:
				continue
			var kind: DataEnums.Terrain = terrain.terrain_at(next)
			if _tide_reaches(kind):
				reached[next.y * size.x + next.x] = 1
				sea[next.y * size.x + next.x] = 1 if is_water(kind) else 0
				queue.append(next)
	return sea


# el-hoyo-azul: what the sea's flood in `open_sea` runs through: water, and mangrove roots.
static func _tide_reaches(kind: DataEnums.Terrain) -> bool:
	return is_water(kind) or kind == DataEnums.Terrain.MANGROVE


## Brush hides a crouching player.
static func is_brush(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.SCRUB or terrain == DataEnums.Terrain.MANGROVE
