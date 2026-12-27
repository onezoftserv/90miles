class_name Wading
extends RefCounted
## te-llevan-preso (art-pass "Soldiers stand in the water they are in"): a drawn person who is no player in the
## water they stand in, by the rule a player's own look goes by (WadeDepth): sunk to its depth and cut at its
## line, a ring round them as they go, the water parting round their legs, and no shadow on it. `sink_in` comes
## before the figure's step, `show_on` after it. Drawing only.

const WATER: Shader = preload("res://scenes/art/waterline.gdshader")

## How many px lower than on dry ground it stands now.
var sink: int = 0
var marks: SeaMarks = null
var _tuning: WaterTuning = WaterTuning.standard()
var _cut: ShaderMaterial = null
var _ring_in_s: float = 0.0


## Its marks on the water are drawn behind `on`, the figure's holder.
func _init(on: Node2D) -> void:
	marks = SeaMarks.new(_tuning, true)
	marks.name = &"MarksUnder"
	on.add_child(marks)


## `life`, which `node` draws at `at`, wades or swims as deep as the water there is.
func sink_in(life: PersonLife, node: Node, at: Vector2) -> void:
	sink = GroundLook.sink_at(node, at)
	life.afloat = sink >= WaterPassage.SWIMS_FROM
	life.sunk_px = 0 if life.afloat else sink


## Cuts `figure` at the water it stands in at `at`, takes `shadow` off it and leaves its rings.
func show_on(delta: float, figure: CanvasItem, shadow: CanvasItem, at: Vector2, moving: bool) -> void:
	if sink > 0:
		if _cut == null:
			_cut = ShaderMaterial.new()
			_cut.shader = WATER
		_cut.set_shader_parameter(&"water_line_y", BodyArt.standard().water_line_y() + PlayerPose.SWIM_DROP_PX - minf(float(sink), PlayerPose.SWIM_DROP_PX))
	figure.material = _cut if sink > 0 else null
	if shadow != null and sink > 0:
		shadow.visible = false
	var feet: Vector2 = at + Vector2(0.0, PersonLife.FEET_PX)
	marks.legs_on = sink > 0 and float(sink) < WaterPassage.SWIMS_FROM
	marks.wake_at = feet
	_ring_in_s -= delta
	if sink > 0 and moving and _ring_in_s <= 0.0:
		_ring_in_s = _tuning.ring_every_s
		marks.ring(feet, 0.0, clampi(1 + floori(sink / 4.0), 1, SeaMarks.RING_FRAMES))
	marks.step(delta)
