class_name CritterBeats
extends RefCounted
## la-tierra-viva: what one small animal of the shore does while nobody bothers it (WildlifeCritter): it
## stands, and every few seconds does one thing in its own time: looks the other way, pecks or lifts its
## claws, or walks a few pixels and stops. A clock and a place beside its spot, never the spot itself, so
## how far it is from a threat or a player does not change. Its dice are its own, seeded by the spot, so two
## animals are never in step and nothing of the simulation is rolled. Drawing only.

enum Act { STAND, LOOK, BEAT, WALK }

## How far to the side and up or down of its spot it wanders: inside its own tile.
const REACH: Vector2 = Vector2(7.0, 3.0)
const LOOK_S: float = 0.7

var act: Act = Act.STAND
## Seconds into the act.
var clock_s: float = 0.0
## Where it stands from its spot, in whole pixels.
var place: Vector2 = Vector2.ZERO
## The way it faces, +1 east or -1 west.
var side: float = 1.0

var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _at: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _lasts_s: float = 0.0


func _init(seed_value: int = 0, faces: float = 1.0) -> void:
	_dice.seed = seed_value
	side = faces
	_stand(Vector2(0.0, 3.0))


## `delta` seconds of an animal of `kind` left alone.
func step(delta: float, kind: WildlifeKind) -> void:
	clock_s += delta
	if act == Act.WALK:
		_at = _at.move_toward(_to, kind.wander_px_s * delta)
		place = _at.round()
		if _at == _to:
			_stand(kind.rest_s)
		return
	if clock_s < _lasts_s:
		return
	if act == Act.LOOK:
		side = -side
	if act != Act.STAND:
		_stand(kind.rest_s)
		return
	var roll: float = _dice.randf()
	if roll < kind.walk_share:
		_walk()
	elif roll < kind.walk_share + kind.beat_share and kind.beat_count > 0:
		_begin(Act.BEAT, float(_dice.randi_range(1, kind.beat_count)) * kind.beat_s)
	else:
		side = -side
		_begin(Act.LOOK, LOOK_S)


## Something came near: it stops what it was doing and stands where it is.
func startle(rest_s: Vector2) -> void:
	if act != Act.STAND:
		_stand(rest_s)


## Back on its spot (after it was gone).
func reset(rest_s: Vector2) -> void:
	_at = Vector2.ZERO
	place = Vector2.ZERO
	_stand(rest_s)


func _walk() -> void:
	# To the farther side of its tile, so it always goes a few pixels.
	var east: bool = _at.x < 0.0 or (_at.x == 0.0 and _dice.randf() < 0.5)
	_to = Vector2(_dice.randf_range(REACH.x * 0.3, REACH.x) * (1.0 if east else -1.0), _dice.randf_range(-REACH.y, REACH.y)).round()
	side = 1.0 if _to.x >= _at.x else -1.0
	_begin(Act.WALK, INF)


func _stand(rest_s: Vector2) -> void:
	_begin(Act.STAND, _dice.randf_range(rest_s.x, rest_s.y))


func _begin(next: Act, lasts_s: float) -> void:
	act = next
	clock_s = 0.0
	_lasts_s = lasts_s
