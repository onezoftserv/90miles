class_name NightRaid
extends CreatureBrain
## A raider of the night raid (island-threats "La cangrejera"): GATHER at the nest through the
## warning, MARCH on its quarry when the host's RaidDirector releases it, PINCH (a windup of one
## attack cooldown, then a bite, at most ThreatTuning.bites_per_raider of them), STEAL one food from
## the player it bit or from the ground and carry it home, HOLD at the edge of what it cannot enter
## (water, a lit fire's light, a beached raft), RETREAT home when it has bitten enough or the raid is
## called off. Home is `creature.nest`; a raider that got home is `gone` and the director removes it.
## It never enters water, so it never follows a player into the shallows.
## rodear-la-balsa: its way is planned round a beached raft and the lights it may not enter, and one
## called home that has no way there digs itself in where it is, so a raid always ends. la-balsa-es-refugio: one a
## raft was finished over gets off her first.
## creature-tells "Se cansan y se van": once it has its quarry in sight the march is a chase. A
## chase that outruns its leash, or whose player steps into the water, is given up: GIVE_UP (the
## tell), RETREAT to the nest, a rest there, and out again while the raid lasts. The raiders its
## pack call reaches go for the same player. During PINCH `windup` fills until the bite.

enum State {
	GATHER,
	MARCH,
	PINCH,
	STEAL,
	HOLD,
	RETREAT,
	GIVE_UP,
}

## Within this many tiles a raider is next to its quarry, a stash or its nest.
const ADJACENT_TILES: float = 1.5
const HOME_TILES: float = 0.75
const WANDER_RANGE_TILES: int = 3
const WANDER_S: float = 3.0
## rodear-la-balsa: a raider going home that stands still this long digs in.
const DIG_IN_S: float = 8.0
## la-balsa-es-refugio: how far one a raft was finished over looks for a way off her.
const OFF_TILES: int = 8

## Host: the director released the wave.
var released: bool = false
## Host: the raid is over; every raider goes home.
var called_home: bool = false
## Host: it reached its nest after the raid; the director removes it.
var gone: bool = false
## Host: the player this raider came out for (the director deals the wave round the party); null
## means the nearest living player.
var quarry: PlayerBody = null
var bites: int = 0

var _windup_s: float = 0.0
var _wander_left_s: float = 0.0
var _wander_goal: Vector2 = Vector2.ZERO
var _still_s: float = 0.0
# la-balsa-es-refugio: the cell it gets off a raft to.
var _off_cell: Vector2i = TerrainQuery.NO_CELL


func names() -> Array[StringName]:
	return [&"GATHER", &"MARCH", &"PINCH", &"STEAL", &"HOLD", &"RETREAT", &"GIVE_UP"]


## Sends the raider out (the warning is over).
func release() -> void:
	released = true


## Ends the raid for this raider: it goes home.
func call_home() -> void:
	called_home = true


