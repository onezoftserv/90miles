class_name WindStance
extends Node2D
## se-te-ve-en-el-cuerpo (art-pass "The wind is not a walk"): what carries a body without a step of its own, the
## hurricane or the current under a spent swimmer, is taken out of the way it is seen to go, so it neither turns nor
## walks for it: `of_its_own` is what is left. Meanwhile it stands with its feet apart and the sand runs off under them.
## A child of the player's look, drawn behind the body. Every peer works it out from the same weather and ground;
## drawing only.

## How much of what carries it may come late, in seconds: a body seen over the network comes on in bursts, and a last
## one after the wind is over.
const SLACK_S: float = 0.5
## A peer that knows the body walks waits for no burst: what it goes over that is its own step.
const KNOWN_S: float = 0.05
## While it is carried, slower than this (tiles/s) is no walk: what is left of a push that came unevenly. A peer that
## knows the body presses a way needs no such doubt.
const DOUBT_TILES_S: float = 0.6
## It is carried until this long after the last time it gave way.
const AFTER_S: float = 0.15
## The grains: so many, each time it has gone so far; how long they run and how far, and where from under the feet.
const EVERY_PX: float = 5.0
const GRAINS: int = 3
const RUN_S: float = 0.4
const RUN_PX: float = 9.0
const STEPS_S: float = 12.0
const FEET: Vector2 = Vector2(0.0, 3.0)
const SPREAD: Vector2i = Vector2i(5, 1)


class Grain extends RefCounted:
	var at: Vector2 = Vector2.ZERO
	var age_s: float = 0.0
	var way: Vector2 = Vector2.ZERO
	var colour: Color = Color.WHITE


## How far it has been carried so far.
var carried: Vector2 = Vector2.ZERO
var _last: Vector2 = Vector2.INF
# hasta-el-borde: PlayerNet.gone_s as of the last frame.
var _gone_s: float = NAN
# How much of the push it has not given way by yet; under 0, how far it was drawn ahead of it.
var _owed_px: float = 0.0
var _ahead_px: float = 0.0
var _since_s: float = INF
var _blew_s: float = INF
var _gone_px: float = 0.0
var _way: Vector2 = Vector2.ZERO
var _grains: Array[Grain] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	# la-misma-suerte: drawn only, and still its dice are seeded, each by itself.
	_rng.seed = get_instance_id()
	name = &"WindStance"
	show_behind_parent = true


## One frame of `body`, drawn at `at`: where it would be had nothing carried it. `facing` is told how slow a step may be.
func of_its_own(at: Vector2, body: PlayerBody, facing: Facing, delta: float) -> Vector2:
	var push: Vector2 = push_on(body) * PlayerBody.TILE_SIZE
	var gone: Vector2 = at - _last if _last != Vector2.INF else Vector2.ZERO
	_last = at
	var blown_s: float = _blown_s(body, delta)
	_since_s += delta
	_blew_s = 0.0 if push != Vector2.ZERO else _blew_s + delta
	facing.still_tiles_s = Facing.DEAD_ZONE_TILES_S
	if push == Vector2.ZERO and _blew_s > SLACK_S:
		_owed_px = 0.0
		return at - carried
	var presses: bool = body.intent != null and body.intent.direction != Vector2.ZERO
	if not presses:
		facing.still_tiles_s = DOUBT_TILES_S
	if push != Vector2.ZERO:
		_way = push.normalized()
		# despues-del-ciclon: in a long frame a figure is drawn on past the last word of it, and waits there until the wind
		# has come as far.
		_ahead_px = 0.0 if presses else push.length() * SnapshotInterpolator.CARRY_ON_S
		_owed_px = minf(_owed_px + push.length() * blown_s, push.length() * (blown_s + (KNOWN_S if presses else SLACK_S)))
	# Only what it gave way by: one that a wall holds, or that walks against it, was not carried back.
	var taken: float = clampf(gone.dot(_way), 0.0, maxf(_owed_px + _ahead_px, 0.0))
	if taken > 0.0:
		_owed_px -= taken
		# hasta-el-borde: a jump (the machine stopped a second and more) came that way with the wind too. It is left to look
		# like a jump, but no step after it is taken for the wind's.
		if gone.length() <= Facing.TELEPORT_TILES * PlayerBody.TILE_SIZE:
			carried += _way * taken
			_gone_px += taken
			_since_s = 0.0
	return at - carried


# hasta-el-borde: how long the wind had it since the last frame. A figure that the network draws has come on by all the time
# that this machine stopped, and the frame that follows says no more than eight of its steps.
func _blown_s(body: PlayerBody, delta: float) -> float:
	if body.net == null:
		return delta
	var before_s: float = _gone_s
	_gone_s = body.net.gone_s()
	return delta if is_nan(before_s) else maxf(delta, _gone_s - before_s)


## What carries `body` now, in tiles a second: the weather, and the current under one who has no strength to swim.
static func push_on(body: PlayerBody) -> Vector2:
	if not body.is_node_ready():
		# Its look is drawn once before it has its parts.
		return Vector2.ZERO
	var cell: Vector2i = body.cell()
	var push: Vector2 = StormExposure.push(body.climate, body.terrain, cell, body.storm_out_in_it())
	if body.movement_state == MovementStep.Move.FLOAT and body.terrain != null and not TerrainQuery.stands_in(body.terrain.terrain_at(cell)):
		push += body.terrain.current_at(cell)
	return push


## Whether it is being carried now.
func carries() -> bool:
	return _since_s < AFTER_S


## The sand under a body on its feet that is carried and takes no step (`slides`), on `ground`.
func step(delta: float, slides: bool, ground: DataEnums.Terrain) -> void:
	if not slides:
		_gone_px = 0.0
	elif _gone_px >= EVERY_PX:
		_gone_px = fmod(_gone_px, EVERY_PX)
		_run_off(ground)
	if _grains.is_empty():
		return
	for grain: Grain in _grains:
		grain.age_s += delta
	_grains = _grains.filter(func(grain: Grain) -> bool: return grain.age_s < RUN_S)
	queue_redraw()


## How many grains run now.
func grain_count() -> int:
	return _grains.size()


func _run_off(ground: DataEnums.Terrain) -> void:
	var colours: PackedColorArray = GroundDust.colours(ground)
	if colours.is_empty():
		return
	for i: int in GRAINS:
		var grain := Grain.new()
		grain.at = global_position + FEET + Vector2(_rng.randi_range(-SPREAD.x, SPREAD.x), _rng.randi_range(-SPREAD.y, SPREAD.y))
		grain.age_s = -float(i) / STEPS_S
		grain.way = _way
		grain.colour = colours[i % colours.size()]
		_grains.append(grain)


func _draw() -> void:
	for grain: Grain in _grains:
		if grain.age_s < 0.0:
			continue
		var share: float = floorf(grain.age_s * STEPS_S) / (RUN_S * STEPS_S)
		draw_rect(Rect2((to_local(grain.at) + grain.way * RUN_PX * share).round(), Vector2(2.0 if share < 0.5 else 1.0, 1.0)), grain.colour)
