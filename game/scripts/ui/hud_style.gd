class_name HudStyle
extends RefCounted
## The run HUD's colours and glyph width in one place (inventory-hud design D1; hud-window-kit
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
## Width of one glyph of the HUD's 8 px pixel font (the theme's default font size).
const GLYPH_PX: float = 8.0
## letra-entera: the height of one row of the HUD's 8 px font in a thin window (two rows show in 20).
const ROW_PX: float = 10.0


## letra-entera: `text` in rows of at most `glyphs` glyphs, broken at its spaces (a longer word is cut),
## as the HUD's monospaced font lays it out. A thin row that holds a line too long for it shows these
## rows one under the other instead of cutting the line's ends.
static func wrap(text: String, glyphs: int) -> PackedStringArray:
	var out := PackedStringArray()
	if glyphs <= 0:
		return out
	var row: String = ""
	for word: String in text.split(" ", false):
		while word.length() > glyphs:
			if not row.is_empty():
				out.append(row)
				row = ""
			out.append(word.left(glyphs))
			word = word.substr(glyphs)
		if word.is_empty():
			continue
		if row.is_empty():
			row = word
		elif row.length() + 1 + word.length() <= glyphs:
			row += " " + word
		else:
			out.append(row)
			row = word
	if not row.is_empty():
		out.append(row)
	return out
