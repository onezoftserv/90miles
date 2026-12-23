class_name AfterWords
extends RefCounted
## la-vitrina: something small drawn after the first row of a label's words, as long as there is room for it: the
## cells of a level, the count of a list, a rule to the paper's end. The label keeps its text, its place and its
## size; what stands after the words goes where they end each time they change, and away when they fill the row.
## Drawing only. The same with exactly one player offline.

const GAP_PX: float = 6.0


## Puts `what` after `label`'s first row; it `fills` what is left of it, or keeps its own width.
static func put(label: Label, what: Control, fills: bool = false) -> void:
	what.mouse_filter = Control.MOUSE_FILTER_IGNORE
	what.hide()
	label.add_child(what)
	var place: Callable = func() -> void: _place(label, what, fills)
	# A label is drawn again whenever its words, its letters or its size change.
	label.draw.connect(place, CONNECT_DEFERRED)


static func _place(label: Label, what: Control, fills: bool) -> void:
	if not is_instance_valid(label) or not is_instance_valid(what) or not label.is_inside_tree():
		return
	var first: Rect2 = first_row(label)
	var wide: float = what.get_combined_minimum_size().x
	var left: float = first.end.x + GAP_PX
	var room: float = label.size.x - left
	what.visible = first.size.x > 0.0 and room >= maxf(wide, 1.0)
	if not what.visible:
		return
	var tall: float = what.get_combined_minimum_size().y
	what.position = Vector2(left, first.position.y + floorf((first.size.y - tall) / 2.0))
	what.size = Vector2(room if fills else wide, tall)


## Where the first row of `label`'s words is drawn; no width when there are none.
static func first_row(label: Label) -> Rect2:
	var text: String = label.text if label.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED else label.atr(label.text)
	if text.is_empty() or label.get_line_count() == 0:
		return Rect2()
	var found := Rect2()
	for i: int in text.length():
		if text[i] == "\n":
			break
		var letter: Rect2 = label.get_character_bounds(i)
		if letter.size == Vector2.ZERO:
			continue
		if found.size == Vector2.ZERO:
			found = letter
		elif letter.position.y > found.position.y + 1.0:
			break
		elif text[i] != " ":
			found = found.merge(letter)
	return found
