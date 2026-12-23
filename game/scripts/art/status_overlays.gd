class_name StatusOverlays
extends RefCounted
## la-tablilla (art-pass "A companion's status drawn on its figure"): the overlays of a companion's
## statuses over its standing figure. Each status whose data names an `overlay` gets one Sprite2D
## under the figure's sprite, named `Status_<id>`, with the sprite's filter, `centered` and offset,
## shown while the status is active and hidden (kept) when it ends. Being the sprite's children they
## turn and grey with it (a dead companion lies on its side); `flip_h` does not carry to children, so
## it is copied on every draw. Drawing only: nothing here is read by a rule.

const NAME: String = "Status_%s"
## la-gente-tambien: the overlay's own note of whether its status is active.
const ACTIVE: StringName = &"active"


## Draws on `sprite` the overlay of each of `statuses` whose id is in `active`, and hides the rest.
## Nothing happens without a sprite.
static func draw(sprite: Sprite2D, statuses: Array[CompanionStatusData], active: PackedStringArray) -> void:
	if sprite == null:
		return
	for status: CompanionStatusData in statuses:
		if status == null or status.overlay == null or status.id.is_empty():
			continue
		var shown: bool = active.has(String(status.id))
		var layer := sprite.get_node_or_null(NodePath(NAME % status.id)) as Sprite2D
		if layer == null:
			if not shown:
				continue
			layer = Sprite2D.new()
			layer.name = NAME % status.id
			layer.texture = status.overlay
			layer.texture_filter = sprite.texture_filter
			layer.centered = sprite.centered
			layer.offset = sprite.offset
			sprite.add_child(layer)
		layer.set_meta(ACTIVE, shown)
		layer.visible = shown
		layer.flip_h = sprite.flip_h


## la-gente-tambien: follows the figure as it turns: the overlays are drawn for its front frame, so from the
## side and from behind they are not shown.
static func turn(sprite: Sprite2D, front: bool) -> void:
	if sprite == null:
		return
	for child: Node in sprite.get_children():
		var layer := child as Sprite2D
		if layer == null or not layer.has_meta(ACTIVE):
			continue
		layer.visible = front and bool(layer.get_meta(ACTIVE))
		layer.flip_h = sprite.flip_h


## Whether `sprite` has an overlay to show, from the front.
static func any(sprite: Sprite2D) -> bool:
	return sprite != null and sprite.get_children().any(func(layer: Node) -> bool: return layer.has_meta(ACTIVE) and bool(layer.get_meta(ACTIVE)))


## The overlay sprite of status `id` on `sprite`, shown or not, or null when none was made.
static func layer_of(sprite: Sprite2D, id: StringName) -> Sprite2D:
	if sprite == null:
		return null
	return sprite.get_node_or_null(NodePath(NAME % id)) as Sprite2D


## Whether `sprite` shows the overlay of status `id` now.
static func shows(sprite: Sprite2D, id: StringName) -> bool:
	var layer := layer_of(sprite, id)
	return layer != null and layer.visible
