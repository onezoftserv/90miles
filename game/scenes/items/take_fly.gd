class_name TakeFly
extends Node2D
## el-recogido (Don't Starve Together's pick-up, where the thing flies into the hands): where an
## item was taken, its icon flies to the player who took it and shrinks into them, on every peer.
## las-manos-en-la-obra D9 ("What is won flies to the hands"): the same flight brings a coconut from its palm,
## a fish out of the water, what was made off the bench and a gift from a teammate's hands: further off it
## takes longer and goes higher, whole until the hands close on it.
## Drawing only; it frees itself.

## Something reached the hands of `target`.
signal arrived(target: Node2D)

const LIFE_S: float = 0.22
## Past NEAR_PX each pixel adds this much to the flight, up to LONG_S.
const NEAR_PX: float = 24.0
const S_PER_PX: float = 0.006
const LONG_S: float = 0.45
## Where on the body it ends (the hands), from the body's feet.
const HANDS: Vector2 = Vector2(0.0, -12.0)
## de-mano-a-mano: what comes from somebody ends in the near one, on the side they are on: the hand of a body that
## reaches out there (gestures.txt `work`, down), from the feet.
const NEAR_HAND: Dictionary[Vector2i, Vector2] = {
	Vector2i.RIGHT: Vector2(5.0, -4.0),
	Vector2i.LEFT: Vector2(-5.0, -4.0),
	Vector2i.DOWN: Vector2(0.0, -4.0),
	Vector2i.UP: Vector2(6.0, -9.0),
}
## la-mano-a-la-vista: and beside one who is in the water: half as big its foot is over the water line there. Before the face
## of whoever swims, and lower than it before a wader's.
const WET_HAND: Vector2 = Vector2(8.0, 0.0)
const DEEP_HAND_Y: float = -4.0
## The hands close on it here: half its size for its last breath, never shrinking on the way, so it stays sharp.
const HALF_FROM: float = 0.8
const END_SCALE: float = 0.5
const HOP_PX: float = 6.0
const HOP_PER_PX: float = 0.18
const HOP_MAX_PX: float = 16.0
## de-mano-a-mano: from hand to hand it goes low, or it would cross both their faces, and gets there while whoever takes it
## still reaches for it (BodyGesture.TAKE).
## la-mano-a-la-vista: whole it is as big as a face. So it dips on its way, but for the water, and is small from here on.
const HAND_HOP_PX: float = -2.0
const HAND_S: float = 0.16
const HAND_HALF_FROM: float = 0.5
## la-mano-a-la-vista: side by side it stays by the giver while it is whole. Whoever takes it may be higher or lower in the
## picture: it keeps under the eyes of the two on the ground, and over them where only their heads are out of the water. So
## towards that side of them it goes first, and away from it last.
const HAND_EASE: float = 3.0
const HAND_LAST_EASE: float = 6.0

var from: Vector2 = Vector2.ZERO
var target: Node2D = null
var texture: Texture2D = null
## A catch: it comes out of the water where this peer drew the line, and not from `from`.
var fished: bool = false
## ahi-te-va: a throw brings its own time in the air and its own height; 0 is what the distance asks.
var life_s: float = 0.0
var hop_px: float = 0.0
## de-mano-a-mano: the side of `target` that whoever it comes from is on; ZERO for what comes from no hand. Told once, body
## from body, as it leaves: a throw is looked for and taken on one side.
var side: Vector2i = Vector2i.ZERO

var _age_s: float = 0.0
## de-mano-a-mano: from one hand into another beside it. Settled as it leaves: else whoever walks on meanwhile makes a
## throw of it half way, and it jumps back.
var _near: bool = false
## de-mano-a-mano: whoever hands it over with their back to us (null: nobody): it goes on the far side of them.
var _before: PlayerBody = null
## la-mano-a-la-vista: the side of that one's head it goes by, -1 left or 1 right (0: by none), into the hand on that side.
var _aside: float = 0.0
var _off: Vector2 = Vector2.ZERO


func _init() -> void:
	z_index = 3


## `giver` hands `item_id` to `taker` in `session`: it goes from hand to hand, and each turns to the other.
## de-mano-a-mano: out of the hand that holds it out (OfferLook) into the near one of whoever takes it.
static func hand_over(session: Node, giver: PlayerBody, taker: PlayerBody, item_id: StringName) -> void:
	if giver == null or taker == null:
		return
	# Everybody else has not heard yet that it is held out no more.
	var run_session := session as CoopSession
	Giving.of(run_session).show_offer(run_session.peer_of(giver), 0, "")
	var item := GameState.content.get_entry(&"items", item_id) as ItemData if GameState.content != null else null
	var toward: Vector2 = taker.global_position + taker.drawn_off - giver.global_position - giver.drawn_off
	var fly := TakeFly.new()
	fly.from = OfferLook.hand_of(giver, toward)
	fly.side = Facing.way_of(-toward)
	if fly.side == Vector2i.DOWN:
		fly._before = giver
		fly._aside = -1.0 if fly.from.x < giver.global_position.x + giver.drawn_off.x else 1.0
		fly.z_index = 0
	fly.target = taker
	fly.texture = PlantLooks.shown_icon(item, session) if item != null else null
	session.add_child(fly)
	for pair: Array in [[giver, taker], [taker, giver]]:
		var look := (pair[0] as PlayerBody).get_node_or_null(^"Look") as PlayerLook
		if look != null:
			if pair[0] == giver:
				look.let_go_of(item_id)
			var way: Vector2 = (pair[1] as PlayerBody).global_position - (pair[0] as PlayerBody).global_position
			look.gesture.play(BodyGesture.TAKE, way)
			# One who crouches or swims has no such gesture, and turns all the same.
			look.look_for(way)


