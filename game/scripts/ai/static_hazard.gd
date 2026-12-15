class_name StaticHazard
extends CreatureBrain
## A hazard that never moves and hurts whoever steps on it (los-erizos: a field of sea urchins on the
## reef flats). SET while nobody is on it. A player on foot or wading (not swimming over it, not
## dead) within its attack range is PRICKED: the data's damage and bleeding (CreatureWorld.strike),
## unless one of its ITEM_WORN → NEGATE counters holds (tire sandals on the feet), and then it
## BRISTLEs for `retreat_time_s`, while that player cannot be pricked again, so a player who keeps
## standing in it is pricked once per bristle, not every frame. It never chases. Struck, it breaks
## like any creature (its health).
##
## lo-que-se-pisa: the fire-ant mound on the dunes and the stingray in the shallows are the same
## brain. A hazard whose data has `contact_effects` gives those on a prick (the ants' venom) instead
## of the urchins' bleeding, after the data's damage; a CROUCHING → NEGATE counter spares a player
## who crouches or crawls through it (shuffling the feet past a stingray).
##
## los-gemelos (creatures-ai "Hazards in the shallows"): the shallows are swum (MovementModel), but
## the feet reach the bottom there, so a player swimming or diving on a shallows cell wades onto a
## hazard there; only a swimmer in deeper water passes over one. In the water a crouch is a dive, so
## a dive, or a swim with crouch still held once the dive ran out, is the stingray's shuffle.
##
## la-cantera (creatures-ai "The scorpion under the stone"): a hazard whose data is HIDDEN (the
## scorpion) hides while SET, drawn as a loose stone by its art, and shows only while it BRISTLEs
## (`shows`, from the synced state, so every peer agrees). A blow that leaves it alive brings it out
## for its retreat time (`on_struck`); the others still do nothing when struck.
##
## el-hoyo-azul (creatures-ai "Hazards in the water column"): a hazard whose data lives in deep water
## too (its domains name DEEP: the lionfish hanging in the blue hole) touches whoever is in the water
## within its reach, swimming, diving or wading, and nobody on land; the others keep the shallows' rule.
##
## Borrowed (los-erizos design.md): Shattered Pixel Dungeon's floor traps that fire on whoever steps
## on them, here visible and lasting; Don't Starve Together's worn-item immunity (the beekeeper hat).
## la-cantera: SPD's hidden traps found by probing (`Trap.reveal`), a blow being the probe, and Brogue
## CE's monsters that submerge and surface (`monsterCanSubmergeNow`).

enum State {
	SET,
	BRISTLE,
}

## Fallback touch reach in tiles when its data has none.
const DEFAULT_TOUCH_TILES: float = 0.55
## Fallback bristle when its data has no retreat time.
const DEFAULT_BRISTLE_S: float = 3.0

## How many pricks it has given (tests read it).
var pricks: int = 0
## How many times worn gear stopped a prick (tests read it).
var negated: int = 0

var _bristle_left_s: float = 0.0
## Instance id of each player pricked or shielded in this bristle.
var _spared: Dictionary[int, bool] = {}


func names() -> Array[StringName]:
	return [&"SET", &"BRISTLE"]


## It stays where it grew.
func can_stand(creature: Creature, _world: CreatureWorld, position: Vector2) -> bool:
	return position.distance_to(creature.nest) < 1.0


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if state == State.BRISTLE:
		_bristle_left_s -= delta
		if _bristle_left_s <= 0.0:
			_spared.clear()
			enter(State.SET)
	var on_it: Array[PlayerBody] = touching(creature, world)
	# lo-que-se-pisa: a player spared while set (a shuffle, worn sandals) is spared only while they
	# stay on it: stepping off and back on barefoot, or walking, is a new step.
	if state == State.SET:
		var here: Dictionary[int, bool] = {}
		for body: PlayerBody in on_it:
			here[body.get_instance_id()] = true
		for key: int in _spared.keys():
			if not here.has(key):
				_spared.erase(key)
	for body: PlayerBody in on_it:
		var key: int = body.get_instance_id()
		if _spared.has(key):
			continue
		_spared[key] = true
		if CreatureWorld.wears_negator(creature.data, body) or shuffles_past(creature.data, body):
			negated += 1
			continue
		_prick(body, creature.data, world)
		pricks += 1
		if body.global_position != creature.position:
			creature.facing = (body.global_position - creature.position).normalized()
		_bristle_left_s = bristle_s(creature.data)
		enter(State.BRISTLE)


## How long `data`'s hazard bristles after a prick (or, hidden, stays out after a blow).
static func bristle_s(data: CreatureData) -> float:
	return maxf(data.retreat_time_s, 0.5) if data.retreat_time_s > 0.0 else DEFAULT_BRISTLE_S


