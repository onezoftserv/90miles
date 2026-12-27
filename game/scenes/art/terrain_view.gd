class_name TerrainView
extends Node2D
## The ground drawn from the grid (art-pass "Terrain tile layers", "Land edges", "Scrolling sea",
## "Shoreline overlay", "Tide pools and contact shade"; design.md D11-D15, K39, K46): the sea rect
## and the tile layers of its scene, filled cell by cell from TerrainArt, ShoreRule and SeaMask,
## the same on every peer for the same layout. It only reads its parent: `terrain` (a GridTerrain)
## and, when the parent has them, `layout` (whose id seeds the variants) and `built` (the grid's
## size, tide pools and palms). It checks them every frame and builds again when the grid changes.
## el-suelo-sin-tirones: what to draw is worked out by a TerrainPaint. The first one of an island is the
## one its preparation kept, or is made at once; a change of the same ground (the tide) is worked out on
## a worker thread while the old ground stays drawn, a fraction of a second, and only the tiles that
## changed are set. Drawing only: the ground the bodies walk on turned at once.
## la-tierra-viva: the edge of the sea runs over the ground at a turn (TideCreep): the keeper says what the
## next one takes, so the old ground is cut up to the turn; a rise nobody foresaw is held back while the
## edge runs over it.
## Its tile sets have no physics, navigation or occlusion layer, so it never blocks anything.

## How far the sea reaches past the grid on each side, in px, for a camera at the island's edge.
const SEA_MARGIN_PX: float = 640.0
## la-tierra-viva: how often the tide is asked what it takes next, and how long after a foreseen turn was
## due the old ground stays cut when none comes.
const ASK_EVERY_S: float = 0.1
const LOST_S: float = 1.0
## An island come to less than this long ago stands as its clock says: a tide that turned before is drawn turned.
const HERE_S: float = 1.0

## What is drawn now; its art key, size and masks are read through the fields below.
var paint: TerrainPaint = null
## The art key (the island hash of a generated island, else the layout id), the grid's columns and rows, and its two masks.
var layout_id: StringName:
	get:
		return paint.art_key if paint != null else &""
var grid_size: Vector2i:
	get:
		return paint.size if paint != null else Vector2i.ZERO
var depth_bytes: PackedByteArray:
	get:
		return paint.depth_bytes if paint != null else PackedByteArray()
## The sea mask's RG bytes the last build set, two per cell (SeaMask.soft_channels).
var sea_channels: PackedByteArray:
	get:
		return paint.sea_channels if paint != null else PackedByteArray()
## The shore mask's RG bytes the last build set, two per cell (SeaMask.shore_channels).
var shore_channels: PackedByteArray:
	get:
		return paint.shore_channels if paint != null else PackedByteArray()
var phase_bytes: PackedByteArray:
	get:
		return paint.phase_bytes if paint != null else PackedByteArray()
## How long the last build took, worked out and set, in microseconds (design.md T12).
var build_usec: int = 0
## How long the last build held the main thread, in microseconds.
var held_usec: int = 0

var _grid: GridTerrain
var _grid_cells: int = -1
var _grid_revision: int = -1
# The change being worked out on a worker thread, and its task.
var _next: TerrainPaint = null
var _task: int = -1
# la-tierra-viva: a change worked out and not drawn yet; seconds since the tide was last asked, and since a
# foreseen turn was due.
var _held: TerrainPaint = null
var _asked_s: float = 0.0
var _due_s: float = 0.0
# Seconds since this island's ground is drawn, and whether the change under way is drawn as it is at once.
var _here_s: float = 0.0
var _at_once: bool = false

@onready var _sea: Polygon2D = $Sea
## Its material fills the ground's keys (ground.gdshader); Dune and Plain share it, and Brush has one that
## fills them in the wind (la-tierra-viva).
@onready var _sand: TileMapLayer = $Sand
@onready var _brush: TileMapLayer = $Brush
@onready var _shore: TileMapLayer = $Shore
@onready var _decals: TileMapLayer = $Decals
## The tide's edge on its way.
@onready var creep: TideCreep = TideCreep.new([$Sand, $Dune, $Plain], [$Shore], _brush)


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	_follow()


func _process(delta: float) -> void:
	_here_s += delta
	_follow()
	_creep_on(delta)


# No thread outlives the view (a change under way is a fraction of a second's work).
func _exit_tree() -> void:
	settle()


## Whether a change of the ground is being worked out and the old one is still drawn.
func is_working() -> bool:
	return _task >= 0 or _held != null


## la-mar-llega-primero: whether the sea is drawn over what lies at `point` (px of the ground) now, on its way in or out
## or standing there. The ground that the rules read may have turned before.
func is_sea_over(point: Vector2) -> bool:
	return paint != null and (TerrainQuery.is_water(paint.grid.terrain_at(Vector2i((point / TideCreep.CELL).floor()))) or creep.has_covered(point) or creep.still_over(point))


