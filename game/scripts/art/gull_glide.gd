class_name GullGlide
extends RefCounted
## la-balsa-se-mece (art-pass "The gulls fly each their own way"): how one gull that goes along with a vessel
## flies: two or three beats of its wings, a glide with them held out, and a slow drift round its place. Each
## has its own pace, height and round, from its number, so no two flap as one. Drawing only: the gull's place,
## and what scares it, stay the critter's.

## A wing beat's frames, a frame's time at an even pace, and the frame held on a glide.
const FRAMES: int = 4
const FRAME_S: float = 0.1
const HELD: int = 3
const PACES: Array[float] = [0.85, 1.0, 1.15]
## Seconds of a glide.
const GLIDE_S: Vector2 = Vector2(1.0, 2.2)
## The drift: an ellipse this wide each way, once round in so long.
const DRIFT_PX: Vector2 = Vector2(10.0, 5.0)
const ROUNDS_S: Array[float] = [5.0, 7.0, 9.0]
## How far off the kind's own height each flies, and how far a glide sinks.
const LIFTS: Array[float] = [-3.0, 0.0, 3.0]
const SINK_PX: float = 1.0

var frame: int = 0

var _index: int = 0
var _clock_s: float = 0.0
var _left_s: float = 0.0
# Wing frames left before the glide; 0 on it.
var _beats: int = 0
var _turn: int = 0


static func make(index: int) -> GullGlide:
	var made := GullGlide.new()
	made._index = index
	made._clock_s = index * 1.7
	made.frame = index % FRAMES
	made._beats = FRAMES * 2 - index
	return made


func step(delta: float) -> void:
	_clock_s += delta
	_left_s -= delta
	while _left_s <= 0.0:
		_next()


func gliding() -> bool:
	return _beats <= 0


## Where it is drawn from its place, in whole px, the height it flies at left out.
func offset() -> Vector2:
	var round_s: float = ROUNDS_S[_index % ROUNDS_S.size()]
	var angle: float = TAU * (_clock_s / round_s + _index / 3.0)
	return (Vector2(cos(angle), sin(angle)) * DRIFT_PX).round()


## How high it flies over a kind that flies `kind_lift` px up.
func lift(kind_lift: float) -> float:
	return kind_lift + LIFTS[_index % LIFTS.size()] - (SINK_PX if gliding() else 0.0)


func _next() -> void:
	if _beats > 0:
		_beats -= 1
		frame = posmod(frame + 1, FRAMES)
		_left_s += FRAME_S / PACES[_index % PACES.size()]
		if _beats > 0:
			return
		frame = HELD
		_left_s += lerpf(GLIDE_S.x, GLIDE_S.y, posmod(hash(Vector2i(_index, _turn)), 100) / 99.0)
		return
	_turn += 1
	_beats = FRAMES * (2 + posmod(hash(Vector2i(_turn, _index)), 2))
	_left_s += FRAME_S
