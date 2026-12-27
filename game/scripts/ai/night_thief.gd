class_name NightThief
extends CreatureBrain
## The land crab's machine (creatures-ai "Land crab night theft"): WANDER the beach, SEEK the
## nearest food on the ground, STEAL one item per `steal_interval_s`, FLEE carrying it, PINCH a
## player who stays next to it. A light it minds overrides everything: LIGHT_FLEE, and a crab never
## steps into it (a lit fire's; lo-armado-cumple: a lamp's too). tuning-pass-1: it pinches at most ThreatTuning.thief_bites times in
## its life (one night: it is gone by day), runs off after the last and then leaves players alone,
## and it never pinches a player a squad holds.
## creature-tells "Se cansan y se van": a pinch that lands is a fight picked: the crab and the crabs
## its pack call brings CHASE that player to the edge of their leash or to the water, then GIVE_UP
## (the tell) and walk HOME to where the chase began. During a pinch's cooldown `windup` fills.
## los-ratones: the freighter's rats run the same machine, day and night (their data names no
## phases), with three rules of their own data. A thief with `prowl_tiles` keeps to its nest: it
## wanders and seeks food only within that many tiles of the cell it was posted on. Food named in
## `spared_item_ids` (the sealed tins) is never taken. An INTERACT counter whose response is REMOVE
## catches it: a player holding one of the counter's items (the galley's caldero) within its radius
## claps it over the thief, which is gone, and what it carried goes to that player.
## cada-cual-en-su-cubierta: a thief with `wary_tiles` keeps that far off every player it is not already
## next to, for as long as it has somewhere to go, and leaves the food for when they are gone: it bites
## whoever walks up to it and stays, never comes to be stepped on. One with `shunned_terrain` never sets
## foot on that ground (the land crab and a ship's plates).
## lo-armado-cumple: one whose data `fears_lamps` (the land crab) takes a lit lamp, torch or flare as it
## takes a fire, out of the light's own crab radius (RaidLights, as the raid's crabs do). The rats mind
## only a fire.
## los-cangrejos-hacen-cola: they take turns. No more of a kind pinch one player at a time than a pinch
## calls (the one that pinched and `pack_call_max` more); one that finds no place goes on with its food,
## unless a pinch called it: then it keeps after that player until a place is free or it gives up.
## And all of a kind together pinch one player at most ThreatTuning.thief_bites_per_player times, so an
## island with six beaches of crabs takes from whoever stands still what one beach would. The world counts
## (CreatureWorld.thief_pinches), so one that dies or leaves gives nothing back.
## al-agua-no-se-meten: the land crab's shunned ground is the water too. Nobody standing on ground it shuns
## is pinched, and one that finds itself there does nothing but walk out, unless a light drives it.
## la-balsa-es-refugio: one that `keeps_off_rafts` (the land crab) takes a beached raft as it takes the ground it
## shuns, and walks off one finished over it. Food it finds no way to (across a channel, behind her) it lets be for
## a while and goes for the next.

enum State {
	WANDER,
	SEEK,
	STEAL,
	FLEE,
	PINCH,
	LIGHT_FLEE,
	CHASE,
	GIVE_UP,
	HOME,
}

## Within this many tiles a crab is "next to" a stash or a player.
const ADJACENT_TILES: float = 1.5
const FLEE_S: float = 10.0
const WANDER_RANGE_TILES: int = 4
const WANDER_S: float = 3.0
## al-agua-no-se-meten: how far a wet one looks for ground of its own: the tide's band is a few cells wide.
const WADE_TILES: int = 8
## la-balsa-es-refugio: how long it lets be the food it found no way to: a ford dries, a raft sails.
const LET_BE_S: float = 20.0

var _since_steal_s: float = 0.0
var _flee_left_s: float = 0.0
var _flee_dir: Vector2 = Vector2.UP
var _adjacent_s: float = 0.0
var _wander_left_s: float = 0.0
var _wander_goal: Vector2 = Vector2.ZERO
## Host: pinches so far; at ThreatTuning.thief_bites it has had enough of players.
var bites: int = 0
# lo-que-dice-la-regla: while a player's blow is being answered.
var _struck: bool = false
## Host (los-ratones): caught under the pot; it does nothing more.
var caught: bool = false
## Host (los-cangrejos-hacen-cola): the player it holds a place at while it pinches, null otherwise.
var place_at: PlayerBody = null
# al-agua-no-se-meten: the cell of its own ground it wades to.
var _dry_cell: Vector2i = TerrainQuery.NO_CELL
# la-balsa-es-refugio: the food it found no way to (instance id -> seconds it still lets it be).
var _let_be: Dictionary[int, float] = {}


