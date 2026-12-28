class_name TideCreep
extends RefCounted
## la-tierra-viva (art-pass "The tide creeps"): how TerrainView draws a turn of the tide: the edge of the sea
## runs over the ground in a line of foam instead of jumping a tile. Drawing only: the ground the bodies
## walk on turns in one moment, as it always did, and nothing here is read by a rule.
## - COVER, the sea comes in: the old ground stays drawn and is cut from the sea's side to the land's. The
##   keeper says what the next turn takes, so the line arrives with the turn; a rise nobody could foresee (a
##   hurricane's surge) runs in the moments after it.
## - UNCOVER, the sea goes out: the new ground is drawn already and is let show from the land's side to the
##   sea's; what came out is wet, and dries in steps (DRY).
## The foam's tiles round it wait till the line has passed. A bush goes under, or comes out, as the line
## crosses the middle of its own cell; the brush of a cell that keeps its ground is never touched, so what
## hides a body is always drawn over it.

enum Way { NONE, COVER, UNCOVER, DRY }

const SHADER: Shader = preload("res://scenes/art/tide_creep.gdshader")
## Seconds the edge takes over a turn that was foreseen or has just come, and over one nobody foresaw.
const TURN_S: float = 6.0
const LATE_S: float = 3.0
## Seconds what came out stays wet, and the steps it dries in.
const DRY_S: float = 32.0
const WETS: int = 4
const CELL: float = 16.0
## How far into the cells that stay the edge goes, in cells: the shore their tiles draw is inside them.
const INTO: float = 0.25
## A foreseen edge this far in has arrived when its turn does; short of it, it runs on.
const NEARLY: float = 0.9
## How far round its own point a small thing lies, to its foot. hasta-el-borde: the ground under it is read there.
const LIES_PX: float = 5.0
const LIES_ON: Array[Vector2] = [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
## The foam's own tiles are away while the edge is farther in than this.
const FOAM_AWAY: float = 0.25
const STEPS_8: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]

var way: Way = Way.NONE
## The share of the cells the sea has: 0 none, 1 all.
var level: float = 0.0
var cells: Array[Vector2i] = []

var _land: Array[TileMapLayer] = []
var _late: Array[TileMapLayer] = []
var _material: ShaderMaterial = ShaderMaterial.new()
# What each land layer is drawn with when no tide turns (ground.gdshader).
var _own: Dictionary[TileMapLayer, Material] = {}
var _clock_s: float = 0.0
## The most cells the edge runs over from the sea, plus one.
var _top: float = 2.0
var _cut: float = -1.0
# The tiles taken off each late layer: cell -> (source, atlas x, atlas y).
var _waiting: Array[Dictionary] = []
var _brush: TileMapLayer = null
# The brush of the cells: cell -> (source, atlas x, atlas y), how far each cell is from the sea, and the
# cells whose brush is under water now.
var _bushes: Dictionary[Vector2i, Vector3i] = {}
var _steps: Dictionary[Vector2i, int] = {}
var _drowned: Dictionary[Vector2i, bool] = {}
# hasta-el-borde: the heights as the shader has them, a byte a cell, and the ground's size.
var _heights: PackedByteArray = PackedByteArray()
var _size: Vector2i = Vector2i.ZERO


## `land`: the layers that are cut. `late`: those whose tiles wait (the foam). `brush`: the bushes.
func _init(land: Array[TileMapLayer] = [], late: Array[TileMapLayer] = [], brush: TileMapLayer = null) -> void:
	_land = land
	_late = late
	_brush = brush
	_material.shader = SHADER


## Whether the edge under way is over just these cells.
func is_over(those: Array[Vector2i]) -> bool:
	return way != Way.NONE and those.size() == cells.size() and those.all(func(cell: Vector2i) -> bool: return _steps.has(cell))


## Starts over `changed`, the cells of `ground` (as it is with them dry) the sea takes or gives back; a COVER from
## the level `from`.
func begin(next: Way, changed: Array[Vector2i], ground: GridTerrain, size: Vector2i, from: float = 0.0) -> void:
	finish()
	if changed.is_empty():
		return
	way = next
	cells = changed
	_clock_s = 0.0
	level = from if next == Way.COVER else 1.0
	_steps = from_the_sea(changed, ground)
	_top = 1.0
	for cell: Vector2i in _steps:
		_top = maxf(_top, float(_steps[cell]) + 1.0)
		if _brush != null and _brush.get_cell_source_id(cell) >= 0:
			_bushes[cell] = _tile_of(_brush, cell)
	var ground_heights: Image = heights(_steps, ground, size, _top)
	_heights = ground_heights.get_data()
	_size = size
	_material.set_shader_parameter(&"heights", ImageTexture.create_from_image(ground_heights))
	_material.set_shader_parameter(&"per_px", 1.0 / (_top * CELL))
	_material.set_shader_parameter(&"wet", 0 if next == Way.COVER else WETS)
	for layer: TileMapLayer in _land:
		var filled := layer.material as ShaderMaterial
		_own[layer] = filled
		if filled != null:
			for picture: StringName in [&"fill_keys", &"fills"]:
				_material.set_shader_parameter(picture, filled.get_shader_parameter(picture))
		layer.material = _material
		_material.set_shader_parameter(&"origin", layer.global_position)
	_cut = -1.0
	_write()


