class_name LevelBar
extends Control
## a-la-entrada: a level as ten small cells, the lit ones first, so a volume is seen before its number is
## read (Shattered Pixel Dungeon's sliders). Only a picture: the buttons beside it change the level. Its
## colours are its theme variation's, on paper and in a run's dark windows.

const PAPER: StringName = &"PaperLevel"
const CELL: Vector2 = Vector2(6.0, 9.0)
const GAP: float = 1.0

## How many cells there are, and how many are lit.
var most: int = 10
var level: int = 0:
	set(value):
		level = clampi(value, 0, most)
		queue_redraw()


func _init() -> void:
	theme_type_variation = PAPER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _ready() -> void:
	custom_minimum_size = Vector2((CELL.x + GAP) * most + GAP, CELL.y + 2.0 * GAP)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, custom_minimum_size), get_theme_color(&"edge"))
	for i: int in most:
		var cell := Rect2(Vector2(GAP + (CELL.x + GAP) * i, GAP), CELL)
		var lit: bool = i < level
		draw_rect(cell, get_theme_color(&"lit" if lit else &"unlit"))
		if lit:
			draw_rect(Rect2(cell.position, Vector2(CELL.x, 1.0)), get_theme_color(&"glint"))
			draw_rect(Rect2(cell.position + Vector2(0.0, CELL.y - 2.0), Vector2(CELL.x, 2.0)), get_theme_color(&"shade"))
