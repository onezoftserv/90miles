class_name HitFlash
extends Node
## la-pelea: a struck creature is drawn white for an instant on every peer (its parent's synced
## `hit_serial`), the hit flash Don't Starve Together gives every blow. Drawing only.

const NODE_NAME: StringName = &"HitFlash"
## How bright the flash is drawn (a modulate above 1 lifts every colour towards white).
const BRIGHT: Color = Color(3.0, 3.0, 3.0, 1.0)

var _seen: int = 0
var _left_s: float = 0.0
var _flash_s: float = PeleaTuning.standard().flash_s


func _init() -> void:
	name = NODE_NAME


func _process(delta: float) -> void:
	var creature := get_parent() as CanvasItem
	if creature == null:
		return
	var serial: Variant = creature.get(&"hit_serial")
	if typeof(serial) == TYPE_INT and serial != _seen:
		_seen = serial
		_left_s = _flash_s
	if _left_s > 0.0:
		_left_s -= delta
		creature.modulate = BRIGHT if _left_s > 0.0 else Color.WHITE
