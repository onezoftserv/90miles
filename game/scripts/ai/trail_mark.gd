class_name TrailMark
extends Node2D
## One track mark of an island's trail (el-rastro): drawing only, flat on the sand, shown by its
## TrailKeeper. What made the tracks can be told by looking: a catch leaves small paired paw prints,
## an ambush two rows of pinpricks (many small legs), a cache a dragged furrow with a boot print.
## `toward` is the way to the next mark, so the prints point along the trail.

## art-lo-que-falta: each kind is drawn from a frame of fx/trail_marks.png facing the nearest of 8
## ways along `toward`, centred on the mark.

## The prints' colours (also read by the ending picture's footprints).
const PRINT: Color = Color(0.56, 0.34, 0.23, 0.9)
const PRINT_DARK: Color = Color(0.4, 0.22, 0.19, 0.9)
const ART: SpriteFrames = preload("res://assets/art/fx/trail_marks_frames.tres")
## The 8 facings in the sheet's order, clockwise on screen from east.
const FACINGS: Array[StringName] = [&"e", &"se", &"s", &"sw", &"w", &"nw", &"n", &"ne"]

var kind: int = 0
var toward: Vector2 = Vector2.RIGHT


func _init() -> void:
	z_index = -1
	visible = false


func _draw() -> void:
	PropLook.draw(self, ART, look(), 8.0)


## The frame this mark shows: its kind and the nearest of the 8 facings along `toward`.
func look() -> StringName:
	var prefix: String = "cache"
	match kind:
		TrailKeeper.End.CATCH:
			prefix = "catch"
		TrailKeeper.End.AMBUSH:
			prefix = "ambush"
	return StringName("%s_%s" % [prefix, facing(toward)])


## The nearest of the 8 facings to `way` (east when it has no length).
static func facing(way: Vector2) -> StringName:
	if way.length() <= 0.001:
		return FACINGS[0]
	return FACINGS[posmod(roundi(way.angle() / (PI / 4.0)), FACINGS.size())]
