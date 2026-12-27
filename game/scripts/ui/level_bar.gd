class_name LevelBar
extends Control
## a-la-entrada: a level as ten small cells, the lit ones first, so a volume is seen before its number is
## read (Shattered Pixel Dungeon's sliders). a-la-primera: pressing a cell, or dragging along them, picks that
## level (`picked`; before the first cell, 0); the buttons beside it are for one step, and for no mouse. Its
## colours are its theme variation's, on paper and in a run's dark windows.

## A press or a drag chose `level`: whoever owns the bar applies it, and sets `level` back.
signal picked(level: int)

const PAPER: StringName = &"PaperLevel"
const CELL: Vector2 = Vector2(6.0, 9.0)
const GAP: float = 1.0
## la-vitrina: a cell's size after a row of small letters (AfterWords).
const SMALL_CELL: Vector2 = Vector2(5.0, 5.0)

var cell: Vector2 = CELL
## How many cells there are, and how many are lit.
var most: int = 10
var level: int = 0:
	set(value):
		level = clampi(value, 0, most)
		queue_redraw()


func _init() -> void:
	theme_type_variation = PAPER
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _ready() -> void:
	custom_minimum_size = Vector2((cell.x + GAP) * most + GAP, cell.y + 2.0 * GAP)


func _gui_input(event: InputEvent) -> void:
	var press := event as InputEventMouseButton
	var drag := event as InputEventMouseMotion
	if (press != null and press.pressed and press.button_index == MOUSE_BUTTON_LEFT) or (drag != null and drag.button_mask & MOUSE_BUTTON_MASK_LEFT != 0):
		var level_there: int = level_at((event as InputEventMouse).position.x)
		if level_there != level:
			picked.emit(level_there)
		accept_event()


## The level whose last cell is at `x` (this bar's pixels): 0 before the first cell.
func level_at(x: float) -> int:
	return clampi(ceili((x - GAP) / (CELL.x + GAP)), 0, most)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, custom_minimum_size), get_theme_color(&"edge"))
	for i: int in most:
		var at := Rect2(Vector2(GAP + (cell.x + GAP) * i, GAP), cell)
		var lit: bool = i < level
		draw_rect(at, get_theme_color(&"lit" if lit else &"unlit"))
		if not lit:
			# sin-fiarse-del-color: hollow, so it is not the lit one in another colour.
			draw_rect(at.grow(-1.0), get_theme_color(&"edge"))
		else:
			draw_rect(Rect2(at.position, Vector2(cell.x, 1.0)), get_theme_color(&"glint"))
			draw_rect(Rect2(at.position + Vector2(0.0, cell.y - 2.0), Vector2(cell.x, 2.0)), get_theme_color(&"shade"))


## la-vitrina: `lit` of `cells` small cells, to stand after a row of words. quien-toca-se-oye: it only shows a level, so
## the mouse goes past it.
static func small(cells: int, lit: int = 0) -> LevelBar:
	var made := LevelBar.new()
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	made.cell = SMALL_CELL
	made.most = cells
	made.level = lit
	return made
