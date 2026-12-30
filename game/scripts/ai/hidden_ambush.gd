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
## el-cocodrilo: a grab with a `drag_speed_tiles_s` (the crocodile) drags whoever it holds in place of
## pinning them there: down its water toward the nearest deep water. A mashed second whose escape roll
## fails costs `solo_escape_health_cost_per_s`; a second without a mash costs nothing. If the drag runs
## its course (deep water, or `max_duration_s`) it ends in the death roll (`drag_end_damage`, bleeding).
## Then it swims back to its spot while it sinks. It rises by itself only in the data's `active_phases`
## (or `active_weather_ids`), never at someone in a lit fire's light when a FIRE_LIGHT-NEGATE counter
## says so, and at food an ITEM_DROPPED-DECOY counter names before it rises at a player.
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
## la-misma-suerte: what a second of pulling out is called in the run's dice (RunDice).
const GRAB_ACT: StringName = &"grab"
## el-cocodrilo: how far ahead of the one it drags its body is drawn, in px.
const JAWS_PX: float = 10.0
## How far a drag with no time limit looks for deep water, in tiles.
const DRAG_REACH_TILES: int = 40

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
## Tests: a roll in [0, 1) in place of the run's dice.
var roll: Callable = Callable()

## el-cocodrilo: drags that ended in the death roll, and pieces of food it rose at and ate (tests read
## them).
var rolls: int = 0
var baits: int = 0

var _bait: WorldItem = null
# The way a drag goes: its spot, then down its water. `_leg` is the point it heads for.
var _way: PackedVector2Array = PackedVector2Array()
var _leg: int = 0
var _rise_s: float = 0.0
var _sink_left_s: float = 0.0
var _hold_s: float = 0.0
var _tick_s: float = 0.0
var _mashed: bool = false
var _mash_was: bool = false
var _hits: Array[float] = []


func names() -> Array[StringName]:
	return [&"HIDDEN", &"RISE", &"SINK", &"HOLD"]


func shown_state(state_id: int, windup: float) -> int:
	return State.SINK if state_id == State.RISE and windup >= 1.0 else state_id


## It stays in its hole: no step anywhere is allowed.
func can_stand(creature: Creature, _world: CreatureWorld, position: Vector2) -> bool:
	return position.distance_to(creature.nest) < 1.0


## el-cocodrilo: whether it rises by itself now: always, or only in its data's active phases or weather.
func is_awake(creature: Creature, world: CreatureWorld) -> bool:
	var data := creature.data
	if data.active_phases.is_empty() and data.active_weather_ids.is_empty():
		return true
	if data.active_phases.has(world.phase):
		return true
	var now: WeatherData = world.weather()
	return now != null and data.active_weather_ids.has(now.id)


## el-cocodrilo: killed, netted or gone, it lets go of whoever it holds.
func drop_hold(creature: Creature) -> void:
	if state == State.HOLD:
		_let_go(creature)


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	match state:
		State.HIDDEN:
			if not is_awake(creature, world):
				return
			_bait = _bait_in_reach(creature, world)
			if _bait != null:
				_begin_rise(creature, null)
				return
			var near := _nearest_in_reach(creature, world)
			if near != null:
				_begin_rise(creature, near)
		State.RISE:
			_rise_s += delta
			var windup_s: float = _windup_s(creature)
			creature.windup = clampf(_rise_s / windup_s, 0.0, 1.0)
			if quarry != null and is_instance_valid(quarry) and quarry.global_position != creature.position:
				creature.facing = (quarry.global_position - creature.position).normalized()
			elif is_instance_valid(_bait) and _bait.global_position != creature.position:
				creature.facing = (_bait.global_position - creature.position).normalized()
			if _rise_s >= windup_s + world.line_wait_s(quarry):
				_bite(creature, world)
		State.SINK:
			_sink_left_s -= delta
			_swim_home(creature, delta)
			if _sink_left_s <= 0.0:
				creature.position = creature.nest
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


