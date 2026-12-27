class_name SeaMarks
extends Node2D
## del-agua-a-la-balsa (art-pass "Into the water and out of it"): what a body leaves on the water and where it
## drips: rings that open, loose foam, drops that fall, splashes, and the wake behind a swimmer. A look has two,
## one under its figure and one over it. Every mark stays where it was made in the world (or goes with the sea,
## `drift`) as the body moves on; one `_draw` for all of them, a step twelve times a second, nothing while there
## are none. Its chances are its own.

const STEP_S: float = SeaThrows.STEP_S
const RING_FRAMES: int = 4
const RING_FRAME_S: float = 0.12
const FOAM_FRAMES: int = 4
const FOAM_FRAME_S: float = 0.14
const WAKE_FRAMES: int = 3
const DROP_GRAVITY_PX: float = 210.0
## Seconds a drop that has landed is still seen.
const WET_S: float = 0.3
const PALE: Color = Color("cbdbfc")
const BLUE: Color = Color("8fe0f0")

var tuning: WaterTuning = null
var throws: SeaThrows = SeaThrows.new()
## The way the water goes, px a second.
var drift: Vector2 = Vector2.ZERO
## Where the wake of a swimmer opens from (its place under the look), and whether it shows.
var wake_on: bool = false
var wake_at: Vector2 = Vector2.ZERO
## Whether the water parts round a pair of legs there instead.
var legs_on: bool = false

# Each ring: [where, its age, how many of its frames it opens to]; each foam: [where, its age].
var _rings: Array[Array] = []
var _foams: Array[Array] = []
# Each drop: [where from, its speed, the y it lands on, its age].
var _drops: Array[Array] = []
var _clock_s: float = 0.0
var _drawn: int = -1
var _drawn_at: Vector2 = Vector2.INF
var _shown: bool = false


func _init(with: WaterTuning = null, behind: bool = false) -> void:
	tuning = with if with != null else WaterTuning.standard()
	show_behind_parent = behind
	throws.splash_art = tuning.splash_texture
	throws.small_art = tuning.small_splash_texture


func is_empty() -> bool:
	return _rings.is_empty() and _foams.is_empty() and _drops.is_empty() and throws.is_empty() and not wake_on and not legs_on


## A ring opens at `at` (world), after `wait_s`, as wide as its frame `most`.
func ring(at: Vector2, wait_s: float = 0.0, most: int = RING_FRAMES) -> void:
	_rings.append([at.round(), -wait_s, clampi(most, 1, RING_FRAMES)])


## Loose foam at `at` (world).
func foam(at: Vector2) -> void:
	_foams.append([at.round(), 0.0])


## A drop leaves `at` (world) at `speed` and lands at the height `floor_y`.
func drop(at: Vector2, speed: Vector2, floor_y: float) -> void:
	_drops.append([at, speed, floor_y, 0.0])


## A crown of `count` drops off the water at `at` (world), `way` px a second to one side.
func crown(at: Vector2, count: int, way: float, rng: RandomNumberGenerator) -> void:
	for index: int in count:
		var side: float = lerpf(-34.0, 34.0, (index + rng.randf()) / count) + way
		drop(at + Vector2(side * 0.12, 0.0), Vector2(side, -rng.randf_range(42.0, 82.0)), at.y + rng.randf_range(-1.0, 2.0))


func rings() -> int:
	return _rings.size()


func drops() -> int:
	return _drops.size()


## One frame.
func step(delta: float) -> void:
	if is_empty():
		if _shown:
			_shown = false
			queue_redraw()
		return
	_clock_s += delta
	throws.step(delta)
	for entry: Array in _rings:
		entry[1] = float(entry[1]) + delta
	for entry: Array in _foams:
		entry[1] = float(entry[1]) + delta
	for entry: Array in _drops:
		entry[3] = float(entry[3]) + delta
	_rings = _rings.filter(func(entry: Array) -> bool: return float(entry[1]) < int(entry[2]) * RING_FRAME_S)
	_foams = _foams.filter(func(entry: Array) -> bool: return float(entry[1]) < FOAM_FRAMES * FOAM_FRAME_S)
	_drops = _drops.filter(func(entry: Array) -> bool: return float(entry[3]) < _aloft_s(entry) + WET_S)
	var now: int = floori(_clock_s / STEP_S)
	if now != _drawn or global_position != _drawn_at or not _shown:
		_drawn = now
		_drawn_at = global_position
		_shown = true
		queue_redraw()


func _draw() -> void:
	if is_empty() or tuning == null:
		return
	var from: Vector2 = -global_position
	var tint: Color = SeaThrows.SOFT if HurtCues.reduce_flashes else Color.WHITE
	if wake_on:
		_draw_frame(tuning.wake_texture, WAKE_FRAMES, floori(_clock_s * 8.0) % WAKE_FRAMES, wake_at + from, Vector2(0.5, 0.0), tint)
	if legs_on:
		_draw_frame(tuning.ring_texture, RING_FRAMES, 0, wake_at + from + Vector2(0.0, 1.0), Vector2(0.5, 0.5), tint)
	for entry: Array in _foams:
		var age: float = entry[1]
		_draw_frame(tuning.foam_texture, FOAM_FRAMES, floori(age / FOAM_FRAME_S), Vector2(entry[0]) + drift * age + from, Vector2(0.5, 0.5), tint)
	for entry: Array in _rings:
		var age: float = entry[1]
		if age >= 0.0:
			_draw_frame(tuning.ring_texture, RING_FRAMES, floori(age / RING_FRAME_S), Vector2(entry[0]) + drift * age + from, Vector2(0.5, 0.5), tint)
	for entry: Array in _drops:
		_draw_drop(entry, from)
	throws.draw(self, from)


func _draw_frame(sheet: Texture2D, frames: int, frame: int, at: Vector2, pivot: Vector2, tint: Color) -> void:
	if sheet == null:
		return
	var size := Vector2(sheet.get_width() / float(frames), sheet.get_height())
	draw_texture_rect_region(sheet, Rect2((at - size * pivot).round(), size), Rect2(Vector2(mini(frame, frames - 1) * size.x, 0.0), size), tint)


func _draw_drop(entry: Array, from: Vector2) -> void:
	var aloft: float = _aloft_s(entry)
	var age: float = floorf(float(entry[3]) / STEP_S) * STEP_S
	var flown: float = minf(age, aloft)
	var at: Vector2 = Vector2(entry[0]) + Vector2(entry[1]) * flown + Vector2(0.0, DROP_GRAVITY_PX * flown * flown / 2.0)
	if age >= aloft:
		draw_rect(Rect2((Vector2(at.x, entry[2]) + drift * (age - aloft) + from).round() - Vector2(1.0, 0.0), Vector2(2.0, 1.0)), BLUE)
		return
	draw_rect(Rect2((at + from).round(), Vector2(1.0, 2.0)), PALE)


# Seconds until a drop is down on its floor.
static func _aloft_s(entry: Array) -> float:
	var up: float = -Vector2(entry[1]).y
	var fall: float = maxf(float(entry[2]) - Vector2(entry[0]).y, 0.0)
	return (up + sqrt(up * up + 2.0 * DROP_GRAVITY_PX * fall)) / DROP_GRAVITY_PX
