class_name Pier
extends Sprite2D
## barcos-de-verdad (art-pass "A dock runs out over the water"): a dock drawn from its decor cell out over
## the side the water is on, on every shore the generator can put it. Its land end lies flat under
## everybody's feet; the rest stands on its piles over the water, so a swimmer passes under it and it turns
## see-through round them (SeeThrough). The root is the part over the water; `Land` is the rest. The cells
## under it are what they were: nobody walks where the water was. Each side has a picture of its own, so the
## light falls from the same corner and its piles stand only where there is water. Its boards throw a shadow
## on the water: what makes them a floor over it and not a fence in it. Drawing only: it reads its island.

## The docks of every island on this peer, for the boats that lie beside them (RouteSightingLook).
const GROUP: StringName = &"piers"
const LAND_NAME: StringName = &"Land"
const SHADE_NAME: StringName = &"Shade"
## How far the boards' shadow falls from under them, down and to the right as every shadow does.
const SHADE_FALLS: Vector2 = Vector2(2.0, 4.0)
const TILE: float = 16.0
## How many tiles from its cell the water is looked for.
const REACH: int = 4
## The sides, in the order a tie is settled.
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

## The pictures for water to the west, the south and the north. Without the west one the dock's own is
## mirrored; without the south one it runs east or west anyway; without the north one the south's does.
@export var west: Texture2D
@export var across: Texture2D
@export var north: Texture2D
## How much of the picture's length lies on the land.
@export var land_px: int = 26
## The picture's top edge from the middle of its cell when it runs east or west.
@export var top_px: int = -30
## How much of the picture's bottom is piles standing in the water under the boards: a boat may hide them.
@export var piles_px: int = 13
## Its boards inside the picture for the east, and inside the one for the south (what throws the shadow).
@export var boards: Rect2 = Rect2()
@export var boards_across: Rect2 = Rect2()
## la-tierra-viva: where its piles come out of the water inside each of those pictures (WaterMarks).
@export var piles: PackedVector2Array = PackedVector2Array()
@export var piles_west: PackedVector2Array = PackedVector2Array()
@export var piles_across: PackedVector2Array = PackedVector2Array()
@export var piles_north: PackedVector2Array = PackedVector2Array()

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
	BoatAfloat.open_at_the_foot(self)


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
	var thrown: Rect2 = boards
	if side.y != 0:
		texture = north if side == Vector2i.UP and north != null else across
		thrown = boards_across
	elif side == Vector2i.LEFT:
		thrown.position.x = texture.get_size().x - thrown.end.x
		if west != null:
			texture = west
	var size: Vector2 = texture.get_size()
	var land := Rect2()
	var sea := Rect2()
	var at := Vector2.ZERO
	match side:
		Vector2i.RIGHT, Vector2i.LEFT:
			flip_h = side == Vector2i.LEFT and west == null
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
	_shade(thrown.intersection(sea), at)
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


## la-tierra-viva: where its piles come out of the water, in the world.
func pile_feet() -> PackedVector2Array:
	var shown: PackedVector2Array = piles
	match side:
		Vector2i.LEFT:
			shown = piles_west
		Vector2i.DOWN:
			shown = piles_across
		Vector2i.UP:
			shown = piles_north if north != null else piles_across
	var found := PackedVector2Array()
	for foot: Vector2 in shown:
		found.append(global_position + _whole.position + foot)
	return found


# The shadow of `part`, the boards that stand over the water, on that water: seen under their near edge, past
# their right one and through the gaps between them.
func _shade(part: Rect2, at: Vector2) -> void:
	if not part.has_area():
		return
	var shade := Polygon2D.new()
	shade.name = SHADE_NAME
	shade.color = HullShadow.DARK
	shade.show_behind_parent = true
	var fallen := Rect2(at + part.position + SHADE_FALLS, part.size)
	# On the water only: its land end lies lower than the shadow is drawn.
	if side == Vector2i.LEFT:
		fallen.size.x -= SHADE_FALLS.x
	elif side == Vector2i.UP:
		fallen.size.y -= SHADE_FALLS.y
	shade.polygon = PackedVector2Array([fallen.position, Vector2(fallen.end.x, fallen.position.y), fallen.end, Vector2(fallen.position.x, fallen.end.y)])
	add_child(shade)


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
