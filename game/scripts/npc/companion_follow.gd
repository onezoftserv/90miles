class_name CompanionFollow
extends RefCounted
## papo (npcs-dialogue "Companions"): how a companion walks after the party, run by the host. It
## keeps near the nearest living player on its island: past `GAP_TILES` it walks a path on the
## island's land grid (CreatureNav.land, AStarGrid2D: it wades the shallows as a player does, never
## deep water) to them, at a walk, or at a run past `RUN_TILES` if it can run; within the gap it
## stands. A player swimming in deep water is waited for at the nearest land cell. It has no collision and never stands in anyone's way: nothing
## asks where it is but the HUD, the auras and the skill. Pure apart from the grid it is given.

## Within this many tiles of the player it follows, it stands still.
const GAP_TILES: float = 2.0
## Farther than this it runs (if its block lets it).
const RUN_TILES: float = 5.0
## The path is planned again at most this often while the player moves.
const REPLAN_S: float = 0.5
const ARRIVE_PX: float = 2.0

## The island's land grid (deep water solid).
var grid: AStarGrid2D = null
## The planned waypoints (cell centres, px) and the next one.
var path: PackedVector2Array = PackedVector2Array()
var next: int = 0
## How many paths it has planned (tests read it).
var plans: int = 0
var _goal: Vector2i = Vector2i(-1, -1)
var _age_s: float = 0.0


static func for_island(built: IslandLayout) -> CompanionFollow:
	var follow := CompanionFollow.new()
	if built != null:
		follow.grid = CreatureNav.build(built.terrain, built.size).land
	return follow


## The nearest of `players` to `from` that can be followed (alive, on this island, not held as a
## rider or a captive), or null.
static func leader(from: Vector2, players: Array[PlayerBody]) -> PlayerBody:
	var best: PlayerBody = null
	var best_px: float = INF
	for player: PlayerBody in players:
		if not is_instance_valid(player) or player.left_island or player.captive or player.taken or player.meters.dead:
			continue
		var gap: float = from.distance_to(player.global_position)
		if gap < best_px:
			best = player
			best_px = gap
	return best


## One step: returns where the companion stands after walking `delta` seconds from `from` toward
## `target` at `walk_tiles_s` (or `run_tiles_s` when far).
func step(from: Vector2, target: Vector2, walk_tiles_s: float, run_tiles_s: float, delta: float) -> Vector2:
	var gap: float = from.distance_to(target)
	if grid == null or gap <= GAP_TILES * CreatureNav.TILE:
		return from
	_age_s += delta
	var goal: Vector2i = _dry_goal(CreatureNav.cell_of(target))
	if plans == 0 or (_age_s >= REPLAN_S and (goal != _goal or next >= path.size())):
		_plan(CreatureNav.cell_of(from), goal)
	if next >= path.size():
		return from
	var speed: float = run_tiles_s if gap > RUN_TILES * CreatureNav.TILE else walk_tiles_s
	var budget: float = speed * CreatureNav.TILE * delta
	var at: Vector2 = from
	while budget > 0.0 and next < path.size():
		var waypoint: Vector2 = path[next]
		var to_go: float = at.distance_to(waypoint)
		if to_go <= budget:
			at = waypoint
			budget -= to_go
			next += 1
		else:
			at += (waypoint - at) / to_go * budget
			budget = 0.0
		if at.distance_to(target) <= GAP_TILES * CreatureNav.TILE:
			break
	return at


func forget() -> void:
	path = PackedVector2Array()
	next = 0
	_goal = Vector2i(-1, -1)


# The cell to walk to: the target's own cell on land, else the nearest dry cell around it (the
# waterline a swimmer left from), within a few tiles; else the target cell, which plans nothing.
func _dry_goal(cell: Vector2i) -> Vector2i:
	if CreatureNav.is_open(grid, cell):
		return cell
	for ring: int in range(1, 6):
		var best: Vector2i = cell
		var best_d: int = -1
		for dy: int in range(-ring, ring + 1):
			for dx: int in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) != ring:
					continue
				var probe := cell + Vector2i(dx, dy)
				var d: int = dx * dx + dy * dy
				if CreatureNav.is_open(grid, probe) and (best_d < 0 or d < best_d):
					best = probe
					best_d = d
		if best_d >= 0:
			return best
	return cell


func _plan(from: Vector2i, to: Vector2i) -> void:
	plans += 1
	_age_s = 0.0
	_goal = to
	path = PackedVector2Array()
	next = 0
	if not CreatureNav.is_open(grid, from) or not CreatureNav.is_open(grid, to):
		return
	for point: Vector2 in grid.get_point_path(from, to):
		path.append((point + Vector2(0.5, 0.5)) * CreatureNav.TILE)
	if path.size() > 1:
		next = 1
