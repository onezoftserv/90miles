class_name PropPop
extends Node2D
## las-manos-en-la-obra D11 (art-pass "Things open and give"): something shut has just opened under a
## player's hands (a cache in the sand, a chest), or something heavy has just hit the ground: the thing jumps
## two pixels and settles, and a ring of its ground's dust opens round it with a few clods. It frees itself.
## Drawing only: the thing itself never moves (`DrawnShift`).

const STEP_S: float = 1.0 / 12.0
## How the thing is drawn, step by step, in px from its place.
const JUMP: PackedFloat32Array = [-2.0, -1.0, 1.0, 0.0, 0.0]
const PUFFS: int = 8
const RADII: PackedFloat32Array = [5.0, 8.0, 11.0, 13.0, 14.0]
const SIZES: PackedFloat32Array = [3.0, 4.0, 3.0, 2.0, 1.0]
## The clods thrown up: where each goes a step, and how high at each step.
const CLODS: PackedVector2Array = [Vector2(-3.0, 0.5), Vector2(2.0, 1.0), Vector2(3.5, 0.0), Vector2(-1.5, 1.5)]
const HEIGHTS: PackedFloat32Array = [6.0, 9.0, 8.0, 3.0, 0.0]
const OVER_Z: int = 3

var colours: PackedColorArray = GroundDust.SAND
var _age_s: float = 0.0
var _step: int = 0
var _jumps: bool = true


## `thing` has just opened: it pops where it stands.
static func open(thing: Node2D, dust: PackedColorArray = GroundDust.SAND) -> void:
	if not is_instance_valid(thing) or not thing.is_inside_tree():
		return
	var pop := PropPop.new()
	pop.colours = dust
	thing.add_child(pop)


## Something hit the ground at `at` (in `parent`'s coordinates).
static func thud(parent: Node2D, at: Vector2, dust: PackedColorArray = GroundDust.SAND) -> void:
	if dust.is_empty() or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var pop := PropPop.new()
	pop.colours = dust
	pop.position = at
	pop._jumps = false
	parent.add_child(pop)


func _init() -> void:
	z_index = OVER_Z
	# After WorkFx, whose wobble and shake (LidGive) move the same drawing: the jump has a frame's last word.
	process_priority = 1


func _ready() -> void:
	_lift()


func _process(delta: float) -> void:
	_age_s += delta
	var now: int = floori(_age_s / STEP_S)
	if now >= JUMP.size():
		queue_free()
		return
	if now != _step:
		_step = now
		queue_redraw()
	_lift()


func _exit_tree() -> void:
	if _jumps:
		DrawnShift.shift(get_parent() as Node2D, Vector2.ZERO)


func _lift() -> void:
	if _jumps:
		DrawnShift.shift(get_parent() as Node2D, Vector2(0.0, JUMP[_step]))


func _draw() -> void:
	var size: float = SIZES[_step]
	for index: int in PUFFS:
		var angle: float = TAU * float(index) / PUFFS
		var at: Vector2 = (Vector2(cos(angle), sin(angle) * 0.5) * RADII[_step] - Vector2(size, size) / 2.0).round()
		draw_rect(Rect2(at, Vector2(size, size)), colours[0])
		if size > 2.0 and sin(angle) >= 0.0:
			draw_rect(Rect2(at + Vector2(0.0, size - 1.0), Vector2(size, 1.0)), colours[1])
	for way: Vector2 in CLODS:
		var flung: Vector2 = way * (_step + 1) - Vector2(0.0, HEIGHTS[_step])
		draw_rect(Rect2(flung.round(), Vector2(2.0, 2.0)), colours[1])
