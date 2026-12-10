class_name FoundPage
extends Resource
## One found text the run lays out (recetas-de-oficio "A found page"): which item, beside which
## point of interest, and on how many islands of a run. An entry of FoundPageTable.

# Holds this script until the engine's exit sweep reaches it: FoundPageTable's Array[FoundPage] default would free it out of turn (leak at exit).
const SELF: Script = FoundPage

## The item laid on the ground (a found text whose read teaches a recipe).
@export var item_id: StringName = &""
## The point of interest it lies beside; an island without it gets none.
@export var poi_id: StringName = &""
## Islands of one run that get it; the first ones the party reaches that have the point of interest.
@export var islands_per_run: int = 1
