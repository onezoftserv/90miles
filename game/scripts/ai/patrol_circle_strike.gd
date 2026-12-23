class_name PatrolCircleStrike
extends CreatureBrain
## The reef shark's machine (creatures-ai "Reef shark patrol, circle and strike"): PATROL water at
## least `keep_off_shore_tiles` from land, INVESTIGATE a swimmer in hearing range, CIRCLE them for
## the rolled circle time, then STRIKE only a swimmer who qualifies (bleeding, or tired) and
## RETREAT, or LEAVE and ignore them. A swimmer inside the shore margin is out of reach.
## creature-tells: a swimmer who gets to the shore margin or the sand, or who draws the shark past
## its leash, is given up with a tell (GIVE_UP for the data's `give_up_s`) before it patrols again;
## in the last `windup_s` of a circle that will end in a strike, `windup` fills (the fin rises).
## lo-esquivaste: at its full the shark goes for them and STRIKE shows its jaws on every peer; the harm waits
## there for the line of a friend (CreatureWorld.line_wait_s), who may still have got out of the water.
## la-desembocadura: the bull shark is this machine with three switches in its data, none of which the
## reef shark names: ALONE among its strike conditions (no company within `alone_radius_tiles`), a
## NOISE → FLEE counter (a noise that reaches it sends it off for the counter's duration, from everyone)
## and a home range (`prowl_tiles`: its patrol goals are drawn round its post).
## la-nevera-a-la-deriva: a home range of the creature's own, given by the set piece that spawned it
## (the floating cooler's sharks), takes the data's place (`Creature.prowl_range`).
## los-yates: with a beat of its own (`Creature.beat`: El Tigre over the sunk yachts) its patrol goals are
## those places in turn.

enum State {
	PATROL,
	INVESTIGATE,
	CIRCLE,
	STRIKE,
	RETREAT,
	LEAVE,
	GIVE_UP,
}

const CIRCLE_RADIUS_TILES: float = 3.0
## The shark starts circling once this close.
const CIRCLE_ENTER_TILES: float = 3.5
const CIRCLE_SPEED_MULT: float = 1.5
## How far a swimmer may get before the shark loses interest.
const LOSE_TILES: float = 16.0
const PATROL_RANGE_TILES: int = 10
const PATROL_TRIES: int = 12
const LEAVE_S: float = 2.0
const IGNORE_S: float = 20.0
## Radians per second round the swimmer.
const ORBIT_RATE: float = 1.0

var _clock_s: float = 0.0
var _target: PlayerBody = null
var _ignored_until: Dictionary[int, float] = {}
var _circle_left_s: float = 0.0
var _strike_s: float = 0.0
var _retreat_left_s: float = 0.0
var _leave_left_s: float = 0.0
## el-hocico: how many times a nose hit has sent it off (tests read it).
var flees: int = 0
## la-desembocadura: how many times a noise has sent it off (tests read it).
var scares: int = 0
## la-desembocadura: how many times it has struck (the run bot counts them).
var strikes: int = 0
var _angle: float = 0.0
var _patrol_goal: Vector2 = Vector2.ZERO
var _has_goal: bool = false
# los-yates: the place of its beat it swims to next.
var _beat_at: int = 0
# cada-cual-en-su-cubierta: on its way to where it was called, at its data's `called_speed_mult`.
var _called: bool = false
# Its LEAVE is a flight (a nose hit, a noise), which a further blow does not cut short.
var _fleeing: bool = false
# la-desembocadura: until this clock reading a noise keeps it off everyone; where it swims away from.
var _scared_until: float = -INF
var _away_from: Vector2 = Vector2.ZERO
var _listening: bool = false
var _creature: Creature = null
var _world: CreatureWorld = null


## Whether `body` meets any of the creature's strike conditions (none listed means any swimmer).
## la-desembocadura: ALONE holds when `world` counts no company within the data's `alone_radius_tiles`
## of `body` (CreatureWorld.company_near); without a world it never holds.
static func qualifies(body: PlayerBody, data: CreatureData, world: CreatureWorld = null) -> bool:
	if data.strike_conditions.is_empty():
		return true
	for condition: CreatureData.TargetCondition in data.strike_conditions:
		match condition:
			CreatureData.TargetCondition.BLEEDING:
				if body.meters.has_status(DataEnums.Status.BLEEDING):
					return true
			CreatureData.TargetCondition.LOW_ENERGY:
				if body.meters.energy < data.low_energy_threshold:
					return true
			CreatureData.TargetCondition.ALONE:
				if world != null and world.company_near(body, data.alone_radius_tiles) == 0:
					return true
	return false


