class_name SmokeSignTuning
extends Resource
## The numbers of the smoke seen inland (el-humito), in game/resources/smoke_sign_tuning.tres. Drawing
## and one line only: nothing here changes the simulation.

const PATH: String = "res://resources/smoke_sign_tuning.tres"

## People closer than this to each other share one smoke.
@export var camp_tiles: float
## This peer's player has met a smoke once this near its people, with them in view.
@export var met_tiles: float
## Seconds an island stands before the player remarks on the smoke, the seconds the remark shows, and
## how many islands of a run it is said on.
@export var line_delay_s: float
@export var line_s: float
@export var lines_a_run: int
## The smoke's loop, cells of `size_px` in a row (tools/art/smoke.py), and the seconds each one shows.
@export var sheet: Texture2D
@export var size_px: Vector2
@export var cell_s: float

static var _standard: SmokeSignTuning = null


static func standard() -> SmokeSignTuning:
	if _standard == null:
		_standard = load(PATH) as SmokeSignTuning
	return _standard
