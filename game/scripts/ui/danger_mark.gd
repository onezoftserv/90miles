class_name DangerMark
extends Control
## la-pantalla-responde (crossing "A called danger is marked", design D5): what tells a danger's line
## from the news. While a danger that asks something has the crossing's row, the row's window has the
## alert red for its edge, and at the end on the side to row a red flag holds three chevrons that walk
## that way, one lit at a time: 6 steps a second, 10 in the last LAST_S before it lands. The words' room
## is never taken: with none left inside the window the flag stands just outside it. "Reducir destellos"
## lights the three and holds them still. It draws only when its step changes and rests while no danger is
## called.

const CHEVRONS: int = 3
## One chevron: 5 px wide and 7 tall, its point on the side to row, and from one to the next.
const CHEVRON_SIZE: Vector2 = Vector2(5.0, 7.0)
const STRIDE_PX: float = 7.0
## The flag: from its ends to the chevrons, and the least room the words keep.
const INSET_PX: float = 4.0
const WORDS_GAP_PX: float = 4.0
const STEPS_PER_S: float = 6.0
const LAST_STEPS_PER_S: float = 10.0
const LAST_S: float = 1.5
const LIT: Color = HudStyle.SUN
const DIM: Color = HudStyle.OUTLINE
const EDGE: Color = HudStyle.ALERT

## The side to row: 1 east, -1 west, 0 for a danger with no way round it.
var way: int = 0
var _due_in_s: float = INF
var _words_px: float = 0.0
# How many steps the chevrons have walked, with its fraction.
var _walked: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## A danger has the row in `rect`: the side to row, the seconds until it lands and how wide the words
## are. Called every frame it does.
func tell(rect: Rect2, side: int, due_in_s: float, words_px: float) -> void:
	_due_in_s = due_in_s
	if visible and side == way and position == rect.position and size == rect.size and words_px == _words_px:
		return
	if not visible or side != way:
		_walked = 0.0
	way = side
	_words_px = words_px
	position = rect.position
	size = rect.size
	visible = true
	set_process(way != 0)
	queue_redraw()


## No danger has the row.
func hush() -> void:
	if visible:
		visible = false
		set_process(false)


func _process(delta: float) -> void:
	step(delta)


## One frame of the chevrons' walk.
func step(delta: float) -> void:
	if not visible or way == 0 or HurtCues.reduce_flashes:
		return
	var before: int = lit()
	_walked += delta * (LAST_STEPS_PER_S if _due_in_s < LAST_S else STEPS_PER_S)
	if lit() != before:
		queue_redraw()


## Which chevron is lit, 0 the innermost.
func lit() -> int:
	return posmod(floori(_walked + 0.01), CHEVRONS)


## How wide the flag is.
static func flag_px() -> float:
	return STRIDE_PX * float(CHEVRONS - 1) + CHEVRON_SIZE.x + 2.0 * INSET_PX


## The flag's box in the window's own coordinates; empty with no side to row.
func flag() -> Rect2:
	if way == 0:
		return Rect2()
	var wide: float = flag_px()
	var inside: bool = (size.x - _words_px) * 0.5 >= wide + WORDS_GAP_PX
	var inner: float = size.x - wide if inside else size.x
	return Rect2(inner if way > 0 else size.x - inner - wide, 0.0, wide, size.y)


## Each chevron's box, the innermost first; empty with no side to row.
func chevrons() -> Array[Rect2]:
	var boxes: Array[Rect2] = []
	if way == 0:
		return boxes
	var box: Rect2 = flag()
	var top: float = floorf((size.y - CHEVRON_SIZE.y) * 0.5)
	for index: int in CHEVRONS:
		var in_px: float = INSET_PX + STRIDE_PX * float(index)
		boxes.append(Rect2(Vector2(box.position.x + in_px if way > 0 else box.end.x - in_px - CHEVRON_SIZE.x, top), CHEVRON_SIZE))
	return boxes


func _draw() -> void:
	draw_rect(Rect2(Vector2(0.5, 0.5), size - Vector2.ONE), EDGE, false, 1.0)
	if way == 0:
		return
	draw_rect(flag(), EDGE)
	var boxes: Array[Rect2] = chevrons()
	for index: int in boxes.size():
		_draw_chevron(boxes[index], LIT if HurtCues.reduce_flashes or index == lit() else DIM)


# A chevron two pixels thick, row by row, so it stays on whole pixels.
func _draw_chevron(box: Rect2, color: Color) -> void:
	var middle: int = int(box.size.y) / 2
	for row: int in int(box.size.y):
		var out: float = float(middle - absi(row - middle))
		draw_rect(Rect2(box.position.x + out if way > 0 else box.end.x - out - 2.0, box.position.y + float(row), 2.0, 1.0), color)
