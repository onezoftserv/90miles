class_name HeldLight
extends Node2D
## la-candela-viva (art-pass "A light in the hand"): the torch or the chismosa a player carries lit, in the hand
## of the body as it is drawn: held out to the side it faces, before it when it comes towards us and behind it
## when it goes away, up a pixel with the step, lower in a crouch, its flame blown back by the walk and by a
## strong wind. A child of the carrier's look, so it is drawn with the body and hidden with it. It follows the
## light and never moves it. Drawing only.

## Where the hand is, and where the flame stands from it, by the way faced (left is right mirrored).
const HANDS: Dictionary[Vector2i, Vector2] = {
	Vector2i.RIGHT: Vector2(4.0, -5.0), Vector2i.DOWN: Vector2(5.0, -5.0), Vector2i.UP: Vector2(7.0, -6.0),
}
const STICK_TIPS: Dictionary[Vector2i, Vector2] = {
	Vector2i.RIGHT: Vector2(5.0, -7.0), Vector2i.DOWN: Vector2(3.0, -7.0), Vector2i.UP: Vector2(3.0, -7.0),
}
const LAMP_TIP: Vector2 = Vector2(0.0, -5.0)
## A lamp carried away from us is held out a little more, or the body hides it whole.
const LAMP_OUT: Vector2 = Vector2(2.0, 0.0)
const WAYS: Dictionary[Vector2i, String] = {Vector2i.RIGHT: "_side", Vector2i.DOWN: "_down", Vector2i.UP: "_up"}
const FLAME_FPS: float = 8.0
## The flame stays blown back this long after the last step.
const SETTLES_S: float = 0.12
## The palms' lean that blows a flame over.
const BLOWN_BY: float = 0.6

var spot: LightSpot = null
var _look: PlayerLook = null
var _flame: Node2D = Node2D.new()
var _clock_s: float = 0.0
var _way: Vector2i = Vector2i.DOWN
var _moved_s: float = INF
var _shown: Array = []


func _init() -> void:
	name = &"HeldLight"
	_flame.material = CandelaArt.bright()
	_flame.draw.connect(_draw_flame)
	add_child(_flame)


## `of_spot` in the hand of `body` as this peer draws it; null when the body has no look (a test's).
static func give(of_spot: LightSpot, body: Node2D) -> HeldLight:
	var look := body.get_node_or_null(^"Look") as PlayerLook if is_instance_valid(body) else null
	if look == null:
		return null
	var held := HeldLight.new()
	held.spot = of_spot
	held._look = look
	look.add_child(held)
	# In the hand from its first frame.
	held.step(0.0)
	return held


func _process(delta: float) -> void:
	if not is_instance_valid(spot) or spot.dying:
		queue_free()
		return
	step(delta)


## Follows the hand, `delta` seconds on.
func step(delta: float) -> void:
	_clock_s += delta
	_moved_s = 0.0 if _look.facing.moving() else _moved_s + delta
	_way = Facing.way_of(_look.facing_way())
	visible = PlayerPose.shows_body(_look.pose) and not PlayerPose.lies(_look.pose) and _look.sprite.visible
	show_behind_parent = _way == Vector2i.UP
	position = hand() + _look.acts.off_px
	var now: Array = [_way, blown(), flame_frame()]
	if now != _shown:
		_shown = now
		queue_redraw()
		_flame.queue_redraw()


## Where the hand is on the body, in whole pixels: up one on every other step of a walk, down in a crouch.
func hand() -> Vector2:
	var at: Vector2 = HANDS[_key()] * _mirror()
	if _way == Vector2i.UP and not _held_three_ways():
		at += LAMP_OUT
	var step_up: float = 1.0 if _look.facing.moving() and _look.sprite.frame % 3 == 1 else 0.0
	return at + Vector2(0.0, _look.hands_drop() - step_up)


## The way the flame is blown: 0 upright, 1 to the right, -1 to the left.
func blown() -> int:
	if _moved_s < SETTLES_S and _way.x != 0:
		return -_way.x
	var wind: float = SmokeColumn.wind_at(_look.global_position)
	return signi(roundi(wind)) if absf(wind) >= BLOWN_BY else 0


func flame_frame() -> int:
	return 0 if HurtCues.reduce_flashes else posmod(floori(_clock_s * FLAME_FPS), 2)


## Where the flame's foot stands from the hand.
func tip() -> Vector2:
	return (STICK_TIPS[_key()] if _held_three_ways() else LAMP_TIP) * _mirror()


func _key() -> Vector2i:
	return Vector2i.RIGHT if _way.x != 0 else _way


func _mirror() -> Vector2:
	return Vector2(-1.0 if _way == Vector2i.LEFT else 1.0, 1.0)


func _held_three_ways() -> bool:
	return CandelaArt.FRAMES.has_animation(StringName(String(spot.kind.holder) + WAYS[_key()]))


func _draw() -> void:
	if spot == null or spot.kind == null or spot.kind.holder.is_empty():
		return
	var name_now: String = String(spot.kind.holder) + (WAYS[_key()] if _held_three_ways() else "")
	CandelaArt.draw(self, StringName(name_now), 0, Vector2.ZERO, _mirror())


func _draw_flame() -> void:
	if spot == null or spot.kind == null or spot.kind.flame.is_empty():
		return
	CandelaArt.draw_flame(_flame, spot.kind.flame, flame_frame(), tip(), blown())
