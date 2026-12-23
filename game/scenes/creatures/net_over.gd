class_name NetOver
extends Node2D
## enredado: the thrown net drawn over a tangled creature, on every peer (its parent's synced
## `tangled`). Drawing only: it reads the creature and changes nothing.

const NODE_NAME: StringName = &"NetOver"
## lo-que-se-prende: the net (StructureArtData.net, net_wide) draped over something small and over something a
## body long, by how wide the
## creature is drawn; its leads lie just under the creature's feet.
const WIDE_FROM_PX: float = 28.0
const LEADS_PX: float = 2.0
const LOOK: NodePath = ^"Look"

var _drawn_for: Vector2 = Vector2.ZERO


func _init() -> void:
	name = NODE_NAME
	z_index = 1
	visible = false


func _process(_delta: float) -> void:
	var creature := get_parent()
	var shown: bool = is_instance_valid(creature) and creature.get(&"tangled") == true
	if shown:
		# With its feet, wherever it is drawn: on a client between two places, in the air, on a perch.
		position = Vector2(0.0, LEADS_PX) + Vector2(drawn().get_center().x, drawn().end.y)
		var size: Vector2 = drawn().size
		if size != _drawn_for:
			_drawn_for = size
			queue_redraw()
	visible = shown


func _draw() -> void:
	var net: Texture2D = art_for(_drawn_for)
	if net != null:
		draw_texture(net, PropLook.top_left(net.get_size(), 0.0))


## The net for a creature drawn `size` big.
static func art_for(size: Vector2) -> Texture2D:
	var art: StructureArtData = StructureArtData.standard()
	return art.net_wide if size.x >= WIDE_FROM_PX else art.net


## Where its creature's picture is, from the creature: its look's, in the air and on a perch too; a tile
## without one.
func drawn() -> Rect2:
	var look := get_parent().get_node_or_null(LOOK) as Node2D
	var sprite := look.get(&"sprite") as AnimatedSprite2D if look != null else null
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		return Rect2(-8.0, -11.0, 16.0, 16.0)
	var size: Vector2 = sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_size()
	return Rect2(look.position + sprite.position - size / 2.0, size)
