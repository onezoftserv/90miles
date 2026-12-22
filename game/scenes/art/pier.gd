class_name Pier
extends Sprite2D
## barcos-de-verdad (art-pass "A dock runs out over the water"): a dock drawn from its decor cell out over
## the side the water is on, on every shore the generator can put it. Its land end lies flat under
## everybody's feet; the rest stands on its piles over the water, so a swimmer passes under it and it turns
## see-through round them (SeeThrough). The root is the part over the water; `Land` is the rest. The cells
## under it are what they were: nobody walks where the water was. Drawing only: it reads its island.

## The docks of every island on this peer, for the boats that lie beside them (RouteSightingLook).
const GROUP: StringName = &"piers"
const LAND_NAME: StringName = &"Land"
const TILE: float = 16.0
## How many tiles from its cell the water is looked for.
const REACH: int = 4
## The sides, in the order a tie is settled.
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

## The picture for water to the north or the south; without one the dock runs east or west anyway.
@export var across: Texture2D
## How much of the picture's length lies on the land.
@export var land_px: int = 26
## The picture's top edge from the middle of its cell when it runs east or west.
@export var top_px: int = -30
## How much of the picture's bottom is piles standing in the water under the boards: a boat may hide them.
@export var piles_px: int = 13
## Drawn for water to the east: mirrored for water to the west. A picture alike at both ends is not.
@export var mirrored_west: bool = true

## The side it runs out over, and the first tile of water on it, once it is laid.
var side: Vector2i = Vector2i.RIGHT
var tiles_to_water: int = 1
var _whole: Rect2 = Rect2()


func _ready() -> void:
	add_to_group(GROUP)
	var built: IslandLayout = _island()
	if built != null:
		look_for_water(built.terrain, CreatureNav.cell_of(position))
	lay()


## The nearest water in a straight line from `cell`, within REACH tiles.
func look_for_water(terrain: TerrainQuery, cell: Vector2i) -> void:
	for step: int in range(1, REACH + 1):
		for way: Vector2i in SIDES:
			if way.y != 0 and across == null:
				continue
			if TerrainQuery.is_water(terrain.terrain_at(cell + way * step)):
				side = way
				tiles_to_water = step
				return


## Draws both parts for the side it runs out over.
func lay() -> void:
	var shore: float = TILE * (float(tiles_to_water) - 0.5)
	if side.y != 0:
		texture = across
	var size: Vector2 = texture.get_size()
	var land := Rect2()
	var sea := Rect2()
	var at := Vector2.ZERO
	match side:
		Vector2i.RIGHT, Vector2i.LEFT:
			flip_h = side == Vector2i.LEFT and mirrored_west
			var rest: float = size.x - land_px
			var land_first: bool = side == Vector2i.RIGHT
			at = Vector2(shore - land_px if land_first else -shore - rest, top_px)
			land = Rect2(0.0 if land_first else rest, 0.0, land_px, size.y)
			sea = Rect2(float(land_px) if land_first else 0.0, 0.0, rest, size.y)
		_:
			flip_h = false
			var rest: float = size.y - land_px
			var land_first: bool = side == Vector2i.DOWN
			at = Vector2(-floorf(size.x * 0.5), shore - land_px if land_first else -shore - rest)
			land = Rect2(0.0, 0.0 if land_first else rest, size.x, land_px)
			sea = Rect2(0.0, float(land_px) if land_first else 0.0, size.x, rest)
			# It sorts by the foot of the part over the water: a swimmer nearer than that is in front.
			var foot: float = at.y + sea.end.y - TILE * 0.5
			position.y += foot
			at.y -= foot
	_whole = Rect2(at, size)
	_show(self, sea, at)
	var ashore := Sprite2D.new()
	ashore.name = LAND_NAME
	ashore.texture = texture
	ashore.centered = false
	ashore.flip_h = flip_h
	ashore.z_index = DecorView.FLAT_Z
	_show(ashore, land, at)
	add_child(ashore)


## Its boards in the world, from the land end to the last pile.
func boards_rect() -> Rect2:
	return Rect2(global_position + _whole.position, _whole.size - Vector2(0.0, float(piles_px)))


# One part of the picture, `part` of it as it is seen, on `sprite`; a mirrored picture's parts are read
# from its other end.
func _show(sprite: Sprite2D, part: Rect2, at: Vector2) -> void:
	sprite.region_enabled = true
	var from: Rect2 = part
	if sprite.flip_h:
		from.position.x = sprite.texture.get_size().x - part.end.x
	sprite.region_rect = from
	sprite.offset = at + part.position


# The island whose decor this is (DecorView's parent), or null in a bare test.
func _island() -> IslandLayout:
	var node: Node = get_parent()
	while node != null:
		var built := node.get(&"built") as IslandLayout
		if built != null:
			return built
		node = node.get_parent()
	return null
