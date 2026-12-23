class_name MotorPush
extends RefCounted
## el-hoyo-azul (crossing "The outboard on the raft"): a raft fitted with an outboard (a fitting that
## SETs VESSEL_MOTOR_SHARE: the outboard on the stern) crosses the first stretch of the next crossing
## under power, on the one jug of fuel it has. The host's plan is cut as the boatman's tow cuts it
## (LancheroTow.towed: the share of its length goes, the beats in it never come, the rest come that
## much sooner, a squall keeps its time), after the tow when the party has both; the cut stops at the
## tuning's `motor_min_left_s`, and only a crossing already that short loses its worst beat instead. The motor is
## spent as the crossing starts, on every peer, so the crossing, its snapshot, its result and the
## next island's raft no longer have it. Pure: nothing here reads the run or sends anything.
## The share and its floor are the boatman's tow's (el-lanchero, design.md D6), so the motor's two
## uses, Yoyo's parts and the fitting, buy the same stretch.

const STAT: ModifierData.Stat = ModifierData.Stat.VESSEL_MOTOR_SHARE
## The most of a crossing a push may cut, whatever the data says (the validator holds it there too).
const MAX_SHARE: float = 0.9


## The share of a crossing's length the fittings' motor cuts: the largest a fitting SETs (0: none).
static func share(fittings: Array[StringName]) -> float:
	return clampf(VesselFittings.set_value(fittings, STAT), 0.0, MAX_SHARE)


## Host: `plan` cut by the fittings' motor, or as it is with none.
static func applied(plan: CrossingPlan, fittings: Array[StringName], tuning: CrossingTuning) -> CrossingPlan:
	var cut: float = share(fittings)
	if plan == null or tuning == null or cut <= 0.0:
		return plan
	return LancheroTow.towed(plan, cut, tuning.motor_min_left_s, tuning.min_gap_s, tuning.squall_blow_s, tuning.hazard_lead_s)


## `fittings` without the motors (spent as the crossing starts), the rest in order.
static func spent(fittings: Array[StringName]) -> Array[StringName]:
	var motors: Array[StringName] = VesselFittings.with_stat(fittings, STAT)
	var kept: Array[StringName] = []
	for id: StringName in fittings:
		if not motors.has(id):
			kept.append(id)
	return kept
