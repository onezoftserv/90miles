class_name HunterSwim
extends RefCounted
## del-agua-a-la-balsa (art-pass "A hunter strikes with its body"): how a shark that hunts a swimmer is drawn at
## its strike. The rules take it from its circle to its prey in one step and turn it away in the same instant; the
## drawing starts early instead: in the last moments of its windup it turns to its prey and draws back, rushes so
## that its jaws are on them at the very step of the strike, holds them there a moment, and only then goes the
## way the rules already have it. It reads the creature's synced place, windup and state, so a client sees the
## same from what it is sent. Drawing only: `offset` is added to the look, never to the creature.

## It rushes (at its middle, in the world). For sound.
signal lunged(at: Vector2)
## Its jaws close on somebody.
signal bit(at: Vector2)

const STRIKE_STATES: Array[StringName] = [&"strike", &"retreat"]
## Seconds before the strike in which it turns and draws back, and in which it rushes.
const TURN_S: float = 0.55
const RUSH_S: float = 0.2
const BACK_PX: float = 7.0
## Seconds its jaws stay shut on them, the last of the strike, and the way back to its own place.
const HOLD_S: float = 0.26
const BITE_S: float = 0.46
const BACK_S: float = 0.55
## A windup let go of from at least this far along was a strike.
const RELEASE_FROM: float = 0.5
const PREY_PX: float = 4.0
## At a swimmer right north of a deck it comes in this much higher, or the planks would hide all of it.
const LIFT_PX: float = 7.0
## Farther than this from the strike's place its prey is somebody else's.
const REACH_PX: float = 80.0

enum Act {NONE, TURNING, RUSHING, BITING, GOING}

var act: Act = Act.NONE
var offset: Vector2 = Vector2.ZERO
## The way it faces for the strike (ZERO: its own), and the frame of its strike (-1: it swims).
var heading: Vector2 = Vector2.ZERO
var bite: int = -1
## The marks it leaves: foam under it, splashes over it. Made at its first strike.
var under: SeaMarks = null
var over: SeaMarks = null

var _act_s: float = 0.0
var _left_s: float = INF
var _synced: float = 0.0
var _side: float = 1.0
var _from: Vector2 = Vector2.ZERO
var _prey: Vector2 = Vector2.INF
var _lift_px: float = 0.0
var _stands: Vector2 = Vector2.ZERO
var _state: StringName = &""
var _foam_s: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## Whether `creature` hunts swimmers with its body.
static func hunts(creature: Creature) -> bool:
	return creature.brain is PatrolCircleStrike or creature.brain is EscortStrike


## One frame of `creature` in `state`, drawn by `entry` under `look`. `stands` is how far from its place it is
## drawn without this (a client's glide, the push of a blow): the rush starts there and ends on its prey.
func step(creature: Creature, entry: CreatureArtEntry, state: StringName, look: Node2D, stands: Vector2, delta: float) -> void:
	var was: StringName = _state
	_state = state
	if not hunts(creature):
		return
	_stands = stands
	_act_s += delta
	_follow_windup(creature, delta)
	var struck: bool = was != &"" and state != was and STRIKE_STATES.has(state) and not STRIKE_STATES.has(was) and _synced >= RELEASE_FROM
	_synced = creature.windup
	if struck:
		_strike(creature, entry)
	elif act == Act.TURNING or act == Act.RUSHING:
		if creature.windup <= 0.0:
			_go()
	elif act == Act.NONE and _left_s <= TURN_S:
		_find(creature)
		if _prey != Vector2.INF:
			_begin(Act.TURNING)
	_draw_act(creature, FishSize.of(creature.data, entry))
	_leave_marks(creature, look, delta, struck)
	offset = offset.round()


# Seconds to the strike: the synced windup, run on by this peer's own clock between two of its values.
func _follow_windup(creature: Creature, delta: float) -> void:
	if creature.windup <= 0.0 or creature.data.windup_s <= 0.0:
		_left_s = INF
		return
	var left: float = (1.0 - creature.windup) * creature.data.windup_s
	_left_s = left if creature.windup != _synced or _left_s == INF else maxf(_left_s - delta, 0.0)


func _begin(next: Act) -> void:
	act = next
	_act_s = 0.0


# What it goes for: the nearest player in the water.
func _find(creature: Creature) -> void:
	_prey = Vector2.INF
	if not creature.is_inside_tree():
		return
	var best: float = REACH_PX
	for node: Node in creature.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != creature.multiplayer or not _swims(body):
			continue
		var gap: float = body.global_position.distance_to(creature.global_position)
		if gap < best:
			best = gap
			_prey = body.global_position
			_side = _side_of(creature, body)
			_lift_px = LIFT_PX if creature.brain is EscortStrike and _north_of_a_deck(body) else 0.0


