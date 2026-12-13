class_name DueloTuning
extends Resource
## luto and la-cruz: the numbers and words of mourning as data (res://resources/duelo_tuning.tres).
## The script has no numbers of its own.

const PATH: String = "res://resources/duelo_tuning.tres"

@export_group("Luto")
## Ánimo's ceiling drops this much for each teammate's death a player carries...
@export var ceiling_drop: float
## ...and never by more than this in all.
@export var max_drop: float
## The HUD's word on the Ánimo row while the ceiling is lowered, Spanish first.
@export var luto_es: String = ""
@export var luto_en: String = ""

@export_group("Rite")
## Seconds the rite's interaction is held.
@export var rite_hold_s: float
## Carrying this many of this item, the rite plants a cross (and takes them); else it is a flower.
@export var cross_item_id: StringName = &""
@export var cross_item_count: int
## A living teammate this close (tiles) to the rite is part of it: their weight lifts too.
@export var attend_radius_tiles: float
## Ánimo everyone in the rite gains.
@export var rite_morale: float
## The first island (by its number in the run) with a rite spot on its shore.
@export var shore_from_index: int
## The aura a place carries once a rite was held at it (a cross planted, a memorial tended).
@export var rite_aura_id: StringName = &""

@export_group("Cruz")
## The aura of the cross a death leaves.
@export var cruz_aura_id: StringName = &""
## The sign look a cross is drawn with (StructureArtData.sign_looks).
@export var cruz_look: StringName = &""
## The dialogue that holds the epitaphs and the libreta's lines of mourning, one state per pool.
@export var lines_id: StringName = &""

static var _standard: DueloTuning


static func standard() -> DueloTuning:
	if _standard == null:
		_standard = load(PATH) as DueloTuning
	return _standard


func luto_word(locale: String = Habla.locale) -> String:
	return luto_en if locale.begins_with("en") and not luto_en.is_empty() else luto_es
