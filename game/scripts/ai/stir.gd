class_name Stir
extends RefCounted
## Host only: one creature's stir meter (noisy-nests "Que no se alboroten"), read from its
## StirData. A player moving inside the radius fills it by how they move and how near they are; a
## crouch, a crawl, a float, a dive or standing still adds nothing; a noise on the world's bus that
## reaches it adds a chunk; it drains all the time. The step it stands at (CALM, RUSTLE, ALERT,
## SWARM) is written to `Creature.stir_level`, which is synced, so every peer draws it. At 1 it
## swarms: it calls its creatures out at whoever stirred it and raises its noise, which the patrol
## answers like any other. A player's movement is read from where the host has their body, never
## from anything a client reports.
## sueno-acumulado: a sleeping creature never swarms; at the alert step it wakes.

enum Level {
	CALM,
	RUSTLE,
	ALERT,
	SWARM,
}

## A body that moved less than this many pixels in a tick stood still.
const STILL_PX: float = 0.05
## Noises this system raises, which never stir another creature (no barking chains).
const OWN_SOURCES: Array[StringName] = [&"stir", &"bark"]
const SOURCE: StringName = &"stir"
## The called creatures come out on dry cells this far round the caller.
const RING_TILES: int = 2
## A called raider that never gets home is removed this long after the swarm ends.
const HOME_MAX_S: float = 30.0

var meter: float = 0.0
var level: Level = Level.CALM
## How many times it has swarmed, and how many noises it raised (tests read them).
var swarms: int = 0
var noises: int = 0
## Seconds of swarming left; 0 when it is not swarming.
var swarm_left_s: float = 0.0
## The player who stirred it most in the last tick that anyone did.
var stirrer: PlayerBody = null
## The creatures it called that are still out.
var called: Array[Node2D] = []

var _last: Dictionary[int, Vector2] = {}
var _heard: float = 0.0
var _home_left_s: float = 0.0


## The meter per second a player moving as `move` adds right beside a creature with `rules`.
static func gain_of(rules: StirData, move: MovementStep.Move) -> float:
	match move:
		MovementStep.Move.WALK:
			return rules.walk_gain_s
		MovementStep.Move.RUN:
			return rules.run_gain_s
		MovementStep.Move.SWIM:
			return rules.swim_gain_s
	return 0.0


## The step a meter of `value` stands at.
static func level_of(rules: StirData, value: float) -> Level:
	if value >= 1.0:
		return Level.SWARM
	if value >= rules.alert_at:
		return Level.ALERT
	if value >= rules.rustle_at:
		return Level.RUSTLE
	return Level.CALM


## A noise of `radius_tiles` was made at `position` (px) on the world's bus.
func hear(creature: Creature, position: Vector2, radius_tiles: float, source: StringName) -> void:
	var rules: StirData = creature.data.stir
	if rules == null or OWN_SOURCES.has(source):
		return
	if position.distance_to(creature.position) <= radius_tiles * CreatureNav.TILE:
		_heard += rules.noise_gain


## One host tick of `delta` seconds.
func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var rules: StirData = creature.data.stir
	_collect(delta)
	if (creature.brain != null and not creature.brain.can_stir(creature)) or (rules.only_asleep and not creature.asleep):
		_reset(creature)
		return
	if swarm_left_s > 0.0:
		swarm_left_s -= delta
		_watch(world)
		# What it hears while swarming is not saved up: the meter starts again from 0.
		_heard = 0.0
		if swarm_left_s <= 0.0:
			meter = 0.0
			_send_home()
		_show(creature, Level.SWARM if swarm_left_s > 0.0 else Level.CALM)
		return
	var best: float = 0.0
	var reach_px: float = rules.radius_tiles * CreatureNav.TILE
	for body: PlayerBody in world.players():
		var key: int = body.get_instance_id()
		var at: Vector2 = body.global_position
		var moved: bool = _last.has(key) and at.distance_to(_last[key]) > STILL_PX
		_last[key] = at
		var gap: float = at.distance_to(creature.position)
		if not moved or gap > reach_px or reach_px <= 0.0:
			continue
		# cada-oficio-cumple: the steps of someone who makes less noise stir it that much less.
		var gain: float = gain_of(rules, body.movement_state) * Pelea.noise_factor(body) * (1.0 - gap / reach_px)
		meter += gain * delta
		if gain > best:
			best = gain
			stirrer = body
	meter = clampf(maxf(meter - rules.calm_per_s * delta, 0.0) + _heard, 0.0, 1.0)
	_heard = 0.0
	if creature.asleep:
		# A sleeper never swarms: enough noise wakes it, and it starts from the alert step.
		if meter >= rules.alert_at:
			creature.wake()
			meter = minf(meter, rules.alert_at)
		_show(creature, level_of(rules, minf(meter, 0.999)))
		return
	if meter >= 1.0:
		_swarm(creature, world)
		_show(creature, Level.SWARM)
		return
	_show(creature, level_of(rules, meter))


