class_name HudShade
extends Node
## la-pantalla-responde (design D11): the dark behind a menu comes in three even steps, two frames
## each, with the menu's own slide, and then stands. Taking it away is one frame, as closing is. It
## runs while the tree is paused.

const NODE_NAME: StringName = &"HudShade"
const ALPHAS: PackedFloat32Array = [0.35, 0.7]

var _age_s: float = 0.0
var _began: int = -1


## Brings `shade`, just shown, in.
static func dim(shade: CanvasItem) -> void:
	if shade == null:
		return
	var steps := shade.get_node_or_null(NodePath(NODE_NAME)) as HudShade
	if steps == null:
		steps = HudShade.new()
		steps.name = NODE_NAME
		steps.process_mode = Node.PROCESS_MODE_ALWAYS
		shade.add_child(steps, false, Node.INTERNAL_MODE_BACK)
	steps._age_s = 0.0
	steps._began = Engine.get_process_frames()
	steps.set_process(true)
	shade.self_modulate.a = ALPHAS[0]


func _process(delta: float) -> void:
	if Engine.get_process_frames() != _began:
		step(delta)


func step(delta: float) -> void:
	_age_s += delta
	var index: int = floori(_age_s / HudPop.STEP_S + 0.01)
	(get_parent() as CanvasItem).self_modulate.a = ALPHAS[index] if index < ALPHAS.size() else 1.0
	set_process(index < ALPHAS.size())
