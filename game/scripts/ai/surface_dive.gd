class_name SurfaceDive
extends CreatureBrain
## la-fauna-del-cruce (BESTIARY #25, the sperm whale): a set piece on a crossing that harms nobody.
## It SURFACEs at its station off the vessel's side, BREATHEs there for `circle_time_s.x`, its
## sighting effects reaching each rider who sees it, then DIVEs: its wake rocks the vessel once for
## `vessel_damage`, and it is gone DIVE_S later. It never attacks, steals or answers a shoo. Off a
## crossing it does nothing.

enum State {
	SURFACE,
	BREATHE,
	DIVE,
}

const DIVE_S: float = 3.0
const EPSILON_S: float = 0.0001

## Whether its wake has rocked the vessel (tests read it).
var waked: bool = false
var _breathe_s: float = 0.0
var _dive_s: float = 0.0


func names() -> Array[StringName]:
	return [&"SURFACE", &"BREATHE", &"DIVE"]


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var crossing: Crossing = world.crossing
	if crossing == null:
		return
	if history.is_empty():
		enter(State.SURFACE)
	match state:
		State.SURFACE:
			if not step_toward(creature, world, creature.nest, creature.data.speed_tiles_s, delta):
				enter(State.BREATHE)
				Sightings.see(creature, world)
		State.BREATHE:
			_breathe_s += delta
			Sightings.see(creature, world)
			if _breathe_s + EPSILON_S >= creature.data.circle_time_s.x:
				_dive(creature, crossing)
		State.DIVE:
			_dive_s += delta
			if _dive_s + EPSILON_S >= DIVE_S:
				creature.queue_free()


func _dive(creature: Creature, crossing: Crossing) -> void:
	enter(State.DIVE)
	if waked or creature.data.vessel_damage <= 0.0:
		return
	waked = true
	crossing.hit_vessel(creature.data.vessel_damage)
