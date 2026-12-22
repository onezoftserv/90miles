class_name GlideParts
extends Node
## los-bichos-vivos (art-pass "Bodies glide on a client's screen"): on a client, the drawn parts of a body
## whose place arrives ten times a second (a companion's figure and its shadow) walk from one place to the
## next instead of hopping (DrawnGlide). A child of that body, made only where it is wanted; the body keeps
## its synced place, and so does everything that is not one of its parts.

const NODE_NAME: StringName = &"Glide"

## How far from the body's own place its parts are drawn now.
var off: Vector2 = Vector2.ZERO
var _parts: Array[Node2D] = []
var _homes: Array[Vector2] = []
var _glide: DrawnGlide = DrawnGlide.new()


## Gives `body` a glide for `parts` when its place comes from another peer; null on the host and in a solo game.
static func give(body: Node2D, parts: Array[Node2D]) -> GlideParts:
	if not DrawnGlide.wanted(body):
		return null
	var made := GlideParts.new()
	made.name = NODE_NAME
	for part: Node2D in parts:
		if part != null:
			made._parts.append(part)
			made._homes.append(part.position)
	body.add_child(made)
	return made


func _process(delta: float) -> void:
	step(delta)


## Moves the drawing on by `delta`.
func step(delta: float) -> void:
	var body := get_parent() as Node2D
	if body == null:
		return
	off = _glide.follow(body.position, delta)
	for index: int in _parts.size():
		_parts[index].position = _homes[index] + off
