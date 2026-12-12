class_name SightingArt
extends Resource
## The escape routes' sightings drawn (route sightings art pass): the dolphin pod breaking water, the
## fishing boat with its masthead lamp, and La Vieja the loggerhead, caught in a ghost net, freed, and
## swimming. RouteSightingLook shows the animation `animation_for` picks from the sighting's vessel and
## care stage, each frame centred on the sighting's origin and moved by its vessel's offset. Art data
## only: nothing here changes the simulation.

const STANDARD_PATH: String = "res://assets/art/creatures/sighting_art.tres"

## The pod's one loop, the boat's bob, and the turtle's three looks.
const POD_SWIM: StringName = &"swim"
const BOAT_IDLE: StringName = &"idle"
const TURTLE_NETTED: StringName = &"netted"
const TURTLE_FREED: StringName = &"freed"
const TURTLE_SWIM: StringName = &"swim"
const NO_ANIMATION: StringName = &""

## Three dolphins arching in turn, 48x16, water line about row 11.
@export var dolphin_pod: SpriteFrames = null
## The fishing boat side-on, bow toward +x, 48x32, water line on row 26.
@export var fishing_boat: SpriteFrames = null
## La Vieja from above, head toward +x, 32x24: netted, freed and swim.
@export var turtle: SpriteFrames = null
## Where each vessel's centred frame stands from the sighting's origin (DataEnums.Vessel -> px), so its
## water line sits a little under the origin. A vessel this does not name stands on the origin.
@export var offsets: Dictionary[int, Vector2] = {}

static var _standard: SightingArt = null


## The shipped sighting art.
static func standard() -> SightingArt:
	if _standard == null:
		_standard = load(STANDARD_PATH) as SightingArt
	return _standard


## The frames of a sighting of `vessel`: the pod, the turtle, or the boat for any other carrier.
func frames_for(vessel: int) -> SpriteFrames:
	match vessel:
		DataEnums.Vessel.DOLPHIN_POD:
			return dolphin_pod
		DataEnums.Vessel.TURTLE:
			return turtle
	return fishing_boat


func offset_for(vessel: int) -> Vector2:
	return offsets.get(vessel, Vector2.ZERO)


## The animation a sighting of `vessel` at care stage `stage` (RouteSighting.Stage) plays: the pod and
## the boat their one loop; the turtle netted until she is freed, calm while she is fed, swimming once
## she takes riders. Nothing once a tended carrier is gone.
static func animation_for(vessel: int, stage: int) -> StringName:
	if stage == RouteSighting.Stage.GONE:
		return NO_ANIMATION
	match vessel:
		DataEnums.Vessel.DOLPHIN_POD:
			return POD_SWIM
		DataEnums.Vessel.TURTLE:
			match stage:
				RouteSighting.Stage.FREE:
					return TURTLE_NETTED
				RouteSighting.Stage.FEED:
					return TURTLE_FREED
			return TURTLE_SWIM
	return BOAT_IDLE
