class_name SeaThrows
extends RefCounted
## la-balsa-se-mece (art-pass "Blows and what they throw up"): what a blow throws up at sea: splashes that play
## once where they stand, and splinters that fly, turn over, fall and float off a moment. One list and one
## `draw`, no node a drop. Its owner steps it and redraws while `step` says that something moved. Everything goes
## in whole pixels and in steps of a twelfth of a second, from numbers that a blow's own seed gives, so nothing
## here touches a roll of the game.

const STEP_S: float = 1.0 / 12.0
## The splashes' and the splinters' frames; the splinters' sheet has KINDS kinds of TURNS quarter turns.
const SPLASH_FRAMES: int = 6
## The pixel of a splash's frame that stands on the water.
const SPLASH_FOOT: Vector2 = Vector2(24.0, 31.0)
const SMALL_FRAMES: int = 5
const SMALL_FOOT: Vector2 = Vector2(12.0, 16.0)
const KINDS: int = 3
const TURNS: int = 4
const CHIP_PX: float = 8.0
const GRAVITY_PX: float = 230.0
## Seconds a splinter floats before it has gone, thinning in steps.
const FLOAT_S: float = 0.6
## Pure white is laid by for a pale blue with "Reducir destellos" on.
const SOFT: Color = Color("cbdbfc")

## The pictures, from the owner's scene: a big splash, a small one, the splinters.
var splash_art: Texture2D = null
var small_art: Texture2D = null
var chip_art: Texture2D = null
## How fast what floats is left behind, in px a second.
var drift_px: float = 32.0

# Each splash: [the small one?, its foot, seconds until it starts, mirrored].
var _splashes: Array[Array] = []
# Each splinter: [its kind, where from, its speed, seconds aloft, its first turn, its age].
var _chips: Array[Array] = []
var _drawn: int = -1
var _clock_s: float = 0.0


func is_empty() -> bool:
	return _splashes.is_empty() and _chips.is_empty()


## A splash at `foot`, after `wait_s`.
func splash(foot: Vector2, small: bool = false, wait_s: float = 0.0, mirrored: bool = false) -> void:
	_splashes.append([small, foot, -wait_s, mirrored])


## `count` splinters burst from `from`, the most of them `way` (-1 west, 1 east, 0 all round). `seed_value` is the
## blow's own number.
func splinters(from: Vector2, count: int, way: float, seed_value: int) -> void:
	for index: int in count:
		var side: float = lerpf(-52.0, 52.0, (index + share_of(seed_value, index, 0)) / count) + way * 18.0
		var up: float = lerpf(62.0, 104.0, share_of(seed_value, index, 1))
		var falls: float = lerpf(2.0, 16.0, share_of(seed_value, index, 2))
		var aloft: float = (up + sqrt(up * up + 2.0 * GRAVITY_PX * falls)) / GRAVITY_PX
		_chips.append([index % KINDS, from + Vector2(side * 0.12, 0.0), Vector2(side, -up), aloft, posmod(hash(Vector2i(seed_value, index)), TURNS), 0.0])


## A number from 0 to 1 that is always the same for the same blow, piece and use.
static func share_of(seed_value: int, index: int, use: int) -> float:
	return posmod(hash(Vector3i(seed_value, index, use)), 1000) / 999.0


## One frame; true when something is drawn otherwise than before.
func step(delta: float) -> bool:
	if is_empty():
		return false
	_clock_s += delta
	for entry: Array in _splashes:
		entry[2] = float(entry[2]) + delta
	for entry: Array in _chips:
		entry[5] = float(entry[5]) + delta
	_splashes = _splashes.filter(func(entry: Array) -> bool: return floori(float(entry[2]) / STEP_S) < (SMALL_FRAMES if entry[0] else SPLASH_FRAMES))
	_chips = _chips.filter(func(entry: Array) -> bool: return float(entry[5]) < float(entry[3]) + FLOAT_S)
	var now: int = floori(_clock_s / STEP_S)
	if now == _drawn and not is_empty():
		return false
	_drawn = now
	return true


## Draws all of it on `canvas`, moved by `offset`.
func draw(canvas: CanvasItem, offset: Vector2) -> void:
	var tint: Color = SOFT if HurtCues.reduce_flashes else Color.WHITE
	for entry: Array in _chips:
		_draw_chip(canvas, entry, offset)
	for entry: Array in _splashes:
		var frame: int = floori(float(entry[2]) / STEP_S)
		if frame < 0:
			continue
		var small: bool = entry[0]
		var sheet: Texture2D = small_art if small else splash_art
		if sheet == null:
			continue
		var size := Vector2(sheet.get_width() / float(SMALL_FRAMES if small else SPLASH_FRAMES), sheet.get_height())
		var foot: Vector2 = SMALL_FOOT if small else SPLASH_FOOT
		if entry[3]:
			foot.x = size.x - foot.x
		var at: Vector2 = (Vector2(entry[1]) + offset).round() - foot
		canvas.draw_texture_rect_region(sheet, Rect2(at, Vector2(-size.x if entry[3] else size.x, size.y)), Rect2(Vector2(frame * size.x, 0.0), size), tint)


func _draw_chip(canvas: CanvasItem, entry: Array, offset: Vector2) -> void:
	if chip_art == null:
		return
	var age: float = floorf(float(entry[5]) / STEP_S) * STEP_S
	var aloft: float = entry[3]
	var flown: float = minf(age, aloft)
	var at: Vector2 = Vector2(entry[1]) + Vector2(entry[2]) * flown + Vector2(0.0, GRAVITY_PX * flown * flown / 2.0)
	var turn: int = posmod(int(entry[4]) + floori(age / STEP_S), TURNS)
	var tint := Color.WHITE
	if age > aloft:
		# Down on the water it lies flat and is left behind.
		at.y += (age - aloft) * drift_px
		turn = 0
		tint.a = clampf(ceilf((1.0 - (age - aloft) / FLOAT_S) * 4.0) / 4.0, 0.25, 1.0)
	canvas.draw_texture_rect_region(chip_art, Rect2((at + offset).round() - Vector2(CHIP_PX, CHIP_PX) / 2.0, Vector2(CHIP_PX, CHIP_PX)), Rect2(Vector2((int(entry[0]) * TURNS + turn) * CHIP_PX, 0.0), Vector2(CHIP_PX, CHIP_PX)), tint)
