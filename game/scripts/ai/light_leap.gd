class_name LightLeap
extends CreatureBrain
## la-fauna-del-cruce (BESTIARY #22, the needlefish): it rides a crossing at night. It LURKs at its
## station off the vessel's side. For every minute (ROLL_S) the raft's stove burns aboard it rolls
## `attack_chance_per_min`; a hit sends it in a LEAP at the fire for `windup_s`, and at the end of
## it the rider aboard or tied nearest the fire, if within FIRE_REACH_TILES of it, takes `damage`.
## Then it lurks again. detalles-de-la-fauna: while a rider aboard holds a lit light (a torch, the
## chismosa) farther than FIRE_REACH_TILES from the fire, the leap goes at that light instead, passes
## over the rail and hits nobody. With day come (a phase not in its `active_phases`) it is GONE within
## LEAVE_S. No fire aboard at night is the counter. It never touches the vessel. Off a crossing it
## does nothing.

enum State {
	LURK,
	LEAP,
	GONE,
}

## The fire burns this long for each roll.
const ROLL_S: float = 60.0
## The rider it hits must stand this close to the fire.
const FIRE_REACH_TILES: float = 1.5
const LEAVE_S: float = 3.0
const EPSILON_S: float = 0.0001

## How many rolls it has taken and how many leaps landed on a rider (tests read them).
var rolls: int = 0
var hits: int = 0
## How many leaps a light held away from the fire drew off.
var decoyed: int = 0
var _to: Vector2 = Vector2.ZERO
var _drawn_off: bool = false
var _lit_s: float = 0.0
var _leap_s: float = 0.0
var _gone_s: float = 0.0
var _from: Vector2 = Vector2.ZERO


func names() -> Array[StringName]:
	return [&"LURK", &"LEAP", &"GONE"]


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var crossing: Crossing = world.crossing
	if crossing == null:
		return
	if history.is_empty():
		enter(State.LURK)
	if state != State.GONE and not creature.data.active_phases.is_empty() and not creature.data.active_phases.has(WeatherManager.phase()):
		_gone_s = 0.0
		enter(State.GONE)
	match state:
		State.LURK:
			step_toward(creature, world, creature.nest, creature.data.speed_tiles_s, delta)
			if not fire_lit(crossing):
				return
			_lit_s += delta
			while _lit_s + EPSILON_S >= (rolls + 1) * ROLL_S:
				rolls += 1
				if world.rng.randf() < creature.data.attack_chance_per_min:
					_from = creature.position
					_leap_s = 0.0
					var bearer := decoy(crossing, world)
					_drawn_off = bearer != null
					_to = bearer.global_position if _drawn_off else fire_spot(crossing)
					enter(State.LEAP)
					break
		State.LEAP:
			_leap_s += delta
			var tell_s: float = maxf(creature.data.windup_s, EPSILON_S)
			var t: float = clampf(_leap_s / tell_s, 0.0, 1.0)
			creature.position = _from.lerp(_to if _drawn_off else fire_spot(crossing), t)
			creature.windup = t
			# lo-esquivaste: it is at the fire, and whom it hits is known once the line of the one beside it has
			# had its time.
			var line_s: float = 0.0 if _drawn_off or t < 1.0 else world.line_wait_s(target(crossing, world))
			if _leap_s + EPSILON_S >= tell_s + line_s:
				if _drawn_off:
					decoyed += 1
				else:
					_land(creature, world)
				enter(State.LURK)
		State.GONE:
			_gone_s += delta
			var away: Vector2 = creature.nest + Vector2(signf(creature.nest.x - crossing.deck_center().x), 0.0) * 6.0 * CreatureNav.TILE
			if not step_toward(creature, world, away, creature.data.speed_tiles_s, delta) or _gone_s >= LEAVE_S:
				creature.queue_free()


## Whether the raft's stove is aboard and burning on a vessel still afloat.
static func fire_lit(crossing: Crossing) -> bool:
	return crossing.stove != null and crossing.stove.aboard and crossing.stove.lit and crossing.integrity.intact()


## Where the fire is: the stove's point, or the deck's middle without one.
static func fire_spot(crossing: Crossing) -> Vector2:
	var point: Node2D = crossing.stove.point if crossing.stove != null else null
	return point.global_position if is_instance_valid(point) else crossing.deck_center()


## The rider aboard or tied nearest the fire, within FIRE_REACH_TILES of it; null with none.
static func target(crossing: Crossing, world: CreatureWorld) -> PlayerBody:
	var spot: Vector2 = fire_spot(crossing)
	var best: PlayerBody = null
	var best_d: float = FIRE_REACH_TILES * CreatureNav.TILE
	for body: PlayerBody in world.players():
		var rider_state: Crossing.Rider = crossing.rider_state(crossing.peer_of(body))
		if rider_state != Crossing.Rider.ABOARD and rider_state != Crossing.Rider.TIED:
			continue
		var d: float = body.global_position.distance_to(spot)
		if d <= best_d:
			best_d = d
			best = body
	return best


## detalles-de-la-fauna: the rider aboard or tied who holds a lit light away from the fire, more than
## FIRE_REACH_TILES from it (the farthest when several do); null with none.
static func decoy(crossing: Crossing, world: CreatureWorld) -> PlayerBody:
	var lights := LightKeeper.of(crossing.session())
	if lights == null:
		return null
	var spot: Vector2 = fire_spot(crossing)
	var best: PlayerBody = null
	var best_d: float = FIRE_REACH_TILES * CreatureNav.TILE
	for body: PlayerBody in world.players():
		var rider_state: Crossing.Rider = crossing.rider_state(crossing.peer_of(body))
		if rider_state != Crossing.Rider.ABOARD and rider_state != Crossing.Rider.TIED:
			continue
		var d: float = body.global_position.distance_to(spot)
		if d > best_d and lights.carried_kind(body) != null:
			best_d = d
			best = body
	return best


func _land(creature: Creature, world: CreatureWorld) -> void:
	if not fire_lit(world.crossing):
		return
	var body := target(world.crossing, world)
	if body == null:
		return
	hits += 1
	world.pinch(body, creature.data)