## `delta` seconds on; true once the edge has run its way (a COVER stays at 1 until `finish`).
func advance(delta: float) -> bool:
	if way == Way.NONE:
		return true
	_clock_s += delta
	match way:
		Way.COVER:
			set_level(level + delta / LATE_S)
			return level >= 1.0
		Way.UNCOVER:
			set_level(1.0 - _clock_s / TURN_S)
			if level <= 0.0:
				way = Way.DRY
				_clock_s = 0.0
				_material.set_shader_parameter(&"cut", 0.0)
		Way.DRY:
			var left: int = WETS - floori(_clock_s / DRY_S * float(WETS))
			_material.set_shader_parameter(&"wet", maxi(left, 0))
			if left <= 0:
				finish()
				return true
	return false


## `cells` of `layer` have been drawn anew while the edge runs: what was put by of them is old.
func forget(layer: TileMapLayer, drawn: Array) -> void:
	var index: int = _late.find(layer)
	for cell: Vector2i in drawn:
		if index >= 0 and index < _waiting.size():
			_waiting[index].erase(cell)
		if layer == _brush:
			_bushes.erase(cell)


## Where the edge stands now, 0 to 1, for a turn the clock foresees.
func set_level(to: float) -> void:
	level = clampf(to, 0.0, 1.0)
	_write()


## Everything as its tiles are.
func finish() -> void:
	if way == Way.NONE:
		return
	_put_late()
	_drown(0.0)
	_bushes = {}
	_steps = {}
	for layer: TileMapLayer in _land:
		if is_instance_valid(layer):
			layer.material = _own.get(layer)
	way = Way.NONE
	level = 0.0
	cells = []


## lo-que-el-ciclon-se-lleva: whether the sea that is going out is still drawn over `point` (px, as the layers have
## them), for what lies there and comes out with it.
func still_over(point: Vector2) -> bool:
	return way == Way.UNCOVER and _has(point) and height_at(point) < _cut


## la-mar-llega-primero: whether the edge of the sea that comes in has passed what lies at `point`, which goes under then.
## hasta-el-borde: wherever in its cell that is, once none of the ground under it that this turn takes is drawn dry. What
## stays dry beside it is not waited for: the edge only gets to it at its very end, and the host takes the thing soon after.
func has_covered(point: Vector2) -> bool:
	if way != Way.COVER or not _has(point):
		return false
	for way_out: Vector2 in LIES_ON:
		var there: Vector2 = point + way_out * LIES_PX
		if _has(there) and height_at(there) >= _cut:
			return false
	return true


# Whether `point` is on the cells of this turn: what lies on the ground that stays is not the sea's.
func _has(point: Vector2) -> bool:
	return _steps.has(Vector2i((point / CELL).floor()))


## hasta-el-borde: the height of the ground at `point` as tide_creep.gdshader has it (height_at): between the middles of
## the cells it goes evenly from one to the other, and the edge is bent a little. What is under `cut` is the sea.
func height_at(point: Vector2) -> float:
	var px: Vector2 = point.floor() + Vector2(0.5, 0.5)
	var bend := Vector2(sin(px.y * 0.21) + sin(px.y * 0.083 + 1.7), sin(px.x * 0.19) + sin(px.x * 0.071 + 0.6))
	var at: Vector2 = (px + (bend * 1.5 + Vector2(0.5, 0.5)).floor()) / CELL - Vector2(0.5, 0.5)
	var first := Vector2i(at.floor())
	var share: Vector2 = at - at.floor()
	var above: float = lerpf(_height_of(first), _height_of(first + Vector2i(1, 0)), share.x)
	return lerpf(above, lerpf(_height_of(first + Vector2i(0, 1)), _height_of(first + Vector2i(1, 1)), share.x), share.y)


func _height_of(cell: Vector2i) -> float:
	var inside: Vector2i = cell.clamp(Vector2i.ZERO, _size - Vector2i.ONE)
	return float(_heights[inside.y * _size.x + inside.x]) / 255.0


