class_name HiddenAmbush
extends CreatureBrain
## A creature that waits hidden in one spot and bites whoever comes too close (la-morena: the moray
## eel in its reef hole). HIDDEN in its hole, drawn as bubbles only, until a player who is not
## creeping (crouched, crawling or diving past, slowly) stands within its attack range. Then RISE:
## its head comes out over the data's `windup_s` (the drawn tell, the time to step back); if the
## player is still in reach it BITEs once (the data's damage and bleeding), else it bites the air.
## Either way it SINKs back into the hole for `retreat_time_s` and will not rise again until that
## is over. Struck in its hole, it rises at once at whoever struck it. It never leaves its hole.
## la-boa: a creature whose data has a `grab` (the boa) holds the one it bit in place of sinking: HOLD,
## the player pinned where they stand for up to `max_duration_s`. Each second it rolls the escape
## first (`solo_escape_chance_per_s`, only if the held player pressed interact since the last roll:
## the mash, solo too), then squeezes for `damage_per_s`. `release_hits` blows from anyone else
## within `release_window_s` free them. Then it sinks for its retreat time as after any bite.
## la-boa-suelta: a grab's `spare_health` lets go in place of a squeeze that would pass it.
## la-serpiente: a creature whose data has `contact_effects` (the sea snake's venom) gives those on
## the bite in place of the bleeding.
##
## Borrowed (la-morena design.md): Don't Starve Together's tentacle (hidden, rises when you come
## near, strikes, goes back down) and Brogue CE's submerged eels (they only bite from the water).

enum State {
	HIDDEN,
	RISE,
	SINK,
	HOLD,
}

## Seconds of the bite drawn before it sinks (drawing only reads the state; this is the minimum).
const BITE_SHOW_S: float = 0.4
## Fallback windup when its data has none.
const DEFAULT_WINDUP_S: float = 0.6

## How many bites it has landed (tests read it).
var bites: int = 0
## Who it rises at (the nearest player in reach when it began to rise).
var quarry: PlayerBody = null

## la-boa: how many held players got free by mashing, and by teammates' blows (tests read them).
var mashed_free: int = 0
var struck_free: int = 0
## la-boa-suelta: how many holds it let go of because the next squeeze would pass the grab's
## `spare_health` (tests read it).
var spared: int = 0
## Tests: a roll in [0, 1) in place of randf().
var roll: Callable = Callable()

var _rise_s: float = 0.0
var _sink_left_s: float = 0.0
var _hold_s: float = 0.0
var _tick_s: float = 0.0
var _mashed: bool = false
var _mash_was: bool = false
var _hits: Array[float] = []


func names() -> Array[StringName]:
	return [&"HIDDEN", &"RISE", &"SINK", &"HOLD"]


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
		State.HOLD:
			_hold(creature, world, delta)


## la-pelea: struck in its hole it rises at once at whoever struck it (unless it is already rising
## or just bit).
func on_struck(creature: Creature, _world: CreatureWorld, by: PlayerBody) -> void:
	if state == State.HIDDEN:
		_begin_rise(creature, by)
	elif state == State.HOLD and by != quarry:
		var grab: GrabData = creature.data.grab
		_hits.append(_hold_s)
		if grab.release_window_s > 0.0:
			_hits = _hits.filter(func(at: float) -> bool: return _hold_s - at <= grab.release_window_s)
		if grab.release_hits > 0 and _hits.size() >= grab.release_hits:
			struck_free += 1
			_let_go(creature)


## la-boa: the player it holds now, or null.
func held() -> PlayerBody:
	return quarry if state == State.HOLD else null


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
		bites += 1
		if creature.data.grab != null:
			if creature.data.damage > 0.0:
				quarry.meters.harm(creature.data.damage, creature.data.id)
			_hold_s = 0.0
			_tick_s = 0.0
			_mashed = false
			_mash_was = _mashing(quarry)
			_hits.clear()
			quarry.pinned = true
			enter(State.HOLD)
			return
		world.bite(quarry, creature.data)
	_sink_left_s = maxf(creature.data.retreat_time_s, BITE_SHOW_S)
	enter(State.SINK)


# la-boa: one frame of the hold: the mash is read, and each whole second the escape is rolled before
# the squeeze.
func _hold(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var grab: GrabData = creature.data.grab
	if quarry == null or not is_instance_valid(quarry) or quarry.meters.dead or not world.players().has(quarry):
		_let_go(creature)
		return
	quarry.pinned = true
	var mashing: bool = _mashing(quarry)
	if mashing and not _mash_was:
		_mashed = true
	_mash_was = mashing
	_hold_s += delta
	_tick_s += delta
	while _tick_s >= 1.0 - 0.0001:
		_tick_s -= 1.0
		var dice: float = float(roll.call()) if roll.is_valid() else randf()
		if _mashed and dice < grab.solo_escape_chance_per_s:
			mashed_free += 1
			_let_go(creature)
			return
		_mashed = false
		if grab.spare_health > 0.0 and quarry.meters.health - grab.damage_per_s <= grab.spare_health:
			spared += 1
			_let_go(creature)
			return
		quarry.meters.harm(grab.damage_per_s, creature.data.id)
		if quarry.meters.dead:
			_let_go(creature)
			return
	if grab.max_duration_s > 0.0 and _hold_s >= grab.max_duration_s - 0.0001:
		_let_go(creature)


func _let_go(creature: Creature) -> void:
	if quarry != null and is_instance_valid(quarry):
		quarry.pinned = false
	_sink_left_s = maxf(creature.data.retreat_time_s, BITE_SHOW_S)
	enter(State.SINK)


static func _mashing(body: PlayerBody) -> bool:
	return body.intent != null and body.intent.interact_held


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
