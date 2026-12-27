class_name CreatureAnim
extends RefCounted
## Which animation a creature plays (art-pass "Creature frames from data", "Creature motion on every
## peer", "Facing variants for creatures"; design.md D16, K1, K3, K15). `pick` is pure: from the
## frames' names, the state name, the facing and whether it moves it tries `<state>_<facing>`,
## `<state>`, `move_<facing>` and `move` (only while moving), `idle_<facing>` and `idle`, and
## returns only a name the frames have, or &"" when none fits, so `play()` never gets a missing
## name. An instance keeps what one look needs from frame to frame: whether the drawn position
## changed within the last MOTION_WINDOW_S, and a one-shot of the creature art data playing once
## after a state change it saw. Nothing here writes the creature.

## Longer than a client holds a creature still when a state of the host's is late (sin-brincos).
const MOTION_WINDOW_S: float = 0.15
## Float steps of a frame's delta summed past the window still count as past it.
const WINDOW_EPSILON_S: float = 0.0001
const SIDE: StringName = &"side"
const UP: StringName = &"up"
const DOWN: StringName = &"down"
const MOVE: StringName = &"move"
const IDLE: StringName = &"idle"
## del-agua-a-la-balsa: the picture of an animal half turned, for a sheet that has one: `turn` as it stands or goes,
## `<state>_turn` in any other state it is seen whole in. And the width of frame from which an animal is long
## enough to be seen turning.
const TURN: StringName = &"turn"
const LONG_PX: float = 24.0
## Less than this to a side is no side.
const SIDEWAYS: float = 0.01
const TILE_PX: float = 16.0

## What `update` last returned.
var animation: StringName = &""
var moving: bool = false
## The facing drawn: a long animal's turns (SideTurn), any other's own.
var facing_drawn: Vector2 = Vector2.ZERO
var turn: SideTurn = SideTurn.new()
## Whether it turns by itself: one that sits on a head faces as its rider does, at once.
var turns: bool = true

var _last_position: Vector2 = Vector2.ZERO
var _seen_position: bool = false
var _since_change_s: float = INF
var _state: StringName = &""
var _one_shot: StringName = &""
var _one_shot_left_s: float = 0.0


## `side` unless the vertical part of the facing is the larger; a diagonal tie faces sideways.
static func facing_suffix(facing: Vector2) -> StringName:
	if absf(facing.x) >= absf(facing.y) and facing != Vector2.ZERO:
		return SIDE
	return UP if facing.y < 0.0 else DOWN


static func pick(names: PackedStringArray, state: StringName, facing: Vector2, moving_now: bool) -> StringName:
	var suffix: String = "_" + String(facing_suffix(facing))
	var state_name: String = String(state).to_lower()
	var tries: PackedStringArray = [state_name + suffix, state_name]
	if moving_now:
		tries.append_array([String(MOVE) + suffix, String(MOVE)])
	tries.append_array([String(IDLE) + suffix, String(IDLE)])
	for name: String in tries:
		if names.has(name):
			return StringName(name)
	return &""


## Side-on frames face right and are mirrored while the creature faces left; `_up` and `_down`
## variants never are. ultima-vuelta: one that faces neither side is mirrored when it `looks_left`.
static func flipped(animation_name: StringName, facing: Vector2, looks_left: bool = false) -> bool:
	var name: String = String(animation_name)
	if name.ends_with("_" + String(UP)) or name.ends_with("_" + String(DOWN)):
		return false
	if name.ends_with("_" + String(SIDE)):
		return facing.x < 0.0 and facing_suffix(facing) == SIDE
	return facing.x < 0.0 if absf(facing.x) > SIDEWAYS else looks_left


## ultima-vuelta: which side an animal that has not turned yet looks to: one or the other, by the tile it lies on, the
## same on every peer. They all looked right, four rays in a row like a pattern on a cloth.
static func rests_left(at: Vector2) -> bool:
	return hash(Vector2i((at / TILE_PX).floor())) % 2 == 1


## `idle`, or all three facing variants of it (art-pass "Facing variants count as idle").
static func has_idle(names: PackedStringArray) -> bool:
	if names.has(String(IDLE)):
		return true
	for suffix: StringName in [DOWN, UP, SIDE]:
		if not names.has(String(IDLE) + "_" + String(suffix)):
			return false
	return true


## Seconds one pass of `animation_name` lasts at its own speed.
static func length_s(frames: SpriteFrames, animation_name: StringName) -> float:
	var speed: float = frames.get_animation_speed(animation_name)
	if speed <= 0.0:
		return 0.0
	var beats: float = 0.0
	for index: int in frames.get_frame_count(animation_name):
		beats += frames.get_frame_duration(animation_name, index)
	return beats / speed


## Records the drawn position this frame; true while it changed within the last MOTION_WINDOW_S.
func observe(position: Vector2, delta: float) -> bool:
	if not _seen_position:
		_seen_position = true
		_last_position = position
		moving = false
		return moving
	if position != _last_position:
		_last_position = position
		_since_change_s = 0.0
	else:
		_since_change_s += delta
	moving = _since_change_s < MOTION_WINDOW_S - WINDOW_EPSILON_S
	return moving


## The animation to show this frame, `delta` after the last call: a one-shot while it lasts, else
## `pick` (an airborne state counts as moving). `own` is where the creature itself faces when `facing` is where its
## bite turns it (bicho-que-se-ve-venir, SideTurn).
func update(frames: SpriteFrames, art: CreatureArtEntry, state: StringName, facing: Vector2, delta: float, own: Vector2 = Vector2.ZERO) -> StringName:
	var state_name := StringName(String(state).to_lower())
	var names: PackedStringArray = frames.get_animation_names() if frames != null else PackedStringArray()
	facing_drawn = _drawn_facing(frames, names, state_name, facing, own, delta)
	if _one_shot_left_s > 0.0:
		_one_shot_left_s -= delta
	if state_name != _state:
		var first_seen: bool = _state.is_empty()
		_state = state_name
		var next: StringName = &"" if first_seen else StringName(art.one_shots.get(state_name, &""))
		# lo-esquivaste: two states in a row with the same one-shot (a strike, and the turn away from it) play it
		# once.
		if next.is_empty() or next != _one_shot:
			_one_shot = next
			_one_shot_left_s = length_s(frames, _one_shot) if names.has(String(_one_shot)) else 0.0
	if _one_shot_left_s > 0.0:
		animation = _one_shot
		return animation
	var airborne: bool = art.airborne_states.has(String(state_name))
	animation = pick(names, state_name, facing_drawn, moving or airborne)
	if turn.turning():
		var seen: String = String(animation)
		for view: StringName in [SIDE, UP, DOWN]:
			seen = seen.trim_suffix("_" + String(view))
		var turned: String = String(TURN) if StringName(seen) in [IDLE, MOVE] else "%s_%s" % [seen, TURN]
		if names.has(turned):
			animation = StringName(turned)
	return animation


# A long animal's facing goes through its turn; with no frames to measure it is taken as it is.
func _drawn_facing(frames: SpriteFrames, names: PackedStringArray, state: StringName, facing: Vector2, own: Vector2, delta: float) -> Vector2:
	if not turns:
		turn.drawn = facing
		return facing
	if names.is_empty() or frames.get_frame_count(names[0]) == 0 or frames.get_frame_texture(names[0], 0) == null:
		return facing
	if frames.get_frame_texture(names[0], 0).get_size().x < LONG_PX:
		return facing
	return turn.step(facing, SideTurn.has_views(names, state), delta, own)
