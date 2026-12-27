class_name ScorchMarks
extends Node2D
## el-tiempo-se-ve-venir: what the bolts that fell on land leave there: a burnt spot that glows for a
## moment, two puffs of smoke that rise off it, and the spot itself, that wears away in steps. On the
## ground, under everyone's feet and in the light of the world. Drawing only: nothing stands on it, nothing
## catches fire from it and nobody is told.
## la-mar-llega-primero: a sea that comes in over it puts its embers out and washes it off, in the same steps, only
## faster.

## A bolt burnt the ground at `point` (session space).
signal ground_scorched(point: Vector2)

const CELL := Vector2(12.0, 8.0)
const SPOTS: int = 3
const EMBERS_S: float = 1.6
## The smoke: each puff's seconds, how far it rises, and when the second one starts.
const PUFFS: int = 2
const PUFF_FRAMES: int = 4
const PUFF_S: float = 1.5
const PUFF_RISE_PX: float = 14.0
const PUFF_ALPHA: float = 0.75
const PUFF_LAG_S: float = 1.2
const STEP_S: float = 1.0 / 8.0
const SMOKE_S: float = PUFF_LAG_S * (PUFFS - 1) + PUFF_S + STEP_S
## The spot's last seconds, and its alpha through them.
const WEAR_S: float = 4.0
const WEAR: PackedFloat32Array = [0.75, 0.5, 0.25]
## Seconds the sea takes to wash one off.
const WASH_S: float = 0.6

var sheet: Texture2D = null
## Seconds a spot stays.
var stays_s: float = 0.0
## The spots on show: {"point" (session space), "strike", "age_s", "washed_s" (how long the sea has been over it, or -1)}.
var spots: Array[Dictionary] = []


func _init() -> void:
	z_index = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## A bolt fell on land at `point`, drawn at `at` in this node's own space.
func add(point: Vector2, at: Vector2, strike: int) -> void:
	spots.append({"point": point, "at": at.round(), "strike": strike, "age_s": 0.0, "washed_s": -1.0})
	ground_scorched.emit(point)
	queue_redraw()


## `delta` seconds on; `under` (a point, whether the sea is drawn over it) says where the water has got to.
func step(delta: float, under: Callable = Callable()) -> void:
	if spots.is_empty():
		return
	var redraw: bool = false
	for spot: Dictionary in spots:
		var was: float = spot["age_s"]
		spot["age_s"] = was + delta
		var whole: float = share(spot)
		if float(spot["washed_s"]) >= 0.0:
			spot["washed_s"] = float(spot["washed_s"]) + delta
		elif under.is_valid() and under.call(spot["point"]):
			spot["washed_s"] = 0.0
		redraw = redraw or look(was) != look(was + delta) or share(spot) != whole
	# The smoke of one that is washed off goes on up.
	var kept: Array[Dictionary] = spots.filter(func(spot: Dictionary) -> bool: return float(spot["age_s"]) < (stays_s if share(spot) > 0.0 else SMOKE_S))
	if redraw or kept.size() != spots.size():
		queue_redraw()
	spots = kept


## What a spot `age_s` old looks like: the smoke's step while it smokes, then the wear's (it is drawn anew
## only when this changes).
func look(age_s: float) -> int:
	if age_s < SMOKE_S:
		return floori(age_s / STEP_S)
	return 1000 + roundi(100.0 * alpha(age_s))


## The burnt spot's alpha at `age_s`: whole, then worn away in steps.
func alpha(age_s: float) -> float:
	var worn: float = (age_s - (stays_s - WEAR_S)) / WEAR_S
	return 1.0 if worn < 0.0 else WEAR[mini(floori(worn * WEAR.size()), WEAR.size() - 1)]


## What is left to see of `spot`, 1 to 0: its wear, or less of it where the sea is over it.
func share(spot: Dictionary) -> float:
	var worn: float = alpha(spot["age_s"])
	var washed: float = float(spot["washed_s"]) / WASH_S
	if washed < 0.0:
		return worn
	return minf(worn, WEAR[floori(washed * WEAR.size())]) if washed < 1.0 else 0.0


func _draw() -> void:
	if sheet == null:
		return
	for spot: Dictionary in spots:
		var age_s: float = spot["age_s"]
		var at: Vector2 = spot["at"]
		_draw_cell(posmod(int(spot["strike"]), SPOTS), 0, at, share(spot))
		if age_s < EMBERS_S and float(spot["washed_s"]) < 0.0:
			_draw_cell(SPOTS, 0, at, 1.0 if age_s < EMBERS_S * 0.5 else 0.5)
	for spot: Dictionary in spots:
		for puff: int in PUFFS:
			var part: float = floorf((float(spot["age_s"]) - PUFF_LAG_S * puff) / STEP_S) * STEP_S / PUFF_S
			if part >= 0.0 and part < 1.0:
				var aside: float = -2.0 if puff == 0 else 2.0
				_draw_cell(floori(part * PUFF_FRAMES), 1, Vector2(spot["at"]) + Vector2(aside - roundf(part * 4.0), -3.0 - roundf(part * PUFF_RISE_PX)), PUFF_ALPHA)


func _draw_cell(column: int, row: int, middle: Vector2, share: float) -> void:
	draw_texture_rect_region(sheet, Rect2(middle - CELL * 0.5, CELL), Rect2(Vector2(column, row) * CELL, CELL), Color(1.0, 1.0, 1.0, share))
