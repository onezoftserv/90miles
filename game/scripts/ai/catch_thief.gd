class_name CatchThief
extends CreatureBrain
## ladrones-de-pesca (creatures-ai "Catch thieves", "Frigatebird"): the pelican's and the
## frigatebird's machine. It waits at its station (its `nest`): PERCH. By day, a player within its
## sight of the station who waits at a line from the shore (HandWork's LINE hold) draws it: WATCH,
## flying to hover over the fisher. While it hovers within reach it counts how long that fisher has
## been waiting; the count starts again whenever the fisher lets go. When a fish bites and the bird
## has watched the data's `windup_s` (the tell: "reel fast"), HandWork asks it (`snatch`), and on the
## data's `steal_chance` it takes the fish: DIVE, then FLEE for `steal_interval_s` and RETURN when
## the data says it flees after a steal (the frigatebird: its visit ends), or straight back to WATCH
## when it does not (the pelican stays and fishes beside you). A fisher it lost leaves it to RETURN.
## Night: PERCH only. It never answers a shoo or a net, takes nothing but a fish on the line, and
## never touches the ground food the gull takes. Air creatures ignore terrain.

enum State {
	PERCH,
	WATCH,
	DIVE,
	FLEE,
	RETURN,
}

## Hovering this close to the fisher, it is over the line and the count runs.
const REACH_TILES: float = 1.5
## It hovers this far above (north of) the fisher, so it is drawn over them.
const HOVER_OFFSET_TILES: float = 1.0
## It stays this long in DIVE, the drawn plunge, before it carries the fish off.
const DIVE_S: float = 0.6
const FLEE_RADIUS_TILES: float = 10.0
const DEFAULT_FLEE_S: float = 30.0

## la-misma-suerte: what a snatch is called in the run's dice (RunDice): the fisher's own.
const THEFT_ACT: StringName = &"theft"

## The dice of a snatch, 0 to 1; a test replaces it.
static var roll: Callable = Callable()

## The fisher it watches, or null.
var target: PlayerBody = null
## Seconds the fisher has been waiting at the line with the bird within reach.
var watched_s: float = 0.0

var _dive_left_s: float = 0.0
var _flee_left_s: float = 0.0
var _away: Vector2 = Vector2.UP


func names() -> Array[StringName]:
	return [&"PERCH", &"WATCH", &"DIVE", &"FLEE", &"RETURN"]


## Whether `body` is waiting at a line from the shore now: holding interact with the line's verb.
static func at_line(body: PlayerBody) -> bool:
	if body == null or not is_instance_valid(body) or not body.intent.interact_held:
		return false
	if body.crafter == null or body.crafter.hand_work == null:
		return false
	return body.crafter.hand_work.verb_for(body) == HandWork.Verb.LINE


## Host: a fish bit on `body`'s line. The first catch thief of `body`'s world that watched them long
## enough rolls its chance; true when one took the fish (it carries it off).
static func snatch(body: PlayerBody, item_id: StringName) -> bool:
	if body == null or not body.is_inside_tree():
		return false
	for node: Node in body.get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.multiplayer != body.multiplayer:
			continue
		var thief := creature.brain as CatchThief
		if thief == null or not thief.ready_for(creature, body):
			continue
		if _roll(body) >= creature.data.steal_chance:
			# It missed this one; the next wait starts the count again.
			thief.watched_s = 0.0
			continue
		thief.took(creature, item_id)
		# lo-que-pico: who took it, on the fisher's own screen.
		body.robbed.emit(item_id, creature.data.id)
		return true
	return false


## Whether it hovers over `body` now and has watched the line long enough to dive.
func ready_for(creature: Creature, body: PlayerBody) -> bool:
	if state != State.WATCH or target != body or creature.world == null:
		return false
	if creature.world.phase == DataEnums.DayPhase.NIGHT or not _within_reach(creature, body):
		return false
	return watched_s >= creature.data.windup_s


## It took `item_id` off the line: it dives with it, then carries it off.
func took(creature: Creature, item_id: StringName) -> void:
	creature.carried[item_id] = creature.carried.get(item_id, 0) + 1
	creature.took(item_id, target)
	watched_s = 0.0
	_dive_left_s = DIVE_S
	enter(State.DIVE)


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if history.is_empty():
		enter(State.PERCH)
	match state:
		State.PERCH:
			if world.phase != DataEnums.DayPhase.NIGHT:
				target = _find_fisher(creature, world)
				if target != null:
					watched_s = 0.0
					enter(State.WATCH)
		State.WATCH:
			_watch(creature, world, delta)
		State.DIVE:
			_dive_left_s -= delta
			if _dive_left_s <= 0.0:
				_after_dive(creature)
		State.FLEE:
			_flee(creature, world, delta)
		State.RETURN:
			_return(creature, world, delta)


