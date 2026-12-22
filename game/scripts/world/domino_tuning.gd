class_name DominoTuning
extends Resource
## el-domino (island-generation "The dominoes night", survival-meters "A night at the dominoes table"):
## the numbers of the dominoes' night, only in res://resources/domino_tuning.tres (the script has no
## defaults, like HumaredaTuning). Its set piece (set_pieces/dominoes_night.tres) holds where it stands
## and how often; this holds where the box lies, who sits at the table, how far a companion who took the
## seat may stray and how far the crabs reach. The night's own numbers (the pace, a full night, the
## fire's reach) are the rest's (RestTuning). Its lines are HUD text. All numbers are provisional until a
## playtest.

const PATH: String = "res://resources/domino_tuning.tres"

## The set piece that lays the box.
@export var piece_id: StringName
## The item laid: the box of dominoes.
@export var item_id: StringName
## The run flag set when the box is laid: a run that has it lays none again.
@export var flag: StringName

@export_group("The box")
## Walking steps from the raft's build site (x to y, both kept) of the cells the box may lie on.
@export var camp_steps: Vector2i

@export_group("The table")
## Tiles from the dealer within which a player (or, with no player, a companion) sits.
@export var table_tiles: float
## The most players at the table, the dealer among them.
@export var seats: int
## Tiles from where the game was dealt beyond which a companion who took the seat has left the table.
@export var companion_stray_tiles: float

## cada-cayo-suena: the tiles slapped down while a game is on.
@export var voice: PlaceVoice

@export_group("The feast")
## Tiles from where the game was dealt within which the crabs eat what was left out.
@export var feast_tiles: float

static var _standard: DominoTuning = null


## The game's tuning, loaded once.
static func standard() -> DominoTuning:
	if _standard == null:
		_standard = load(PATH) as DominoTuning
		if _standard == null:
			_standard = DominoTuning.new()
	return _standard
