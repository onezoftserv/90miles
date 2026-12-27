class_name BleedDrops
extends Node2D
## la-herida (creatures-ai "A cut bleeds"): a bleeding creature drips on every peer, read from its
## parent's synced `bleeding`: a red drop falls a few pixels down its body every DRIP_S, each from
## the next start so two drops never fall alike. Drawing only.

const NODE_NAME: StringName = &"BleedDrops"
## Master palette red. que-se-vea-de-lejos: two pixels wide, or from the couch nobody sees that it bleeds.
const RED: Color = Color8(0xAC, 0x32, 0x32)
## Seconds between two drops; one falls FALL_PX in that time from TOP_PX above the creature's feet.
const DRIP_S: float = 0.4
const DROP_SIZE: Vector2 = Vector2(2.0, 3.0)
const FALL_PX: float = 4.0
const TOP_PX: float = -5.0
## Where each new drop starts, in turn, from the creature's centre line (pixels).
const STARTS: Array[float] = [-3.0, 2.0, -1.0, 3.0, 0.0, -2.0]

var _age_s: float = 0.0
var _drops: int = 0
var _on: bool = false


func _init() -> void:
	name = NODE_NAME


func _process(delta: float) -> void:
	var creature := get_parent()
	var on: bool = creature != null and creature.get(&"bleeding") == true
	if on != _on:
		_on = on
		_age_s = 0.0
		queue_redraw()
	if not _on:
		return
	position = CreatureLook.offset_of(creature)
	_age_s += delta
	if _age_s >= DRIP_S:
		_age_s = fmod(_age_s, DRIP_S)
		_drops += 1
	queue_redraw()


## Whether a drop is drawn now (a test reads it).
func dripping() -> bool:
	return _on


func _draw() -> void:
	if not _on:
		return
	var x: float = STARTS[_drops % STARTS.size()]
	var y: float = TOP_PX + FALL_PX * (_age_s / DRIP_S)
	draw_rect(Rect2(Vector2(x, y).floor(), DROP_SIZE), RED)
