class_name FireOut
extends Node2D
## la-candela-viva (art-pass "A fire dies"): what is seen where a fire goes out: its flame drops to a tongue and
## a spark, a puff of white smoke climbs and a few thin ones after it, and a fire made on the ground leaves a
## burnt place on the sand that is gone in a moment. Stands by itself, since a fogatica's own node goes with its
## fire, and frees itself. Drawing only.

const FLAME_FPS: float = 8.0
## Thick white smoke, then the last thin puffs, in seconds of its life.
const THICK_S: float = 0.7
const SMOKES_S: float = 2.2
const SCORCH_S: PackedFloat32Array = [1.4, 2.0, 2.6]
const SMOKE_FROM_PX: float = 9.0

## A fire made on the ground: it leaves its burnt place.
var scorched: bool = false
## It burned with a flame, which drops first (scrub that only smouldered had none).
var flaming: bool = true
## Put out by the rain: more steam.
var wet: bool = false
var smoke: SmokeColumn = SmokeColumn.new()
var _flame: Node2D = Node2D.new()
var _age_s: float = 0.0
var _shown: Vector2i = Vector2i(-1, -1)


func _init() -> void:
	add_to_group(&"art_view")
	_flame.material = CandelaArt.bright()
	_flame.draw.connect(_draw_flame)
	add_child(_flame)
	smoke.position = Vector2(0.0, -SMOKE_FROM_PX)
	smoke.height_px = 22.0
	smoke.life_s = 1.3
	smoke.count = 6
	add_child(smoke)


## Where the fire at `at` of `parent` goes out. Null when there is nowhere to show it.
static func show_at(parent: Node, at: Vector2, on_the_ground: bool, in_rain: bool) -> FireOut:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree() or parent.is_queued_for_deletion():
		return null
	var out := FireOut.new()
	out.scorched = on_the_ground
	out.wet = in_rain
	out.position = at
	parent.add_child(out)
	return out


func _ready() -> void:
	step(0.0)


func _process(delta: float) -> void:
	step(delta)


## `delta` seconds on.
func step(delta: float) -> void:
	_age_s += delta
	var thick: bool = _age_s < THICK_S * (1.6 if wet else 1.0)
	smoke.tone = SmokeColumn.Tone.WHITE if thick and not HurtCues.reduce_flashes else SmokeColumn.Tone.PALE
	smoke.count = 6 if thick else 3
	smoke.thin = 0 if thick else 2
	smoke.feeding = _age_s < SMOKES_S
	var now := Vector2i(flame_frame(), scorch_frame())
	if now != _shown:
		_shown = now
		_flame.queue_redraw()
		queue_redraw()
	if _age_s >= SMOKES_S and smoke.puffs() == 0 and now == Vector2i(-1, -1):
		queue_free()


## The dying flame's picture now, -1 once it is out.
func flame_frame() -> int:
	var frame: int = floori(_age_s * FLAME_FPS)
	return frame if flaming and frame < CandelaArt.frame_count(&"flame_dying") else -1


## The burnt place's picture now, -1 when there is none.
func scorch_frame() -> int:
	if not scorched:
		return -1
	for frame: int in SCORCH_S.size():
		if _age_s < SCORCH_S[frame]:
			return frame
	return -1


func _draw() -> void:
	CandelaArt.draw(self, &"scorch", scorch_frame(), Vector2.ZERO)


func _draw_flame() -> void:
	CandelaArt.draw(_flame, &"flame_dying", flame_frame(), Vector2.ZERO)