## Host: the creature is gone or quiet for good; the ones it called go home.
func stand_down() -> void:
	swarm_left_s = 0.0
	meter = 0.0
	_send_home()


func _show(creature: Creature, now: Level) -> void:
	level = now
	creature.stir_level = now


func _reset(creature: Creature) -> void:
	if swarm_left_s > 0.0 or meter > 0.0:
		stand_down()
	_heard = 0.0
	_show(creature, Level.CALM)


# It swarms: its noise goes out and its creatures come out at whoever stirred it.
func _swarm(creature: Creature, world: CreatureWorld) -> void:
	var rules: StirData = creature.data.stir
	swarms += 1
	swarm_left_s = rules.swarm_s
	meter = 1.0
	if rules.swarm_noise_tiles > 0.0:
		noises += 1
		if is_instance_valid(world.events):
			world.events.make_noise(creature.position, rules.swarm_noise_tiles, SOURCE)
	if rules.swarm_creature_id.is_empty() or rules.swarm_count <= 0 or not world.can_spawn():
		return
	var quarry: PlayerBody = stirrer if is_instance_valid(stirrer) else null
	for made: Creature in call_out(creature.position, rules.swarm_creature_id, rules.swarm_count - _out(), quarry, world):
		called.append(made)


## Host: brings `count` creatures of `id` out on the dry cells round `at` (px), home there, going
## for `quarry`. A raider (NightRaid) is released at once. Returns the ones that came out.
static func call_out(at: Vector2, id: StringName, count: int, quarry: PlayerBody, world: CreatureWorld) -> Array[Creature]:
	var out: Array[Creature] = []
	var data: CreatureData = world.creature_data(id)
	if data == null or count <= 0 or not world.can_spawn():
		return out
	var spots: Array[Vector2] = ring(at, world)
	for index: int in count:
		var made: Creature = world.spawn_creature(data, spots[index % spots.size()])
		if made == null:
			continue
		made.world = world
		made.nest = at
		var raider := made.brain as NightRaid
		if raider != null:
			raider.quarry = quarry
			raider.release()
		out.append(made)
	return out


## The dry cells round `at` (px) in reading order, nearest ring first; `at` itself when it has none.
static func ring(at: Vector2, world: CreatureWorld) -> Array[Vector2]:
	var home: Vector2i = CreatureNav.cell_of(at)
	var dry: AStarGrid2D = world.nav.dry()
	var spots: Array[Vector2] = []
	for reach: int in range(1, RING_TILES + 1):
		for dy: int in range(-reach, reach + 1):
			for dx: int in range(-reach, reach + 1):
				if maxi(absi(dx), absi(dy)) != reach:
					continue
				var cell := home + Vector2i(dx, dy)
				if CreatureNav.is_open(dry, cell):
					spots.append(CreatureNav.center_of(cell))
	if spots.is_empty():
		spots.append(at)
	return spots


## Host: `raiders` are called home (a NightRaid walks back; anything else stays as it is).
static func send_home(raiders: Array[Node2D]) -> void:
	for node: Node2D in raiders:
		if not is_instance_valid(node):
			continue
		var raider := (node as Creature).brain as NightRaid
		if raider != null:
			raider.call_home()


## Host: removes the raiders of `raiders` that got home (all of them with `force`) and returns the
## ones still out. Creatures that are not raiders (a colony's gulls) stay out for as long as they
## live and are never removed here.
static func collect(raiders: Array[Node2D], force: bool = false) -> Array[Node2D]:
	var left: Array[Node2D] = []
	for node: Node2D in raiders:
		if not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		var raider := (node as Creature).brain as NightRaid
		if raider != null and (raider.gone or force):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.queue_free()
			continue
		left.append(node)
	return left


func _out() -> int:
	var count: int = 0
	for node: Node2D in called:
		if is_instance_valid(node) and not node.is_queued_for_deletion():
			count += 1
	return count


# While it swarms, a called raider with no quarry left goes for whoever stirs it now.
func _watch(world: CreatureWorld) -> void:
	if not is_instance_valid(stirrer) or not world.players().has(stirrer):
		stirrer = null


func _send_home() -> void:
	send_home(called)
	_home_left_s = HOME_MAX_S


func _collect(delta: float) -> void:
	if called.is_empty():
		return
	var force: bool = false
	if swarm_left_s <= 0.0:
		_home_left_s -= delta
		force = _home_left_s <= 0.0
	called = collect(called, force)
