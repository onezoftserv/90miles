class_name BoatAfloat
extends RefCounted
## barcos-de-verdad (art-pass "Boats are as big as the people who ride them"): puts a boat's sprite in the
## water. It is cut at its water line with the ripple on it, and it turns see-through round whoever
## stands or swims behind it, because a boat as tall as its cabin hides more than the hull it lies on.
## A boat drawn up on the sand is whole and only turns see-through. Drawing only.

const SHADER: Shader = preload("res://scenes/art/boat_afloat.gdshader")
## A water line no picture reaches: the boat is drawn whole.
const UNCUT_Y: float = 10000.0
## te-llevan-preso: who is in a boat, or stands at its side as its crew: nobody is behind the hull they are drawn with,
## so none opens round them (SeeThrough).
const RIDES: StringName = &"rides_a_boat"
## Read when a boat is first drawn, never while scripts load: SeeThrough knows every creature and player,
## and they know the looks that call this, a circle that left the island's build site empty.
const SEE_THROUGH: String = "res://scenes/art/see_through.gd"


## Draws `sprite` (a Sprite2D or an AnimatedSprite2D with its picture already on it) cut at
## `water_line_y`, in its own pixels.
static func put(sprite: Node2D, water_line_y: float = UNCUT_Y) -> void:
	var look := sprite.material as ShaderMaterial
	if look == null:
		look = ShaderMaterial.new()
		look.shader = SHADER
		sprite.material = look
	look.set_shader_parameter(&"water_line_y", water_line_y)
	if sprite.is_inside_tree() and not sprite.has_node(^"SeeThrough"):
		(load(SEE_THROUGH) as GDScript).call(&"over", sprite)
		open_at_the_foot(sprite)


## People swim and walk right up to `sprite`, a boat, a dock or a deck's cabin: it opens for them at its foot.
static func open_at_the_foot(sprite: Node2D) -> void:
	(load(SEE_THROUGH) as GDScript).call(&"nothing_under", sprite)