# Dry land only; never into a fire's light (inside it, only outward) and never onto a beached raft.
func can_stand(creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	if not CreatureNav.is_open(world.nav.dry(), CreatureNav.cell_of(position)):
		return false
	# One that was there as she was finished walks off her.
	if world.on_raft(position) and not world.on_raft(creature.position):
		return false
	for fire: Node2D in world.lit_fires():
		var next: float = fire.global_position.distance_to(position)
		if next < world.light_radius_px() and next <= fire.global_position.distance_to(creature.position):
			return false
	# la-chismosa: a lit lamp or torch holds raiders out of its own radius the same way (by data).
	if RaidLights.blocks(world, creature.position, position):
		return false
	return true


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if gone:
		return
	if not released:
		enter(State.GATHER)
		return
	var data := creature.data
	var fire := _light_at(world, creature.position)
	if fire != null:
		enter(State.HOLD)
		forget_path()
		_windup_s = 0.0
		end_chase()
		give_up_phase = GiveUp.NONE
		_run(creature, world, creature.position - fire.global_position, delta)
		return
	if called_home or not creature.carried.is_empty() or bites >= world.threat.bites_per_raider:
		end_chase()
		give_up_phase = GiveUp.NONE
		_go_home(creature, world, delta)
		return
	if _walk_off(creature, world, delta):
		return
	if give_up_step(creature, world, delta, creature.nest, world.nav.dry(), State.GIVE_UP, State.RETREAT):
		return
	if chase_target != null:
		if not world.prey().has(chase_target):
			end_chase()
		elif must_give_up(creature, world):
			_windup_s = 0.0
			start_give_up(creature)
			give_up_step(creature, world, 0.0, creature.nest, world.nav.dry(), State.GIVE_UP, State.RETREAT)
			return
	var player := _player_target(creature, world)
	if player != null:
		if chase_target != null and player != chase_target:
			end_chase()
		_attack(creature, world, player, delta)
		return
	_windup_s = 0.0
	var stash := _nearest_stash(creature, world)
	if stash != null:
		if creature.position.distance_to(stash.position) <= ADJACENT_TILES * CreatureNav.TILE:
			_take_from_ground(creature, world, stash)
		else:
			enter(State.MARCH)
			follow_path(creature, world, world.nav.dry(), stash.position, data.speed_tiles_s, delta)
		return
	_hold(creature, world, delta)


# The light no raider stands in that reaches `position`: a lit fire's, or a lamp's.
func _light_at(world: CreatureWorld, position: Vector2) -> Node2D:
	var fire := world.fire_covering(position)
	return fire if fire != null else RaidLights.covering(world, position)


func _lit_for(_creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return _light_at(world, position) != null


# la-balsa-es-refugio: one a raft was finished over, or that the tide put on her, gets off her before anything else,
# whoever is aboard. True while it does; with no way off it goes on as it is.
func _walk_off(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	if not world.on_raft(creature.position):
		if _off_cell != TerrainQuery.NO_CELL:
			_off_cell = TerrainQuery.NO_CELL
			forget_path()
		return false
	var dry := world.nav.dry()
	if not CreatureNav.is_open(dry, _off_cell) or world.on_raft(CreatureNav.center_of(_off_cell)):
		_off_cell = _way_off(creature, world, dry, CreatureNav.cell_of(creature.position), OFF_TILES)
		if _off_cell == TerrainQuery.NO_CELL:
			return false
		forget_path()
	end_chase()
	give_up_phase = GiveUp.NONE
	_windup_s = 0.0
	enter(State.HOLD)
	follow_path(creature, world, dry, CreatureNav.center_of(_off_cell), creature.data.speed_tiles_s, delta)
	return true


# Next to the player: a windup of one cooldown, then a bite; food the player carries goes home with
# the raider. A player who stepped into shelter since is not bitten.
func _attack(creature: Creature, world: CreatureWorld, body: PlayerBody, delta: float) -> void:
	var data := creature.data
	# creature-tells: with the player in sight the march is a chase, and the pack is called to it.
	if chase_target != body and data.leash_tiles > 0.0 and creature.position.distance_to(body.global_position) <= data.sight_radius_tiles * CreatureNav.TILE:
		begin_chase(creature, world, body, true)
	if creature.position.distance_to(body.global_position) > ADJACENT_TILES * CreatureNav.TILE:
		_windup_s = 0.0
		enter(State.MARCH)
		follow_path(creature, world, world.nav.dry(), body.global_position, data.speed_tiles_s, delta)
		return
	enter(State.PINCH)
	creature.facing = (body.global_position - creature.position).normalized()
	_windup_s += delta
	creature.windup = windup_of(data, _windup_s)
	var due_s: float = data.attack_cooldown_s + world.line_wait_s(body)
	if _windup_s < due_s:
		return
	creature.windup = 0.0
	_windup_s -= due_s
	world.pinch(body, data)
	bites += 1
	if data.steal_from.has(CreatureData.StealSource.INVENTORY) and not CreatureWorld.carries_negator(data, body):
		var stack: InventorySlot = Creature.stack_of(body.inventory, body.inventory.held_food())
		var id: StringName = world.take_held(body, data.id)
		if not id.is_empty():
			creature.carry(id, 1, stack.uses_left, stack.spoil_left_s, body)
			forget_path()
			enter(State.STEAL)


# creature-tells: a called raider with no player of its own in reach turns on the caller's.
func join_chase(creature: Creature, world: CreatureWorld, target: PlayerBody) -> bool:
	if not released or gone or called_home or chase_target != null or give_up_phase != GiveUp.NONE:
		return false
	if not creature.carried.is_empty() or bites >= world.threat.bites_per_raider or state == State.PINCH:
		return false
	quarry = target
	chase_target = target
	chase_origin = creature.position
	forget_path()
	return true


func _take_from_ground(creature: Creature, world: CreatureWorld, stash: WorldItem) -> void:
	var id: StringName = stash.item_id
	var taken: int = world.take_from_pickup(stash, maxi(creature.data.steal_count, 1))
	if taken <= 0:
		return
	creature.carry(id, taken, stash.uses_left, stash.spoil_left_s)
	forget_path()
	enter(State.STEAL)


# Home along dry land: carrying (STEAL) or not (RETREAT); at the nest it is gone.
func _go_home(creature: Creature, world: CreatureWorld, delta: float) -> void:
	enter(State.STEAL if not creature.carried.is_empty() else State.RETREAT)
	if creature.position.distance_to(creature.nest) <= HOME_TILES * CreatureNav.TILE:
		gone = true
		return
	var from: Vector2 = creature.position
	follow_path(creature, world, world.nav.dry(), creature.nest, creature.data.speed_tiles_s, delta)
	_still_s = _still_s + delta if creature.position.is_equal_approx(from) else 0.0
	gone = _still_s >= DIG_IN_S


# The way round what a raider may not step on: a beached raft, a lit fire's light, a lamp's.
func _guarded(_creature: Creature, world: CreatureWorld, grid: AStarGrid2D) -> Array[Vector2i]:
	var found: Array[Vector2i] = raft_cells(world, grid)
	for fire: Node2D in world.lit_fires():
		add_round(found, grid, fire.global_position, world.light_radius_px() / CreatureNav.TILE)
	for spot: LightSpot in RaidLights.holding(world):
		add_round(found, grid, spot.global_position, spot.crab_radius_tiles)
	return found


# The player to go for: the quarry while it can be reached (alive, out of shelter, and carrying
# food or within sight); else the nearest other player out of shelter within sight.
func _player_target(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var sight_px: float = creature.data.sight_radius_tiles * CreatureNav.TILE
	var living := world.prey()
	var mine: PlayerBody = _quarry(creature, living)
	if mine != null and not world.is_sheltered(mine):
		if _has_food(mine) or creature.position.distance_to(mine.global_position) <= sight_px:
			return mine
	var best: PlayerBody = null
	var best_dist: float = sight_px
	for body: PlayerBody in living:
		var dist: float = creature.position.distance_to(body.global_position)
		if body != mine and dist <= best_dist and not world.is_sheltered(body):
			best = body
			best_dist = dist
	return best


# The quarry if it still lives on this island, else the nearest living player.
func _quarry(creature: Creature, living: Array[PlayerBody]) -> PlayerBody:
	if quarry != null and is_instance_valid(quarry) and living.has(quarry):
		return quarry
	var best: PlayerBody = null
	var best_dist: float = INF
	for body: PlayerBody in living:
		var dist: float = creature.position.distance_to(body.global_position)
		if dist < best_dist:
			best = body
			best_dist = dist
	return best


static func _has_food(body: PlayerBody) -> bool:
	return not body.inventory.held_food().is_empty()


# The nearest food on the ground a raider can reach without stepping into a fire's light.
func _nearest_stash(creature: Creature, world: CreatureWorld) -> WorldItem:
	if not creature.data.steal_from.has(CreatureData.StealSource.GROUND):
		return null
	var best: WorldItem = null
	var best_dist: float = INF
	var reach_px: float = world.light_radius_px() + ADJACENT_TILES * CreatureNav.TILE
	var fires := world.lit_fires()
	for item: WorldItem in world.food_ashore():
		var dist: float = creature.position.distance_to(item.position)
		if dist >= best_dist or world.in_water(item.position):
			continue
		var lit := false
		for fire: Node2D in fires:
			lit = lit or fire.global_position.distance_to(item.position) < reach_px
		if not lit and not RaidLights.near(world, item.position, ADJACENT_TILES * CreatureNav.TILE):
			best = item
			best_dist = dist
	return best


# Nothing to reach: it presses toward its sheltered quarry while that one carries food, stopping
# where it may not step (the shore, the light's edge, the raft); with no food to want, it mills.
func _hold(creature: Creature, world: CreatureWorld, delta: float) -> void:
	enter(State.HOLD)
	var mine: PlayerBody = _quarry(creature, world.prey())
	if mine != null and _has_food(mine):
		var goal: Vector2 = mine.global_position
		if CreatureNav.is_open(world.nav.dry(), CreatureNav.cell_of(goal)):
			follow_path(creature, world, world.nav.dry(), goal, creature.data.speed_tiles_s, delta)
		else:
			step_toward(creature, world, goal, creature.data.speed_tiles_s, delta)
		return
	_wander_left_s -= delta
	if _wander_left_s <= 0.0:
		var offset := Vector2i(world.rng.randi_range(-WANDER_RANGE_TILES, WANDER_RANGE_TILES), world.rng.randi_range(-WANDER_RANGE_TILES, WANDER_RANGE_TILES))
		_wander_goal = CreatureNav.center_of(CreatureNav.cell_of(creature.position) + offset)
		_wander_left_s = WANDER_S
	follow_path(creature, world, world.nav.dry(), _wander_goal, creature.data.speed_tiles_s * 0.5, delta)


# Runs along `direction`, turning aside when something blocks the way.
func _run(creature: Creature, world: CreatureWorld, direction: Vector2, delta: float) -> void:
	var dir: Vector2 = direction.normalized() if direction != Vector2.ZERO else Vector2.UP
	for turn: float in [0.0, PI / 2.0, -PI / 2.0, PI]:
		if step_toward(creature, world, creature.position + dir.rotated(turn) * CreatureNav.TILE, creature.data.speed_tiles_s, delta):
			return
