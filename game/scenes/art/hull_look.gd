class_name HullLook
extends Node2D
## el-casco-por-dentro (art-pass "The ship drawn"): the look of a ship whose plan the island
## stamped (HullPlanData), in `art_view`: a shelter of `shelter_art.tres`, so its origin is the camp's
## back edge, `hull_offset` from the plan's first cell. Drawing only: it reads the ground and the deck
## keeper and writes neither.
## - The floor lies flat, over the ground's layers and under everything that stands: the plates and
##   planks (`floor_sheet`), a strip of shade under each wall, and over them each rotten plate as the
##   ground has it now: whole, bent and shaking under a weight, or a hole.
## - The walls (`wall_sheet`, `lip` pixels of margin over the plan's first row) are drawn in one strip a
##   plan row, sorted by that row's back edge: a wall covers the feet of whoever stands behind it and
##   is covered by whoever stands in front, and what hangs on it (a sign on its cell) is drawn over it.
## - The drowned engine (`sunk_sheet`) shows through the water at the plan's spot `motor`, with the outboard
##   chained on it until the party's dives raise it (la-sala-de-maquinas).
## - Whatever else the scene holds (the camp's tarp, the deckhouse) sorts by its own position, and what is
##   tall of it goes see-through round whoever stands behind it (a-la-medida).

const TILE: int = IslandLayout.TILE
## The rotten plates' frames in `plate_sheet`: how many whole ones, then the loaded one and the hole.
const WHOLE_FRAMES: int = 2
const LOADED_FRAME: int = 2
const HOLE_FRAME: int = 3
## A loaded plate shakes this many pixels, this many times a second.
const SHAKE_PX: float = 1.0
const SHAKE_HZ: float = 14.0
## The plan's spot of what `sunk_sheet` draws.
const SUNK_SPOT: StringName = &"motor"

@export var plan: HullPlanData = null
## The plan's first cell from this node, in pixels.
@export var hull_offset: Vector2 = Vector2.ZERO
@export var floor_sheet: Texture2D = null
@export var wall_sheet: Texture2D = null
## The wall sheet's rows over the plan's first cell: how far a wall stands over the row behind it.
@export var lip: int = 5
## 16x16 frames: WHOLE_FRAMES whole rotten plates, one bent under a weight, one gone.
@export var plate_sheet: Texture2D = null
## la-sala-de-maquinas: the engine at the bottom of the engine room in two frames, with its prize on it and
## without, and the water's colour over it.
@export var sunk_sheet: Texture2D = null
@export var sunk_tint: Color = Color(0.62, 0.75, 0.9, 0.7)
## The shade a wall casts on the ground south of it.
@export var shade: Color = Color(0.13, 0.125, 0.2, 0.4)
@export var shade_px: float = 4.0

## The island's deck keeper, handed over by the island as it furnishes the session; null before (and
## in a capture with no session), when no plate is loaded.
var deck: DeckKeeper = null
## la-sala-de-maquinas: the island's keeper of the engine room's dives, handed over the same way; null
## before, when what it raises still lies there.
var dive: HoleDive = null
## The frame of `sunk_sheet` shown, for tests; -1 with no engine.
var sunk_frame: int = -1
## The strips by plan row, for tests.
var strips: Dictionary[int, Node2D] = {}
## What each rotten plate shows, by plan cell (a frame of `plate_sheet`), for tests.
var plates: Dictionary[Vector2i, int] = {}

var _floor: Node2D = null
var _shaking: bool = false
var _clock_s: float = 0.0


func _init() -> void:
	add_to_group(&"art_view")
	y_sort_enabled = true


func _ready() -> void:
	_floor = Node2D.new()
	_floor.name = "Floor"
	_floor.z_index = DecorView.FLAT_Z
	_floor.draw.connect(_draw_floor)
	add_child(_floor)
	move_child(_floor, 0)
	_stand_walls()
	for child: Node in get_children():
		SeeThrough.over(child as Sprite2D)
	step(0.0)


func _process(delta: float) -> void:
	step(delta)


