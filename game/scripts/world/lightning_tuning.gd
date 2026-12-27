class_name LightningTuning
extends Resource
## los-rayos: the lightning's numbers that its weather data (weather/rayos.tres) does not hold, only in
## res://resources/lightning_tuning.tres (the script has no defaults, like HurricaneTuning). The
## weather holds the storms it comes with, the chain families, the damage, the interval between
## strikes and the tell (`warning_lead_s`, the mark before the bolt); this holds how early the strikes
## start, the spread of the interval, the reaches, the line a near strike makes a player say and the
## drawing. All numbers are provisional until a playtest.

const PATH: String = "res://resources/lightning_tuning.tres"

## Seconds before a storm the lightning comes with comes in at which the strikes start (while it is
## warned with this long left, and then all through it).
@export var lead_s: float
## Each gap between strikes is the weather's interval times 1 - spread to 1 + spread.
@export var interval_spread: float

@export_group("Reach")
## Tiles from the player a strike is aimed at within which a standing POI that draws lightning takes
## the strike instead.
@export var rod_reach_tiles: float
## Tiles from where a bolt falls within which an exposed, standing player is struck.
@export var splash_tiles: float
## Tiles from every player a strike nobody stands under keeps when the island has no POI that draws
## lightning.
@export var show_clear_tiles: float

@export_group("At sea")
## Seconds between strikes in the blow of a crossing's squall (spread as on land).
@export var sea_interval_s: float
## Tiles from the deck's centre, nearest and furthest, where a bolt that finds no sail up falls.
@export var sea_reach_tiles: Vector2
## el-palo-arde: seconds a struck sail burns on its yard, and the yard smokes after it. Drawing and sound only.
@export var sea_fire_s: float
@export var sea_smoke_s: float

@export_group("Telling")
## Tiles from a player within which the first bolt on an island makes them say the line.
@export var near_line_tiles: float
## Seconds the line stays over the player (or on the notice row).
@export var line_s: float
## What the player says, es and en.
@export var near_line_es: String
@export var near_line_en: String
## la-ola-manda: the same of a bolt that fell in the water round a vessel, which strikes nobody.
@export var water_line_es: String
@export var water_line_en: String

@export_group("Drawing")
## Seconds the bolt is drawn.
@export var bolt_s: float
## Seconds the screen's flash takes to fade, and how white it starts.
@export var flash_s: float
@export var flash_alpha: float
## Seconds the crackle's sparks stay before they jump, while a strike is marked.
@export var crackle_step_s: float
## el-tiempo-se-ve-venir: seconds the broken glow hangs after the bolt, seconds a scorched spot stays on
## the ground, and its sheet (tools/art/storm.py).
@export var glow_s: float
@export var scorch_s: float
@export var scorch: Texture2D
## Tiles from the viewed player within which the thunder plays at full; further, at the far level.
@export var thunder_near_tiles: float

static var _standard: LightningTuning = null


## The game's tuning, loaded once.
static func standard() -> LightningTuning:
	if _standard == null:
		_standard = load(PATH) as LightningTuning
		if _standard == null:
			_standard = LightningTuning.new()
	return _standard


## The line in `locale` (English for an "en" locale that has it, else Spanish).
func near_line(locale: String) -> String:
	return Habla.both(near_line_es, near_line_en, locale)


## la-ola-manda: what the player says of a bolt in the water, in `locale`.
func water_line(locale: String) -> String:
	return Habla.both(water_line_es, water_line_en, locale)
