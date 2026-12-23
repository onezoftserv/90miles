class_name EscortStrike
extends CreatureBrain
## la-fauna-del-cruce (BESTIARY #24, the hammerhead): it follows a vessel for the whole crossing.
## It ESCORTs round the deck, ESCORT_TILES out. When a rider is in the water it STALKs them,
## circling close; if they are still in the water when `circle_time_s.x` is up it STRIKEs them for
## `damage` and bleeding (lo-esquivaste: once the line of a friend has had its time, if they are in the
## water still), then RETREATs to its escort for `retreat_time_s` and ignores the water
## meanwhile. A rider back aboard before the strike is let be. Its fin rises (`windup`) through the
## last `windup_s` of a stalk. Nobody falling in is the counter. It never touches the vessel. Off a
## crossing it does nothing.

enum State {
	ESCORT,
	STALK,
	STRIKE,
	RETREAT,
}

const ESCORT_TILES: float = 4.5
const STALK_TILES: float = 1.5
## How long the strike is shown before it turns away.
const STRIKE_S: float = 0.5
const EPSILON_S: float = 0.0001

## The rider it stalks; null otherwise.
var prey: PlayerBody = null
## How many strikes it has made (tests read it).
var strikes: int = 0
var _stalk_s: float = 0.0
var _strike_s: float = 0.0
var _struck: bool = false
var _retreat_s: float = 0.0
var _angle: float = 0.0


func names() -> Array[StringName]:
	return [&"ESCORT", &"STALK", &"STRIKE", &"RETREAT"]


func is_after_someone() -> bool:
	return chase_target != null or prey != null


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var crossing: Crossing = world.crossing
	if crossing == null:
		return
	if history.is_empty():
		enter(State.ESCORT)
	match state:
		State.ESCORT:
			_orbit(creature, world, crossing.deck_center(), ESCORT_TILES, delta)
			var found := swimmer(world)
			if found != null:
				prey = found
				_stalk_s = 0.0
				enter(State.STALK)
		State.STALK:
			if not _in_water(world, prey):
				prey = null
				enter(State.ESCORT)
				return
			_stalk_s += delta
			_orbit(creature, world, prey.global_position, STALK_TILES, delta)
			var strike_at_s: float = creature.data.circle_time_s.x
			var tell_s: float = creature.data.windup_s
			creature.windup = clampf((_stalk_s - (strike_at_s - tell_s)) / tell_s, 0.0, 1.0) if tell_s > 0.0 else 0.0
			if _stalk_s + EPSILON_S >= strike_at_s:
				creature.position = prey.global_position
				_strike_s = 0.0
				_struck = false
				enter(State.STRIKE)
				_bite(creature, world)
		State.STRIKE:
			_strike_s += delta
			_bite(creature, world)
			if _strike_s + EPSILON_S >= STRIKE_S:
				prey = null
				_retreat_s = 0.0
				enter(State.RETREAT)
		State.RETREAT:
			_retreat_s += delta
			_orbit(creature, world, crossing.deck_center(), ESCORT_TILES, delta)
			if _retreat_s + EPSILON_S >= creature.data.retreat_time_s:
				enter(State.ESCORT)


func _bite(creature: Creature, world: CreatureWorld) -> void:
	if _struck:
		return
	if _strike_s < world.line_wait_s(prey):
		creature.windup = 1.0
		return
	_struck = true
	if _in_water(world, prey):
		strikes += 1
		world.strike(prey, creature.data)


## The first living rider in the water, in the crossing's order; null with none.
static func swimmer(world: CreatureWorld) -> PlayerBody:
	for body: PlayerBody in world.players():
		if world.rider_state(body) == Crossing.Rider.IN_WATER:
			return body
	return null


# `body` may be one that is gone.
func _in_water(world: CreatureWorld, body: Variant) -> bool:
	return is_instance_valid(body) and CoopSession.is_alive(body) and world.rider_state(body) == Crossing.Rider.IN_WATER


# Swims round `center` at its speed, `radius_tiles` out.
func _orbit(creature: Creature, world: CreatureWorld, center: Vector2, radius_tiles: float, delta: float) -> void:
	var radius_px: float = radius_tiles * CreatureNav.TILE
	var speed_px: float = creature.data.speed_tiles_s * CreatureNav.TILE
	_angle = fposmod(_angle + speed_px / radius_px * delta, TAU)
	step_toward(creature, world, center + Vector2.from_angle(_angle) * radius_px, creature.data.speed_tiles_s, delta)
