class_name BodyGesture
extends RefCounted
## What a drawn body does with itself besides walking (art-pass "Body gestures"; la-gente-se-mueve D3): one
## per look, it says which gesture shows now and which of its frames. A blow taken, a swing, a take, a drink
## or a cheer plays once (`play`); working, rowing and talking last while their cause does (`step`); a body
## left standing blinks, and now and then looks to either side. Drawing only: it is told what the peer already
## knows, keeps nothing the simulation reads, and draws its chances from its own generator.

const BLINK: StringName = &"blink"
const LOOK: StringName = &"look"
const WORK: StringName = &"work"
const ROW: StringName = &"row"
const TALK: StringName = &"talk"
## las-manos-en-la-obra: fishing: the arm back, the cast, the line held, the strike.
const FISH: StringName = &"fish"
## la-gente-tambien: rock, paper, scissors: the fist up, the fist down, the hand held out.
const DUEL: StringName = &"duel"
const SWING: StringName = &"swing"
const TAKE: StringName = &"take"
const USE: StringName = &"use"
const HURT: StringName = &"hurt"
const CHEER: StringName = &"cheer"
## lo-que-pide-el-cuerpo: what the body asks for while it stands with nothing to do (NeedTell): a hand at the
## throat, both arms over the belly, the hands on the knees, the forehead wiped, the shoulders down.
const THIRST: StringName = &"thirst"
const HUNGER: StringName = &"hunger"
const TIRED: StringName = &"tired"
const HEAT: StringName = &"heat"
const LOW: StringName = &"low"

## The gestures that play once and how long, in seconds.
const ONCE_S: Dictionary[StringName, float] = {HURT: 0.3, SWING: 0.25, TAKE: 0.2, USE: 0.8, CHEER: 1.6}
## A gesture that plays once gives way only to one that ranks as high.
const RANK: Dictionary[StringName, int] = {HURT: 3, SWING: 2, TAKE: 1, USE: 1, CHEER: 1}
## The ones drawn on a body that is walking too.
const ON_THE_MOVE: Array[StringName] = [HURT, SWING]
## Frames a second: a swing's three, and the pace of everything done over and over.
const SWING_FPS: float = 12.0
const PACE_FPS: float = 5.0
## A stroke of work: how long the hands stay down on it, and how soon they strike by themselves when no
## tick of work lands (a search, a bandage, a knot).
const STRIKE_S: float = 0.17
const STRIKE_EVERY_S: float = 0.5
const STRIKE_FRAME: int = 1
const ROW_FRAMES: int = 4
## The hands' frames while a line is said, one a beat, so they rest between moves.
const TALK_ORDER: PackedInt32Array = [0, 0, 1, 2, 2, 1, 1, 3, 1, 1]
## A need's frames, one each NEED_FRAME_S, over and over. Constants of their own: a packed array written inside
## a constant dictionary is read back as other memory (Godot 4.7).
const THIRST_ORDER: PackedInt32Array = [0, 0, 0, 1, 0, 0, 2, 2, 0, 1, 0, 0, 0]
const HUNGER_ORDER: PackedInt32Array = [0, 0, 0, 1, 1, 0, 0, 1, 0, 1, 1]
const TIRED_ORDER: PackedInt32Array = [0, 0, 1, 1]
const HEAT_ORDER: PackedInt32Array = [0, 1, 0, 1, 2, 2, 3, 3, 3, 3, 3]
const LOW_ORDER: PackedInt32Array = [0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 1, 2, 2]
const NEED_ORDER: Dictionary[StringName, PackedInt32Array] = {
	THIRST: THIRST_ORDER,
	HUNGER: HUNGER_ORDER,
	TIRED: TIRED_ORDER,
	HEAT: HEAT_ORDER,
	LOW: LOW_ORDER,
}
const NEED_FRAME_S: float = 0.32
## Seconds a blink lasts, and the least and most between two.
const BLINK_S: float = 0.12
const BLINK_EVERY_S: Vector2 = Vector2(2.2, 6.0)
## Seconds standing idle before a look round, the least and most, and how long each side gets.
const LOOK_EVERY_S: Vector2 = Vector2(8.0, 20.0)
const LOOK_SIDE_S: float = 0.7

## The gesture shown now (none: &"") and its frame.
var now: StringName = &""
var frame: int = 0
## Where the gesture is aimed (Vector2.ZERO: nowhere): the body faces it while the gesture lasts.
var toward: Vector2 = Vector2.ZERO
## las-manos-en-la-obra: the frame of `doing` its cause asks for (`FishingLook.body_frame`), or -1.
var asked_frame: int = -1
## Whether the eyes are shut now, for a pose that has its own shut frame (sitting).
var eyes_shut: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _once: StringName = &""
var _once_s: float = 0.0
var _doing: StringName = &""
var _doing_s: float = 0.0
var _struck_s: float = STRIKE_EVERY_S
var _blink_in_s: float = 0.0
var _look_in_s: float = 0.0
var _look_first: int = 0


