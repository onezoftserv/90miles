class_name TrailMark
extends Node2D
## One track mark of an island's trail (el-rastro): drawing only, flat on the sand, shown by its
## TrailKeeper. What made the tracks can be told by looking: a catch leaves small paired paw prints,
## an ambush two rows of pinpricks (many small legs), a cache a dragged furrow with a boot print.
## `toward` is the way to the next mark, so the prints point along the trail.

const PRINT: Color = Color(0.56, 0.34, 0.23, 0.9)
const PRINT_DARK: Color = Color(0.4, 0.22, 0.19, 0.9)

var kind: int = 0
var toward: Vector2 = Vector2.RIGHT


func _init() -> void:
	z_index = -1
	visible = false


func _draw() -> void:
	var along: Vector2 = toward.normalized() if toward.length() > 0.001 else Vector2.RIGHT
	var across := Vector2(-along.y, along.x)
	match kind:
		TrailKeeper.End.CATCH:
			for step: float in [-4.0, 1.0]:
				for side: float in [-2.0, 2.0]:
					var at: Vector2 = along * (step + (1.0 if side > 0.0 else 0.0)) + across * side
					draw_rect(Rect2(at - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), PRINT)
					draw_rect(Rect2(at + along * 2.0 - Vector2(0.5, 0.5), Vector2(1.0, 1.0)), PRINT_DARK)
		TrailKeeper.End.AMBUSH:
			for index: int in 6:
				for side: float in [-3.0, 3.0]:
					var at: Vector2 = along * (index * 2.0 - 5.0) + across * (side + (0.5 if index % 2 == 0 else -0.5))
					draw_rect(Rect2(at - Vector2(0.5, 0.5), Vector2(1.0, 1.0)), PRINT_DARK)
		_:
			draw_line(along * -6.0 + across * 1.5, along * 6.0 + across * 1.5, PRINT, 1.0)
			draw_line(along * -6.0 - across * 1.5, along * 6.0 - across * 1.5, PRINT, 1.0)
			draw_rect(Rect2(across * 5.0 - Vector2(1.5, 2.5), Vector2(3.0, 5.0)), PRINT_DARK)
