class_name VesselHull
extends RefCounted
## la-balsa-se-mece: dresses a hull's sprite (the crossing's deck, a rider's board) so it can ride the sea:
## vessel_hull.gdshader on it, cut at the water line, and the ride's step laid on it as an offset, a roll and
## the water's own rise. It works for any vessel's picture of any size and moves only how the picture is drawn,
## never the node.

const SHADER: Shader = preload("res://scenes/art/vessel_hull.gdshader")


## A material of its own for one hull, with the foam of its water line.
static func water(foam: Color) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = SHADER
	made.set_shader_parameter(&"foam_color", foam)
	return made


## `sprite` shows `texture`, the sea coming up to its row `water_row`; its hull is `hull_px` wide, or the whole
## frame (0), and rolls about its middle.
static func show_frame(sprite: Sprite2D, texture: Texture2D, water_row: int, hull_px: float = 0.0) -> void:
	sprite.texture = texture
	var material := sprite.material as ShaderMaterial
	material.set_shader_parameter(&"frame_uv", frame_uv(texture))
	material.set_shader_parameter(&"hull_share", hull_px / texture.get_width() if hull_px > 0.0 else 1.0)
	material.set_shader_parameter(&"water_line_y", -texture.get_size().y / 2.0 + water_row)


## `sprite` rides: moved `offset` px, rolled `roll` px, its water line (its frame's row `water_row`) moved
## `water_px`, which is 0 but for a sea that lifts the whole vessel.
static func ride(sprite: Sprite2D, offset: Vector2, roll: int, water_row: int, water_px: int) -> void:
	sprite.offset = offset
	var material := sprite.material as ShaderMaterial
	material.set_shader_parameter(&"roll", float(roll))
	material.set_shader_parameter(&"water_line_y", -sprite.texture.get_size().y / 2.0 + water_row + water_px)


## The rect of `texture` in its sheet, in UV: left, top, right, bottom.
static func frame_uv(texture: Texture2D) -> Vector4:
	var atlas := texture as AtlasTexture
	if atlas == null or atlas.atlas == null:
		return Vector4(0.0, 0.0, 1.0, 1.0)
	var sheet: Vector2 = atlas.atlas.get_size()
	return Vector4(atlas.region.position.x / sheet.x, atlas.region.position.y / sheet.y, atlas.region.end.x / sheet.x, atlas.region.end.y / sheet.y)
