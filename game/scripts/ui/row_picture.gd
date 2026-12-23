class_name RowPicture
extends Control
## la-vitrina: a picture at the left end of a button that is a row of a list: a keepsake, a boost, a cay, an
## ending. It stands inside the button's own edge and the words begin after it, so the row is still one button:
## a press, the mouse and a finger find it as before. What is still closed is a dark shape in a dark well.
## The button's look may change under it (its theme, or a variation of it): the words keep their place.
## Drawing only. The same with exactly one player offline.

const NODE: StringName = &"RowPicture"
## The well: as wide as the widest picture, and as tall as the row inside its edge.
const WELL_PX: float = 22.0
const EDGE_PX: float = 1.0
## Between the well and the words.
const GAP_PX: float = 5.0
const STATES: Array[StringName] = [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]
const PAPER: Color = Color("#2a5578")
const DARK: Color = Color("#3f3f74")
const RULE: Color = Color("#222034")

var picture: Texture2D = null
## A closed thing: its shape alone.
var shut: bool = false

var _fitting: bool = false


## Puts `shown` on `button`, its shape alone when `is_shut`.
static func show_on(button: Button, shown: Texture2D, is_shut: bool = false) -> RowPicture:
	var made := of(button)
	if made == null:
		made = RowPicture.new()
		made.name = NODE
		made.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(made)
		# Under a badge, which stands on the button's corner.
		button.move_child(made, 0)
		button.theme_changed.connect(made._fit)
	made.picture = shown
	made.shut = is_shut
	made._fit()
	made.queue_redraw()
	return made


## The picture `button` has, or null.
static func of(button: Button) -> RowPicture:
	return button.get_node_or_null(NodePath(NODE)) as RowPicture


func _init() -> void:
	# From edge to edge of the row, however tall it is: a phone's is twice a computer's.
	anchor_bottom = 1.0
	offset_left = EDGE_PX
	offset_right = EDGE_PX + WELL_PX
	offset_top = EDGE_PX
	offset_bottom = -EDGE_PX


# The words begin after the well, whatever the button looks like now.
func _fit() -> void:
	var button := get_parent() as Button
	if button == null or _fitting:
		return
	_fitting = true
	button.begin_bulk_theme_override()
	for state: StringName in STATES:
		button.remove_theme_stylebox_override(state)
	button.end_bulk_theme_override()
	button.begin_bulk_theme_override()
	for state: StringName in STATES:
		var box := button.get_theme_stylebox(state).duplicate() as StyleBox
		box.content_margin_left = EDGE_PX + WELL_PX + GAP_PX
		button.add_theme_stylebox_override(state, box)
	button.end_bulk_theme_override()
	_fitting = false


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DARK if shut else PAPER)
	if picture != null:
		draw_texture(picture, ((size - picture.get_size()) / 2.0).floor(), Color.BLACK if shut else Color.WHITE)
	draw_rect(Rect2(size.x, 0.0, 1.0, size.y), RULE)
