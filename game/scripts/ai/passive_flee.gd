class_name PassiveFlee
extends CreatureBrain
## A shy animal that never attacks (el-rastro: the hutía). IDLE where it is until it notices a
## player: one walking or swimming inside its sight radius, one running inside `RUN_NOTICE` times
## that; a crouching or crawling player is never noticed. Then FLEE, straight away from the nearest
## player it noticed, on dry land only. It tires: drawn its leash from where the flight began, or
## with nowhere left to step (cornered against water or rock), it COWERs where it stands for the
## data's `retreat_time_s`, then bolts again. Its INTERACT counter is the catch: a held interaction
## in reach (quicker with a net or a snare in hand, tool-verbs), which pays its `loot` and removes
## it. So it is caught by sneaking up on it, by running it down until it cowers, by cornering it,
## or with the net.

enum State {
	IDLE,
	FLEE,
	COWER,
}

## A running player is noticed from this many times the sight radius.
const RUN_NOTICE: float = 1.5
## Seconds with no step to take before it counts as cornered.
const CORNERED_S: float = 0.3
## It runs toward a point this many tiles away from the player.
const FLEE_REACH_TILES: float = 3.0

## Host: a player caught it; it is leaving the island.
var caught: bool = false

var _flight_from: Vector2 = Vector2.ZERO
var _stuck_s: float = 0.0
var _cower_left_s: float = 0.0


func names() -> Array[StringName]:
	return [&"IDLE", &"FLEE", &"COWER"]


func can_stand(_creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return CreatureNav.is_open(world.nav.dry(), CreatureNav.cell_of(position))


func can_interact(_creature: Creature) -> bool:
	return not caught


## The player it runs from now: the nearest one it notices, or null.
func noticed(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var sight_px: float = creature.data.sight_radius_tiles * CreatureNav.TILE
	var nearest: PlayerBody = null
	var nearest_gap: float = INF
	for body: PlayerBody in world.players():
		var move: MovementStep.Move = body.movement_state
		if move == MovementStep.Move.CROUCH or move == MovementStep.Move.CRAWL or move == MovementStep.Move.DIVE:
			continue
		var gap: float = body.global_position.distance_to(creature.position)
		var reach: float = sight_px * (RUN_NOTICE if move == MovementStep.Move.RUN else 1.0)
		if gap <= reach and gap < nearest_gap:
			nearest = body
			nearest_gap = gap
	return nearest


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if caught:
		return
	if state == State.COWER and not history.is_empty():
		_cower_left_s -= delta
		if _cower_left_s > 0.0:
			return
		_flight_from = creature.position
	var from: PlayerBody = noticed(creature, world)
	if from == null:
		enter(State.IDLE)
		_stuck_s = 0.0
		return
	if state != State.FLEE or history.is_empty():
		if state == State.IDLE:
			_flight_from = creature.position
		enter(State.FLEE)
	var away: Vector2 = creature.position - from.global_position
	if away.length() < 0.001:
		away = Vector2.RIGHT
	var goal: Vector2 = creature.position + away.normalized() * FLEE_REACH_TILES * CreatureNav.TILE
	if step_toward(creature, world, goal, creature.data.speed_tiles_s, delta):
		_stuck_s = 0.0
	else:
		_stuck_s += delta
	var leash_px: float = creature.data.leash_tiles * CreatureNav.TILE
	var spent: bool = leash_px > 0.0 and creature.position.distance_to(_flight_from) >= leash_px
	if spent or _stuck_s >= CORNERED_S:
		_stuck_s = 0.0
		_cower_left_s = creature.data.retreat_time_s
		enter(State.COWER)


## The catch: its loot goes to the catcher (what does not fit lies where it stood) and it is gone.
func shoo(creature: Creature, by: Node2D) -> bool:
	var body := by as PlayerBody
	if body == null or caught:
		return false
	caught = true
	var session := CoopSession.of(creature)
	for id: StringName in creature.data.loot:
		var count: int = creature.data.loot[id]
		var left: int = count - body.inventory.add(id, count)
		if left > 0 and session != null:
			session.spawn_pickup(id, left, creature.position)
	creature.interactable.enabled = false
	creature.queue_free()
	return true
