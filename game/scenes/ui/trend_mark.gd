class_name TrendMark
extends Control
## la-travesia, ui-shell "Trend marks on the meters": the 5×10 cell left of a meter's value, in the
## value column's hundreds place. It
## draws MeterTrend's mark as 5×3 pixel chevrons: none, one down, two down (stacked) or one up. The
## colour says whether the move hurts: for every meter but Calor a fall is cream, a fast fall the
## warning orange and a rise the health green; Calor is the other way round (a rise is orange, a
## fall green). It never moves or blinks, so "Reducir destellos" changes nothing here. Drawing only.

const CELL: Vector2 = Vector2(5.0, 10.0)
## One chevron: 5 px wide, 3 rows.
const CHEVRON_ROWS: int = 3
## que-se-vea-de-lejos: the same beside large letters: 7 px wide, 4 rows.
const LARGE_CELL: Vector2 = Vector2(7.0, 16.0)
const LARGE_ROWS: int = 4

## Heat is the meter where up is the bad way (set by MeterBar).
var rising_is_bad: bool = false
## The size of the letters it stands beside.
var letters: Letra.Size = Letra.Size.NORMAL
var mark: MeterTrend.Mark = MeterTrend.Mark.NONE


func _init() -> void:
	custom_minimum_size = CELL
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The cell and a chevron's rows, by the size of the letters beside it.
func cell() -> Vector2:
	return LARGE_CELL if letters == Letra.Size.LARGE else CELL


func rows() -> int:
	return LARGE_ROWS if letters == Letra.Size.LARGE else CHEVRON_ROWS


## As large as its cell beside `beside`.
func dress(beside: Letra.Size) -> void:
	letters = beside
	custom_minimum_size = cell()
	size = cell()
	queue_redraw()


## Shows `next`; redraws only on a change.
func show_mark(next: MeterTrend.Mark) -> void:
	if next == mark:
		return
	mark = next
	queue_redraw()


## The colour `shown` draws in.
func color_of(shown: MeterTrend.Mark) -> Color:
	match shown:
		MeterTrend.Mark.UP:
			return HudStyle.ORANGE if rising_is_bad else HudStyle.GREEN
		MeterTrend.Mark.DOWN:
			return HudStyle.GREEN if rising_is_bad else HudStyle.CREAM
		MeterTrend.Mark.DOWN_FAST:
			return HudStyle.ORANGE
	return Color.TRANSPARENT


## How many chevrons show (0, 1 or 2).
func chevrons() -> int:
	match mark:
		MeterTrend.Mark.NONE:
			return 0
		MeterTrend.Mark.DOWN_FAST:
			return 2
	return 1


func _draw() -> void:
	var count: int = chevrons()
	if count == 0:
		return
	var up: bool = mark == MeterTrend.Mark.UP
	var color: Color = color_of(mark)
	# One chevron sits in the middle rows; two stack with 1 px between them.
	var tall: int = rows()
	var middle: float = floorf((cell().y - 1.0) / 2.0)
	var tops: Array[float] = [middle - floorf(tall / 2.0)]
	if count > 1:
		tops = [middle - tall, middle + 1.0]
	for top: float in tops:
		for row: int in tall:
			var inset: float = float(tall - 1 - row if up else row)
			draw_rect(Rect2(inset, top + float(row), cell().x - inset * 2.0, 1.0), color)
