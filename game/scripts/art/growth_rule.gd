class_name GrowthRule
extends RefCounted
## monte-adentro: which cells of an island hold a tree, a shrub or a low plant. Pure and static, from
## the island's art key and the ground it was drawn with alone: every peer, every rebuild and every
## tide draws the same growth, with no random number generator.

## Told apart from the other picks a cell's hash is used for.
const BLOCK_SALT: int = 0x51f15e
const PICK_SALT: int = 0x2c1b3c
const LOOK_SALT: int = 7919
## A tall piece is up to three and a half cells wide and four and a half high, standing on its cell's
## middle: the feet it would cover are up to one cell to the side and this many rows behind it.
const COVER_SIDE: int = 1
const COVER_ROWS: int = 3
## Room round a place (a POI, a sign, the bench, the raft's site, a roof): nothing tall this near.
const PLACE_ROOM: int = 2


## Cell -> (source, piece, 1 when it is tall else 0) for every piece on `ground`. `clear` holds the
## cells where nothing grows and `open` those where nothing tall does.
static func pieces(key: StringName, ground: GridTerrain, looks: Array[GrowthLook], clear: Dictionary[Vector2i, bool], open: Dictionary[Vector2i, bool]) -> Dictionary[Vector2i, Vector3i]:
	var found: Dictionary[Vector2i, Vector3i] = {}
	var by_terrain: Dictionary[DataEnums.Terrain, Array] = {}
	for i: int in looks.size():
		if not by_terrain.has(looks[i].terrain):
			by_terrain[looks[i].terrain] = []
		by_terrain[looks[i].terrain].append(i)
	var seed_value: int = hash(key)
	for cell: Vector2i in ground.cells:
		var rows: Array = by_terrain.get(ground.cells[cell], [])
		if rows.is_empty() or clear.has(cell):
			continue
		for i: int in rows:
			var look: GrowthLook = looks[i]
			if look.tall and open.has(cell):
				continue
			var piece: int = piece_at(seed_value + i * LOOK_SALT, cell, look)
			if piece >= 0:
				found[cell] = Vector3i(look.source, piece, 1 if look.tall else 0)
				break
	return found


## The piece `look` puts on `cell`, or -1.
static func piece_at(seed_value: int, cell: Vector2i, look: GrowthLook) -> int:
	if look.picks.is_empty():
		return -1
	var block := Vector2i(floori(float(cell.x) / look.block.x), floori(float(cell.y) / look.block.y))
	var roll: int = TerrainArt.point_hash(seed_value ^ BLOCK_SALT, block)
	var room := Vector2i(maxi(look.block.x - 1, 1), maxi(look.block.y - 1, 1))
	@warning_ignore("integer_division")
	var at := Vector2i(roll % room.x, (roll >> 8) % room.y)
	if cell != block * look.block + at:
		return -1
	roll = TerrainArt.point_hash(seed_value ^ PICK_SALT, block)
	if float(roll & 0xfff) >= look.share * 4096.0:
		return -1
	return look.picks[(roll >> 12) % look.picks.size()]


## The cells of `built` where nothing grows (`clear`: whatever it was drawn with stands or lies there)
## and where nothing tall does (`open`: it would cover one of those, or crowd a place). `catalog` holds the
## places: the thread that makes the next island passes its own, never the game's (cada-hilo-con-lo-suyo).
static func clearings(built: IslandLayout, catalog: ContentCatalog = null) -> Array[Dictionary]:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var clear: Dictionary[Vector2i, bool] = built.taken_cells()
	var open: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in clear:
		for y: int in range(0, COVER_ROWS + 1):
			for x: int in range(-COVER_SIDE, COVER_SIDE + 1):
				open[cell + Vector2i(x, y)] = true
	var places: Array[Vector2i] = built.hut_cells + built.shelter_cells + built.drink_spots
	places.append_array([built.workbench, built.raft_site, built.chest])
	places.append_array(built.poi_cells.values())
	places.append_array(built.route_starts.values())
	for sign_entry: Dictionary in built.signs:
		places.append(sign_entry["cell"])
	for cell: Vector2i in places:
		for y: int in range(-PLACE_ROOM, PLACE_ROOM + COVER_ROWS):
			for x: int in range(-PLACE_ROOM, PLACE_ROOM + 1):
				var near: Vector2i = cell + Vector2i(x, y)
				open[near] = true
				if absi(x) <= 1 and absi(y) <= 1:
					clear[near] = true
	# los-trastos-del-monte: no bush in the hotel's pool.
	for id: StringName in built.poi_cells:
		var poi := content.get_entry(&"pois", id) as PoiData if content != null else null
		for cell: Vector2i in pit_cells(poi, built.poi_cells[id]):
			clear[cell] = true
	# la-balsa-de-verdad: nor through the deck of the raft that lies ashore, or over it.
	for cell: Vector2i in RaftBed.under(built.terrain, built.raft_site):
		clear[cell] = true
		for y: int in range(0, COVER_ROWS + 1):
			for x: int in range(-COVER_SIDE, COVER_SIDE + 1):
				open[cell + Vector2i(x, y)] = true
	return [clear, open]


## los-trastos-del-monte: the cells the picture of `poi`'s flat fitting (PoiData.fitting_flat) lies on when
## it stands at `cell`; none for a place that stands.
static func pit_cells(poi: PoiData, cell: Vector2i) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	if poi == null or not poi.fitting_flat or poi.fitting_frames == null:
		return found
	var frames: SpriteFrames = poi.fitting_frames
	var size: Vector2 = frames.get_frame_texture(frames.get_animation_names()[0], 0).get_size()
	var side: int = ceili((size.x - IslandLayout.TILE) / 2.0 / IslandLayout.TILE)
	for y: int in range(-ceili((size.y - IslandLayout.TILE / 2.0) / IslandLayout.TILE), 1):
		for x: int in range(-side, side + 1):
			found.append(cell + Vector2i(x, y))
	return found
