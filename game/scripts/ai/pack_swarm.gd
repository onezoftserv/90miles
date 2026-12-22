class_name PackSwarm
extends CreatureBrain
## A school of small fast fish that goes for shiny things in the water (las-picuas: the barracuda).
## Each fish MILLs round where its school spawned. A player in the water within its sight who
## carries something shiny (the SHINY tag: a mirror, a lure, a broken bottle) makes it DART in and
## bite (the data's damage, no bleeding), BACK off for its attack cooldown, and dart again. A shiny
## thing lying in the water within sight is a decoy: the school mills round it and bites nobody.
## Struck, a fish darts at the striker if they are in the water, shiny or not. Once
## `flee_after_group_deaths` of its kind have died on the island, every fish SCATTERs for good.
## It never leaves the water nor goes past its leash.
##
## Borrowed (las-picuas design.md): Don't Starve Together's hound packs (fast, weak, many) and Brogue
## CE's jackals (a pack that rushes), SPD's piranhas (water only).

enum State {
	MILL,
	DART,
	BACK,
	SCATTER,
}

const SHINY: DataEnums.ItemTag = DataEnums.ItemTag.SHINY
## Mill orbit round the school's spot, tiles, and its turn rate.
const MILL_RADIUS_TILES: float = 1.5
const MILL_RATE: float = 0.8
## Mill speed as a share of its dart speed.
const MILL_SPEED_SHARE: float = 0.3
## Defaults when its data leaves them out.
const DEFAULT_SIGHT_TILES: float = 5.0
const DEFAULT_LEASH_TILES: float = 8.0
const DEFAULT_BITE_TILES: float = 0.7

## Who it darts at (null while milling).
var quarry: PlayerBody = null
## How many bites it has landed (tests read it).
var bites: int = 0

var _clock_s: float = 0.0
var _back_left_s: float = 0.0
var _kills_at_start: int = -1
var _phase: float = -1.0


func names() -> Array[StringName]:
	return [&"MILL", &"DART", &"BACK", &"SCATTER"]


