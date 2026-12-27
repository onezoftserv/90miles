class_name HudTint
extends Node
## la-pantalla-responde (design D2): a line's words in another colour for a moment, then in their own
## again. A steady colour, never a blink, so it stays with "Reducir destellos" on unless the piece
## says otherwise. Colours are HudStyle's. It hangs from the label as HudPop does, and at rest nothing
## runs. A label whose own colour is set again meanwhile keeps the one it was given.

const NODE_NAME: StringName = &"HudTint"
const COLOR_NAME: StringName = &"font_color"

var _left_s: float = 0.0
var _holding: bool = false
var _color: Color = HudStyle.CREAM
var _had_own: bool = false
var _own: Color = HudStyle.CREAM


## Shows `label`'s words in `color` for `seconds`.
static func hold(label: Label, color: Color, seconds: float) -> void:
	if label == null or seconds <= 0.0:
		return
	var tint := label.get_node_or_null(NodePath(NODE_NAME)) as HudTint
	if tint == null:
		tint = HudTint.new()
		tint.name = NODE_NAME
		tint.process_mode = Node.PROCESS_MODE_ALWAYS
		label.add_child(tint, false, Node.INTERNAL_MODE_BACK)
	if not tint._on_show(label):
		tint._holding = true
		tint._had_own = label.has_theme_color_override(COLOR_NAME)
		tint._own = label.get_theme_color(COLOR_NAME)
	tint._color = color
	tint._left_s = seconds
	label.add_theme_color_override(COLOR_NAME, color)
	tint.set_process(true)


## Gives `label` its own colour back at once.
static func rest(label: Label) -> void:
	var tint := label.get_node_or_null(NodePath(NODE_NAME)) as HudTint if label != null else null
	if tint != null:
		tint._end()


func _process(delta: float) -> void:
	step(delta)


## One frame of the wait.
func step(delta: float) -> void:
	_left_s -= delta
	if _left_s <= 0.0:
		_end()


# Whether the label still shows this tint, not a colour it was given since.
func _on_show(label: Label) -> bool:
	return _holding and label.has_theme_color_override(COLOR_NAME) and label.get_theme_color(COLOR_NAME) == _color


func _end() -> void:
	var label := get_parent() as Label
	if label != null and _on_show(label):
		if _had_own:
			label.add_theme_color_override(COLOR_NAME, _own)
		else:
			label.remove_theme_color_override(COLOR_NAME)
	_holding = false
	_left_s = 0.0
	set_process(false)
