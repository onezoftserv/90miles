class_name RunDust
extends Node2D
## la-polvareda (Don't Starve Together's footstep dust): a running body kicks up small puffs of sand
## at its heels, one every PUFF_EVERY_S, two at once as it sets off, each rising a little and fading.
## A child of the player's look, drawn behind the body; it keeps its puffs where they were kicked
## up (world positions), so they stay behind as the body runs on. Drawing only, on every peer, from
## the pose the body's synced states pick.

const PUFF_EVERY_S: float = 0.15
const LIFE_S: float = 0.5
const RISE_PX: float = 3.0
## A pale cream, lighter than the dry sand, so a puff reads on the beach as well as on grass.
const COLOR: Color = Color(1.0, 0.97, 0.88, 0.95)
## The heels: this far under the body's origin, and this far to either side, by turns.
const HEELS_PX: Vector2 = Vector2(3.0, 3.0)

var _puffs: Array[Vector3] = []
var _since_s: float = 0.0
var _was_running: bool = false
var _side: float = 1.0


func _init() -> void:
	show_behind_parent = true


## One frame: kicks up dust while `running`, ages the puffs. `facing` is the drawn direction of
## motion, so the puffs land at the heels, behind it.
func step(delta: float, running: bool, facing: Vector2) -> void:
	var heels: Vector2 = global_position + Vector2(0.0, HEELS_PX.y) - facing.normalized() * 4.0
	if running and not _was_running:
		_kick(heels)
		_kick(heels)
		_since_s = 0.0
	elif running:
		_since_s += delta
		if _since_s >= PUFF_EVERY_S:
			_since_s -= PUFF_EVERY_S
			_kick(heels)
	_was_running = running
	var kept: Array[Vector3] = []
	for puff: Vector3 in _puffs:
		puff.z += delta
		if puff.z < LIFE_S:
			kept.append(puff)
	_puffs = kept
	queue_redraw()


## How many puffs are in the air.
func puff_count() -> int:
	return _puffs.size()


func _kick(at: Vector2) -> void:
	_puffs.append(Vector3(at.x + HEELS_PX.x * _side, at.y, 0.0))
	_side = -_side


func _draw() -> void:
	for puff: Vector3 in _puffs:
		var t: float = clampf(puff.z / LIFE_S, 0.0, 1.0)
		var color := COLOR
		color.a *= 1.0 - t
		var at: Vector2 = to_local(Vector2(puff.x, puff.y - RISE_PX * t)).round()
		var size: float = 3.0 if t < 0.34 else (2.0 if t < 0.67 else 1.0)
		draw_rect(Rect2(at - Vector2(size, size) / 2.0, Vector2(size, size)), color)
