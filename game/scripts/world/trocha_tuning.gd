class_name TrochaTuning
extends Resource
## la-trocha-y-el-alicate (player-movement "A trail cut through the mangrove"; content-data "The trail's
## data"): game/resources/trocha_tuning.tres. A player who walks through the mangrove with a tool that
## can cut a path in hand (the machete's CUT_PATH) cuts the cells they cross: they and anyone after them
## wade those cells at `trail_ground_factor` of their speed instead of the mangrove's own half. The tool
## loses a use every `cells_per_use` new cells it cuts. The trail lasts the stay.

const PATH: String = "res://resources/trocha_tuning.tres"

## What the item in hand must be able to do to cut (`ItemData.capabilities`).
@export var capability: DataEnums.Capability = DataEnums.Capability.CUT_PATH
## The ground a trail is cut through.
@export var cut_terrain: DataEnums.Terrain = DataEnums.Terrain.MANGROVE
## The share of a player's speed on a cut cell, and on any of that ground with the tool in hand (the
## mangrove's own is MovementModel.MANGROVE_SPEED_FACTOR, a half).
@export_range(0.0, 1.0) var trail_ground_factor: float = 0.8
## New cells a tool cuts for each use it loses.
@export var cells_per_use: int = 10
## el-golpe-dibujado: the trail's picture, trodden mud with the cut stems along it: 16 columns by the
## sides on which the trail goes on (TrochaKeeper.sides), 2 rows of the same shapes with other marks,
## and in a third row the knot laid where four cut cells meet (TrochaKeeper.KNOT).
@export var trail_art: Texture2D

static var _standard: TrochaTuning = null


## The game's tuning, loaded once.
static func standard() -> TrochaTuning:
	if _standard == null:
		_standard = load(PATH) as TrochaTuning
		if _standard == null:
			_standard = TrochaTuning.new()
	return _standard


## The rules' checks: empty when the tuning can be used.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if capability == DataEnums.Capability.NONE:
		found.append("trocha: capability must name what the tool cuts with")
	if trail_ground_factor <= 0.0 or trail_ground_factor > 1.0:
		found.append("trocha: trail_ground_factor must be in (0, 1]")
	if cells_per_use <= 0:
		found.append("trocha: cells_per_use must be positive")
	return found
