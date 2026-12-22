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
## The wisp: its box on the view's edge, how many puffs climb it, how long one takes, how far it sways,
## and the radius of a grown puff.
@export var size_px: Vector2
@export var puffs: int
@export var rise_s: float
@export var sway_px: float
@export var puff_px: float
@export var smoke_color: Color
@export var shade_color: Color
@export var outline_color: Color
@export var ember_color: Color


static func standard() -> SmokeSignTuning:
	return load(PATH) as SmokeSignTuning
