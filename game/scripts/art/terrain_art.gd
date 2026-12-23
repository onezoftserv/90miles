class_name TerrainArt
extends RefCounted
## Pure, static rules that say which tile a cell gets on each land layer (design.md D11, D14, K39,
## K40): no node, no scene and no random number generator, so every peer and every rebuild picks
## the same tile. The numbers (layers, source ids, picks) are in `terrain_art.tres`.
## A cell is a layer's member when its terrain is one the layer counts; a corner of a cell is land
## when all four cells that share it are members. A layout's tide-pool cells (water to the grid)
## count as land for the Sand layer only (T3).

const SAND: StringName = &"Sand"
const DUNE: StringName = &"Dune"
const BRUSH: StringName = &"Brush"
const PLAIN: StringName = &"Plain"
## Corner bits of a mask.
const NW: int = 1
const NE: int = 2
const SW: int = 4
const SE: int = 8
const FULL: int = 15
## The low 32 bits of an int.
const MASK_32: int = 0xffffffff
## A corner set's tile of mask m is at column m % COLUMNS, row m / COLUMNS; its picks are on PICK_ROW.
const COLUMNS: int = 4
const PICK_ROW: int = 4
## A palm cell counts for the dune when at least this many of its four orthogonal neighbours do
## (art-terrain-polish D1), so a palm in the dune keeps the dune whole round it and a palm out on
## the beach never becomes a lone dune blob.
const PALM_DUNE_SIDES: int = 3
## art-rampas: the corner of each slope piece. Piece k < 4 has land at SLOPE_CORNERS[k] alone; piece
## k >= 4 has water at SLOPE_CORNERS[k - 4] alone.
const SLOPE_CORNERS: Array[int] = [NW, NE, SW, SE]
## The two diagonal neighbours a land corner's slope runs between: a cell with land at NW or SE
## alone lies on a stair that runs NE to SW, one with land at NE or SW on a stair that runs NW to SE.
const SLOPE_ENDS: Dictionary[int, Array] = {
	NW: [Vector2i(1, -1), Vector2i(-1, 1)],
	SE: [Vector2i(1, -1), Vector2i(-1, 1)],
	NE: [Vector2i(-1, -1), Vector2i(1, 1)],
	SW: [Vector2i(-1, -1), Vector2i(1, 1)],
}
## The two orthogonal neighbours toward each corner.
const CORNER_SIDES: Dictionary[int, Array] = {
	NW: [Vector2i(-1, 0), Vector2i(0, -1)],
	NE: [Vector2i(1, 0), Vector2i(0, -1)],
	SW: [Vector2i(-1, 0), Vector2i(0, 1)],
	SE: [Vector2i(1, 0), Vector2i(0, 1)],
}
## el-hilo-de-arena: the sides across which a cell can be linked to a neighbour, and the corners of each. A strip
## of land one cell wide has no land corner, so its masks alone draw a row of islets: a cell whose neighbour is
## land while both corners of the side between them are water is linked to it there (`links`).
const LINK_SIDES: Dictionary[int, Vector2i] = {1: Vector2i(0, -1), 2: Vector2i(1, 0), 4: Vector2i(0, 1), 8: Vector2i(-1, 0)}
const LINK_CORNERS: Dictionary[int, int] = {1: NW | NE, 2: NE | SE, 4: SW | SE, 8: NW | SW}
## The thin pieces of a layer's sheet, by 16 x corner mask + links, in the order they stand from the art data's
## `thin_row` (tools/art/terrain.py THINS).
const THIN_PIECES: Array[int] = [
	1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
	18, 20, 22, 36, 40, 44, 52, 65, 66, 67, 82, 129, 136, 137, 168, 193,
]
## The four cells that share each corner, as offsets from the cell.
const CORNER_CELLS: Dictionary[int, Array] = {
	NW: [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)],
	NE: [Vector2i(0, -1), Vector2i(1, -1), Vector2i(0, 0), Vector2i(1, 0)],
	SW: [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(-1, 1), Vector2i(0, 1)],
	SE: [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
}
## The point each corner of a cell is, numbered by the cell whose north-west corner it is.
const CORNER_POINTS: Dictionary[int, Vector2i] = {NW: Vector2i(0, 0), NE: Vector2i(1, 0), SW: Vector2i(0, 1), SE: Vector2i(1, 1)}
## monte-adentro: tells the patches' hash from the points' own, and how much the point's own weighs.
const PATCH_SALT: int = 0x3ad8025f
const OWN_SHARE: float = 0.3

static var _data: TerrainArtData


