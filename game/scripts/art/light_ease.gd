class_name LightEase
extends RefCounted
## la-candela-viva (art-pass "Lights come up and die down"): how much of a light is drawn, from 0 to 1, as it
## comes up over OPEN_S and dies down over CLOSE_S in hard steps. Only its drawing eases: who is seen, where it
## is dark and where crabs keep off change on the frame the rules say. The steps go one way only, so they are
## the same with "Reducir destellos" on. Drawing only.

const OPEN_S: float = 0.32
const CLOSE_S: float = 0.5
const STEPS: int = 6

var _whole: float = 0.0


## `delta` seconds on for a light that is lit (`on`) or not; the share drawn. INF settles it at once.
func step(delta: float, on: bool) -> float:
	var goal: float = 1.0 if on else 0.0
	_whole = goal if is_inf(delta) else move_toward(_whole, goal, delta / (OPEN_S if on else CLOSE_S))
	return share()


## The share drawn now, in whole steps.
func share() -> float:
	return ceilf(_whole * STEPS - 0.0001) / STEPS
