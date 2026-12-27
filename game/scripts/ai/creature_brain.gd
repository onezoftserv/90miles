class_name CreatureBrain
extends RefCounted
## One state machine per behavior (creatures-ai): `tick` runs on the host only. The subclass for a
## CreatureData.Behavior is game/scripts/ai/<snake_case>.gd, so a new creature file with an
## existing behavior needs no script. Movement is shared: path following with a recompute cap, and
## `step_toward`, which asks `can_stand` before every step.

## creature-tells "Se cansan y se van": a chase that is given up is shown (TELL: it stands still for
## the data's `give_up_s`), then walked back from (HOME), then rested from (REST).
enum GiveUp {
	NONE,
	TELL,
	HOME,
	REST,
}

const PATH_RECOMPUTE_S: float = 0.5
const ARRIVE_PX: float = 1.0
## Within this many tiles of home a creature that gave up is home.
const GIVE_UP_HOME_TILES: float = 0.75
## A creature that cannot get home stops trying after this long.
const HOME_MAX_S: float = 20.0

var state: int = 0
## Every state entered, in order (tests and the codex read it).
var history: Array[StringName] = []
var path_computes: int = 0

## creature-tells: the player it chases (null when it chases nobody) and where that chase began.
var chase_target: PlayerBody = null
var chase_origin: Vector2 = Vector2.ZERO
## creature-tells: where it is in giving a chase up (GiveUp.NONE when it is not).
var give_up_phase: GiveUp = GiveUp.NONE

var _give_up_left_s: float = 0.0
var _home_left_s: float = 0.0
var _path: PackedVector2Array = PackedVector2Array()
var _path_index: int = 0
var _path_goal: Vector2i = Vector2i(-1, -1)
var _path_age_s: float = 0.0
var _replan: bool = true
# The last way it planned found none.
var _no_way: bool = false


## The brain for `behavior`, or null when its script does not exist yet.
static func for_behavior(behavior: CreatureData.Behavior) -> CreatureBrain:
	var key: String = String(CreatureData.Behavior.keys()[behavior]).to_lower()
	var path: String = "res://scripts/ai/%s.gd" % key
	if not ResourceLoader.exists(path):
		return null
	return (load(path) as GDScript).new() as CreatureBrain


## The creature's counter for `trigger`, or null.
static func counter_for(data: CreatureData, trigger: CreatureCounterData.Trigger) -> CreatureCounterData:
	for counter: CreatureCounterData in data.counters:
		if counter.trigger == trigger:
			return counter
	return null


func tick(_creature: Creature, _world: CreatureWorld, _delta: float) -> void:
	pass


## The state names, indexed by `state`.
func names() -> Array[StringName]:
	return [&"NONE"]


## lo-esquivaste: the state it is drawn and heard in, on every peer, from its synced state and windup. A brain
## that lets go of its strike in one state and only then goes on to the next (its harm waits for the line of a
## friend) is shown in the next at once.
func shown_state(state_id: int, _windup: float) -> int:
	return state_id


func state_name() -> StringName:
	var all := names()
	return all[state] if state >= 0 and state < all.size() else &"NONE"


## A player shoos the creature; true if it reacted.
func shoo(_creature: Creature, _by: Node2D) -> bool:
	return false


## Whether its interaction is offered now; read on every peer from the synced state.
func can_interact(_creature: Creature) -> bool:
	return true


## lo-que-cuesta: the energy its own verb takes from `by`, which the prompt says before they press.
func energy_for(_creature: Creature, _by: Node) -> float:
	return 0.0


## lo-que-no-responde: the line that says why `by`'s press would do nothing now, "" when it would answer. Read
## on every peer from the synced state.
func wait_key(_by: PlayerBody) -> StringName:
	return &""


## Its shoo prompt's interaction priority: 1 beats the ground's 0 (a gull over its palm); a
## machine that stays by a rider ranks itself lower (creature-perch-ride).
func interact_priority() -> int:
	return 1


## perro-flaco: `by` gave it food its ITEM_FED `counter` takes; true if it took it (Feeding).
func fed(_creature: Creature, _by: PlayerBody, _counter: CreatureCounterData) -> bool:
	return false


