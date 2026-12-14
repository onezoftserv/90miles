class_name LeccionTuning
extends Resource
## la-leccion (npcs-dialogue "Caridad asks at night", "Three finds of Polaris", "Caridad's charts",
## "The night sky panel"): game/resources/leccion_tuning.tres. Every number, star and line of
## Caridad's lesson lives there: who asks, how many finds and how far apart, what the last find
## gives, the northern sky the panel draws (the named stars at their true places, the faint field,
## the latitude, the turn) and what the player says with her charts.

## Who opened a sky, which says what its panel draws: her charts (nothing drawn), a later ask of
## hers (the shapes) or her first ask to that player (the shapes and the guide).
enum SkyMode { CHARTS, TEACHER, GUIDED }

const PATH: String = "res://resources/leccion_tuning.tres"
## A faint star's id: the prefix and its number in the run's faint field.
const FAINT_PREFIX: String = "faint_"

@export_group("The lesson")
## The NPC who asks, in front of whom a run's first find gives her charts.
@export var teacher: StringName = &"caridad"
## Finds that finish the lesson.
@export var finds: int = 3
## In-game hours a player's next find waits after their last (an hour is 30 s).
@export var gap_h: float = 2.0
## In-game hours a wrong pick holds the player.
@export var hold_h: float = 1.0
## How near her a player stands to answer the sky she opened (tiles).
@export var reach_tiles: float = 3.0
## The item she gives at the run's first find in front of her.
@export var charts_item: StringName = &"cartas_de_caridad"
## What the last find applies to its player (Navegación +2, made their own).
@export var rewards: Array[EffectData] = []

@export_group("Words")
## Her line ids in her talk file by moment: tonight (by day, once a player), ask (the first),
## again (a later ask), wait (too soon or held), cloudy, found_1 (with her charts), found_1_shared
## (her charts already given), found_2, found_3, wrong_guard, wrong_bright, wrong.
@export var teacher_lines: Dictionary[StringName, PackedStringArray] = {}
## What the player says in a bubble with her charts, Spanish then English, by moment: found_1,
## found_2, found_3, found_known (after the third), wrong, wait, cloudy.
@export var player_lines: Dictionary[StringName, PackedStringArray] = {}
## How long a bubble line shows.
@export var bubble_s: float = 4.0

@export_group("The sky")
## The named stars: id -> Vector3(right ascension in hours, degrees from the pole, magnitude). The
## pole star sits at the pole whatever its row says.
@export var stars: Dictionary[StringName, Vector3] = {}
## The star at the pole.
@export var pole_star: StringName = &"polaris"
## The shapes her asks draw, each "a:b" a segment between two named stars.
@export var shapes: PackedStringArray = PackedStringArray()
## The pointers: the guide runs from the first through the second toward the pole.
@export var pointer_from: StringName = &"merak"
@export var pointer_to: StringName = &"dubhe"
## Cassiopeia's middle star: the guide's start when the pointer is under the sea.
@export var cassiopeia_middle: StringName = &"navi"
## The guide stops this share of the way from its start to the pole.
@export_range(0.0, 1.0) var guide_reach: float = 0.86
## Her answer to a wrong star names its kind: the pole's guardians, the brightest ones.
@export var guardians: PackedStringArray = PackedStringArray()
@export var bright_stars: PackedStringArray = PackedStringArray()
## Stars drawn warm (the orange giants).
@export var warm_stars: PackedStringArray = PackedStringArray()
## The observer's latitude: the horizon lies this many degrees below the pole.
@export var latitude_deg: float = 24.0
## Pixels a degree on the panel's sky.
@export var deg_px: float = 2.2
## The panel's sky in pixels.
@export var sky_size: Vector2 = Vector2(332.0, 196.0)
## How far from the sky's middle the pole may sit, either way, for one opening (px).
@export var view_offset_px: Vector2 = Vector2(90.0, 22.0)
## Faint stars of the run's field: how many are tried, their magnitudes, how far from the pole
## they may lie, and how clear of the pole and of a named star they stay (degrees).
@export var faint_count: int = 40
@export var faint_mag: Vector2 = Vector2(3.8, 5.0)
@export var faint_max_deg: float = 75.0
@export var faint_clear_pole_deg: float = 6.0
@export var faint_clear_star_deg: float = 2.0
## Degrees the sky turns an in-game hour and a day.
@export var turn_deg_per_hour: float = 15.0
@export var turn_deg_per_day: float = 1.0

static var _standard: LeccionTuning = null


## The game's tuning, loaded once.
static func standard() -> LeccionTuning:
	if _standard == null:
		_standard = load(PATH) as LeccionTuning
		if _standard == null:
			_standard = LeccionTuning.new()
	return _standard


## Seconds of a player's wait between finds.
func gap_s() -> float:
	return gap_h * DayClock.HOUR_S


## Seconds a wrong pick holds.
func hold_s() -> float:
	return hold_h * DayClock.HOUR_S


## Her line ids for `moment`, or none.
func lines_for(moment: StringName) -> Array[StringName]:
	var found: Array[StringName] = []
	for line_id: String in teacher_lines.get(moment, PackedStringArray()):
		found.append(StringName(line_id))
	return found


## The player's line for `moment` in `locale` (English falls back to Spanish), or "".
func player_line(moment: StringName, locale: String = Habla.locale) -> String:
	var pair: PackedStringArray = player_lines.get(moment, PackedStringArray())
	if pair.is_empty():
		return ""
	if locale.begins_with("en") and pair.size() > 1 and not pair[1].is_empty():
		return pair[1]
	return pair[0]


## The moment of her answer to a wrong pick of `star_id`.
func wrong_moment(star_id: StringName) -> StringName:
	if guardians.has(String(star_id)):
		return &"wrong_guard"
	if bright_stars.has(String(star_id)):
		return &"wrong_bright"
	return &"wrong"


## The faint star id numbered `index`.
static func faint_id(index: int) -> StringName:
	return StringName(FAINT_PREFIX + str(index))
