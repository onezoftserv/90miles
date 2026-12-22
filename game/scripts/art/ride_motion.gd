class_name RideMotion
extends RefCounted
## la-balsa-se-mece (art-pass "The vessel rides the sea"): where a hull is on the sea at a moment, from the
## crossing's own clock and the tables of RideTuning. Pure: the same clock gives the same step on every peer
## and to a late joiner, and nothing here is rolled. A step is Vector2i(rise, roll) in whole pixels: a rise is
## negative (up the screen), a roll positive when the east side goes down.


## How many cycles of the sea have gone by at `elapsed_s`, with a squall that hits at `hit_s` (below 0: none)
## and blows for `blow_s`. The blow's waves come faster, and the count never jumps, so the hull goes from one
## sea into the other without a jolt.
static func cycles(elapsed_s: float, hit_s: float, blow_s: float, tuning: RideTuning) -> float:
	var in_blow_s: float = clampf(elapsed_s - hit_s, 0.0, blow_s) if hit_s >= 0.0 else 0.0
	return (elapsed_s - in_blow_s) / maxf(tuning.calm_cycle_s, 0.01) + in_blow_s / maxf(tuning.blow_cycle_s, 0.01)


## The table of the sea there is at `elapsed_s`; `windy` for a weather that has got the sea up by itself.
static func waves(elapsed_s: float, hit_s: float, blow_s: float, windy: bool, tuning: RideTuning) -> Array[Vector2i]:
	if hit_s >= 0.0 and elapsed_s >= hit_s and elapsed_s < hit_s + blow_s:
		return tuning.blow
	if windy or (hit_s >= 0.0 and elapsed_s >= hit_s - tuning.rough_lead_s and elapsed_s < hit_s):
		return tuning.rough
	return tuning.calm


## The step of `table` after `cycle` cycles, no more than `most` either way.
static func step_of(table: Array[Vector2i], cycle: float, most: Vector2i) -> Vector2i:
	if table.is_empty():
		return Vector2i.ZERO
	var step: Vector2i = table[mini(floori(fposmod(cycle, 1.0) * table.size()), table.size() - 1)]
	return step.clamp(-most, most)


## What the big swell does to a hull `since_s` after it lands (below 0: before): x how far the water under it
## lifts it, y its roll toward the side the swell goes to. Nothing before it comes and once it has gone by.
static func swell_step(since_s: float, tuning: RideTuning) -> Vector2i:
	var index: int = floori((since_s + tuning.swell_from_s) / maxf(tuning.swell_step_s, 0.01))
	if index < 0 or index >= tuning.swell_lift.size():
		return Vector2i.ZERO
	return Vector2i(tuning.swell_lift[index], tuning.swell_roll[index] if index < tuning.swell_roll.size() else 0)


## The step of a blow's `table` `since_s` after it struck, Vector3i.ZERO once it is over.
static func knock_step(table: Array[Vector3i], since_s: float, tuning: RideTuning) -> Vector3i:
	var index: int = floori(since_s / maxf(tuning.knock_step_s, 0.01))
	return table[index] if index >= 0 and index < table.size() else Vector3i.ZERO


## How far down a hull rolled by `roll` is at `share` of its half width from its middle (-1 its west end, 1 its
## east end), in whole pixels. vessel_hull.gdshader rounds the same way, so what stands on a plank goes with it.
static func column_px(roll: int, share: float) -> int:
	var down: float = float(roll) * clampf(share, -1.0, 1.0)
	return int(signf(down)) * floori(absf(down) + 0.5)
