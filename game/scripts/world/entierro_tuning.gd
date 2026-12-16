class_name EntierroTuning
extends Resource
## el-entierro (island-generation "The funeral", survival-meters "Burying a companion" and "Leaving a
## companion unburied"): the numbers of a dead companion's grave, only in
## res://resources/entierro_tuning.tres (the script has no defaults, like DominoTuning). Its set piece
## (set_pieces/the_funeral.tres) names it; this holds where the body lies, what the grave takes, what
## burying gives and leaving costs, and when the gulls come. Its lines are HUD text. All numbers are
## provisional until a playtest.

const PATH: String = "res://resources/entierro_tuning.tres"

## The set piece: its id names the run flags (`set_piece:<piece>:<companion>`).
@export var piece_id: StringName

@export_group("Where the body lies")
## Tiles from the first landing cell (x to y, both kept) of the shore cells a washed-up body may lie on.
@export var wash_tiles: Vector2i
## Tiles from a body ashore within which its grave is dug.
@export var grave_reach_tiles: int
## The ground a grave is dug in (the shovel-oar's pit's own: beach, dune, scrub, hammock, casuarina).
@export var grave_terrains: Array[DataEnums.Terrain]
## The ground beside a shore cell that makes it shore.
@export var water_terrains: Array[DataEnums.Terrain]

@export_group("The dig")
## Spadefuls a grave takes.
@export var depth: int
## Spadefuls one hold digs by hand, and with a tool that digs in hand (it loses a use).
@export var hand_depth: int
@export var tool_depth: int
## Seconds a spadeful's hold takes, by hand or with the tool.
@export var dig_hold_s: float
## Energy a spadeful costs the digger.
@export var dig_energy: float

@export_group("Burying and leaving")
## Tiles from the grave within which a living player stands by as it closes.
@export var attend_tiles: float
## Ánimo each player standing by gains as it closes.
@export var bury_morale: float
## Ánimo each player loses, once a body, when the gulls come or the party sails from it unburied.
@export var leave_morale: float
## Seconds of the island clock after the body came before the gulls do (never at night).
@export var gulls_after_s: float
## Tiles within which a player first sees a washed-up body (its line, once).
@export var sight_tiles: float

static var _standard: EntierroTuning = null


## The funeral's tuning, loaded once.
static func standard() -> EntierroTuning:
	if _standard == null:
		_standard = load(PATH) as EntierroTuning
		if _standard == null:
			_standard = EntierroTuning.new()
	return _standard
