class_name GlassPicture
extends Control
## el-cristal-explicado: "Controles" on a phone. The player's own glass, small, with every button of play where
## it is on it and what it does beside it. It is drawn from the buttons that are really there (TouchControls),
## so a phone with bars at its sides and one without each see theirs. FingerMenus puts it in the card in the
## place of the list of keys, and PhoneFrame gives it the glass.

## Which row of the card (ControlsCard.ROWS) says what a button does.
const SAYS: Dictionary[StringName, StringName] = {
	&"menu": &"pause", &"map": &"map", &"rest": &"rest", &"chat": &"quick_chat", &"card": &"item_card",
	&"give": &"give_item", &"attack": &"attack", &"crouch": &"crouch", &"hand": &"interact", &"use": &"use_item",
}
## The words of a button stand in a column, on a row this far under its middle, so that no line crosses another
## button. A second number is where the line turns up or down to it, from its middle. In units (PhoneFit).
const ROWS_WITH_BARS: Dictionary[StringName, Array] = {
	&"menu": [0.0], &"map": [0.0], &"rest": [0.0],
	&"chat": [0.0], &"card": [0.0], &"give": [0.0], &"attack": [-17.0], &"crouch": [0.0], &"hand": [-15.0], &"use": [4.0],
}
const ROWS_WITH_NO_BARS: Dictionary[StringName, Array] = {
	&"menu": [-23.0, 0.0], &"rest": [0.0], &"chat": [0.0], &"map": [18.0, -15.0],
	&"card": [0.0], &"give": [-14.0], &"attack": [-34.0, -19.0], &"crouch": [0.0], &"use": [-6.0], &"hand": [7.0],
}
const WALKS: String = "Moverse"
const RUNS: String = "Fuera del aro: correr"
## Each this far over and under the middle of the stick, or as far as their letters need.
const STICK_ROW: float = 13.0
## The button that a tap and a held finger use for two things.
const CHATS: String = "Señalar; dejando el dedo, chat rápido"
const TAPS: String = "Lo demás se toca ahí mismo: una casilla de la bolsa, la fila de una lista, el aviso sobre una cosa."
## Where those words go: under the first rows, off the columns.
const TAPS_WITH_BARS: Rect2 = Rect2(300.0, 46.0, 320.0, 124.0)
const TAPS_WITH_NO_BARS: Rect2 = Rect2(16.0, 158.0, 316.0, 102.0)
## la-zurda: the map's words are at that side then.
const TAPS_WITH_NO_BARS_TURNED: Rect2 = Rect2(308.0, 182.0, 316.0, 78.0)
## An almost square screen has this much night over the picture, where the words have all its width.
const OVER_ENOUGH: float = 40.0
## From a button to where the column of words begins, and from the words to their line.
const OFF: float = 14.0
const LINE_GAP: float = 3.0
const SLOTS: int = 12

const BODY: Color = Color(0.08627451, 0.08235294, 0.14117647)
const LINE: Color = Color(HudStyle.CREAM, 0.6)
const CORNER: int = 10

## The glass that is explained.
var glass: TouchControls = null
## The card whose rows say what each button does.
var card: ControlsCard = null
# Each button's words, and the ones that are not a button's.
var _words: Dictionary[StringName, Label] = {}
# The row that each button's words are on, in units.
var _at: Dictionary[StringName, float] = {}
var _walks: Label = null
var _runs: Label = null
var _taps: Label = null
var _fit: PhoneFit = null
var _asked: bool = false
# From the small glass's units to this picture's pixels.
var _px: float = 1.0
var _from: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_walks = _label(WALKS)
	_runs = _label(RUNS)
	_taps = _label(TAPS)
	_taps.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_taps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_taps.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	resized.connect(ask)
	ask()


## The card changed what it says, or this its size: both are read again once, after the last of them.
func ask() -> void:
	if not _asked:
		_asked = true
		_read.call_deferred()


## What is said of `id`, or "" for a button that is not on this glass.
func words_of(id: StringName) -> String:
	return _words[id].text if _words.has(id) else ""


## Where `id` is drawn, in this picture's pixels.
func place_of(id: StringName) -> Vector2:
	return _from + glass.button(id).center * _px


# The phone was turned round: its buttons moved.
func _process(_delta: float) -> void:
	if glass != null and glass.fit != _fit:
		ask()