static func _north_of_a_deck(body: PlayerBody) -> bool:
	var look := body.get_node_or_null(^"Look") as PlayerLook
	return look != null and look.z_index == PlayerLook.UNDER_DECK_Z


static func _swims(body: PlayerBody) -> bool:
	return body.movement_state in [MovementStep.Move.SWIM, MovementStep.Move.FLOAT, MovementStep.Move.DIVE] or TerrainQuery.is_water(body.terrain.terrain_at(body.cell()))


# The side of its prey it comes up on: its own, or the other where its own is no water.
static func _side_of(creature: Creature, body: PlayerBody) -> float:
	var side: float = -1.0 if creature.global_position.x < body.global_position.x else 1.0
	var cell: Vector2i = body.cell()
	if TerrainQuery.is_water(body.terrain.terrain_at(cell)):
		var here: bool = TerrainQuery.is_water(body.terrain.terrain_at(cell + Vector2i(int(side), 0)))
		var there: bool = TerrainQuery.is_water(body.terrain.terrain_at(cell - Vector2i(int(side), 0)))
		if there and not here:
			return -side
	return side


func _strike(creature: Creature, _entry: CreatureArtEntry) -> void:
	if act != Act.TURNING and act != Act.RUSHING:
		_find(creature)
	if _prey == Vector2.INF:
		_go()
		return
	_find_again(creature)
	_begin(Act.BITING)


# Where they are at the strike itself.
func _find_again(creature: Creature) -> void:
	var side: float = _side
	var was: Vector2 = _prey
	_find(creature)
	_side = side
	if _prey == Vector2.INF:
		_prey = was


# Back to the creature's own place, from where it is drawn.
func _go() -> void:
	if act == Act.NONE:
		return
	_from = offset
	_begin(Act.GOING)


func _draw_act(creature: Creature, size: FishSize) -> void:
	heading = Vector2.ZERO
	bite = -1
	var here: Vector2 = creature.global_position + _stands
	var beside: Vector2 = _prey + Vector2(_side * (size.nose_px + PREY_PX), PlayerLook.FEET_PX - _lift_px)
	match act:
		Act.TURNING:
			var share: float = clampf(_act_s / maxf(TURN_S - RUSH_S, 0.01), 0.0, 1.0)
			var away: Vector2 = (here - _prey).normalized()
			offset = away * BACK_PX * (1.0 - pow(1.0 - share, 2.0))
			heading = -away
			if _left_s <= RUSH_S:
				_from = offset
				_begin(Act.RUSHING)
				_find_again(creature)
		Act.RUSHING:
			var share: float = clampf(_act_s / RUSH_S, 0.0, 1.0)
			offset = (here + _from).lerp(beside, share * share) - here
			heading = beside - (here + _from)
			if share > 0.6:
				heading = Vector2(-_side, 0.0)
				bite = maxi(size.bite_frame - 1, 0)
		Act.BITING:
			offset = beside - here
			heading = Vector2(-_side, 0.0)
			bite = size.bite_frame if _act_s < HOLD_S else size.bite_frames - 1
			if _act_s >= BITE_S:
				_go()
		Act.GOING:
			var share: float = clampf(_act_s / BACK_S, 0.0, 1.0)
			offset = _from * (1.0 - share) * (1.0 - share)
			if share >= 1.0:
				offset = Vector2.ZERO
				_begin(Act.NONE)
		_:
			offset = Vector2.ZERO


# The water it throws up: foam behind a rush, a splash at the bite.
func _leave_marks(creature: Creature, look: Node2D, delta: float, struck: bool) -> void:
	if under == null:
		if act == Act.NONE:
			return
		under = SeaMarks.new(null, true)
		over = SeaMarks.new()
		look.add_child(under)
		look.add_child(over)
	var at: Vector2 = creature.global_position + _stands + offset
	_foam_s -= delta
	if act == Act.RUSHING and _act_s <= delta:
		lunged.emit(at)
		_foam_s = 0.0
	if (act == Act.RUSHING or act == Act.GOING) and _foam_s <= 0.0:
		_foam_s = 0.07 if act == Act.RUSHING else 0.2
		under.foam(at + Vector2(0.0, 2.0))
	if struck and act == Act.BITING:
		over.throws.splash(_prey + Vector2(_side * 5.0, PlayerLook.FEET_PX + 2.0), false, 0.0, _side < 0.0)
		over.crown(_prey + Vector2(_side * 6.0, PlayerLook.FEET_PX), 7, _side * 12.0, _rng)
		bit.emit(_prey)
	under.step(delta)
	over.step(delta)
