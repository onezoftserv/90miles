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
## The hands close on it here: half its size for its last breath, never shrinking on the way, so it stays sharp.
const HALF_FROM: float = 0.8
const END_SCALE: float = 0.5
const HOP_PX: float = 6.0
const HOP_PER_PX: float = 0.18
const HOP_MAX_PX: float = 16.0

var from: Vector2 = Vector2.ZERO
var target: Node2D = null
var texture: Texture2D = null
## A catch: it comes out of the water where this peer drew the line, and not from `from`.
var fished: bool = false
## ahi-te-va: a throw brings its own time in the air and its own height; 0 is what the distance asks.
var life_s: float = 0.0
var hop_px: float = 0.0

var _age_s: float = 0.0


func _init() -> void:
	z_index = 3


## `giver` hands `item_id` to `taker` in `session`: it goes from hand to hand, and each turns to the other.
static func hand_over(session: Node, giver: PlayerBody, taker: PlayerBody, item_id: StringName) -> void:
	if giver == null or taker == null:
		return
	var item := GameState.content.get_entry(&"items", item_id) as ItemData if GameState.content != null else null
	var fly := TakeFly.new()
	fly.from = giver.global_position + giver.drawn_off + HANDS
	fly.target = taker
	fly.texture = PlantLooks.shown_icon(item, session) if item != null else null
	session.add_child(fly)
	for pair: Array in [[giver, taker], [taker, giver]]:
		var look := (pair[0] as PlayerBody).get_node_or_null(^"Look") as PlayerLook
		if look != null:
			look.gesture.play(BodyGesture.TAKE, (pair[1] as PlayerBody).global_position - (pair[0] as PlayerBody).global_position)


func _ready() -> void:
	var look := target.get_node_or_null(^"Look") as PlayerLook if is_instance_valid(target) else null
	if look != null and fished:
		from = look.hands.fishing.caught(self, from)
	global_position = from
	if look != null and life_s > 0.0:
		# se-te-ve-en-el-cuerpo: whoever is thrown something looks at it coming.
		look.look_for(from - _hands())


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds of the flight.
func step(delta: float) -> void:
	_age_s += delta
	var whole_s: float = flight_s()
	if _age_s >= whole_s or target == null or not is_instance_valid(target):
		# el-rebote: the hands close on it, the body dips.
		if _age_s >= whole_s and is_instance_valid(target):
			var look := target.get_node_or_null(^"Look")
			if look != null and look.has_method(&"bounce_take"):
				# se-te-ve-en-el-cuerpo: a throw is taken from where it came.
				look.call(&"bounce_take", from - _hands() if life_s > 0.0 else Vector2.ZERO)
			arrived.emit(target)
		queue_free()
		return
	var t: float = progress()
	var to: Vector2 = _hands()
	global_position = (from.lerp(to, t * t) + Vector2(0.0, -sin(PI * t) * height_px())).round()
	scale = Vector2.ONE * (END_SCALE if t >= HALF_FROM else 1.0)
	queue_redraw()


## Seconds the whole flight takes: longer from further off.
func flight_s() -> float:
	return life_s if life_s > 0.0 else clampf(LIFE_S + (_gap_px() - NEAR_PX) * S_PER_PX, LIFE_S, LONG_S)


## How high it goes.
func height_px() -> float:
	return hop_px if hop_px > 0.0 else clampf(_gap_px() * HOP_PER_PX, HOP_PX, HOP_MAX_PX)


## The share of its flight done, 0 to 1.
func progress() -> float:
	return clampf(_age_s / flight_s(), 0.0, 1.0)


func _gap_px() -> float:
	return from.distance_to(_hands()) if is_instance_valid(target) else 0.0


# Where the target's hands are drawn now: lower on a body in the water, whose head alone shows.
func _hands() -> Vector2:
	var look := target.get_node_or_null(^"Look") as PlayerLook
	var body := target as PlayerBody
	var off: Vector2 = body.drawn_off if body != null else Vector2.ZERO
	# por-donde-viene-la-ola: and moved with the planks they stand on, or beside the hull they swim at.
	return target.global_position + off + HANDS + (look.ride_px + Vector2(0.0, look.hands_drop()) if look != null else Vector2.ZERO)


func _draw() -> void:
	if texture != null:
		draw_texture(texture, -texture.get_size() / 2.0)
	else:
		draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), Color(0.95, 0.92, 0.84))
