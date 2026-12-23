class_name TossTuning
extends Resource
## ahi-te-va: how far a throw to a friend goes and what the two say, as data
## (res://resources/toss_tuning.tres). The script has no numbers of its own.

const PATH: String = "res://resources/toss_tuning.tres"

@export var range_tiles: float
## The host allows this much more, for the steps taken since the client looked.
@export var leeway_tiles: float
## A friend this far to either side of the way the thrower looks is still thrown to.
@export var half_angle_deg: float
## Drawing: seconds in the air for each tile, the least of them, and how high it goes.
@export var fly_s_per_tile: float
@export var fly_least_s: float
@export var hop_px: float
## The thrower calls out at most once in this many seconds.
@export var call_every_s: float
## Spanish then English, as many in each: the thrower's call, and what somebody busy says when it lands on them.
@export var calls_es: PackedStringArray = PackedStringArray()
@export var calls_en: PackedStringArray = PackedStringArray()
@export var missed_es: PackedStringArray = PackedStringArray()
@export var missed_en: PackedStringArray = PackedStringArray()

static var _standard: TossTuning


static func standard() -> TossTuning:
	if _standard == null:
		_standard = load(PATH) as TossTuning
	return _standard


## The line for the `nth` throw, in `locale`. `her`: the player who says it.
static func pick(es: PackedStringArray, en: PackedStringArray, nth: int, locale: String, her: bool = Habla.woman) -> String:
	return "" if es.is_empty() else Habla.of_lists(es, en, posmod(nth, es.size()), locale, her)


func fly_s(distance_px: float) -> float:
	return maxf(fly_least_s, distance_px / PlayerBody.TILE_SIZE * fly_s_per_tile)
