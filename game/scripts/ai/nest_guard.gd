class_name NestGuard
extends CreatureBrain
## El Viejo, the old crocodile, the mangrove chain's boss (el-viejo; BESTIARY "Old crocodile
## (mangrove boss)"). It lies sunk by its nest (the skiff it nests on) and guards it:
## - GUARD: only its eyes show. Anyone within its attack range, creeping or not (a nest is watched,
##   not hunted), makes it RISE.
## - RISE: the jaws come up over the data's `windup_s` (the tell, the time to step back). Then it
##   LUNGEs: the data's damage and bleeding to its quarry if still in reach, else it bites the air.
## - SINK: it sinks back for the data's `retreat_time_s` and will not rise again until that is over.
## - HUNT: once each dusk it leaves the nest for HUNT_S: the nest is unguarded, the window to work
##   the skiff. Then it swims back.
## - Six landed hits (any weapon, any party size) DRIVE it OFF the nest for DRIVE_OFF_S. A hit only
##   counts while it is up (rising, lunging or sinking): sunk, a hit makes it rise at the striker.
## - Five cooked crabs fed to it (its ITEM_FED counter, CALM) and it sleeps through the night.
## It is killable, slowly (its data's health), and drops what its data says.
##
## Borrowed (el-viejo design.md): Brogue CE's bog monster (sunk, it only shows itself to strike) and
## Don't Starve Together's bosses that leave rather than die and take a tribute.

enum State {
	GUARD,
	RISE,
	SINK,
	HUNT,
	RETURN,
	DRIVEN_OFF,
}

## Landed hits that drive it off its nest.
const HITS_TO_DRIVE_OFF: int = 6
## Seconds it stays off its nest once driven off.
const DRIVE_OFF_S: float = 120.0
## Seconds of its dusk hunt away from the nest.
const HUNT_S: float = 90.0
## How far it swims from its nest to hunt or when driven off, in tiles.
const AWAY_TILES: float = 8.0
## Close enough to its nest to lie down again, in px.
const HOME_PX: float = 2.0
## Fallback windup when its data has none.
const DEFAULT_WINDUP_S: float = 1.0
## Seconds the lunge is drawn before it sinks (the minimum sink).
const LUNGE_SHOW_S: float = 0.4
## Where it may swim: water, brackish and mangrove roots.
const SWIMS: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH, DataEnums.Terrain.MANGROVE]

## Lunges that landed (tests read them).
var lunges: int = 0
## Hits landed since it last lay down at its nest.
var hits: int = 0
## Times it was driven off (tests and the codex read them).
var drive_offs: int = 0
## Cooked crabs eaten toward its sleep.
var fed_count: int = 0
## Who it rises at.
var quarry: PlayerBody = null

var _rise_s: float = 0.0
var _left_s: float = 0.0
var _away: Vector2 = Vector2.RIGHT
## The dusk it last hunted on (WorldEvents day number, or a count when there is none).
var _hunted_dusk: bool = false


func names() -> Array[StringName]:
	return [&"GUARD", &"RISE", &"SINK", &"HUNT", &"RETURN", &"DRIVEN_OFF"]


func shown_state(state_id: int, windup: float) -> int:
	return State.SINK if state_id == State.RISE and windup >= 1.0 else state_id


