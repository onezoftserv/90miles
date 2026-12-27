class_name WaterTuning
extends Resource
## del-agua-a-la-balsa (art-pass "Into the water and out of it"): how a body goes into the water, comes out of
## it and stirs it, in whole pixels and steps. Drawing only: no body moves by it. `water_tuning.tres` is the
## game's. A figure's sink is how many px it is drawn below where it stands, the water line staying on its feet
## line: 0 stands dry, SWIM_SINK shows what a swimmer shows, and past a figure's height nothing shows.

const PATH: String = "res://resources/water_tuning.tres"
const SWIM_SINK: int = int(PlayerPose.SWIM_DROP_PX)
## A figure this far down has gone under.
const UNDER: int = 30

@export_group("Pictures")
@export var splash_texture: Texture2D
@export var small_splash_texture: Texture2D
## A ring that opens (RING_FRAMES), a swimmer's wake and loose foam.
@export var ring_texture: Texture2D
@export var wake_texture: Texture2D
@export var foam_texture: Texture2D

@export_group("Wading")
## The sink for each `wade_step_px` of water between a body in the shallows and the nearest dry ground.
@export var wade: PackedInt32Array = []
@export var wade_step_px: float = 4.0
## The same for deep water off a beach: the few steps of sand before the bottom is gone.
@export var slope: PackedInt32Array = []
## Px a second a figure sinks or rises where the bottom falls away under it.
@export var wade_px_s: float = 70.0
## Seconds between two rings round a body that stands in the water.
@export var ring_every_s: float = 1.1

@export_group("Falling in")
## Seconds in the air from a deck, from low ground and from a cliff, and how high the arc goes.
@export var fall_s: float = 0.38
@export var step_off_s: float = 0.24
@export var cliff_s: float = 0.3
@export var hop_px: float = 7.0
@export var step_off_px: float = 3.0
## How far over the water the top of a cliff is drawn.
@export var cliff_px: float = 14.0
## Px a second a figure goes down through the line, and the seconds it stays under.
@export var plunge_px_s: float = 260.0
@export var under_s: float = 0.24
## How it comes up: px over or under a swimmer's own sink, a step each `bob_step_s`.
@export var bob: PackedInt32Array = []
@export var bob_step_s: float = 0.06
## Diving: seconds to go under.
@export var duck_s: float = 0.14
## Pushing off a deck's edge: seconds before it totters, and its lean over the edge, a step each `totter_step_s`.
@export var totter_from_s: float = 0.2
@export var totter: PackedInt32Array = []
@export var totter_step_s: float = 0.1

@export_group("Climbing out")
## While it holds on to climb: how much higher than a swimmer it is drawn, a step each `haul_step_s`.
@export var haul: PackedInt32Array = []
@export var haul_step_s: float = 0.12
## How far from itself it reaches for the side of the hull.
@export var reach_px: float = 12.0
## Seconds to heave itself over the edge, then how fast it walks to its place aboard.
@export var heave_s: float = 0.62
@export var walk_px_s: float = 88.0
@export var walk_most_s: float = 0.55
## Seconds it drips, and drops a second at first.
@export var drip_s: float = 2.6
@export var drips_per_s: float = 11.0

@export_group("Swimming")
## A swimmer who keeps up with a vessel: seconds still before it shows, and the pace of its strokes in tiles a
## second.
@export var keep_after_s: float = 0.35
@export var keep_tiles_s: float = 2.0
## A body moved farther than this at once was put there: nothing of the way is shown.
@export var far_px: float = 96.0

static var _standard: WaterTuning = null


static func standard() -> WaterTuning:
	if _standard == null:
		_standard = load(PATH) as WaterTuning
	return _standard


## The sink of a body that has `px` of shallow water between it and dry ground.
func wade_sink(px: float) -> int:
	var index: int = floori(minf(px, 1000.0) / maxf(wade_step_px, 0.01))
	return wade[index] if index >= 0 and index < wade.size() else SWIM_SINK


## The sink of a body in deep water `px` off a beach.
func slope_sink(px: float) -> int:
	var index: int = floori(minf(px, 1000.0) / maxf(wade_step_px, 0.01))
	return slope[index] if index >= 0 and index < slope.size() else SWIM_SINK
