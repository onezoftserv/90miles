class_name HudGhost
extends Node
## la-pantalla-responde (design D3): how a piece of the screen leaves. The piece itself hides at once,
## as it always did, so a press, a rect and a reading time never wait for a farewell; what goes is a
## copy of its picture (its nodes with no script, group or signal), which moves 1, 2 and 4 px on its
## way while it thins in three even steps, 0.15 s in all, and is freed. The copy is an internal child
## of the piece's own parent, under everything else there, so no layout, count or search sees it. A piece
## that lies on a picture of that same parent leaves its copy `over` all of it, or nobody would see it.

const NODE_NAME: StringName = &"HudGhost"
const STEP_S: float = 0.05
const MOVES: PackedFloat32Array = [1.0, 2.0, 4.0]
const ALPHAS: PackedFloat32Array = [0.75, 0.5, 0.25]

var _way: Vector2 = Vector2.ZERO
var _alpha: float = 1.0
var _age_s: float = 0.0
var _began: int = -1


## Leaves a copy of `piece`, on show now, going `way`. Call it before the piece hides. Returns the
## copy, or null when there was nothing to see.
static func leave(piece: Control, way: Vector2 = Vector2.ZERO, over: bool = false) -> Control:
	if piece == null or not piece.is_inside_tree() or not piece.is_visible_in_tree() or piece.modulate.a <= 0.0:
		return null
	var parent: Node = piece.get_parent()
	if parent == null or parent.is_queued_for_deletion():
		return null
	var copy := piece.duplicate(0) as Control
	if copy == null:
		return null
	_quiet(copy)
	copy.name = NODE_NAME
	if parent is Container:
		copy.top_level = true
	parent.add_child(copy, false, Node.INTERNAL_MODE_BACK if over else Node.INTERNAL_MODE_FRONT)
	_match(piece, copy)
	copy.global_position = piece.global_position
	var ghost := HudGhost.new()
	ghost.process_mode = Node.PROCESS_MODE_ALWAYS
	ghost._way = way
	ghost._alpha = piece.modulate.a
	ghost._began = Engine.get_process_frames()
	copy.add_child(ghost)
	ghost._show(0)
	return copy


# Nothing in a copy is clicked, focused or runs.
static func _quiet(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_DISABLED
	node.unique_name_in_owner = false
	var control := node as Control
	if control != null:
		control.mouse_filter = Control.MOUSE_FILTER_IGNORE
		control.focus_mode = Control.FOCUS_NONE
	for child: Node in node.get_children():
		_quiet(child)


# The copy as the piece was laid out. The insides first: words that wrap ask for a height by the width
# they have, and a copy's have none until they are told.
static func _match(piece: Control, copy: Control) -> void:
	for index: int in mini(piece.get_child_count(), copy.get_child_count()):
		var inner := piece.get_child(index) as Control
		var inner_copy := copy.get_child(index) as Control
		if inner != null and inner_copy != null:
			_match(inner, inner_copy)
	# de-una-pantalla-a-otra: one that is stretched over its parent keeps the size it had, not the parent's.
	if copy.anchor_left != copy.anchor_right or copy.anchor_top != copy.anchor_bottom:
		copy.set_anchors_preset(Control.PRESET_TOP_LEFT)
	copy.size = piece.size
	copy.update_minimum_size()
	copy.size = piece.size


func _process(delta: float) -> void:
	if Engine.get_process_frames() == _began:
		return
	step(delta)


## One frame of the farewell.
func step(delta: float) -> void:
	_age_s += delta
	var index: int = floori(_age_s / STEP_S + 0.01)
	if index >= MOVES.size():
		get_parent().queue_free()
		return
	_show(index)


func _show(index: int) -> void:
	var copy := get_parent() as Control
	copy.modulate.a = _alpha * ALPHAS[index]
	var offset: Vector2 = (_way * MOVES[index]).round()
	copy.offset_transform_enabled = offset != Vector2.ZERO
	copy.offset_transform_position = offset
