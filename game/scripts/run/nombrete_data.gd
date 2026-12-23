class_name NombreteData
extends Resource
## los-nombretes: one nickname a run may leave a player with, and the deed it is for.

## otro-nombrete: the name a profile remembers it by among the lines read, so it never changes.
@export var id: StringName = &""
## The deed (by number: a deed's place in the enum never changes), and how many of it make it worth telling.
## With `least` 0 it is for somebody who stood out in nothing.
@export var deed: Fechorias.Deed = Fechorias.Deed.THREW
@export var least: int = 0
@export var name_es: String = ""
@export var name_en: String = ""
## What for: "%d" is how many times ("%d veces" and "%d times" read "una vez" and "once" for one).
@export var why_es: String = ""
@export var why_en: String = ""


## The nickname and its reason in `locale`, for a player who is a woman (`her`) or a man.
func text(times: int, locale: String, her: bool = Habla.woman) -> String:
	var why: String = Habla.both(why_es, why_en, locale, her)
	if times == 1:
		why = why.replace("%d veces", "una vez").replace("%d times", "once")
	return "%s: %s" % [Habla.both(name_es, name_en, locale, her), why % times if why.contains("%d") else why]


## How many of its deed `counts` holds (one count per Fechorias.Deed).
func times_in(counts: PackedInt32Array) -> int:
	return counts[deed]


## Whether `counts` holds as many of its deed as make it worth telling.
func earned_by(counts: PackedInt32Array) -> bool:
	return least > 0 and times_in(counts) >= least