func _read() -> void:
	_asked = false
	if glass == null or card == null or not is_inside_tree():
		return
	_fit = glass.fit
	_px = minf(size.x / _fit.size().x, size.y / _fit.size().y)
	_from = ((size - _fit.size() * _px) / 2.0).floor()
	for label: Label in _words.values():
		remove_child(label)
		label.queue_free()
	_words.clear()
	for id: StringName in SAYS:
		if card.shown.has(SAYS[id]):
			_words[id] = _label(_said(id))
			_fold(_words[id], _is_left(id))
	_spread()
	for id: StringName in _words:
		_stand(_words[id], _at[id], id)
	_stand(_walks, glass.stick_rest().y - _stick_row())
	_stand(_runs, glass.stick_rest().y + _stick_row())
	var free: Rect2 = TAPS_WITH_BARS if _fit.has_bars() else TAPS_WITH_NO_BARS
	if glass.left_handed:
		free = Rect2(_fit.size().x - free.end.x, free.position.y, free.size.x, free.size.y) if _fit.has_bars() else TAPS_WITH_NO_BARS_TURNED
	if _fit.over_picture() >= OVER_ENOUGH:
		var under: float = _at[&"menu"] - _words[&"menu"].size.y / (2.0 * _px)
		free = Rect2(OFF, LINE_GAP, _fit.size().x - OFF * 2.0, under - LINE_GAP * 2.0)
	elif not _fit.has_bars():
		free.position.y += _fit.over_picture()
		# Under the words that reach over to that side.
		var beside: StringName = &"map" if glass.left_handed else &"chat"
		if _words.has(beside):
			var foot: float = _at[beside] + _words[beside].size.y / (2.0 * _px) + LINE_GAP
			free = Rect2(free.position.x, maxf(free.position.y, foot), free.size.x, free.end.y - maxf(free.position.y, foot))
	# By its edges: words that wrap ask for more height than they will have until their first frame.
	var at := Rect2((_from + free.position * _px).floor(), (free.size * _px).floor())
	_taps.offset_left = at.position.x
	_taps.offset_top = at.position.y
	_taps.offset_right = at.end.x
	_taps.offset_bottom = at.end.y
	queue_redraw()


func _said(id: StringName) -> String:
	var row: String = card.shown[SAYS[id]][0]
	# "(en grupo)", from the title.
	return row.replace(Habla.t("Chat rápido"), Habla.t(CHATS)) if id == &"chat" else row


func _label(words: String) -> Label:
	var made := Label.new()
	made.text = words
	add_child(made)
	return made


# Beside its column: the words at the left begin there and those at the right end. With no `id` they are the stick's.
func _stand(label: Label, row: float, id: StringName = &"") -> void:
	label.reset_size()
	var at: float = _from.x + _column(_is_left(id)) * _px
	label.position = Vector2(at if _is_left(id) else at - label.size.x, _from.y + row * _px - label.size.y / 2.0).round()


# Words longer than what is left of the glass beside their column go in two rows: on a phone that folds it is
# almost square.
func _fold(label: Label, left: bool) -> void:
	var room: float = _fit.size().x - _column(true) if left else _column(false)
	label.reset_size()
	if label.size.x + LINE_GAP <= room * _px:
		return
	var words: PackedStringArray = label.text.split(" ")
	var best: String = label.text
	var least: float = INF
	for cut: int in range(1, words.size()):
		label.text = "%s\n%s" % [" ".join(words.slice(0, cut)), " ".join(words.slice(cut))]
		label.reset_size()
		if label.size.x < least:
			least = label.size.x
			best = label.text
	label.text = best
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_RIGHT


func _is_left(id: StringName) -> bool:
	var at: Vector2 = glass.stick_rest() if id == &"" else glass.button(id).center
	return at.x < _fit.size().x / 2.0


func _stick_row() -> float:
	return maxf(STICK_ROW, _walks.size.y / (2.0 * _px))


func _rows() -> Dictionary[StringName, Array]:
	return ROWS_WITH_BARS if _fit.has_bars() else ROWS_WITH_NO_BARS


func _row_y(id: StringName) -> float:
	return glass.button(id).center.y + float(_rows()[id][0])


# Words whose rows are closer than a letter is high make room for each other, up and down alike, so that none ends far
# from its button: a tablet's picture is smaller than its letters are used to.
func _spread() -> void:
	_at.clear()
	var ids: Array[StringName] = []
	ids.assign(_words.keys())
	ids.sort_custom(func(one: StringName, other: StringName) -> bool: return _row_y(one) < _row_y(other))
	for side: bool in [true, false]:
		var groups: Array[Array] = []
		for id: StringName in ids:
			if _is_left(id) != side:
				continue
			_words[id].reset_size()
			groups.append([id])
			while groups.size() > 1 and _top_of(groups[-1]) < _top_of(groups[-2]) + _tall(groups[-2]):
				var last: Array = groups.pop_back()
				groups[-1].append_array(last)
		for group: Array in groups:
			var at: float = _top_of(group)
			for id: StringName in group:
				_at[id] = at + _tall([id]) / 2.0
				at += _tall([id])


# How tall the words of `group` are one under another.
func _tall(group: Array) -> float:
	var tall: float = 0.0
	for id: StringName in group:
		tall += _words[id].size.y / _px
	return tall


# Where they begin for each to be, taken together, as near its row as it can.
func _top_of(group: Array) -> float:
	var sum: float = 0.0
	var over: float = 0.0
	for id: StringName in group:
		sum += _row_y(id) - over - _tall([id]) / 2.0
		over += _tall([id])
	return sum / group.size()


