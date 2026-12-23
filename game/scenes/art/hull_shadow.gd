class_name HullShadow
extends Node2D
## barcos-de-verdad: the shadow of something longer than a person on the ground, a boat drawn up on the
## sand or the plane overhead: a flat dark ellipse as dark as a DropShadow's, drawn a row at a time so
## its edge steps on whole pixels at any length. Drawing only (`art_view`).

const NAME: StringName = &"HullShadow"
## DropShadow's: over every ground layer, under every actor, and its darkness.
const SHADOW_Z: int = -1
const DARK: Color = Color(0.0, 0.0, 0.0, 78.0 / 255.0)

## Half its width and half its height, in px.
var half: Vector2 = Vector2(24.0, 5.0)


static func create(of_half: Vector2, at: Vector2) -> HullShadow:
	var node := HullShadow.new()
	node.name = NAME
	node.half = of_half
	node.position = at
	return node


func _init() -> void:
	add_to_group(&"art_view")
	z_index = SHADOW_Z


func _draw() -> void:
	draw_on(self, Vector2.ZERO, half)


## An ellipse of `of_half` round `middle` on `canvas`, inside its `_draw`.
static func draw_on(canvas: CanvasItem, middle: Vector2, of_half: Vector2) -> void:
	for row: Rect2 in rows(of_half):
		canvas.draw_rect(Rect2(middle.round() + row.position, row.size), DARK)


## Its rows, one pixel high each, round the origin.
static func rows(of_half: Vector2) -> Array[Rect2]:
	var found: Array[Rect2] = []
	var tall: int = maxi(roundi(of_half.y), 1)
	for y: int in range(-tall, tall):
		var share: float = (float(y) + 0.5) / float(tall)
		var across: float = roundf(of_half.x * sqrt(1.0 - share * share))
		found.append(Rect2(-across, float(y), across * 2.0, 1.0))
	return found
