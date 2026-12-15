class_name BedData
extends DataPart
## la-cama (survival-meters "A day in the family's bed", island-generation "A bed in a house"): a bed a
## POI names (PoiData.bed): a fitting a player holds interact on to lie down in, at any hour, and to
## sleep a whole day in it; after the day the host restores everything on their body. Every number of it
## is here; the Bed fitting and the RestKeeper read it. Its words are HUD text keys (`lie_in_bed`,
## `rest_bed_storm`, `rest_bed`, `rest_bed_until`, `rest_woke_bed`).

## Seconds of the island's clock a player must sleep in it, added up over the stay, to be restored
## (720: a whole day, so they get up at the same hour the next day).
@export var day_s: float = 720.0
## Seconds of holding interact to lie down in it.
@export var hold_s: float = 1.0
## The run flag the host sets the first time a player of the run has slept a whole day in it (Rosita's
## invitation reads it). Empty, none.
@export var slept_flag: StringName = &""
