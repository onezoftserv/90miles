class_name FireLife
extends RefCounted
## la-candela-viva (art-pass "A fire says how it burns"): where a fire is in its life as its drawing sees it,
## worked out on every peer from the two things it already has of it, `lit` and `low`: catching, burning whole,
## sinking low, low, leaping when it is fed, embers, cold. It adds the moments between the states and changes
## none of them. Pure: a node steps it. Drawing only.

enum Stage {
	COLD,
	CATCHING,
	WHOLE,
	SINKING,
	LOW,
	FED,
	EMBERS,
}

const CATCH_S: float = 0.45
const SINK_S: float = 0.25
const FED_S: float = 0.6
## A dead fire's embers go out one by one over this long.
const EMBERS_S: float = 24.0
## The light of each moment, as a share of the fire's own (its reach never changes: that is the rule's).
const LOW_LIGHT: float = 0.7
const SINK_LIGHT: float = 0.85
const FED_LIGHT: float = 1.15

var stage: Stage = Stage.COLD
var age_s: float = 0.0
# The light it gave as it went out: what dies down from there never gets brighter first.
var _last_light: float = 1.0


## `delta` seconds on for a fire that is `lit` and burning `low`. INF settles it: no moment is left half way.
func step(delta: float, lit: bool, low: bool) -> void:
	if is_inf(delta):
		stage = Stage.COLD if not lit else (Stage.LOW if low else Stage.WHOLE)
		age_s = 0.0
		return
	age_s += delta
	if not lit:
		if burning():
			_last_light = light(true)
			_go(Stage.EMBERS)
		elif stage == Stage.EMBERS and age_s >= EMBERS_S:
			_go(Stage.COLD)
		return
	match stage:
		Stage.COLD, Stage.EMBERS:
			_go(Stage.CATCHING)
		Stage.CATCHING:
			if age_s >= CATCH_S:
				_go(Stage.LOW if low else Stage.WHOLE)
		Stage.WHOLE:
			if low:
				_go(Stage.SINKING)
		Stage.SINKING:
			if not low:
				_go(Stage.FED)
			elif age_s >= SINK_S:
				_go(Stage.LOW)
		Stage.LOW:
			if not low:
				_go(Stage.FED)
		Stage.FED:
			if low:
				_go(Stage.SINKING)
			elif age_s >= FED_S:
				_go(Stage.WHOLE)


func burning() -> bool:
	return stage != Stage.COLD and stage != Stage.EMBERS


## The share of the fire's light this moment gives, once it is out the share it had last; `steady` (reduced
## flashes) leaves out the leap.
func light(steady: bool) -> float:
	match stage:
		Stage.SINKING:
			return SINK_LIGHT
		Stage.LOW:
			return LOW_LIGHT
		Stage.FED:
			return 1.0 if steady or age_s >= FED_S * 0.7 else FED_LIGHT
		Stage.EMBERS, Stage.COLD:
			return _last_light
	return 1.0


func _go(to: Stage) -> void:
	stage = to
	age_s = 0.0
