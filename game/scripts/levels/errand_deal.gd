class_name ErrandDeal
extends RefCounted
## de-a-dos (ui-shell "Each friend looks for something else"): who takes which place in the
## party (`Objective.seat_of`, whose place picks what the goal row asks of them), dealt once as the party
## lands so that together they walk the least: whoever lands beside the tubes brings the tubes. The host
## deals (`SandbarIsland`) and the raft site tells every peer (`BuildSite.turns`), so no two screens differ,
## and nothing deals it again as people walk.

## A step in the water counts as this many ashore: it is slower, it tires, and things live in it.
const WET_STEPS: float = 4.0
## What a thing nobody can walk or swim to counts as.
const OUT_OF_REACH: float = 400.0


## The peers of `starts` (peer id -> the cell they stand on) in the order of the places dealt: the first one
## takes place 0. `things`: each input's id -> the cells its units lie on, one entry a unit. As many players
## as they come: with one, or where no order is shorter, by peer id.
static func deal(starts: Dictionary[int, Vector2i], things: Dictionary[StringName, Array], recipe: RecipeData, terrain: TerrainQuery, size: Vector2i) -> Array[int]:
	var peers: Array[int] = []
	peers.assign(starts.keys())
	peers.sort()
	if peers.size() < 2 or recipe == null or recipe.stages.is_empty():
		return peers
	var shares: Array[StringName] = Objective.shares(recipe, peers.size())
	var grid := _grid(terrain, size)
	var walks: Dictionary[int, Array] = {}
	for peer: int in peers:
		var row: Array[float] = []
		for place: int in peers.size():
			var units: int = ceili(float(recipe.inputs[shares[place]]) / shares.count(shares[place]))
			row.append(_walk(grid, starts[peer], things.get(shares[place], []), units))
		walks[peer] = row
	var best: Array[int] = peers.duplicate()
	var least: float = _total(best, walks)
	for order: Array[int] in _orders(peers):
		var total: float = _total(order, walks)
		if total < least - 0.5:
			best = order
			least = total
	return best


static func _total(order: Array[int], walks: Dictionary[int, Array]) -> float:
	var total: float = 0.0
	for place: int in order.size():
		total += walks[order[place]][place]
	return total


# Every order of `peers`, the one they come in first. Four players have 24.
static func _orders(peers: Array[int]) -> Array[Array]:
	if peers.size() < 2:
		return [peers.duplicate()]
	var out: Array[Array] = []
	for i: int in peers.size():
		var rest: Array[int] = peers.duplicate()
		rest.remove_at(i)
		for tail: Array[int] in _orders(rest):
			var order: Array[int] = [peers[i]]
			order.append_array(tail)
			out.append(order)
	return out


# How far the `units` nearest of `cells` are from `from`, added up.
static func _walk(grid: AStarGrid2D, from: Vector2i, cells: Array, units: int) -> float:
	var ways: Array[float] = []
	var known: Dictionary[Vector2i, float] = {}
	for cell: Vector2i in cells:
		if not known.has(cell):
			known[cell] = _way(grid, from, cell)
		ways.append(known[cell])
	ways.sort()
	var total: float = 0.0
	for i: int in mini(units, ways.size()):
		total += ways[i]
	return total


static func _way(grid: AStarGrid2D, from: Vector2i, to: Vector2i) -> float:
	if not grid.is_in_boundsv(from) or not grid.is_in_boundsv(to):
		return OUT_OF_REACH
	var path: Array[Vector2i] = grid.get_id_path(from, to)
	if path.is_empty():
		return OUT_OF_REACH
	var total: float = 0.0
	for i: int in range(1, path.size()):
		total += grid.get_point_weight_scale(path[i]) * Vector2(path[i] - path[i - 1]).length()
	return total


static func _grid(terrain: TerrainQuery, size: Vector2i) -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(Vector2i.ZERO, size)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			var kind: DataEnums.Terrain = terrain.terrain_at(cell)
			if TerrainQuery.blocks(kind):
				grid.set_point_solid(cell)
			elif TerrainQuery.is_water(kind):
				grid.set_point_weight_scale(cell, WET_STEPS)
	return grid
