class_name PromesaTuning
extends Resource
## la-promesa: the numbers and words of the promise as data (res://resources/promesa_tuning.tres).
## The script has no numbers of its own.

const PATH: String = "res://resources/promesa_tuning.tres"

## The set piece (SetPieceData id) a promise is made at; empty offers none.
@export var piece_id: StringName = &""
## Maximum Salud the promise costs, for the rest of the run.
@export var health_cost: float
## Salud the promise stands the player up with when it is kept.
@export var rise_health: float
## The promise is refused when the maximum would fall under this.
@export var floor_max: float
## Seconds the interaction is held.
@export var hold_s: float
## Where the promise's point sits from the set piece, in pixels.
@export var point_offset: Vector2
## The sound cues (sound bank ids) when it is made and when it is kept; an id the bank lacks is silent.
@export var made_cue: StringName = &""
@export var kept_cue: StringName = &""
## The line on the HUD's notice row for the player who made it, and when it is kept, Spanish first.
@export var made_es: String = ""
@export var made_en: String = ""
@export var kept_es: String = ""
@export var kept_en: String = ""
## Seconds those lines stay up.
@export var line_s: float

static var _standard: PromesaTuning


static func standard() -> PromesaTuning:
	if _standard == null:
		_standard = load(PATH) as PromesaTuning
	return _standard


func made_line(locale: String = Habla.locale) -> String:
	return Habla.both(made_es, made_en, locale)


func kept_line(locale: String = Habla.locale) -> String:
	return Habla.both(kept_es, kept_en, locale)
