class_name PassiveFlee
extends CreatureBrain
## A shy animal that never starts a fight (el-rastro: the hutía; la-iguana: the iguana). It rests
## (IDLE) where it is until it notices a player: one walking or swimming inside its sight radius, one
## running inside `RUN_NOTICE` times that; a crouching, crawling or diving player only when its data
## `notices_crouching`. Then FLEE, straight away from the nearest player it noticed, on dry land only.
## It tires: drawn its leash from where the flight began, it COWERs where it stands for the data's
## `retreat_time_s`, then bolts again. With nowhere left to step (cornered against water or rock) it
## cowers too, unless its data has damage: then it turns at BAY, faces the nearest player it notices,
## winds up while they are in its reach and bites, rests its cooldown, and flees again as soon as a
## step away opens. Its INTERACT counter is the catch: a held interaction in reach (quicker with a
## net or a snare in hand, tool-verbs), which pays its `loot` and removes it. So it is caught by
## sneaking up on it, by running it down until it cowers, by cornering it, or with the net.
##
## la-iguana: every other reading defaults to the hutía's ways. `look_round_s`: at rest it faces left
## or right and turns to the other side now and then. `rear_sight_factor`: at rest it sees less behind
## it. `midday_factor`: at noon its sight, its speed and its glances shrink and it rests in BASK. A
## blow it survives makes it notice the striker for its retreat time.
##
## Borrowed (la-iguana design.md): the cornered bite from SPD's `Mob.Fleeing.nowhereToRun`, Brogue CE's
## "attack the player if cornered" and DCSS's `ME_CORNERED` (a pause first, flight again once a step
## opens).

enum State {
	IDLE,
	FLEE,
	COWER,
	## la-iguana: its rest at noon, for a creature whose noon slows it.
	BASK,
	## la-iguana: cornered, a creature with damage turns to bite.
	BAY,
}

## A running player is noticed from this many times the sight radius.
const RUN_NOTICE: float = 1.5
## Seconds with no step to take before it counts as cornered.
const CORNERED_S: float = 0.3
## It runs toward a point this many tiles away from the player.
const FLEE_REACH_TILES: float = 3.0

## Host: a player caught it; it is leaving the island.
var caught: bool = false
## la-iguana: the bites it has landed (tests read it).
var bites: int = 0

var _flight_from: Vector2 = Vector2.ZERO
var _stuck_s: float = 0.0
var _cower_left_s: float = 0.0
# la-iguana: seconds to its next look round; below 0 until it rests (then it faces a side first).
var _look_left_s: float = -1.0
# la-iguana: the windup at bay so far, and the rest left after a bite.
var _windup_done_s: float = 0.0
var _bite_rest_s: float = 0.0
# la-iguana: a player who struck it, noticed whatever the side, the hour or the crouch, for a while.
var _startled_by: PlayerBody = null
var _startled_left_s: float = 0.0
# la-iguana: its own dice for the look round, seeded from its island and its post.
var _dice: RandomNumberGenerator = null


func names() -> Array[StringName]:
	return [&"IDLE", &"FLEE", &"COWER", &"BASK", &"BAY"]


