class_name DriftTuning
extends Resource
## The numbers of the drift at sea (tarp-sail, gulf-stream; crossing "Steering and current"):
## game/resources/drift_tuning.tres. How hard a route is pushed is the route's own
## `current_tiles_per_s` (0 on the coast routes); everything else about the drift is here.

const PATH: String = "res://resources/drift_tuning.tres"

## With any rider aboard (and no navigator), the push is cut to this share: someone steers.
@export var steered_factor: float = 0.25
## A rider of this background aboard cancels the push.
@export var navigator_background_id: StringName = &"maestro"
## A rider with at least this level of Navegación (la-practica) aboard cancels the push.
@export var navigator_skill_level: int = 2
## las-cartas: a rider carrying something with each of these capabilities aboard cancels the push:
## the compass steers, the charts read the stream (items, never ids, so another tool that steers
## counts too). The secret broken compass and the map without north carry neither.
@export var navigator_capabilities: Array[DataEnums.Capability] = [DataEnums.Capability.STEER, DataEnums.Capability.NAVIGATE_STREAM]
## A set sail in a squall's window catches the wrong wind: the push times this, and no steering or
## navigator holds it. Furl it.
@export var wrong_wind_factor: float = 3.0
## deriva-a-la-vista: the crossing HUD warns once the vessel, still pushed, has drifted this share of
## the way to the overshoot line, and its drift gauge turns alert red there.
@export var warn_share: float = 0.6
## Energy every living rider loses when the vessel is carried past the next island (overshoot).
@export var overshoot_energy: float = 30.0

static var _standard: DriftTuning = null


## The game's tuning, loaded once.
static func standard() -> DriftTuning:
	if _standard == null:
		_standard = load(PATH) as DriftTuning
		if _standard == null:
			_standard = DriftTuning.new()
	return _standard
