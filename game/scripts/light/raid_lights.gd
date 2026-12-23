class_name RaidLights
extends RefCounted
## la-chismosa: how the night raid reads lamp light (island-threats "Raid counters" as modified).
## A lit lamp, torch or raft lamp keeps the raid's crabs out of its `crab_radius_tiles` the way a
## lit fire keeps them out of its light, when the raid's data says so
## (ThreatTuning.lights_hold_raiders). lo-armado-cumple: and the beach's own crab (NightThief, by its
## `fears_lamps`). Pure reads for NightRaid, NightThief and CreatureWorld, host only.


## The lights that hold raiders back in `world`: none when the raid's data ignores lamps.
static func holding(world: CreatureWorld) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	if world == null or world.threat == null or not world.threat.lights_hold_raiders:
		return found
	for spot: LightSpot in LightSpot.all(world.pickups):
		if spot.crab_radius_tiles > 0.0:
			found.append(spot)
	return found


## A light whose crab radius covers `position` (px), or null.
static func covering(world: CreatureWorld, position: Vector2) -> Node2D:
	for spot: LightSpot in holding(world):
		if spot.global_position.distance_to(position) < spot.crab_radius_tiles * LightSpot.TILE:
			return spot
	return null


## Whether a step from `from` to `to` (px) takes a raider into a lamp's radius, or deeper into one
## it already stands in (out of it is always allowed), as with a fire.
static func blocks(world: CreatureWorld, from: Vector2, to: Vector2) -> bool:
	for spot: LightSpot in holding(world):
		var next: float = spot.global_position.distance_to(to)
		if next < spot.crab_radius_tiles * LightSpot.TILE and next <= spot.global_position.distance_to(from):
			return true
	return false


## Whether `position` (px) lies within a lamp's radius plus `margin_px`: food there is out of reach.
static func near(world: CreatureWorld, position: Vector2, margin_px: float) -> bool:
	for spot: LightSpot in holding(world):
		if spot.global_position.distance_to(position) < spot.crab_radius_tiles * LightSpot.TILE + margin_px:
			return true
	return false