## Waits for the change being worked out, if any, and draws it.
func settle() -> void:
	_take_work()
	if _held != null:
		_reveal()


func _take_work() -> void:
	if _task < 0:
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_held = _next
	_next = null


# Draws the change held; what the sea gave back comes out of it in its own time.
func _reveal() -> void:
	var done: TerrainPaint = _held
	_held = null
	if done.sunk.is_empty() and done.risen.is_empty() and not _at_once:
		# Not the sea's doing (a rotten plate that gave way): the edge under way goes on.
		_show(done)
		creep.forget(_shore, done.changed.get(&"Shore", []))
		creep.forget(_brush, done.changed.get(&"Brush", []))
		return
	creep.finish()
	_show(done)
	if is_inside_tree() and not _at_once:
		creep.begin(TideCreep.Way.UNCOVER, done.risen, done.grid, grid_size)


# la-tierra-viva: the edge of the sea, a step on. TideKeeper is asked by name: its class loads the session.
func _creep_on(delta: float) -> void:
	if _held != null:
		if creep.advance(delta):
			_reveal()
		return
	if creep.way != TideCreep.Way.COVER:
		creep.advance(delta)
	_asked_s += delta
	if _task >= 0 or _asked_s < ASK_EVERY_S:
		return
	_due_s += _asked_s
	_asked_s = 0.0
	var coming: Dictionary = _coming()
	if not coming.is_empty():
		_due_s = 0.0
		if creep.way != TideCreep.Way.COVER:
			creep.begin(TideCreep.Way.COVER, coming["cells"], paint.grid, grid_size)
		creep.set_level(1.0 - float(coming["in_s"]) / TideCreep.TURN_S)
	elif creep.way == TideCreep.Way.COVER:
		creep.set_level(1.0)
		if _due_s > LOST_S:
			creep.finish()


# What the sea takes next and when, within the edge's own time: {cells, in_s}, or empty. A keeper that is held
# (a filmed bot run) turns no tide, so the sea does not run up for one.
func _coming() -> Dictionary:
	var kept: Variant = get_parent().get(&"_session")
	if paint == null or not is_instance_valid(kept) or not kept is Node:
		return {}
	var keeper: Node = (kept as Node).get_node_or_null(^"Tide")
	return keeper.call(&"coming_flood", TideCreep.TURN_S) if keeper != null and keeper.can_process() and keeper.get(&"live") == _grid else {}


# Builds again when the parent's grid is another one, has grown or was rewritten (the tide); keeps the foam on its cells.
func _follow() -> void:
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		_take_work()
		var over: bool = creep.is_over(_held.sunk)
		var foreseen: bool = creep.way == TideCreep.Way.COVER and (creep.level >= TideCreep.NEARLY or not over)
		# Foreseen and there, or nothing for the edge to run over: at once. A joined copy whose clock is behind
		# hears of the turn with the edge half way: it runs on from where it is, and so does one the clock put back.
		if _at_once or foreseen or _held.sunk.is_empty() or _held.sunk_deep:
			_reveal()
		elif creep.way != TideCreep.Way.COVER:
			creep.begin(TideCreep.Way.COVER, _held.sunk, paint.grid, grid_size, creep.level if over else 0.0)
	var source: Node = get_parent()
	var grid := (source.get(&"terrain") if source != null else null) as GridTerrain
	if _task < 0 and grid != null and (grid != _grid or grid.cells.size() != _grid_cells or grid.revision != _grid_revision):
		if _held != null:
			_reveal()
		_build(source, grid)
	(_shore.material as ShaderMaterial).set_shader_parameter(&"origin", _shore.global_position)
	for layer: TileMapLayer in [_sand, _brush]:
		(layer.material as ShaderMaterial).set_shader_parameter(&"origin", layer.global_position)


func _build(source: Node, grid: GridTerrain) -> void:
	var started: int = Time.get_ticks_usec()
	if grid != _grid:
		_here_s = 0.0
	_at_once = _here_s < HERE_S
	_grid = grid
	_grid_cells = grid.cells.size()
	_grid_revision = grid.revision
	var layout := source.get(&"layout") as IslandLayoutData
	var built := source.get(&"built") as IslandLayout
	var next := TerrainPaint.of(grid, layout, built, StringName(String(source.name).to_snake_case()), paint)
	if next.after_id != 0:
		# High priority: the next island may be generating on the pool's few low-priority threads.
		_next = next
		_task = WorkerThreadPool.add_task(next.work, true, "terrain %s" % next.art_key)
		held_usec = Time.get_ticks_usec() - started
		return
	held_usec = 0
	var kept: TerrainPaint = TerrainPaint.kept_for(next)
	if kept == null:
		next.work()
		TerrainPaint.keep(next)
		kept = next
	_show(kept, started)