## la-cantera: whether `data` hides (CreatureData.Visibility.HIDDEN: the scorpion under its stone).
static func hides(data: CreatureData) -> bool:
	return data != null and data.visibility == CreatureData.Visibility.HIDDEN


## la-cantera: a hidden one shows only while it is out (BRISTLE), read from the synced state on every
## peer; the others always show.
func shows(creature: Creature) -> bool:
	return not hides(creature.data) or creature.state_id == State.BRISTLE


## la-cantera: struck and still alive, a hidden one comes out for its retreat time from the blow (a
## blow while it is out keeps it out at least that long); the others do nothing, as before.
func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	if not hides(creature.data):
		super(creature, world, by)
		return
	_bristle_left_s = maxf(bristle_left_s(), bristle_s(creature.data))
	enter(State.BRISTLE)


## la-cuera: what a cut on `body` is multiplied by: the CORAL_DAMAGE of what it wears when it stands
## in the water (shallows included), 1 on dry ground.
static func coral_factor(body: PlayerBody, world: CreatureWorld) -> float:
	if world == null or not world.in_water(body.global_position):
		return 1.0
	return Equipo.factor(body, ModifierData.Stat.CORAL_DAMAGE, ModifierData.Context.IN_WATER)


## lo-que-se-pisa: whether `body` crouches or crawls and `data` has a CROUCHING → NEGATE counter (a
## stingray flees from feet that shuffle).
static func shuffles_past(data: CreatureData, body: PlayerBody) -> bool:
	if not keeps_low(body):
		return false
	for counter: CreatureCounterData in data.counters:
		if counter.trigger == CreatureCounterData.Trigger.CROUCHING and counter.response == CreatureCounterData.Response.NEGATE:
			return true
	return false


# The data's damage, then its contact effects (the ants' venom), or the urchins' bleeding with none.
# la-cuera: a cut taken standing in the water (the reef shallows' urchins and stingray) is a coral cut,
# which a worn wetsuit's CORAL_DAMAGE modifier shrinks.
func _prick(body: PlayerBody, data: CreatureData, world: CreatureWorld) -> void:
	var damage: float = data.damage * coral_factor(body, world)
	if data.contact_effects.is_empty():
		body.meters.harm(damage, data.id)
		body.meters.set_status(DataEnums.Status.BLEEDING, true)
		return
	body.meters.harm(damage, data.id)
	for effect: EffectData in data.contact_effects:
		if effect != null:
			EffectApplier.apply(effect, body, body)


## lo-que-se-pisa, los-gemelos: whether `body` keeps low enough to shuffle: crouching or crawling on
## land, and in the water (where a crouch is a dive) diving, or swimming with crouch still held once
## the dive ran out.
static func keeps_low(body: PlayerBody) -> bool:
	match body.movement_state:
		MovementStep.Move.CROUCH, MovementStep.Move.CRAWL, MovementStep.Move.DIVE:
			return true
		MovementStep.Move.SWIM:
			return body.intent != null and body.intent.crouch
	return false


## el-hoyo-azul: whether `data`'s hazard hangs in the water column (its domains name DEEP: the
## lionfish), so a swimmer or a diver anywhere within its reach touches it.
static func in_the_water_column(data: CreatureData) -> bool:
	return data != null and data.domains.has(CreatureData.Domain.DEEP)


## los-gemelos: whether `body` is in the shallows, where a swimmer's feet reach the bottom: the cell
## under it on its own terrain (the one its movement swam, the tide's included), else the world's.
static func wades(body: PlayerBody, world: CreatureWorld) -> bool:
	var ground: TerrainQuery = body.terrain if body.terrain != null else (world.terrain if world != null else null)
	return ground != null and ground.terrain_at(body.cell()) == DataEnums.Terrain.SHALLOWS


## The players standing or wading on it now: within its reach, alive, not swimming over it (a swimmer
## in the shallows wades: los-gemelos). el-hoyo-azul: a hazard in the water column reaches whoever is in
## the water there, swimming or diving, and never someone on the bank beside it.
func touching(creature: Creature, world: CreatureWorld) -> Array[PlayerBody]:
	var reach_px: float = (creature.data.attack_range_tiles if creature.data.attack_range_tiles > 0.0 else DEFAULT_TOUCH_TILES) * CreatureNav.TILE
	var column: bool = in_the_water_column(creature.data)
	var found: Array[PlayerBody] = []
	for body: PlayerBody in world.players():
		if body.meters.dead:
			continue
		if column:
			if not world.in_water(body.global_position):
				continue
		elif CreatureWorld.is_swimming(body) and not wades(body, world):
			continue
		if body.global_position.distance_to(creature.position) <= reach_px:
			found.append(body)
	return found


## Seconds left of its bristle (0 while set).
func bristle_left_s() -> float:
	return _bristle_left_s if state == State.BRISTLE else 0.0
