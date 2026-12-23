class_name InlandPieces
extends RefCounted
## la-que-no-salio (island-generation "Something left far inland"): on the journey's middle islands one
## set piece stands a good walk from the landing, open to whoever goes: three things, and one to take.
## - Where: one free cell of the built island with room round it, on dice of its own from the island's rows (`cell_for`), kept
##   among the island's taken cells (IslandLayout.taken_cells), so nothing worked out later lies on it.
## - Which: the pieces of InlandPiecesTuning shuffled by the run's seed and dealt one an island, so a run
##   never holds the same one twice while others are left. Ground with little room (a mangrove's) takes the
##   run's spare, the last one dealt, for a piece too wide for it.
## Every peer works both out alike and nothing is sent. The site, the choice and what a joiner hears are the
## set pieces' own (SetPieceSites.furnish, SetPieceSite). Run seed 0 stands none unless a test pins one.

const NO_CELL: Vector2i = Vector2i(-1, -1)
## Mixed into the dice: one for the cell, one for the deal.
const CELL_SALT: String = "tierra adentro"
const DEAL_SALT: String = "lo que dejaron"


## The piece of island `journey_index` of the run `run_seed`, or "" when it has none; `roomy`: whether a
## wide one fits there. A test's pin (SetPieceSites.pin) comes before the deal.
static func piece_id(run_seed: int, journey_index: int, roomy: bool = true) -> StringName:
	var tuning := InlandPiecesTuning.standard()
	if journey_index < tuning.islands.x or journey_index > tuning.islands.y or tuning.pieces.is_empty():
		return &""
	for id: StringName in tuning.pieces:
		if SetPieceSites.pinned_on(id):
			return id
	if run_seed == 0:
		return &""
	var order: Array[StringName] = dealt(run_seed)
	var id: StringName = order[(journey_index - tuning.islands.x) % order.size()]
	if not roomy and tuning.wide.has(id):
		id = order.back()
	return id if SetPieceSites.allows(id) else &""


## The pieces in the order the run `run_seed` deals them.
static func dealt(run_seed: int) -> Array[StringName]:
	var order: Array[StringName] = InlandPiecesTuning.standard().pieces.duplicate()
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, DEAL_SALT])
	for index: int in range(order.size() - 1, 0, -1):
		var other: int = dice.randi_range(0, index)
		var held: StringName = order[index]
		order[index] = order[other]
		order[other] = held
	return order


## Every peer: the piece that stands on `built`, as SetPieceSites stands the others: its id -> its cell.
static func standing(built: IslandLayout, run_seed: int, journey_index: int) -> Dictionary[StringName, Vector2i]:
	var out: Dictionary[StringName, Vector2i] = {}
	if built == null or built.inland_cell() == NO_CELL:
		return out
	var id: StringName = piece_id(run_seed, journey_index, has_room(built, built.inland_cell(), InlandPiecesTuning.standard().room))
	if not id.is_empty():
		out[id] = built.inland_cell()
	return out


## Whether the ground of `built` round `cell` is the tuning's all over `room` (cells from it).
static func has_room(built: IslandLayout, cell: Vector2i, room: Rect2i) -> bool:
	return _open(built, cell, {} as Dictionary[Vector2i, bool], room)


## The cell `built` keeps for its piece, or NO_CELL: on an island of the tuning's chains, open ground with
## open ground round it (`room`, or `small_room` where there is no such place), as far from the landing as
## the tuning asks and clear of everything that stands (`taken`). An island too small or too full for the
## walk asked takes the farthest cell that is clear.
static func cell_for(built: IslandLayout, rows: PackedStringArray, taken: Dictionary[Vector2i, bool]) -> Vector2i:
	var tuning := InlandPiecesTuning.standard()
	if not tuning.chain_ids.has(built.chain_id()) or built.solo_spawn.x < 0:
		return NO_CELL
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.solo_spawn)
	var farthest: int = 0
	for cell: Vector2i in walk:
		if tuning.ground.has(built.terrain.terrain_at(cell)):
			farthest = maxi(farthest, walk[cell])
	var least: int = clampi(roundi(farthest * tuning.walk_share.x), tuning.walk_tiles.x, tuning.walk_tiles.y)
	var most: int = clampi(roundi(farthest * tuning.walk_share.y), tuning.walk_tiles.x, tuning.walk_tiles.y)
	var shut: Dictionary[Vector2i, bool] = _shut(built, taken, tuning)
	for room: Rect2i in [tuning.room, tuning.small_room]:
		var fits: Array[Vector2i] = []
		for cell: Vector2i in walk:
			if walk[cell] <= most and _open(built, cell, shut, room):
				fits.append(cell)
		if fits.is_empty():
			continue
		fits.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return walk[a] > walk[b] or walk[a] == walk[b] and _reads_before(a, b))
		var far: Array[Vector2i] = fits.filter(func(cell: Vector2i) -> bool: return walk[cell] >= least)
		if far.is_empty():
			return fits[0]
		var dice := RandomNumberGenerator.new()
		dice.seed = hash(["\n".join(rows), CELL_SALT])
		return far[dice.randi_range(0, far.size() - 1)]
	return NO_CELL


# Every cell too near something that stands on the island.
static func _shut(built: IslandLayout, taken: Dictionary[Vector2i, bool], tuning: InlandPiecesTuning) -> Dictionary[Vector2i, bool]:
	var shut: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in taken:
		_shut_round(shut, cell, tuning.clear_tiles)
	for cell: Vector2i in built.hut_cells:
		_shut_round(shut, cell, tuning.clear_tiles)
	for cell: Vector2i in built.poi_cells.values() + built.route_starts.values():
		_shut_round(shut, cell, tuning.place_tiles)
	for id: StringName in tuning.kept_routes:
		if built.route_starts.has(id):
			_shut_round(shut, built.route_starts[id], tuning.kept_routes[id])
	for post: Dictionary in built.creature_posts:
		_shut_round(shut, post["cell"], tuning.post_tiles)
	return shut


static func _shut_round(shut: Dictionary[Vector2i, bool], cell: Vector2i, tiles: int) -> void:
	for y: int in range(-tiles, tiles + 1):
		for x: int in range(-tiles, tiles + 1):
			shut[cell + Vector2i(x, y)] = true


# Whether `cell` and the ground of `room` round it are the tuning's ground and none of it is `shut`.
static func _open(built: IslandLayout, cell: Vector2i, shut: Dictionary[Vector2i, bool], room: Rect2i) -> bool:
	var ground: Array[DataEnums.Terrain] = InlandPiecesTuning.standard().ground
	for y: int in range(room.position.y, room.end.y):
		for x: int in range(room.position.x, room.end.x):
			var at: Vector2i = cell + Vector2i(x, y)
			if shut.has(at) or not ground.has(built.terrain.terrain_at(at)):
				return false
	return true


static func _reads_before(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or a.y == b.y and a.x < b.x
