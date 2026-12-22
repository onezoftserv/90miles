class_name LeakGrowth
extends RefCounted
## la-balsa-se-mece (art-pass "Crossing leak look"): how much of each open leak's jet has come up. A leak that
## opens while this player watches bursts out of its crack in `STEPS` steps; one that was open when they came
## is whole at once. By leak id, so the list's order does not matter. Drawing only.

## A step a twelfth of a second.
const STEP_S: float = 1.0 / 12.0
const STEPS: int = 3

# Leak id -> the plan's clock when this player first saw it, -INF for those there from the start.
var _born: Dictionary[int, float] = {}
var _met: bool = false


## Takes the leaks open now.
func meet(leaks: Array[Dictionary], elapsed_s: float) -> void:
	for leak: Dictionary in leaks:
		if not _born.has(leak["id"]):
			_born[leak["id"]] = elapsed_s if _met else -INF
	_met = true


## The share of leak `id`'s jet that is up at `elapsed_s`: a third, two thirds, then all of it.
func share(id: int, elapsed_s: float) -> float:
	var since: float = elapsed_s - _born.get(id, -INF)
	return minf(floorf(maxf(since, 0.0) / STEP_S) + 1.0, STEPS) / STEPS
