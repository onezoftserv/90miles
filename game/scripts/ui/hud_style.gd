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
## The dark outline under counts and marks, and the dark window's fill (#222034).
const OUTLINE: Color = Color(0.13333333, 0.1254902, 0.20392157)
## The alert red (#d95763): a critical meter, "Sangrando", "Caído", "Muerto", a lost slice. 4.15:1
## on the dark window, so only for short alert words and pulsing values (ui-shell "Readable HUD and
## menu text").
const ALERT: Color = Color(0.85098039, 0.34117647, 0.38823529)
## The warning orange (#df7126): a meter at its warning step, a tool's last use. 4.93:1 on the dark
## window.
const ORANGE: Color = Color(0.8745098, 0.44313725, 0.14901961)
## The health green (#6abe30, the Salud ramp's base; 7.5:1 on the dark window): a meter rising, a
## reached stop's land mark (la-travesia).
const GREEN: Color = Color(0.41568627, 0.74509804, 0.18823529)
## letra-propia: the HUD's font, the theme's default, at the size it is drawn for. Its letters are as wide
## as each needs, so a line is measured in pixels, never counted in letters.
const FONT: Font = preload("res://assets/fonts/NoventaChica.ttf")
const FONT_PX: int = 8
## letra-entera: the height of one row of the HUD's font in a thin window (two rows show in 20).
const ROW_PX: float = 10.0
const ELLIPSIS: String = "…"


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


## letra-propia: `text` in at most `width` pixels, ending in "…" when cut.
static func cut(text: String, width: float, font: Font = FONT, font_px: int = FONT_PX) -> String:
	if text_px(text, font, font_px) <= width:
		return text
	var room: float = width - text_px(ELLIPSIS, font, font_px)
	if room < 0.0:
		return ""
	return text.left(_fitting(text, room, font, font_px)).strip_edges(false, true) + ELLIPSIS


## The words of `text`, a bracketed key's name whole.
static func words_of(text: String) -> PackedStringArray:
	var words := PackedStringArray()
	for word: String in text.split(" ", false):
		var last: int = words.size() - 1
		if last >= 0 and words[last].rfind("[") > words[last].rfind("]") and text.find("]") >= 0:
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