func can_stand(_creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return SWIMS.has(world.terrain.terrain_at(CreatureNav.cell_of(position)))


## Whether it guards its nest now (lying there, rising, lunging or sinking back), awake.
func guarding(creature: Creature) -> bool:
	return not creature.asleep and not creature.slain and (state == State.GUARD or state == State.RISE or state == State.SINK)


## Seconds left away from the nest (hunting or driven off), else 0.
func away_left_s() -> float:
	return _left_s if state == State.HUNT or state == State.DRIVEN_OFF else 0.0


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_watch_dusk(creature, world)
	match state:
		State.GUARD:
			var near := _nearest_in_reach(creature, world)
			if near != null:
				_begin_rise(creature, near)
		State.RISE:
			_rise_s += delta
			var windup_s: float = _windup_s(creature)
			creature.windup = clampf(_rise_s / windup_s, 0.0, 1.0)
			if quarry != null and is_instance_valid(quarry) and quarry.global_position != creature.position:
				creature.facing = (quarry.global_position - creature.position).normalized()
			if _rise_s >= windup_s + world.line_wait_s(quarry):
				_lunge(creature, world)
		State.SINK:
			_left_s -= delta
			if _left_s <= 0.0:
				quarry = null
				enter(State.GUARD)
		State.HUNT, State.DRIVEN_OFF:
			_left_s -= delta
			step_toward(creature, world, creature.nest + _away * AWAY_TILES * CreatureNav.TILE, creature.data.speed_tiles_s, delta)
			if _left_s <= 0.0:
				enter(State.RETURN)
		State.RETURN:
			step_toward(creature, world, creature.nest, creature.data.speed_tiles_s, delta)
			if creature.position.distance_to(creature.nest) <= HOME_PX:
				creature.position = creature.nest
				_lie_down()


func is_after_someone() -> bool:
	return chase_target != null or quarry != null


## la-pelea: sunk, a hit makes it rise at the striker; up, a hit counts toward the drive-off.
func on_struck(creature: Creature, _world: CreatureWorld, by: PlayerBody) -> void:
	if state == State.DRIVEN_OFF:
		return
	if state == State.GUARD:
		if by != null:
			_begin_rise(creature, by)
		return
	hits += 1
	if hits >= HITS_TO_DRIVE_OFF:
		drive_off(creature, by.global_position if by != null else creature.position + Vector2.LEFT)


## Feeding (CALM): one cooked crab more; at the counter's count it sleeps for the counter's time.
func fed(creature: Creature, _by: PlayerBody, counter: CreatureCounterData) -> bool:
	if creature.asleep or creature.slain or state == State.DRIVEN_OFF:
		return false
	fed_count += 1
	if fed_count >= maxi(counter.count, 1):
		fed_count = 0
		creature.windup = 0.0
		quarry = null
		creature.sleep_for(counter.duration_s)
		if state != State.GUARD:
			creature.position = creature.nest if state == State.RISE or state == State.SINK else creature.position
			enter(State.RETURN if state == State.HUNT else State.GUARD)
	return true


## Host: sends it off its nest, away from `from`, for DRIVE_OFF_S.
func drive_off(creature: Creature, from: Vector2) -> void:
	drive_offs += 1
	hits = 0
	quarry = null
	creature.windup = 0.0
	_away = (creature.nest - from).normalized() if creature.nest != from else Vector2.RIGHT
	_left_s = DRIVE_OFF_S
	enter(State.DRIVEN_OFF)
	var session := CoopSession.of(creature)
	if session != null:
		session.tell_feat(&"drive_off_el_viejo")


## Host: it leaves its nest to hunt for HUNT_S (once a dusk; tests call it directly).
func go_hunting(creature: Creature) -> void:
	if creature.asleep or creature.slain or state == State.DRIVEN_OFF or state == State.HUNT:
		return
	quarry = null
	creature.windup = 0.0
	creature.position = creature.nest if state != State.RETURN else creature.position
	_away = Vector2.from_angle(float(hash(String(creature.name)) & 0xff) / 256.0 * TAU)
	_left_s = HUNT_S
	enter(State.HUNT)


# Once each dusk, it goes hunting; the flag clears when dusk is over.
func _watch_dusk(creature: Creature, world: CreatureWorld) -> void:
	if world.phase != DataEnums.DayPhase.DUSK:
		_hunted_dusk = false
		return
	if _hunted_dusk:
		return
	_hunted_dusk = true
	go_hunting(creature)


func _lie_down() -> void:
	hits = 0
	quarry = null
	enter(State.GUARD)


func _begin_rise(creature: Creature, at: PlayerBody) -> void:
	quarry = at
	_rise_s = 0.0
	creature.windup = 0.0
	enter(State.RISE)


func _lunge(creature: Creature, world: CreatureWorld) -> void:
	creature.windup = 0.0
	if quarry != null and is_instance_valid(quarry) and _in_reach(creature, quarry) and world.players().has(quarry):
		world.strike(quarry, creature.data)
		lunges += 1
	_left_s = maxf(creature.data.retreat_time_s, LUNGE_SHOW_S)
	enter(State.SINK)


func _windup_s(creature: Creature) -> float:
	return creature.data.windup_s if creature.data.windup_s > 0.0 else DEFAULT_WINDUP_S


# The nearest player in its reach of the nest.
func _nearest_in_reach(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var best: PlayerBody = null
	var best_px: float = INF
	for body: PlayerBody in world.players():
		var gap: float = body.global_position.distance_to(creature.position)
		if _in_reach(creature, body) and gap < best_px:
			best = body
			best_px = gap
	return best


func _in_reach(creature: Creature, body: PlayerBody) -> bool:
	return body.global_position.distance_to(creature.position) <= creature.data.attack_range_tiles * CreatureNav.TILE
