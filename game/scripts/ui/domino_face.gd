class_name DominoFace
extends Control
## con-su-dibujo: one half of a domino, 0 to 6 pips, for the dials of a domino lock. The one in hand wears the
## selection's ring, with an arrow over it and one under it. Drawing only.

## The half itself is FACE; the rest is the ring's and the arrows' room.
const SIZE: Vector2 = Vector2(23.0, 29.0)
const FACE: Rect2 = Rect2(2.0, 5.0, 19.0, 19.0)
const PIP: Vector2 = Vector2(3.0, 3.0)
const EDGE: Color = HudStyle.OUTLINE
const BONE: Color = HudStyle.CREAM
const SHADE: Color = Color(0.8627451, 0.6509804, 0.55294118)
const ARROW: Texture2D = preload("res://assets/art/ui/arrow_down.png")
const ARROW_GAP_PX: float = 1.0
## Where the pips of each number stand, in thirds of the half.
const PIPS: Array[Array] = [
	[],
	[Vector2(1, 1)],
	[Vector2(0, 0), Vector2(2, 2)],
	[Vector2(0, 0), Vector2(1, 1), Vector2(2, 2)],
	[Vector2(0, 0), Vector2(2, 0), Vector2(0, 2), Vector2(2, 2)],
	[Vector2(0, 0), Vector2(2, 0), Vector2(1, 1), Vector2(0, 2), Vector2(2, 2)],
	[Vector2(0, 0), Vector2(2, 0), Vector2(0, 1), Vector2(2, 1), Vector2(0, 2), Vector2(2, 2)],
]

var pips: int = 0
var picked: bool = false


func _init() -> void:
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_pips(value: int, in_hand: bool) -> void:
	if value == pips and in_hand == picked:
		return
	pips = clampi(value, 0, PIPS.size() - 1)
	picked = in_hand
	queue_redraw()


func _draw() -> void:
	if picked:
		draw_rect(FACE.grow(1.0), HudStyle.SUN)
		var left: float = floorf((SIZE.x - ARROW.get_width()) / 2.0)
		draw_texture(ARROW, Vector2(left, SIZE.y - ARROW.get_height()), HudStyle.SUN)
		draw_set_transform(Vector2(0.0, ARROW.get_height()), 0.0, Vector2(1.0, -1.0))
		draw_texture(ARROW, Vector2(left, 0.0), HudStyle.SUN)
		draw_set_transform(Vector2.ZERO)
	draw_rect(FACE, EDGE)
	draw_rect(FACE.grow(-1.0), BONE)
	draw_rect(Rect2(FACE.position + Vector2(1.0, FACE.size.y - 3.0), Vector2(FACE.size.x - 2.0, 2.0)), SHADE)
	for third: Vector2 in PIPS[pips]:
		draw_rect(Rect2(FACE.position + Vector2(3.0, 2.0) + third * Vector2(5.0, 5.0), PIP), EDGE)
