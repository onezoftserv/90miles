class_name ShoreEar
extends RefCounted
## el-monte-suena: what the ground around one tile sounds like, read from the island's terrain as
## every peer holds it (TerrainQuery). Pure: it reads the terrain and returns a Reading; it writes
## nothing and draws no random number.


class Reading extends RefCounted:
	## Tiles from the listener's tile to the nearest sea tile's centre, INF with none in reach.
	var sea_tiles: float = INF
	## Where the sea lies: the pull of every sea tile in reach, nearer ones more, as a vector no
	## longer than 1 (x: east is positive, y: south is positive). Sea all round pulls nowhere.
	var sea_lean: Vector2 = Vector2.ZERO
	## Tiles to the nearest still-water tile, INF with none in reach.
	var lagoon_tiles: float = INF
	## The share (0 to 1) of the tiles within MonteTuning.green_tiles that are growth.
	var green_share: float = 0.0
	## cada-cayo-suena: tiles to the nearest ground of each of MonteTuning.beds, INF with none in reach.
	var bed_tiles: PackedFloat32Array = []


## The reading for a listener on `cell`.
static func read(terrain: TerrainQuery, cell: Vector2i, tuning: MonteTuning) -> Reading:
	var reading := Reading.new()
	if terrain == null or tuning == null:
		return reading
	var reach: int = maxi(tuning.reach_tiles, 1)
	reading.bed_tiles.resize(tuning.beds.size())
	reading.bed_tiles.fill(INF)
	var pull := Vector2.ZERO
	var pull_total: float = 0.0
	var green: int = 0
	var counted: int = 0
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var kind: DataEnums.Terrain = terrain.terrain_at(cell + Vector2i(dx, dy))
			var offset := Vector2(dx, dy)
			var tiles: float = offset.length()
			if absi(dx) <= tuning.green_tiles and absi(dy) <= tuning.green_tiles:
				counted += 1
				if tuning.green_terrains.has(kind):
					green += 1
			for i: int in tuning.beds.size():
				if tiles < reading.bed_tiles[i] and tuning.beds[i].terrains.has(kind):
					reading.bed_tiles[i] = tiles
			if tuning.sea_terrains.has(kind):
				reading.sea_tiles = minf(reading.sea_tiles, tiles)
				if tiles > 0.0:
					var weight: float = 1.0 / (tiles * tiles)
					pull += offset / tiles * weight
					pull_total += weight
			elif tuning.lagoon_terrains.has(kind):
				reading.lagoon_tiles = minf(reading.lagoon_tiles, tiles)
	if pull_total > 0.0:
		reading.sea_lean = pull / pull_total
	reading.green_share = float(green) / float(counted) if counted > 0 else 0.0
	return reading
