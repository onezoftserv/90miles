class_name HiddenAmbush
extends CreatureBrain
## A creature that waits hidden in one spot and bites whoever comes too close (la-morena: the moray
## eel in its reef hole). HIDDEN in its hole, drawn as bubbles only, until a player who is not
## creeping (crouched, crawling or diving past, slowly) stands within its attack range. Then RISE:
## its head comes out over the data's `windup_s` (the drawn tell, the time to step back); if the
## player is still in reach it BITEs once (the data's damage and bleeding), else it bites the air.
## Either way it SINKs back into the hole for `retreat_time_s` and will not rise again until that
## is over. Struck in its hole, it rises at once at whoever struck it. It never leaves its hole.
## la-serpiente: a creature whose data has `contact_effects` (the sea snake's venom) gives those on
## the bite in place of the bleeding.
##
## Borrowed (la-morena design.md): Don't Starve Together's tentacle (hidden, rises when you come
## near, strikes, goes back down) and Brogue CE's submerged eels (they only bite from the water).

enum State {
	HIDDEN,
	RISE,
	SINK,
}

## Seconds of the bite drawn before it sinks (drawing only reads the state; this is the minimum).
const BITE_SHOW_S: float = 0.4
## Fallback windup when its data has none.
const DEFAULT_WINDUP_S: float = 0.6

## How many bites it has landed (tests read it).
var bites: int = 0
## Who it rises at (the nearest player in reach when it began to rise).
var quarry: PlayerBody = null

var _rise_s: float = 0.0
var _sink_left_s: float = 0.0


func names() -> Array[StringName]:
	return [&"HIDDEN", &"RISE", &"SINK"]


## It stays in its hole: no step anywhere is allowed.
func can_stand(creature: Creature, _world: CreatureWorld, position: Vector2) -> bool:
	return position.distance_to(creature.nest) < 1.0


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	match state:
		State.HIDDEN:
			var near := _nearest_in_reach(creature, world)
			if near != null:
				_begin_rise(creature, near)
		State.RISE:
			_rise_s += delta
			var windup_s: float = _windup_s(creature)
			creature.windup = clampf(_rise_s / windup_s, 0.0, 1.0)
			if quarry != null and is_instance_valid(quarry) and quarry.global_position != creature.position:
				creature.facing = (quarry.global_position - creature.position).normalized()
			if _rise_s >= windup_s:
				_bite(creature, world)
		State.SINK:
			_sink_left_s -= delta
			if _sink_left_s <= 0.0:
				quarry = null
				enter(State.HIDDEN)


## la-pelea: struck in its hole it rises at once at whoever struck it (unless it is already rising
## or just bit).
func on_struck(creature: Creature, _world: CreatureWorld, by: PlayerBody) -> void:
	if state == State.HIDDEN:
		_begin_rise(creature, by)


## Seconds left before it can rise again (0 while hidden or rising).
func sink_left_s() -> float:
	return _sink_left_s if state == State.SINK else 0.0


func _begin_rise(creature: Creature, at: PlayerBody) -> void:
	quarry = at
	_rise_s = 0.0
	creature.windup = 0.0
	enter(State.RISE)


func _bite(creature: Creature, world: CreatureWorld) -> void:
	creature.windup = 0.0
	if quarry != null and is_instance_valid(quarry) and _in_reach(creature, quarry) and world.players().has(quarry):
		world.bite(quarry, creature.data)
		bites += 1
	_sink_left_s = maxf(creature.data.retreat_time_s, BITE_SHOW_S)
	enter(State.SINK)


func _windup_s(creature: Creature) -> float:
	return creature.data.windup_s if creature.data.windup_s > 0.0 else DEFAULT_WINDUP_S


# The nearest player in its reach who is not creeping past.
func _nearest_in_reach(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var best: PlayerBody = null
	var best_px: float = INF
	for body: PlayerBody in world.players():
		var move: MovementStep.Move = body.movement_state
		if move == MovementStep.Move.CROUCH or move == MovementStep.Move.CRAWL:
			continue
		var gap: float = body.global_position.distance_to(creature.position)
		if _in_reach(creature, body) and gap < best_px:
			best = body
			best_px = gap
	return best


func _in_reach(creature: Creature, body: PlayerBody) -> bool:
	return body.global_position.distance_to(creature.position) <= creature.data.attack_range_tiles * CreatureNav.TILE
