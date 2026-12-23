class_name RunDust
extends Node2D
## la-polvareda (Don't Starve Together's footstep dust): a running body kicks up small puffs of sand
## at its heels, one every PUFF_EVERY_S, two at once as it sets off, each rising a little and fading.
## las-manos-en-la-obra D10: two more go before its feet as it pulls up, and every puff has the colours of the
## ground it came from (GroundDust): cream on the sand, green litter in the woods, none on rock or planks.
## A child of the player's look, drawn behind the body; it keeps its puffs where they were kicked
## up (world positions), so they stay behind as the body runs on. Drawing only, on every peer, from
## the pose the body's synced states pick.

const PUFF_EVERY_S: float = 0.15
const LIFE_S: float = 0.5
const RISE_PX: float = 3.0
## How a puff fades: whole steps, by the share of its life gone.
const SIZES: PackedInt32Array = [2, 4, 3, 2]
const ALPHAS: PackedFloat32Array = [1.0, 1.0, 0.75, 0.5]
## The heels: this far under the body's origin, and this far to either side, by turns; and how far before
## the feet the dust of a stop goes.
const HEELS_PX: Vector2 = Vector2(3.0, 3.0)
const STOP_PX: float = 7.0


class Puff extends RefCounted:
	var at: Vector2 = Vector2.ZERO
	var age_s: float = 0.0
	var colours: PackedColorArray = PackedColorArray()


var _puffs: Array[Puff] = []
var _since_s: float = 0.0
var _was_running: bool = false
var _side: float = 1.0


func _init() -> void:
	show_behind_parent = true


## One frame: kicks up dust while `running` on `ground`, ages the puffs. `facing` is the drawn direction of
## motion, so the puffs land at the heels, behind it.
func step(delta: float, running: bool, facing: Vector2, ground: DataEnums.Terrain = DataEnums.Terrain.BEACH) -> void:
	var heels: Vector2 = global_position + Vector2(0.0, HEELS_PX.y) - facing.normalized() * 4.0
	if running and not _was_running:
		_kick(heels, ground)
		_kick(heels, ground)
		_since_s = 0.0
	elif running:
		_since_s += delta
		if _since_s >= PUFF_EVERY_S:
			_since_s -= PUFF_EVERY_S
			_kick(heels, ground)
	elif _was_running:
		_kick(heels + facing.normalized() * (STOP_PX + 4.0), ground)
		_kick(heels + facing.normalized() * (STOP_PX + 4.0), ground)
	_was_running = running
	if _puffs.is_empty():
		return
	var kept: Array[Puff] = []
	for puff: Puff in _puffs:
		puff.age_s += delta
		if puff.age_s < LIFE_S:
			kept.append(puff)
	_puffs = kept
	queue_redraw()


## How many puffs are in the air.
func puff_count() -> int:
	return _puffs.size()


func _kick(at: Vector2, ground: DataEnums.Terrain) -> void:
	var colours: PackedColorArray = GroundDust.colours(ground)
	if colours.is_empty():
		return
	var puff := Puff.new()
	puff.at = Vector2(at.x + HEELS_PX.x * _side, at.y)
	puff.colours = colours
	_puffs.append(puff)
	_side = -_side


func _draw() -> void:
	for puff: Puff in _puffs:
		var t: float = clampf(puff.age_s / LIFE_S, 0.0, 0.999)
		var stage: int = floori(t * SIZES.size())
		var size: float = SIZES[stage]
		var at: Vector2 = (to_local(puff.at - Vector2(0.0, RISE_PX * t)) - Vector2(size, size) / 2.0).round()
		var lit: Color = puff.colours[0]
		var shade: Color = puff.colours[1]
		lit.a = ALPHAS[stage]
		shade.a = ALPHAS[stage]
		# A lit ball with its foot in the shade.
		if size > 2.0:
			draw_rect(Rect2(at + Vector2(1.0, 0.0), Vector2(size - 2.0, 1.0)), lit)
			draw_rect(Rect2(at + Vector2(0.0, 1.0), Vector2(size, size - 2.0)), lit)
			draw_rect(Rect2(at + Vector2(1.0, size - 1.0), Vector2(size - 2.0, 1.0)), shade)
		else:
			draw_rect(Rect2(at, Vector2(size, size)), lit)