## la-desembocadura: the data's NOISE → FLEE counter, or null.
static func noise_counter(data: CreatureData) -> CreatureCounterData:
	if data == null:
		return null
	for counter: CreatureCounterData in data.counters:
		if counter != null and counter.trigger == CreatureCounterData.Trigger.NOISE and counter.response == CreatureCounterData.Response.FLEE:
			return counter
	return null


func names() -> Array[StringName]:
	return [&"PATROL", &"INVESTIGATE", &"CIRCLE", &"STRIKE", &"RETREAT", &"LEAVE", &"GIVE_UP"]


func can_stand(creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return CreatureNav.is_open(world.nav.water(creature.data.keep_off_shore_tiles), CreatureNav.cell_of(position))


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_clock_s += delta
	if not _listening:
		_listen(creature, world)
	var data := creature.data
	var grid := world.nav.water(data.keep_off_shore_tiles)
	match state:
		State.PATROL:
			_patrol(creature, world, grid, delta)
		State.INVESTIGATE:
			_investigate(creature, world, grid, delta)
		State.CIRCLE:
			_circle(creature, world, delta)
		State.STRIKE:
			_strike(creature, world, delta)
		State.RETREAT:
			_retreat(creature, world, delta)
		State.LEAVE:
			_leave(creature, world, delta)
		State.GIVE_UP:
			if not give_up_step(creature, world, delta, creature.position, grid, State.GIVE_UP, State.GIVE_UP):
				_target = null
				_has_goal = false
				enter(State.PATROL)


## la-desembocadura: whether it circles `body` now (host; the run bot gets out of the water).
func circles(body: PlayerBody) -> bool:
	return state == State.CIRCLE and _target == body and body != null


## el-hocico: a hit in its tell (the fin up, `windup` above 0) with a weapon one of its data's
## WEAPON_HIT → FLEE counters names sends it away from everyone for that counter's duration, and
## it ignores the striker that long. Any other hit turns it on a striker it can reach, forgetting
## that it was ignoring them; not while it flees, or while it already circles or strikes.
func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	var counter := nose_counter(creature.data, by)
	if counter != null and creature.windup > 0.0:
		flee_from(creature, by, counter.duration_s)
		return
	var busy: bool = state == State.CIRCLE or state == State.STRIKE or state == State.RETREAT
	if busy or (state == State.LEAVE and _fleeing) or not _reachable(creature, world, by):
		return
	_ignored_until.erase(by.get_instance_id())
	_target = by
	give_up_phase = GiveUp.NONE
	end_chase()
	begin_chase(creature, world, by)
	forget_path()
	enter(State.INVESTIGATE)


## The WEAPON_HIT → FLEE counter of `data` that the weapon `by` holds fires, or null.
static func nose_counter(data: CreatureData, by: PlayerBody) -> CreatureCounterData:
	if data == null or by == null or not is_instance_valid(by):
		return null
	var weapon: ItemData = Pelea.weapon_of(by)
	if weapon == null:
		return null
	for counter: CreatureCounterData in data.counters:
		if counter.trigger != CreatureCounterData.Trigger.WEAPON_HIT or counter.response != CreatureCounterData.Response.FLEE:
			continue
		if counter.item_ids.is_empty() or counter.item_ids.has(weapon.id):
			return counter
	return null


## Host: it gives up its strike and swims off for `seconds`, ignoring `by` that long.
func flee_from(creature: Creature, by: PlayerBody, seconds: float) -> void:
	creature.windup = 0.0
	if by != null and is_instance_valid(by):
		_ignored_until[by.get_instance_id()] = _clock_s + seconds
		# It swims away from the striker (LEAVE reads its target only for that).
		_target = by
	end_chase()
	forget_path()
	_leave_left_s = seconds
	_fleeing = true
	flees += 1
	enter(State.LEAVE)


func _patrol(creature: Creature, world: CreatureWorld, grid: AStarGrid2D, delta: float) -> void:
	var swimmer := _pick_target(creature, world)
	if swimmer != null:
		_target = swimmer
		forget_path()
		end_chase()
		begin_chase(creature, world, swimmer)
		enter(State.INVESTIGATE)
		_investigate(creature, world, grid, delta)
		return
	if not _has_goal or creature.position.distance_to(_patrol_goal) < CreatureNav.TILE:
		_called = false
		_has_goal = _choose_goal(creature, world, grid)
	if _has_goal:
		follow_path(creature, world, grid, _patrol_goal, _travel_speed(creature), delta)


func _investigate(creature: Creature, world: CreatureWorld, grid: AStarGrid2D, delta: float) -> void:
	if _lost(creature, world):
		return
	if creature.position.distance_to(_target.global_position) <= CIRCLE_ENTER_TILES * CreatureNav.TILE:
		_angle = (creature.position - _target.global_position).angle()
		_circle_left_s = world.rng.randf_range(creature.data.circle_time_s.x, creature.data.circle_time_s.y)
		_called = false
		enter(State.CIRCLE)
		_circle(creature, world, delta)
		return
	follow_path(creature, world, grid, _target.global_position, _travel_speed(creature), delta)


# cada-cual-en-su-cubierta: its own speed, or the hurry it comes at while it is called.
func _travel_speed(creature: Creature) -> float:
	return creature.data.speed_tiles_s * (creature.data.called_speed_mult if _called else 1.0)


func _circle(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if _lost(creature, world):
		return
	_circle_left_s -= delta
	if _circle_left_s <= 0.0:
		_end_circle(creature, world)
		return
	# creature-tells: the fin rises through the last moments of a circle that will end in a strike.
	var tell_s: float = creature.data.windup_s
	if tell_s > 0.0 and _circle_left_s <= tell_s and qualifies(_target, creature.data, world):
		creature.windup = clampf(1.0 - _circle_left_s / tell_s, 0.0, 1.0)
	_angle += ORBIT_RATE * delta
	var orbit: Vector2 = _target.global_position + Vector2.from_angle(_angle) * CIRCLE_RADIUS_TILES * CreatureNav.TILE
	step_toward(creature, world, orbit, creature.data.speed_tiles_s * CIRCLE_SPEED_MULT, delta)


# creature-tells: the swimmer can no longer be had. One who lives and got out of reach (the shore,
# the leash) is given up with the tell; one who died or left is just dropped. True if the chase ended.
func _lost(creature: Creature, world: CreatureWorld) -> bool:
	var alive: bool = is_instance_valid(_target) and CoopSession.is_alive(_target)
	if alive and must_give_up(creature, world) and creature.data.give_up_s > 0.0:
		start_give_up(creature)
		enter(State.GIVE_UP)
		return true
	if _reachable(creature, world, _target):
		return false
	end_chase()
	enter(State.PATROL)
	return true


func _end_circle(creature: Creature, world: CreatureWorld) -> void:
	if not qualifies(_target, creature.data, world):
		_ignored_until[_target.get_instance_id()] = _clock_s + IGNORE_S
		_leave_left_s = LEAVE_S
		_fleeing = false
		enter(State.LEAVE)
		return
	enter(State.STRIKE)
	_strike_s = 0.0
	var lunge: Vector2 = _target.global_position + (creature.position - _target.global_position).normalized() * CreatureNav.TILE
	if can_stand(creature, world, lunge):
		creature.position = lunge
	_strike(creature, world, 0.0)


# At them, its jaws out: the harm falls once their line has had its time, and at once alone.
func _strike(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_strike_s += delta
	# Dead, gone or out of its water. Its leash is not asked again until it has turned away: the lunge itself
	# may go past it.
	if not _reachable(creature, world, _target):
		_lost(creature, world)
		return
	if _strike_s < world.line_wait_s(_target):
		# Still its tell, for a hit on the nose.
		creature.windup = 1.0
		return
	world.strike(_target, creature.data)
	strikes += 1
	_retreat_left_s = creature.data.retreat_time_s
	enter(State.RETREAT)


func _retreat(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_retreat_left_s -= delta
	if _retreat_left_s <= 0.0:
		if _reachable(creature, world, _target):
			_circle_left_s = world.rng.randf_range(creature.data.circle_time_s.x, creature.data.circle_time_s.y)
			enter(State.CIRCLE)
		else:
			enter(State.PATROL)
		return
	_swim_away(creature, world, delta)


func _leave(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_leave_left_s -= delta
	if _leave_left_s <= 0.0:
		_target = null
		_has_goal = false
		forget_path()
		enter(State.PATROL)
		return
	_swim_away(creature, world, delta)


func _swim_away(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var from: Vector2 = _target.global_position if is_instance_valid(_target) else _away_from
	var away: Vector2 = creature.position - from
	if away == Vector2.ZERO:
		away = Vector2.RIGHT
	step_toward(creature, world, creature.position + away.normalized() * CreatureNav.TILE * 4.0, creature.data.speed_tiles_s, delta)


# The nearest swimmer in hearing range that is out of the shore margin and not being ignored; none
# while a noise keeps it off (la-desembocadura).
func _pick_target(creature: Creature, world: CreatureWorld) -> PlayerBody:
	if _clock_s < _scared_until:
		return null
	var best: PlayerBody = null
	var best_dist: float = creature.data.hearing_radius_tiles * CreatureNav.TILE
	for body: PlayerBody in world.players():
		if _ignored_until.get(body.get_instance_id(), 0.0) > _clock_s or not _reachable(creature, world, body, best_dist):
			continue
		best = body
		best_dist = creature.position.distance_to(body.global_position)
	return best


# In the water, outside the margin, and not too far from the shark. la-desembocadura: with a home
# range, also one it can swim to (a pond's wader, or a swimmer across the bank, is out of its reach).
# `body` may be one that is gone.
func _reachable(creature: Creature, world: CreatureWorld, body: Variant, limit_px: float = LOSE_TILES * CreatureNav.TILE) -> bool:
	if not is_instance_valid(body) or not CoopSession.is_alive(body):
		return false
	var cell := CreatureNav.cell_of(body.global_position)
	var grid := world.nav.water(creature.data.keep_off_shore_tiles)
	if not CreatureNav.is_open(grid, cell):
		return false
	if creature.position.distance_to(body.global_position) > limit_px:
		return false
	return creature.prowl_range() <= 0.0 or _swims_to(creature, world, cell)


# la-desembocadura: with a home range (`prowl_range`), the goals are drawn round its post (`nest`)
# within that range, and only where it can swim, so it keeps to its river; otherwise round where it
# swims, as ever.
# los-yates: with a `beat`, the next of its places it can swim to, and no draw is made.
func _choose_goal(creature: Creature, world: CreatureWorld, grid: AStarGrid2D) -> bool:
	for i: int in creature.beat.size():
		var stop: Vector2 = creature.beat[_beat_at % creature.beat.size()]
		_beat_at += 1
		if CreatureNav.is_open(grid, CreatureNav.cell_of(stop)) and _swims_to(creature, world, CreatureNav.cell_of(stop)):
			_patrol_goal = stop
			return true
	var here := CreatureNav.cell_of(creature.position)
	var reach: int = PATROL_RANGE_TILES
	var home: bool = creature.prowl_range() > 0.0
	if home:
		here = CreatureNav.cell_of(creature.nest)
		reach = floori(creature.prowl_range())
	for i: int in PATROL_TRIES:
		var offset := Vector2i(world.rng.randi_range(-reach, reach), world.rng.randi_range(-reach, reach))
		if CreatureNav.is_open(grid, here + offset) and (not home or _swims_to(creature, world, here + offset)):
			_patrol_goal = CreatureNav.center_of(here + offset)
			return true
	return false


# la-desembocadura: whether the water the creature keeps to joins its cell to `cell`.
func _swims_to(creature: Creature, world: CreatureWorld, cell: Vector2i) -> bool:
	return world.nav.joined(creature.data.keep_off_shore_tiles, CreatureNav.cell_of(creature.position), cell)


# la-desembocadura: once, a creature whose data has a NOISE → FLEE counter starts hearing the world's
# noises; it stops when it leaves the tree.
func _listen(creature: Creature, world: CreatureWorld) -> void:
	_listening = true
	if noise_counter(creature.data) == null or world == null or world.events == null:
		return
	_creature = creature
	_world = world
	world.events.noise_made.connect(_on_noise)
	creature.tree_exiting.connect(_release, CONNECT_ONE_SHOT)


func _release() -> void:
	if _world != null and is_instance_valid(_world.events) and _world.events.noise_made.is_connected(_on_noise):
		_world.events.noise_made.disconnect(_on_noise)
	_creature = null
	_world = null


# Host: a noise of `radius_tiles` made at `at` that reaches it (it lies within the radius) sends it off
# from everyone for its NOISE counter's duration.
func _on_noise(at: Vector2, radius_tiles: float, _source: StringName) -> void:
	if _creature == null or not is_instance_valid(_creature) or not _creature.is_inside_tree():
		return
	var counter := noise_counter(_creature.data)
	if counter == null or at.distance_to(_creature.position) > radius_tiles * CreatureNav.TILE:
		return
	scare(_creature, at, counter.duration_s)


## Host (la-sala-de-maquinas, creatures-ai "A call to the engine room"): from now on it lives round `at`
## (session space), `range_tiles` wide. With nobody to hunt it swims there now, if its water joins it, and
## then keeps to that range; whoever it is after it goes on with first. cada-cual-en-su-cubierta: it comes
## in a hurry (`called_speed_mult`) until it is there or has somebody to circle; the circle is its usual one.
func call_to(creature: Creature, at: Vector2, range_tiles: float) -> void:
	creature.nest = at
	creature.home_range_tiles = range_tiles
	_patrol_goal = at
	_has_goal = true
	_called = state == State.PATROL or state == State.INVESTIGATE
	if state == State.PATROL:
		forget_path()


## Host (la-desembocadura): it gives up whatever it was doing and swims away from `at` for `seconds`,
## picking nobody meanwhile; a noise heard while it is scared starts the time again.
func scare(creature: Creature, at: Vector2, seconds: float) -> void:
	creature.windup = 0.0
	_scared_until = _clock_s + seconds
	_away_from = at
	_target = null
	end_chase()
	forget_path()
	give_up_phase = GiveUp.NONE
	_leave_left_s = seconds
	_fleeing = true
	scares += 1
	enter(State.LEAVE)
