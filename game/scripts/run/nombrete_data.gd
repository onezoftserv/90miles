class_name NombreteData
extends Resource
## los-nombretes: one nickname a run may leave a player with, and the deed it is for.

## The deed (by number: a deed's place in the enum never changes), and how many of it make it worth telling.
## With `least` 0 it is for somebody who stood out in nothing.
@export var deed: Fechorias.Deed = Fechorias.Deed.THREW
@export var least: int = 0
@export var name_es: String = ""
@export var name_en: String = ""
## What for: "%d" is how many times.
@export var why_es: String = ""
@export var why_en: String = ""


func text(times: int, locale: String) -> String:
	var english: bool = locale.begins_with("en")
	var why: String = why_en if english else why_es
	return "%s: %s" % [name_en if english else name_es, why % times if why.contains("%d") else why]