# Clear of every button and the stick on that side.
func _column(left: bool) -> float:
	var edge: float = 0.0 if left else _fit.size().x
	if _is_left(&"") == left:
		edge = glass.stick_rest().x + TouchControls.STICK_RADIUS * (1.0 if left else -1.0)
	for id: StringName in SAYS:
		var made: TouchButton = glass.button(id)
		if _is_left(id) == left:
			edge = maxf(edge, made.center.x + made.radius) if left else minf(edge, made.center.x - made.radius)
	return edge + OFF if left else edge - OFF


func _draw() -> void:
	if glass == null or _fit == null:
		return
	var body := StyleBoxFlat.new()
	body.bg_color = BODY
	body.border_color = HudStyle.QUIET
	body.set_border_width_all(2)
	body.set_corner_radius_all(CORNER)
	draw_style_box(body, Rect2(_from, _fit.size() * _px))
	var view := Rect2(_from + Vector2(_fit.bar() * _px, 2.0), Vector2(PhoneFit.BASE.x * _px, _fit.size().y * _px - 4.0))
	if _fit.has_bars():
		draw_rect(view, HudStyle.BAR.darkened(0.45))
	_draw_bag()
	_draw_points(_line(_walks, glass.stick_rest() + Vector2(0.0, -_stick_row()), glass.stick_rest(), TouchControls.STICK_RADIUS))
	_draw_points(_line(_runs, glass.stick_rest() + Vector2(0.0, _stick_row()), glass.stick_rest(), TouchControls.STICK_RADIUS))
	var rest: Vector2 = _from + glass.stick_rest() * _px
	draw_circle(rest, TouchControls.STICK_RADIUS * _px, TouchControls.DISC, true, -1.0, true)
	draw_circle(rest, TouchControls.STICK_RADIUS * _px, HudStyle.CREAM, false, 1.0, true)
	draw_circle(rest, TouchControls.KNOB_RADIUS * _px, Color(HudStyle.CREAM, 0.75), true, -1.0, true)
	for id: StringName in _words:
		_draw_points(line_of(id))
	for id: StringName in _words:
		var made: TouchButton = glass.button(id)
		TouchControls.paint(self, glass.icons, id, place_of(id), made.radius * _px, 1.0, false, 1.0)


## The line of button `id`, in this picture's pixels: it passes over no other button.
func line_of(id: StringName) -> PackedVector2Array:
	var made: TouchButton = glass.button(id)
	var row: Array = _rows()[id]
	# segunda-lectura: on the other side of the glass the line turns on the button's other side too.
	var turn: float = (float(row[1]) if row.size() > 1 else NAN) * (-1.0 if glass.is_turned(id) else 1.0)
	return _line(_words[id], Vector2(made.center.x + turn, _at[id]), made.center, made.radius)


# From the words along their row to the edge of the round thing they are about, or to `turn` and up or down to it.
func _line(label: Label, turn: Vector2, center: Vector2, radius: float) -> PackedVector2Array:
	var left: bool = label.position.x > (_from.x + center.x * _px)
	var y: float = floorf(_from.y + turn.y * _px) + 0.5
	var from: float = label.position.x - LINE_GAP if left else label.position.x + label.size.x + LINE_GAP
	if is_nan(turn.x) or turn.x == center.x and absf(turn.y - center.y) < radius:
		var half: float = sqrt(maxf(0.0, radius * radius - (turn.y - center.y) * (turn.y - center.y)))
		return [Vector2(from, y), Vector2(_from.x + (center.x + (half if left else -half)) * _px, y)]
	var side: float = turn.x - center.x
	var reach: float = sqrt(maxf(0.0, radius * radius - side * side)) * signf(turn.y - center.y)
	var x: float = floorf(_from.x + turn.x * _px) + 0.5
	return [Vector2(from, y), Vector2(x, y), Vector2(x, _from.y + (center.y + reach) * _px)]


func _draw_points(points: PackedVector2Array) -> void:
	for index: int in range(1, points.size()):
		draw_line(points[index - 1], points[index], LINE, 1.0)


func _draw_bag() -> void:
	var row: Rect2 = TouchBag.row_of(SLOTS, glass.bag_room(TouchBag.TOP_PX))
	var pitch: float = (row.size.x + TouchBag.GAP_PX) / SLOTS
	var top: float = _fit.bottom() + PhoneFit.EDGE - PhoneFit.BASE.y
	for index: int in SLOTS:
		var slot := Rect2(row.position.x + _fit.bar() + index * pitch, row.position.y + top, pitch - TouchBag.GAP_PX, row.size.y)
		draw_rect(Rect2(_from + slot.position * _px, slot.size * _px).grow(-0.5), Color(HudStyle.CREAM, 0.35), false, 1.0)
