class_name FlareTuning
extends Resource
## The numbers of a thrown flare (bengala): game/resources/flare_tuning.tres. How far it flies and
## how long it burns are on the flare item's own use (its DECOY effect's radius_tiles and
## duration_s); what a patrol does about it is on the patrol (PatrolData.decoy_sight_tiles).

const PATH: String = "res://resources/flare_tuning.tres"

## The light a burning flare gives.
@export var light: LightKind = null
## A flare burns this many times as fast under a weather that puts fires out (a squall).
@export var wet_burn_mult: float = 3.0
## The throw is sampled every this many tiles when its landing spot is looked for.
@export var sample_tiles: float = 0.25
## No more than this many flares burn at once on an island; one more is refused.
@export var max_burning: int = 4

static var _standard: FlareTuning = null


static func standard() -> FlareTuning:
	if _standard == null:
		_standard = load(PATH) as FlareTuning
		if _standard == null:
			_standard = FlareTuning.new()
	return _standard
