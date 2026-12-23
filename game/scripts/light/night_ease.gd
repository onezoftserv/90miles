class_name NightEase
extends RefCounted
## la-candela-viva (art-pass "Lights come up and die down"): the places the night is clear as they are drawn:
## what NightDarkness.world_lights says is clear now, each opening and closing over a moment (LightEase) where
## it stood last, and a flame's edge breathing a pixel or two. What is clear by the rule of the drawing stays in
## `world_lights`; this never draws a light wider than that, and no rule of the game asks either. Drawing only.

## A light this near to where one was is the same light, moved.
const SAME_PX: float = 24.0
## The breath of a flame's edge, in the shares of its depth, at this many a second.
const BREATH: PackedFloat32Array = [0.0, 0.5, 0.0, 1.0, 0.5, 0.0, 0.5, 1.0, 0.0, 0.0, 0.5, 1.0, 0.5]
const BREATH_FPS: float = 8.0


## One clear place: where it is, its radius by the rule, how deep its edge breathes, its number and its ease.
class Place extends RefCounted:
	var at: Vector2 = Vector2.ZERO
	var radius: float = 0.0
	var breath_px: int = 0
	var number: int = 0
	var lit: bool = true
	var ease: LightEase = LightEase.new()


var _places: Array[Place] = []
var _clock_s: float = 0.0
var _numbers: int = 0


## `delta` seconds on: `lights` as world_lights gives them, drawn. `first` lights at the start and those from
## `until` on are drawn as they are (the player's own eyes, the glints of a moving sea). `breaths` holds how
## many pixels the edge of each light breathes. A place no longer lit stays open while `lingering` holds a light
## there (a lamp that stutters as it dies). INF settles everything.
func step(delta: float, lights: Array[Vector3], first: int = 0, until: int = -1, breaths: PackedByteArray = [], lingering: Array[Vector3] = []) -> Array[Vector3]:
	if not is_inf(delta):
		_clock_s += delta
	var last: int = lights.size() if until < 0 else mini(until, lights.size())
	for place: Place in _places:
		place.lit = false
	var drawn: Array[Vector3] = []
	for i: int in lights.size():
		var light: Vector3 = lights[i]
		if i < first or i >= last:
			drawn.append(light)
			continue
		var place: Place = _take(light, true)
		place.breath_px = breaths[i] if i < breaths.size() else 0
		place.ease.step(delta, true)
		drawn.append(Vector3(light.x, light.y, _radius(place)))
	for light: Vector3 in lingering:
		var place: Place = _take(light, false)
		if place != null:
			place.ease.step(delta, true)
			drawn.append(Vector3(place.at.x, place.at.y, _radius(place)))
	for i: int in range(_places.size() - 1, -1, -1):
		var place: Place = _places[i]
		if place.lit:
			continue
		if place.ease.step(delta, false) <= 0.0:
			_places.remove_at(i)
		else:
			drawn.append(Vector3(place.at.x, place.at.y, _radius(place)))
	return drawn


## How many places are open or closing.
func places() -> int:
	return _places.size()


# The place of `light`: the nearest one of its size not taken yet this step, moved to it; else a new one when
# `make`, null when not.
func _take(light: Vector3, make: bool) -> Place:
	var at := Vector2(light.x, light.y)
	var best: Place = null
	for place: Place in _places:
		if place.lit or absf(place.radius - light.z) > 0.5 or place.at.distance_to(at) > SAME_PX:
			continue
		if best == null or place.at.distance_squared_to(at) < best.at.distance_squared_to(at):
			best = place
	if best == null:
		if not make:
			return null
		best = Place.new()
		_numbers += 1
		best.number = _numbers
		_places.append(best)
	best.at = at
	best.radius = light.z
	best.lit = true
	return best


func _radius(place: Place) -> float:
	var breath: float = 0.0
	if place.breath_px > 0 and not HurtCues.reduce_flashes:
		breath = roundf(place.breath_px * BREATH[posmod(floori(_clock_s * BREATH_FPS) + place.number * 5, BREATH.size())])
	return maxf(roundf(place.radius * place.ease.share()) - breath, 0.0)
