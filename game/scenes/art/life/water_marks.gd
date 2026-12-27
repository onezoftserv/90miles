class_name WaterMarks
extends LifePart
## la-tierra-viva: what the water does round what stands in it: a ring that opens at the foot of a pile, a
## moored hull or a drowned tree while the ground under it is water (the tide may leave it dry), a bubble
## that comes up through the mangrove's black water, and the light that slides over a still pool (the
## `Glints` child, over the flat scenery; none with "Reducir destellos"). Each foot, cell and pool has its
## own time. A foot is data: DecorLook.water_feet and glints, and a dock's own piles, on whichever side it runs out
## (Pier.pile_feet).

const RING: Vector2i = Vector2i(14, 5)
const RING_FRAMES: int = 3
const RING_ALPHA: float = 0.75
const BUBBLE: Vector2i = Vector2i(5, 3)
const BUBBLE_FRAMES: int = 3
const BUBBLE_STEP_S: float = 0.18
const WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.DEEP, DataEnums.Terrain.BRACKISH, DataEnums.Terrain.REEF_FLAT]
## Where a tree or a root meets the ground, from its cell's corner.
const PLANT_FOOT: Vector2 = Vector2(8.0, 12.0)
const POOL_MIDDLE: Vector2 = Vector2(6.0, 7.0)
## Pier.GROUP and Pier.pile_feet, by name, as RouteSightingLook has them: a dock knows the island's scenes.
const DOCKS: StringName = &"piers"
const PILE_FEET: StringName = &"pile_feet"

## Each foot: (x, y, row of the ring), and whether it stands in black water.
var feet: PackedVector3Array = PackedVector3Array()
var in_black: Array[bool] = []
var bubbles: PackedVector2Array = PackedVector2Array()
var pools: PackedVector2Array = PackedVector2Array()

var _clock_s: float = 0.0
# How many of `feet` are not a dock's, and how many docks were up when theirs were added.
var _own_feet: int = 0
var _docks_seen: int = 0
var _drawn_step: String = ""
var _glints_step: String = ""
var _rings: PackedVector3Array = PackedVector3Array()
var _ring_dark: Array[bool] = []
var _open: PackedVector3Array = PackedVector3Array()
var _lights: PackedVector2Array = PackedVector2Array()

@onready var _glints: Node2D = $Glints


func _ready() -> void:
	_glints.draw.connect(_draw_glints)


func lay(ground: LifeGround) -> void:
	feet.clear()
	in_black.clear()
	bubbles.clear()
	pools.clear()
	_own_feet = 0
	_docks_seen = 0
	if ground == null:
		return
	var looks: DecorArtData = DecorArtData.standard()
	var black: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in ground.black_water:
		black[cell] = true
	for entry: Dictionary in ground.decor:
		var cell: Vector2i = entry["cell"]
		var look: DecorLook = looks.look_for(entry["decor_id"], DataEnums.Terrain.SHALLOWS) if looks != null else null
		if look == null or look.texture == null:
			continue
		var corner: Vector2 = look.corner_on(cell)
		for foot: Vector3 in look.water_feet:
			feet.append(Vector3(corner.x + foot.x, corner.y + foot.y, foot.z))
			in_black.append(false)
		for glint: Vector2 in look.glints:
			pools.append(corner + glint)
	for cells: Array[Vector2i] in [ground.trees, ground.roots]:
		for cell: Vector2i in cells:
			var at: Vector2 = Vector2(cell) * LifeGround.TILE + PLANT_FOOT
			feet.append(Vector3(at.x, at.y, 1.0))
			in_black.append(black.has(cell))
	for cell: Vector2i in ground.tide_pools:
		pools.append(Vector2(cell) * LifeGround.TILE + POOL_MIDDLE)
	for cell: Vector2i in ground.scatter(ground.black_water, tuning.bubble_block_tiles, tuning.bubble_share, 0xB0B0):
		bubbles.append(LifeGround.centre(cell) + Vector2(float(posmod(cell.x * 7 + cell.y * 3, 9) - 4), float(posmod(cell.x * 5 + cell.y * 11, 7) - 3)))
	_own_feet = feet.size()


