class_name Letra
extends RefCounted
## comodidad "Letra": the size of the words a player reads in a run: what people say, signs and found
## texts, the libreta's card, notes, notices, prompts and speech bubbles. Large is the menus' own pixel
## font at the size it was drawn for: half as tall again as the small one and about as wide, so a line
## breaks where it did and only the windows grow. The shell writes `size` from the settings; this
## screen only, never synced.

enum Size { NORMAL, LARGE }

const LABELS: Array[String] = ["Normal", "Grande"]
## The height of one row of text, by Size.
const ROW_PX: Array[float] = [10.0, 16.0]
## la-ficha-en-grande: the same in a list or a card of many rows, which stand closer.
const LIST_ROW_PX: Array[float] = [10.0, 15.0]
const LARGE_FONT_PX: int = 16
const LARGE_TAIL_PX: float = 3.0
## The menu font's space is thin for a whole sentence.
const LARGE_SPACE_PX: int = 4
const MENU_FONT: FontVariation = preload("res://assets/fonts/menu_font.tres")

static var size: Size = Size.NORMAL
static var _large: FontVariation = null


static func is_large() -> bool:
	return size == Size.LARGE


## The height of one row now.
static func row_px() -> float:
	return ROW_PX[size]


## The height of one row of a list or a card now.
static func list_row_px() -> float:
	return LIST_ROW_PX[size]


## What the last row of a list or a card hangs under its own height.
static func tail_px() -> float:
	return LARGE_TAIL_PX if is_large() else 0.0


## The height of `rows` rows with nothing under them: large letters hang a little lower in their row.
static func text_px(rows: int) -> float:
	return rows * row_px() + tail_px()


static func large_font() -> FontVariation:
	if _large == null:
		_large = MENU_FONT.duplicate() as FontVariation
		_large.spacing_space = LARGE_SPACE_PX
	return _large


## Gives `label` the size's font; at Normal it goes back to its theme's.
static func dress(label: Label) -> void:
	if is_large() == label.has_theme_font_override(&"font"):
		return
	if is_large():
		label.add_theme_font_override(&"font", large_font())
		label.add_theme_font_size_override(&"font_size", LARGE_FONT_PX)
		# Rows ROW_PX apart, whatever the font leaves over and under its letters.
		label.add_theme_constant_override(&"line_spacing", int(ROW_PX[Size.LARGE] - large_font().get_height(LARGE_FONT_PX)))
	else:
		label.remove_theme_font_override(&"font")
		label.remove_theme_font_size_override(&"font_size")
		label.remove_theme_constant_override(&"line_spacing")


## How wide `line` is drawn now.
static func width_px(line: String) -> float:
	if not is_large():
		return line.length() * HudStyle.GLYPH_PX
	return ceilf(large_font().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1.0, LARGE_FONT_PX).x)


## `text` in rows at most `width` wide, broken at its spaces.
static func wrap(text: String, width: float) -> PackedStringArray:
	if not is_large():
		return HudStyle.wrap(text, floori(width / HudStyle.GLYPH_PX))
	var out := PackedStringArray()
	var row: String = ""
	for word: String in text.split(" ", false):
		var longer: String = word if row.is_empty() else "%s %s" % [row, word]
		if row.is_empty() or width_px(longer) <= width:
			row = longer
		else:
			out.append(row)
			row = word
	if not row.is_empty():
		out.append(row)
	return out
