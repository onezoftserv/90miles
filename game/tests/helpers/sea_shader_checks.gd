class_name SeaShaderChecks
extends RefCounted
## What a test can know about `world_sea.gdshader` and the materials that use it without a window
## (art-pass "Scrolling sea"; design.md D12, K47): its source, the drift a material gives it, and the
## shader's own cut rule evaluated in GDScript on the depth mask's bytes.

## design.md D12: the water drifts 5 px/s east.
const DRIFT_PX_PER_S: float = 5.0
const SHADER_PATH: String = "res://scenes/art/sea/world_sea.gdshader"


## The shader's own source, and the source with the shared functions it includes in front.
static func source() -> String:
	return (load(SHADER_PATH) as Shader).code


static func whole_source() -> String:
	return (load("res://scenes/art/art_common.gdshaderinc") as ShaderInclude).code + "\n" + source()


## The drift of `material` in px/s: the parameter it sets, or the shader's own default.
static func drift_of(material: ShaderMaterial) -> Vector2:
	var set_to: Variant = material.get_shader_parameter(&"drift")
	if set_to is Vector2:
		return set_to
	var found := RegEx.create_from_string("uniform\\s+vec2\\s+drift\\s*=\\s*vec2\\(\\s*([-\\d.]+)\\s*,\\s*([-\\d.]+)\\s*\\)").search(source())
	if found == null:
		return Vector2.ZERO
	return Vector2(float(found.get_string(1)), float(found.get_string(2)))


## The water's drift in px per second of real time at `pace` (art-mood-pass D4): the shader moves
## the water by drift × sea_time, and SeaPace runs sea_time at the weather's pace.
static func drift_per_s(material: ShaderMaterial, pace: float) -> Vector2:
	return drift_of(material) * pace


## A clock uniform's value on `material` (`sea_time` on the sea's, `foam_time` on the Shore
## layer's), or -1 when the material has never been given it.
static func clock_of(material: ShaderMaterial, parameter: StringName) -> float:
	var seconds: Variant = material.get_shader_parameter(parameter)
	return float(seconds) if seconds is float else -1.0


## The mask's two channels at `px` of the sea, from 0 to 1, read the way a linear filter reads an
## RG8 texture of `size` texels of `cell_px` each (texel centres at the cells' centres, clamped at
## the edge): written apart from SeaMask.sample so each checks the other.
static func sample(channels: PackedByteArray, size: Vector2i, cell_px: float, px: Vector2) -> Color:
	var u: float = px.x / cell_px - 0.5
	var v: float = px.y / cell_px - 0.5
	var left: int = floori(u)
	var top: int = floori(v)
	var fx: float = u - left
	var fy: float = v - top
	var found: Array[float] = [0.0, 0.0]
	for channel: int in 2:
		var total: float = 0.0
		for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			var x: int = clampi(left + corner.x, 0, size.x - 1)
			var y: int = clampi(top + corner.y, 0, size.y - 1)
			var weight: float = (fx if corner.x == 1 else 1.0 - fx) * (fy if corner.y == 1 else 1.0 - fy)
			total += weight * channels[(y * size.x + x) * 2 + channel]
		found[channel] = total / 255.0
	return Color(found[0], found[1], 0.0)


## The ramp row the shader's fragment() picks for a texel of the mask with the sway at zero, so the
## cut is 0.5: the shallows row when r is above the cut, the brackish row when g is too, else deep.
static func row_for(mask: Color, deep: int, shallows: int, brackish: int) -> int:
	if mask.r > 0.5:
		return brackish if mask.g > 0.5 else shallows
	return deep