## de-mano-a-mano: where what `body` throws `toward` somebody leaves their hand (global px): the one that goes back for the
## throw. Who crouches or swims has no such stroke: there it leaves the arm put out.
static func thrown_from(body: PlayerBody, toward: Vector2) -> Vector2:
	var look := body.get_node_or_null(^"Look") as PlayerLook
	var way: Vector2i = Facing.way_of(toward)
	if look == null or way == Vector2i.ZERO or look.pose not in [PlayerPose.Pose.STANDING, PlayerPose.Pose.WALK, PlayerPose.Pose.RUN]:
		return OfferLook.hand_of(body, toward)
	return look.global_position + SwingArc.back_hand(way) + Vector2(0.0, look.hands_drop())


func _ready() -> void:
	var look := target.get_node_or_null(^"Look") as PlayerLook if is_instance_valid(target) else null
	if look != null and fished:
		from = look.hands.fishing.caught(self, from)
	_lay(from)
	_near = side != Vector2i.ZERO and life_s <= 0.0 and _gap_px() <= NEAR_PX
	if look != null and life_s > 0.0:
		if side == Vector2i.ZERO:
			side = Facing.way_of(from - _hands())
		# se-te-ve-en-el-cuerpo: whoever is thrown something looks at it coming.
		look.look_for(Vector2(side) * PlayerLook.FACE_PX * 2.0)


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds of the flight.
func step(delta: float) -> void:
	_age_s += delta
	if _is_over():
		# el-rebote: the hands close on it, the body dips.
		if _age_s >= flight_s() and is_instance_valid(target):
			var look := target.get_node_or_null(^"Look")
			if look != null and look.has_method(&"bounce_take"):
				# se-te-ve-en-el-cuerpo: a throw is taken from where it came.
				look.call(&"bounce_take", Vector2(side) if life_s > 0.0 else Vector2.ZERO)
			arrived.emit(target)
		queue_free()
		return
	var t: float = progress()
	var to: Vector2 = _hands()
	var done := Vector2.ONE * t * t
	if _near and side.x != 0:
		done = Vector2(pow(t, HAND_EASE), 1.0 - pow(1.0 - t, HAND_EASE) if (to.y > from.y) != _is_deep() else pow(t, HAND_LAST_EASE))
	_lay((from + (to - from) * done + Vector2(0.0, -sin(PI * t) * height_px())).round())
	scale = Vector2.ONE * (END_SCALE if t >= (HAND_HALF_FROM if _near else HALF_FROM) else 1.0)
	queue_redraw()


# Draws it at `at`. Its place among the others is where it is on the ground: between whoever turns their back and the other.
func _lay(at: Vector2) -> void:
	global_position = at
	if is_instance_valid(_before) and is_instance_valid(target):
		global_position.y = minf(_before.global_position.y - 1.0, maxf(at.y, target.global_position.y + 1.0))
	_off = at - global_position


# Whether it is there, or has nobody left to go to.
func _is_over() -> bool:
	return _age_s >= flight_s() or not is_instance_valid(target)


## Seconds the whole flight takes: longer from further off.
func flight_s() -> float:
	if life_s > 0.0:
		return life_s
	return HAND_S if _near else clampf(LIFE_S + (_gap_px() - NEAR_PX) * S_PER_PX, LIFE_S, LONG_S)


## Where its middle is drawn now (global px).
func drawn_at() -> Vector2:
	return global_position + _off


## How high it goes.
func height_px() -> float:
	if hop_px > 0.0:
		return hop_px
	if _near:
		var look := target.get_node_or_null(^"Look") as PlayerLook if is_instance_valid(target) else null
		return HAND_HOP_PX if side.x != 0 and (look == null or not look.water.in_water()) else 0.0
	return clampf(_gap_px() * HOP_PER_PX, HOP_PX, HOP_MAX_PX)


## The share of its flight done, 0 to 1.
func progress() -> float:
	return clampf(_age_s / flight_s(), 0.0, 1.0)


# Whether of whoever takes it only the head is out of the water.
func _is_deep() -> bool:
	var look := target.get_node_or_null(^"Look") as PlayerLook
	return look != null and look.water.in_water() and OfferLook.is_deep(look.hands_drop())


func _gap_px() -> float:
	return from.distance_to(_hands()) if is_instance_valid(target) else 0.0


# Where the target's hands are drawn now: lower on a body in the water, whose head alone shows.
func _hands() -> Vector2:
	var look := target.get_node_or_null(^"Look") as PlayerLook
	var body := target as PlayerBody
	var off: Vector2 = body.drawn_off if body != null else Vector2.ZERO
	var hand: Vector2 = NEAR_HAND.get(side, HANDS)
	if _aside != 0.0:
		hand.x = OfferLook.HELD[Vector2i.UP][0].x * _aside
	if look == null:
		return target.global_position + off + hand
	var low: float = look.hands_drop()
	hand.y += low
	if look.water.in_water() and (side.x != 0 or _aside != 0.0):
		hand.x = WET_HAND.x * side.x if side.x != 0 else hand.x
		hand.y = DEEP_HAND_Y if side.x != 0 and OfferLook.is_deep(low) else minf(hand.y, WET_HAND.y)
	# por-donde-viene-la-ola: and moved with the planks they stand on, or beside the hull they swim at.
	return target.global_position + off + look.ride_px + hand


func _draw() -> void:
	var middle: Vector2 = _off / scale
	if texture != null:
		draw_texture(texture, middle - texture.get_size() / 2.0)
	else:
		draw_rect(Rect2(middle - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Color(0.95, 0.92, 0.84))
