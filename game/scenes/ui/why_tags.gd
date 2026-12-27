class_name WhyTags
extends Control
## por-que-se-mueve (ui-shell "Why a meter moves"): the small words beside the meters window, each on the
## line of its own row, standing out of the window's right edge on a plate as dark as it. A word comes in
## the colour of its arrow and after `FRESH_S` goes quiet, so it is read once and then only looked up; one
## that says what to do keeps its cream. MetersHud says which word each row has and where the rows are; the
## plates touch, so two rows' words read as one piece. This control is as big as what it shows (the rest of
## the HUD keeps clear of it) and hidden with nothing to say. Drawing only.
## que-se-vea-de-lejos: in the letters of the rows it stands beside (Letra).

const NAME: StringName = &"WhyTags"
const PLATE: StringName = &"HudPanelThin"
## Dark at each side of a word, and above and below its row.
const PAD_PX: Vector2 = Vector2(3.0, 1.0)
## The rows of a row's height over and under its letters.
const CLEAR_PX: float = 1.0
const FRESH_S: float = 5.0

## como-lo-traes: whether a window drawn over the meters lies on a rect of the parent's; RunHud sets it. A word it
## would cut is not drawn: its last letters stuck out from under a note at the top. ni-una-palabra-a-medias: it is as
## fresh when it comes back, and it is asked of the letters: the note begins at the feet of the ones on Energía's row.
var under: Callable = func(_rect: Rect2) -> bool: return false
var _labels: Dictionary[int, Label] = {}
var _colors: Dictionary[int, Color] = {}
var _ages_s: Dictionary[int, float] = {}
var _steady: Dictionary[int, bool] = {}
# The rows whose word waits under such a window.
var _waits: Dictionary[int, bool] = {}
var _rects: Array[Rect2] = []


func _init() -> void:
	name = NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Row `meter` says `text` in `color` ("" nothing); `steady`: it never goes quiet.
func say(meter: DataEnums.Meter, text: String, color: Color, steady: bool = false) -> void:
	var label: Label = _labels.get(meter)
	if label == null:
		if text.is_empty():
			return
		label = Label.new()
		label.name = "Why%d" % meter
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		# The words come from the HUD's text in this player's language already.
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_labels[meter] = label
		add_child(label)
	if label.text != text:
		label.text = text
		_ages_s[meter] = 0.0
	label.visible = not text.is_empty()
	_colors[meter] = color
	_steady[meter] = steady


## What row `meter` says now, or "".
func word_of(meter: DataEnums.Meter) -> String:
	var label: Label = _labels.get(meter)
	return label.text if label != null and label.visible else ""


## Whether row `meter` has a word that waits until it can be read whole.
func is_waiting(meter: DataEnums.Meter) -> bool:
	return _waits.get(meter, false)


## The colour it says it in.
func color_of(meter: DataEnums.Meter) -> Color:
	var label: Label = _labels.get(meter)
	return label.get_theme_color(&"font_color") if label != null else Color.TRANSPARENT


## Says nothing (a rebind to another body).
func clear() -> void:
	for meter: int in _labels:
		_labels[meter].text = ""
		_labels[meter].visible = false
	place({})


## One drawn frame.
func step(delta: float) -> void:
	for meter: int in _labels:
		if not is_waiting(meter):
			_ages_s[meter] = float(_ages_s.get(meter, 0.0)) + delta
		var quiet: bool = _ages_s[meter] >= FRESH_S and not _steady.get(meter, false)
		var color: Color = HudStyle.QUIET if quiet else _colors.get(meter, HudStyle.CREAM)
		if _labels[meter].get_theme_color(&"font_color") != color:
			_labels[meter].add_theme_color_override(&"font_color", color)


## Puts each word on its row: `rows` holds, by meter, where the row's right end is and its height, in the
## parent's coordinates. A word whose row is not on show is not drawn.
func place(rows: Dictionary[int, Rect2], letters: Letra.Size = Letra.size) -> void:
	var plates: Dictionary[int, Rect2] = {}
	var all := Rect2()
	for meter: int in _labels:
		var label: Label = _labels[meter]
		if label.text.is_empty() or not rows.has(meter):
			label.visible = false
			_waits[meter] = false
			continue
		Letra.dress(label, true, letters)
		var row: Rect2 = rows[meter]
		var plate := Rect2(row.end.x, row.position.y - PAD_PX.y, ceilf(HudStyle.text_px(label.text, label.get_theme_font(&"font"), label.get_theme_font_size(&"font_size"))) + PAD_PX.x * 2.0, row.size.y + PAD_PX.y * 2.0)
		_waits[meter] = under.call(plate.grow_individual(-PAD_PX.x, -PAD_PX.y - CLEAR_PX, -PAD_PX.x, -PAD_PX.y - CLEAR_PX))
		label.visible = not _waits[meter]
		if _waits[meter]:
			continue
		plates[meter] = plate
		all = plate if not all.has_area() else all.merge(plate)
	visible = not plates.is_empty()
	var rects: Array[Rect2] = []
	for meter: int in plates:
		var local := Rect2(plates[meter].position - all.position, plates[meter].size)
		rects.append(local)
		var label: Label = _labels[meter]
		label.position = local.position + PAD_PX
		label.size = local.size - PAD_PX * 2.0
	position = all.position
	size = all.size
	if rects != _rects:
		_rects = rects
		queue_redraw()


## The plates on show, in this control's own pixels.
func plates_shown() -> Array[Rect2]:
	return _rects.duplicate() if visible else [] as Array[Rect2]


func _draw() -> void:
	for rect: Rect2 in _rects:
		draw_style_box(get_theme_stylebox(&"panel", PLATE), rect)