func _init(seed_value: int = -1) -> void:
	if seed_value < 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value
	_blink_in_s = _rng.randf_range(BLINK_EVERY_S.x, BLINK_EVERY_S.y)
	_rest()


## Plays `gesture` once from its start, aimed at `at` from the body; kept out by one that ranks higher.
func play(gesture: StringName, at: Vector2 = Vector2.ZERO) -> void:
	if not ONCE_S.has(gesture) or (_once != &"" and RANK[_once] > RANK[gesture]):
		return
	_once = gesture
	_once_s = 0.0
	toward = at


## se-te-ve-en-el-cuerpo: who strikes back straightens up to do it: the blow taken leaves the body to the swing.
func shake_off() -> void:
	if _once == HURT:
		_once = &""


## A tick of work landed: the hands come down on it now.
func strike() -> void:
	_struck_s = 0.0


## Moves on by `delta` seconds for a body that is `upright` (on its feet, neither crouched nor falling) and
## `moving` or not, doing `doing` (WORK, ROW, TALK, a need or &"") aimed at `at`.
func step(delta: float, upright: bool, moving: bool, doing: StringName = &"", at: Vector2 = Vector2.ZERO) -> void:
	_struck_s += delta
	_step_blink(delta)
	if _once != &"":
		# Its time runs also while the feet hide it, or a sip on the way would be drunk again at the next stop.
		_once_s += delta
		if _once_s >= ONCE_S[_once] or not upright:
			_once = &""
	now = &""
	frame = 0
	if not upright:
		_drop()
		return
	if _once != &"" and (not moving or ON_THE_MOVE.has(_once)):
		now = _once
		frame = _once_frame()
		_rest()
		return
	if doing == &"" or moving:
		_drop()
		if moving:
			_rest()
		else:
			_step_idle(delta)
		return
	_rest()
	_doing_s = _doing_s + delta if doing == _doing else 0.0
	_doing = doing
	toward = at
	now = doing
	frame = _doing_frame()


## The animation of a composed look that draws `gesture` facing `row`. A take is the hands of a stroke of work,
## and an oar is only ever worked from the side.
static func animation(gesture: StringName, row: StringName) -> StringName:
	var drawn: StringName = WORK if gesture == TAKE else gesture
	return StringName("%s_%s" % [drawn, "side" if gesture == ROW else String(row)])


func _once_frame() -> int:
	match _once:
		SWING:
			return floori(_once_s * SWING_FPS)
		TAKE:
			return STRIKE_FRAME
		HURT:
			return 0
	return floori(_once_s * PACE_FPS) % 2


func _doing_frame() -> int:
	if asked_frame >= 0:
		return asked_frame
	match _doing:
		ROW:
			return floori(_doing_s * PACE_FPS) % ROW_FRAMES
		TALK:
			return TALK_ORDER[floori(_doing_s * PACE_FPS) % TALK_ORDER.size()]
	if NEED_ORDER.has(_doing):
		var order: PackedInt32Array = NEED_ORDER[_doing]
		return order[floori(_doing_s / NEED_FRAME_S) % order.size()]
	if _struck_s >= STRIKE_EVERY_S + STRIKE_S:
		_struck_s = 0.0
	return STRIKE_FRAME if _struck_s < STRIKE_S else 0


# Nothing is being done: the next work starts with the hands up.
func _drop() -> void:
	if _once == &"":
		toward = Vector2.ZERO
	_doing = &""
	_doing_s = 0.0


# Starts the wait for the next look round again.
func _rest() -> void:
	_look_in_s = _rng.randf_range(LOOK_EVERY_S.x, LOOK_EVERY_S.y)


func _step_blink(delta: float) -> void:
	_blink_in_s -= delta
	if _blink_in_s <= -BLINK_S:
		_blink_in_s = _rng.randf_range(BLINK_EVERY_S.x, BLINK_EVERY_S.y)
	eyes_shut = _blink_in_s <= 0.0


func _step_idle(delta: float) -> void:
	var before_s: float = _look_in_s
	_look_in_s -= delta
	if before_s > 0.0 and _look_in_s <= 0.0:
		_look_first = _rng.randi_range(0, 1)
	if _look_in_s <= -2.0 * LOOK_SIDE_S:
		_rest()
	elif _look_in_s <= 0.0:
		now = LOOK
		frame = _look_first if _look_in_s > -LOOK_SIDE_S else 1 - _look_first
		return
	if eyes_shut:
		now = BLINK
