class_name GasCloud
extends CreatureBrain
## la-plaga: a cloud of biting things over the ground at dusk (los mosquitos over the brush, los
## jejenes on the beach). It never moves and never strikes: while a player stands inside its
## `area_radius_tiles`, each of its METER_ADD `aura_effects` is applied as that much a second
## (mosquitoes: energy and Ánimo; jejenes: Ánimo). A player in the water is out of it, and so is a
## player a lit fire's light covers when the data has a SMOKE counter (the smoke keeps them off).
## HOVER while nobody is in it, BITE while someone is. Fire-shy clouds (a FIRE_LIGHT → DISPERSE
## counter) are also thinned by the spawner when a fire is lit, like the crabs.
## el-manzanillo: an APPLY_STATUS aura effect is started on every player under it while its own
## conditions hold (the manchineel tree's sap burns in the rain: WEATHER_IS squall); started again
## each tick, so it runs its seconds again from the moment the player steps out.
##
## Borrowed (la-plaga design.md): Brogue CE's and DCSS's gas clouds (an area that works on whoever
## stands in it, `updateGas`, `cloud_struct`), without the spreading; Don't Starve Together's
## mosquitoes at dusk only as the idea of an evening pest.

enum State {
	HOVER,
	BITE,
}

## Fallback radius in tiles when its data has none.
const DEFAULT_RADIUS_TILES: float = 3.0

## Seconds any player has spent bitten (tests read it).
var bitten_s: float = 0.0


func names() -> Array[StringName]:
	return [&"HOVER", &"BITE"]


## It stays where it rose.
func can_stand(creature: Creature, _world: CreatureWorld, position: Vector2) -> bool:
	return position.distance_to(creature.nest) < 1.0


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var inside: Array[PlayerBody] = bitten(creature, world)
	if inside.is_empty():
		if state != State.HOVER:
			enter(State.HOVER)
		return
	if state != State.BITE:
		enter(State.BITE)
	for body: PlayerBody in inside:
		for effect: EffectData in creature.data.aura_effects:
			if effect == null:
				continue
			if effect.kind == EffectData.Kind.METER_ADD and effect.meter != DataEnums.Meter.NONE:
				body.meters.add(effect.meter, effect.amount * delta, creature.data.id)
			elif effect.kind == EffectData.Kind.APPLY_STATUS:
				# Its own conditions are checked by the applier (the rain for the manchineel).
				EffectApplier.apply(effect, body, body)
		bitten_s += delta


## The players it bites now: alive, within its radius, out of the water, and not in a fire's smoke
## when the data says smoke keeps it off.
func bitten(creature: Creature, world: CreatureWorld) -> Array[PlayerBody]:
	var radius_px: float = (creature.data.area_radius_tiles if creature.data.area_radius_tiles > 0.0 else DEFAULT_RADIUS_TILES) * CreatureNav.TILE
	var smoke_safe: bool = smoked_off(creature.data)
	var found: Array[PlayerBody] = []
	for body: PlayerBody in world.players():
		if body.meters.dead or CreatureWorld.is_swimming(body):
			continue
		if body.global_position.distance_to(creature.position) > radius_px:
			continue
		if smoke_safe and world.fire_covering(body.global_position) != null:
			continue
		found.append(body)
	return found


## Whether a lit fire's smoke keeps this cloud off a player (a SMOKE counter).
static func smoked_off(data: CreatureData) -> bool:
	return CreatureBrain.counter_for(data, CreatureCounterData.Trigger.SMOKE) != null
