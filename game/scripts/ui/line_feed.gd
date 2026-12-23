class_name LineFeed
extends RefCounted
## de-una-pantalla-a-otra (endings-progression "The captions arrive one after another"; design D7): lines
## written one under another in a `box` on a `sheet` of paper that is as tall as they are. A new line used
## to be there in one frame while the paper grew and the lines before it jumped up. Now the paper is drawn
## up from where its top edge was, the lines on it walk from where they were (HudPop.walk, 0.1 s), and the
## new one comes in last, 4 px under its place, clear of the one that walks, and two steps faint. On the
## drawing only: every rect is the final one at once, and the time to read a line is counted from the frame
## it is written, as before.
## Call `before`, change the box, call `write`.

var _box: Container = null
var _sheet: Control = null
# Where each line, and the paper's top edge, was drawn before the change.
var _was: Dictionary[Control, float] = {}
var _top: float = 0.0
# Whether the paper was on show then: one that was not has nowhere to come from.
var _shown: bool = false
# The frame of the change: the containers settle within it, one after another, and each time the walk is
# measured again.
var _frame: int = -1


func _init(box: Container, sheet: Control) -> void:
	_box = box
	_sheet = sheet
	_box.sort_children.connect(_settle)
	_sheet.item_rect_changed.connect(_settle)


## The box is about to change: remembers where everything on it is drawn.
func before() -> void:
	_was.clear()
	_shown = _sheet.is_visible_in_tree()
	if not _shown:
		return
	_top = _drawn_y(_sheet)
	for line: Control in _written():
		_was[line] = _drawn_y(line) + HudPop.offset_of(_sheet).y


## The box has changed: the last line in it is the new one.
func write() -> void:
	var lines: Array[Control] = _written()
	if lines.is_empty():
		return
	come_in(lines.back())
	_frame = Engine.get_process_frames()


## How a line that is new comes in, wherever it is written: from 4 px under its place, faint for two steps.
static func come_in(fresh: Control) -> void:
	HudPop.play(fresh, HudPop.SLIDE, Vector2.DOWN)
	for label: Node in fresh.get_children():
		HudShade.dim(label as CanvasItem)


func _settle() -> void:
	if not _shown or Engine.get_process_frames() != _frame:
		return
	var grown: float = maxf(_top - _sheet.global_position.y, 0.0)
	HudPop.walk(_sheet, Vector2(0.0, grown))
	for line: Control in _written():
		if _was.has(line):
			HudPop.walk(line, Vector2(0.0, _was[line] - line.global_position.y - grown))


func _written() -> Array[Control]:
	var found: Array[Control] = []
	for child: Node in _box.get_children():
		if child is Control and not child.is_queued_for_deletion():
			found.append(child as Control)
	return found


static func _drawn_y(control: Control) -> float:
	return control.global_position.y + HudPop.offset_of(control).y
