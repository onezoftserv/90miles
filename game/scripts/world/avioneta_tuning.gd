class_name AvionetaTuning
extends Resource
## la-avioneta (content-data "The patrol plane's data"): the patrol plane's numbers, only in
## res://resources/avioneta_tuning.tres (the script has no defaults, like DroneTuning). Its set piece
## (set_pieces/patrol_plane.tres) holds where it comes and how often; this holds when in the stay it
## comes, how it flies, how it sees, what it drops, the run flags, and its drawing and sound. Its lines
## are HUD text. All numbers are provisional until a playtest.

const PATH: String = "res://resources/avioneta_tuning.tres"

## The set piece it flies for.
@export var piece_id: StringName
## The run flag of a party it saw: one of the American cutter's radio flags (CutterTuning.radio_flags).
@export var flag: StringName
## The run flag set as it comes: a run meets it once.
@export var met_flag: StringName
## The run flag of a party it dropped its box on: what the companions talk about.
@export var box_flag: StringName

@export_group("When")
## Seconds after the island is furnished before which it does not come (x to y, on its own dice).
@export var after_landing_s: Vector2
## The day phases it flies in.
@export var phases: Array[DataEnums.DayPhase]

@export_group("Flight")
## Tiles a second.
@export var speed_tiles_s: float
## Tiles from the middle of a pass to either end of it.
@export var leg_tiles: float
## Seconds its engine is heard before the first pass starts moving in: the party's time to hide.
@export var lead_s: float
## Passes it looks with; the drop's own comes on top.
@export var looks: int

@export_group("Sight")
## Tiles from the point under it within which it sees a player in the open, or a lit fire.
@export var sight_tiles: float
## Seconds one of them stays within its sight before it has seen them.
@export var spot_s: float

@export_group("The drop")
## Seconds the parachute takes to come down.
@export var fall_s: float
## What it drops, in units for one player, and how many more for each extra player.
@export var supplies: Dictionary[StringName, int]
@export var per_extra_player: Dictionary[StringName, int]

@export_group("Drawing")
## Its sprite sheet (two frames side by side, the propellers turning), the parachute with its box, and
## the shadow under either.
@export var sprite: Texture2D
@export var parachute: Texture2D
@export var shadow: Texture2D
## Pixels above the point under it that it is drawn.
@export var altitude_px: float
## Seconds it rocks its wings once it has seen someone, and how far (radians).
@export var rock_s: float
@export var rock_rad: float

@export_group("Sound")
## Tiles from this peer's player within which its engine is at full, and beyond which it is silent.
@export var engine_near_tiles: float
@export var engine_far_tiles: float

static var _standard: AvionetaTuning = null


## The game's tuning, loaded once.
static func standard() -> AvionetaTuning:
	if _standard == null:
		_standard = load(PATH) as AvionetaTuning
		if _standard == null:
			_standard = AvionetaTuning.new()
	return _standard


## What it drops for a party of `players`.
func drops_for(players: int) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for id: StringName in supplies:
		found[id] = supplies[id] + per_extra_player.get(id, 0) * maxi(players - 1, 0)
	return found