func is_after_someone() -> bool:
	return chase_target != null or quarry != null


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
	if quarry == null and is_instance_valid(_bait) and _bait.count > 0 and not _bait.is_queued_for_deletion():
		world.take_from_pickup(_bait, 1)
		baits += 1
	_bait = null
	if quarry != null and is_instance_valid(quarry) and _in_reach(creature, quarry) and _may_take(creature, world, quarry):
		bites += 1
		if creature.data.grab != null:
			if creature.data.damage > 0.0:
				quarry.meters.harm(creature.data.damage, creature.data.id)
			_hold_s = 0.0
			_tick_s = 0.0
			_mashed = false
			_mash_was = _mashing(quarry)
			_hits.clear()
			quarry.set_gripped(true)
			_way = _drag_way(creature, world)
			_leg = 0
			enter(State.HOLD)
			return
		world.bite(quarry, creature.data)
	_sink_left_s = maxf(creature.data.retreat_time_s, BITE_SHOW_S)
	enter(State.SINK)


# la-boa: one frame of the hold: the mash is read, and each whole second the escape is rolled before
# the squeeze.
func _hold(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var grab: GrabData = creature.data.grab
	if quarry == null or not is_instance_valid(quarry) or quarry.meters.dead or quarry.downed or not world.players().has(quarry):
		_let_go(creature)
		return
	quarry.set_gripped(true)
	var mashing: bool = _mashing(quarry)
	if mashing and not _mash_was:
		_mashed = true
	_mash_was = mashing
	_hold_s += delta
	_tick_s += delta
	var dragging: bool = grab.drag_speed_tiles_s > 0.0
	if dragging:
		_drag(creature, grab.drag_speed_tiles_s * CreatureNav.TILE * delta)
	while _tick_s >= 1.0 - 0.0001:
		_tick_s -= 1.0
		if _mashed and _roll(quarry) < grab.solo_escape_chance_per_s:
			mashed_free += 1
			_let_go(creature)
			return
		var cost: float = grab.damage_per_s + (grab.solo_escape_health_cost_per_s if _mashed else 0.0)
		_mashed = false
		if cost > 0.0 and not _hurt_held(creature, cost):
			return
	var over: bool = grab.max_duration_s > 0.0 and _hold_s >= grab.max_duration_s - 0.0001
	if dragging and (over or grab.drags_to_deep_water and _in_deep(world, quarry)):
		if grab.drag_end_damage > 0.0:
			var victim: PlayerBody = quarry
			if not _hurt_held(creature, grab.drag_end_damage):
				return
			rolls += 1
			if grab.drag_end_bleeds:
				victim.meters.set_status(DataEnums.Status.BLEEDING, true)
		_let_go(creature)
	elif over:
		_let_go(creature)


# la-misma-suerte: one second of `body` pulling out of the grip.
func _roll(body: PlayerBody) -> float:
	return float(roll.call()) if roll.is_valid() else RunDice.next(CoopSession.of(body), body, GRAB_ACT).randf()


# The held player loses `amount`; false when it let go: in place of a loss that would pass the grab's
# `spare_health`, or because the loss put them down.
func _hurt_held(creature: Creature, amount: float) -> bool:
	var spare: float = creature.data.grab.spare_health
	if spare > 0.0 and quarry.meters.health - amount <= spare:
		spared += 1
		_let_go(creature)
		return false
	quarry.meters.harm(amount, creature.data.id)
	if quarry.meters.dead or quarry.downed:
		_let_go(creature)
		return false
	return true


# el-cocodrilo: the held player goes `px` along the way, its jaws a step ahead of them.
func _drag(creature: Creature, px: float) -> void:
	var at: Vector2 = quarry.global_position
	var left: float = px
	while left > 0.0 and _leg < _way.size():
		var gap: float = at.distance_to(_way[_leg])
		if gap > left:
			at = at.move_toward(_way[_leg], left)
			break
		at = _way[_leg]
		left -= gap
		_leg += 1
	quarry.global_position = at
	var ahead: Vector2 = (_way[_leg] - at).normalized() if _leg < _way.size() else -creature.facing
	creature.position = at + ahead * JAWS_PX
	creature.facing = -ahead if ahead != Vector2.ZERO else creature.facing


# The way down its water: its spot, then the shortest run of water cells to the nearest deep one, or,
# in water that joins none, to the farthest cell a whole drag could reach.
func _drag_way(creature: Creature, world: CreatureWorld) -> PackedVector2Array:
	var way := PackedVector2Array([creature.nest])
	var grab: GrabData = creature.data.grab
	if grab.drag_speed_tiles_s <= 0.0:
		return way
	var start: Vector2i = CreatureNav.cell_of(creature.nest)
	var from: Dictionary[Vector2i, Vector2i] = {start: start}
	var steps: Dictionary[Vector2i, int] = {start: 0}
	var open: Array[Vector2i] = [start]
	var reach: int = ceili(grab.drag_speed_tiles_s * grab.max_duration_s) if grab.max_duration_s > 0.0 else DRAG_REACH_TILES
	var goal: Vector2i = start
	var next: int = 0
	while next < open.size():
		var cell: Vector2i = open[next]
		next += 1
		goal = cell
		if world.nav.kind_at(cell) == DataEnums.Terrain.DEEP or steps[cell] >= reach:
			break
		for step: Vector2i in CreatureNav.STEPS_4:
			var beside: Vector2i = cell + step
			if from.has(beside) or not TerrainQuery.is_water(world.nav.kind_at(beside)):
				continue
			from[beside] = cell
			steps[beside] = steps[cell] + 1
			open.append(beside)
	var back := PackedVector2Array()
	while goal != start:
		back.append(CreatureNav.center_of(goal))
		goal = from[goal]
	back.reverse()
	way.append_array(back)
	return way


# After a drag it swims back the way it came, under the water, at its own speed.
func _swim_home(creature: Creature, delta: float) -> void:
	if creature.position == creature.nest or creature.data.speed_tiles_s <= 0.0:
		return
	var left: float = creature.data.speed_tiles_s * CreatureNav.TILE * delta
	_leg = mini(_leg, _way.size() - 1)
	while left > 0.0 and _leg >= 0:
		var gap: float = creature.position.distance_to(_way[_leg])
		if gap > left:
			creature.facing = (_way[_leg] - creature.position).normalized()
			creature.position = creature.position.move_toward(_way[_leg], left)
			return
		creature.position = _way[_leg]
		left -= gap
		_leg -= 1


static func _in_deep(world: CreatureWorld, body: PlayerBody) -> bool:
	return world.nav.kind_at(CreatureNav.cell_of(body.global_position)) == DataEnums.Terrain.DEEP


func _let_go(creature: Creature) -> void:
	if quarry != null and is_instance_valid(quarry):
		quarry.set_gripped(false)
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
		# dicho-y-hecho: in the water a crouch is a dive, or a swim with crouch still held once the breath ran out.
		if StaticHazard.keeps_low(body):
			continue
		var gap: float = body.global_position.distance_to(creature.position)
		if _in_reach(creature, body) and gap < best_px and _may_take(creature, world, body):
			best = body
			best_px = gap
	return best


# Whether it may go for `body`: anyone in play; a creature that grabs leaves whoever is down, a squad's
# captive or in another's grip, and (el-cocodrilo) a FIRE_LIGHT-NEGATE counter those in a fire's light.
func _may_take(creature: Creature, world: CreatureWorld, body: PlayerBody) -> bool:
	if not world.players().has(body):
		return false
	if creature.data.grab != null and (body.downed or body.captive or body.pinned):
		return false
	var fire := counter_for(creature.data, CreatureCounterData.Trigger.FIRE_LIGHT)
	return fire == null or fire.response != CreatureCounterData.Response.NEGATE or world.fire_covering(body.global_position) == null


# The nearest food on the ground that its ITEM_DROPPED-DECOY counter names, within the counter's reach.
func _bait_in_reach(creature: Creature, world: CreatureWorld) -> WorldItem:
	var counter := counter_for(creature.data, CreatureCounterData.Trigger.ITEM_DROPPED)
	if counter == null or counter.response != CreatureCounterData.Response.DECOY:
		return null
	var best: WorldItem = null
	var best_px: float = counter.radius_tiles * CreatureNav.TILE
	for item: WorldItem in world.food_pickups():
		var gap: float = item.global_position.distance_to(creature.position)
		if counter.item_ids.has(item.item_id) and gap <= best_px:
			best = item
			best_px = gap
	return best


func _in_reach(creature: Creature, body: PlayerBody) -> bool:
	return body.global_position.distance_to(creature.position) <= creature.data.attack_range_tiles * CreatureNav.TILE