## Water only.
func can_stand(_creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return world.in_water(position)


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_clock_s += delta
	if _phase < 0.0:
		_phase = float(hash(String(creature.name)) & 0xff) / 256.0 * TAU
	if _kills_at_start < 0:
		_kills_at_start = world.record.kill_count(creature.data.id) if world.record != null else 0
	if state != State.SCATTER and broken(creature, world):
		quarry = null
		enter(State.SCATTER)
		# la-hazana: a broken school is written in every libreta (once a run).
		var session := CoopSession.of(creature)
		if session != null:
			session.tell_feat(StringName("break_%s" % creature.data.id))
	match state:
		State.MILL:
			var decoy: Vector2 = decoy_at(creature, world)
			_mill(creature, world, decoy if decoy.is_finite() else creature.nest, delta)
			if not decoy.is_finite():
				var found := shiny_swimmer(creature, world)
				if found != null:
					quarry = found
					enter(State.DART)
		State.DART:
			if not _still_after(creature, world):
				quarry = null
				enter(State.MILL)
				return
			step_toward(creature, world, quarry.global_position, _speed(creature), delta)
			if quarry.global_position.distance_to(creature.position) <= _bite_px(creature):
				world.pinch(quarry, creature.data)
				bites += 1
				_back_left_s = maxf(creature.data.attack_cooldown_s, 0.2)
				enter(State.BACK)
		State.BACK:
			_back_left_s -= delta
			if quarry != null and is_instance_valid(quarry):
				var away: Vector2 = creature.position - quarry.global_position
				if away.length() > 0.001:
					step_toward(creature, world, creature.position + away.normalized() * CreatureNav.TILE, _speed(creature) * 0.5, delta)
			if _back_left_s <= 0.0:
				enter(State.DART if _still_after(creature, world) else State.MILL)
		State.SCATTER:
			var near := _nearest_player(creature, world)
			if near != null:
				var away: Vector2 = creature.position - near.global_position
				if away.length() > 0.001:
					step_toward(creature, world, creature.position + away.normalized() * CreatureNav.TILE, _speed(creature), delta)


## Whether the school is broken: `flee_after_group_deaths` of its kind died on the island since it
## came (0 in its data: never).
func broken(creature: Creature, world: CreatureWorld) -> bool:
	var limit: int = creature.data.flee_after_group_deaths
	if limit <= 0 or world.record == null:
		return false
	return world.record.kill_count(creature.data.id) - _kills_at_start >= limit


## The nearest player in the water within its sight who carries something shiny, or null.
func shiny_swimmer(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var sight_px: float = _sight_tiles(creature) * CreatureNav.TILE
	var best: PlayerBody = null
	var best_px: float = INF
	for body: PlayerBody in world.players():
		if body.meters.dead or not _in_water(world, body):
			continue
		if body.inventory == null or body.inventory.count_tag(SHINY) <= 0:
			continue
		var gap: float = body.global_position.distance_to(creature.position)
		if gap <= sight_px and gap < best_px and _within_leash(creature, body.global_position):
			best = body
			best_px = gap
	return best


## Where the nearest shiny thing lying in the water within its sight is, or INF.
func decoy_at(creature: Creature, world: CreatureWorld) -> Vector2:
	if world.pickups == null:
		return Vector2.INF
	var sight_px: float = _sight_tiles(creature) * CreatureNav.TILE
	var best: Vector2 = Vector2.INF
	var best_px: float = INF
	for node: Node in world.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.count <= 0 or item.is_queued_for_deletion():
			continue
		# How far first: every fish asks this of every thing on the island, every tick.
		var gap: float = item.global_position.distance_to(creature.position)
		if gap > sight_px or gap >= best_px:
			continue
		var data := GameState.content.get_entry(&"items", item.item_id) as ItemData
		if data != null and data.tags.has(SHINY) and world.in_water(item.global_position):
			best = item.global_position
			best_px = gap
	return best


func is_after_someone() -> bool:
	return chase_target != null or quarry != null


## la-pelea: struck, it darts at the striker if they are in the water (the school is not broken).
func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	if state == State.SCATTER or by == null or not is_instance_valid(by) or not _in_water(world, by):
		return
	quarry = by
	enter(State.DART)


func _still_after(creature: Creature, world: CreatureWorld) -> bool:
	if quarry == null or not is_instance_valid(quarry) or quarry.meters.dead:
		return false
	if not _in_water(world, quarry) or not _within_leash(creature, quarry.global_position):
		return false
	if decoy_at(creature, world).is_finite():
		return false
	return quarry.global_position.distance_to(creature.position) <= _sight_tiles(creature) * CreatureNav.TILE * 1.5


func _mill(creature: Creature, world: CreatureWorld, round_point: Vector2, delta: float) -> void:
	var angle: float = _phase + _clock_s * MILL_RATE
	var spot: Vector2 = round_point + Vector2.from_angle(angle) * MILL_RADIUS_TILES * CreatureNav.TILE
	step_toward(creature, world, spot, _speed(creature) * MILL_SPEED_SHARE, delta)


func _nearest_player(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var best: PlayerBody = null
	var best_px: float = _sight_tiles(creature) * CreatureNav.TILE
	for body: PlayerBody in world.players():
		var gap: float = body.global_position.distance_to(creature.position)
		if gap < best_px:
			best = body
			best_px = gap
	return best


static func _in_water(world: CreatureWorld, body: PlayerBody) -> bool:
	return world.in_water(body.global_position) or CreatureWorld.is_swimming(body)


func _within_leash(creature: Creature, at: Vector2) -> bool:
	var leash: float = creature.data.leash_tiles if creature.data.leash_tiles > 0.0 else DEFAULT_LEASH_TILES
	return at.distance_to(creature.nest) <= leash * CreatureNav.TILE


func _speed(creature: Creature) -> float:
	return creature.data.speed_tiles_s if creature.data.speed_tiles_s > 0.0 else 3.0


func _sight_tiles(creature: Creature) -> float:
	return creature.data.sight_radius_tiles if creature.data.sight_radius_tiles > 0.0 else DEFAULT_SIGHT_TILES


func _bite_px(creature: Creature) -> float:
	return (creature.data.attack_range_tiles if creature.data.attack_range_tiles > 0.0 else DEFAULT_BITE_TILES) * CreatureNav.TILE
