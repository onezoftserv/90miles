class_name DinghyDrop
extends Node2D
## la-gente-tambien (art-pass "The guard rows a friend back"): the coast guard's dinghy, which sets a player it had
## rowed away down on the landing beach (SinGasolina). It lies at the water's edge beside them as they are put over
## its side, and rows out to sea and is gone. A child of the body's parent on every peer for as long as it takes.
## Nobody waits for it: the player is ashore and free from the instant the host says so. Drawing only.

## It is off again, for sound.
signal shoved_off

const CREW: int = 2
## The seat the one it brings sat in (DinghyCrew.SEATS), how long they take from there to the sand, and the most of
## that way that is seen: a landing beach can lie well inland.
const SEAT: int = 2
const OVER_S: float = 0.4
const THROWN_PX: float = 30.0
const LIES_S: float = 0.8
const AWAY_S: float = 2.8
const AWAY_PX: float = 88.0
const FADE_S: float = 0.6
## How far the water may be, and how far past its edge the keel's middle lies: longer along the boat than across it.
const REACH_PX: float = 112.0
const KEEL_PX: Vector2 = Vector2(28.0, 12.0)
const LOOK_PX: float = 4.0

var age_s: float = 0.0
## The way out to sea, and how much water there is that way.
var way: Vector2 = Vector2.LEFT
var room_px: float = AWAY_PX
var boat: DinghyLook = null
var _body: PlayerBody = null
var _look: PlayerLook = null
var _lay: Vector2 = Vector2.ZERO
var _landed: bool = false
var _off: bool = false


## Shows `body` brought to where it stands now. Null with no water near, or where this peer sees nothing of it.
static func bring(body: PlayerBody, look: PlayerLook) -> DinghyDrop:
	var parent := body.get_parent() as CanvasItem
	if not body.is_inside_tree() or parent == null or not parent.is_visible_in_tree():
		return null
	var best: Vector2 = Vector2.ZERO
	var best_px: float = INF
	for toward: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP] as Array[Vector2]:
		var edge: float = _edge_px(body, toward)
		if edge < best_px:
			best_px = edge
			best = toward
	if best == Vector2.ZERO:
		return null
	var made := DinghyDrop.new()
	made.way = best
	made._body = body
	made._look = look
	made._lay = body.global_position + best * (best_px + _keel_px(best))
	made.room_px = 0.0
	while made.room_px < AWAY_PX and GroundLook.is_water(body, made._lay + best * (made.room_px + _keel_px(best))):
		made.room_px += LOOK_PX
	parent.add_child(made)
	made._put()
	return made


# How far `toward` the water begins that the boat fits in; INF when there is none.
static func _edge_px(body: PlayerBody, toward: Vector2) -> float:
	var px: float = 0.0
	while px <= REACH_PX:
		if GroundLook.is_water(body, body.global_position + toward * px) and GroundLook.is_water(body, body.global_position + toward * (px + _keel_px(toward) * 2.0)):
			return px
		px += LOOK_PX
	return INF


static func _keel_px(toward: Vector2) -> float:
	return KEEL_PX.x if toward.x != 0.0 else KEEL_PX.y


func _init() -> void:
	add_to_group(&"art_view")
	y_sort_enabled = true


func _put() -> void:
	boat = DinghyLook.new()
	add_child(boat)
	# Its bow is out to sea already.
	boat.show_at(_lay - way, false)
	step(0.0)
	_look.acts.haul((boat.place_of(SEAT, false) - Vector2(0.0, DinghyCrew.SEAT_LIFT_PX) - _body.global_position).limit_length(THROWN_PX), OVER_S)


func _process(delta: float) -> void:
	step(delta)


## One frame of its stay and its way out.
func step(delta: float) -> void:
	age_s += delta
	var gone_s: float = age_s - LIES_S
	var share: float = clampf(gone_s / AWAY_S, 0.0, 1.0)
	boat.show_at((_lay + way * room_px * share * share).round(), false)
	boat.step_crew(delta, CREW, false)
	if age_s >= OVER_S and not _landed:
		_landed = true
		if is_instance_valid(_look) and is_instance_valid(_body) and not _body.left_island:
			_look.bounce.kick(_look.bounce.tuning.hit_kick)
			if GroundLook.is_dry(_body, _body.global_position):
				BeastFx.stamp(_body, _body.position + Vector2(0.0, BeastFx.GROUND_PX), BeastFx.Kind.PUFF)
	if gone_s >= 0.0 and not _off:
		_off = true
		BeastFx.stamp(self, (get_parent() as Node2D).to_local(boat.global_position - way * _keel_px(way)), BeastFx.Kind.SPLASH)
		shoved_off.emit()
	modulate.a = clampf(ceilf((AWAY_S - gone_s) / FADE_S * 4.0) / 4.0, 0.0, 1.0)
	if gone_s >= AWAY_S:
		queue_free()
