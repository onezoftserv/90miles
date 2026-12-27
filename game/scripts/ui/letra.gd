class_name Letra
extends RefCounted
## comodidad "Letra": the size of the words a player reads: in a run, what people say, signs and found
## texts, the libreta's card, notes, notices, prompts, speech bubbles and the run's own windows; and on a
## computer every window of the shell (FingerMenus). Large is the menus' own pixel
## font at the size it was drawn for, half as tall again as the small one and half as wide again, so a
## line may break sooner and the windows grow. The shell writes `size` from the settings; this
## screen only, never synced.

enum Size { NORMAL, LARGE }

const LABELS: Array[String] = ["Normal", "Grande"]
## The height of one row of text, by Size.
const ROW_PX: Array[float] = [10.0, 16.0]
## la-ficha-en-grande: the same in a list or a card of many rows, which stand closer.
const LIST_ROW_PX: Array[float] = [10.0, 15.0]
const LARGE_FONT_PX: int = 16
const LARGE_TAIL_PX: float = 3.0
## How far under the middle of a capital the line it is drawn on is, in each font.
const SMALL_MIDDLE_PX: float = 3.5
const LARGE_MIDDLE_PX: float = 9.0
const MENU_FONT: FontVariation = preload("res://assets/fonts/menu_font.tres")

static var size: Size = Size.NORMAL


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
	return MENU_FONT


## The font words are read in now, and its size.
static func font() -> Font:
	return MENU_FONT if is_large() else HudStyle.FONT


static func font_px() -> int:
	return LARGE_FONT_PX if is_large() else HudStyle.FONT_PX


## que-se-vea-de-lejos: where words drawn by hand (`draw_string`) stand so their capitals are in the middle of `plate`.
## The large font's letters hang over their line, the small one's sit on it.
static func base_y(plate: Rect2) -> float:
	return floorf(plate.get_center().y + (LARGE_MIDDLE_PX if is_large() else SMALL_MIDDLE_PX))


## Gives `label` the size's font, its rows as far apart as a card's, or as a list's with `in_list`; at Normal it
## goes back to its theme's. `letters` for a piece that is not in the size of now.
static func dress(label: Label, in_list: bool = false, letters: Size = size) -> void:
	var large: bool = letters == Size.LARGE
	if large == label.has_theme_font_override(&"font"):
		return
	if large:
		label.add_theme_font_override(&"font", large_font())
		label.add_theme_font_size_override(&"font_size", LARGE_FONT_PX)
		# Rows ROW_PX apart, whatever the font leaves over and under its letters.
		label.add_theme_constant_override(&"line_spacing", int((LIST_ROW_PX if in_list else ROW_PX)[Size.LARGE] - large_font().get_height(LARGE_FONT_PX)))
	else:
		label.remove_theme_font_override(&"font")
		label.remove_theme_font_size_override(&"font_size")
		label.remove_theme_constant_override(&"line_spacing")


## How wide `line` is drawn now.
static func width_px(line: String) -> float:
	return HudStyle.text_px(line, font(), font_px())


## `text` in rows at most `width` wide, broken at its spaces.
static func wrap(text: String, width: float) -> PackedStringArray:
	return HudStyle.wrap(text, width, font(), font_px())


## lo-justo: the narrowest width at which `text` takes no more rows than at `width`, and those rows.
static func snug_px(text: String, width: float) -> float:
	return HudStyle.snug_px(text, width, font(), font_px())


## lo-justo: the same for a Label that breaks its own rows: it counts the space after a row's last word.
static func label_px(text: String, width: float) -> float:
	var space: float = width_px(" ") + 1.0
	return snug_px(text, width - space) + space


static func balance(text: String, width: float) -> PackedStringArray:
	return HudStyle.balance(text, width, font(), font_px())


static func widest_px(rows: PackedStringArray) -> float:
	return HudStyle.widest_px(rows, font(), font_px())


## `text` in at most `width` pixels, ending in "…" when cut.
static func cut(text: String, width: float) -> String:
	return HudStyle.cut(text, width, font(), font_px())
