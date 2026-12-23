class_name CompanionSpread
extends RefCounted
## la-gente-tambien (art-pass "The party keeps apart"): how far from its own place a companion is drawn, so
## two that stand or walk on the same spot are seen beside each other. Each one's slot comes from its order in
## the party, the same on every peer, and it goes there and back a whole pixel at a time. Drawing only: the
## body's place, its talk point and every rule stay where the host has them.

var tuning: PersonTuning = PersonTuning.standard()
var _at: Vector2 = Vector2.ZERO


## Moves on by `delta` for the companion in place `index` of the party, at `at`, with the others at
## `others`; `dry` says whether a point is ground to stand on; `toward` is the way to a thing it works at
## (Vector2.ZERO: none), which it steps up to. Returns the whole pixels it is drawn off.
func step(delta: float, index: int, at: Vector2, others: PackedVector2Array, dry: Callable, toward: Vector2 = Vector2.ZERO) -> Vector2:
	var goal: Vector2 = toward.limit_length(clampf(toward.length() - tuning.reach_px, 0.0, tuning.step_up_px))
	if goal != Vector2.ZERO and dry.is_valid() and not bool(dry.call(at + goal)):
		goal = Vector2.ZERO
	for other: Vector2 in others:
		if other.distance_to(at) < tuning.crowd_px:
			goal += _slot(index, at, dry)
			break
	return go(delta, goal)


## The same steps to a place it is told to take, `goal` off its own: a seat at a table.
func go(delta: float, goal: Vector2) -> Vector2:
	_at = _at.move_toward(goal, tuning.spread_px_s * delta)
	return _at.round()


# The slot of place `index`, on the other side of the body where the first is water, else the spot itself.
func _slot(index: int, at: Vector2, dry: Callable) -> Vector2:
	var slot: Vector2 = tuning.slots[index % maxi(tuning.slots.size(), 1)] if not tuning.slots.is_empty() else Vector2.ZERO
	for side: Vector2 in [slot, Vector2(-slot.x, slot.y), Vector2(slot.x, 0.0), Vector2(-slot.x, 0.0)]:
		if not dry.is_valid() or bool(dry.call(at + side)):
			return side
	return Vector2.ZERO
