class_name LightSight
extends RefCounted
## la-chismosa: the light term of the patrol's sight (guardacostas-stealth "Seen by your own
## light"). A player standing in a lit lamp's pool in the dark is made out, without the beam, by a
## patrol boat in sight within the lamp's `seen_tiles` times the patrol's `light_sight_factor`, and
## by a soldier ashore within `seen_tiles` times `soldier_light_sight_factor`, from any side: a
## glow in the dark needs no cone. It counts as being lit for the spot meter; hiding still drains
## it, but a player with a lit light in hand is never hidden. Fog (SIGHT disabled) blinds it, and
## it applies only in the phases the patrol's searchlight is on (the dark). Pure.

const TILE: float = 16.0
const NO_REACH: float = -1.0


## Tiles from which a source with `factor` makes out a player in a light of `seen_tiles`, or NO_REACH.
static func reach_tiles(patrol: PatrolData, factor: float, seen_tiles: float, phase: DataEnums.DayPhase, disabled_senses: Array[DataEnums.Sense]) -> float:
	if patrol == null or factor <= 0.0 or seen_tiles <= 0.0:
		return NO_REACH
	if disabled_senses.has(DataEnums.Sense.SIGHT) or not patrol.searchlight_phases.has(phase):
		return NO_REACH
	return seen_tiles * factor


## Whether a boat at `eye_px` makes out a player at `point_px` standing in a light of `seen_tiles`.
static func boat_sees(patrol: PatrolData, eye_px: Vector2, point_px: Vector2, seen_tiles: float, phase: DataEnums.DayPhase, disabled_senses: Array[DataEnums.Sense]) -> bool:
	var reach: float = reach_tiles(patrol, patrol.light_sight_factor if patrol != null else 0.0, seen_tiles, phase, disabled_senses)
	return reach != NO_REACH and eye_px.distance_to(point_px) <= reach * TILE


## The same for a soldier ashore.
static func soldier_sees(patrol: PatrolData, eye_px: Vector2, point_px: Vector2, seen_tiles: float, phase: DataEnums.DayPhase, disabled_senses: Array[DataEnums.Sense]) -> bool:
	var reach: float = reach_tiles(patrol, patrol.soldier_light_sight_factor if patrol != null else 0.0, seen_tiles, phase, disabled_senses)
	return reach != NO_REACH and eye_px.distance_to(point_px) <= reach * TILE