func names() -> Array[StringName]:
	return [&"WANDER", &"SEEK", &"STEAL", &"FLEE", &"PINCH", &"LIGHT_FLEE", &"CHASE", &"GIVE_UP", &"HOME"]


# Never into the light; inside it, only outward.
func can_stand(creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	var ground := _ground(creature, world)
	if not CreatureNav.is_open(ground, CreatureNav.cell_of(position)):
		# One standing in it may wade: that is how it gets out.
		if CreatureNav.is_open(ground, CreatureNav.cell_of(creature.position)) or not CreatureNav.is_open(world.nav.land, CreatureNav.cell_of(position)):
			return false
	for fire: Node2D in world.lit_fires():
		var next: float = fire.global_position.distance_to(position)
		if next < world.light_radius_px() and next <= fire.global_position.distance_to(creature.position):
			return false
	if creature.data.keeps_off_rafts and world.on_raft(position) and not world.on_raft(creature.position):
		return false
	return not (creature.data.fears_lamps and RaidLights.blocks(world, creature.position, position))


# la-balsa-es-refugio: round a beached raft, if it keeps off her.
func _guarded(creature: Creature, world: CreatureWorld, grid: AStarGrid2D) -> Array[Vector2i]:
	return raft_cells(world, grid) if creature.data.keeps_off_rafts else []


# The light it will not stand in that reaches `position`: a lit fire's, or a lamp's when it fears them.
func _light_at(creature: Creature, world: CreatureWorld, position: Vector2) -> Node2D:
	var fire := world.fire_covering(position)
	if fire == null and creature.data.fears_lamps:
		fire = RaidLights.covering(world, position)
	return fire


func _lit_for(creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return _light_at(creature, world, position) != null


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var data := creature.data
	for id: int in _let_be.keys():
		_let_be[id] -= delta
		if _let_be[id] <= 0.0:
			_let_be.erase(id)
	# Whoever pinches again this step takes its place back in `_pinch`.
	place_at = null
	var light := _light_at(creature, world, creature.position)
	if light != null:
		enter(State.LIGHT_FLEE)
		forget_path()
		end_chase()
		give_up_phase = GiveUp.NONE
		_run(creature, world, creature.position - light.global_position, delta)
		return
	if _wade_out(creature, world, delta):
		return
	if state == State.FLEE:
		_flee_left_s -= delta
		if _flee_left_s > 0.0:
			_run(creature, world, _flee_dir, delta)
			return
		_since_steal_s = 0.0
	_since_steal_s += delta
	if give_up_step(creature, world, delta, chase_origin, _ground(creature, world), State.GIVE_UP, State.HOME):
		return
	if _pinch(creature, world, delta):
		return
	if _chase(creature, world, delta):
		return
	if _keep_away(creature, world, delta):
		return
	var stash := _nearest_stash(creature, world)
	if stash == null:
		_wander(creature, world, delta)
	elif creature.position.distance_to(stash.position) <= ADJACENT_TILES * CreatureNav.TILE:
		enter(State.STEAL)
		if _since_steal_s >= data.steal_interval_s:
			_steal(creature, world, stash)
	else:
		enter(State.SEEK)
		follow_path(creature, world, _ground(creature, world), stash.position, data.speed_tiles_s, delta)
		# Only when that search was for this food: a way just walked had another end.
		if _no_way and _path_goal == CreatureNav.cell_of(stash.position):
			_let_be[stash.get_instance_id()] = LET_BE_S
			forget_path()


# A player next to the crab holds it still; every `attack_cooldown_s` there is a pinch.
func _pinch(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	if bites >= world.threat.thief_bites:
		return false
	for body: PlayerBody in world.prey():
		if creature.position.distance_to(body.global_position) > ADJACENT_TILES * CreatureNav.TILE:
			continue
		if _shuns(creature, world, body.global_position):
			continue
		if not _has_turn(creature, world, body):
			continue
		place_at = body
		enter(State.PINCH)
		# bicho-que-se-ve-venir: turned to the one it pinches, who need not be the nearest: every screen draws it so.
		if body.global_position != creature.position:
			creature.facing = (body.global_position - creature.position).normalized()
		_adjacent_s += delta
		creature.windup = windup_of(creature.data, _adjacent_s)
		var due_s: float = creature.data.attack_cooldown_s + world.line_wait_s(body)
		if _adjacent_s >= due_s:
			_adjacent_s -= due_s
			creature.windup = 0.0
			world.pinch(body, creature.data)
			bites += 1
			world.count_pinch(creature.data.id, body)
			# creature-tells: the fight is on; this crab and its pack go after that player. lo-que-dice-la-regla: it calls
			# them as its chase begins and not at every pinch, and one that was called calls nobody.
			if creature.data.leash_tiles > 0.0:
				begin_chase(creature, world, body, chase_target != body)
			if bites >= world.threat.thief_bites:
				# Enough: it scuttles off and keeps to the food from now on.
				_flee_dir = (creature.position - body.global_position).normalized()
				if _flee_dir == Vector2.ZERO:
					_flee_dir = Vector2.UP
				_flee_left_s = FLEE_S
				_adjacent_s = 0.0
				forget_path()
				end_chase()
				enter(State.FLEE)
		return true
	_adjacent_s = 0.0
	return false


# los-cangrejos-hacen-cola: whether it may pinch `body` now: a place is free (its kind holds no more
# than a pack's worth of them at one player), and its kind has not had its fill of them.
func _has_turn(creature: Creature, world: CreatureWorld, body: PlayerBody) -> bool:
	var places: int = creature.data.pack_call_max + 1
	for mate: Creature in world.kin_of(creature):
		var thief := mate.brain as NightThief
		if thief != null and thief.place_at == body:
			places -= 1
	return places > 0 and not _had_enough_of(creature, world, body)


# los-cangrejos-hacen-cola: whether its kind on this island has pinched `body` as often as it may.
func _had_enough_of(creature: Creature, world: CreatureWorld, body: PlayerBody) -> bool:
	return world.pinches_of(creature.data.id, body) >= world.threat.thief_bites_per_player


## los-cangrejos-hacen-cola: one that is gone, tangled or asleep holds nobody's place.
func drop_hold(_creature: Creature) -> void:
	place_at = null


# creature-tells: a called crab joins unless it has had enough of players, is busy fleeing, or the
# call would take it nowhere (it has no leash), or its kind has had enough of that player.
func join_chase(creature: Creature, world: CreatureWorld, target: PlayerBody) -> bool:
	if chase_target != null or give_up_phase != GiveUp.NONE or state == State.FLEE or state == State.LIGHT_FLEE:
		return false
	if creature.data.leash_tiles <= 0.0 or not creature.carried.is_empty():
		return false
	# lo-que-dice-la-regla: one with its pinches given takes nobody's place in the call. Struck, it still calls.
	if world != null and (_had_enough_of(creature, world, target) or (not _struck and bites >= world.threat.thief_bites)):
		return false
	chase_target = target
	chase_origin = creature.position
	forget_path()
	return true


func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	_struck = true
	super(creature, world, by)
	_struck = false


# creature-tells: after the player it fights, until the leash or the water ends it. Next to them
# the pinch takes over (`_pinch` runs first).
func _chase(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	if chase_target == null:
		return false
	if bites >= world.threat.thief_bites or not world.prey().has(chase_target) or _had_enough_of(creature, world, chase_target):
		end_chase()
		return false
	# A player in a light it minds, or on ground it shuns, is as far out of its reach as one in the water.
	if must_give_up(creature, world) or _light_at(creature, world, chase_target.global_position) != null or _shuns(creature, world, chase_target.global_position):
		start_give_up(creature)
		give_up_step(creature, world, 0.0, chase_origin, _ground(creature, world), State.GIVE_UP, State.HOME)
		return true
	enter(State.CHASE)
	follow_path(creature, world, _ground(creature, world), chase_target.global_position, creature.data.speed_tiles_s, delta)
	return true


# The ground it goes on: the island's land, less what its data has it shun.
func _ground(creature: Creature, world: CreatureWorld) -> AStarGrid2D:
	return world.nav.land_without(creature.data.shunned_terrain)


# cada-cual-en-su-cubierta: whether `at` is ground its data has it shun, or a raft it keeps off.
func _shuns(creature: Creature, world: CreatureWorld, at: Vector2) -> bool:
	return _shuns_ground(creature, world, at) or (creature.data.keeps_off_rafts and world.on_raft(at))


func _shuns_ground(creature: Creature, world: CreatureWorld, at: Vector2) -> bool:
	return creature.data.shunned_terrain.has(world.nav.kind_at(CreatureNav.cell_of(at)))


# al-agua-no-se-meten: one standing on ground it shuns walks to the nearest of its own (the tide itself puts them
# on dry ground: TideKeeper), and so does one a raft was finished over, dry-shod: it steps into no water to get off
# her. True while it does; one with none in reach goes on as it is.
func _wade_out(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	var ground := _ground(creature, world)
	var here: Vector2i = CreatureNav.cell_of(creature.position)
	var dry_shod: bool = CreatureNav.is_open(ground, here)
	if dry_shod and not _shuns(creature, world, creature.position):
		if _dry_cell != TerrainQuery.NO_CELL:
			_dry_cell = TerrainQuery.NO_CELL
			forget_path()
		return false
	if not CreatureNav.is_open(ground, _dry_cell) or _shuns(creature, world, CreatureNav.center_of(_dry_cell)):
		_dry_cell = _way_off(creature, world, ground, here, WADE_TILES) if dry_shod else _nearest_own(creature, world, ground, here)
		if _dry_cell == TerrainQuery.NO_CELL:
			return false
		forget_path()
	enter(State.WANDER)
	end_chase()
	give_up_phase = GiveUp.NONE
	follow_path(creature, world, ground if dry_shod else world.nav.land, CreatureNav.center_of(_dry_cell), creature.data.speed_tiles_s, delta)
	return true


# The cell of `ground` nearest to `here` that no raft it keeps off lies over, within WADE_TILES, or NO_CELL.
func _nearest_own(creature: Creature, world: CreatureWorld, ground: AStarGrid2D, here: Vector2i) -> Vector2i:
	var shut: Array[Vector2i] = []
	for cell: Vector2i in _guarded(creature, world, ground):
		if not ground.is_point_solid(cell):
			ground.set_point_solid(cell)
			shut.append(cell)
	var found: Vector2i = CreatureNav.nearest_open(ground, here, WADE_TILES)
	for cell: Vector2i in shut:
		ground.set_point_solid(cell, false)
	return found


# cada-cual-en-su-cubierta: a wary thief with a player this near backs off, straight away from them or to
# a side, by whichever step takes it farthest; with none left (a corner) it sits where it is. True while
# somebody is that near, so it neither wanders nor goes for food under their nose.
func _keep_away(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	if creature.data.wary_tiles <= 0.0:
		return false
	var nearest: PlayerBody = null
	var nearest_px: float = creature.data.wary_tiles * CreatureNav.TILE
	for body: PlayerBody in world.prey():
		var dist: float = creature.position.distance_to(body.global_position)
		if dist < nearest_px:
			nearest = body
			nearest_px = dist
	if nearest == null:
		return false
	enter(State.WANDER)
	forget_path()
	var away: Vector2 = (creature.position - nearest.global_position).normalized()
	if away == Vector2.ZERO:
		away = Vector2.UP
	for turn: float in [0.0, PI / 4.0, -PI / 4.0, PI / 2.0, -PI / 2.0]:
		if step_toward(creature, world, creature.position + away.rotated(turn) * CreatureNav.TILE, creature.data.speed_tiles_s, delta):
			break
	return true


func _steal(creature: Creature, world: CreatureWorld, stash: WorldItem) -> void:
	var id: StringName = stash.item_id
	var taken: int = world.take_from_pickup(stash, creature.data.steal_count)
	if taken <= 0:
		return
	creature.carry(id, taken, stash.uses_left, stash.spoil_left_s)
	_flee_dir = (creature.position - stash.position).normalized()
	if _flee_dir == Vector2.ZERO:
		_flee_dir = Vector2.UP
	_flee_left_s = FLEE_S
	forget_path()
	enter(State.FLEE)


## los-ratones: true while the player `by` may clap it under what they hold (Creature.shoo checks the
## counter's radius and items first): it is caught, what it carried goes to them (the rest falls
## where it was) and it is gone.
func shoo(creature: Creature, by: Node2D) -> bool:
	var body := by as PlayerBody
	var counter := counter_for(creature.data, CreatureCounterData.Trigger.INTERACT)
	if body == null or caught or counter == null or counter.response != CreatureCounterData.Response.REMOVE:
		return false
	caught = true
	end_chase()
	forget_path()
	var session := CoopSession.of(creature)
	for id: StringName in creature.carried:
		var count: int = creature.carried[id]
		var left: int = count - body.inventory.add(id, count, creature.carried_uses(id), creature.carried_spoil(id))
		if left > 0 and session != null:
			var dropped := session.spawn_pickup(id, left, creature.position)
			if dropped != null:
				dropped.uses_left = creature.carried_uses(id)
				dropped.spoil_left_s = creature.carried_spoil(id)
	creature.carried.clear()
	creature.interactable.enabled = false
	creature.queue_free()
	return true


func can_interact(_creature: Creature) -> bool:
	return not caught


# The nearest food a crab can reach without stepping into a light it minds. los-ratones: none it
# spares, and with `prowl_tiles` only food within that many tiles of its nest. cada-cual-en-su-cubierta:
# none on ground it shuns. la-balsa-es-refugio: nor any it lately found no way to.
func _nearest_stash(creature: Creature, world: CreatureWorld) -> WorldItem:
	var best: WorldItem = null
	var best_dist: float = INF
	var reach_px: float = world.light_radius_px() + ADJACENT_TILES * CreatureNav.TILE
	var prowl_px: float = creature.data.prowl_tiles * CreatureNav.TILE
	var fires := world.lit_fires()
	var lamps: Array[LightSpot] = []
	if creature.data.fears_lamps:
		lamps = RaidLights.holding(world)
	for item: WorldItem in (world.food_ashore() if creature.data.keeps_off_rafts else world.food_pickups()):
		# noche-con-cuatro: how far first; every crab asks this of every piece of food, every step.
		var dist: float = creature.position.distance_to(item.position)
		if dist >= best_dist:
			continue
		if creature.data.spared_item_ids.has(item.item_id) or _let_be.has(item.get_instance_id()):
			continue
		if prowl_px > 0.0 and item.position.distance_to(creature.nest) > prowl_px:
			continue
		if _shuns_ground(creature, world, item.position):
			continue
		var lit := false
		for fire: Node2D in fires:
			lit = lit or fire.global_position.distance_to(item.position) < reach_px
		for lamp: LightSpot in lamps:
			lit = lit or lamp.global_position.distance_to(item.position) < (lamp.crab_radius_tiles + ADJACENT_TILES) * CreatureNav.TILE
		if not lit:
			best = item
			best_dist = dist
	return best


# los-ratones: a thief with `prowl_tiles` wanders round its nest, never farther than that.
func _wander(creature: Creature, world: CreatureWorld, delta: float) -> void:
	enter(State.WANDER)
	_wander_left_s -= delta
	if _wander_left_s <= 0.0:
		var around: Vector2 = creature.position
		var range_tiles: int = WANDER_RANGE_TILES
		if creature.data.prowl_tiles > 0.0:
			around = creature.nest
			range_tiles = mini(WANDER_RANGE_TILES, maxi(int(creature.data.prowl_tiles), 1))
		var offset := Vector2i(world.rng.randi_range(-range_tiles, range_tiles), world.rng.randi_range(-range_tiles, range_tiles))
		_wander_goal = CreatureNav.center_of(CreatureNav.cell_of(around) + offset)
		_wander_left_s = WANDER_S
	follow_path(creature, world, _ground(creature, world), _wander_goal, creature.data.speed_tiles_s * 0.5, delta)


# Runs along `direction`, turning aside when something blocks the way.
func _run(creature: Creature, world: CreatureWorld, direction: Vector2, delta: float) -> void:
	var dir: Vector2 = direction.normalized() if direction != Vector2.ZERO else Vector2.UP
	for turn: float in [0.0, PI / 2.0, -PI / 2.0, PI]:
		var heading: Vector2 = dir.rotated(turn)
		if step_toward(creature, world, creature.position + heading * CreatureNav.TILE, creature.data.speed_tiles_s, delta):
			if turn != 0.0 and state == State.FLEE:
				_flee_dir = heading
			return
