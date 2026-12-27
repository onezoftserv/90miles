class_name HudPop
extends Node
## la-pantalla-responde (ui-shell "What changes on the screen says so"; design D1): the one small
## motion of the HUD. It moves the DRAWING of the control it hangs from and never its place: Godot's
## `offset_transform_position` with `offset_transform_visual_only`, in whole pixels, a step every
## STEP_S, so every rect, every layout and every click stay where they are from the first frame. A
## motion is a list of offsets that ends at rest; a new one takes the place of the last, and at rest
## nothing here runs. It goes on while the tree is paused, so the pause menu can use it.
## A piece asks for one with `play`, `shake` or `walk`; the node is made at the first ask and is an
## internal child, so no layout and no count of children sees it.

const NODE_NAME: StringName = &"HudPop"
## Two frames at 60, the step HudNotice's pop already has.
const STEP_S: float = 1.0 / 30.0

## A line of words that is new: up into its place from 2 px away.
const POP: PackedFloat32Array = [2.0, 1.0]
## A window, a sheet of paper or a line that must be seen comes in from its side. 4 px is the most
## that words may move and still be read.
const SLIDE: PackedFloat32Array = [4.0, 2.0, 1.0]
## No: the craft list's refused row, across.
const REFUSE: PackedFloat32Array = [-2.0, 2.0, -1.0, 1.0]
## A blow: MeterBar's shake, 1 px for 0.2 s.
const JOLT: PackedFloat32Array = [1.0, -1.0, 1.0, -1.0, 1.0, -1.0]
## Something used up: down and back.
const DIP: PackedFloat32Array = [1.0, 2.0, 1.0]
## Two short hops in 0.4 s.
const NOD: PackedFloat32Array = [1.0, 2.0, 2.0, 1.0, 0.0, 0.0, 1.0, 2.0, 2.0, 1.0, 0.0]
## What is left of a walk to a new place, step by step (0.1 s).
const WALK: PackedFloat32Array = [0.5, 0.2, 0.05]

var _steps: PackedVector2Array = PackedVector2Array()
var _step_s: float = STEP_S
var _age_s: float = 0.0
# The frame a motion began on: its first step stays whole, whichever node's turn comes first.
var _began: int = -1


## Plays `steps` (pixels along `way`, the last followed by rest) on `target`'s drawing.
static func play(target: Control, steps: PackedFloat32Array, way: Vector2, step_s: float = STEP_S) -> void:
	var offsets := PackedVector2Array()
	for step: float in steps:
		offsets.append((way * step).round())
	_begin(target, offsets, step_s)


## A blow or a refusal is seen as a shake. Nothing shakes with "Reducir destellos" on, as on the
## meters.
static func jolt(target: Control, seconds: float = 0.0) -> void:
	if HurtCues.reduce_flashes:
		return
	var steps: PackedFloat32Array = JOLT.duplicate()
	while float(steps.size()) * STEP_S < seconds - 0.001:
		steps.append(-steps[steps.size() - 1])
	play(target, steps, Vector2.RIGHT * HurtCues.tuning().shake_px)


## `target` has just been placed `from` pixels away from where it was drawn: the drawing closes the
## way in 0.1 s.
static func walk(target: Control, from: Vector2) -> void:
	var offsets := PackedVector2Array()
	for left: float in WALK:
		offsets.append((from * left).round())
	_begin(target, offsets, STEP_S)


## Whether `after` is `before` with other numbers: a count that moved, not another line.
static func only_digits_moved(before: String, after: String) -> bool:
	return _no_digits(before) == _no_digits(after)


static func _no_digits(line: String) -> String:
	var bare: String = ""
	for index: int in line.length():
		if not line[index].is_valid_int():
			bare += line[index]
	return bare


## Where `target`'s drawing stands from its place now.
static func offset_of(target: Control) -> Vector2:
	return target.offset_transform_position if target != null and target.offset_transform_enabled else Vector2.ZERO


## Puts `target` at rest at once.
static func rest(target: Control) -> void:
	var pop := _on(target)
	if pop != null:
		pop._end()


## The motion node of `target`, or null before its first motion.
static func _on(target: Control) -> HudPop:
	return target.get_node_or_null(NodePath(NODE_NAME)) as HudPop if target != null else null


static func _begin(target: Control, offsets: PackedVector2Array, step_s: float) -> void:
	if target == null or offsets.is_empty():
		return
	var pop := _on(target)
	if pop == null:
		pop = HudPop.new()
		pop.name = NODE_NAME
		pop.process_mode = Node.PROCESS_MODE_ALWAYS
		target.add_child(pop, false, Node.INTERNAL_MODE_BACK)
	pop._steps = offsets
	pop._step_s = maxf(step_s, 0.001)
	pop._age_s = 0.0
	pop._began = Engine.get_process_frames()
	pop.set_process(true)
	pop._show(offsets[0])


func _process(delta: float) -> void:
	if Engine.get_process_frames() == _began:
		return
	step(delta)


## One frame of the motion.
func step(delta: float) -> void:
	if _steps.is_empty():
		_end()
		return
	_age_s += delta
	# The slack keeps a step at two frames of 60 whatever the sum of the deltas rounds to.
	var index: int = floori(_age_s / _step_s + 0.01)
	if index >= _steps.size():
		_end()
		return
	_show(_steps[index])


func _show(offset: Vector2) -> void:
	var target := get_parent() as Control
	if target == null:
		return
	target.offset_transform_enabled = offset != Vector2.ZERO
	target.offset_transform_position = offset


func _end() -> void:
	_steps = PackedVector2Array()
	_show(Vector2.ZERO)
	set_process(false)
