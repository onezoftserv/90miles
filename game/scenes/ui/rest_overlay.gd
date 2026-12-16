class_name RestOverlay
extends CanvasLayer
## rest-and-sleep (ui-shell "Eyes closed"): what this peer reads while its own player rests, over
## the ScreenFade that closes their eyes (the same layer, later in the tree, so it is drawn above
## the fade and under the run menu): what they are doing, how many of the party sleep, and how to
## get up. With the eyes open it shows one short line for a moment (why they could not lie down,
## what woke them) or the standing hint that a rest is possible here. Drawing only: the RestKeeper
## tells it what to show and nothing reads it back.

## ScreenFade's layer: under the pause menu (9).
const LAYER: int = 8
const VIEW: Vector2 = Vector2(640.0, 360.0)
## The strip under the HUD's objective row, where the hint and the short lines go.
const LINE_RECT: Rect2 = Rect2(170.0, 45.0, 300.0, 12.0)
## letra-clara: the HUD's clock, journey and objective rows end above this; windows below it that
## lie on the strip push the line down, LINE_GAP_PX under them.
const HUD_ROWS_END_Y: float = 42.0
const LINE_GAP_PX: float = 2.0
const TEXT_COLOR: Color = Color(1.0, 0.93, 0.87)
const DIM_COLOR: Color = Color(0.72, 0.66, 0.58)

var _note_left_s: float = 0.0
var _hint: String = ""
## el-domino: the resting lines are on show over open eyes (the dominoes table), so the short line shows
## under them too.
var _eyes_open: bool = false
var _title: Label
var _count: Label
var _wake: Label
var _line: Label
var _line_panel: PanelContainer


func _init() -> void:
	layer = LAYER
	_title = _centred(Rect2(0.0, 150.0, VIEW.x, 16.0), TEXT_COLOR)
	_count = _centred(Rect2(0.0, 170.0, VIEW.x, 14.0), TEXT_COLOR)
	_wake = _centred(Rect2(0.0, 196.0, VIEW.x, 14.0), DIM_COLOR)
	_line_panel = PanelContainer.new()
	_line_panel.position = LINE_RECT.position
	_line_panel.size = LINE_RECT.size
	_line_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_line_panel)
	_line = Label.new()
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line_panel.add_child(_line)
	show_awake()
	_draw_line()


func _process(delta: float) -> void:
	if _note_left_s > 0.0:
		_note_left_s -= delta
		if _note_left_s <= 0.0:
			_draw_line()
	_place_line()


## letra-clara: the line steps down under every window of this session's HUD that lies on its strip
## (the libreta's card, the note label), so two papers never stack on each other; it goes back up
## when they leave.
func _place_line() -> void:
	var rect := LINE_RECT
	var session := CoopSession.of(self)
	if session != null and is_inside_tree():
		for node: Node in get_tree().get_nodes_in_group(RunHud.GROUP):
			var hud := node as RunHud
			if hud == null or hud.session != session:
				continue
			for i: int in 4:
				var moved: bool = false
				for blocker: Rect2 in hud.panel_rects():
					if blocker.intersects(rect) and blocker.position.y > HUD_ROWS_END_Y:
						rect.position.y = blocker.end.y + LINE_GAP_PX
						moved = true
				if not moved:
					break
	_line_panel.position = rect.position


## Where the line sits now (letra-clara).
func line_rect() -> Rect2:
	return Rect2(_line_panel.position, LINE_RECT.size)


## Eyes closed: `title`, the party count (may be empty) and how to get up. el-domino: `eyes_open` for a
## player at the dominoes table, awake: the short line keeps showing under the three.
func show_resting(title: String, count: String, wake: String, eyes_open: bool = false) -> void:
	_title.text = title
	_count.text = count
	_wake.text = wake
	_title.visible = true
	_count.visible = not count.is_empty()
	_wake.visible = true
	_eyes_open = eyes_open
	_draw_line()


## Eyes open: the three lines go.
func show_awake() -> void:
	_title.visible = false
	_count.visible = false
	_wake.visible = false
	_eyes_open = false
	_draw_line()


## One short line for `seconds`, in place of the hint.
func note(text: String, seconds: float) -> void:
	_line.text = text
	_note_left_s = seconds if not text.is_empty() else 0.0
	_draw_line()


## The standing hint ("[R] Echar una siesta"), or "" for none.
func hint(text: String) -> void:
	if _hint == text:
		return
	_hint = text
	_draw_line()


## Whether the eyes-closed lines are on show.
func resting_shown() -> bool:
	return _title.visible


## The eyes-closed title and count on show, or "".
func title_shown() -> String:
	return _title.text if _title.visible else ""


func count_shown() -> String:
	return _count.text if _count.visible else ""


## The short line or hint on show, or "".
func line_shown() -> String:
	return _line.text if _line_panel.visible else ""


func _draw_line() -> void:
	if _note_left_s <= 0.0:
		_line.text = _hint
	# Eyes closed there is nothing to read but the three lines (el-domino: at the table, the line too).
	_line_panel.visible = not _line.text.is_empty() and (not _title.visible or _eyes_open)


func _centred(rect: Rect2, colour: Color) -> Label:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override(&"font_color", colour)
	add_child(label)
	return label
