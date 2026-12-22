class_name FingerChecks
extends RefCounted
## a-la-medida-del-dedo: whether a finger can use what a screen shows: `slips` says what is too low, off
## the picture, on top of something else, or has words that do not fit.

const PICTURE: Rect2 = Rect2(Vector2.ZERO, PhoneFit.BASE)
const HALF: float = 0.5


static func slips(screen: Control) -> PackedStringArray:
	var found := PackedStringArray()
	var pressed: Array[Control] = []
	for node: Node in screen.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree():
			continue
		if control is Label:
			_read(control as Label, found)
		elif control is BaseButton or control is LineEdit:
			pressed.append(control)
			_press(control, found)
		elif control is PanelContainer:
			_place(control, found)
	for i: int in pressed.size():
		for j: int in range(i + 1, pressed.size()):
			var over: Rect2 = seen(pressed[i]).intersection(seen(pressed[j]))
			if over.size.x > HALF and over.size.y > HALF:
				found.append("%s is over %s" % [named(pressed[i]), named(pressed[j])])
	return found


## What shows of `control`: all of it, or what the boxes that scroll it leave.
static func seen(control: Control) -> Rect2:
	var rect: Rect2 = control.get_global_rect()
	var above: Node = control.get_parent()
	while above is Control:
		if above is ScrollContainer:
			rect = rect.intersection((above as Control).get_global_rect())
		above = above.get_parent()
	return rect


## GUT writes its log in a window over the picture's upper left, where a finger's tap would land on it.
static func clear_glass(tree: SceneTree, clear: bool) -> void:
	var log_window := tree.root.get_node_or_null(^"GutRunner/GutLayer") as CanvasLayer
	if log_window != null:
		log_window.visible = not clear


static func named(control: Control) -> String:
	var words: String = control.text if control is Button or control is Label else ""
	return "%s \"%s\"" % [control.name, words.left(24).replace("\n", " ")]


static func _press(control: Control, found: PackedStringArray) -> void:
	if minf(control.size.x, control.size.y) < FingerMenus.TALL - HALF:
		found.append("%s is %.0f by %.0f" % [named(control), control.size.x, control.size.y])
	_place(control, found)
	var button := control as Button
	if button != null and button.clip_text:
		var box := button.get_theme_stylebox(&"normal")
		var wide: float = button.get_theme_font(&"font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size(&"font_size")).x
		if wide > button.size.x - box.get_minimum_size().x + HALF:
			found.append("%s loses its end" % named(button))


static func _read(label: Label, found: PackedStringArray) -> void:
	if label.text.strip_edges().is_empty():
		return
	_place(label, found)
	if label.get_visible_line_count() < label.get_line_count():
		found.append("%s shows %d of %d rows" % [named(label), label.get_visible_line_count(), label.get_line_count()])


# Inside the picture, or inside a box that scrolls and stands in it itself.
static func _place(control: Control, found: PackedStringArray) -> void:
	var rect: Rect2 = control.get_global_rect()
	var above: Node = control.get_parent()
	while above is Control:
		if above is ScrollContainer:
			var box: Rect2 = (above as Control).get_global_rect()
			if rect.position.x < box.position.x - HALF or rect.end.x > box.end.x + HALF:
				found.append("%s is wider than what scrolls it" % named(control))
			if box.size.y < FingerMenus.TALL * 2.0:
				found.append("%s scrolls in %.0f pixels" % [named(control), box.size.y])
			rect = box
		above = above.get_parent()
	if not PICTURE.grow(HALF).encloses(rect):
		found.append("%s is off the picture: %s" % [named(control), str(rect)])
