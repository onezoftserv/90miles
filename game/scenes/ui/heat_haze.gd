class_name HeatHaze
extends ColorRect
## body-tells, ui-shell "Heat haze steps": Calor shows on the screen before sunstroke. At each step
## of the tuning (shares of the sunstroke level) a warm wash reaches further in from the screen's
## edges and its inner edge shimmers slowly; the alpha moves at `haze_rate`, so a step is never a
## flash, and with "Reducir destellos" on the wash holds still. It goes while the watched player
## has sunstroke (the blur says it then), is dead, or there is none. Its own layer under the HUD's
## windows: it reads no screen texture and leaves the Ánimo veil and the blur alone. It reads one
## SurvivalMeters node and writes nothing. Drawing only.

const SHADER: Shader = preload("res://scenes/ui/heat_haze.gdshader")
const EPSILON: float = 0.001

var tuning: BodyTellTuning = BodyTellTuning.standard()
var _material: ShaderMaterial = ShaderMaterial.new()
var _step: int = 0
var _alpha: float = 0.0
var _edge_px: float = 0.0
var _time_s: float = 0.0


func _init() -> void:
	name = &"HeatHaze"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	visible = false
	_material.shader = SHADER
	material = _material
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(_fit)


func _ready() -> void:
	_fit()


## One frame for `meters` (null, freed or `hidden` shows nothing).
func step(meters: SurvivalMeters, hidden: bool, delta: float) -> void:
	var wanted: int = 0
	if tuning != null and not hidden and meters != null and is_instance_valid(meters) and meters.tuning != null \
			and not meters.dead and not meters.sunstroke:
		wanted = tuning.haze_step(meters.heat, meters.tuning.sunstroke_at)
	_step = wanted
	if tuning == null:
		return
	if wanted > 0:
		# The wash's reach is the step's at once; its alpha eases, so the step fades in.
		_edge_px = tuning.haze_edge_px(wanted)
	var target: float = tuning.haze_alpha(wanted)
	# Under a screen or with nobody to show it goes at once; a step fades.
	_alpha = move_toward(_alpha, target, tuning.haze_rate * maxf(delta, 0.0)) if not hidden else 0.0
	_time_s = 0.0 if HurtCues.reduce_flashes else _time_s + maxf(delta, 0.0)
	visible = _alpha > EPSILON
	_material.set_shader_parameter(&"strength", _alpha)
	_material.set_shader_parameter(&"edge_px", _edge_px)
	_material.set_shader_parameter(&"time_s", _time_s)


## The haze step asked for now: 0 none, up to the tuning's last step.
func haze_step() -> int:
	return _step


## The wash's alpha now.
func alpha() -> float:
	return _alpha


## Whether the wash's edge moves (false with reduce flashes on).
func shimmering() -> bool:
	return visible and _time_s > 0.0


func _fit() -> void:
	_material.set_shader_parameter(&"size_px", size)
	if tuning != null:
		_material.set_shader_parameter(&"haze_color", tuning.haze_color)
		_material.set_shader_parameter(&"shimmer_px", tuning.shimmer_px)
		_material.set_shader_parameter(&"shimmer_hz", tuning.shimmer_hz)
