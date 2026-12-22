class_name RunSaveTuning
extends Resource
## la-pausa-larga: how a solo run that has to stop is kept.

const PATH: String = "res://resources/run_save_tuning.tres"

## Seconds between two saves of a run being played. What a cut can take back is at most this much.
@export var every_s: float = 3.0
## A copy of the game that has a run open says so with every save; after this long in silence it is gone.
@export var silent_after_s: float = 9.0
## The harm done on an island that stays done when the island is begun again.
@export var kept_flags: Array[StringName] = []


static func standard() -> RunSaveTuning:
	return load(PATH) as RunSaveTuning
