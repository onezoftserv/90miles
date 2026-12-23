class_name BeastFx
extends AnimatedSprite2D
## los-bichos-vivos: what an animal leaves as it moves, from one small sheet (tools/art/beats.py): a puff of
## dust, a splash, a ring on the water, the dust of a skid. It stands where it was made, plays once
## and frees itself. Drawing only: made on each peer from what that peer draws.

enum Kind {PUFF, SPLASH, RING, SKID}

const FRAMES: SpriteFrames = preload("res://assets/art/fx/beast_fx_frames.tres")
const NAMES: Array[StringName] = [&"puff", &"splash", &"ring", &"skid"]
## The line it stands on, from its picture's middle.
const GROUND_PX: float = 5.0
## No more than this many at once: a raid's worth.
const MOST: int = 24

static var _alive: int = 0


## A stamp of `kind` beside `by` (in its parent), standing on `at` in that parent's coordinates, sorted
## `behind_px` farther back than where it stands. Null when there are enough of them already, or `by`
## stands in nothing.
static func stamp(by: Node, at: Vector2, kind: Kind, behind_px: float = 0.0) -> BeastFx:
	var parent: Node = by.get_parent()
	if parent == null or not parent.is_inside_tree() or _alive >= MOST:
		return null
	var made := BeastFx.new()
	made.sprite_frames = FRAMES
	made.position = at.round() - Vector2(0.0, behind_px)
	made.offset = Vector2(0.0, behind_px - GROUND_PX)
	made.animation = NAMES[kind]
	parent.add_child(made)
	return made


## Whether `body` is over water in its session (never in a rig without one).
static func over_water(body: Node2D) -> bool:
	var session := CoopSession.of(body)
	if session == null or session.terrain == null:
		return false
	return TerrainQuery.is_water(session.terrain.terrain_at(Vector2i((session.to_local(body.global_position) / IslandLayout.TILE).floor())))


func _enter_tree() -> void:
	_alive += 1


func _exit_tree() -> void:
	_alive -= 1


func _ready() -> void:
	animation_finished.connect(queue_free)
	play(animation)
