class_name IslandGrid
extends RefCounted
## Integer grid helpers for the island generator (island-generator design §4): grids are
## PackedInt32Array indexed y * width + x. Distances are integers: Chebyshev rings by
## breadth-first search, squared Euclidean inside a window, walks by an 8-way chamfer in
## half-tiles (2 per orthogonal step, 3 per diagonal). Ties always break by reading order.

## A distance no real cell reaches.
const FAR: int = 1 << 30
## el-manglar: a step into the mangrove costs twice a step on sand (MovementModel.MANGROVE_SPEED_FACTOR).
const MANGROVE_WALK_COST: int = 2
const ORTHOGONAL: Array[Vector2i] = [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]
const EIGHT: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]

var width: int = 0
var height: int = 0


func _init(columns: int = 0, rows: int = 0) -> void:
	width = columns
	height = rows


func cell_count() -> int:
	return width * height


func index_of(cell: Vector2i) -> int:
	return cell.y * width + cell.x


func cell_of(index: int) -> Vector2i:
	return Vector2i(index % width, index / width)


func has(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height


## A grid of `value` everywhere.
func filled(value: int) -> PackedInt32Array:
	var grid := PackedInt32Array()
	grid.resize(cell_count())
	grid.fill(value)
	return grid


## 1 where `grid` holds one of `values`, else 0.
func mask_of(grid: PackedInt32Array, values: Array) -> PackedInt32Array:
	var mask := filled(0)
	for i: int in grid.size():
		if values.has(grid[i]):
			mask[i] = 1
	return mask


## el-manglar: the walk's cost mask of a terrain grid: 0 where a player cannot walk, 1 on ground
## walked at full speed, 2 in the mangrove (half speed). An island without mangrove gets the
## same mask as `mask_of(terrain, IslandLayout.WALKABLE)`, so its walks are what they were.
func walk_costs(terrain: PackedInt32Array) -> PackedInt32Array:
	var costs := filled(0)
	for i: int in terrain.size():
		if terrain[i] == DataEnums.Terrain.MANGROVE:
			costs[i] = MANGROVE_WALK_COST
		elif IslandLayout.WALKABLE.has(terrain[i]):
			costs[i] = 1
	return costs


## Chebyshev distance (8-way rings) from every cell to the nearest cell where `sources` is not 0;
## sources are 0, unreachable cells FAR. Breadth-first.
func chebyshev_from(sources: PackedInt32Array) -> PackedInt32Array:
	var distance := filled(FAR)
	var queue := PackedInt32Array()
	for i: int in sources.size():
		if sources[i] != 0:
			distance[i] = 0
			queue.append(i)
	var head: int = 0
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		var x: int = i % width
		var y: int = i / width
		var reach: int = distance[i] + 1
		# The eight neighbours in EIGHT's order, by index arithmetic (no Vector2i per step).
		for dy: int in range(-1, 2):
			var yy: int = y + dy
			if yy < 0 or yy >= height:
				continue
			for dx: int in range(-1, 2):
				var xx: int = x + dx
				if xx < 0 or xx >= width:
					continue
				var j: int = yy * width + xx
				if distance[j] != FAR:
					continue
				distance[j] = reach
				queue.append(j)
	return distance


## The squared Euclidean distance from `cell` to the nearest cell where `sources` is not 0 within
## `radius` tiles (a square window); -1 when there is none. Cells off the grid count as sources
## when `edge_is_source`.
func nearest_squared(sources: PackedInt32Array, cell: Vector2i, radius: int, edge_is_source: bool = false) -> int:
	var best: int = -1
	for dy: int in range(-radius, radius + 1):
		for dx: int in range(-radius, radius + 1):
			var squared: int = dx * dx + dy * dy
			if squared > radius * radius or best >= 0 and squared >= best:
				continue
			var next := Vector2i(cell.x + dx, cell.y + dy)
			var source: bool = edge_is_source if not has(next) else sources[index_of(next)] != 0
			if source:
				best = squared
	return best


## 4-connected labels of the cells where `mask` is not 0: {labels: PackedInt32Array (-1 off the
## mask, bodies numbered in reading order of their first cell), sizes: PackedInt32Array,
## largest: int (the biggest body, the first on a tie; -1 when there is none)}.
func label_bodies(mask: PackedInt32Array) -> Dictionary:
	var labels := filled(-1)
	var sizes := PackedInt32Array()
	var largest: int = -1
	var queue := PackedInt32Array()
	for start: int in mask.size():
		if mask[start] == 0 or labels[start] != -1:
			continue
		var label: int = sizes.size()
		labels[start] = label
		queue.clear()
		queue.append(start)
		var head: int = 0
		while head < queue.size():
			var i: int = queue[head]
			head += 1
			var x: int = i % width
			# ORTHOGONAL's order: up, left, right, down.
			if i >= width and mask[i - width] != 0 and labels[i - width] == -1:
				labels[i - width] = label
				queue.append(i - width)
			if x > 0 and mask[i - 1] != 0 and labels[i - 1] == -1:
				labels[i - 1] = label
				queue.append(i - 1)
			if x < width - 1 and mask[i + 1] != 0 and labels[i + 1] == -1:
				labels[i + 1] = label
				queue.append(i + 1)
			if i + width < mask.size() and mask[i + width] != 0 and labels[i + width] == -1:
				labels[i + width] = label
				queue.append(i + width)
		sizes.append(queue.size())
		if largest < 0 or queue.size() > sizes[largest]:
			largest = label
	return {"labels": labels, "sizes": sizes, "largest": largest}


## Walk distances in half-tiles from `start` over the cells where `walkable` is not 0: an
## orthogonal step costs 2, a diagonal 3, and a diagonal is taken only where both orthogonal
## neighbours are walkable (AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES). Unreached cells -1.
## Never shorter than the Euclidean shortest path and at most 6.1% longer.
## el-manglar: `walkable` is a cost mask (`walk_costs`): a step costs its 2 or 3 times the value of
## the cell it steps onto, so a 0/1 mask walks exactly as before.
func chamfer_walk(walkable: PackedInt32Array, start: Vector2i) -> PackedInt32Array:
	var distance := filled(-1)
	if not has(start) or walkable[index_of(start)] == 0:
		return distance
	# A bucket queue: every step costs a positive whole number, so buckets by distance are processed in order.
	var buckets: Array[Array] = [[index_of(start)]]
	var best := filled(FAR)
	best[index_of(start)] = 0
	var d: int = 0
	while d < buckets.size():
		for i: int in buckets[d]:
			if distance[i] != -1 or best[i] != d:
				continue
			distance[i] = d
			var x: int = i % width
			var y: int = i / width
			for dy: int in range(-1, 2):
				var yy: int = y + dy
				if yy < 0 or yy >= height:
					continue
				for dx: int in range(-1, 2):
					var xx: int = x + dx
					if xx < 0 or xx >= width or dx == 0 and dy == 0:
						continue
					var j: int = yy * width + xx
					if walkable[j] == 0 or distance[j] != -1:
						continue
					var cost: int = 2
					if dx != 0 and dy != 0:
						if walkable[y * width + xx] == 0 or walkable[yy * width + x] == 0:
							continue
						cost = 3
					var reach: int = d + cost * walkable[j]
					if reach >= best[j]:
						continue
					best[j] = reach
					while buckets.size() <= reach:
						buckets.append([])
					buckets[reach].append(j)
		d += 1
	return distance
