class_name StrayFollow
extends CreatureBrain
## The stray dog (perro-flaco "El perro flaco"). WANDER: an unfed stray keeps to the spot it was
## found at. Fed (its ITEM_FED counter: any food in the player's hand), it FOLLOWs whoever fed it
## for the counter's `duration_s`, on dry land only: it waits at the waterline and does not board a
## raft, so it stays on its island. While it follows, it BARKs at a threat before the threat
## arrives: a creature with a `scare_radius_tiles` (the ones the wildlife scatters from) that comes
## within that radius plus the dog's `hearing_radius_tiles`, so the bark comes before the wildlife
## goes. It turns to the threat, and barks again every `attack_cooldown_s` while one stays that
## near. Each bark is a noise of `emitted_noise_radius_tiles` on the world's bus, which a patrol
## boat that near answers like any noise: the dog warns its owner and gives them away. When the
## food's time is up it is HUNGRY (it still follows and barks) for `retreat_time_s`; fed again in
## that time it stays, otherwise it LEAVEs: it walks back to its spot and is a stray again, and can
## be fed again by anyone. A fish in the water (a shark) is barked at only while its owner swims.
## Numbers are the creature file's; this script names none of its own but the wander's.

enum State {
	WANDER,
	FOLLOW,
	BARK,
	HUNGRY,
	LEAVE,
}

const SOURCE: StringName = &"bark"
const WANDER_RANGE_TILES: int = 3
const WANDER_S: float = 4.0
const HOME_TILES: float = 0.75
## A threat is forgotten once it is this many tiles past the range it was heard at.
const FORGET_TILES: float = 2.0

## Host: whoever fed it last; null for a stray.
var owner: PlayerBody = null
## Host: seconds of following its last meal still buys, and of hunger left after that.
var fed_left_s: float = 0.0
var hungry_left_s: float = 0.0
## Host: how many times it has barked, and what it last barked at.
var barks: int = 0
var last_threat: Node2D = null

var _bark_left_s: float = 0.0
var _cooldown_s: float = 0.0
var _heard: Dictionary[int, bool] = {}
var _wander_left_s: float = 0.0
var _wander_goal: Vector2 = Vector2.ZERO


func names() -> Array[StringName]:
	return [&"WANDER", &"FOLLOW", &"BARK", &"HUNGRY", &"LEAVE"]


func can_stand(_creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	return CreatureNav.is_open(world.nav.dry(), CreatureNav.cell_of(position))


## Fed: it follows `by` from now, for the counter's time. Anyone may feed it, a new hand takes it over.
func fed(creature: Creature, by: PlayerBody, counter: CreatureCounterData) -> bool:
	owner = by
	fed_left_s = counter.duration_s
	hungry_left_s = creature.data.retreat_time_s
	forget_path()
	enter(State.FOLLOW)
	return true


## True while it follows somebody (fed or hungry).
func following() -> bool:
	return owner != null


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var data := creature.data
	_cooldown_s = maxf(_cooldown_s - delta, 0.0)
	if owner != null and (not is_instance_valid(owner) or not world.players().has(owner)):
		_leave()
	if owner == null:
		if state == State.LEAVE and creature.position.distance_to(creature.nest) > HOME_TILES * CreatureNav.TILE:
			follow_path(creature, world, world.nav.dry(), creature.nest, data.speed_tiles_s, delta)
			return
		enter(State.WANDER)
		_wander(creature, world, delta)
		return
	fed_left_s -= delta
	if fed_left_s <= 0.0:
		hungry_left_s -= delta
		if hungry_left_s <= 0.0:
			_leave()
			return
	if _bark_left_s > 0.0:
		_bark_left_s -= delta
		enter(State.BARK)
		return
	var threat: Creature = _sense(creature, world)
	if threat != null and _cooldown_s <= 0.0:
		_bark(creature, world, threat)
		return
	enter(State.HUNGRY if fed_left_s <= 0.0 else State.FOLLOW)
	var gap: float = creature.position.distance_to(owner.global_position)
	if gap > data.attack_range_tiles * CreatureNav.TILE and not CreatureBrain.out_of_reach(creature, world, owner):
		follow_path(creature, world, world.nav.dry(), owner.global_position, data.speed_tiles_s, delta)


## The threats it would bark at now: `world.threats()` within each one's scare radius plus its own
## hearing; a water-only one that is no patrol counts only while its owner is in the water.
func threats_near(creature: Creature, world: CreatureWorld) -> Array[Creature]:
	var found: Array[Creature] = []
	var wet: bool = owner != null and is_instance_valid(owner) and (world.in_water(owner.global_position) or CreatureWorld.is_swimming(owner))
	for threat: Creature in world.threats(creature):
		var reach: float = (threat.data.scare_radius_tiles + creature.data.hearing_radius_tiles) * CreatureNav.TILE
		var gap: float = threat.position.distance_to(creature.position)
		var key: int = threat.get_instance_id()
		if gap > reach:
			if gap > reach + FORGET_TILES * CreatureNav.TILE:
				_heard.erase(key)
			continue
		if not wet and not threat.data.domains.has(CreatureData.Domain.LAND) and not threat.data.creature_tags.has(DataEnums.CreatureTag.PATROL):
			continue
		found.append(threat)
	return found


# The threat to bark at: one that has just come into range, or any still in range (the cooldown
# spaces the barks).
func _sense(creature: Creature, world: CreatureWorld) -> Creature:
	var near: Array[Creature] = threats_near(creature, world)
	for threat: Creature in near:
		if not _heard.has(threat.get_instance_id()):
			return threat
	return near[0] if not near.is_empty() else null


func _bark(creature: Creature, world: CreatureWorld, threat: Creature) -> void:
	_heard[threat.get_instance_id()] = true
	last_threat = threat
	barks += 1
	creature.voice_serial += 1
	_bark_left_s = creature.data.windup_s
	_cooldown_s = creature.data.attack_cooldown_s
	if threat.position != creature.position:
		creature.facing = (threat.position - creature.position).normalized()
	forget_path()
	enter(State.BARK)
	if creature.data.emitted_noise_radius_tiles > 0.0 and is_instance_valid(world.events):
		world.events.make_noise(creature.position, creature.data.emitted_noise_radius_tiles, SOURCE)


func _leave() -> void:
	owner = null
	fed_left_s = 0.0
	_bark_left_s = 0.0
	_heard.clear()
	forget_path()
	enter(State.LEAVE)


func _wander(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_wander_left_s -= delta
	if _wander_left_s <= 0.0:
		_wander_left_s = WANDER_S
		var home: Vector2i = CreatureNav.cell_of(creature.nest)
		var cell := home + Vector2i(world.rng.randi_range(-WANDER_RANGE_TILES, WANDER_RANGE_TILES), world.rng.randi_range(-WANDER_RANGE_TILES, WANDER_RANGE_TILES))
		_wander_goal = CreatureNav.center_of(cell) if CreatureNav.is_open(world.nav.dry(), cell) else creature.position
	if creature.position.distance_to(_wander_goal) > ARRIVE_PX:
		follow_path(creature, world, world.nav.dry(), _wander_goal, creature.data.speed_tiles_s * 0.5, delta)
