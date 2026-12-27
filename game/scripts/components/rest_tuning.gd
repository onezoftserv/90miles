class_name RestTuning
extends Resource
## Every number of rest-and-sleep (survival-meters "La siesta" and "Sleeping the night"), in
## game/resources/rest_tuning.tres; the script has no defaults, so a value never comes from two
## places. Times of day are seconds since dawn on the one clock (one in-game hour is 30 s; dawn is
## 06:00). All provisional until played.

const PATH: String = "res://resources/rest_tuning.tres"

@export_group("Siesta")
## The siesta may start, and lasts, between these two times of day (12:00 to 15:00).
@export var siesta_start_s: float
@export var siesta_end_s: float
## Energy back per second of siesta, or of waiting lying down (never past the starving cap).
@export var siesta_energy_per_s: float
## Thirst lost per second of siesta, on top of the ordinary drain.
@export var siesta_thirst_per_s: float

@export_group("Healing")
## bien-comio-y-dormio: health back per second of a siesta or a night's sleep, and the hunger at or
## under which a resting body heals nothing. What it costs is SurvivalTuning.heal_hunger_per_point.
@export var heal_health_per_s: float
@export var heal_hunger_min: float

@export_group("Night")
## Lying down at night needs a lit fire within this many tiles, or a roof (a hut cell).
@export var sleep_fire_radius_tiles: float
## el-sueno-cunde: energy back per second of sleep, by a fire, under a roof or in a bed (never past the
## starving cap): five hours take an empty bar to full.
@export var sleep_energy_per_s: float
## How many times faster the host's whole simulation runs while everyone on the island rests.
@export var sleep_rate: float
## el-domino: the same while somebody plays at the dominoes table, whose eyes are open.
@export var table_rate: float
## el-sueno-cunde: the longest step of the world, in its own seconds, while it runs faster: a higher rate
## takes more steps a second, never longer ones.
@export var longest_step_s: float
## Seconds of the night (on the clock) that count as having slept it through: what dawn says, a full game at
## the dominoes table and a healing companion's whole amount.
@export var full_night_s: float
## el-sueno-que-paga: seconds awake in the dark with no bed before the player is told how the night goes
## by, how long the line stays, and the least night left for it to be worth saying.
@export var night_tip_after_s: float
@export var night_tip_s: float
@export var night_tip_left_s: float

@export_group("Waiting for the dark")
## la-espera: a thirst at or under this refuses the wait and ends it: it is met before it hurts.
@export var wait_thirst_min: float
## Tiles from the ready raft within which a player in the sun is told where to wait.
@export var wait_hint_tiles: float

@export_group("Waking")
## A loss of health larger than this in one host step wakes the player.
@export var hit_epsilon: float

@export_group("Look")
## Seconds the eyes take to close and to open (ScreenFade), and the colours behind the eyelids.
@export var close_eyes_s: float
@export var open_eyes_s: float
@export var siesta_color: Color
@export var sleep_color: Color
## Seconds a refusal or a waking line stays on screen.
@export var note_s: float
## A longer line stays this many seconds a glyph.
@export var note_glyph_s: float
## The mark over a resting player's head on every peer.
@export var mark_text: String
@export var mark_color: Color
## la-ficha-en-alto: over a player at the dominoes table, a tile and no letters.
@export var table_mark: Texture2D

static var _standard: RestTuning = null


## The project's rest tuning. Loaded when asked for, never preloaded by a default.
static func standard() -> RestTuning:
	if _standard == null:
		_standard = load(PATH) as RestTuning
	return _standard


## Whether `time_of_day_s` is siesta time.
func is_siesta_time(time_of_day_s: float) -> bool:
	return time_of_day_s >= siesta_start_s and time_of_day_s < siesta_end_s
