class_name HudStyle
extends RefCounted
## The run HUD's colours and font in one place (inventory-hud design D1; hud-window-kit
## design D3), for the HUD pieces that draw, tint or measure text in code: the ring and the strip's
## slot ring, the crafting list's highlight, the prompt's progress bar, the hidden mark, the meter
## rows' steps and pulse, the teammate blocks. Every colour is a master palette colour, the same the
## theme (game_theme.tres) and the window kit (tools/art/ui_kit.json) use; a palette change goes to
## all three in one commit.

## The selection's sun yellow (#fbf236): the selected slot, the highlighted row, a filling ring or
## bar, focused text.
const SUN: Color = Color(0.98431373, 0.94901961, 0.21176471)
## The HUD's cream text colour (#ffedde).
const CREAM: Color = Color(1.0, 0.92941176, 0.87058824)
## An empty ring's or bar's track (#3f3f74), opaque and on the palette.
const TRACK: Color = Color(0.24705882, 0.24705882, 0.45490196)
## con-su-dibujo: the bar under a list's highlighted row (#306082).
const BAR: Color = Color(0.18823529, 0.37647059, 0.50980392)
## The dark outline under counts and marks, and the dark window's fill (#222034).
const OUTLINE: Color = Color(0.13333333, 0.1254902, 0.20392157)
## The alert red (#d95763): a critical meter, "Sangrando", "Cayó", "Murió", a lost slice. 4.15:1
## on the dark window, so only for short alert words and pulsing values (ui-shell "Readable HUD and
## menu text").
const ALERT: Color = Color(0.85098039, 0.34117647, 0.38823529)
## The warning orange (#df7126): a meter at its warning step, a tool's last use. 4.93:1 on the dark
## window.
const ORANGE: Color = Color(0.8745098, 0.44313725, 0.14901961)
## con-su-dibujo: the quieter grey (#9badb7; 6.9:1 on the dark window) of what is good to know and nothing more: a
## card's notes.
const QUIET: Color = Color(0.60784314, 0.67843137, 0.71764706)
## The health green (#6abe30, the Salud ramp's base; 7.5:1 on the dark window): a meter rising, a
## reached stop's land mark (la-travesia).
const GREEN: Color = Color(0.41568627, 0.74509804, 0.18823529)
## letra-propia: the HUD's font, the theme's default, at the size it is drawn for. Its letters are as wide
## as each needs, so a line is measured in pixels, never counted in letters.
const FONT: Font = preload("res://assets/fonts/NoventaChica.ttf")
const FONT_PX: int = 8
const DOT: String = "·"
## letra-entera: the height of one row of the HUD's font in a thin window (two rows show in 20).
const ROW_PX: float = 10.0
const ELLIPSIS: String = "…"
## lo-justo: the room a window as wide as its words leaves at each end of them.
const WORDS_PAD: float = 4.0
const SNUG_KEPT: int = 128
## con-ojos-frescos: how long a paragraph's last row is at least, of the width it has, and by how much that width
## is narrowed until it is (see `kept_px`).
const LAST_ROW_LEAST: float = 0.25
const KEPT_STEP_PX: float = 4.0

## lo-justo: the widths `snug_px` has worked out, by text, width and size.
static var _snug: Dictionary[Array, float] = {}


## telefono-humilde: `label`'s words in `colour`. An override tells the label its theme changed, the same colour
## again too, and it measures and draws its words anew: so only a colour it does not have yet.
static func paint(label: Label, colour: Color) -> void:
	if not label.has_theme_color_override(&"font_color") or label.get_theme_color(&"font_color") != colour:
		label.add_theme_color_override(&"font_color", colour)


## telefono-humilde: `label`'s words in the theme's own colour again.
static func unpaint(label: Label) -> void:
	if label.has_theme_color_override(&"font_color"):
		label.remove_theme_color_override(&"font_color")


## letra-propia: how wide `line` is drawn, in the HUD's font unless told another.
static func text_px(line: String, font: Font = FONT, font_px: int = FONT_PX) -> float:
	return ceilf(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_px).x)


