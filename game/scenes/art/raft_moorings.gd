class_name RaftMoorings
extends Node2D
## lo-que-el-ciclon-se-lleva (art-pass "A tied raft looks tied"): the ropes of a raft tied down against the hurricane,
## from the ends of its two cross poles to pegs in the ground round it. StructureLook keeps it, under whoever
## walks there. Drawing only: it stands on the ground the island was built with, so every peer, one who comes later
## and a kept run have the same pegs, and the surge moves none.

## The ends of the cross poles in the raft's picture, from its middle. The other two are these, mirrored.
const POLE_ENDS: Array[Vector2] = [Vector2(-40.0, -15.0), Vector2(-40.0, 12.0)]
## Where the peg of each goes, from that end: the first of these on land with nothing standing there, all of
## them outside the picture. None of them: that corner has no rope, for none is ever made fast in the sea.
const UP: Array[Vector2] = [Vector2(-20.0, -10.0), Vector2(-4.0, -20.0), Vector2(-24.0, 4.0), Vector2(10.0, -24.0), Vector2(26.0, -26.0)]
const DOWN: Array[Vector2] = [Vector2(-20.0, 14.0), Vector2(-4.0, 28.0), Vector2(-24.0, 0.0), Vector2(10.0, 30.0), Vector2(26.0, 32.0)]
const SAG_PX: float = 3.0
## A peg stands this far from any water: the shore's own tiles draw the sea some way into the land's cells.
const DRY_PX: float = 9.0
const ROPE: Color = Color("eec39a")
const ROPE_SHADE: Color = Color("8a6f30")
const DARK: Color = Color("222034")
const WOOD: Color = Color("8f563b")
const WOOD_LIT: Color = Color("d9a066")

## Each rope: [the pole's end, the top of its peg], from the raft's own place.
var ropes: Array[Array] = []

# What the ropes were laid for: tied, the raft's place, its picture's middle, the ground.
var _for: Array = []


## The ropes of the raft at `at`, whose picture's middle is `middle` from there, on `terrain`.
static func laid(terrain: TerrainQuery, at: Vector2, middle: Vector2) -> Array[Array]:
	var ground: TerrainQuery = RaftBed.built(terrain)
	var found: Array[Array] = []
	for side: Vector2 in [Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]:
		for index: int in POLE_ENDS.size():
			var end: Vector2 = middle + POLE_ENDS[index] * side
			for way: Vector2 in (UP if index == 0 else DOWN):
				if _holds(ground, at + end + way * side):
					found.append([end, end + way * side])
					break
	return found


# Whether a peg holds at `spot`: land all round it, with nothing standing on it.
static func _holds(ground: TerrainQuery, spot: Vector2) -> bool:
	for side: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0)]:
		if TerrainQuery.is_water(ground.terrain_at(_cell(spot + side * DRY_PX))):
			return false
	var grid := ground as GridTerrain
	return grid == null or not grid.standing.has(_cell(spot))


static func _cell(spot: Vector2) -> Vector2i:
	return Vector2i((spot / float(IslandLayout.TILE)).floor())


## Shows the ropes of the raft at `at` while it is `tied`.
func follow(tied: bool, terrain: TerrainQuery, at: Vector2, middle: Vector2) -> void:
	var now: Array = [tied, at, middle, RaftBed.built(terrain).get_instance_id()]
	if now == _for:
		return
	_for = now
	ropes.clear()
	if tied:
		ropes = laid(terrain, at, middle)
	queue_redraw()


func _draw() -> void:
	for rope: Array in ropes:
		_draw_rope(rope[0], rope[1])
	for rope: Array in ropes:
		_draw_peg(rope[1])


# A stake driven in, with its outline and its lit side, and the rope round it.
func _draw_peg(top: Vector2) -> void:
	var at: Vector2 = top.round()
	draw_rect(Rect2(at + Vector2(-2.0, -5.0), Vector2(5.0, 11.0)), DARK)
	draw_rect(Rect2(at + Vector2(-3.0, 4.0), Vector2(7.0, 2.0)), DARK)
	draw_rect(Rect2(at + Vector2(-1.0, -4.0), Vector2(3.0, 9.0)), WOOD)
	draw_rect(Rect2(at + Vector2(-1.0, -4.0), Vector2(1.0, 9.0)), WOOD_LIT)
	draw_rect(Rect2(at + Vector2(-1.0, -1.0), Vector2(3.0, 1.0)), DARK)
	draw_rect(Rect2(at + Vector2(-1.0, 0.0), Vector2(3.0, 1.0)), ROPE)
	draw_rect(Rect2(at + Vector2(-1.0, 1.0), Vector2(3.0, 1.0)), ROPE_SHADE)


# A rope of whole pixels, two thick with its shaded side and a dark edge, sagging a little, and a turn of it round the
# pole's end.
func _draw_rope(from: Vector2, to: Vector2) -> void:
	var points: Array[Vector2] = line(from, to)
	var gap: Vector2 = (to - from).abs()
	var over: Vector2 = Vector2.UP if gap.x >= gap.y else Vector2.LEFT
	for point: Vector2 in points:
		draw_rect(Rect2(point + over, Vector2.ONE), DARK)
		draw_rect(Rect2(point - over * 2.0, Vector2.ONE), DARK)
	for point: Vector2 in points:
		draw_rect(Rect2(point - over, Vector2.ONE), ROPE_SHADE)
	for point: Vector2 in points:
		draw_rect(Rect2(point, Vector2.ONE), ROPE)
	var end: Vector2 = from.round()
	draw_rect(Rect2(end + Vector2(-2.0, -3.0), Vector2(5.0, 8.0)), DARK)
	draw_rect(Rect2(end + Vector2(-1.0, -2.0), Vector2(3.0, 6.0)), ROPE)
	draw_rect(Rect2(end + Vector2(1.0, -2.0), Vector2(1.0, 6.0)), ROPE_SHADE)


## The pixels of a rope from `from` to `to`.
static func line(from: Vector2, to: Vector2) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var gap: Vector2 = to - from
	var count: int = maxi(roundi(maxf(absf(gap.x), absf(gap.y)) + SAG_PX), 1)
	for index: int in count + 1:
		var along: float = float(index) / count
		var point: Vector2 = (from.lerp(to, along) + Vector2(0.0, SAG_PX * 4.0 * along * (1.0 - along))).round()
		if points.is_empty() or points[-1] != point:
			points.append(point)
	return points
