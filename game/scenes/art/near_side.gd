class_name NearSide
extends Polygon2D
## la-gente-tambien: the near side of an open boat: what its picture shows from its near rail down, drawn a
## second time over whoever is in it, so they stand and sit inside it and not on it. It goes beside the boat's
## sprite, sorts just in front of its keel, and is cut at the water and opened round who stands behind it as
## the sprite is (BoatAfloat). Drawing only (`art_view`).

## How far in front of the boat it sorts.
const FRONT_PX: float = 2.0
## What SeeThrough hands the sprite's material.
const OPENED: Array[StringName] = [&"seen", &"finds", &"foot"]
const WATER_LINE: StringName = &"water_line_y"

## The near rail inside the picture (bow toward +x), from the left end to the right one.
var rail: PackedVector2Array = PackedVector2Array()
var _shown: Texture2D = null
var _from: Vector2 = Vector2.INF
var _flipped: bool = false


static func along(of_rail: PackedVector2Array) -> NearSide:
	var side := NearSide.new()
	side.name = &"NearSide"
	side.rail = of_rail
	return side


func _init() -> void:
	add_to_group(&"art_view")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var look := ShaderMaterial.new()
	look.shader = BoatAfloat.SHADER
	look.set_shader_parameter(WATER_LINE, BoatAfloat.UNCUT_Y)
	material = look


## te-llevan-preso: the rail from now on, for a hull that is seen from another side.
func rail_of(other: PackedVector2Array) -> void:
	if other == rail:
		return
	rail = other
	_shown = null


## Shows the near side of `whole`, a sheet's cell, drawn from `from` (its top left corner) round the boat's own
## place `at`, mirrored or not, looking as the sprite it belongs to does with `like`.
func show_of(whole: Texture2D, at: Vector2, from: Vector2, flipped: bool, like: Material) -> void:
	position = at + Vector2(0.0, FRONT_PX)
	if whole != _shown or from != _from or flipped != _flipped:
		_shown = whole
		_from = from
		_flipped = flipped
		_cut_out()
	var look := material as ShaderMaterial
	var its := like as ShaderMaterial
	if its == null or its.shader != BoatAfloat.SHADER:
		look.set_shader_parameter(WATER_LINE, BoatAfloat.UNCUT_Y)
		return
	for name_of: StringName in OPENED:
		look.set_shader_parameter(name_of, its.get_shader_parameter(name_of))
	var line: Variant = its.get_shader_parameter(WATER_LINE)
	look.set_shader_parameter(WATER_LINE, (float(line) if line != null else 0.0) - FRONT_PX)


func _cut_out() -> void:
	var cell := _shown as AtlasTexture
	if cell == null or rail.size() < 2:
		polygon = PackedVector2Array()
		return
	var size: Vector2 = cell.region.size
	var inside: PackedVector2Array = rail.duplicate()
	inside.append(Vector2(rail[rail.size() - 1].x, size.y))
	inside.append(Vector2(rail[0].x, size.y))
	var placed := PackedVector2Array()
	var pixels := PackedVector2Array()
	for point: Vector2 in inside:
		placed.append(_from + Vector2(size.x - point.x if _flipped else point.x, point.y - FRONT_PX))
		pixels.append(cell.region.position + point)
	texture = cell.atlas
	polygon = placed
	uv = pixels
