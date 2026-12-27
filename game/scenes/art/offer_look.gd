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
	Vector2i.UP: [Vector2(3.0, -14.0), Vector2(3.0, -16.0)],
}
## On a knee the hands are so much lower.
const KNEE_PX: float = 3.0
## de-mano-a-mano: beside a body that is in the water its middle is no lower than this: held over the water line, not in it.
const DRY_Y: float = -3.0
## And of who swims and faces us only the head shows: so much further on it is off their face, before the ring of foam.
const CLEAR_PX: float = 6.0
const FPS: float = 3.0
const WAIT_STEPS: int = 3
## Over whoever takes it: one who lies with their head this way would cover all of it.
const OVER_Z: int = 1

## What is held out now, or null.
var gift: Giving.Gift = null
var _age_s: float = 0.0
var _way: Vector2i = Vector2i.DOWN
var _shown: Array = []


func take(body: PlayerBody, delta: float) -> void:
	var now: Giving.Gift = Giving.by(body)
	_age_s = _age_s + delta if now == gift else 0.0
	gift = now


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
		return Vector2(at.x * way.x, minf(at.y + low, DRY_Y))
	var clear: float = CLEAR_PX if way == Vector2i.DOWN and low >= PlayerPose.SWIM_DROP_PX - 2.0 else 0.0
	return at + Vector2(0.0, low + clear)


## Where the thing that `body` hands on leaves their hand (global px): where this peer last drew it, or where the arm
## gets to that they put out `toward` somebody.
static func hand_of(body: PlayerBody, toward: Vector2) -> Vector2:
	var look := body.get_node_or_null(^"Look") as PlayerLook
	if look == null:
		return body.global_position + body.drawn_off + point(_or_down(toward), true, 0.0)
	var held: OfferLook = look.hands.offered
	if held.visible and not held._shown.is_empty():
		return held.to_global(point(held._way, held._shown[3], held._shown[2]))
	return look.global_position + point(_or_down(toward), true, look.hands_drop())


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
	var now: Array = [gift.item, _way, low, reaches()]
	if now != _shown:
		_shown = now
		queue_redraw()


func _draw() -> void:
	if gift == null or gift.item == null:
		return
	var icon: Texture2D = PlantLooks.shown_icon(gift.item, self)
	if icon == null:
		return
	draw_texture(icon, (point(_way, _shown[3], _shown[2]) - icon.get_size() / 2.0).round())
