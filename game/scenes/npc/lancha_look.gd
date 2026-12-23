class_name LanchaLook
extends Node2D
## los-lancheros (art-pass "The smugglers' boat beached beside them"): the go-fast boat the smugglers
## came in, beached on the sand beside their figure. A child of the crew's NpcBody, so it shows only
## while they are ashore (the role hides the body by day) and goes when they shove off (the keeper
## frees the body), its shadow on the sand under it. It lies on the side of the nearer water, east or west, its bow toward the crew
## and its stern in the surf; with no water in reach it lies east. Drawing only (`art_view`): it is
## placed from the island this peer already holds and writes nothing back, so every peer draws it
## the same and the smugglers work the same with the art stripped.

const NODE_NAME: StringName = &"Lancha"
## The ground the stern may lie in.
const WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS]

var sprite: AnimatedSprite2D = null
## +1 when the boat lies east of the crew, -1 west.
var side: int = 1
var _art: LanchaArt = LanchaArt.standard()


## The boat beside the crew's `body`, made the first time (its side read from `built`, the island
## this peer holds); null without a body.
static func beside(body: NpcBody, built: IslandLayout) -> LanchaLook:
	if body == null:
		return null
	var look := body.get_node_or_null(NodePath(String(NODE_NAME))) as LanchaLook
	if look != null:
		return look
	look = LanchaLook.new()
	look.name = NODE_NAME
	var reach: int = look._art.reach_tiles if look._art != null else 0
	look.side = water_side(built, CreatureNav.cell_of(body.position), reach)
	body.add_child(look)
	# Behind the crew's own figure and shadow.
	body.move_child(look, 0)
	return look


## The side, +1 east or -1 west, of the water nearest `cell` along its row within `reach` tiles
## (east first on a tie); +1 when there is none, or no island.
static func water_side(built: IslandLayout, cell: Vector2i, reach: int) -> int:
	if built == null:
		return 1
	for step: int in range(1, reach + 1):
		for way: int in [1, -1]:
			if WATER.has(built.terrain.terrain_at(cell + Vector2i(way * step, 0))):
				return way
	return 1


func _ready() -> void:
	add_to_group(&"art_view")
	sprite = AnimatedSprite2D.new()
	sprite.name = &"Sprite"
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _art == null or _art.frames == null:
		add_child(sprite)
		return
	sprite.sprite_frames = _art.frames
	# Drawn bow toward +x: lying east, it is mirrored so the bow points back at the crew.
	sprite.flip_h = side > 0
	sprite.offset = _art.offset_for(side)
	add_child(HullShadow.create(_art.shadow_half, _art.shadow_at(side)))
	add_child(sprite)
	if sprite.sprite_frames.has_animation(LanchaArt.BEACHED):
		sprite.play(LanchaArt.BEACHED)
	BoatAfloat.put(sprite)