## Every plate as the ground and the keeper have it now; the floor is drawn again only when one changed.
func step(delta: float) -> void:
	if plan == null or _floor == null:
		return
	_clock_s += delta
	var now: Dictionary[Vector2i, int] = {}
	var source: Node = get_parent()
	var ground := (source.get(&"terrain") if source != null else null) as GridTerrain
	if ground != null:
		var origin: Vector2i = origin_cell()
		var broken: Dictionary[Vector2i, bool] = {}
		var loaded: Dictionary[Vector2i, bool] = {}
		if is_instance_valid(deck):
			broken = deck.broken
			loaded = deck.loaded
		for y: int in plan.rows.size():
			for x: int in plan.rows[y].length():
				var glyph: String = plan.rows[y][x]
				if glyph != HullPlanData.ROTTEN and glyph != HullPlanData.MAYBE_ROTTEN:
					continue
				var cell: Vector2i = origin + Vector2i(x, y)
				if broken.has(cell):
					now[Vector2i(x, y)] = HOLE_FRAME
				elif ground.terrain_at(cell) == DataEnums.Terrain.ROTTEN_DECK:
					now[Vector2i(x, y)] = LOADED_FRAME if loaded.has(cell) else posmod(x * 3 + y, WHOLE_FRAMES)
	var shaking: bool = now.values().has(LOADED_FRAME)
	var sunk: int = -1
	if sunk_sheet != null and plan.spot(SUNK_SPOT) != HullPlanData.NO_CELL:
		sunk = 1 if is_instance_valid(dive) and dive.raised else 0
	if now != plates or shaking or _shaking or sunk != sunk_frame:
		plates = now
		sunk_frame = sunk
		_floor.queue_redraw()
	_shaking = shaking


## The island cell under the plan's first cell.
func origin_cell() -> Vector2i:
	return Vector2i(((position + hull_offset) / TILE).round())


func _draw_floor() -> void:
	if floor_sheet != null:
		_floor.draw_texture(floor_sheet, hull_offset)
	if sunk_frame >= 0:
		var frame_size := Vector2(sunk_sheet.get_width() / 2.0, sunk_sheet.get_height())
		var middle: Vector2 = hull_offset + (Vector2(plan.spot(SUNK_SPOT)) + Vector2(0.5, 0.5)) * TILE
		_floor.draw_texture_rect_region(sunk_sheet, Rect2((middle - frame_size / 2.0).round(), frame_size), Rect2(Vector2(sunk_frame * frame_size.x, 0), frame_size), sunk_tint)
	for cell: Vector2i in plates:
		var frame: int = plates[cell]
		var at: Vector2 = hull_offset + Vector2(cell * TILE)
		if frame == LOADED_FRAME:
			at.x += SHAKE_PX if fposmod(_clock_s * SHAKE_HZ, 2.0) < 1.0 else 0.0
		_floor.draw_texture_rect_region(plate_sheet, Rect2(at, Vector2(TILE, TILE)), Rect2(frame * TILE, 0, TILE, TILE))
	for y: int in range(1, plan.rows.size()):
		for x: int in plan.rows[y].length():
			var here: String = plan.rows[y][x]
			if plan.rows[y - 1][x] == HullPlanData.WALL and here != HullPlanData.WALL and here != HullPlanData.OUTSIDE and here != HullPlanData.FLOODED:
				_floor.draw_rect(Rect2(hull_offset + Vector2(x * TILE, y * TILE), Vector2(TILE, shade_px)), shade)


# One node a plan row that has a wall, sorted by the row's back edge.
func _stand_walls() -> void:
	if plan == null or wall_sheet == null:
		return
	for y: int in plan.rows.size():
		if not plan.rows[y].contains(HullPlanData.WALL):
			continue
		var strip := Node2D.new()
		strip.name = "Wall%d" % y
		strip.position = hull_offset + Vector2(0, y * TILE)
		strip.draw.connect(_draw_strip.bind(strip, y))
		add_child(strip)
		strips[y] = strip


# The row's walls, each with its lip over the row behind it (nothing where the row has no wall, so what
# hangs on the wall behind shows whole).
func _draw_strip(strip: Node2D, y: int) -> void:
	for x: int in plan.rows[y].length():
		if plan.rows[y][x] == HullPlanData.WALL:
			strip.draw_texture_rect_region(wall_sheet, Rect2(x * TILE, -lip, TILE, TILE + lip), Rect2(x * TILE, y * TILE, TILE, TILE + lip))
