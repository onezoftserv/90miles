class_name NoiseRing
extends Node2D
## patrol-sounds "Pisadas": the ripple at the local player's feet. Each pulse grows from the feet to
## the distance the movement carries to the patrol (StepNoise, in world pixels, so a boat inside the
## ring is a boat that picks the player up) and fades as it grows. Drawing only: it is added on this
## peer alone, has no collision, is never synced and reads nothing but its own pulses.

const POINTS: int = 48

var tuning: PatrolCueTuning = null
# Each pulse: its reach in pixels and its age in seconds.
var _reach_px: PackedFloat32Array = PackedFloat32Array()
var _age_s: PackedFloat32Array = PackedFloat32Array()


func _init() -> void:
	name = "NoiseRing"
	show_behind_parent = true


func _process(delta: float) -> void:
	advance(delta)


## A new ripple that will reach `reach_px` from the feet.
func pulse(reach_px: float) -> void:
	if reach_px <= 0.0:
		return
	_reach_px.append(reach_px)
	_age_s.append(0.0)
	queue_redraw()


## Ages the ripples by `delta` seconds and drops the ones that reached their edge.
func advance(delta: float) -> void:
	if _age_s.is_empty():
		return
	var life: float = _life_s()
	for i: int in range(_age_s.size() - 1, -1, -1):
		_age_s[i] += delta
		if _age_s[i] >= life:
			_age_s.remove_at(i)
			_reach_px.remove_at(i)
	queue_redraw()


func pulse_count() -> int:
	return _age_s.size()


## Pulse `index`'s radius now and the radius it grows to, in pixels.
func pulse_radius(index: int) -> float:
	return _reach_px[index] * clampf(_age_s[index] / _life_s(), 0.0, 1.0)


func pulse_reach(index: int) -> float:
	return _reach_px[index]


func _life_s() -> float:
	return maxf(tuning.ring_s if tuning != null else 0.7, 0.001)


func _draw() -> void:
	if tuning == null:
		return
	for i: int in _age_s.size():
		var grown: float = clampf(_age_s[i] / _life_s(), 0.0, 1.0)
		var color: Color = tuning.ring_color
		color.a *= 1.0 - grown
		draw_arc(Vector2.ZERO, maxf(_reach_px[i] * grown, 1.0), 0.0, TAU, POINTS, color, tuning.ring_width_px, false)
