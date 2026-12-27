class_name Ambient
extends CreatureBrain
## The harmless visitors' machine (creature-perch-ride "Ambient visits"; the songbird, the booby,
## the sperm whale and the pelican): ARRIVE at its station (its `nest`: a slot by the deck on a
## crossing, its spawn spot on an island), STAY, then LEAVE. Its sighting effects reach each
## player who sees it while it stays. It leaves when a CONDITION_HOLDS counter that answers FLEE or
## REMOVE holds for any player (the booby in a squall), when its stay time (`circle_time_s.x`)
## is up, or with its crossing (which frees it). It never attacks, steals, touches the vessel or
## answers a shoo. el-pajarito-y-el-bobo: a NOISE counter that answers FLEE or REMOVE sends it off
## when a noise on the session's bus reaches it (it lies within the noise's radius, and the radius is
## at least the counter's `min_noise_radius_tiles`): the songbird that flies off at any noise.

enum State {
	ARRIVE,
	STAY,
	LEAVE,
}

## Gone this long after it starts to leave, wherever it is.
const LEAVE_S: float = 5.0
## Off an island it flies this many tiles away before it is gone.
const ISLAND_EXIT_TILES: float = 10.0
## por-donde-viene-la-ola: off a crossing it flies this many tiles past its sea's edge, which lies well inside the
## picture at the sides: out of anybody's picture, a wide phone's too, before it is gone.
const SEA_EXIT_TILES: float = 14.0

var _stay_s: float = 0.0
var _leave_s: float = 0.0
var _exit: Vector2 = Vector2.ZERO
## el-pajarito-y-el-bobo: a noise that reached it, heard since it came.
var heard: bool = false
var _listening: bool = false
var _creature: Creature = null
var _world: CreatureWorld = null


func names() -> Array[StringName]:
	return [&"ARRIVE", &"STAY", &"LEAVE"]


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if history.is_empty():
		enter(State.ARRIVE)
	if not _listening:
		_listen(creature, world)
	match state:
		State.ARRIVE:
			if _must_leave(creature, world):
				_begin_leave(creature, world)
			elif not step_toward(creature, world, creature.nest, creature.data.speed_tiles_s, delta):
				enter(State.STAY)
				Sightings.see(creature, world)
		State.STAY:
			_stay_s += delta
			Sightings.see(creature, world)
			var stay_limit_s: float = creature.data.circle_time_s.x
			if _must_leave(creature, world) or (stay_limit_s > 0.0 and _stay_s >= stay_limit_s):
				_begin_leave(creature, world)
		State.LEAVE:
			_leave_s += delta
			if not step_toward(creature, world, _exit, creature.data.speed_tiles_s, delta) or _leave_s >= LEAVE_S:
				creature.queue_free()


# A noise heard, or a flee or remove counter whose conditions hold for any player it can see.
func _must_leave(creature: Creature, world: CreatureWorld) -> bool:
	if heard:
		return true
	for counter: CreatureCounterData in creature.data.counters:
		if counter.trigger != CreatureCounterData.Trigger.CONDITION_HOLDS or counter.conditions.is_empty():
			continue
		if counter.response != CreatureCounterData.Response.FLEE and counter.response != CreatureCounterData.Response.REMOVE:
			continue
		for body: PlayerBody in world.players():
			if ConditionCheck.all_hold(counter.conditions, body):
				return true
	return false


func _begin_leave(creature: Creature, world: CreatureWorld) -> void:
	_exit = _exit_point(creature, world)
	enter(State.LEAVE)


# Past the nearest edge of the crossing's sea, or a spot well away from the island's.
func _exit_point(creature: Creature, world: CreatureWorld) -> Vector2:
	if world.crossing == null:
		return creature.position + Vector2.UP * ISLAND_EXIT_TILES * CreatureNav.TILE
	var sea := world.crossing.sea_rect()
	var at := creature.position
	var exits: Array[Vector2] = [Vector2(sea.position.x, at.y), Vector2(sea.end.x, at.y), Vector2(at.x, sea.position.y), Vector2(at.x, sea.end.y)]
	var best: Vector2 = exits[0]
	for exit: Vector2 in exits:
		if at.distance_to(exit) < at.distance_to(best):
			best = exit
	return best + (best - at).normalized() * SEA_EXIT_TILES * CreatureNav.TILE


## el-pajarito-y-el-bobo: the data's NOISE counter that answers FLEE or REMOVE, or null.
static func noise_counter(data: CreatureData) -> CreatureCounterData:
	if data == null:
		return null
	for counter: CreatureCounterData in data.counters:
		if counter == null or counter.trigger != CreatureCounterData.Trigger.NOISE:
			continue
		if counter.response == CreatureCounterData.Response.FLEE or counter.response == CreatureCounterData.Response.REMOVE:
			return counter
	return null


# Host: listens to the session's noise bus once, if it has a noise counter and the world a bus.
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


# Host: a noise of `radius_tiles` made at `at` that reaches it is heard; the next tick it leaves.
func _on_noise(at: Vector2, radius_tiles: float, _source: StringName) -> void:
	if _creature == null or not is_instance_valid(_creature) or not _creature.is_inside_tree():
		return
	var counter := noise_counter(_creature.data)
	if counter == null or radius_tiles < counter.min_noise_radius_tiles:
		return
	if at.distance_to(_creature.position) > radius_tiles * CreatureNav.TILE:
		return
	heard = true
