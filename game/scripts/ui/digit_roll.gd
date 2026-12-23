class_name DigitRoll
extends Control
## la-pantalla-responde (ui-shell "A new day stands out in the clock row", design D10): a number that
## goes up turns like a meter's wheel. The label has its new text from the first frame; for ROLL_S its
## changed end is drawn here instead, the old one going up out of the row and the new one coming from
## below, in STEPS whole-pixel steps, cut at the row. It hangs from the label as an internal child.

const NODE_NAME: StringName = &"DigitRoll"
const ROLL_S: float = 0.2
const STEPS: int = 4

var _before: String = ""
var _after: String = ""
var _whole: String = ""
var _base_y: float = 0.0
var _age_s: float = 0.0
var _began: int = -1


## Turns `label`'s changed end from `before` to the text it has now.
static func roll(label: Label, before: String) -> void:
	var from: int = 0
	while from < before.length() and from < label.text.length() and before[from] == label.text[from]:
		from += 1
	if from >= label.text.length() or not label.is_visible_in_tree():
		return
	var turn := label.get_node_or_null(NodePath(NODE_NAME)) as DigitRoll
	if turn == null:
		turn = DigitRoll.new()
		turn.name = NODE_NAME
		turn.process_mode = Node.PROCESS_MODE_ALWAYS
		turn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		turn.clip_contents = true
		label.add_child(turn, false, Node.INTERNAL_MODE_BACK)
	turn._begin(label, before.substr(from), from)


func _begin(label: Label, before: String, from: int) -> void:
	_before = before
	_whole = label.text
	_after = _whole.substr(from)
	label.visible_characters = -1
	var place: Rect2 = label.get_character_bounds(from)
	var font: Font = label.get_theme_font(&"font")
	var font_px: int = label.get_theme_font_size(&"font_size")
	_base_y = place.position.y + font.get_ascent(font_px)
	position = Vector2(place.position.x, 0.0)
	size = Vector2(maxf(font.get_string_size(_before, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_px).x, font.get_string_size(_after, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_px).x), label.size.y)
	# After shaping, so the label keeps the width of its whole text.
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	label.visible_characters = from
	_age_s = 0.0
	_began = Engine.get_process_frames()
	visible = true
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if Engine.get_process_frames() != _began:
		step(delta)


## One frame of the turn.
func step(delta: float) -> void:
	var before: int = turned()
	_age_s += delta
	if turned() >= STEPS or (get_parent() as Label).text != _whole:
		_end()
	elif turned() != before:
		queue_redraw()


## How many of its steps the number has turned; the first shows at once.
func turned() -> int:
	return floori(_age_s / (ROLL_S / float(STEPS)) + 0.01) + 1


func _end() -> void:
	(get_parent() as Label).visible_characters = -1
	visible = false
	set_process(false)


func _draw() -> void:
	var label := get_parent() as Label
	var font: Font = label.get_theme_font(&"font")
	var font_px: int = label.get_theme_font_size(&"font_size")
	var color: Color = label.get_theme_color(&"font_color")
	var up: float = roundf(size.y * float(turned()) / float(STEPS))
	draw_string(font, Vector2(0.0, _base_y - up), _before, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_px, color)
	draw_string(font, Vector2(0.0, _base_y + size.y - up), _after, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_px, color)
