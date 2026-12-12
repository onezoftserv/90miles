class_name TigerHunt
extends PatrolCircleStrike
## El tigre, the reef chain's boss (el-tigre; BESTIARY "Tiger shark — reef chain boss"): the reef
## shark's machine with no strike conditions (any swimmer in deep water will do), a long tell, and
## three things of its own:
## - A hit landed during its tell (the fin up, mouth open: the gills show) DRIVES it OFF: it swims
##   out to sea for the data's `retreat_time_s` times `DRIVE_OFF_MULT` and hunts nobody. Any other
##   hit only hurts it and turns it on whoever struck it, if they swim.
## - While it HUNTS (not driven off, not dead), a raft that launches from its island is rammed
##   once: the crossing starts with the data's `vessel_damage` less integrity (IslandRoutes).
## - Under half its health it is enraged: its circles are half as long.
## It is killable, slowly (300 health), and drops what its data says.
##
## Borrowed (el-tigre design.md): Don't Starve Together's sea boss that hunts boats and the
## "hit it in its opening" rhythm of its bosses; Shattered Pixel Dungeon's boss floors as set
## pieces with a trick.

## Its state after the reef shark's seven.
const DRIVEN_OFF: int = 7
## How much longer than a retreat a drive-off lasts.
const DRIVE_OFF_MULT: float = 6.0
## Under this share of its health it is enraged.
const RAGE_SHARE: float = 0.5
## Enraged, circles last this share as long.
const RAGE_CIRCLE_FACTOR: float = 0.5

## Times it was driven off this island (tests and the codex read it).
var drive_offs: int = 0
var _driven_left_s: float = 0.0
var _away: Vector2 = Vector2.RIGHT


func names() -> Array[StringName]:
	var all: Array[StringName] = super.names()
	all.append(&"DRIVEN_OFF")
	return all


## Whether it hunts now: a raft launching from its island is rammed while it does.
func hunting(creature: Creature) -> bool:
	return state != DRIVEN_OFF and not creature.slain and creature.health_left > 0.0


## Whether it is enraged (under half its health).
static func enraged(creature: Creature) -> bool:
	return creature.data != null and creature.data.health > 0 and creature.health_left < creature.data.health * RAGE_SHARE


## Seconds left of the drive-off (0 while it hunts).
func driven_left_s() -> float:
	return _driven_left_s if state == DRIVEN_OFF else 0.0


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if state == DRIVEN_OFF:
		_driven_left_s -= delta
		step_toward(creature, world, creature.position + _away * CreatureNav.TILE * 4.0, creature.data.speed_tiles_s, delta)
		if _driven_left_s <= 0.0:
			forget_path()
			enter(State.PATROL)
		return
	var was: int = state
	super.tick(creature, world, delta)
	# Enraged, a circle that just began is cut to half.
	if state == State.CIRCLE and was != State.CIRCLE and enraged(creature):
		_circle_left_s *= RAGE_CIRCLE_FACTOR


## la-pelea: a hit in its tell drives it off; any other only turns it on a swimming striker.
func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	if state == DRIVEN_OFF:
		return
	if creature.windup > 0.0 or state == State.STRIKE:
		drive_off(creature, by.global_position if by != null else creature.position + Vector2.LEFT)
		return
	if by != null and _reachable(creature, world, by) and state != State.CIRCLE:
		_target = by
		end_chase()
		begin_chase(creature, world, by)
		forget_path()
		enter(State.INVESTIGATE)


## Host: sends it out to sea, away from `from`, for its drive-off time.
func drive_off(creature: Creature, from: Vector2) -> void:
	drive_offs += 1
	creature.windup = 0.0
	end_chase()
	_target = null
	_away = (creature.position - from).normalized() if creature.position != from else Vector2.RIGHT
	_driven_left_s = creature.data.retreat_time_s * DRIVE_OFF_MULT
	enter(DRIVEN_OFF)
	# la-hazana: driving it off is written in every libreta (once a run).
	var session := CoopSession.of(creature)
	if session != null:
		session.tell_feat(&"drive_off_el_tigre")


## Host: the integrity a raft launching at `at` (a global position) from `session`'s island loses
## to a hunting tiger there: its vessel damage when it hunts within its hearing radius of the launch
## (la-jefa-avisa: a launch is loud, and one out of its earshot slips past it), else 0. Only one
## tiger rams, once. With no `at` the distance is not asked (the old rule; tests of the hunt only).
static func ram_for(session: Node, at: Variant = null) -> float:
	var tiger := rammer(session, at)
	return tiger.data.vessel_damage if tiger != null else 0.0


## Every peer: the tiger that would ram a raft launching at `at` from `session`'s island now, or
## null. On a client it reads what is synced: alive, and not shown as driven off (CreatureTell).
static func rammer(session: Node, at: Variant = null) -> Creature:
	if session == null or not session.is_inside_tree():
		return null
	for node: Node in session.get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature == null or not session.is_ancestor_of(creature) or creature.is_queued_for_deletion():
			continue
		if creature.data == null or creature.data.behavior != CreatureData.Behavior.TIGER_HUNT or creature.data.vessel_damage <= 0.0:
			continue
		if not _hunts_now(creature):
			continue
		if at is Vector2 and creature.global_position.distance_to(at) > creature.data.hearing_radius_tiles * CreatureNav.TILE:
			continue
		return creature
	return null


# Whether `creature` hunts now: its brain's state on the host, the synced state elsewhere.
static func _hunts_now(creature: Creature) -> bool:
	if creature.slain or creature.health_left <= 0.0:
		return false
	var tiger := creature.brain as TigerHunt
	if tiger != null:
		return tiger.hunting(creature)
	return CreatureTell.state_of(creature) != &"driven_off"
