class_name PassingFlock
extends LifePart
## la-tierra-viva: every minute or so by daylight a few small white birds pass over the view, each with its
## own beat, and their shadows cross the ground under them (the `Shadows` child). They pass and never come
## down; they are over everything and touch nothing. When none passes nothing is drawn.

## A flock comes into the view: for a sound.
signal passed(at: Vector2)

const FRAME: Vector2i = Vector2i(9, 7)
## Wings up, level, down, level.
const BEAT: Array[int] = [0, 1, 2, 1]
const FLAP_FPS: float = 7.0
const SHADOW: Color = Color("#222034")
const SHADOW_ALPHA: float = 0.25
const OUT_PX: float = 24.0
## How far behind the first the last bird and its shadow are, at most.
const TAIL_PX: float = 90.0

var birds: PackedVector2Array = PackedVector2Array()
## Where the first bird is, in the island's coordinates.
var lead: Vector2 = Vector2.ZERO
var way: Vector2 = Vector2.RIGHT
var passing: bool = false
var next_in_s: float = 0.0

var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _clock_s: float = 0.0
var _goes_s: float = 0.0
var _offsets: PackedFloat32Array = PackedFloat32Array()

@onready var _shadows: Node2D = $Shadows


func _ready() -> void:
	_shadows.draw.connect(_draw_shadows)


func lay(ground: LifeGround) -> void:
	passing = false
	visible = false
	if ground != null:
		_dice.seed = ground.key + 2
		next_in_s = _dice.randf_range(8.0, tuning.flock_every_s.x)


func wanted(seen: LifeSeen) -> bool:
	return passing or not (seen.rough or seen.phase == DataEnums.DayPhase.NIGHT or seen.weather != null and seen.weather.current != null and seen.weather.current.visibility_tiles > 0)


func pace() -> float:
	return 60.0 if passing else 4.0


func advance(delta: float, seen: LifeSeen) -> bool:
	if not passing:
		next_in_s -= delta
		if next_in_s <= 0.0:
			_come(seen)
		return passing
	_clock_s += delta
	_goes_s -= delta
	lead += way * tuning.flock_px_s * delta
	position = lead.round()
	_shadows.position = Vector2(0.0, tuning.flock_height_px)
	# Over once it is out of the picture, wherever the picture has gone meanwhile.
	if _goes_s <= 0.0 and not seen.view.grow(OUT_PX + TAIL_PX).has_point(lead):
		passing = false
		next_in_s = _dice.randf_range(tuning.flock_every_s.x, tuning.flock_every_s.y)
		_shadows.queue_redraw()
		return true
	var flapped: bool = floori(_clock_s * FLAP_FPS) != floori((_clock_s - delta) * FLAP_FPS)
	if flapped:
		_shadows.queue_redraw()
	return flapped


# From one side of the view to the other, a little up or down on the way, in a loose line.
func _come(seen: LifeSeen) -> void:
	var east: bool = _dice.randf() < 0.5
	var side: float = 1.0 if east else -1.0
	way = Vector2(side, _dice.randf_range(-0.25, 0.25)).normalized()
	lead = Vector2(seen.view.position.x - OUT_PX if east else seen.view.end.x + OUT_PX, seen.view.position.y + seen.view.size.y * _dice.randf_range(0.2, 0.6))
	birds.clear()
	_offsets.clear()
	var arm: float = 1.0 if _dice.randf() < 0.5 else -1.0
	for index: int in _dice.randi_range(tuning.flock_birds.x, tuning.flock_birds.y):
		# A bent line: the birds behind trail to both sides of the first, more of them to one.
		var rank: float = float((index + 1) / 2) if index % 3 != 0 else float(index)
		var wing: float = arm if index % 3 != 1 else -arm
		birds.append(Vector2(-side * rank * 12.0, wing * rank * 7.0) + Vector2(_dice.randf_range(-2.0, 2.0), _dice.randf_range(-2.0, 2.0)).round())
		_offsets.append(_dice.randf())
	_goes_s = (seen.view.size.x + 2.0 * OUT_PX + TAIL_PX) / (tuning.flock_px_s * absf(way.x))
	_clock_s = 0.0
	passing = true
	position = lead.round()
	_shadows.queue_redraw()
	passed.emit(to_global(Vector2.ZERO))


func _frame(index: int) -> int:
	return BEAT[floori(_clock_s * FLAP_FPS + _offsets[index] * 4.0) % BEAT.size()]


func _draw() -> void:
	if not passing or tuning.bird_art == null:
		return
	var tint := Color(1.0, 1.0, 1.0, faded(1.0))
	var size := Vector2(FRAME)
	for index: int in birds.size():
		# A width below zero draws it the other way round.
		draw_texture_rect_region(tuning.bird_art, Rect2(birds[index] - (size / 2.0).floor(), Vector2(size.x * signf(way.x), size.y)), Rect2(Vector2(float(_frame(index)) * size.x, 0.0), size), tint)


func _draw_shadows() -> void:
	if not passing:
		return
	var colour := Color(SHADOW, faded(SHADOW_ALPHA))
	for index: int in birds.size():
		var half: float = 3.0 if _frame(index) == 1 else 2.0
		_shadows.draw_rect(Rect2(birds[index] - Vector2(half, 0.0), Vector2(2.0 * half + 1.0, 1.0)), colour)
