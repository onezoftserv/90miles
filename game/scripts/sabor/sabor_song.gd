class_name SaborSong
extends Resource
## sabor: one song the Músico can play, a row of game/resources/sabor_tuning.tres. The names are
## styles (son, guaguancó, bolero), never a real song. The script has no numbers of its own.

# Holds this script until the engine's exit sweep reaches it (SaborTuning's Array[SaborSong]).
const SELF: Script = SaborSong

## The song's id, sent between peers.
@export var id: StringName = &""
## The style's name.
@export var name_es: String = ""
@export var name_en: String = ""
## What the Músico calls out as it starts (the bubble over him on every peer).
@export var call_es: String = ""
@export var call_en: String = ""
## The Sabor the meter must hold for this song to open, and what playing it spends.
@export var threshold: float = 0.0
## Seconds the song lasts.
@export var duration_s: float = 0.0
## Tiles round the Músico the song reaches; riders of one crossing always hear it.
@export var radius_tiles: float = 0.0
## Ánimo and energy each listener gains a second while it plays.
@export var morale_per_s: float = 0.0
@export var energy_per_s: float = 0.0
## la-musica: the loop (a sound bank id) a listener hears while the song plays; empty for none.
@export var loop_id: StringName = &""
## How many times as fast each listener works the bench, a build site or a mend (1: no change).
@export var work_factor: float = 1.0


func name_for(locale: String = Habla.locale) -> String:
	return name_en if locale.begins_with("en") and not name_en.is_empty() else name_es


func call_for(locale: String = Habla.locale) -> String:
	return call_en if locale.begins_with("en") and not call_en.is_empty() else call_es
