class_name StepNoise
extends RefCounted
## patrol-sounds "Pisadas": how far the local player's own movement carries to the island's patrol,
## and how loud that is, read from the patrol's own rule and numbers so the cue can never drift from
## what the boat does. Pure; reads PatrolData and writes nothing.
## - The reach is PatrolTriggers.movement_reach_tiles, the function the boat's water rule judges by:
##   the boat's `water_spot_radius_tiles` while swimming or floating, nothing for a dive, for any
##   move on land or with SIGHT disabled. With several boats, the longest reach.
## - The loudness (0 to 1) is that reach over the same boat's `noise_alert_min_radius_tiles`, the
##   radius at which the boat answers a noise: a movement that carries that far is at full level.

## One movement as the patrol takes it.
class Heard extends RefCounted:
	## Tiles it carries; 0 when no patrol picks it up.
	var reach_tiles: float = 0.0
	## 0 (nobody hears it) to 1 (as far as a noise the patrol answers).
	var loudness: float = 0.0


## `movement` as the boats of `patrols` take it under a weather with `disabled_senses`.
static func heard(movement: MovementStep.Move, patrols: Array[PatrolData], disabled_senses: Array[DataEnums.Sense]) -> Heard:
	var result := Heard.new()
	for patrol: PatrolData in patrols:
		if patrol == null:
			continue
		var reach: float = PatrolTriggers.movement_reach_tiles(movement, patrol.water_spot_radius_tiles, disabled_senses)
		if reach == PatrolTriggers.NO_REACH or reach <= result.reach_tiles:
			continue
		result.reach_tiles = reach
		result.loudness = loudness_of(reach, patrol.noise_alert_min_radius_tiles)
	return result


## A reach against the radius at which the patrol answers a noise, 0 to 1.
static func loudness_of(reach_tiles: float, alert_radius_tiles: float) -> float:
	if reach_tiles <= 0.0:
		return 0.0
	if alert_radius_tiles <= 0.0:
		return 1.0
	return clampf(reach_tiles / alert_radius_tiles, 0.0, 1.0)


## The cue's level in dB on top of its bank level for `loudness`.
static func level_db(loudness: float, tuning: PatrolCueTuning) -> float:
	return lerpf(tuning.quiet_db, tuning.loud_db, clampf(loudness, 0.0, 1.0))


## True for the moves made in the water (the stroke cue), false on land (the step cue).
static func in_water(movement: MovementStep.Move) -> bool:
	return movement == MovementStep.Move.SWIM or movement == MovementStep.Move.FLOAT or movement == MovementStep.Move.DIVE
