class_name LightLook
extends PointLight2D
## la-chismosa, bengala: a lit light's pool on this peer's screen, a child of its LightSpot: hard
## rings out to the light's radius (FireGlow, as a fire's), in the light's colour, as strong as the
## sky is dark. la-candela-viva: it comes up and dies down in a few steps (LightEase), or by its
## fixture's own beats, and a flame's pool wavers by its kind's table, held at its mean under
## "Reducir destellos". Drawing only.

const RINGS: PackedFloat32Array = [1.0, 0.7, 0.45, 0.22]
const ENERGY: float = 0.6
const FLICKER_FPS: float = 8.0

var spot: LightSpot = null
var _ease: LightEase = LightEase.new()
var _clock_s: float = 0.0


static func make(for_spot: LightSpot) -> LightLook:
	var look := LightLook.new()
	look.name = &"Look"
	look.spot = for_spot
	look.blend_mode = Light2D.BLEND_MODE_ADD
	look.shadow_enabled = false
	look.texture_scale = 1.0
	look.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	look.color = for_spot.glow
	look.texture = FireGlow.texture(FireGlow.radius_px(maxf(for_spot.light_radius_tiles, 0.5)), RINGS)
	look.visible = false
	return look


func _process(delta: float) -> void:
	step(delta)


## `delta` seconds on (INF: settled).
func step(delta: float) -> void:
	if not is_inf(delta):
		_clock_s += delta
	var dark: float = StructureLook.darkness(WeatherManager.sky)
	var share: float = _ease.step(delta, spot == null or spot.shining()) * _beat()
	visible = dark > 0.0 and share > 0.0
	energy = ENERGY * dark * share * flicker()
	position = spot.drawn_off() if spot != null else Vector2.ZERO


## The factor of the light's waver now: its kind's table, a light's own beat; the mean held steady under
## "Reducir destellos"; 1 for a light with no table (a bulb).
func flicker() -> float:
	var table: PackedFloat32Array = spot.kind.flicker if spot != null and spot.kind != null else PackedFloat32Array()
	if table.is_empty():
		return 1.0
	if HurtCues.reduce_flashes:
		var total: float = 0.0
		for factor: float in table:
			total += factor
		return total / table.size()
	return table[posmod(floori(_clock_s * FLICKER_FPS) + get_instance_id() % 97, table.size())]


# el-apagon: the stutter a fixture comes up or goes down with, on top of the ease.
func _beat() -> float:
	return spot.beat() if spot != null else 1.0
