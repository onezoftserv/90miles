class_name DecoyRules
extends RefCounted
## bengala: which burning decoy a patrol boat in sight goes to look at. A boat falls for a flare
## within its `decoy_sight_tiles` (PatrolData; 0: never), unless the weather disables sight, and for
## each flare once. Pure rules over plain values; the boat's brain remembers which it has seen.

const TILE: float = 16.0


## Whether a boat at `boat_px` with `patrol`'s numbers sees a decoy at `decoy_px`.
static func sees(patrol: PatrolData, boat_px: Vector2, decoy_px: Vector2, disabled_senses: Array[DataEnums.Sense]) -> bool:
	if patrol == null or patrol.decoy_sight_tiles <= 0.0 or disabled_senses.has(DataEnums.Sense.SIGHT):
		return false
	return boat_px.distance_to(decoy_px) <= patrol.decoy_sight_tiles * TILE


## The nearest burning decoy among `spots` the boat sees and has not yet gone for (`seen`, by
## instance id), or null.
static func pick(spots: Array[LightSpot], patrol: PatrolData, boat_px: Vector2, disabled_senses: Array[DataEnums.Sense], seen: Dictionary[int, bool]) -> LightSpot:
	var best: LightSpot = null
	for spot: LightSpot in spots:
		if not spot.decoy or seen.has(spot.get_instance_id()) or not sees(patrol, boat_px, spot.global_position, disabled_senses):
			continue
		if best == null or boat_px.distance_to(spot.global_position) < boat_px.distance_to(best.global_position):
			best = spot
	return best


## Whether a decoy this boat went for (`seen`) still burns among `spots`: while one does, the boat
## looks at it and spots nobody.
static func holds(spots: Array[LightSpot], seen: Dictionary[int, bool]) -> bool:
	for spot: LightSpot in spots:
		if spot.decoy and seen.has(spot.get_instance_id()):
			return true
	return false