## letra-entera: `text` in rows at most `width` pixels wide, broken at its spaces (a longer word is cut).
## A thin row that holds a line too long for it shows these rows one under the other instead of cutting
## the line's ends. letra-propia: a key's name in brackets ("[Cruz ↑]") is one word, so its key cap is
## never broken in two.
static func wrap(text: String, width: float, font: Font = FONT, font_px: int = FONT_PX) -> PackedStringArray:
	var out := PackedStringArray()
	if width <= 0.0:
		return out
	var row: String = ""
	for word: String in words_of(text):
		var longer: String = word if row.is_empty() else "%s %s" % [row, word]
		if text_px(longer, font, font_px) <= width:
			row = longer
			continue
		if not row.is_empty():
			out.append(row)
		while text_px(word, font, font_px) > width:
			var held: int = maxi(_fitting(word, width, font, font_px), 1)
			if held >= word.length():
				break
			out.append(word.left(held))
			word = word.substr(held)
		row = word
	if not row.is_empty():
		out.append(row)
	return out


## lo-justo: the narrowest width at which `text` takes no more rows than it does at `width`: a line of
## one row is as wide as its words, and a longer one breaks into even rows, so no row is left with one
## short word. A line break in `text` stays one. Kept for each text, since some windows ask every frame.
static func snug_px(text: String, width: float, font: Font = FONT, font_px: int = FONT_PX) -> float:
	var key: Array = [text, width, font_px, font.get_instance_id()]
	if _snug.has(key):
		return _snug[key]
	var most: int = _row_count(text, width, font, font_px)
	var low: int = 1
	for paragraph: String in text.split("\n"):
		for word: String in words_of(paragraph):
			low = maxi(low, int(text_px(word, font, font_px)))
	var high: int = 0
	for paragraph: String in text.split("\n"):
		for row: String in HudStyle.wrap(paragraph, width, font, font_px):
			high = maxi(high, int(text_px(row, font, font_px)))
	low = mini(low, high)
	while low < high:
		var middle: int = (low + high) / 2
		if _row_count(text, middle, font, font_px) <= most:
			high = middle
		else:
			low = middle + 1
	if _snug.size() >= SNUG_KEPT:
		_snug.clear()
	_snug[key] = float(high)
	return float(high)


## lo-justo: `text` in the rows it takes at `width`, all about as long.
static func balance(text: String, width: float, font: Font = FONT, font_px: int = FONT_PX) -> PackedStringArray:
	return HudStyle.wrap(text, snug_px(text, width, font, font_px), font, font_px)


## con-ojos-frescos: `label`, whose words are in it already, as wide as they need when it may be `width` wide: its
## rows come out about as long as each other, in the label's own letters, and none holds one short word.
static func even(label: Label, width: float) -> void:
	label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else Control.SIZE_SHRINK_BEGIN
	var edges: float = label.get_theme_stylebox(&"normal").get_minimum_size().x
	var room: float = width - edges - _space_px(label)
	label.custom_minimum_size.x = snug_px(_words_in(label), room, label.get_theme_font(&"font"), label.get_theme_font_size(&"font_size")) + width - room


## a-las-claras: how many rows `text` would take in `label` if it may be `width` wide.
static func rows_in(label: Label, text: String, width: float) -> int:
	var edges: float = label.get_theme_stylebox(&"normal").get_minimum_size().x
	return _row_count(text, width - edges - _space_px(label), label.get_theme_font(&"font"), label.get_theme_font_size(&"font_size"))


## con-ojos-frescos: how much of `width` `text` takes so that no paragraph of it ends in a row shorter than
## LAST_ROW_LEAST of the others: all of it, unless a last row holds one short word.
static func kept_px(text: String, width: float, font: Font = FONT, font_px: int = FONT_PX) -> float:
	var least: float = snug_px(text, width, font, font_px)
	var wide: float = width
	while wide > least and not _ends_well(text, wide, font, font_px):
		wide -= KEPT_STEP_PX
	return maxf(wide, least)


static func _ends_well(text: String, width: float, font: Font, font_px: int) -> bool:
	for paragraph: String in text.split("\n"):
		var rows: PackedStringArray = HudStyle.wrap(paragraph, width, font, font_px)
		if rows.size() > 1 and text_px(rows[-1], font, font_px) < width * LAST_ROW_LEAST:
			return false
	return true


