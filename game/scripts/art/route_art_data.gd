class_name RouteArtData
extends Resource
## The escape routes' carriers as they are drawn (art-carriers), only in
## res://assets/art/creatures/route_art.tres: the dolphin pod at dawn, the fishing boat at its lamp's
## hour and Vieja in her net, as their sightings show them off the beach, and the pod as it swims
## beside its riders on the crossing. Drawing only: nothing here is read by the simulation.

const STANDARD_PATH: String = "res://assets/art/creatures/route_art.tres"
const DOLPHIN_SURFACE: StringName = &"surface"
const DOLPHIN_DIVE: StringName = &"dive"
const BOAT_LAMP: StringName = &"lamp"
const TURTLE_CAUGHT: StringName = &"caught"
const TURTLE_SWIM: StringName = &"swim"

## A dolphin's back breaking the water, side-on, facing east: SURFACE (ripple, rise, arc, blow)
## then DIVE (sink, splash), 24x16, the water line at `dolphin_water_row`.
@export var dolphin: SpriteFrames
## The row of a dolphin frame the sea's surface lies on; the frame stands on it.
@export var dolphin_water_row: int = 12
## Where each dolphin of the pod surfaces, from the sighting's origin, and how many frames along
## its loop it starts (so the pod is out of step).
@export var pod_offsets: Array[Vector2] = []
@export var pod_phases: Array[int] = []
## Where the pod swims on the crossing, from the deck's centre (its riders swim there).
@export var crossing_pod_offsets: Array[Vector2] = []
## Frames of rest under the water between two surfacings.
@export var pod_rest_frames: int = 4
## The fishing boat side-on, facing east: LAMP (a bob, the lamp bright and dim), 64x32.
@export var fishing_boat: SpriteFrames
## The row of a boat frame its water line lies on.
@export var boat_water_row: int = 27
## Vieja from above, head north: CAUGHT (in the ghost net) and SWIM, 64x32, centred.
@export var turtle: SpriteFrames


static func standard() -> RouteArtData:
	return load(STANDARD_PATH) as RouteArtData


## The dolphin's frame `step` frames into its loop: the surfacing, the dive, then rest (null).
func dolphin_texture(step: int) -> Texture2D:
	if dolphin == null:
		return null
	var up: int = dolphin.get_frame_count(DOLPHIN_SURFACE)
	var down: int = dolphin.get_frame_count(DOLPHIN_DIVE)
	var index: int = posmod(step, dolphin_loop())
	if index < up:
		return dolphin.get_frame_texture(DOLPHIN_SURFACE, index)
	if index < up + down:
		return dolphin.get_frame_texture(DOLPHIN_DIVE, index - up)
	return null


## Frames in one dolphin loop: up, down and the rest under water.
func dolphin_loop() -> int:
	if dolphin == null:
		return 1
	return maxi(dolphin.get_frame_count(DOLPHIN_SURFACE) + dolphin.get_frame_count(DOLPHIN_DIVE) + pod_rest_frames, 1)
