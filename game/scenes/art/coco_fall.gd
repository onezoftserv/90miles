class_name CocoFall
extends Node2D
## la-tierra-viva: how a coconut shaken loose is seen to fall (CocoDrops, on every peer): it lets go of the
## crown it was drawn in, which draws one fewer (StructureLook.let_go), falls faster and faster in whole
## pixels to the place its shadow shows, and the pick-up it becomes hops once there. Drawing only: the
## keeper alone says when and where it lands and what it does.

## Seconds after it lands in which the pick-up laid there may still come from the host.
const HOP_WITHIN_S: float = 0.4
const SAME_PLACE_PX: float = 2.0

var session: CoopSession = null
var palms: Array[Palm] = []
var fall_s: float = 0.0
## Where a nut falls from when its palm has no look: straight up, this far.
var fall_px: float = 0.0
var nut: Texture2D = null

# palm index -> where its coconut let go, on this node.
var _from: Dictionary[int, Vector2] = {}
# The coconuts in the air: x and y, each drawn once.
var _nuts: Array[Vector2] = []
# Where one landed: [place, seconds since, whether the pick-up hopped].
var _landed: Array[Array] = []


func _init() -> void:
	set_process(false)


## The coconuts in the air now: [palm index, where it lands, seconds left].
func follow(drops: Array[Array]) -> void:
	var now: Array[Vector2] = []
	var falling: Dictionary[int, bool] = {}
	for drop: Array in drops:
		var left_s: float = float(drop[2])
		if left_s > fall_s or fall_s <= 0.0:
			continue
		var index: int = int(drop[0])
		falling[index] = true
		if not _from.has(index):
			_from[index] = _let_go(index, drop[1] as Vector2)
		now.append(place(_from[index], drop[1] as Vector2, 1.0 - left_s / fall_s))
	for index: int in _from.keys():
		if not falling.has(index):
			_from.erase(index)
	if now != _nuts:
		_nuts = now
		queue_redraw()


## Where a nut is after `share` of its fall: along the ground at one pace, downward faster and faster.
static func place(from: Vector2, to: Vector2, share: float) -> Vector2:
	var t: float = clampf(share, 0.0, 1.0)
	return Vector2(lerpf(from.x, to.x, t), lerpf(from.y, to.y, t * t)).round()


## One landed at `at`.
func land(at: Vector2) -> void:
	_landed.append([at.round(), 0.0, false])
	set_process(true)


func _process(delta: float) -> void:
	var still: Array[Array] = []
	for one: Array in _landed:
		one[1] = float(one[1]) + delta
		if not bool(one[2]):
			one[2] = _hop(one[0] as Vector2)
		if not bool(one[2]) and float(one[1]) < HOP_WITHIN_S:
			still.append(one)
	_landed = still
	set_process(not _landed.is_empty())


func _draw() -> void:
	if nut != null:
		for at: Vector2 in _nuts:
			draw_texture(nut, at - (nut.get_size() / 2.0).floor())


# The crown of palm `index` draws one fewer from now on; where that one hung.
func _let_go(index: int, to: Vector2) -> Vector2:
	var palm: Palm = palms[index] if index >= 0 and index < palms.size() and is_instance_valid(palms[index]) else null
	var look := palm.get_node_or_null(NodePath(StructureLook.NODE_NAME)) as StructureLook if palm != null else null
	if look == null or look.coconuts_drawn() <= 0:
		return to - Vector2(0.0, fall_px)
	return to_local(look.let_go(fall_s + HOP_WITHIN_S))


# The pick-up the host laid at `at` hops once, where it is.
func _hop(at: Vector2) -> bool:
	if session == null or not is_instance_valid(session) or session.pickups == null:
		return true
	for child: Node in session.pickups.get_children():
		var item := child as WorldItem
		if item != null and item.fly_left_s <= 0.0 and item.position.distance_to(at) <= SAME_PLACE_PX:
			item.bounce_left_s = WorldItem.BOUNCE_S
			return true
	return false