## con-ojos-frescos: `label` keeps the width its window gives it, and its words `kept_px` of that, whatever is
## written in it from now on. To be asked once for each label.
static func keep_rows(label: Label) -> void:
	label.draw.connect(_keep_rows.bind(label), CONNECT_DEFERRED)


static func _keep_rows(label: Label) -> void:
	var words: String = _words_in(label)
	var font: Font = label.get_theme_font(&"font")
	var font_px: int = label.get_theme_font_size(&"font_size")
	var now: Array = [words, label.size.x, label.theme_type_variation, font_px]
	if label.get_meta(&"kept", []) == now:
		return
	label.set_meta(&"kept", now)
	if label.has_meta(&"kept_box"):
		label.remove_meta(&"kept_box")
		label.remove_theme_stylebox_override(&"normal")
	var room: float = label.size.x - label.get_theme_stylebox(&"normal").get_minimum_size().x - _space_px(label)
	if words.is_empty() or room <= 0.0:
		return
	# A last row that ends in the pixels of that space fits the label, which counts none after its last word.
	if label.get_line_count() < _row_count(words, room, font, font_px):
		return
	var free: float = floorf(room - kept_px(words, room, font, font_px))
	if free <= 0.0:
		return
	var box := label.get_theme_stylebox(&"normal").duplicate() as StyleBox
	var left: float = floorf(free / 2.0) if label.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else 0.0
	box.content_margin_left = box.get_margin(SIDE_LEFT) + left
	box.content_margin_right = box.get_margin(SIDE_RIGHT) + free - left
	label.set_meta(&"kept_box", true)
	label.add_theme_stylebox_override(&"normal", box)


static func _words_in(label: Label) -> String:
	return label.text if label.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED else label.atr(label.text)


# What a Label counts after a row's last word.
static func _space_px(label: Label) -> float:
	return text_px(" ", label.get_theme_font(&"font"), label.get_theme_font_size(&"font_size")) + 1.0


## lo-justo: how wide the widest of `rows` is drawn.
static func widest_px(rows: PackedStringArray, font: Font = FONT, font_px: int = FONT_PX) -> float:
	var widest: float = 0.0
	for row: String in rows:
		widest = maxf(widest, text_px(row, font, font_px))
	return widest


static func _row_count(text: String, width: float, font: Font, font_px: int) -> int:
	var rows: int = 0
	for paragraph: String in text.split("\n"):
		rows += maxi(HudStyle.wrap(paragraph, width, font, font_px).size(), 1)
	return rows


## letra-propia: `text` in at most `width` pixels, ending in "…" when cut.
static func cut(text: String, width: float, font: Font = FONT, font_px: int = FONT_PX) -> String:
	if text_px(text, font, font_px) <= width:
		return text
	var room: float = width - text_px(ELLIPSIS, font, font_px)
	if room < 0.0:
		return ""
	return text.left(_fitting(text, room, font, font_px)).strip_edges(false, true) + ELLIPSIS


## What opens a word that a Label never starts a row with, even after a space ("¡Me cagó! ...Bueno").
const NEVER_FIRST: String = ".,;:!?)]"


## The words of `text`, a bracketed key's name whole and (cada-letrero-en-su-sitio) as a Label breaks them:
## counted as breaking where it never does, "me! ...Well" left a last row of one short word. lo-chiquito: a short
## aside ("(cabían 6)") is whole too, and the dot between two things stays with the first, so no row starts with it.
static func words_of(text: String) -> PackedStringArray:
	var words := PackedStringArray()
	for word: String in text.split(" ", false):
		var last: int = words.size() - 1
		if last >= 0 and ((words[last].rfind("[") > words[last].rfind("]") and text.find("]") >= 0) or NEVER_FIRST.contains(word[0])):
			words[last] += " " + word
		elif last >= 0 and (word == DOT or (words[last].begins_with("(") and not words[last].contains(" ") and not words[last].contains(")") and word.contains(")"))):
			words[last] += " " + word
		else:
			words.append(word)
	return words


# How many of `text`'s first letters fit `width`.
static func _fitting(text: String, width: float, font: Font, font_px: int) -> int:
	var low: int = 0
	var high: int = text.length()
	while low < high:
		var middle: int = (low + high + 1) / 2
		if text_px(text.left(middle), font, font_px) <= width:
			low = middle
		else:
			high = middle - 1
	return low