# How far in from the sea the edge stands, in whole pixels, and whether that is past the middle of `cell`.
func _pixels() -> float:
	return floorf(level * (_top - 1.0 + INTO) * CELL)


func _is_past(cell: Vector2i, pixels: float) -> bool:
	return pixels >= (float(_steps[cell]) - 0.5) * CELL


## How many cells each of `changed` is from the water of `ground` beside them, 1 at its edge.
static func from_the_sea(changed: Array[Vector2i], ground: GridTerrain) -> Dictionary[Vector2i, int]:
	var inside: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in changed:
		inside[cell] = true
	var found: Dictionary[Vector2i, int] = {}
	var queue: Array[Vector2i] = []
	for cell: Vector2i in changed:
		for step: Vector2i in STEPS_8:
			if not inside.has(cell + step) and TerrainQuery.is_water(ground.terrain_at(cell + step)):
				found[cell] = 1
				queue.append(cell)
				break
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in STEPS_8:
			var next: Vector2i = cell + step
			if inside.has(next) and not found.has(next):
				found[next] = found[cell] + 1
				queue.append(next)
	for cell: Vector2i in changed:
		if not found.has(cell):
			found[cell] = 1
	return found


## A texel a cell: the sea beside the cells 0, each cell its own step of `top`, everything else 1.
static func heights(steps: Dictionary[Vector2i, int], ground: GridTerrain, size: Vector2i, top: float) -> Image:
	var bytes := PackedByteArray()
	bytes.resize(size.x * size.y)
	bytes.fill(255)
	for cell: Vector2i in steps:
		for step: Vector2i in STEPS_8:
			var beside: Vector2i = cell + step
			if Rect2i(Vector2i.ZERO, size).has_point(beside) and not steps.has(beside) and TerrainQuery.is_water(ground.terrain_at(beside)):
				bytes[beside.y * size.x + beside.x] = 0
	for cell: Vector2i in steps:
		if Rect2i(Vector2i.ZERO, size).has_point(cell):
			bytes[cell.y * size.x + cell.x] = roundi(float(steps[cell]) / top * 255.0)
	return Image.create_from_data(size.x, size.y, false, Image.FORMAT_R8, bytes)


# The edge moves a whole pixel at a time.
func _write() -> void:
	if level <= FOAM_AWAY:
		_put_late()
	elif _waiting.is_empty():
		_take_late()
	var pixels: float = _pixels()
	_drown(pixels)
	var cut: float = (0.5 + pixels / CELL) / _top
	if cut != _cut:
		_cut = cut
		_material.set_shader_parameter(&"cut", cut)


func _take_late() -> void:
	var near: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in cells:
		near[cell] = true
		for step: Vector2i in STEPS_8:
			near[cell + step] = true
	_waiting.clear()
	for layer: TileMapLayer in _late:
		var taken: Dictionary[Vector2i, Vector3i] = {}
		for cell: Vector2i in near:
			if layer.get_cell_source_id(cell) >= 0:
				taken[cell] = _tile_of(layer, cell)
				layer.erase_cell(cell)
		_waiting.append(taken)


# Only where nothing has been set since.
func _put_late() -> void:
	for index: int in _waiting.size():
		var layer: TileMapLayer = _late[index]
		if not is_instance_valid(layer):
			continue
		for cell: Vector2i in _waiting[index]:
			if layer.get_cell_source_id(cell) < 0:
				var tile: Vector3i = _waiting[index][cell]
				layer.set_cell(cell, tile.x, Vector2i(tile.y, tile.z))
	_waiting.clear()


# The bushes the line, `pixels` in from the sea, has gone over the middle of are away; the others stand.
# Only where nothing has been set since.
func _drown(pixels: float) -> void:
	if not is_instance_valid(_brush):
		return
	for cell: Vector2i in _bushes:
		var under: bool = _is_past(cell, pixels)
		if under == _drowned.has(cell):
			continue
		if under:
			_drowned[cell] = true
			_brush.erase_cell(cell)
			continue
		_drowned.erase(cell)
		if _brush.get_cell_source_id(cell) < 0:
			var tile: Vector3i = _bushes[cell]
			_brush.set_cell(cell, tile.x, Vector2i(tile.y, tile.z))


static func _tile_of(layer: TileMapLayer, cell: Vector2i) -> Vector3i:
	var atlas: Vector2i = layer.get_cell_atlas_coords(cell)
	return Vector3i(layer.get_cell_source_id(cell), atlas.x, atlas.y)
