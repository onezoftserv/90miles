class_name BallFly
extends Node2D
## al-bate: a pitched or batted ball in the air, with its shadow under it. A pitch draws a ring that closes
## on its batter as it arrives; a batted ball marks where it will come down, for whoever runs to catch it.
## Drawing only, in the session's own coordinates; it frees itself.
## la-gente-tambien: it spins in quarter turns, a batted one leaves a trail and raises sand or water where it comes
## down, and a pitch stays at the batter's hands for as long as a late swing may still reach it.

const HANDS_PX: float = 12.0
const RING_FROM_PX: float = 22.0
const RING_TO_PX: float = 7.0
const RING: Color = Color(1.0, 0.95, 0.6, 0.9)
const RING_EDGE: Color = Color(0.12, 0.08, 0.1, 0.8)
const SHADOW: Color = Color(0.0, 0.0, 0.0, 0.35)
## Seconds to a quarter turn, and between two dots of the trail; the dots, the nearest the ball first.
const SPIN_S: float = 0.06
const TRAIL_S: float = 0.09
const TRAIL: Array[Color] = [Color(1.0, 0.95, 0.75, 0.8), Color(1.0, 0.95, 0.75, 0.55), Color(1.0, 0.95, 0.75, 0.3)]

var from: Vector2 = Vector2.ZERO
var to: Vector2 = Vector2.ZERO
var life_s: float = 1.0
var hop_px: float = 0.0
var texture: Texture2D = null
## The batter a pitch's ring closes on, or null.
var closes_on: Node2D = null
var marks_spot: bool = false
## la-gente-tambien: the look of the batter it goes to and its stance, or null; how long it stays at their hands;
## and how many dots it trails.
var batter: PlayerLook = null
var stance: BattingStance = null
var stays_s: float = 0.0
var trail: int = 0

var _age_s: float = 0.0


func _init() -> void:
	z_index = 3


func _ready() -> void:
	position = from


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds of the flight.
func step(delta: float) -> void:
	_age_s += delta
	if _age_s >= life_s + stays_s:
		_come_down()
		return
	if is_instance_valid(batter):
		# A pitch follows its batter, as the host's does.
		var body := batter.get_parent() as PlayerBody
		to = body.position + body.drawn_off
	position = from.lerp(to, progress()).round()
	queue_redraw()


## Somebody swung at it, or it is over: it is gone, and the batter with it out of their stance.
func leave() -> void:
	if is_instance_valid(stance):
		stance.queue_free()
	stance = null
	queue_free()


# Nobody swung: it is in the batter's hands. A batted one raises what it falls on, unless it is caught.
func _come_down() -> void:
	if is_instance_valid(batter):
		batter.bounce_take(from - to)
	if marks_spot and is_inside_tree() and not _someone_under():
		var ground: bool = not GroundLook.is_water(self, global_position)
		BeastFx.stamp(self, to + Vector2(0.0, BeastFx.GROUND_PX), BeastFx.Kind.PUFF if ground else BeastFx.Kind.SPLASH)
	leave()


func _someone_under() -> bool:
	var session := CoopSession.of(self)
	if session == null:
		return false
	return session.peer_ids().any(func(peer_id: int) -> bool:
		var body := session.body(peer_id)
		return body != null and not body.left_island and Toss.catches(body) and body.position.distance_to(to) <= AlBateTuning.standard().catch_tiles * PlayerBody.TILE_SIZE)


## The share of its flight done, 0 to 1.
func progress() -> float:
	return clampf(_age_s / maxf(life_s, 0.001), 0.0, 1.0)


func _draw() -> void:
	var t: float = progress()
	# The higher it is, the smaller its shadow.
	var high: float = sin(PI * t) * hop_px
	draw_rect(Rect2(-3.0, -1.0, 6.0, 2.0) if high < HANDS_PX else Rect2(-2.0, -1.0, 4.0, 2.0), SHADOW)
	if marks_spot:
		_draw_ring(to - position, RING_TO_PX)
	if is_instance_valid(closes_on):
		_draw_ring(closes_on.position - position - Vector2(0.0, HANDS_PX), lerpf(RING_FROM_PX, RING_TO_PX, t))
	for back: int in trail:
		var then: float = clampf((_age_s - TRAIL_S * (back + 1)) / maxf(life_s, 0.001), 0.0, 1.0)
		draw_rect(Rect2((from.lerp(to, then) - position + _over(then)).round() - Vector2.ONE, Vector2(2.0, 2.0)), TRAIL[mini(back, TRAIL.size() - 1)])
	var up: Vector2 = _over(t).round()
	if texture != null:
		var turns: int = floori(_age_s / SPIN_S) if t < 1.0 else 0
		draw_set_transform_matrix(HandsArt.turned(Vector2i(1, -1), [Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)][(turns if to.x >= from.x else -turns) & 3]).translated(up))
		draw_texture(texture, (-texture.get_size() / 2.0).round())
		draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		draw_rect(Rect2(up - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Color(0.95, 0.92, 0.84))


# How far over the ground it is at share `t` of its flight: from hands to hands, or from the stick to the ground.
func _over(t: float) -> Vector2:
	return Vector2(0.0, -HANDS_PX * (1.0 if not marks_spot else 1.0 - t) - sin(PI * t) * hop_px)


# Light on a dark edge, so that it reads on sand, on grass and at night.
func _draw_ring(at: Vector2, radius: float) -> void:
	draw_arc(at, radius, 0.0, TAU, 28, RING_EDGE, 3.0)
	draw_arc(at, radius, 0.0, TAU, 28, RING, 1.0)
