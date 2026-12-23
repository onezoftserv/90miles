class_name NewBadge
extends Control
## las-paginas-claras: a yellow tag with a "!" on the corner of a button that has something new behind it: a
## keepsake or an ending not looked at yet. Its shape says it as well as its colour. Drawing only: it takes
## no focus and no press. The same with exactly one player offline.

const NODE: StringName = &"NewBadge"
const SIZE: Vector2 = Vector2(9.0, 9.0)
## Out over the button's top left corner.
const AT: Vector2 = Vector2(-4.0, -3.0)
const INK: Color = Color("#222034")
const PAPER: Color = Color("#fbf236")


## Puts the badge on `button`, or takes it off.
static func show_on(button: Button, shown: bool) -> void:
	var badge := button.get_node_or_null(NodePath(NODE)) as NewBadge
	if badge == null:
		if not shown:
			return
		badge = NewBadge.new()
		badge.name = NODE
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.position = AT
		badge.size = SIZE
		button.add_child(badge)
	badge.visible = shown


## Whether `button` shows the badge.
static func is_on(button: Button) -> bool:
	var badge := button.get_node_or_null(NodePath(NODE)) as NewBadge
	return badge != null and badge.visible


func _draw() -> void:
	draw_rect(Rect2(1.0, 0.0, 7.0, 9.0), INK)
	draw_rect(Rect2(0.0, 1.0, 9.0, 7.0), INK)
	draw_rect(Rect2(1.0, 1.0, 7.0, 7.0), PAPER)
	draw_rect(Rect2(4.0, 2.0, 1.0, 3.0), INK)
	draw_rect(Rect2(4.0, 6.0, 1.0, 1.0), INK)