func can_stand(_creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return CreatureNav.is_open(world.nav.dry(), CreatureNav.cell_of(position))


func can_interact(_creature: Creature) -> bool:
	return not caught


## Whether it rests now (IDLE or BASK): only then does it face a side and see less behind it.
func is_resting() -> bool:
	return state == State.IDLE or state == State.BASK


## la-iguana: the share its noon leaves of its sight, its speed and its glances (1 off noon, or for a
## creature whose noon changes nothing).
static func noon_share(data: CreatureData, world: CreatureWorld) -> float:
	if data.midday_factor >= 1.0 or not world.is_midday():
		return 1.0
	return data.midday_factor


## la-iguana: whether `point` lies behind `creature`, on the far side of the way it faces.
static func is_behind(creature: Creature, point: Vector2) -> bool:
	return creature.facing.dot(point - creature.position) < 0.0


## la-iguana: whether a bite at bay may land on `body`: on their feet and not held by a squad.
static func can_bite(body: PlayerBody) -> bool:
	return is_instance_valid(body) and not body.downed and not body.captive and not body.taken


## The player it runs from now: the nearest one it notices, or null.
func noticed(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var data := creature.data
	var sight_px: float = data.sight_radius_tiles * CreatureNav.TILE * noon_share(data, world)
	var blind_side: bool = is_resting() and data.rear_sight_factor < 1.0
	var startled: PlayerBody = _startled_by if _startled_left_s > 0.0 and is_instance_valid(_startled_by) else null
	var nearest: PlayerBody = null
	var nearest_gap: float = INF
	for body: PlayerBody in world.players():
		var gap: float = body.global_position.distance_to(creature.position)
		if body == startled:
			if gap < nearest_gap:
				nearest = body
				nearest_gap = gap
			continue
		var move: MovementStep.Move = body.movement_state
		var low: bool = move == MovementStep.Move.CROUCH or move == MovementStep.Move.CRAWL or move == MovementStep.Move.DIVE
		if low and not data.notices_crouching:
			continue
		var reach: float = sight_px * (RUN_NOTICE if move == MovementStep.Move.RUN else 1.0)
		if blind_side and is_behind(creature, body.global_position):
			reach *= data.rear_sight_factor
		if gap <= reach and gap < nearest_gap:
			nearest = body
			nearest_gap = gap
	return nearest


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if caught:
		return
	if _startled_left_s > 0.0:
		_startled_left_s -= delta
		if _startled_left_s <= 0.0 or not is_instance_valid(_startled_by):
			_startled_left_s = 0.0
			_startled_by = null
	if state == State.COWER and not history.is_empty():
		_cower_left_s -= delta
		if _cower_left_s > 0.0:
			return
		_flight_from = creature.position
	if state == State.BAY and not history.is_empty() and _hold_bay(creature, world, delta):
		return
	var from: PlayerBody = noticed(creature, world)
	if from == null:
		_rest(creature, world, delta)
		_stuck_s = 0.0
		return
	if state != State.FLEE or history.is_empty():
		if is_resting():
			_flight_from = creature.position
		enter(State.FLEE)
		_look_left_s = -1.0
	var away: Vector2 = creature.position - from.global_position
	if away.length() < 0.001:
		away = Vector2.RIGHT
	var goal: Vector2 = creature.position + away.normalized() * FLEE_REACH_TILES * CreatureNav.TILE
	if step_toward(creature, world, goal, _speed(creature, world), delta):
		_stuck_s = 0.0
	else:
		_stuck_s += delta
	var leash_px: float = creature.data.leash_tiles * CreatureNav.TILE
	var spent: bool = leash_px > 0.0 and creature.position.distance_to(_flight_from) >= leash_px
	if spent or _stuck_s >= CORNERED_S:
		_stuck_s = 0.0
		if not spent and creature.data.damage > 0.0:
			_windup_done_s = 0.0
			_bite_rest_s = 0.0
			enter(State.BAY)
			return
		_cower_left_s = creature.data.retreat_time_s
		enter(State.COWER)


## la-iguana: a blow it survives makes it notice the striker for its retreat time, whatever the
## side, the hour or the crouch (it flees from them, or bites them at bay).
func on_struck(creature: Creature, _world: CreatureWorld, by: PlayerBody) -> void:
	if by == null or caught:
		return
	_startled_by = by
	_startled_left_s = maxf(creature.data.retreat_time_s, CORNERED_S)


## The catch: its loot goes to the catcher (what does not fit lies where it stood) and it is gone.
func shoo(creature: Creature, by: Node2D) -> bool:
	var body := by as PlayerBody
	if body == null or caught:
		return false
	caught = true
	end_chase()
	if creature.world != null:
		creature.world.record.set_flag(RunRecord.HUNTED_FLAG)
	var session := CoopSession.of(creature)
	for id: StringName in creature.data.loot:
		var count: int = creature.data.loot[id]
		var left: int = count - body.inventory.add(id, count)
		if left > 0 and session != null:
			session.spawn_pickup(id, left, creature.position)
	creature.interactable.enabled = false
	creature.queue_free()
	return true


# Its speed now: the data's, shrunk by its noon.
func _speed(creature: Creature, world: CreatureWorld) -> float:
	return creature.data.speed_tiles_s * noon_share(creature.data, world)


# At rest: IDLE, or BASK at noon for a creature whose noon slows it. One that looks round faces left
# or right (the side of its last step first) and turns to the other side after a drawn time.
func _rest(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var data := creature.data
	enter(State.BASK if data.midday_factor < 1.0 and world.is_midday() else State.IDLE)
	if data.look_round_s.y <= 0.0:
		return
	if _look_left_s < 0.0:
		creature.facing = Vector2(-1.0 if creature.facing.x < 0.0 else 1.0, 0.0)
		_look_left_s = _look_time(creature, world)
		return
	_look_left_s -= delta
	if _look_left_s <= 0.0:
		creature.facing = Vector2(1.0 if creature.facing.x < 0.0 else -1.0, 0.0)
		_look_left_s = _look_time(creature, world)


# Seconds to its next look round: drawn between the data's bounds, longer at its noon.
func _look_time(creature: Creature, world: CreatureWorld) -> float:
	if _dice == null:
		_dice = RandomNumberGenerator.new()
		_dice.seed = hash([world.island_run_seed, String(world.island_id), roundi(creature.nest.x), roundi(creature.nest.y)])
	var bounds: Vector2 = creature.data.look_round_s
	return _dice.randf_range(bounds.x, maxf(bounds.x, bounds.y)) / noon_share(creature.data, world)


# la-iguana: one tick at bay; false once it leaves it (it notices nobody: the caller rests it).
# It faces the nearest player it notices and is after them. While they are in its reach it winds up
# over its windup time and bites, then rests its cooldown; out of reach the windup drops. Not winding
# up, it tries a step away from them, and flees again as soon as one opens.
func _hold_bay(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	var from: PlayerBody = noticed(creature, world)
	if from == null:
		_leave_bay()
		return false
	var data := creature.data
	if _bite_rest_s > 0.0:
		_bite_rest_s = maxf(_bite_rest_s - delta, 0.0)
	var to: Vector2 = from.global_position - creature.position
	if _windup_done_s <= 0.0:
		var away: Vector2 = -to if to.length() > 0.001 else Vector2.RIGHT
		var goal: Vector2 = creature.position + away.normalized() * FLEE_REACH_TILES * CreatureNav.TILE
		if step_toward(creature, world, goal, _speed(creature, world), delta):
			_leave_bay()
			_flight_from = creature.position
			_stuck_s = 0.0
			enter(State.FLEE)
			return true
	if to.length() > 0.001:
		creature.facing = to.normalized()
	if chase_target != from:
		begin_chase(creature, world, from)
	var in_reach: bool = to.length() <= data.attack_range_tiles * CreatureNav.TILE and can_bite(from)
	if not in_reach:
		_windup_done_s = 0.0
		return true
	if _bite_rest_s > 0.0:
		return true
	var windup_s: float = maxf(data.windup_s, 0.05)
	_windup_done_s += delta
	creature.windup = clampf(_windup_done_s / windup_s, 0.0, 1.0)
	if _windup_done_s >= windup_s + world.line_wait_s(from) - 0.0001:
		world.pinch(from, data)
		bites += 1
		_windup_done_s = 0.0
		_bite_rest_s = data.attack_cooldown_s
		creature.windup = 0.0
	return true


func _leave_bay() -> void:
	end_chase()
	_windup_done_s = 0.0
	_bite_rest_s = 0.0
