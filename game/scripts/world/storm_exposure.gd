class_name StormExposure
extends RefCounted
## el-ciclon D5-D7: what the weather does to one player out in it, pure and static. The host reads it
## for every body and a client for its own predicted player, from the same inputs every peer has: the
## climate WorldSky writes from the synced weather, the layout's roofs and the pits the spawner shows.
## A body is out in it when it stands on the island (PlayerBody.storm_out_in_it: not down, a captive,
## taken, gone or at sea); it is exposed when it is out in it and its cell shelters nobody (a roofed
## cell, or a pit whose ground the sea has not reached: GridTerrain.is_sheltered). Only the hurricane
## sets a push or a harm; every other weather reads zero.


## Whether a body on `cell` that is `out_in_it` is exposed to the weather.
static func exposed(terrain: TerrainQuery, cell: Vector2i, out_in_it: bool) -> bool:
	return out_in_it and (terrain == null or not terrain.is_sheltered(cell))


## The wind's push on that body, in tiles a second (added to its own step: a walk of 4 into a push of
## 1 makes 3, with it 5, standing 1). Not scaled by the body's speed: the wind does not tire.
static func push(climate: ClimateState, terrain: TerrainQuery, cell: Vector2i, out_in_it: bool) -> Vector2:
	if climate == null or climate.wind_push.is_zero_approx():
		return Vector2.ZERO
	return climate.wind_push if exposed(terrain, cell, out_in_it) else Vector2.ZERO


## The health a second the weather takes from that body.
static func harm_per_s(climate: ClimateState, terrain: TerrainQuery, cell: Vector2i, out_in_it: bool) -> float:
	if climate == null or climate.exposed_damage_per_s <= 0.0:
		return 0.0
	return climate.exposed_damage_per_s if exposed(terrain, cell, out_in_it) else 0.0
