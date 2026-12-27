class_name RingFinish
extends Control
## la-pantalla-responde (inventory-hud "A hold ends with a finish", design D8): the end of a hold that
## was seen through. The ring stands full in cream, 1 px bigger, for SHOW_S where it was, though the
## prompt that held it may be gone with the work; then nothing. Sun yellow, as it filled, with "Reducir
## destellos". It is an internal child of the prompt's own parent, and frees itself.

const SHOW_S: float = 0.1
const GROW_PX: float = 1.0
const NODE_NAME: StringName = &"RingFinish"

var _left_s: float = SHOW_S
var _began: int = -1


## Leaves the finish over `ring`, on show now.
static func leave(ring: HudRing) -> void:
	if ring == null or not ring.is_visible_in_tree():
		return
	var prompt := ring.get_parent() as Control
	var finish := RingFinish.new()
	finish.name = NODE_NAME
	finish.process_mode = Node.PROCESS_MODE_ALWAYS
	finish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	finish._began = Engine.get_process_frames()
	prompt.get_parent().add_child(finish, false, Node.INTERNAL_MODE_BACK)
	finish.size = HudRing.SIZE
	finish.global_position = ring.global_position + HudPop.offset_of(prompt)


func _process(delta: float) -> void:
	if Engine.get_process_frames() == _began:
		return
	_left_s -= delta
	if _left_s <= 0.001:
		queue_free()


func _draw() -> void:
	var color: Color = HudRing.FILL_COLOR if HurtCues.reduce_flashes else HudStyle.CREAM
	draw_arc(HudRing.SIZE / 2.0, (HudRing.SIZE.x - HudRing.WIDTH) / 2.0 + GROW_PX, 0.0, TAU, HudRing.POINTS, color, HudRing.WIDTH)
