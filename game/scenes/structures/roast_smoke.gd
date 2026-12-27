class_name RoastSmoke
extends Node2D
## la-candela-viva (art-pass "What cooks shows its heat"): the smoke of what roasts on a fire's sticks, a
## child of them: a thin wisp while it is raw over a fire that burns; when it is done, on every peer, three quick
## white puffs and a hop of the pieces, so it is seen from across the camp. Drawing only.

## What was raw on this peer's screen is done.
signal finished

const WISP: Vector3 = Vector3(13.0, 2.0, 1.5)
const DONE: Vector3 = Vector3(20.0, 6.0, 1.1)
## Three of them are born in this long.
const DONE_S: float = 0.5
const HOPS: PackedFloat32Array = [1.0, 2.0, 1.0, 0.0, 1.0, 0.0]
const HOP_S: float = 0.08

var smoke: SmokeColumn = SmokeColumn.new()
var _seen_raw: bool = false
var _done_s: float = INF


func _init() -> void:
	name = &"RoastSmoke"
	smoke.feeding = false
	add_child(smoke)


func _process(delta: float) -> void:
	_done_s += delta
	if smoke.tone == SmokeColumn.Tone.WHITE and _done_s >= DONE_S:
		smoke.feeding = false


## What the sticks hold now: something or nothing, done or raw, over a fire that burns or not.
func show_state(holds: bool, done: bool, lit: bool) -> void:
	if holds and done and _seen_raw:
		_done_s = 0.0
		finished.emit()
		_shape(SmokeColumn.Tone.WHITE, DONE, 1)
		smoke.feeding = true
		smoke.puff_now()
	_seen_raw = holds and not done
	if _done_s >= DONE_S:
		_shape(SmokeColumn.Tone.PALE, WISP, 2)
		smoke.feeding = _seen_raw and lit


## How far the pieces are off their stick now, in whole pixels up: a hop when they are done.
func hop() -> float:
	var i: int = floori(minf(_done_s, 100.0) / HOP_S)
	return HOPS[i] if i < HOPS.size() else 0.0


func _shape(tone: SmokeColumn.Tone, size: Vector3, thin: int) -> void:
	smoke.tone = tone
	smoke.height_px = size.x
	smoke.count = int(size.y)
	smoke.life_s = size.z
	smoke.thin = thin
