class_name GestureArt
extends Resource
## The body's gestures (art-pass "Body gestures"; la-gente-se-mueve D1, D2): what a figure does besides
## standing and walking, as frames made from its own look. Built by tools/art/gestures.py from
## tools/art/gestures.txt into res://assets/art/characters/gestures.tres and gestures.png; `GesturePainter`
## lays them over each composed look, so every player, companion, soldier and passer-by has them and a new
## hair or shirt needs nothing here. Never edited by hand.

const STANDARD_PATH: String = "res://assets/art/characters/gestures.tres"

static var _standard: GestureArt = null

## A frame's numbers, in the order the builder writes them: the frame-layout cells its torso, head and
## legs come from, whether the head is mirrored, how far each moves (px), the arm drawing's cell on `arms`
## (-1: the arms are the source cell's own), whether the arms are painted before the head, whether the eyes
## are shut, and whether only its rows above the water line show.
enum Field {
	COLUMN, ROW,
	HEAD_COLUMN, HEAD_ROW, HEAD_FLIP,
	LEGS_COLUMN, LEGS_ROW,
	HEAD_X, HEAD_Y, TORSO_X, TORSO_Y, LEGS_X, LEGS_Y,
	ARMS, BEHIND, EYES_SHUT, WET,
}

const FIELDS: int = 17
## Where a gesture's entry holds its speed and whether it loops; its frames follow.
const FPS: int = 0
const LOOP: int = 1
const FIRST_FRAME: int = 2
## The arm drawings a row of `arms` holds.
const COLUMNS: int = 10

## The arm drawings, 32x32 each, in key colours (tools/art/gestures.py LEGEND).
@export var arms: Texture2D
## Animation name -> [frames per second, loops, frame, frame...], a frame a PackedInt32Array of `Field`s.
@export var gestures: Dictionary[StringName, Array] = {}


## una-sola-lectura: read from disk once and kept, for it is asked for many times a second.
static func standard() -> GestureArt:
	if _standard == null:
		_standard = load(STANDARD_PATH) as GestureArt
	return _standard


## The frames of the animation `name`; empty for one there is none of.
func frames(name: StringName) -> Array[PackedInt32Array]:
	var found: Array[PackedInt32Array] = []
	var entry: Array = gestures.get(name, [])
	for index: int in range(FIRST_FRAME, entry.size()):
		found.append(entry[index] as PackedInt32Array)
	return found
