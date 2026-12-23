class_name DriftTrap
extends CreatureBrain
## A drifting hazard in the water (la-aguaviva: the Portuguese man o' war). It DRIFTs slowly
## through water only, its heading wandering and turning back off the shore, never more than its
## leash from where it spawned. A player in the water (wading or swimming) who touches it is STUNG:
## the data's damage and the STUNG status (thirst drains faster for a while). Then it RESTs, its
## tentacles drawn in, for `retreat_time_s`, so the stung player can get away. It never chases.
## Struck, it is pushed away from the striker; struck with a bare hand, it stings the striker too.
##
## el-agua-mala-en-la-orilla: when its data drifts with the wind, a weather that carries loose things
## (`WeatherData.unsteered_drift`, the trade wind's) pushes it that way at up to WIND_FACTOR times its
## own pace, twice as far from home, so it gathers on the lee shore. When the tide leaves its cell dry
## it lies BEACHED: it does not move, and a bare foot on it is stung as in the water, unless its data's
## counter (tire sandals) holds. The next tide takes it off.
##
## Borrowed (la-aguaviva design.md): Don't Starve Together's jellyfish (drifts, stings on touch, hurts
## the bare hand that grabs it) and the floor traps of SPD and Brogue, here moving.

enum State {
	DRIFT,
	REST,
	BEACHED,
}

## The heading turns by up to this many radians a second as it wanders.
const WANDER_RAD_S: float = 0.6
## Default drift speed when its data has none, tiles a second.
const DEFAULT_SPEED: float = 0.35
## Turned back towards its spawn beyond this many tiles when its data has no leash.
const DEFAULT_LEASH_TILES: float = 6.0
## A touch: a player this many tiles away or closer.
const DEFAULT_TOUCH_TILES: float = 0.6
## How far a strike pushes its heading: it drifts straight away for this long.
const PUSH_S: float = 2.0
## The push speed, as a factor of its drift speed.
const PUSH_FACTOR: float = 4.0

## In a wind it goes this many times its own pace, and this many times its leash from home.
const WIND_FACTOR: float = 2.0
const WIND_LEASH: float = 2.0

## Where it is drifting, a unit vector.
var heading: Vector2 = Vector2.RIGHT
## How many stings it has given (tests read it).
var stings: int = 0

var _clock_s: float = 0.0
var _rest_left_s: float = 0.0
var _push_left_s: float = 0.0
var _seeded: bool = false


func names() -> Array[StringName]:
	return [&"DRIFT", &"REST", &"BEACHED"]


