class_name AnimaTuning
extends Resource
## anima: the limits and words of what a dead co-op player may still do, as data
## (res://resources/anima_tuning.tres). The script has no numbers of its own.

const PATH: String = "res://resources/anima_tuning.tres"

@export_group("Limits")
## Seconds before the same player may do each thing again: point, warn, nudge (Anima.Act order).
@export var cooldown_s: PackedFloat32Array = PackedFloat32Array()
## Seconds between any two things the same player does.
@export var min_gap_s: float
## The spot must be this close (tiles) to a living teammate in play.
@export var reach_tiles: float

@export_group("Warn")
## A threat this close (tiles) to the spot answers a warning.
@export var warn_radius_tiles: float

@export_group("Nudge")
## The loose item nearest the spot, this close (tiles), is the one moved.
@export var nudge_reach_tiles: float
## It moves this many pixels toward the nearest living teammate, and never onto water.
@export var nudge_px: float
## An item (ItemData.weight) heavier than this does not move.
@export var nudge_max_weight: float
## A stack of more than this many does not move.
@export var nudge_max_count: int

@export_group("View")
## Seconds each mark stays on the living's screens, and its strongest alpha.
@export var mark_s: float
@export var mark_alpha: float
## The sound cue (a sound bank id) of the cold gust; an id the bank lacks is silent.
@export var gust_cue: StringName = &""
## al-lado: the cues of a point and of a nudge, soft and heard from the mark.
@export var point_cue: StringName = &""
@export var nudge_cue: StringName = &""
## The line under the watching line for a dead player ("%s" three times: the point, warn and nudge
## keys), Spanish first.
@export var hint_es: String = ""
@export var hint_en: String = ""
## desde-la-otra-orilla: the same line for whoever waits alive on the next shore.
@export var hint_far_es: String = ""
@export var hint_far_en: String = ""

static var _standard: AnimaTuning


static func standard() -> AnimaTuning:
	if _standard == null:
		_standard = load(PATH) as AnimaTuning
	return _standard


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [gust_cue, point_cue, nudge_cue]:
		if bank.entry(id) == null:
			found.append("the cue '%s' is not in the sound bank" % id)
	return found


## Seconds before `act` may be done again.
func cooldown_for(act: int) -> float:
	return cooldown_s[act] if act >= 0 and act < cooldown_s.size() else INF


func hint(locale: String = Habla.locale, far: bool = false) -> String:
	return Habla.both(hint_far_es, hint_far_en, locale) if far else Habla.both(hint_es, hint_en, locale)