## noisy-nests: whether noise near it stirs it now (a nest in the middle of its raid is past that).
func can_stir(_creature: Creature) -> bool:
	return true


## la-cantera (ui-shell "A hidden creature is seen once it shows"): whether `creature` shows itself
## now, read on every peer from its synced state; the album keeps and names only a creature that
## shows. Every brain's creatures do, but StaticHazard's hidden ones while they hide.
func shows(_creature: Creature) -> bool:
	return true


## Whether the creature may stand at `position`.
func can_stand(_creature: Creature, _world: CreatureWorld, _position: Vector2) -> bool:
	return true


## creature-tells: a same-kind creature calls this one to chase `target`; true if it joins. A
## machine with no chase never does.
func join_chase(_creature: Creature, _world: CreatureWorld, _target: PlayerBody) -> bool:
	return false


## creature-tells: starts a chase of `target` from where the creature stands (a chase of the same
## target goes on from where it began). With `provoked` it calls its pack: up to the data's
## `pack_call_max` same-kind creatures within `pack_call_tiles` that agree to join.
func begin_chase(creature: Creature, world: CreatureWorld, target: PlayerBody, provoked: bool = false) -> void:
	if chase_target != target:
		chase_target = target
		chase_origin = creature.position
	if not provoked or creature.data.pack_call_tiles <= 0.0:
		return
	var joined: int = 0
	for mate: Creature in world.pack_of(creature, creature.data.pack_call_tiles * CreatureNav.TILE):
		if joined >= creature.data.pack_call_max:
			break
		if mate.brain != null and mate.brain.join_chase(mate, world, target):
			joined += 1


## la-pelea: a player struck it and it lives. By default a creature that chases turns on them and
## calls its kind (Don't Starve Together's "the struck one picks a fight"); a brain with no chase
## does nothing. A brain overrides it to flee or to drop what it holds.
func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	if chase_target == by:
		return
	if join_chase(creature, world, by):
		begin_chase(creature, world, by, true)


## lo-armado-cumple: a player's blow just killed it (called once, before it is gone). By default
## nothing; the man o' war stings the bare hand that struck it.
func on_killed(_creature: Creature, _world: CreatureWorld, _by: PlayerBody) -> void:
	pass


## el-cocodrilo: host: the creature is gone (killed, removed) or its brain stops running for a while
## (tangled, asleep): a brain that holds a player lets go.
func drop_hold(_creature: Creature) -> void:
	pass


## la-pelea: whether it is after somebody now (a blow on it is then no sneak blow). A brain that keeps
## its victim elsewhere than `chase_target` overrides it.
func is_after_someone() -> bool:
	return chase_target != null


func end_chase() -> void:
	chase_target = null


## creature-tells: whether the chase must be given up now: the creature is past its leash from
## where the chase began, or the target stands where the creature cannot go (water for a land
## creature; land or the shore margin for a water one). A flyer gives up on neither ground.
func must_give_up(creature: Creature, world: CreatureWorld) -> bool:
	if chase_target == null or not is_instance_valid(chase_target):
		return false
	var data := creature.data
	if data.leash_tiles > 0.0 and creature.position.distance_to(chase_origin) > data.leash_tiles * CreatureNav.TILE:
		return true
	return out_of_reach(creature, world, chase_target)


## Whether `body` stands on ground this creature's domains never enter.
static func out_of_reach(creature: Creature, world: CreatureWorld, body: PlayerBody) -> bool:
	var data := creature.data
	if data.domains.has(CreatureData.Domain.AIR):
		return false
	var wet: bool = world.in_water(body.global_position) or CreatureWorld.is_swimming(body)
	var swims: bool = data.domains.has(CreatureData.Domain.SHALLOW) or data.domains.has(CreatureData.Domain.DEEP)
	if not swims:
		return wet
	if data.domains.has(CreatureData.Domain.LAND):
		return false
	return not CreatureNav.is_open(world.nav.water(data.keep_off_shore_tiles), CreatureNav.cell_of(body.global_position))


## creature-tells: gives the chase up: the tell starts and the chase is over.
func start_give_up(creature: Creature) -> void:
	if chase_target != null and is_instance_valid(chase_target) and chase_target.global_position != creature.position:
		creature.facing = (chase_target.global_position - creature.position).normalized()
	end_chase()
	forget_path()
	creature.windup = 0.0
	give_up_phase = GiveUp.TELL
	_give_up_left_s = creature.data.give_up_s
	_home_left_s = HOME_MAX_S


