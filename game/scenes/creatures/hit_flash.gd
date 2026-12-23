class_name HitFlash
extends Node
## la-pelea: a struck creature is drawn white for an instant on every peer (its parent's synced
## `hit_serial`), the hit flash Don't Starve Together gives every blow. Drawing only.

const NODE_NAME: StringName = &"HitFlash"
## How bright the flash is drawn (a modulate above 1 lifts every colour towards white).
const BRIGHT: Color = Color(3.0, 3.0, 3.0, 1.0)

var _seen: int = 0
## el-chispazo: which side the next spark shows on (it alternates).
var _side: float = 1.0
var _has_seen: bool = false
var _left_s: float = 0.0
var _flash_s: float = PeleaTuning.standard().flash_s


func _init() -> void:
	name = NODE_NAME


func _process(delta: float) -> void:
	var creature := get_parent() as CanvasItem
	if creature == null:
		return
	var serial: Variant = creature.get(&"hit_serial")
	# las-manos-en-la-obra D1: a swing's blow is seen when its stroke lands; any other shows at once.
	if typeof(serial) == TYPE_INT and serial != _seen and (not _has_seen or not creature is Node2D or SwingArc.until_blow(self, (creature as Node2D).global_position) <= 0.0):
		# el-chispazo: a spark for each new blow; the count a joining peer first reads is no blow.
		# Beside the creature, not under it, so the white flash's modulate does not wash its edge out.
		var beside := creature.get_parent() as Node2D
		if _has_seen and serial > _seen and beside != null and creature is Node2D:
			var spark := HitSpark.new(_side)
			spark.position += (creature as Node2D).position + CreatureLook.offset_of(creature)
			beside.add_child(spark)
			_side = -_side
		_seen = serial
		_left_s = _flash_s
	_has_seen = typeof(serial) == TYPE_INT
	if _left_s > 0.0:
		_left_s -= delta
		# comodidad: "Reducir destellos" leaves the spark to tell the blow.
		creature.modulate = BRIGHT if _left_s > 0.0 and not HurtCues.reduce_flashes else Color.WHITE
