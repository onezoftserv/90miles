class_name BuildPuff
extends Node2D
## el-polvo (Don't Starve Together's build puff): where a build finishes, a ring of sand-coloured
## dust opens and fades, and the new structure's look lands with a squash that springs back
## (BodyBounce), on every peer that saw the work. Drawing only: it scales the look, never the
## structure, and frees itself.

const LIFE_S: float = 0.55
const COLOR: Color = Color(0.93, 0.85, 0.66, 0.9)
const RADIUS_PX: Vector2 = Vector2(4.0, 18.0)
const PUFFS: int = 8
## The landing's squash share (a spring kick).
const LAND_KICK: float = 0.3

## The new structure's look, which lands; null for a puff alone (a client's until what was built is there, `awaits`).
var look: Node2D = null
## de-la-mano-al-sitio: a thing drawn wide of its own spot (the raft): how wide its ring opens, how deep for that, of how
## many puffs, and the point of the look, from its origin, that stays where it is while it lands.
var radius_px: Vector2 = RADIUS_PX
var depth_share: float = 0.5
var puffs: int = PUFFS
var pivot: Vector2 = Vector2.ZERO
## quien-cae-suelta: a build that has only come half way (StructureLook): its dust, and none of the knocks that say
## that a build is done (CreatureSounds).
var half: bool = false
## quien-cae-suelta: a client's puff opens as its site is done, and what was built comes from the host a moment later: it
## lands in this one when it is there.
var awaits: bool = false
var bounce: BodyBounce = BodyBounce.new()
var _age_s: float = 0.0


func _init() -> void:
	z_index = 2


func _ready() -> void:
	if is_instance_valid(look):
		land(look)


# What came to stand on its spot since it opened.
func _find() -> void:
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		var made := node as Node2D
		if made == null or made.get_parent() != get_parent() or not made.position.is_equal_approx(position):
			continue
		var drawn := made.get_node_or_null(^"Look") as Node2D
		if drawn != null:
			awaits = false
			land(drawn)
		return


## `thing`'s look lands in it.
func land(thing: Node2D) -> void:
	look = thing
	bounce.kick(LAND_KICK)
	_squash(bounce.scale(0.0))


## de-la-mano-al-sitio: it opens under the picture of `size` that stands bottom-centre `off` from its thing's spot.
func spread_over(size: Vector2, off: Vector2) -> void:
	pivot = off
	position += off
	radius_px = Vector2(size.x * 0.4, size.x * 0.65)
	depth_share = 0.25
	puffs = PUFFS * 2


func _squash(share: Vector2) -> void:
	look.scale = share
	if pivot != Vector2.ZERO:
		look.position = (pivot * (Vector2.ONE - share)).round()


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds.
func step(delta: float) -> void:
	_age_s += delta
	if awaits:
		_find()
	bounce.step(delta, false)
	if is_instance_valid(look):
		_squash(bounce.scale(0.0) if _age_s < LIFE_S else Vector2.ONE)
	if _age_s >= LIFE_S:
		queue_free()
		return
	queue_redraw()


## The share of its life gone, 0 to 1.
func progress() -> float:
	return clampf(_age_s / LIFE_S, 0.0, 1.0)


func _draw() -> void:
	var t: float = progress()
	var radius: float = lerpf(radius_px.x, radius_px.y, 1.0 - (1.0 - t) * (1.0 - t))
	var color := COLOR
	color.a *= 1.0 - t
	for i: int in puffs:
		var angle: float = TAU * (float(i) + 0.5) / float(puffs)
		draw_circle((Vector2(cos(angle), sin(angle) * depth_share) * radius).round(), roundf(2.5 * (1.0 - t)) + 1.0, color)
