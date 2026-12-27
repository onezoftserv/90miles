class_name Apunte
extends Resource
## apuntes: what watching one creature kind unseen writes in the libreta and the small perk the
## note gives while it is "in use": a row of game/resources/apuntes.tres. Handwritten, es + en.
## The perks are drawing on the watcher's own screen; none changes the simulation.

# Holds this script until the engine's exit sweep reaches it (ApuntesTable's Array[Apunte]).
const SELF: Script = Apunte

enum Perk {
	## The note is only a note.
	NONE,
	## A mark over a creature of this kind while its state is one of `mark_states`: the watcher sees
	## it turn on someone before its windup starts.
	AWARE_MARK,
	## A mark on the beach a patrol boat's squad rows to, from the moment the dinghy is lowered.
	LANDING_MARK,
}

## CreatureData id.
@export var creature_id: StringName = &""
## The libreta entry.
@export_multiline var text_es: String = ""
@export_multiline var text_en: String = ""
## What the note gives while in use.
@export var perk: Perk = Perk.NONE
## The perk said on the libreta page; empty for a note with none.
@export var perk_es: String = ""
@export var perk_en: String = ""
## Brain states (as the brain names them) in which it is on to someone: watching it then is not
## watching unseen. bicho-que-se-ve-venir: and those in which it bites, holds, goes back under or flees; its warning
## needs none, for the synced windup says it.
@export var aware_states: Array[StringName] = []
## Brain states in which it is not there to be watched (a boat beyond the horizon).
@export var away_states: Array[StringName] = []
## AWARE_MARK: the states that show the mark.
@export var mark_states: Array[StringName] = []
## A kind that stirs (a nest, a tied dog): it must be calm (stir level 0) to be watched unseen.
@export var calm_only: bool = false
## A kind that spots players (the patrol): the watcher's own open eye must be shut.
@export var needs_unspotted: bool = false
## Tiles it can be watched from; 0 takes the table's.
@export var sight_tiles: float = 0.0


func text_for(locale: String = Habla.locale) -> String:
	return Habla.both(text_es, text_en, locale)


func perk_for(locale: String = Habla.locale) -> String:
	return Habla.both(perk_es, perk_en, locale)
