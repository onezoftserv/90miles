class_name SeaSightTable
extends Resource
## lo-que-pasa-flotando: everything that can float by a crossing, and when (sea_sights.tres).

const PATH: String = "res://resources/sea_sights.tres"

@export var sights: Array[SeaSightData] = []
## A crossing at least this long shows two; a shorter one shows one.
@export var two_from_s: float = 90.0
## None comes abreast this near the crossing's start or end, nor this near another.
@export var margin_s: float = 15.0
@export var apart_s: float = 25.0
## None from this long before a beat that is called (a squall, a fin, a swell, the cutter...) to this
## long after it.
@export var before_beat_s: float = 12.0
@export var after_beat_s: float = 6.0
## How far from the vessel's straight course it passes, in tiles, on either side.
@export var lane_tiles: Vector2 = Vector2(8.0, 9.5)
## A rider speaks of it this long before it comes abreast, for `line_s`.
@export var speak_before_s: float = 3.0
@export var line_s: float = 3.5

static var _standard: SeaSightTable = null


static func standard() -> SeaSightTable:
	if _standard == null:
		_standard = load(PATH) as SeaSightTable
	return _standard
