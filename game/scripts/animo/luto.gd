class_name Luto
extends RefCounted
## luto (survival-meters "Luto"): the weight a teammate's death leaves on the living. Pure rules
## over a player's SurvivalMeters: a mark per death carried (the number of the island the party was
## on), the Ánimo ceiling the marks come to, and the rite that lifts the marks of earlier islands.
## Host only; the ceiling reaches the other peers through AnimoPlaces. Nothing here counts the
## dead for a player to read.

## The ceiling a player carrying `marks` deaths has.
static func ceiling(marks: int, tuning: DueloTuning) -> float:
	if tuning == null or marks <= 0:
		return SurvivalMeters.MAX_VALUE
	return SurvivalMeters.MAX_VALUE - minf(float(marks) * tuning.ceiling_drop, tuning.max_drop)


## A teammate died while the party was on island `index`: `meters` carries it from now on.
static func weigh(meters: SurvivalMeters, index: int, tuning: DueloTuning) -> void:
	if meters == null or meters.dead:
		return
	meters.luto_marks.append(index)
	meters.morale_ceiling = ceiling(meters.luto_marks.size(), tuning)


## Whether `meters` carries anything at all.
static func carries(meters: SurvivalMeters) -> bool:
	return meters != null and meters.morale_ceiling < SurvivalMeters.MAX_VALUE


## Whether a rite on island `index` would lift something from `meters`: a death from an earlier
## island. The island a teammate died on is too soon.
static func can_lift(meters: SurvivalMeters, index: int) -> bool:
	if meters == null or meters.dead:
		return false
	for mark: int in meters.luto_marks:
		if mark < index:
			return true
	return false


## The rite on island `index`: every mark of an earlier island goes and the ceiling rises with
## them. Returns whether anything was lifted.
static func lift(meters: SurvivalMeters, index: int, tuning: DueloTuning) -> bool:
	if not can_lift(meters, index):
		return false
	var kept := PackedInt32Array()
	for mark: int in meters.luto_marks:
		if mark >= index:
			kept.append(mark)
	meters.luto_marks = kept
	meters.morale_ceiling = ceiling(kept.size(), tuning)
	return true
