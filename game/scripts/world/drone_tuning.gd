class_name DroneTuning
extends Resource
## el-dron (content-data "The drone's data"): the drone's numbers, only in
## res://resources/drone_tuning.tres (the script has no defaults, like LightningTuning). Its set piece
## (set_pieces/the_drone.tres) holds where it comes and how often; this holds when in the stay it comes,
## how it flies, how far it sees a wave, the wave's hold, the run flag a wave seen sets, and its drawing
## and sound. Its prompt and lines are HUD text. All numbers are provisional until a playtest.

const PATH: String = "res://resources/drone_tuning.tres"

## The set piece it flies for.
@export var piece_id: StringName
## The run flag a wave seen sets (one of the Strait's fisherman flags).
@export var flag: StringName

@export_group("When")
## Seconds after the island is furnished within which it comes (x to y), on its own dice.
@export var after_landing_s: Vector2

@export_group("Flight")
## Tiles a second.
@export var speed_tiles_s: float
## Tiles it flies in before the circle, and out after it beyond the circle's radius.
@export var leg_tiles: float
## The circle's radius in tiles about the point it came for, and the seconds it circles.
@export var circle_tiles: float
@export var circle_s: float

@export_group("The wave")
## Tiles from the point under the drone within which a player out in the open may wave.
@export var sight_tiles: float
## Seconds the wave is held.
@export var wave_hold_s: float

@export_group("Drawing")
## Its sprite sheet (two frames side by side, the rotors turning) and the shadow under it.
@export var sprite: Texture2D
@export var shadow: Texture2D
## Pixels above the point under it that its body is drawn.
@export var altitude_px: float
## Seconds of one blink of its light (on, then off).
@export var blink_s: float
## After a wave seen: pixels it dips, and for how long.
@export var seen_dip_px: float
@export var seen_dip_s: float

@export_group("Sound")
## Tiles from this peer's player within which its buzz is at full, and beyond which it is silent.
@export var buzz_near_tiles: float
@export var buzz_far_tiles: float

static var _standard: DroneTuning = null


## The game's tuning, loaded once.
static func standard() -> DroneTuning:
	if _standard == null:
		_standard = load(PATH) as DroneTuning
		if _standard == null:
			_standard = DroneTuning.new()
	return _standard
