class_name LandingWarning
extends RefCounted
## patrol-sounds "Stepped landing warning": pure rules that turn the host's landing timer into a
## countdown and a direction. The timer is the dinghy's row (Creature.dinghy_t, 0 at the boat and 1
## on the beach, synced), so the steps come sooner when the row is shorter and nothing new is timed.
## Every peer reads the same synced numbers; nothing here writes.

const TILE_PX: float = 16.0
## No step yet (the dinghy is not rowing in).
const NO_STEP: int = -1


## Whether `boat`'s squad is rowing in now.
static func rowing_in(boat: Creature) -> bool:
	return boat.state_id == PatrolRoute.State.DOCKED and boat.squad_state == PatrolRoute.Squad.ROWING_IN


## The step a row `dinghy_t` of the way in has reached: the index of the last of `fractions` it has
## passed, NO_STEP before the first.
static func step_at(dinghy_t: float, fractions: PackedFloat32Array) -> int:
	var step: int = NO_STEP
	for i: int in fractions.size():
		if dinghy_t + 0.000001 >= fractions[i]:
			step = i
	return step


## `boat`'s step now: NO_STEP unless its squad is rowing in.
static func step_of(boat: Creature, tuning: PatrolCueTuning) -> int:
	if not rowing_in(boat):
		return NO_STEP
	return step_at(boat.dinghy_t, tuning.step_fractions)


## The middle of the landing cell `landing`, in pixels.
static func landing_px(landing: Vector2i) -> Vector2:
	return (Vector2(landing) + Vector2(0.5, 0.5)) * TILE_PX


## How far to one side a step sounds for a landing `gap_px` from the viewer: -pan_max (left, west) to
## pan_max (right, east), reached at `pan_full_tiles` to that side; 0 straight ahead or behind.
static func pan(gap_px: Vector2, tuning: PatrolCueTuning) -> float:
	var full_px: float = maxf(tuning.pan_full_tiles * TILE_PX, 1.0)
	return clampf(gap_px.x / full_px, -1.0, 1.0) * tuning.pan_max