# The docks of this island stand once its decor is up: their piles are read when their number changes.
func _find_piles() -> void:
	var docks: Array[Node] = get_tree().get_nodes_in_group(DOCKS) if is_inside_tree() else [] as Array[Node]
	if docks.size() == _docks_seen:
		return
	_docks_seen = docks.size()
	feet.resize(_own_feet)
	in_black.resize(_own_feet)
	var island: Node = _island()
	for dock: Node in docks:
		if island == null or not island.is_ancestor_of(dock):
			continue
		for foot: Vector2 in dock.call(PILE_FEET) as PackedVector2Array:
			var at: Vector2 = to_local(foot).round()
			feet.append(Vector3(at.x, at.y, 0.0))
			in_black.append(false)


# The nearest node over this one that has an island built (its decor hangs from the same one).
func _island() -> Node:
	var node: Node = get_parent()
	while node != null and node.get(&"built") == null:
		node = node.get_parent()
	return node


func pace() -> float:
	return 8.0


func advance(delta: float, seen: LifeSeen) -> bool:
	_clock_s += delta
	_find_piles()
	_rings.clear()
	_ring_dark.clear()
	for index: int in feet.size():
		var foot: Vector3 = feet[index]
		var at := Vector2(foot.x, foot.y)
		if not seen.near_view(at):
			continue
		var frame: int = floori(fposmod(_clock_s + _own_s(at, tuning.ring_every_s), tuning.ring_every_s) / tuning.ring_step_s)
		if frame < RING_FRAMES and (in_black[index] or is_wet(seen.ground, at)):
			_rings.append(Vector3(at.x, at.y, float(frame) + 10.0 * foot.z))
			_ring_dark.append(in_black[index])
	_open.clear()
	for at: Vector2 in bubbles:
		if seen.near_view(at):
			var every: float = tuning.bubble_every_s.x + _own_s(at, tuning.bubble_every_s.y - tuning.bubble_every_s.x)
			var frame: int = floori(fposmod(_clock_s + _own_s(at, every), every) / BUBBLE_STEP_S)
			if frame < BUBBLE_FRAMES:
				_open.append(Vector3(at.x, at.y, float(frame)))
	_lights.clear()
	if not seen.still and not seen.rough and seen.phase != DataEnums.DayPhase.NIGHT:
		for at: Vector2 in pools:
			var every: float = tuning.glint_every_s.x + _own_s(at, tuning.glint_every_s.y - tuning.glint_every_s.x)
			var into_s: float = fposmod(_clock_s + _own_s(at, every), every)
			if into_s < tuning.glint_s and seen.near_view(at):
				_lights.append(at + Vector2(floorf(into_s / tuning.glint_s * tuning.glint_px), 0.0))
	var lights: String = str(_lights)
	if lights != _glints_step:
		_glints_step = lights
		_glints.queue_redraw()
	var step: String = "%s%s" % [_rings, _open]
	if step == _drawn_step:
		return false
	_drawn_step = step
	return true


## Whether the ground at `at` (the island's pixels) is water now.
static func is_wet(ground: GridTerrain, at: Vector2) -> bool:
	return ground != null and WATER.has(ground.terrain_at(Vector2i((at / LifeGround.TILE).floor())))


# What stands at `at` has its own time, up to `most` seconds.
static func _own_s(at: Vector2, most: float) -> float:
	return float(posmod(TerrainArt.mix32(int(at.x) * 73856093 ^ int(at.y) * 19349663), 997)) / 997.0 * most


func _draw() -> void:
	var size := Vector2(RING)
	for index: int in _rings.size():
		var ring: Vector3 = _rings[index]
		var tint: Color = tuning.black_ring_tint if _ring_dark[index] else Color.WHITE
		var frame := Vector2(fmod(ring.z, 10.0), floorf(ring.z / 10.0))
		draw_texture_rect_region(tuning.ring_art, Rect2((Vector2(ring.x, ring.y) - Vector2(7.0, 2.0)).floor(), size), Rect2(frame * size, size), Color(tint, faded(RING_ALPHA)))
	for bubble: Vector3 in _open:
		draw_texture_rect_region(tuning.bubble_art, Rect2(bubble.x - 2.0, bubble.y - 1.0, float(BUBBLE.x), float(BUBBLE.y)), Rect2(bubble.z * float(BUBBLE.x), 0.0, float(BUBBLE.x), float(BUBBLE.y)), Color(1.0, 1.0, 1.0, faded(1.0)))


func _draw_glints() -> void:
	for at: Vector2 in _lights:
		_glints.draw_rect(Rect2(at.floor(), Vector2(3.0, 1.0)), Color(tuning.glint_colour, faded(1.0)))
