class_name LightLook
extends PointLight2D
## la-chismosa, bengala: a lit light's pool on this peer's screen, a child of its LightSpot: hard
## rings out to the light's radius (FireGlow, as a fire's), in the light's colour, as strong as the
## sky is dark. Drawing only.

const RINGS: PackedFloat32Array = [1.0, 0.7, 0.45, 0.22]
const ENERGY: float = 0.6


static func make(spot: LightSpot) -> LightLook:
	var look := LightLook.new()
	look.name = &"Look"
	look.blend_mode = Light2D.BLEND_MODE_ADD
	look.shadow_enabled = false
	look.texture_scale = 1.0
	look.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	look.color = spot.glow
	look.texture = FireGlow.texture(FireGlow.radius_px(maxf(spot.light_radius_tiles, 0.5)), RINGS)
	return look


func _process(_delta: float) -> void:
	var dark: float = StructureLook.darkness(WeatherManager.sky)
	visible = dark > 0.0
	energy = ENERGY * dark
	var spot := get_parent() as LightSpot
	position = spot.drawn_off() if spot != null else Vector2.ZERO