static func data() -> TerrainArtData:
	if _data == null:
		_data = TerrainArtData.standard()
	return _data


## The cosmetic seed of a cell: the same for the same layout and cell on every peer and every
## build (design.md D14). Bit 0 is the shore phase's (ShoreRule); the variants use the higher ones.
## The string hash's low bits barely mix (33 is 1 mod 8), so it goes through an avalanche first
## (art-coast-pass D2): without it the picks ran in diagonal stripes.
static func cell_hash(layout_id: StringName, cell: Vector2i) -> int:
	return mix32(hash("%s:%d,%d" % [layout_id, cell.x, cell.y]))


## murmur3's 32-bit finaliser (fmix32) of the low 32 bits of `value`, from 0 to 2^32 - 1. Every
## product is taken in 16-bit halves and masked, so the 64-bit ints never overflow.
static func mix32(value: int) -> int:
	var mixed: int = value & MASK_32
	mixed ^= mixed >> 16
	mixed = _times32(mixed, 0x85ebca6b)
	mixed ^= mixed >> 13
	mixed = _times32(mixed, 0xc2b2ae35)
	mixed ^= mixed >> 16
	return mixed


# (a * b) mod 2^32 for a and b below 2^32.
static func _times32(a: int, b: int) -> int:
	return (a * (b & 0xffff) + (((a * (b >> 16)) & 0xffff) << 16)) & MASK_32


## The depth-mask step of a water kind; -1 for land.
static func depth_step(kind: DataEnums.Terrain) -> int:
	return data().depth_steps.get(kind, -1)


## The layers `kind` is drawn on, from the bottom up: the sand first, then the layers it belongs
## to (design.md D11: membership is cumulative). Water is on none.
static func layers_for(kind: DataEnums.Terrain) -> Array[StringName]:
	var layers: Array[StringName] = []
	if TerrainQuery.is_water(kind):
		return layers
	var art: TerrainArtData = data()
	var own: StringName = art.layer_of.get(kind, SAND)
	var rank: int = art.set_layers.find(own)
	if rank >= 0:
		for index: int in rank + 1:
			layers.append(art.set_layers[index])
	else:
		layers.append(SAND)
		layers.append(own)
	return layers


