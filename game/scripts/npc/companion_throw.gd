class_name CompanionThrow
extends RefCounted
## yusnavy (npcs-dialogue "Companions"): what a companion's arm does, worked out on the host by the
## CompanionKeeper. Pure: a companion block, where it stands and what is round it in, a choice out.
## - Stones: the nearest creature that can be struck (Pelea.can_strike) and is on to someone (not
##   asleep, tangled or minding its own business: Pelea.is_unaware) within the block's stone range
##   takes a stone of `stone_damage` times its THROWN_DAMAGE factor (Yusnavy: 1 x 3).
## - The rope (ROPE_THROW): the nearest living player in the water within `ability_range_tiles` who
##   ran out of breath (winded) or whom a creature chases is hauled ashore beside the companion.
## - The arm: a crossing it swims (the route's riders swim) for more than `swim_injury_tiles` tiles
##   (the crossing's scroll over its shortest length) gives it `swim_injury_status_id`.
## Nothing here moves anything or knows of peers.


## The damage one of `block`'s stones does: its stone damage times its THROWN_DAMAGE factor.
static func stone_damage(block: CompanionData) -> float:
	if block == null:
		return 0.0
	return maxf(block.stone_damage, 0.0) * CompanionVitals.stat_factor(block, ModifierData.Stat.THROWN_DAMAGE)


## The creature among `creatures` that a companion of `block` standing at `at` throws at, or null:
## the nearest one within its stone range that can be struck and is on to someone.
static func stone_target(block: CompanionData, at: Vector2, creatures: Array[Node]) -> Creature:
	if block == null or block.stone_range_tiles <= 0.0:
		return null
	var reach: float = block.stone_range_tiles * CreatureNav.TILE
	var best: Creature = null
	var best_px: float = INF
	for node: Node in creatures:
		var creature := node as Creature
		if not Pelea.can_strike(creature) or Pelea.is_unaware(creature):
			continue
		var distance_px: float = creature.global_position.distance_to(at)
		if distance_px <= reach and distance_px < best_px:
			best = creature
			best_px = distance_px
	return best


## Whether `player` needs the rope: alive, on the island, in the water, and winded or chased.
static func needs_rope(player: PlayerBody, chased: bool) -> bool:
	if player == null or player.meters.dead or player.left_island or player.captive:
		return false
	if not TerrainQuery.is_water(player.terrain.terrain_at(player.cell())):
		return false
	return player.winded or chased


## The player among `players` that a companion of `block` at `at` throws its rope to, or null: the
## nearest one within its rope range that needs it. `chased`: the players a creature chases.
static func rope_target(block: CompanionData, at: Vector2, players: Array[PlayerBody], chased: Array[PlayerBody] = []) -> PlayerBody:
	if block == null or not block.abilities.has(CompanionData.Ability.ROPE_THROW) or block.ability_range_tiles <= 0.0:
		return null
	var reach: float = block.ability_range_tiles * CreatureNav.TILE
	var best: PlayerBody = null
	var best_px: float = INF
	for player: PlayerBody in players:
		if not needs_rope(player, chased.has(player)):
			continue
		var distance_px: float = player.global_position.distance_to(at)
		if distance_px <= reach and distance_px < best_px:
			best = player
			best_px = distance_px
	return best


## The tiles a companion swims on `route`: its shortest length at the crossing's scroll
## (`scroll_tiles_per_s`, times the route's speed) when its riders swim, else 0.
static func swim_tiles(route: RouteData, scroll_tiles_per_s: float) -> float:
	if route == null or not route.riders_swim:
		return 0.0
	return maxf(route.duration_s.x, 0.0) * maxf(scroll_tiles_per_s, 0.0) * maxf(route.speed_multiplier, 0.0)


## Whether swimming `route` hurts a companion of `block`: its swim is longer than the block's line.
static func hurts(block: CompanionData, route: RouteData, scroll_tiles_per_s: float) -> bool:
	if block == null or block.swim_injury_tiles <= 0.0 or block.swim_injury_status_id.is_empty():
		return false
	return swim_tiles(route, scroll_tiles_per_s) > block.swim_injury_tiles