## Water only: it never goes ashore by itself. The tide does that (TideKeeper leaves it where it lies).
func can_stand(_creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return world.in_water(position)


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_seed(creature)
	_clock_s += delta
	if not world.in_water(creature.position):
		_lie(creature, world, delta)
		return
	if state == State.BEACHED:
		enter(State.DRIFT)
	_drift(creature, world, delta)
	match state:
		State.DRIFT:
			var touched := touching(creature, world)
			if touched != null:
				sting(creature, world, touched)
		State.REST:
			_rest_left_s -= delta
			if _rest_left_s <= 0.0:
				enter(State.DRIFT)


# On the sand: it lies still. Whoever steps on it is stung, then it keeps the rest's pause.
func _lie(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_rest_left_s = maxf(_rest_left_s - delta, 0.0)
	if state != State.BEACHED:
		enter(State.BEACHED)
	if _rest_left_s > 0.0:
		return
	var touched := touching(creature, world)
	if touched == null or CreatureWorld.wears_negator(creature.data, touched):
		return
	world.sting(touched, creature.data)
	stings += 1
	_rest_left_s = maxf(creature.data.retreat_time_s, 0.5)


## The player who touches it now, nearest first, or null: one in the water, or while it lies beached
## one on the same dry ground.
func touching(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var reach_px: float = _touch_tiles(creature) * CreatureNav.TILE
	var best: PlayerBody = null
	var best_px: float = INF
	for body: PlayerBody in world.players():
		if body.meters.dead:
			continue
		if state != State.BEACHED and not (world.in_water(body.global_position) or CreatureWorld.is_swimming(body)):
			continue
		var gap: float = body.global_position.distance_to(creature.position)
		if gap <= reach_px and gap < best_px:
			best = body
			best_px = gap
	return best


## Stings `body` and rests.
func sting(creature: Creature, world: CreatureWorld, body: PlayerBody) -> void:
	world.sting(body, creature.data)
	stings += 1
	_rest_left_s = maxf(creature.data.retreat_time_s, 0.5)
	if body.global_position != creature.position:
		creature.facing = (body.global_position - creature.position).normalized()
	enter(State.REST)


## la-pelea: a hit pushes it away from the striker; a bare hand is stung for it.
func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	if by == null or not is_instance_valid(by):
		return
	_seed(creature)
	var away: Vector2 = creature.position - by.global_position
	if away.length() > 0.001:
		heading = away.normalized()
		_push_left_s = PUSH_S
	if Pelea.weapon_of(by) == null and not by.meters.dead:
		if state == State.BEACHED:
			world.sting(by, creature.data)
			stings += 1
		else:
			sting(creature, world, by)


## lo-armado-cumple: one blow kills it (2 health), and a bare hand is stung for that blow as for any.
func on_killed(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	if by == null or not is_instance_valid(by) or Pelea.weapon_of(by) != null or by.meters.dead:
		return
	world.sting(by, creature.data)
	stings += 1


## Seconds left of its rest (0 while drifting).
func rest_left_s() -> float:
	return _rest_left_s if state == State.REST else 0.0


func _drift(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var wind: Vector2 = _wind(creature, world)
	var speed: float = creature.data.speed_tiles_s if creature.data.speed_tiles_s > 0.0 else DEFAULT_SPEED
	if _push_left_s > 0.0:
		_push_left_s -= delta
		speed *= PUSH_FACTOR
	else:
		# A slow wander: the heading turns one way, then the other, at its own pace. The pace comes
		# from the creature's name (the session's spawn serial, the same every run of a seed), never
		# from its object id, which shifts with anything else created first.
		var turn: float = sin(_clock_s * 0.37 + float(absi(String(creature.name).hash()) % 97)) * WANDER_RAD_S * delta
		heading = heading.rotated(turn)
		var leash_px: float = (creature.data.leash_tiles if creature.data.leash_tiles > 0.0 else DEFAULT_LEASH_TILES) * CreatureNav.TILE
		if not wind.is_zero_approx():
			leash_px *= WIND_LEASH
			# The wind wins over the wander: it comes round to blow with it.
			heading = heading.slerp(wind, minf(WANDER_RAD_S * delta, 1.0)).normalized() if heading.dot(wind) > -0.99 else heading.rotated(WANDER_RAD_S * delta)
		if creature.position.distance_to(creature.nest) > leash_px:
			heading = (creature.nest - creature.position).normalized()
	var step: Vector2 = heading * speed + (wind * speed * (WIND_FACTOR - 1.0) if _push_left_s <= 0.0 else Vector2.ZERO)
	var next: Vector2 = creature.position + step * CreatureNav.TILE * delta
	if can_stand(creature, world, next):
		creature.position = next
		return
	# Off the water: turn back the way it came, a little aside, and try again next tick.
	heading = (-heading).rotated(0.7 if int(_clock_s) % 2 == 0 else -0.7)
	_push_left_s = 0.0


# Which way the weather carries it now, a unit vector, or zero.
func _wind(creature: Creature, world: CreatureWorld) -> Vector2:
	var weather: WeatherData = world.weather()
	if not creature.data.drifts_with_wind or weather == null:
		return Vector2.ZERO
	return weather.unsteered_drift.normalized()


func _touch_tiles(creature: Creature) -> float:
	return creature.data.attack_range_tiles if creature.data.attack_range_tiles > 0.0 else DEFAULT_TOUCH_TILES


func _seed(creature: Creature) -> void:
	if _seeded:
		return
	_seeded = true
	var turn: float = float(hash(String(creature.name)) & 0xff) / 256.0 * TAU
	heading = Vector2.from_angle(turn)