## creature-tells: one step of giving up; true while it is busy with it (the machine does nothing
## else that tick). It stands in `tell_state` for `give_up_s`, walks to `home` on `grid` in
## `home_state`, then rests there for `give_up_rest_s`.
func give_up_step(creature: Creature, world: CreatureWorld, delta: float, home: Vector2, grid: AStarGrid2D, tell_state: int, home_state: int) -> bool:
	match give_up_phase:
		GiveUp.NONE:
			return false
		GiveUp.TELL:
			enter(tell_state)
			_give_up_left_s -= delta
			if _give_up_left_s <= 0.0:
				give_up_phase = GiveUp.HOME
		GiveUp.HOME:
			enter(home_state)
			_home_left_s -= delta
			if creature.position.distance_to(home) <= GIVE_UP_HOME_TILES * CreatureNav.TILE or _home_left_s <= 0.0:
				give_up_phase = GiveUp.REST
				_give_up_left_s = creature.data.give_up_rest_s
				forget_path()
			else:
				follow_path(creature, world, grid, home, creature.data.speed_tiles_s, delta)
		GiveUp.REST:
			_give_up_left_s -= delta
			if _give_up_left_s <= 0.0:
				give_up_phase = GiveUp.NONE
				return false
	return true


## creature-tells: how far a hit's windup is, 0 to 1, after `elapsed_s` of an attack cooldown: the
## tell fills over the data's `windup_s` just before the hit (the whole cooldown when it is 0).
static func windup_of(data: CreatureData, elapsed_s: float) -> float:
	var total: float = data.attack_cooldown_s
	var tell: float = data.windup_s if data.windup_s > 0.0 else total
	if tell <= 0.0:
		return 0.0
	return clampf((elapsed_s - (total - tell)) / tell, 0.0, 1.0)


func enter(new_state: int) -> void:
	if new_state == state and not history.is_empty():
		return
	state = new_state
	history.append(state_name())


## Moves `creature` toward `target` (px) up to `speed_tiles` tiles/s, sliding along an axis when
## the straight step is refused. Returns whether it moved.
func step_toward(creature: Creature, world: CreatureWorld, target: Vector2, speed_tiles: float, delta: float) -> bool:
	var to := target - creature.position
	var dist: float = to.length()
	if dist < 0.001:
		return false
	var move: float = minf(dist, speed_tiles * CreatureNav.TILE * delta)
	var dir: Vector2 = to / dist
	var options: Array[Vector2] = [dir, Vector2(signf(dir.x), 0.0), Vector2(0.0, signf(dir.y))]
	for option: Vector2 in options:
		if option == Vector2.ZERO:
			continue
		var next: Vector2 = creature.position + option * move
		if can_stand(creature, world, next):
			creature.position = next
			creature.facing = option
			return true
	return false


## Walks `creature` along a path on `grid` to the cell of `goal`, replanning at most every
## PATH_RECOMPUTE_S when the goal moves.
func follow_path(creature: Creature, world: CreatureWorld, grid: AStarGrid2D, goal: Vector2, speed_tiles: float, delta: float) -> void:
	_path_age_s += delta
	var goal_cell: Vector2i = CreatureNav.cell_of(goal)
	var due: bool = path_computes == 0 or _path_age_s >= PATH_RECOMPUTE_S
	if due and (goal_cell != _path_goal or _replan):
		_compute(creature, world, grid, CreatureNav.cell_of(creature.position), goal_cell)
	if _path_index >= _path.size():
		return
	var waypoint: Vector2 = _path[_path_index]
	if not step_toward(creature, world, waypoint, speed_tiles, delta):
		_replan = true
	elif creature.position.distance_to(waypoint) < ARRIVE_PX:
		_path_index += 1


func forget_path() -> void:
	_path = PackedVector2Array()
	_path_index = 0
	_no_way = false
	_path_goal = Vector2i(-1, -1)
	_replan = true


