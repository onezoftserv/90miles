class_name OfferLook
extends Node2D
## se-te-ve-en-el-cuerpo (art-pass "Giving is seen"): what a body holds out to somebody else, in its hand for as long as
## it does (Giving): on one knee beside whoever lies there and beside an animal, with the arm out to whoever stands. A
## child of HandsLook. Drawing only.

## Where the thing is, from the body, by the way faced (left is right mirrored): held out, and with the hands a little
## further on.
const HELD: Dictionary[Vector2i, Array] = {
	Vector2i.RIGHT: [Vector2(9.0, -7.0), Vector2(11.0, -6.0)],
	Vector2i.DOWN: [Vector2(1.0, -4.0), Vector2(1.0, -2.0)],
	# la-mano-a-la-vista: beside the head and not behind it, on the side of whoever it is for (`reach`).
	Vector2i.UP: [Vector2(9.0, -14.0), Vector2(9.0, -16.0)],
}
## On a knee the hands are so much lower.
const KNEE_PX: float = 3.0
## de-mano-a-mano: beside a body that is in the water its middle is no lower than this: held over the water line, not in it.
const DRY_Y: float = -3.0
## la-mano-a-la-vista: beside one who swims it is held this high: only a head is out of the water, with the eyes right over
## the line, and lower it would lie on them.
const OVER_EYES_Y: float = -7.0
const DEEP_PX: float = 8.0
## la-mano-a-la-vista: beside whoever stands or swims close by it is held no nearer to the middle of them than MEET_PX: there
## it ends before their eyes, however much higher or lower in the picture they are. It comes no nearer to the giver's than
## CLOSE_PX. So near it is held at NEAR_Y, under the giver's own eyes.
const MEET_PX: float = 11.0
const CLOSE_PX: float = 5.0
const NEAR_Y: float = -2.0
## Two who hold something out to each other side by side hold it this near to themselves, or one thing would hide the other.
const SWAP_PX: float = 4.0
## And of who swims and faces us only the head shows: so much further on it is off their face, before the ring of foam.
const CLEAR_PX: float = 6.0
const FPS: float = 3.0
const WAIT_STEPS: int = 3
## Over whoever takes it: one who lies with their head this way would cover all of it.
const OVER_Z: int = 1

## What is held out now, or null.
var gift: Giving.Gift = null
var _age_s: float = 0.0
# la-mano-a-la-vista: whether the one it is for holds something out to this body, too.
var _swaps: bool = false
var _way: Vector2i = Vector2i.DOWN
var _shown: Array = []


func take(body: PlayerBody, delta: float) -> void:
	var now: Giving.Gift = Giving.by(body)
	_age_s = _age_s + delta if now == gift else 0.0
	gift = now
	var back: Giving.Gift = Giving.by(gift.to) if gift != null and is_instance_valid(gift.to) else null
	_swaps = back != null and back.to == body


## Whether the arm is stretched out all the way now: it begins so, for most of what is given is given in less than a beat.
func reaches() -> bool:
	return floori(_age_s * FPS) % WAIT_STEPS == 0


## Whether the body goes down on a knee for it.
func kneels() -> bool:
	return gift != null and gift.low


## de-mano-a-mano: the middle of the thing from the body, held out along `way`, with the arm out all the way (`far`), `low`
## px lower for one on a knee, wading or swimming. Nothing else knows where it is drawn.
static func point(way: Vector2i, far: bool, low: float) -> Vector2:
	var at: Vector2 = HELD[Vector2i.RIGHT if way.x != 0 else way][1 if far else 0]
	if way.x != 0:
		return Vector2(at.x * way.x, dry_y(at.y + low, low))
	var clear: float = CLEAR_PX if way == Vector2i.DOWN and is_deep(low) else 0.0
	return at + Vector2(0.0, low + clear)


## la-mano-a-la-vista: the same for somebody who stands `toward` from the body: nearer when they are close by, and past the
## side of the head they are on when they stand above. `lies`: they are on the ground, and it is held over them. `swaps`: they
## hold something out as well.
static func reach(toward: Vector2, way: Vector2i, far: bool, low: float, lies: bool = false, swaps: bool = false) -> Vector2:
	var at: Vector2 = point(way, far, low)
	if way == Vector2i.UP and toward.x <= -PlayerLook.FACE_PX:
		at.x = -at.x
	var room: float = SWAP_PX if swaps else maxf(absf(toward.x) - MEET_PX, CLOSE_PX)
	if way.x != 0 and not lies and room < absf(at.x):
		return Vector2(room * way.x, dry_y(NEAR_Y + low, low)).round()
	return at


## How low a thing at `y` may be held beside a body whose hands are `low` px lower than on one who stands on dry ground.
static func dry_y(y: float, low: float) -> float:
	return OVER_EYES_Y if is_deep(low) else y if low <= 0.0 else minf(y, DRY_Y)


## Whether of a body whose hands are `low` px lower only the head is out of the water: a swimmer, or who wades up to the neck.
static func is_deep(low: float) -> bool:
	return low >= DEEP_PX


## Where the thing that `body` hands on leaves their hand (global px): where this peer last drew it, or where the arm
## gets to that they put out `toward` somebody.
static func hand_of(body: PlayerBody, toward: Vector2) -> Vector2:
	var look := body.get_node_or_null(^"Look") as PlayerLook
	if look == null:
		return body.global_position + body.drawn_off + reach(toward, _or_down(toward), true, 0.0)
	var held: OfferLook = look.hands.offered
	if held.visible and not held._shown.is_empty():
		return held.to_global(held._shown[4])
	return look.global_position + reach(toward, _or_down(toward), true, look.hands_drop())


static func _or_down(toward: Vector2) -> Vector2i:
	var way: Vector2i = Facing.way_of(toward)
	return way if way != Vector2i.ZERO else Vector2i.DOWN


## Follows the hands of `look` as it is drawn now.
func hold(look: PlayerLook) -> void:
	var shown: bool = gift != null and gift.item != null and look.holds_out()
	if shown != visible:
		visible = shown
	if not shown:
		return
	_way = Facing.way_of(look.facing_way())
	z_index = 0 if _way == Vector2i.UP else OVER_Z
	var low: float = look.hands_drop() if look.hands_drop() > 0.0 else KNEE_PX if kneels() else 0.0
	var now: Array = [gift.item, _way, low, reaches(), reach(look.hands.toward, _way, reaches(), low, gift.low, _swaps)]
	if now != _shown:
		_shown = now
		queue_redraw()


func _draw() -> void:
	if gift == null or gift.item == null:
		return
	var icon: Texture2D = PlantLooks.shown_icon(gift.item, self)
	if icon == null:
		return
	draw_texture(icon, (_shown[4] as Vector2 - icon.get_size() / 2.0).round())
