class_name FingerChecks
extends RefCounted
## a-la-medida-del-dedo: whether a finger can use what a screen shows: `slips` says what is too low, off
## the picture or its window, on top of something else, or has words that do not fit.

const PICTURE: Rect2 = Rect2(Vector2.ZERO, PhoneFit.BASE)
const HALF: float = 0.5


static func slips(screen: Control) -> PackedStringArray:
	var found := PackedStringArray()
	# What is pressed or read, and the windows; and which of them are pressed.
	var stands: Array[Control] = []
	var windows: Array[Control] = []
	for node: Node in screen.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree():
			continue
		if control is Label:
			if not (control as Label).text.strip_edges().is_empty():
				stands.append(control)
				_read(control as Label, found)
		elif _is_pressed(control):
			stands.append(control)
			_press(control, found)
		# "_focus" is the ring that Godot draws round a list which has the focus.
		elif control is PanelContainer and control.name != &"_focus":
			windows.append(control)
			_place(control, found)
	for i: int in stands.size():
		for j: int in range(i + 1, stands.size()):
			_apart(stands[i], stands[j], found)
		for window: Control in windows:
			if window.is_greater_than(stands[i]):
				_apart(window, stands[i], found)
	return found


## What shows of `control`: all of it, or what the boxes that scroll or cut it leave.
static func seen(control: Control) -> Rect2:
	var rect: Rect2 = control.get_global_rect()
	var above: Node = control.get_parent()
	while above is Control:
		if above is ScrollContainer or (above as Control).clip_contents:
			rect = rect.intersection((above as Control).get_global_rect())
		above = above.get_parent()
	return rect


## GUT writes its log in a window over the picture's upper left, where a finger's tap would land on it.
static func clear_glass(tree: SceneTree, clear: bool) -> void:
	var log_window := tree.root.get_node_or_null(^"GutRunner/GutLayer") as CanvasLayer
	if log_window != null:
		log_window.visible = not clear


## un-momentico: waits until nothing covers the phone's picture: what was asked for is loaded.
static func loaded(frame: PhoneFrame) -> void:
	for turn: int in 900:
		await frame.get_tree().process_frame
		if turn > LoadWait.PICTURES and not frame.shell.load_wait.is_up():
			break
	for turn: int in 2:
		await frame.get_tree().process_frame


static func named(control: Control) -> String:
	var words: String = control.text if control is Button or control is Label else ""
	return "%s \"%s\"" % [control.name, words.left(24).replace("\n", " ")]


static func _is_pressed(control: Control) -> bool:
	return control is BaseButton or control is LineEdit


# Neither may stand on the other, unless one is a part of the other.
static func _apart(one: Control, other: Control, found: PackedStringArray) -> void:
	if one.is_ancestor_of(other) or other.is_ancestor_of(one):
		return
	var over: Rect2 = seen(one).intersection(seen(other))
	if over.size.x > HALF and over.size.y > HALF:
		found.append("%s is over %s" % [named(one), named(other)])


static func _press(control: Control, found: PackedStringArray) -> void:
	if minf(control.size.x, control.size.y) < FingerMenus.row_px() - HALF:
		found.append("%s is %.0f by %.0f" % [named(control), control.size.x, control.size.y])
	_place(control, found)
	var button := control as Button
	if button != null and (button.clip_text or button.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING):
		var room: float = button.size.x - button.get_theme_stylebox(&"normal").get_minimum_size().x
		_fits(button, button.text, room, found)


static func _read(label: Label, found: PackedStringArray) -> void:
	_place(label, found)
	if label.get_visible_line_count() < label.get_line_count():
		found.append("%s shows %d of %d rows" % [named(label), label.get_visible_line_count(), label.get_line_count()])
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF and (label.clip_text or label.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING):
		_fits(label, label.text, label.size.x, found)


static func _fits(control: Control, words: String, room: float, found: PackedStringArray) -> void:
	var font: Font = control.get_theme_font(&"font")
	for row: String in (control.atr(words)).split("\n"):
		if font.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, control.get_theme_font_size(&"font_size")).x > room + HALF:
			found.append("%s loses its end" % named(control))
			return


# Inside the picture and its own window, or inside a box that scrolls and stands in them itself.
static func _place(control: Control, found: PackedStringArray) -> void:
	var rect: Rect2 = control.get_global_rect()
	var in_window: bool = false
	var above: Node = control.get_parent()
	while above is Control:
		var box: Rect2 = (above as Control).get_global_rect()
		if above is ScrollContainer:
			if rect.position.x < box.position.x - HALF or rect.end.x > box.end.x + HALF:
				found.append("%s is wider than what scrolls it" % named(control))
			if box.size.y < FingerMenus.row_px() * 2.0:
				found.append("%s scrolls in %.0f pixels" % [named(control), box.size.y])
			rect = box
		elif ((above is PanelContainer and not in_window) or (above as Control).clip_contents) and not box.grow(HALF).encloses(rect):
			found.append("%s runs out of %s" % [named(control), above.name])
		in_window = in_window or above is PanelContainer
		above = above.get_parent()
	if not PICTURE.grow(HALF).encloses(rect):
		found.append("%s is off the picture: %s" % [named(control), str(rect)])
