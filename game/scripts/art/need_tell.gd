class_name NeedTell
extends RefCounted
## body-tells "Meter idles": which need a standing body shows, picked from the meters every peer
## already has. The worst need wins: each need's depth is how far its meter is past its own line
## (BodyTellTuning), as a share of the way to the end. A need on show holds for `need_hold_s`, so
## two close needs do not swap every frame. Drawing only.

enum Need { NONE, PARCHED, OVERHEATED, HUNGRY, EXHAUSTED, SLUMPED }

## Ties go to the earlier need here: what kills soonest first.
const ORDER: Array[Need] = [Need.PARCHED, Need.OVERHEATED, Need.HUNGRY, Need.EXHAUSTED, Need.SLUMPED]
## lo-que-pide-el-cuerpo: what the body does with itself for each.
const GESTURES: Dictionary[Need, StringName] = {
	Need.PARCHED: BodyGesture.THIRST,
	Need.OVERHEATED: BodyGesture.HEAT,
	Need.HUNGRY: BodyGesture.HUNGER,
	Need.EXHAUSTED: BodyGesture.TIRED,
	Need.SLUMPED: BodyGesture.LOW,
}

var tuning: BodyTellTuning = null
## The need on show now.
var need: Need = Need.NONE
var _held_s: float = 0.0


func _init(tell_tuning: BodyTellTuning = null) -> void:
	tuning = tell_tuning if tell_tuning != null else BodyTellTuning.standard()


## How deep `need` is for `meters`, 0 (at its line or better) to 1 (at the end).
static func depth(which: Need, meters: SurvivalMeters, tell_tuning: BodyTellTuning) -> float:
	match which:
		Need.PARCHED:
			return _under(meters.thirst, tell_tuning.thirst_below)
		Need.HUNGRY:
			return _under(meters.hunger, tell_tuning.hunger_below)
		Need.EXHAUSTED:
			return _under(meters.energy, tell_tuning.energy_below)
		Need.SLUMPED:
			return _under(meters.morale, tell_tuning.morale_below)
		Need.OVERHEATED:
			var top: float = meters.tuning.sunstroke_at if meters.tuning != null else SurvivalMeters.MAX_VALUE
			var line: float = tell_tuning.heat_share_above
			if top <= 0.0 or line >= 1.0:
				return 0.0
			return clampf((meters.heat / top - line) / (1.0 - line), 0.0, 1.0)
	return 0.0


## The worst need of `meters` now, NONE while every meter is on the good side of its line or the
## player is dead, downed or on a last stand.
static func worst(meters: SurvivalMeters, tell_tuning: BodyTellTuning) -> Need:
	if meters == null or tell_tuning == null or meters.dead or meters.downed or meters.last_stand:
		return Need.NONE
	var best: Need = Need.NONE
	var best_depth: float = 0.0
	for which: Need in ORDER:
		var deep: float = depth(which, meters, tell_tuning)
		if deep > best_depth:
			best = which
			best_depth = deep
	return best


## One frame: follows `meters`, keeping the need on show for the hold. Returns the need to draw.
func observe(meters: SurvivalMeters, delta: float) -> Need:
	var now: Need = worst(meters, tuning)
	_held_s += maxf(delta, 0.0)
	if now == need:
		return need
	# A need that ended goes at once only when nothing replaces it and its meter is fine again;
	# a swap between two needs waits out the hold.
	var gone: bool = meters == null or depth(need, meters, tuning) <= 0.0 or meters.dead or meters.downed or meters.last_stand
	if need == Need.NONE or gone or _held_s >= tuning.need_hold_s:
		need = now
		_held_s = 0.0
	return need


func reset() -> void:
	need = Need.NONE
	_held_s = 0.0


static func _under(value: float, line: float) -> float:
	if line <= 0.0:
		return 0.0
	return clampf((line - value) / line, 0.0, 1.0)