# rodear-la-balsa, la-balsa-es-refugio: the way round what this creature may not step on (`_guarded`). With no way
# round it is the straight one, and the creature stops at the edge; `_no_way` says so.
func _compute(creature: Creature, world: CreatureWorld, grid: AStarGrid2D, from: Vector2i, to: Vector2i) -> void:
	var shut: Array[Vector2i] = []
	for cell: Vector2i in _guarded(creature, world, grid):
		if cell != from and cell != to and not grid.is_point_solid(cell):
			grid.set_point_solid(cell)
			shut.append(cell)
	_search(grid, from, to)
	for cell: Vector2i in shut:
		grid.set_point_solid(cell, false)
	_no_way = _path.is_empty()
	if _no_way and not shut.is_empty():
		_search(grid, from, to)


# The cells of `grid` this creature plans its way round, besides those closed on it. None by default.
func _guarded(_creature: Creature, _world: CreatureWorld, _grid: AStarGrid2D) -> Array[Vector2i]:
	return []


# la-balsa-es-refugio: the cells of `grid` under every beached raft and those round her a step could cut across,
# with the ring round the cell she sails from (`CreatureWorld.on_raft`).
static func raft_cells(world: CreatureWorld, grid: AStarGrid2D) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for raft: Node2D in world.rafts():
		add_round(found, grid, raft.global_position, world.threat.raft_safe_tiles)
		# The cells beside her stay open: a way along them keeps half a tile off her.
		var deck: Rect2 = world.deck_of(raft).grow(0.5 * CreatureNav.TILE - 1.0)
		var first: Vector2i = CreatureNav.cell_of(deck.position)
		var last: Vector2i = CreatureNav.cell_of(deck.end)
		for y: int in range(first.y, last.y + 1):
			for x: int in range(first.x, last.x + 1):
				var cell := Vector2i(x, y)
				if grid.is_in_boundsv(cell) and deck.has_point(CreatureNav.center_of(cell)):
					found.append(cell)
	return found


# The cells of `grid` within `tiles` of `centre`, and half a tile more: a step from one cell to the next cuts the
# corner.
static func add_round(to: Array[Vector2i], grid: AStarGrid2D, centre: Vector2, tiles: float) -> void:
	var reach: float = (tiles + 0.5) * CreatureNav.TILE
	var middle: Vector2i = CreatureNav.cell_of(centre)
	var span: int = ceili(tiles) + 1
	for y: int in range(-span, span + 1):
		for x: int in range(-span, span + 1):
			var cell := middle + Vector2i(x, y)
			if grid.is_in_boundsv(cell) and CreatureNav.center_of(cell).distance_to(centre) <= reach:
				to.append(cell)


# la-balsa-es-refugio: where one on a beached raft gets off her: the cell nearest to `here`, walked to along `grid`
# and through no light it minds, that no raft lies over; NO_CELL with none within `reach` tiles.
func _way_off(creature: Creature, world: CreatureWorld, grid: AStarGrid2D, here: Vector2i, reach: int) -> Vector2i:
	var seen: Dictionary[Vector2i, bool] = {here: true}
	var queue: Array[Vector2i] = [here]
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if not world.on_raft(CreatureNav.center_of(cell)):
			return cell
		for step: Vector2i in CreatureNav.STEPS_4:
			var next: Vector2i = cell + step
			if seen.has(next) or maxi(absi(next.x - here.x), absi(next.y - here.y)) > reach:
				continue
			seen[next] = true
			if CreatureNav.is_open(grid, next) and not _lit_for(creature, world, CreatureNav.center_of(next)):
				queue.append(next)
	return TerrainQuery.NO_CELL


# Whether a light it will not stand in reaches `position`. No light by default.
func _lit_for(_creature: Creature, _world: CreatureWorld, _position: Vector2) -> bool:
	return false


func _search(grid: AStarGrid2D, from: Vector2i, to: Vector2i) -> void:
	path_computes += 1
	_path_age_s = 0.0
	_path_goal = to
	_replan = false
	_path = PackedVector2Array()
	_path_index = 0
	if not CreatureNav.is_open(grid, from) or not CreatureNav.is_open(grid, to):
		return
	for point: Vector2 in grid.get_point_path(from, to):
		_path.append((point + Vector2(0.5, 0.5)) * CreatureNav.TILE)
	if _path.size() > 1:
		_path_index = 1
