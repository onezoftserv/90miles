class_name SkyView
extends Control
## la-leccion (npcs-dialogue "The night sky panel"): draws one PolarisSky at a turn, pixel by pixel in
## the master palette: the night above the horizon, darker the higher, the sea under it, every star
## in view by its brightness (the orange giants warm), the highlighted star between the HUD's sun
## corners, and on an ask of hers the Big Dipper's and Cassiopeia's shapes and, on her first, the
## dotted guide toward the pole. Drawing only: it shows the panel's state and changes nothing.

const SKY_HIGH: Color = Color("000000")
const SKY_LOW: Color = Color("222034")
const SEA: Color = Color("000000")
const HORIZON: Color = Color("3f3f74")
const GLINT: Color = Color("3f3f74")
const SHAPE: Color = Color("3f3f74")
const GUIDE: Color = Color("5b6ee1")
const STAR_WHITE: Color = Color("ffffff")
const STAR_PALE: Color = Color("cbdbfc")
const STAR_GREY: Color = Color("9badb7")
const STAR_DIM: Color = Color("847e87")
const STAR_WARM: Color = Color("eec39a")
const HIGHLIGHT: Color = HudStyle.SUN
## Magnitudes that change how a star is drawn: brighter than the first, a cross with pale arms;
## than the second, a cross with dim arms; than the third, one white pixel; than the fourth, one pale
## pixel; than the fifth, one grey pixel; else one dim pixel.
const MAG_STEPS: PackedFloat32Array = [1.0, 1.9, 2.6, 3.5, 4.4]
## The low sky's band starts this share of the way down to the horizon, with a dithered edge.
const LOW_FROM: float = 0.6
const DITHER_ROWS: int = 4
## The sea's glints: how many, and how long (px).
const GLINTS: int = 9
const GLINT_PX: int = 3
## The highlight's corners: how far from the star, and each arm's length (px).
const CORNER_PX: int = 3
const ARM_PX: int = 2
## The guide's dots: this many pixels drawn, then as many skipped.
const DOT_PX: int = 2

var sky: PolarisSky = null
var turn: float = 0.0
var highlight: StringName = &""
## The shapes her asks draw, and the guide of her first.
var shapes: bool = false
var guided: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _draw() -> void:
	if sky == null:
		return
	var horizon: int = clampi(floori(sky.horizon_y()), 0, roundi(size.y))
	_draw_night(horizon)
	_draw_sea(horizon)
	if shapes:
		for segment: PackedVector2Array in sky.shape_segments(turn):
			_plot_line(segment[0], segment[1], SHAPE, false)
	if guided:
		var line: PackedVector2Array = sky.guide(turn)
		if line.size() == 2:
			_plot_line(line[0], line[1], GUIDE, true)
	for each: PolarisSky.Star in sky.in_view(turn):
		_draw_star(each)
	if sky.has_star(highlight) and sky.visible(sky.star(highlight), turn):
		_draw_corners(sky.place(sky.star(highlight), turn).floor())


func _draw_night(horizon: int) -> void:
	draw_rect(Rect2(0.0, 0.0, size.x, float(horizon)), SKY_HIGH)
	var low_from: int = floori(float(horizon) * LOW_FROM)
	draw_rect(Rect2(0.0, float(low_from), size.x, float(horizon - low_from)), SKY_LOW)
	# A dithered edge between the two: every other pixel, fewer row by row going up.
	for row: int in DITHER_ROWS:
		var y: int = low_from - 1 - row
		if y < 0:
			break
		var step: int = 2 + row
		for x: int in range(row % 2, roundi(size.x), step):
			draw_rect(Rect2(float(x), float(y), 1.0, 1.0), SKY_LOW)


func _draw_sea(horizon: int) -> void:
	if horizon >= roundi(size.y):
		return
	draw_rect(Rect2(0.0, float(horizon), size.x, size.y - float(horizon)), SEA)
	draw_rect(Rect2(0.0, float(horizon), size.x, 1.0), HORIZON)
	# The glints sit where the faint field's first stars would, so they hold still for one sky.
	var depth: float = size.y - float(horizon) - 2.0
	if depth < 2.0:
		return
	for index: int in GLINTS:
		var x: float = fposmod(float(index) * 37.0 + sky.pole.x * 3.0, size.x - float(GLINT_PX))
		var y: float = float(horizon) + 2.0 + fposmod(float(index) * 11.0 + sky.pole.y, depth)
		draw_rect(Rect2(floorf(x), floorf(y), float(GLINT_PX), 1.0), GLINT)


func _draw_star(each: PolarisSky.Star) -> void:
	var at: Vector2 = sky.place(each, turn).floor()
	var warm: bool = sky.tuning.warm_stars.has(String(each.id))
	var core: Color = STAR_WARM if warm else STAR_WHITE
	if each.mag < MAG_STEPS[1]:
		var arms: Color = STAR_PALE if each.mag < MAG_STEPS[0] else STAR_DIM
		for offset: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			_dot(at + offset, arms)
		_dot(at, core)
	elif each.mag < MAG_STEPS[2]:
		_dot(at, core)
	elif each.mag < MAG_STEPS[3]:
		_dot(at, STAR_WARM if warm else STAR_PALE)
	elif each.mag < MAG_STEPS[4]:
		_dot(at, STAR_GREY)
	else:
		_dot(at, STAR_DIM)


func _draw_corners(at: Vector2) -> void:
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var tip: Vector2 = at + corner * CORNER_PX
		for step: int in ARM_PX:
			_dot(tip - Vector2(corner.x * step, 0.0), HIGHLIGHT)
			_dot(tip - Vector2(0.0, corner.y * step), HIGHLIGHT)


# A line pixel by pixel (Bresenham), dotted when asked.
func _plot_line(from: Vector2, to: Vector2, colour: Color, dotted: bool) -> void:
	var x0: int = floori(from.x)
	var y0: int = floori(from.y)
	var x1: int = floori(to.x)
	var y1: int = floori(to.y)
	var dx: int = absi(x1 - x0)
	var dy: int = -absi(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var error: int = dx + dy
	var count: int = 0
	while true:
		if not dotted or count % (2 * DOT_PX) < DOT_PX:
			_dot(Vector2(x0, y0), colour)
		count += 1
		if x0 == x1 and y0 == y1:
			break
		var doubled: int = 2 * error
		if doubled >= dy:
			error += dy
			x0 += sx
		if doubled <= dx:
			error += dx
			y0 += sy


func _dot(at: Vector2, colour: Color) -> void:
	if at.x >= 0.0 and at.y >= 0.0 and at.x < size.x and at.y < size.y:
		draw_rect(Rect2(at, Vector2.ONE), colour)
