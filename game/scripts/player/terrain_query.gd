class_name TerrainQuery
extends RefCounted
## What the player body asks about the ground under it. GridTerrain implements it from a
## dictionary; island-generation will add a TileMapLayer-backed one. This base class is a
## featureless beach.

## Water current in tiles/s when the island does not say otherwise: the trade wind, east.
const DEFAULT_CURRENT: Vector2 = Vector2(1.0, 0.0)


func terrain_at(_cell: Vector2i) -> DataEnums.Terrain:
	return DataEnums.Terrain.BEACH


## Current in tiles/s at `_cell`.
func current_at(_cell: Vector2i) -> Vector2:
	return DEFAULT_CURRENT


## True under a roof, a tarp or a palm canopy: no direct sun (survival-meters). A dug pit is shade
## too (la-pala).
func is_shaded(_cell: Vector2i) -> bool:
	return false


## True under a roof, a tarp or a canopy, which keep the rain off as well as the sun; the shade of a
## pit open to the sky is not a roof (la-pala).
func is_roofed(_cell: Vector2i) -> bool:
	return false


## el-ciclon: true where the hurricane cannot reach a player: under a roof, or down in a dug pit
## whose ground the sea has not taken.
func is_sheltered(_cell: Vector2i) -> bool:
	return false


static func is_water(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.DEEP or terrain == DataEnums.Terrain.SHALLOWS or terrain == DataEnums.Terrain.BRACKISH


## Brush hides a crouching player.
static func is_brush(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.SCRUB or terrain == DataEnums.Terrain.MANGROVE