func _watch(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if world.phase == DataEnums.DayPhase.NIGHT or not _still_fishing(creature, world, target):
		# The fisher left the line or the station's sight: another may draw it, else it goes home.
		var next: PlayerBody = null if world.phase == DataEnums.DayPhase.NIGHT else _find_fisher(creature, world)
		if next == null:
			target = null
			watched_s = 0.0
			enter(State.RETURN)
			return
		target = next
		watched_s = 0.0
	var over: Vector2 = target.global_position + Vector2.UP * HOVER_OFFSET_TILES * CreatureNav.TILE
	step_toward(creature, world, over, creature.data.speed_tiles_s, delta)
	if not at_line(target):
		# Between two waits it hovers on; the count is for one wait.
		watched_s = 0.0
	elif _within_reach(creature, target):
		watched_s += delta
		# The drawn tell (creature-tells "Drawn windups"): it fills as the watch nears `windup_s`, so a
		# player sees how long they have to reel in.
		if creature.data.windup_s > 0.0:
			creature.windup = clampf(watched_s / creature.data.windup_s, 0.0, 1.0)


func _after_dive(creature: Creature) -> void:
	if creature.data.flees_after_steal:
		_away = creature.position - creature.nest
		_flee_left_s = creature.data.steal_interval_s if creature.data.steal_interval_s > 0.0 else DEFAULT_FLEE_S
		if _away == Vector2.ZERO:
			_away = Vector2.UP
		_away = _away.normalized()
		target = null
		enter(State.FLEE)
	else:
		# It swallows the fish and goes on watching the same fisher.
		creature.carried.clear()
		enter(State.WATCH)


# Flies off, then hovers; heads home so as to be at its station when the flee time is up.
func _flee(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_flee_left_s -= delta
	var home_px: float = creature.position.distance_to(creature.nest)
	var speed_px: float = maxf(creature.data.speed_tiles_s * CreatureNav.TILE, 0.001)
	if _flee_left_s <= home_px / speed_px:
		enter(State.RETURN)
		return
	if home_px < FLEE_RADIUS_TILES * CreatureNav.TILE:
		step_toward(creature, world, creature.position + _away * CreatureNav.TILE, creature.data.speed_tiles_s, delta)


func _return(creature: Creature, world: CreatureWorld, delta: float) -> void:
	# A fisher on the way home draws it back, unless it is carrying a fish off.
	if creature.carried.is_empty() and world.phase != DataEnums.DayPhase.NIGHT:
		var fisher: PlayerBody = _find_fisher(creature, world)
		if fisher != null:
			target = fisher
			watched_s = 0.0
			enter(State.WATCH)
			return
	if step_toward(creature, world, creature.nest, creature.data.speed_tiles_s, delta):
		return
	creature.carried.clear()
	enter(State.PERCH)


func _within_reach(creature: Creature, body: PlayerBody) -> bool:
	var over: Vector2 = body.global_position + Vector2.UP * HOVER_OFFSET_TILES * CreatureNav.TILE
	return creature.position.distance_to(over) <= REACH_TILES * CreatureNav.TILE


# Whether `body` is still a fisher this bird may watch: in play, within sight of the station, and on
# the shore by the line (holding it or between two waits, but not under water).
func _still_fishing(creature: Creature, world: CreatureWorld, body: PlayerBody) -> bool:
	if body == null or not is_instance_valid(body) or not world.players().has(body):
		return false
	if _under(body) or CreatureWorld.carries_negator(creature.data, body):
		return false
	if body.global_position.distance_to(creature.nest) > creature.data.sight_radius_tiles * CreatureNav.TILE:
		return false
	return at_line(body) or (body.crafter != null and body.crafter.hand_work != null and body.crafter.hand_work.verb_for(body) == HandWork.Verb.LINE)


# Whether `body` has dived: under water, out of a bird's reach. A line fisher wades in the shallows
# (the line reaches two tiles and the shallows ring is two wide), and that surface swimmer is fair game.
static func _under(body: PlayerBody) -> bool:
	return body.movement_state == MovementStep.Move.DIVE


# The nearest player waiting at a line within sight of the station.
func _find_fisher(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var sight_px: float = creature.data.sight_radius_tiles * CreatureNav.TILE
	var best: PlayerBody = null
	var best_px: float = INF
	for body: PlayerBody in world.players():
		if not at_line(body) or _under(body) or CreatureWorld.carries_negator(creature.data, body):
			continue
		if body.global_position.distance_to(creature.nest) > sight_px:
			continue
		var distance_px: float = creature.position.distance_to(body.global_position)
		if distance_px < best_px:
			best = body
			best_px = distance_px
	return best


static func _roll(body: PlayerBody) -> float:
	return roll.call() as float if roll.is_valid() else RunDice.next(CoopSession.of(body), body, THEFT_ACT).randf()