# Draws `next`: only the tiles that changed when it follows what is drawn, all of them otherwise.
func _show(next: TerrainPaint, started: int = Time.get_ticks_usec()) -> void:
	var whole: bool = paint == null or next.after_id != paint.get_instance_id()
	for layer: StringName in next.tiles:
		_set_tiles(get_node(NodePath(layer)) as TileMapLayer, next.tiles[layer], next.changed[layer], whole)
	var sea_same: bool = not whole and next.sea_channels == paint.sea_channels and next.shore_channels == paint.shore_channels
	var phases_same: bool = not whole and next.phase_bytes == paint.phase_bytes
	paint = next
	if not sea_same:
		_build_sea()
	if not phases_same:
		var phases: Image = SeaMask.to_image(phase_bytes, grid_size, ShoreRule.FRAMES - 1)
		(_shore.material as ShaderMaterial).set_shader_parameter(&"phase_mask", ImageTexture.create_from_image(phases))
	held_usec += Time.get_ticks_usec() - started
	build_usec = maxi(next.work_usec + held_usec, 1)


static func _set_tiles(layer: TileMapLayer, tiles: Dictionary, changed: Array, whole: bool) -> void:
	if whole:
		layer.clear()
	var cells: Array = tiles.keys() if whole else changed
	for cell: Vector2i in cells:
		var tile: Vector3i = tiles.get(cell, Vector3i(-1, -1, -1))
		if tile.x < 0:
			layer.erase_cell(cell)
		else:
			layer.set_cell(cell, tile.x, Vector2i(tile.y, tile.z))


# The sea rect over the grid and its margin, and its material's textures: the water and ramps
# from ArtTuning, and the depth mask with shallowness and brackishness in two channels, so linear
# filtering between brackish and deep never passes through shallows, softened (art-coast-pass D6).
func _build_sea() -> void:
	var tile: float = float(IslandLayout.TILE)
	var area := Rect2(Vector2.ZERO, Vector2(grid_size) * tile).grow(SEA_MARGIN_PX)
	_sea.polygon = PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)])
	setup_sea(_sea.material as ShaderMaterial, depth_bytes, grid_size, tile, sea_channels, shore_channels)


## Sets the sea shader's parameters on `material` for a grid of `cells` columns and rows of
## `cell_px` each, with `depth_bytes` as its depth steps: the one setup both the island's sea and the
## crossing's (CrossingSea) use, so they cannot drift apart. The mask is SeaMask.soft_channels'
## softened one and the shader warps where it samples it by SeaMask's numbers (art-coast-pass D6).
## Returns the mask's bytes; a caller that has them passes them as `known`, and SeaMask.shore_channels'
## as `known_shore`: with none, the sea has no land in it (la-isla-de-nuevo).
static func setup_sea(material: ShaderMaterial, depth: PackedByteArray, cells: Vector2i, cell_px: float, known: PackedByteArray = PackedByteArray(), known_shore: PackedByteArray = PackedByteArray()) -> PackedByteArray:
	var art: TerrainArtData = TerrainArt.data()
	var deep: int = art.depth_steps[DataEnums.Terrain.DEEP]
	var brackish: int = art.depth_steps[DataEnums.Terrain.BRACKISH]
	var channels: PackedByteArray = known if not known.is_empty() else SeaMask.soft_channels(depth, cells, cell_px)
	var mask := Image.create_from_data(cells.x, cells.y, false, Image.FORMAT_RG8, channels)
	var shore: PackedByteArray = known_shore if not known_shore.is_empty() else SeaMask.shore_channels(depth, cells)
	var away := Image.create_from_data(cells.x, cells.y, false, Image.FORMAT_RG8, shore)
	var tuning := load(ArtTuning.STANDARD_PATH) as ArtTuning
	material.set_shader_parameter(&"water", tuning.sea_water)
	material.set_shader_parameter(&"ramps", tuning.sea_ramps)
	material.set_shader_parameter(&"depth_mask", ImageTexture.create_from_image(mask))
	material.set_shader_parameter(&"shore_mask", ImageTexture.create_from_image(away))
	material.set_shader_parameter(&"shore_reach", SeaMask.SHORE_REACH)
	material.set_shader_parameter(&"grid_cells", Vector2(cells))
	material.set_shader_parameter(&"cell_px", cell_px)
	material.set_shader_parameter(&"deep_row", deep)
	material.set_shader_parameter(&"shallows_row", art.depth_steps[DataEnums.Terrain.SHALLOWS])
	material.set_shader_parameter(&"brackish_row", brackish)
	material.set_shader_parameter(&"warp_px", SeaMask.WARP_PX)
	material.set_shader_parameter(&"warp_period_px", SeaMask.WARP_PERIOD_PX)
	return channels
