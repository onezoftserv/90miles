class_name ScreenShake
extends Node
## el-temblor (Don't Starve Together's camera shake on a big hit): the local player's camera
## shakes when their health drops by a big hit at once (a shark's strike, the tiger), harder the
## bigger the hit, and settles in a moment. Drawing only, on this peer: it moves the camera's
## offset, never the body, and does nothing while the camera is not this peer's. "Temblor
## de pantalla" (HurtCues.shake_share) softens it or turns it off.

const NODE_NAME: StringName = &"ScreenShake"
## A drop smaller than this in one frame is not a big hit (drains, bleeding, a crab's pinch).
const BIG_HIT: float = 12.0
## Health lost that gives full shake.
const FULL_AT: float = 50.0
## The farthest the camera moves at full shake, in pixels, and how fast the shake settles (a share
## of full shake a second).
const MAX_PX: float = 4.0
const SETTLE_PER_S: float = 2.0

## 0 to 1: how hard it shakes now (the offset grows with its square).
var trauma: float = 0.0

var _body: PlayerBody = null
var _last_health: float = -1.0
var _rng := RandomNumberGenerator.new()


## Puts a shake on `body` (its camera), once.
static func attach(body: PlayerBody) -> ScreenShake:
	var found := body.get_node_or_null(NodePath(NODE_NAME)) as ScreenShake
	if found != null:
		return found
	var made := ScreenShake.new()
	made.name = NODE_NAME
	made._body = body
	body.add_child(made)
	return made


func _ready() -> void:
	if _body == null:
		_body = get_parent() as PlayerBody
	_rng.seed = hash(String(_body.name)) if _body != null else 0


func _process(delta: float) -> void:
	step(delta)


## Adds `amount` (0 to 1) of shake.
func kick(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)


## One frame of `delta` seconds: reads the health, settles the shake and moves the camera.
func step(delta: float) -> void:
	if _body == null or not is_instance_valid(_body) or _body.meters == null:
		return
	var health: float = _body.meters.health
	if _last_health >= 0.0 and _last_health - health >= BIG_HIT:
		kick((_last_health - health) / FULL_AT)
	_last_health = health
	trauma = maxf(0.0, trauma - SETTLE_PER_S * delta)
	var camera: Camera2D = _body.camera
	if camera == null:
		return
	if trauma <= 0.0 or HurtCues.shake_share <= 0.0 or not camera.enabled:
		camera.offset = Vector2.ZERO
		return
	var push: float = MAX_PX * trauma * trauma * HurtCues.shake_share
	camera.offset = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)) * push