## True when `cell` belongs to `layer`. `palms` are the layout's palm cells: on the dune layer a
## palm cell counts when at least PALM_DUNE_SIDES of its four orthogonal neighbours count by the
## terrain alone, so the dune round it keeps its corners (art-terrain-polish D1). Callers that pass
## no palms get the terrain-only rule.
static func is_member(layer: StringName, cell: Vector2i, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> bool:
	return _counts(layer, cell, terrain.terrain_at(cell), terrain, pools, palms)


## Every cell of `layer`, in the grid's order.
static func layer_cells(layer: StringName, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for cell: Vector2i in terrain.cells:
		if is_member(layer, cell, terrain, pools, palms):
			found.append(cell)
	if layer == SAND:
		for pool: Vector2i in pools:
			if not terrain.cells.has(pool):
				found.append(pool)
	return found


## The corner mask of `cell` on `layer` (NW 1, NE 2, SW 4, SE 8). On the plain layer a corner
## counts when the four cells are all the cell's own terrain, not merely plain (design.md K39), or
## of its kin (la-piedra: TerrainArtData.plain_kin).
static func corner_mask(layer: StringName, cell: Vector2i, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> int:
	var own: DataEnums.Terrain = terrain.terrain_at(cell)
	# The four corners share the cell itself and its sides, so each neighbour is asked about once.
	if not _counts(layer, cell, own, terrain, pools, palms):
		return 0
	var north: bool = _counts(layer, cell + Vector2i.UP, own, terrain, pools, palms)
	var south: bool = _counts(layer, cell + Vector2i.DOWN, own, terrain, pools, palms)
	var west: bool = _counts(layer, cell + Vector2i.LEFT, own, terrain, pools, palms)
	var east: bool = _counts(layer, cell + Vector2i.RIGHT, own, terrain, pools, palms)
	var mask: int = 0
	if north and west and _counts(layer, cell + Vector2i(-1, -1), own, terrain, pools, palms):
		mask |= NW
	if north and east and _counts(layer, cell + Vector2i(1, -1), own, terrain, pools, palms):
		mask |= NE
	if south and west and _counts(layer, cell + Vector2i(-1, 1), own, terrain, pools, palms):
		mask |= SW
	if south and east and _counts(layer, cell + Vector2i(1, 1), own, terrain, pools, palms):
		mask |= SE
	return mask


## The tile `layer` gives `cell` as {source: int, atlas: Vector2i, alternative: int}, or {} when
## the cell is not in the layer. A cell of an upper layer takes the tile of its own mask from its
## own sheet when the sand under it is whole, and atlas (sand mask, own mask) of the layer's shore
## source otherwise (K39). A full tile, and the brush's islet, take one of the layer's picks by
## the cell's hash; a whole inland cell of a ground with an inland look takes its tile (inland_tile).
static func tile(layer: StringName, cell: Vector2i, layout_id: StringName, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> Dictionary:
	if not is_member(layer, cell, terrain, pools, palms):
		return {}
	var art: TerrainArtData = data()
	var own: int = corner_mask(layer, cell, terrain, pools, palms)
	var sand: int = own if layer == SAND else corner_mask(SAND, cell, terrain, pools)
	var kind: DataEnums.Terrain = terrain.terrain_at(cell)
	if own == FULL and sand == FULL and art.layer_of.get(kind, SAND) == layer:
		var inland: Dictionary = inland_tile(layer, cell, layout_id, terrain, pools, palms)
		if not inland.is_empty():
			return inland
	var row: int = art.plain_row.get(kind, 0) if layer == PLAIN else 0
	var source: int = art.source_of[layer]
	var atlas: Vector2i
	var strip: int = thin(layer, cell, own, terrain, pools, palms)
	if layer == PLAIN and strip >= 0:
		source = art.plain_thin_sources[kind]
		atlas = Vector2i(strip, sand)
	elif sand != FULL and layer != SAND:
		source = art.shore_source_of[layer]
		# A lone sand cell (mask 0) keeps the cut piece: the fit, and so its variants, start at mask 1.
		var block: int = row if layer == PLAIN else (shore_row(layer, cell, layout_id) if sand != 0 else 0)
		atlas = Vector2i(sand, art.shore_row_stride * block + own)
	elif sand == FULL and _pick_row(layer, own) >= 0:
		atlas = Vector2i(_variant(layer, cell, layout_id), PICK_ROW + _pick_row(layer, own))
	elif layer == PLAIN:
		atlas = Vector2i(own, row)
	else:
		var piece: int = slope(layer, cell, terrain, pools, palms)
		var row_of: int = art.slope_row
		if piece < 0:
			piece = strip
			row_of = art.thin_row
		@warning_ignore("integer_division")
		atlas = Vector2i(own % COLUMNS, own / COLUMNS) if piece < 0 else Vector2i(piece % COLUMNS, row_of + piece / COLUMNS)
	return {&"source": source, &"atlas": atlas, &"alternative": 0}


## monte-adentro: the tile a whole inland `cell` of a ground with an inland look (InlandLook) takes on its
## own layer: the column of its corners that hold the ground's feature, on a row picked by the cell's
## hash; {} for a ground with none, and for a cell that keeps its layer's own full tile.
static func inland_tile(layer: StringName, cell: Vector2i, layout_id: StringName, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> Dictionary:
	var look: InlandLook = data().inland_of(terrain.terrain_at(cell))
	if look == null:
		return {}
	var seed_value: int = hash(layout_id)
	var mask: int = own_kind_mask(cell, terrain) if look.of_its_kind else _feature_mask(layer, cell, seed_value, look, terrain, pools, palms)
	if mask == FULL and look.full_keeps_own:
		return {}
	return {&"source": look.source, &"atlas": Vector2i(mask, point_hash(seed_value, cell) % look.variants), &"alternative": 0}


## el-farallon: the corners of `cell` that no land of another kind touches (InlandLook.of_its_kind):
## the cliff's teeth and the pebbles end halfway over the cells next to other ground, and run on to the sea.
static func own_kind_mask(cell: Vector2i, terrain: GridTerrain) -> int:
	var own: DataEnums.Terrain = terrain.terrain_at(cell)
	var mask: int = 0
	for corner: int in CORNER_CELLS:
		var whole: bool = true
		for offset: Vector2i in CORNER_CELLS[corner]:
			var kind: DataEnums.Terrain = terrain.terrain_at(cell + offset)
			whole = whole and (kind == own or TerrainQuery.is_water(kind))
		if whole:
			mask |= corner
	return mask


# The corners of the whole inland `cell` that hold the feature of `look`.
static func _feature_mask(layer: StringName, cell: Vector2i, seed_value: int, look: InlandLook, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i]) -> int:
	var inside: bool = _all_count(layer, cell, -2, 2, terrain, pools, palms)
	var mask: int = 0
	for corner: int in CORNER_POINTS:
		var point: Vector2i = cell + CORNER_POINTS[corner]
		var deep: bool = inside or _all_count(layer, point, -2, 1, terrain, pools, palms)
		if has_feature(seed_value, point, look) if deep else look.on_edges:
			mask |= corner
	return mask


## Whether the corner `point` (the north-west corner of the cell of that number) holds the feature of
## `look` on the island of `seed_value`: value noise `patch_cells` wide with a little of the point's
## own, so the feature lies in patches with ragged edges.
static func has_feature(seed_value: int, point: Vector2i, look: InlandLook) -> bool:
	var at: Vector2 = Vector2(point) / look.patch_cells
	var from := Vector2i(floori(at.x), floori(at.y))
	var part: Vector2 = at - Vector2(from)
	var patches: int = seed_value ^ PATCH_SALT
	var north: float = lerpf(_share(patches, from), _share(patches, from + Vector2i(1, 0)), part.x)
	var south: float = lerpf(_share(patches, from + Vector2i(0, 1)), _share(patches, from + Vector2i(1, 1)), part.x)
	return lerpf(lerpf(north, south, part.y), _share(seed_value, point), OWN_SHARE) < look.share


## mix32 of `point` on the island of `seed_value`: a cheaper cell_hash for the many points a ground asks.
static func point_hash(seed_value: int, point: Vector2i) -> int:
	return mix32(seed_value ^ (point.x * 73856093) ^ (point.y * 19349663))


static func _share(seed_value: int, point: Vector2i) -> float:
	return float(point_hash(seed_value, point) & 0xffff) / 65536.0


# Whether every cell from `from` to `to` on both axes round `at` counts for `layer`.
static func _all_count(layer: StringName, at: Vector2i, from: int, to: int, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i]) -> bool:
	var own: DataEnums.Terrain = terrain.terrain_at(at)
	for y: int in range(from, to + 1):
		for x: int in range(from, to + 1):
			if not _counts(layer, at + Vector2i(x, y), own, terrain, pools, palms):
				return false
	return true


## art-rampas: the 45° slope piece `cell` takes on `layer`, 0 to 7, or -1 for its square tile. A
## cell with land at one corner alone (pieces 0 to 3) slopes when both diagonal neighbours its line
## runs between are members, so it sits on a stair; a cell with water at one corner alone (pieces 4
## to 7) slopes when a neighbour toward that corner is such a stair cell, so the line runs on through
## it. Only the bare ground of a layer slopes (`_slope_ground`). Drawing only: the grid is unchanged.
static func slope(layer: StringName, cell: Vector2i, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> int:
	if not data().slope_layers.has(layer) or not _slope_ground(layer, cell, terrain, pools, palms):
		return -1
	var own: int = corner_mask(layer, cell, terrain, pools, palms)
	var outer: int = SLOPE_CORNERS.find(own)
	if outer >= 0:
		return outer if _on_stair(layer, cell, own, terrain, pools, palms) else -1
	var inner: int = SLOPE_CORNERS.find(FULL ^ own)
	if inner < 0:
		return -1
	for step: Vector2i in CORNER_SIDES[FULL ^ own]:
		var next: Vector2i = cell + step
		if _slope_ground(layer, next, terrain, pools, palms):
			var theirs: int = corner_mask(layer, next, terrain, pools, palms)
			if SLOPE_CORNERS.has(theirs) and _on_stair(layer, next, theirs, terrain, pools, palms):
				return SLOPE_CORNERS.size() + inner
	return -1


## el-hilo-de-arena: the thin piece `cell` takes on `layer`, or -1: its mask `own` with an arm to every neighbour
## its corners leave it cut from. Only a layer whose sheet holds them, and a plain ground with a source of them,
## has them. Drawing only.
static func thin(layer: StringName, cell: Vector2i, own: int, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> int:
	if not (data().plain_thin_sources.has(terrain.terrain_at(cell)) if layer == PLAIN else data().thin_layers.has(layer)):
		return -1
	var found: int = links(layer, cell, own, terrain, pools, palms)
	return THIN_PIECES.find(16 * own + found) if found != 0 else -1


## The sides across which `cell`, whose corner mask is `own`, meets a member of `layer` with no land corner
## between them, as the bits of LINK_SIDES. A tide pool stands by itself, a ring of sand round its water: it is
## land to its corners, but no arm leaves it and none reaches it.
static func links(layer: StringName, cell: Vector2i, own: int, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> int:
	var kind: DataEnums.Terrain = terrain.terrain_at(cell)
	var found: int = 0
	if layer == SAND and pools.has(cell):
		return found
	for side: int in LINK_SIDES:
		if layer == SAND and pools.has(cell + LINK_SIDES[side]):
			continue
		if own & LINK_CORNERS[side] == 0 and _counts(layer, cell + LINK_SIDES[side], kind, terrain, pools, palms):
			found |= side
	return found


# True when both diagonal neighbours the slope of a cell with land at `corner` alone runs between
# are members of `layer`.
static func _on_stair(layer: StringName, cell: Vector2i, corner: int, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i]) -> bool:
	for step: Vector2i in SLOPE_ENDS[corner]:
		if not is_member(layer, cell + step, terrain, pools, palms):
			return false
	return true


# Whether `cell` is bare ground of `layer`, where a slope may cut its corner: on the sand a cell of
# the sand alone (no upper layer is drawn over it, a tide pool never slopes); on the dune a dune
# cell on whole sand with no brush over it. A cut corner never shows under another layer's edge.
static func _slope_ground(layer: StringName, cell: Vector2i, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i]) -> bool:
	if layer == SAND:
		return not pools.has(cell) and is_member(SAND, cell, terrain, pools) and layers_for(terrain.terrain_at(cell)).size() == 1
	if layer == DUNE:
		return is_member(DUNE, cell, terrain, pools, palms) and not is_member(BRUSH, cell, terrain, pools, palms) \
			and corner_mask(SAND, cell, terrain, pools) == FULL
	return false


## The block of 16 rows of `layer`'s shore sheet that `cell` takes: one block per whole shore piece
## (art-terrain-polish D5), picked by the cell's hash; 0 for a layer with one piece. Plain rows
## are blocks by terrain instead (`plain_row`).
static func shore_row(layer: StringName, cell: Vector2i, layout_id: StringName) -> int:
	var count: int = int(data().shore_variants.get(layer, 1))
	if count <= 1:
		return 0
	return (cell_hash(layout_id, cell) >> 1) % count


## The pick row (0 for row 4) whose picks replace the tile of `own` on `layer`, or -1.
static func _pick_row(layer: StringName, own: int) -> int:
	var masks: PackedInt32Array = data().variant_masks.get(layer, PackedInt32Array())
	if not masks.is_empty():
		return masks.find(own)
	return 0 if own == data().variant_mask.get(layer, -1) else -1


static func _variant(layer: StringName, cell: Vector2i, layout_id: StringName) -> int:
	var roll: int = cell_hash(layout_id, cell) >> 1
	var weights: PackedInt32Array = data().variant_weights.get(layer, PackedInt32Array())
	if weights.is_empty():
		return roll % int(data().variant_count[layer])
	var total: int = 0
	for weight: int in weights:
		total += weight
	var at: int = roll % total
	for pick: int in weights.size():
		if at < weights[pick]:
			return pick
		at -= weights[pick]
	return weights.size() - 1


# Whether `at` counts as land for `layer`; `own` is the terrain of the cell whose corners are asked,
# which only the plain layer reads. A palm in `palms` counts for the dune by its neighbours.
static func _counts(layer: StringName, at: Vector2i, own: DataEnums.Terrain, terrain: GridTerrain, pools: Array[Vector2i], palms: Array[Vector2i] = []) -> bool:
	var kind: DataEnums.Terrain = terrain.terrain_at(at)
	if layer == SAND:
		return not TerrainQuery.is_water(kind) or pools.has(at)
	if TerrainQuery.is_water(kind):
		return false
	var art: TerrainArtData = data()
	if layer == PLAIN:
		if art.layer_of.get(kind, SAND) != PLAIN:
			return false
		# la-piedra: a plain terrain of the cell's own kin counts as its own (no sand seam between them).
		var kin: int = art.plain_kin.get(own, 0)
		return kind == own or kin > 0 and art.plain_kin.get(kind, 0) == kin
	var rank: int = art.set_layers.find(art.layer_of.get(kind, SAND))
	if rank >= 0 and rank >= art.set_layers.find(layer):
		return true
	return layer == DUNE and palms.has(at) and _dune_sides(at, terrain, pools) >= PALM_DUNE_SIDES


# How many of `at`'s four orthogonal neighbours count for the dune by their terrain alone.
static func _dune_sides(at: Vector2i, terrain: GridTerrain, pools: Array[Vector2i]) -> int:
	var sides: int = 0
	for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if _counts(DUNE, at + step, DataEnums.Terrain.DUNE, terrain, pools):
			sides += 1
	return sides
