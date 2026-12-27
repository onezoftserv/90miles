class_name CoveredGround
extends RefCounted
## lo-que-el-ciclon-se-lleva (crafting-inventory "Placing a build site"): the cells of an island that something
## tall is drawn on or before: what is put there is behind a board, a wall or a trunk, or over it. The first fire
## of every run burned behind the sign two cells south of the first bench, with nothing to see but its smoke.
## Pure: the same island gives the same cells. SitePlacer reads them (`GridTerrain.covered`). The trees of the growth are not
## among them: they keep off a bench, and open round a fire (GrowthView).

const TILE: float = float(IslandLayout.TILE)
## A picture covers a cell when at least this share of a thing a tile wide and high on it is under the picture:
## a post's edge beside it is not in its way.
const SHARE: float = 0.33


## The covered cells of `built`.
static func of(built: IslandLayout) -> Dictionary[Vector2i, bool]:
	var found: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in NpcPlacement.hidden_cells(built) + NpcPlacement.behind_palms(built.palms) + built.palms:
		found[cell] = true
	var decor: DecorArtData = DecorArtData.standard()
	for thing: Dictionary in built.decor:
		var at: Vector2i = thing["cell"]
		var look: DecorLook = decor.look_for(thing["decor_id"], built.terrain.terrain_at(at))
		if look != null and look.upright and look.draws():
			_behind(found, at, look.size_px(), look.offset)
	var art: StructureArtData = StructureArtData.standard()
	for entry: Dictionary in built.signs:
		# Words written on a thing have no board (a-la-vista).
		if decor.words_on(built, entry) == DecorArtData.NOWHERE:
			_behind(found, entry["cell"], art.sign_texture((entry["sign"] as IslandSignData).look).get_size(), Vector2.ZERO)
	return found


# Marks the cells that a picture of `size`, standing on the middle of `foot` and moved by `offset`, covers: its own
# and those behind it.
static func _behind(found: Dictionary[Vector2i, bool], foot: Vector2i, size: Vector2, offset: Vector2) -> void:
	found[foot] = true
	var picture := Rect2(Vector2(-size.x / 2.0, -size.y) + offset, size)
	var side: int = ceili((size.x / 2.0 + absf(offset.x)) / TILE)
	for up: int in range(1, ceili((size.y - offset.y) / TILE) + 1):
		for x: int in range(-side, side + 1):
			var thing := Rect2(x * TILE - TILE / 2.0, -up * TILE - TILE, TILE, TILE)
			if picture.intersection(thing).get_area() >= SHARE * TILE * TILE:
				found[foot + Vector2i(x, -up)] = true
