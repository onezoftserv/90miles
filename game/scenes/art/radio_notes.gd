class_name RadioNotes
extends Node2D
## la-gente-tambien (art-pass "The people of a set piece"): the notes that rise from a radio that plays: one at
## a time to either side, whole pixels, fading in three steps. Drawing only, from its own clock.

const EVERY_S: float = 1.2
const LIFE_S: float = 2.0
const RISE_PX: float = 14.0
const SIDE_PX: float = 4.0
const STEP_S: float = 0.1
## The cream of the radio contest's notes, on the figures' dark line so they read over sand and sky.
const NOTE: Color = Color8(0xff, 0xed, 0xde)
const LINE: Color = Color8(0x22, 0x20, 0x34)
const FADES: PackedFloat32Array = [1.0, 0.75, 0.5]

## No note begins while it is off; those in the air rise on.
var playing: bool = true
var _clock_s: float = 0.0
var _off_s: float = 0.0
var _drawn: int = -1


func _init() -> void:
	name = &"Notes"
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	_clock_s += delta
	_off_s = 0.0 if playing else _off_s + delta
	var now: int = floori(_clock_s / STEP_S)
	if now != _drawn and _off_s < LIFE_S + EVERY_S:
		_drawn = now
		queue_redraw()


## Where each note in the air is, and how old (0 new, 1 gone).
func notes() -> Array[Vector3]:
	var found: Array[Vector3] = []
	var newest: int = floori(_clock_s / EVERY_S)
	for back: int in ceili(LIFE_S / EVERY_S) + 1:
		var born_s: float = (newest - back) * EVERY_S
		var age_s: float = _clock_s - born_s
		if born_s < 0.0 or age_s >= LIFE_S or age_s < _off_s:
			continue
		var t: float = age_s / LIFE_S
		var side: float = SIDE_PX if (newest - back) % 2 == 0 else -SIDE_PX
		found.append(Vector3(side + roundf(sin(t * TAU)), -roundf(RISE_PX * t), t))
	return found


func _draw() -> void:
	for note: Vector3 in notes():
		var alpha: float = FADES[mini(floori(note.z * FADES.size()), FADES.size() - 1)]
		var foot := Vector2(note.x, note.y)
		var line := Color(LINE, alpha)
		draw_rect(Rect2(foot + Vector2(-1.0, -3.0), Vector2(4.0, 4.0)), line)
		draw_rect(Rect2(foot + Vector2(1.0, -8.0), Vector2(3.0, 6.0)), line)
		draw_rect(Rect2(foot + Vector2(3.0, -8.0), Vector2(2.0, 4.0)), line)
		var fill := Color(NOTE, alpha)
		draw_rect(Rect2(foot + Vector2(0.0, -2.0), Vector2(2.0, 2.0)), fill)
		draw_rect(Rect2(foot + Vector2(1.0, -6.0), Vector2(1.0, 4.0)), fill)
		draw_rect(Rect2(foot + Vector2(2.0, -7.0), Vector2(1.0, 2.0)), fill)
