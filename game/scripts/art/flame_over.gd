class_name FlameOver
extends Node2D
## la-candela-viva (art-pass "Flames are the brightest thing at night"): the flame of a sprite that has
## one (the raft's stove), drawn over it in its own colours whatever the night is, frame for frame, while it is
## lit; and the little of the night such a small flame opens round itself. It is no light: it holds nothing back
## and shows nobody. A sibling of the sprite. Drawing only.

## The night it opens, in pixels round the flame, and where the flame is from the sprite's node.
const GLOW_PX: float = 24.0
const GLOW_AT: Vector2 = Vector2(0.0, -12.0)

var lit: bool = false
var _sprite: AnimatedSprite2D = null
var _drawn: Texture2D = null


func _init() -> void:
	name = &"FlameOver"
	add_to_group(&"art_view")
	add_to_group(WindowLights.GROUP)
	material = CandelaArt.bright()


## Over `sprite`, drawn right after it.
static func over(sprite: AnimatedSprite2D) -> FlameOver:
	var flame := FlameOver.new()
	flame._sprite = sprite
	flame.show_behind_parent = sprite.show_behind_parent
	sprite.add_sibling(flame)
	return flame


## The sprite burns now (`on`) or does not.
func follow(on: bool) -> void:
	lit = on and _sprite.visible
	visible = lit
	position = _sprite.position
	var now: Texture2D = _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame) if lit else null
	if now != _drawn:
		_drawn = now
		queue_redraw()


func glints() -> Array[Vector3]:
	var found: Array[Vector3] = []
	if lit and is_visible_in_tree():
		var at: Vector2 = to_global(GLOW_AT)
		found.append(Vector3(at.x, at.y, GLOW_PX))
	return found


func _draw() -> void:
	if _drawn != null:
		draw_texture(FlameMask.flame(_drawn, true), _sprite.offset)
